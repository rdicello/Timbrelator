autowatch = 1;

// Reuse the parameter map + helpers (patchData, allData, hiddenPatchData,
// initializeOperatorParameters, secondsToBeats). We do NOT use its dataset
// generator, so neutralize those entry points below.
include("load_chain.js");

function bang() { }
function start() { }
function pause() { }
function proceedToNextFile() { }
function startRecording() { }

// initializeOperatorParameters() fills each param's api[] from this array.
var operatorDevices = [];
var variations = [];        // the variation patches sent by the node.script bridge
var built = false;
var building = false;
var dialFrac = 0;           // dial position NORMALIZED 0..1 - fits ANY n, survives regenerate
var dialMin = 1;            // incoming dial's min. Ableton stores a 0-127 macro; that macro
var dialMax = 1000;         // maps to a 1..1000 live.dial, whose value arrives here.


// ---- build ONE track with an Operator (no recorder, no duplication) ----
function buildOne() {
    var song = new LiveAPI("live_set");
    song.call("create_midi_track", -1);

    var base = song.getcount("tracks") - 1;
    var tp = "live_set tracks " + base;
    var t = new LiveAPI(tp);

    for (var d = t.getcount("devices") - 1; d >= 0; d--) {
        t.call("delete_device", d);
    }
    t.call("insert_device", "Instrument Rack", -1);

    var rack = new LiveAPI(tp + " devices 0");
    rack.call("insert_chain");
    rack.goto("chains 0");
    rack.call("insert_device", "Operator", -1);

    operatorDevices = [new LiveAPI(tp + " devices 0 chains 0 devices 0")];

    // a looping held note so you can HEAR the current variation while dialing
    var beats = secondsToBeats(2, song.get("tempo"));
    var clip = new LiveAPI(t.call("create_midi_clip", 0, beats));
    clip.call("add_new_notes", JSON.stringify({
        notes: [{ pitch: 48, start_time: 0, duration: beats, velocity: 100, mute: 0 }]
    }));
    clip.set("looping", 1);

    // A freshly-created Operator does NOT expose its parameters immediately -
    // on a cold first run, get("parameters") is still empty a fixed delay later,
    // so wiring up reads bad ids and the Operator stays default. Poll until the
    // parameter list is actually populated, THEN wire up and apply.
    waitForOperatorReady(0);
}


// highest param index we address - the parameter list must be at least this long
function maxParamIndex() {
    var m = 0;
    for (var name in allData) {
        if (allData[name].index > m) m = allData[name].index;
    }
    return m;
}

// poll the new Operator until its parameters register (up to ~4s), then init
function waitForOperatorReady(tries) {
    var need = maxParamIndex();
    var params = operatorDevices.length ? operatorDevices[0].get("parameters") : [];
    var ready = params && params.length >= (need * 2 + 2) && params[need * 2 + 1] != 0;

    if (!ready && tries < 40) {
        new Task(function () { waitForOperatorReady(tries + 1); }).schedule(100);
        return;
    }

    // still no Operator after ~4 s: it couldn't be created (Live Standard/Intro,
    // or a Live version without Track.insert_device). Say so instead of
    // pretending to be ready with an empty rack.
    if (!ready) {
        operatorDevices = [];
        post("TIMBRELATOR: couldn't load Operator. This device needs Ableton Live Suite " +
             "(Operator + Max for Live), Live 12 or newer.\n");
        error("TIMBRELATOR: Operator not available - needs Live Suite 12+\n");
        return;
    }

    initializeOperatorParameters();          // builds param.api[0] for this operator
    built = true;
    startApplyLoop();                        // begin the coalescing dial ticker
    previewCurrent();                        // play the batch at the current dial spot
    post("[VAR] ready after " + tries + " polls - dial through the variations\n");
}


// how many variations this batch has - announced by the bridge, which takes the
// count from the Patches slider. Nothing here is hardcoded.
var expectedCount = 0;

// ---- receive the variation patches from the bridge (node.script) ----
function retrieveJson(data) {
    if (operatorDevices.length === 0 && !building) {
        building = true;
        buildOne();
    }

    var obj;
    try {
        obj = JSON.parse(data);
    } catch (e) {
        return;
    }

    // The bridge sends {"_count": N} first to start a fresh batch of N variations.
    if (obj && obj._count !== undefined) {
        variations = [];
        expectedCount = parseInt(obj._count, 10);
        return;
    }

    variations.push(obj);

    // Don't wait for an EXACT count match: at large N a single dropped/coalesced
    // message means length never equals expectedCount and NOTHING would apply.
    // Instead nudge the coalescing ticker - it re-applies the current dial
    // position as patches stream in and just settles on whatever fully arrives.
    if (built) pendingPos = dialFrac * (variations.length - 1);
}


// apply the batch at wherever the dial currently sits
function previewCurrent() {
    var n = variations.length;
    if (!built || n === 0) return;
    applyInterp(dialFrac * (n - 1));    // map the 0..1 dial onto the current n
}


// ---- THE DIAL ----
// The Max side is 1-BASED for exact picks (int 1 = first variation), while the
// arrays here are 0-based. The continuous dial is a fixed 0..dialMax that maps
// onto however many patches exist, so N can change without resizing the dial.

// msg_int: a bare integer picks a variation EXACTLY (1 = first).
function msg_int(i) {
    var n = variations.length;
    var idx = parseInt(i, 10) - 1;                     // 1-based in -> 0-based index
    if (n > 1) dialFrac = idx / (n - 1);               // keep the dial fraction in sync
    applyIndex(idx);
}

// dial: a fixed 0..dialMax knob (your 0-127 macro), NORMALIZED and mapped onto
// the current variation count. Storing a 0..1 fraction means the same dial spans
// all N no matter how N changes - no resizing. Continuous params interpolate
// between neighbors; categoricals snap at midpoints.
//
// COALESCING: automation fires far more events/sec than we can service (each is
// 16+ LiveAPI writes). Store only the latest target; a fixed-rate ticker applies
// the most recent position, so the LiveAPI queue never backs up -> no lag.
function dial(pos) {
    var n = variations.length;
    if (n <= 0) return;
    dialFrac = (parseFloat(pos) - dialMin) / (dialMax - dialMin);   // 1..1000 -> 0..1
    if (dialFrac < 0) dialFrac = 0;
    if (dialFrac > 1) dialFrac = 1;
    pendingPos = dialFrac * (n - 1);                   // map onto CURRENT n; ticker applies
}

// tell the JS the dial's min/max if they differ from 1..1000
function setDialRange(lo, hi) { dialMin = parseFloat(lo); dialMax = parseFloat(hi); }

// fixed-rate applier: consumes only the newest pending position, ~33x/sec.
var pendingPos = null;      // latest dial target awaiting apply (null = nothing new)
var applyTask = null;

function startApplyLoop() {
    if (applyTask) return;
    applyTask = new Task(function () {
        if (pendingPos === null || !built) return;
        applyInterp(pendingPos);                       // pos is already in variation units
        pendingPos = null;                             // consumed - wait for the next move
    });
    applyTask.interval = 30;                            // ms between applies (~33 Hz, smooth)
    applyTask.repeat();
}


// ---- LIVE SETTINGS -> bridge ---------------------------------------------
// Send variation count / spread / categorical-vary chance to the bridge so
// you can tune them from the device sliders. Feed Max number boxes
// to setN / setSigma / setProb; each pushes the current trio out OUTLET 0.
// WIRE: this js's outlet 0 -> the node.script (bridge) object. Change takes
// effect on the NEXT analyze (re-drop the sound to regenerate).
var cfgN = 10;
var cfgSigma = 0.5;
var cfgProb = 0.5;

function setN(v) { cfgN = parseInt(v, 10); sendConfig(); }
function setSigma(v) { cfgSigma = parseFloat(v); sendConfig(); }
function setProb(v) { cfgProb = parseFloat(v); sendConfig(); }

function sendConfig() {
    outlet(0, "config", cfgN, cfgSigma, cfgProb);
}


// pick ONE variation exactly
function applyIndex(index) {
    index = parseInt(index, 10);
    if (!built || index < 0 || index >= variations.length) {
        return;
    }
    loadDiscrete(variations[index]);
    pushToOperator();
    post("[VAR] variation " + (index + 1) + "\n");     // display 1-based to match Max
}


// MORPH between variations at a fractional position (e.g. 3.4 = 40% of 3 -> 4)
function applyInterp(pos) {
    var n = variations.length;
    if (!built || n === 0) {
        return;
    }
    if (pos < 0) pos = 0;
    if (pos > n - 1) pos = n - 1;

    var lo = Math.floor(pos);
    var hi = Math.min(lo + 1, n - 1);
    var f = pos - lo;                       // 0..1 blend from lo toward hi
    var a = variations[lo];
    var b = variations[hi];

    for (var name in a) {
        if (patchData[name]) {
            var p = patchData[name];
            if (p.isCategorical) {
                // discrete - snap to the nearer neighbor's category
                var idx = (f < 0.5) ? a[name] : b[name];
                p.categoricalIndex = idx;
                p.value = p.cases[idx];
            } else {
                // continuous - linear blend of the 0..1 values
                var bv = (b[name] !== undefined) ? b[name] : a[name];
                p.value = a[name] * (1 - f) + bv * f;
            }
        }
    }
    pushToOperator();
}


// load a discrete patch's values into patchData
function loadDiscrete(patch) {
    for (var name in patch) {
        if (patchData[name]) {
            var p = patchData[name];
            if (p.isCategorical) {
                p.categoricalIndex = patch[name];
                p.value = p.cases[patch[name]];
            } else {
                p.value = patch[name];
            }
        }
    }
}


// push the current patchData/allData to the single Operator (no recording)
function pushToOperator() {
    var value, param;
    for (var nm in allData) {
        if (patchData[nm]) {
            param = patchData[nm];
            value = param.isCategorical ? param.value
                : denorm(param.value, param.min, param.max);
        } else {
            param = hiddenPatchData[nm];
            if (isNaN(param.value)) {
                var cp = patchData[param.value];
                value = cp.isCategorical ? cp.value
                    : denorm(cp.value, cp.min, cp.max);
            } else {
                value = param.value;
            }
        }
        // skip params whose value hasn't changed since the last push - the
        // constant hidden params write once, then cost nothing on every morph.
        if (param._last === value) continue;
        param._last = value;
        param.api[0].set("value", value);
    }
}


function denorm(v, min, max) {
    v = Number(v); min = Number(min); max = Number(max);
    return v * (max - min) + min;
}

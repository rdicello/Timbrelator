outlets = 5;

const PREFIX = "[Audio Recreator] ";
const SUFFIX = "\n";
const SAMPLE_TIME = 1;
const SAMPLE_FOLDER = "../Data/"
const EXTENSION = ".wav";

// Global tracking variables (Must remain mutable 'let' configurations)

let sampleName = "";
let samplePath = "";

let track = []
let operatorDevice = "";
let autoFilterDevice = "";
let saturatorDevice = "";
let reverbDevice = "";



let sampleCount = null;

let isPaused = false;

// Persistent global references to eliminate allocation overhead
let song = "";
const OPERATOR_PARAMETERS = [];
const HIDDEN_OPERATOR_PARAMETERS = [];// Stage 1 Optimization Cache

function bang() {

    initializeRack();
}

function pause() {

    isPaused = true;

}
function start() {
    initializeRack();
}


function initializeRack() {
    isPaused = false;
    song = new LiveAPI("live_set");
    const tracks = song.get("tracks");
    const totalTracks = tracks.length / 2;

    let targetTrackIndex = -1;

    // 1. Look for an existing track with MIDI input
    for (let i = 0; i < totalTracks; i++) {
        const track = new LiveAPI("live_set tracks " + i);
        if (track.get("has_midi_input") == 1) {
            targetTrackIndex = i;
            break;
        }
    }

    // 2. If none found, create a new MIDI track at the end
    if (targetTrackIndex === -1) {
        song.call("create_midi_track", -1);
        targetTrackIndex = totalTracks; // The new track sits at the new end index
    }

    // 3. Safely target the correct track using its actual index
    const trackPath = "live_set tracks " + targetTrackIndex;

    track = new LiveAPI(trackPath);



    const existingDevices = track.get("devices");
    const numDevices = existingDevices.length / 2;

    for (let d = numDevices - 1; d >= 0; d--) {
        track.call("delete_device", d);
    }

    track.call("insert_device", "Instrument Rack", -1);

    const devices = track.get("devices");
    const instrumentRackId = devices[devices.length - 1];

    const instrumentRack = new LiveAPI("id " + instrumentRackId);
    instrumentRack.call("insert_chain");

    const chain = new LiveAPI("id " + instrumentRackId);
    chain.goto("chains 0");

    chain.call("insert_device", "Operator", -1);




    // chain.call("insert_device", "Saturator", -1);
    // chain.call("insert_device", "Auto Filter", -1);
    // chain.call("insert_device", "Reverb", -1);


    const chainDevices = chain.get("devices");
    const operator = chainDevices[1];
    operatorDevice = new LiveAPI("id " + operator);

    // const saturator = chainDevices[3];
    // saturatorDevice = new LiveAPI("id " + saturator);

    // const autoFilter = chainDevices[5];

    // autoFilterDevice = new LiveAPI("id " + autoFilter);
    // const reverb = chainDevices[7];
    // reverbDevice = new LiveAPI("id " + reverb);


    const seconds = secondsToBeats(SAMPLE_TIME, song.get("tempo"));
    const clipPath = track.call("create_midi_clip", 0, seconds);
    const midiClip = new LiveAPI(clipPath);

    const notePayload = {
        notes: [
            {
                pitch: 48,
                start_time: 0,
                duration: seconds / 2,
                velocity: 100,
                mute: 0
            }
        ]
    };

    midiClip.call("add_new_notes", JSON.stringify(notePayload));




    // SCAN STORAGE ONCE AT BOOT TO INITIALIZE THE COUNTER




    updateFilePaths();

    //getParameters(operatorDevice);
    // getParameters(autoFilterDevice);
    // getParameters(saturatorDevice);
    // getParameters(reverbDevice);
    initializeOperatorParameters();
    setParameters();
    new Task(function () {

        proceedToNextFile();
    }).schedule(50)
}
function randomizeParameters() {
    setParameters();
}
function initializeOperatorParameters() {

    // Each param gets an api ARRAY: one LiveAPI per track/operator, so
    // applyParameters can address a specific track via param.api[index].
    for (const name in allData) {
        allData[name].api = [];
    }

    for (let i = 0; i < operatorDevices.length; i++) {
        const params = operatorDevices[i].get("parameters");

        for (const name in allData) {
            const param = allData[name];
            param.api[i] = new LiveAPI("id " + params[(param.index * 2) + 1]);
        }
    }

    // min / max / type are identical across the (identical) operators,
    // so read them once from the first track.
    for (const name in allData) {
        const param = allData[name];
        param.min = param.api[0].get("min");
        param.max = param.api[0].get("max");
        param.isCategorical = param.type == "categorical";
    }
}




function getFileSize(f) {

    let count = 0;
    while (!f.end) {
        if (f.filename.indexOf(EXTENSION) > -1) count++;
        f.next();
    }

    return count;

}

function getTimestampName() {
    const now = new Date();

    return now.getFullYear() +
        String(now.getMonth() + 1).padStart(2, "0") +
        String(now.getDate()).padStart(2, "0") + "_" +
        String(now.getHours()).padStart(2, "0") +
        String(now.getMinutes()).padStart(2, "0") +
        String(now.getSeconds()).padStart(2, "0") + "_" +
        String(now.getMilliseconds()).padStart(3, "0");
}

let completionTimestamps = [];
function updateFilePaths() {

    // Generate paths
    sampleName = getTimestampName() + "_operator" + EXTENSION;
    samplePath = SAMPLE_FOLDER + sampleName;
}


function convertFromRange(x, min1, max1, min2, max2, isCategorical) {
    x = parseFloat(x);
    min1 = parseFloat(min1);
    max1 = parseFloat(max1);
    min2 = parseFloat(min2);
    max2 = parseFloat(max2);


    let x2;
    const range1 = max1 - min1;
    if (range1 == 0) x2 = min2;

    const range2 = max2 - min2;
    x2 = (((x - min1) * range2) / range1) + min2

    return isCategorical ? Math.round(x2) : x2;
}
function moreFrequentSkew(normalizedRandom) { return (1 - Math.pow(1 - normalizedRandom, 3)); }
function lessFrequentSkew(normalizedRandom) { return (Math.pow(1 - normalizedRandom, 3)); }
function secondsToBeats(seconds, tempo) { return (tempo / 60) * seconds; }
function secondsToMs(seconds) { return seconds * 1000; }


function getParameters(device) {
    var params = device.get("parameters");
    for (var i = 0; i < params.length; i += 2) {
        const paramId = params[i + 1];
        const param = new LiveAPI("id " + paramId);
        const paramName = param.get("name");
        const min = parseFloat(param.get("min"));
        const max = parseFloat(param.get("max"));
        const isQuantized = parseInt(param.get("is_quantized"));
        post(PREFIX + "Param Index " + (i / 2) + ": " + paramName + " Max: " + max + " Min: " + min + " Is quantized: " + isQuantized + SUFFIX);
    }
}



function setParameters() {

    function getRandomValue(random, min, max, isCategorical) {
        const cleanMin = parseFloat(min);
        const cleanMax = parseFloat(max);

        if (isCategorical == 1) {
            return Math.floor(random * (cleanMax - cleanMin + 1)) + cleanMin;
        } else {
            const val = random * (cleanMax - cleanMin) + cleanMin;
            return parseFloat(Number(val).toFixed(4));
        }
    }

    outlet(2, "bang")

    for (const name in allData) {

        let value, param;
        if (patchData[name]) {
            param = patchData[name];
            const cases = param.cases ?? [];

            if (param.isCategorical) {
                const randomIndex = getRandomValue(Math.random(), 0, cases.length - 1, param.isCategorical);

                const randomCase = cases[randomIndex];
                value = randomCase;

                patchData[name].categoricalIndex = randomIndex;
            } else {
                value = getRandomValue(Math.random(), param.min, param.max, param.isCategorical);

            }

            param.value = value;

        } else {

            param = hiddenPatchData[name];

            if (isNaN(param.value)) {
                const copiedParam = patchData[param.value];
                value = convertFromRange(copiedParam.value, copiedParam.min, copiedParam.max, param.min, param.max, param.isCategorical);

            } else {
                value = param.value;
            }
        }
        if (name == "Pe Amount") {
            //post("Linear Value: " + value + SUFFIX);

            value = biasTowardCenter(param.value);

            //post("Non-linear Value: " + value + SUFFIX);

        }


        //post(PREFIX + "Name: " + name + " | " + "Value: " + value + SUFFIX);
        param.api.set("value", value);
    }
}

function biasTowardCenter(value, gamma = 3) {
    return Math.sign(value) * Math.pow(Math.abs(value), gamma);
}
const hiddenPatchData = {
    "Algorithm": { index: 1, value: 7 },

    "Osc-A Level": { index: 20, value: 1 },
    "Osc-C On": { index: 66, value: 0 },
    "Osc-D On": { index: 93, value: 0 },

    "PE On": { index: 122, value: 1 },
    "Pe Attack": { index: 123, value: "Be Attack" },
    "Pe Init": { index: 124, value: 0 },
    "Pe Decay": { index: 126, value: "Be Decay" },
    "Pe Peak": { index: 127, value: 48 },

    //"Pe Release": { index: 130, value: "Be Release" },

    "LFO On": { index: 141, value: 1 },
    "LFO < Pe": { index: 153, value: 0 },
    "Le Attack": { index: 154, value: "Be Attack" },
    "Le Decay": { index: 156, value: "Be Decay" },
    "Le Sustain": { index: 158, value: "Be Sustain" },
    "Le Release": { index: 159, value: "Be Release" },

    "Filter On": { index: 165, value: 0 },




};




const range = (start, end, step = 1) =>
    Array.from({ length: Math.floor((end - start) / step) + 1 }, (_, i) => start + (i * step));

const patchData = {



    "Tone": { index: 8, type: "continuous" },
    "Time": { index: 120, type: "continuous" },
    "Transpose": { index: 2, cases: range(-24, 48, 12), type: "categorical" },

    // Oscillator A
    "Osc-A Wave": { index: 25, cases: range(0, 20), type: "categorical" },
    "Ae Attack": { index: 29, type: "continuous" },

    "Ae Decay": { index: 31, type: "continuous" },

    "Ae Sustain": { index: 33, type: "continuous" },
    "Ae Release": { index: 34, type: "continuous" },

    // Oscillator B
    "Osc-B Wave": { index: 52, cases: range(0, 20), type: "categorical" },
    "B Coarse": { index: 40, cases: [0.5, 1, 2, 4, 8, 16, 32], type: "categorical" },
    "B Fine": { index: 41, type: "continuous" },
    "Osc-B Level": { index: 47, type: "continuous" },
    "Osc-B Feedb": { index: 53, type: "continuous" },
    "Be Attack": { index: 56, type: "continuous" },

    "Be Decay": { index: 58, type: "continuous" },

    "Be Sustain": { index: 60, type: "continuous" },
    "Be Release": { index: 61, type: "continuous" },

    // Pitch Envelope
    "Pe Amount": { index: 137, type: "continuous" },

    // LFO
    //"LFO Type": { index: 142, type: "categorical" },

    "LFO Amt": { index: 148, type: "continuous" },
    "LFO Rate": { index: 144, type: "continuous" },
};

const allData = { ...patchData, ...hiddenPatchData };

function startRecording() {

    if (startRecording.delayedStop) {
        return;
    }

    outlet(3, "bang");

    post(PREFIX + "Recording to: " + samplePath + SUFFIX);

    outlet(1, "open", samplePath);

    outlet(1, 1);
    song.call("start_playing");

    startRecording.delayedStop = new Task(stopRecording);
    post("SCHEDULING STOP IN " + secondsToMs(SAMPLE_TIME) + " MS" + SUFFIX);
    startRecording.delayedStop.schedule(secondsToMs(SAMPLE_TIME));
}

function stopRecording() {

    post("STOP TASK FIRED" + SUFFIX);
    song.call("stop_playing");
    outlet(1, 0); // Turn off recording object


    startRecording.delayedStop = null;

    // Start checking IMMEDIATELY on the very next clock cycle
    logUpdateProceed();
}

function checkIfNewFileExists() {
    const f = new File(samplePath);

    if (f.isopen) {
        f.close(); // File is fully written and safe to open!
        logUpdateProceed();
    } else {
        // Not ready yet. Schedule a tiny 2ms re-check task.
        const retryTask = new Task(function () {
            //post(PREFIX + "Trying" + SUFFIX);
            checkIfNewFileExists();
        });
        retryTask.schedule(50);
    }
}


function logUpdateProceed() {
    logJSON();
    updateFilePaths();
    setParameters();
    proceedToNextFile();
}

function logJSON() {

    const logData = {
        sampleName: sampleName,
        timestamp: new Date().toISOString(),
        patch: {}
    };


    for (const key in patchData) {
        const param = patchData[key];
        const value = param.value;
        const name = key;


        let entry = {
            raw: value,
        };



        if (param.type === "continuous") {

            let norm = (value - param.min) / (param.max - param.min);
            norm = Math.min(Math.max(norm, 0.0), 1.0);


            entry.normalized = parseFloat(norm.toFixed(4))
        } else {

            entry.class = param.categoricalIndex;

        };
        logData.patch[name] = entry;

    }
    const jsonPath = samplePath.replace(EXTENSION, ".json");
    const f = new File(jsonPath, "write", "TEXT");
    if (f.isopen) {
        f.writeline(JSON.stringify(logData, null, 4));
        f.close();
    }


}




function proceedToNextFile() {
    if (!isPaused) {
        startRecording();
    } else {
        post(PREFIX + "It is now paused" + SUFFIX)
    }

}

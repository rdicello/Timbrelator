// bridge_core.js - the Max message handlers, shared by the folder build and the
// single-file (freezable) build. `modelReady` is a Promise of { schema, session }.
//   in : analyze <path> <startMs> <endMs>,  config <N> <sigma> <prob>,  bufwritten
//   out: {"_count": N} then N patch JSON lines (one outlet message each)
//        writebuf writewave <tmp.wav>   (ask Max's buffer~ to save itself; device
//                                        routes "writebuf" to a [buffer~ buffer])
"use strict";
const fs = require("fs");
const os = require("os");
const path = require("path");
const { predict } = require("./timbre");
const { UnsupportedFormatError } = require("./dsp");
const { configure, variationLines } = require("./variations_core");

const BUFFER_WRITE_TIMEOUT_MS = 10000;

function startBridge(max, modelReady) {
    modelReady
        .then((m) => max.post(`[VAR] model loaded - ${m.schema.continuous.length} continuous, ${m.schema.categorical.length} categorical`))
        .catch((e) => max.post("TIMBRE ERROR: could not load model:", e.message));

    const removeMac = (p) => {
        p = String(p);
        return p.startsWith("Macintosh HD:") ? p.replace("Macintosh HD:", "") : p;
    };

    // ---- Max-decoded fallback: buffer~ writes the loaded audio to a temp WAV ----
    const tmpDir = path.join(os.tmpdir(), "timbrelator");
    let pendingWrite = null; // { resolve, reject, timer }

    max.addHandler("bufwritten", () => {
        if (!pendingWrite) return;                 // a buffer~ load/write we didn't ask for
        const p = pendingWrite;
        pendingWrite = null;
        clearTimeout(p.timer);
        p.resolve();
    });

    function writeBufferToTempWav() {
        fs.mkdirSync(tmpDir, { recursive: true });
        const tmp = path.join(tmpDir, `selection-${Date.now()}.wav`);
        return new Promise((resolve, reject) => {
            const timer = setTimeout(() => {
                pendingWrite = null;
                reject(new Error("Max didn't write the audio buffer (timed out)"));
            }, BUFFER_WRITE_TIMEOUT_MS);
            pendingWrite = { resolve: () => resolve(tmp), reject, timer };
            max.outlet("writebuf", "writewave", tmp);
        });
    }

    async function predictAnyFormat(model, audioPath, start, end) {
        try {
            return await predict(model, audioPath, start, end);
        } catch (e) {
            if (!(e instanceof UnsupportedFormatError)) throw e;
            max.post("[VAR] format decoded by Max (buffer~ -> temp WAV)");
            const tmp = await writeBufferToTempWav();
            try {
                return await predict(model, tmp, start, end);
            } finally {
                fs.rm(tmp, { force: true }, () => {});
            }
        }
    }

    let busy = Promise.resolve(); // one analysis at a time

    max.addHandler("analyze", (audioPath, start, end) => {
        audioPath = removeMac(audioPath);
        max.post("PATH:", audioPath, "START:", start, "END:", end);
        busy = busy.then(async () => {
            try {
                const model = await modelReady;
                const pred = await predictAnyFormat(model, audioPath, Number(start) || 0, end == null ? null : Number(end));
                const lines = variationLines(model.schema, pred);
                max.post(`[VAR] emitting ${lines.length - 1} variations (0 = closest to original)`);
                for (const line of lines) await max.outlet(line);
            } catch (e) {
                max.post("TIMBRE ERROR:", e.message);
            }
        });
    });

    max.addHandler("config", (n, sigma, prob) => {
        const s = configure(n, sigma, prob);
        max.post(`[VAR] config -> N=${s.n} sigma=${s.sigma.toFixed(3)} prob=${s.prob.toFixed(2)}`);
    });

    max.addHandler("refineIteration", () => {
        max.post("TIMBRE: refine/CMA mode isn't available in the ONNX build (variation mode only).");
    });
}

module.exports = { startBridge };

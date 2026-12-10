// timbre.js - runs timbre.onnx on an audio file. Replaces the CNN half of variations.py.
"use strict";
const fs = require("fs");
const path = require("path");
const ort = require("onnxruntime-web");
const { loadAudio, powerSpectrogram } = require("./dsp");

ort.env.wasm.numThreads = 1; // keep it simple/robust inside Max

async function loadModelFromBytes(bytes, schema) {
    const session = await ort.InferenceSession.create(bytes, { executionProviders: ["wasm"] });
    return { schema, session };
}

async function loadModel(dir) {
    const schema = JSON.parse(fs.readFileSync(path.join(dir, "timbre_schema.json"), "utf8"));
    return loadModelFromBytes(fs.readFileSync(path.join(dir, "timbre.onnx")), schema);
}

// -> { continuous: number[16], catRank: number[][] (each head's classes, most likely first) }
async function predict(model, audioPath, startMs = 0, endMs = null) {
    const audio = await loadAudio(audioPath, startMs, endMs);
    if (audio.length === 0) throw new Error("selected region is empty");
    const spec = powerSpectrogram(audio);
    const feeds = { power: new ort.Tensor("float32", spec.data, [spec.bins, spec.frames]) };
    const out = await model.session.run(feeds);

    const continuous = Array.from(out.continuous.data, (v) => Math.min(1, Math.max(0, v)));
    const catRank = model.schema.categorical.map((_, j) => {
        const logits = Array.from(out["cat" + j].data);
        return logits.map((v, i) => i).sort((a, b) => logits[b] - logits[a]);
    });
    return { continuous, catRank };
}

module.exports = { loadModel, loadModelFromBytes, predict };

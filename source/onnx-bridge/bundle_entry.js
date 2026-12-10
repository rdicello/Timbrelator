// bundle_entry.js - entry point for the single-file build (build_bundle.js).
// Everything - code, onnxruntime, its wasm engine, the model - is inside one JS
// file, so a FROZEN .amxd (which only carries the node.script file) still works.
"use strict";
const max = require("max-api");
const zlib = require("zlib");
const fs = require("fs");
const os = require("os");
const path = require("path");
const url = require("url");
const ort = require("onnxruntime-web");
const assets = require("./assets.generated.js"); // written by build_bundle.js
const { loadModelFromBytes } = require("./timbre");
const { startBridge } = require("./bridge_core");

const unpack = (b64) => zlib.gunzipSync(Buffer.from(b64, "base64"));

ort.env.wasm.numThreads = 1;              // no worker threads (they'd need extra files)
ort.env.wasm.wasmBinary = unpack(assets.wasm);
// onnxruntime imports a small JS glue file by path (it needs a real file
// location), so drop the embedded copy into the OS temp folder and point there.
const glueDir = path.join(os.tmpdir(), "timbrelator-ort");
const gluePath = path.join(glueDir, "ort-wasm-simd-threaded.mjs");
fs.mkdirSync(glueDir, { recursive: true });
fs.writeFileSync(gluePath, Buffer.from(assets.mjs, "base64"));
ort.env.wasm.wasmPaths = { mjs: url.pathToFileURL(gluePath).href };

startBridge(max, Promise.resolve().then(() => loadModelFromBytes(unpack(assets.model), assets.schema)));

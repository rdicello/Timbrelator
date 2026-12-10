// node test_parity.js  -> compares JS (decode + resample + FFT + onnxruntime-web)
// against the PyTorch/librosa numbers in ../parity_fixture.json
"use strict";
const path = require("path");
const fs = require("fs");
const { loadModel, predict } = require("./timbre");

(async () => {
    const dir = path.join(__dirname, "..");
    const fixture = JSON.parse(fs.readFileSync(path.join(dir, "parity_fixture.json"), "utf8"));
    const model = await loadModel(dir);
    let worst = 0, allMatch = true;
    for (const f of fixture) {
        const t0 = Date.now();
        const { continuous, catRank } = await predict(model, f.path);
        const ms = Date.now() - t0;
        const d = Math.max(...continuous.map((v, i) => Math.abs(v - f.continuous[i])));
        const top = catRank.map((r) => r[0]);
        const ok = JSON.stringify(top) === JSON.stringify(f.cats);
        worst = Math.max(worst, d);
        allMatch = allMatch && ok;
        console.log(`${path.basename(f.path).padEnd(34)} max|dcont|=${d.toExponential(2)} ` +
            `cats ref=${JSON.stringify(f.cats)} js=${JSON.stringify(top)} ${ok ? "OK" : "MISMATCH"}  ${ms}ms`);
    }
    console.log(`\nworst continuous diff: ${worst.toExponential(2)}   categorical all match: ${allMatch}`);
})().catch((e) => { console.error(e); process.exit(1); });

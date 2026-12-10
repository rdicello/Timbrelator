// variations_core.js - JS port of the variation logic in variations.py.
// Index 0 = the CNN's base guess; higher indices diverge more.
"use strict";

const settings = { n: 10, sigma: 0.5, prob: 0.5 }; // N_VARIATIONS, VAR_SIGMA, CAT_VARY_PROB

function configure(n, sigma, prob) {
    if (n != null && !Number.isNaN(Number(n))) settings.n = Math.max(2, Math.trunc(Number(n)));
    if (sigma != null && !Number.isNaN(Number(sigma))) settings.sigma = Number(sigma);
    if (prob != null && !Number.isNaN(Number(prob))) settings.prob = Number(prob);
    return { ...settings };
}

function gaussian() { // Box-Muller
    let u = 0;
    while (u === 0) u = Math.random();
    return Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * Math.random());
}

const clip01 = (v) => Math.min(1, Math.max(0, v));

function makeVariation(k, baseCont, baseCats, catRank) {
    if (k === 0) return { cont: baseCont.slice(), cats: baseCats.slice() };
    const spread = settings.sigma * (0.35 + (0.65 * k) / (settings.n - 1));
    const cont = baseCont.map((v) => clip01(v + spread * gaussian()));
    const cats = baseCats.map((base, j) => {
        if (Math.random() < settings.prob && catRank[j].length > 1) {
            const top = catRank[j].slice(0, Math.min(4, catRank[j].length));
            return top[Math.floor(Math.random() * top.length)];
        }
        return base;
    });
    return { cont, cats };
}

function paramsFrom(schema, cont, cats) {
    const r = {};
    schema.continuous.forEach((name, i) => { r[name] = clip01(cont[i]); });
    schema.categorical.forEach((name, j) => { r[name] = Math.trunc(cats[j]); });
    return r;
}

// -> array of JSON lines, exactly what variations.py printed:
//    {"_count": N} then N patches
function variationLines(schema, prediction) {
    const baseCont = prediction.continuous;
    const baseCats = prediction.catRank.map((r) => r[0]);
    const lines = [JSON.stringify({ _count: settings.n })];
    for (let k = 0; k < settings.n; k++) {
        const v = makeVariation(k, baseCont, baseCats, prediction.catRank);
        lines.push(JSON.stringify(paramsFrom(schema, v.cont, v.cats)));
    }
    return lines;
}

module.exports = { configure, variationLines, settings };

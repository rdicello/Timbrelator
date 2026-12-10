// dsp.js - audio loading + STFT that reproduce what variations.py did with librosa:
//   librosa.load(path, sr=44100, mono=True, offset, duration)
//   |librosa.stft(n_fft=4096, hop=512, window="hann", center=True, pad_mode="constant")|^2
// WAV (PCM 8/16/24/32, float 32/64, extensible) and AIFF/AIFC are parsed here;
// anything else (FLAC, MP3, ...) is decoded by Max (buffer~ writewave -> temp WAV).
"use strict";
const fs = require("fs");

const TARGET_SR = 44100;
const N_FFT = 4096;
const HOP = 512;

// ---------------------------------------------------------------- decoding
function readPcm(buf, off, count, nch, bits, isFloat, bigEndian) {
    const bps = bits / 8;
    const chans = Array.from({ length: nch }, () => new Float32Array(count));
    for (let i = 0; i < count; i++) {
        for (let c = 0; c < nch; c++) {
            const p = off + (i * nch + c) * bps;
            let v;
            if (isFloat) {
                v = bits === 32
                    ? (bigEndian ? buf.readFloatBE(p) : buf.readFloatLE(p))
                    : (bigEndian ? buf.readDoubleBE(p) : buf.readDoubleLE(p));
            } else if (bits === 8) {
                v = bigEndian ? buf.readInt8(p) / 128 : (buf.readUInt8(p) - 128) / 128; // WAV 8-bit is unsigned
            } else if (bits === 16) {
                v = (bigEndian ? buf.readInt16BE(p) : buf.readInt16LE(p)) / 32768;
            } else if (bits === 24) {
                v = (bigEndian ? buf.readIntBE(p, 3) : buf.readIntLE(p, 3)) / 8388608;
            } else if (bits === 32) {
                v = (bigEndian ? buf.readInt32BE(p) : buf.readInt32LE(p)) / 2147483648;
            } else {
                throw new Error("unsupported bit depth " + bits);
            }
            chans[c][i] = v;
        }
    }
    return chans;
}

function decodeWav(buf) {
    let fmt = null;
    let pos = 12;
    while (pos + 8 <= buf.length) {
        const id = buf.toString("ascii", pos, pos + 4);
        let size = buf.readUInt32LE(pos + 4);
        const body = pos + 8;
        if (id === "fmt ") {
            let format = buf.readUInt16LE(body);
            if (format === 0xfffe) format = buf.readUInt16LE(body + 24); // WAVE_FORMAT_EXTENSIBLE
            fmt = {
                isFloat: format === 3,
                nch: buf.readUInt16LE(body + 2),
                sr: buf.readUInt32LE(body + 4),
                bits: buf.readUInt16LE(body + 14),
            };
            if (format !== 1 && format !== 3) throw new Error("unsupported WAV encoding " + format);
        } else if (id === "data") {
            if (!fmt) throw new Error("WAV data before fmt");
            size = Math.min(size, buf.length - body);
            const count = Math.floor(size / ((fmt.bits / 8) * fmt.nch));
            return { sr: fmt.sr, channels: readPcm(buf, body, count, fmt.nch, fmt.bits, fmt.isFloat, false) };
        }
        pos = body + size + (size & 1);
    }
    throw new Error("WAV has no data chunk");
}

function readExtended80(buf, p) { // AIFF sample rate (IEEE 754 80-bit)
    const exp = buf.readUInt16BE(p) & 0x7fff;
    const hi = buf.readUInt32BE(p + 2);
    const lo = buf.readUInt32BE(p + 6);
    return (hi * 2 ** 32 + lo) * 2 ** (exp - 16383 - 63);
}

function decodeAiff(buf) {
    const isAifc = buf.toString("ascii", 8, 12) === "AIFC";
    let comm = null;
    let pos = 12;
    while (pos + 8 <= buf.length) {
        const id = buf.toString("ascii", pos, pos + 4);
        const size = buf.readUInt32BE(pos + 4);
        const body = pos + 8;
        if (id === "COMM") {
            comm = {
                nch: buf.readInt16BE(body),
                frames: buf.readUInt32BE(body + 2),
                bits: buf.readInt16BE(body + 6),
                sr: readExtended80(buf, body + 8),
                comp: isAifc ? buf.toString("ascii", body + 18, body + 22) : "NONE",
            };
        } else if (id === "SSND") {
            if (!comm) throw new Error("AIFF SSND before COMM");
            const start = body + 8 + buf.readUInt32BE(body);
            const c = comm.comp.toLowerCase();
            let isFloat = false, bigEndian = true, bits = comm.bits;
            if (c === "sowt") bigEndian = false;
            else if (c === "fl32") { isFloat = true; bits = 32; }
            else if (c === "fl64") { isFloat = true; bits = 64; }
            else if (c !== "none") throw new Error("unsupported AIFC compression " + comm.comp);
            const avail = Math.floor((buf.length - start) / ((bits / 8) * comm.nch));
            const count = Math.min(comm.frames, avail);
            return { sr: comm.sr, channels: readPcm(buf, start, count, comm.nch, bits, isFloat, bigEndian) };
        }
        pos = body + size + (size & 1);
    }
    throw new Error("AIFF has no SSND chunk");
}

// Thrown for formats we don't decode ourselves (FLAC, MP3, Ogg, ...). The bridge
// catches it and asks Max to write its already-loaded buffer~ to a temp WAV, so
// no third-party (LGPL) audio decoders are bundled.
class UnsupportedFormatError extends Error {}

async function decodeFile(path) {
    const buf = fs.readFileSync(path);
    const tag = buf.toString("ascii", 0, 4);
    if (tag === "RIFF" || tag === "RF64") return decodeWav(buf);
    if (tag === "FORM") return decodeAiff(buf);
    throw new UnsupportedFormatError("not WAV/AIFF: " + path);
}

// ---------------------------------------------------------------- resampling
function besselI0(x) {
    let sum = 1, term = 1;
    for (let k = 1; k < 50; k++) {
        term *= (x / (2 * k)) ** 2;
        sum += term;
        if (term < 1e-12 * sum) break;
    }
    return sum;
}

// Kaiser-windowed sinc, linear phase. Parameters fitted to librosa's default
// (soxr_hq) response for 48k -> 44.1k: flat to ~20.5k, -6 dB ~21.1k, -100 dB at 22k.
const RS_FC = 0.953;       // -6 dB point as a fraction of the lower Nyquist
const RS_HALF = 73.5;      // filter half-width in samples at the lower rate
const RS_BETA = 10;
const KAISER_N = 8192;
const KAISER = new Float64Array(KAISER_N + 2);
{
    const i0b = besselI0(RS_BETA);
    for (let i = 0; i <= KAISER_N + 1; i++) {
        const r = Math.min(1, i / KAISER_N);
        KAISER[i] = besselI0(RS_BETA * Math.sqrt(1 - r * r)) / i0b;
    }
}

function resample(x, srIn, srOut) {
    if (srIn === srOut) return x;
    const ratio = srOut / srIn;
    const lower = Math.min(1, ratio);
    const nOut = Math.ceil(x.length * ratio);
    const cutoff = lower * RS_FC;                  // in cycles per 2 input samples
    const halfTaps = RS_HALF / lower;              // in input samples
    const out = new Float32Array(nOut);
    for (let n = 0; n < nOut; n++) {
        const t = n / ratio;                       // position in input samples
        const lo = Math.max(0, Math.ceil(t - halfTaps));
        const hi = Math.min(x.length - 1, Math.floor(t + halfTaps));
        let acc = 0;
        for (let k = lo; k <= hi; k++) {
            const d = k - t;
            const p = (Math.abs(d) / halfTaps) * KAISER_N;
            const i = p | 0;
            const w = KAISER[i] + (KAISER[i + 1] - KAISER[i]) * (p - i);
            const a = Math.PI * cutoff * d;
            acc += x[k] * (a === 0 ? 1 : Math.sin(a) / a) * w;
        }
        out[n] = acc * cutoff;
    }
    return out;
}

// librosa.load(path, sr=44100, mono=True, offset=start/1000, duration=(end-start)/1000)
async function loadAudio(path, startMs = 0, endMs = null) {
    const { sr, channels } = await decodeFile(path);
    const len = channels[0].length;
    const s0 = Math.min(len, Math.round(sr * (startMs || 0) / 1000));
    const toEnd = endMs == null || !(endMs > (startMs || 0)); // missing/invalid end -> rest of file
    const s1 = toEnd ? len : Math.min(len, s0 + Math.round(sr * (endMs - (startMs || 0)) / 1000));
    const mono = new Float32Array(Math.max(0, s1 - s0));
    for (const ch of channels) for (let i = 0; i < mono.length; i++) mono[i] += ch[s0 + i];
    if (channels.length > 1) for (let i = 0; i < mono.length; i++) mono[i] /= channels.length;
    return resample(mono, sr, TARGET_SR);
}

// ---------------------------------------------------------------- STFT
const HANN = new Float64Array(N_FFT);
for (let i = 0; i < N_FFT; i++) HANN[i] = 0.5 - 0.5 * Math.cos((2 * Math.PI * i) / N_FFT); // periodic

const BITREV = new Uint32Array(N_FFT);
const LOG2N = Math.log2(N_FFT);
for (let i = 0; i < N_FFT; i++) {
    let r = 0;
    for (let b = 0; b < LOG2N; b++) r |= ((i >> b) & 1) << (LOG2N - 1 - b);
    BITREV[i] = r;
}
const COS = new Float64Array(N_FFT / 2);
const SIN = new Float64Array(N_FFT / 2);
for (let i = 0; i < N_FFT / 2; i++) {
    COS[i] = Math.cos((2 * Math.PI * i) / N_FFT);
    SIN[i] = -Math.sin((2 * Math.PI * i) / N_FFT);
}

function fftInPlace(re, im) { // iterative radix-2, N_FFT points
    for (let i = 0; i < N_FFT; i++) {
        const j = BITREV[i];
        if (j > i) {
            let t = re[i]; re[i] = re[j]; re[j] = t;
            t = im[i]; im[i] = im[j]; im[j] = t;
        }
    }
    for (let size = 2; size <= N_FFT; size <<= 1) {
        const half = size >> 1;
        const step = N_FFT / size;
        for (let start = 0; start < N_FFT; start += size) {
            for (let k = 0; k < half; k++) {
                const wr = COS[k * step], wi = SIN[k * step];
                const a = start + k, b = a + half;
                const tr = re[b] * wr - im[b] * wi;
                const ti = re[b] * wi + im[b] * wr;
                re[b] = re[a] - tr; im[b] = im[a] - ti;
                re[a] += tr; im[a] += ti;
            }
        }
    }
}

// Returns { data: Float32Array [bins * frames] row-major (bin-major), bins, frames }
function powerSpectrogram(audio) {
    const pad = N_FFT / 2;
    const padded = new Float64Array(audio.length + 2 * pad);
    padded.set(audio, pad);                       // center=True, zero padding
    const frames = 1 + Math.floor((padded.length - N_FFT) / HOP);
    const bins = N_FFT / 2 + 1;
    const out = new Float32Array(bins * frames);
    const re = new Float64Array(N_FFT);
    const im = new Float64Array(N_FFT);
    for (let t = 0; t < frames; t++) {
        const off = t * HOP;
        for (let i = 0; i < N_FFT; i++) { re[i] = padded[off + i] * HANN[i]; im[i] = 0; }
        fftInPlace(re, im);
        for (let k = 0; k < bins; k++) out[k * frames + t] = re[k] * re[k] + im[k] * im[k];
    }
    return { data: out, bins, frames };
}

module.exports = { loadAudio, decodeFile, resample, powerSpectrogram, TARGET_SR, UnsupportedFormatError };

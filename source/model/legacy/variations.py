"""
variations.py  -  the "variation dial" brain.

On `analyze`, the CNN estimates a base patch for the dropped sound, then we emit
24 VARIATIONS of it (index 0 = closest to the CNN's guess, higher indices = more
divergent). The Max side stores the 24 and a dial (0..23) applies whichever one
you're pointed at to a single Operator. No search, no recording - instant.

Point bridge.js at this file instead of inference_cma.py to run in variation mode.
"""
import sys
import json
from pathlib import Path

import numpy as np
import librosa
import torch

import warnings
warnings.filterwarnings("ignore")

from model import SynthCNN


MODEL_PATH = Path(__file__).parent / "best.pth"
N_VARIATIONS = 10     # one per dial step
VAR_SIGMA = 0.5       # base spread of the continuous perturbation
CAT_VARY_PROB = 0.5    # chance a categorical (oscillator/pitch) is varied


def log(*a):
    print(*a, file=sys.stderr, flush=True)


def send(patch):
    print(json.dumps(patch), flush=True)


# ---- load model ----
ck = torch.load(MODEL_PATH, map_location="cpu")
schema = ck["schema"]
CONTINUOUS = schema["continuous"]
CATEGORICAL = schema["categorical"]
CAT_SIZES = schema["category_sizes"]
N_CONT = len(CONTINUOUS)
N_CAT = len(CATEGORICAL)

model = SynthCNN(N_CONT, CAT_SIZES)
model.load_state_dict(ck["model"])
model.eval()
log("[VAR] model loaded -", N_CONT, "continuous,", N_CAT, "categorical")

rng = np.random.default_rng()


def get_mel(path, start=0, end=None):
    audio, sr = librosa.load(
        path, sr=44100, mono=True,
        offset=start / 1000,
        duration=None if end is None else (end - start) / 1000)
    mel = librosa.feature.melspectrogram(y=audio, sr=sr, n_fft=4096, hop_length=512, n_mels=256)
    mel = librosa.power_to_db(mel, ref=np.max)
    if mel.shape[1] < 200:
        mel = np.pad(mel, ((0, 0), (0, 200 - mel.shape[1])), constant_values=-80)
    else:
        mel = mel[:, :200]
    mel = (mel.astype(np.float32) + 80) / 80
    return np.clip(mel, 0, 1)


def params_from(cont, cats):
    r = {}
    for i, n in enumerate(CONTINUOUS):
        r[n] = float(np.clip(cont[i], 0.0, 1.0))
    for j, n in enumerate(CATEGORICAL):
        r[n] = int(cats[j])
    return r


def make_variation(k, base_cont, base_cats, cat_rank):
    # index 0 = the CNN's base guess (closest to the original)
    if k == 0:
        return base_cont, list(base_cats)
    # further dial positions diverge more
    spread = VAR_SIGMA * (0.35 + 0.65 * k / (N_VARIATIONS - 1))
    cont = np.clip(base_cont + rng.normal(0, spread, N_CONT), 0.0, 1.0)
    cats = []
    for j in range(N_CAT):
        if rng.random() < CAT_VARY_PROB and len(cat_rank[j]) > 1:
            # swap to one of the CNN's other likely oscillators/pitches
            top = cat_rank[j][:min(4, len(cat_rank[j]))]
            cats.append(int(rng.choice(top)))
        else:
            cats.append(int(base_cats[j]))
    return cont, cats


for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    try:
        data = json.loads(line)
    except Exception:
        continue

    # live config from Max (Max UI -> bridge -> here). Applies to the next analyze.
    if data.get("type") == "config":
        if data.get("n") is not None:
            N_VARIATIONS = max(2, int(data["n"]))       # >=2 (spread uses N-1)
        if data.get("sigma") is not None:
            VAR_SIGMA = float(data["sigma"])
        if data.get("prob") is not None:
            CAT_VARY_PROB = float(data["prob"])
        log("[VAR] config -> N=%d sigma=%.3f prob=%.2f"
            % (N_VARIATIONS, VAR_SIGMA, CAT_VARY_PROB))
        continue

    if data.get("type") != "analyze":
        continue

    path = data.get("path")
    start = data.get("start", 0)
    end = data.get("end")
    if not path or not Path(path).is_file():
        log("[VAR] ERROR: not an audio file:", path)
        continue

    mel = get_mel(path, start, end)
    x = torch.from_numpy(mel).unsqueeze(0).unsqueeze(0)
    with torch.no_grad():
        cont, cats = model(x)

    base_cont = np.clip(cont[0].numpy(), 0.0, 1.0)
    cat_rank = [torch.argsort(h[0], descending=True).tolist() for h in cats]
    base_cats = [r[0] for r in cat_rank]

    # fresh entropy each press -> a NEW random batch every time you hit analyze
    # (index 0 stays the CNN base; the perturbed variations differ run to run)
    rng = np.random.default_rng()

    log("[VAR] emitting", N_VARIATIONS, "variations (0 = closest to original)")
    send({"_count": N_VARIATIONS})   # tell Max how many are coming (starts a fresh batch)
    for k in range(N_VARIATIONS):
        vc, vk = make_variation(k, base_cont, base_cats, cat_rank)
        send(params_from(vc, vk))

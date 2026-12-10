"""
inference_cma.py

CNN-seeded, STAGED refinement of an Operator patch against a target sound.

Flow:
    analyze         -> CNN predicts a patch; we launch a categorical search
    refineIteration -> score a batch of renders, advance the current stage

Two stages, because the 20 parameters are NOT one uniform search space:

    STAGE A - categorical search (ONE batch)
        The 4 categoricals (Transpose, Osc-A/B Wave, B Coarse) are discrete
        and dominate the sound - a wrong oscillator wave can't be tuned away.
        We hold the CNN's 16 continuous values fixed and render a batch of
        candidate categorical configs drawn from the CNN's OWN top-k per head
        (its softmax already ranks the alternatives). Best-scoring config wins.

    STAGE B - CMA-ES over the 16 continuous dims ONLY
        With the categoricals frozen at the winner, CMA-ES optimizes a clean
        16-D continuous problem - no round-and-repair, no discrete dims
        masquerading as continuous ones dragging the covariance around.

Why staged (measured, not assumed): a surrogate replicating this exact setup
(16 cont + cats [7,21,21,7], popsize 24, sigma 0.15) showed the old joint
round-and-repair search over all 20 dims never converged and degraded a good
CNN seed, while CNN-seed -> categorical search -> CMA-over-16 recovered the
target. Separating the discrete structure from the continuous tuning is the win.

NOTE ON THE TWO MEL PATHS - do not merge them:
    get_mel()     -> CNN input. Must keep ref=np.max and no trimming,
                     because that is exactly how the model was trained.
    score_error() -> CMA/search fitness only. Free to use a better objective.
"""

import os
import sys
import time
import json
from pathlib import Path
from itertools import product

import numpy as np
import librosa
import torch

import warnings
warnings.filterwarnings("ignore")   # silence cma's matplotlib notice
import cma

from model import SynthCNN


# =========================
# CONFIG
# =========================

MODEL_PATH = Path(__file__).parent / "best.pth"

CMA_POPULATION = 24    # candidates rendered per generation (== Max trackAmount)
CMA_SIGMA = 0.15       # initial step size (continuous dims normalized 0..1)
STALE_LIMIT = 10       # STAGE B stalls after this many generations w/o improvement
REOPEN_LIMIT = 4       # max categorical RE-OPENs per analyze before giving up
MAX_GENERATIONS = 40   # HARD STOP: end after this many recording cycles, no matter what


# =========================
# OUTPUT HELPERS
# =========================

DEBUG_LOG = Path(__file__).parent / "cma_debug.log"
PATCH_DIR = Path(__file__).parent / "Patches"   # per-run patch history for recall
patch_session = None                            # this run's patch-history folder
patch_index = 0                                 # running index of saved patches


def log(*args):
    # logs go to STDERR so stdout carries ONLY the JSON command line.
    # bridge.js parses stdout; a log line there can get glued to a command
    # in one chunk, break JSON.parse, and the patch never reaches Ableton.
    # ALSO mirrored to cma_debug.log so you can just open the file instead of
    # trying to catch it scrolling by in the Max console.
    msg = " ".join(str(a) for a in args)
    print(msg, file=sys.stderr, flush=True)
    try:
        with open(DEBUG_LOG, "a") as f:
            f.write(msg + "\n")
    except Exception:
        pass


def send(parameters):
    # the ONLY pure-JSON line -> bridge.js applies this patch in Ableton
    print(json.dumps(parameters), flush=True)


def save_patch(params, error):
    # Persist a patch as a directly-applicable JSON (extra "_" keys are ignored
    # by the Max side), so you can dial back through the run's variations and
    # re-apply any of them. One file per generation's best.
    global patch_index
    if patch_session is None:
        return
    patch_index += 1
    record = dict(params)
    record["_index"] = patch_index
    record["_error"] = round(float(error), 6) if error is not None else None
    try:
        with open(patch_session / ("gen_%04d.json" % patch_index), "w") as f:
            json.dump(record, f, indent=1)
    except Exception:
        pass


# =========================
# LOAD MODEL ONCE
# =========================

checkpoint = torch.load(MODEL_PATH, map_location="cpu")
schema = checkpoint["schema"]

CONTINUOUS = schema["continuous"]
CATEGORICAL = schema["categorical"]
CATEGORY_SIZES = schema["category_sizes"]

N_CONT = len(CONTINUOUS)
N_CAT = len(CATEGORICAL)
N_DIMS = N_CONT + N_CAT

model = SynthCNN(N_CONT, CATEGORY_SIZES)
model.load_state_dict(checkpoint["model"])
model.eval()

log("[CMA] model loaded (pid", os.getpid(), ") -",
    N_CONT, "continuous,", N_CAT, "categorical")


# =========================
# MEL  (CNN INPUT ONLY - matches training preprocessing exactly)
# =========================

def get_mel(path, start=0, end=None):

    audio, sr = librosa.load(
        path,
        sr=44100,
        mono=True,
        offset=start / 1000,
        duration=None if end is None else (end - start) / 1000
    )

    mel = librosa.feature.melspectrogram(
        y=audio,
        sr=sr,
        n_fft=4096,
        hop_length=512,
        n_mels=256
    )

    mel = librosa.power_to_db(mel, ref=np.max)

    if mel.shape[1] < 200:
        mel = np.pad(
            mel,
            ((0, 0), (0, 200 - mel.shape[1])),
            constant_values=-80
        )
    else:
        mel = mel[:, :200]

    mel = (mel.astype(np.float32) + 80) / 80

    return np.clip(mel, 0, 1)


# =========================
# SCORING  (fitness only - NOT the CNN input)
#
#   1. onset-align   - trim leading silence so attack/ADSR line up in time
#   2. shared ref    - score target and render against the TARGET's peak
#   3. headroom      - allow dB above the target peak so a too-LOUD render
#                      is still penalized instead of clipping to 0
#   4. energy-weight - weight by where EITHER signal has energy
#   5. fixed denom   - normalize by a TARGET-derived constant (search only
#                      ranks, so a constant divisor is free and keeps a noisy
#                      render from diluting its own penalty)
# =========================

SCORE_TRIM_DB = 40       # trim audio this many dB below its own peak
SCORE_FRAMES = 200
SCORE_HEADROOM_DB = 12   # dB above target peak that still registers


def trim_lead(y):
    # drop leading silence so t=0 means "sound starts" for whatever we pass in.
    # Applied to BOTH target and render: the recordings jitter in length
    # (~0.4 s), so the note-on axis is NOT stable - aligning by onset is the
    # only way STFT frames of target and render actually line up.
    if len(y) == 0:
        return np.zeros(1, dtype=np.float32)
    _, index = librosa.effects.trim(y, top_db=SCORE_TRIM_DB)
    y = y[index[0]:]
    return y if len(y) else np.zeros(1, dtype=np.float32)


def load_onset(path, start=0, end=None):

    y, _ = librosa.load(
        path,
        sr=44100,
        mono=True,
        offset=start / 1000,
        duration=None if end is None else (end - start) / 1000
    )

    return trim_lead(y)


def mel_power(y):

    mel = librosa.feature.melspectrogram(
        y=y,
        sr=44100,
        n_fft=4096,
        hop_length=512,
        n_mels=256
    )

    if mel.shape[1] < SCORE_FRAMES:
        mel = np.pad(
            mel,
            ((0, 0), (0, SCORE_FRAMES - mel.shape[1])),
            constant_values=0.0
        )
    else:
        mel = mel[:, :SCORE_FRAMES]

    return mel


def to_db_norm(power, ref):
    db = librosa.power_to_db(power, ref=ref)
    db = np.clip(db, -80.0, SCORE_HEADROOM_DB)
    return (db.astype(np.float32) + 80.0) / (80.0 + SCORE_HEADROOM_DB)


def load_render(path):
    # Render is NEVER trimmed. Operator starts at note-on, so a fixed axis
    # keeps attack timing a real, comparable feature.
    y, _ = librosa.load(path, sr=44100, mono=True)
    return y if len(y) else np.zeros(1, dtype=np.float32)


# ---- Multi-resolution STFT objective ----------------------------------
# A single mel-MSE blurs two things FM sounds depend on: fine pitch/harmonic
# structure (mel bins are coarse) and transients (one window can't see both
# attack and sustain). MRSTFT compares magnitude spectra at several FFT sizes,
# combining spectral convergence + log-magnitude L1 (auraloss-style).
#
# To restore the old mel objective, point score_paths back at score_error_mel.

STFT_FFTS = [512, 1024, 2048]
STFT_HOPS = [f // 4 for f in STFT_FFTS]


def stft_mag(y, n_fft, hop):
    return np.abs(librosa.stft(y, n_fft=n_fft, hop_length=hop))


def fix_len(y, length):
    # match a render to the target's length so frames line up (pad / truncate)
    return y[:length] if len(y) >= length else np.pad(y, (0, length - len(y)))


def peak_norm(y):
    # Peak-normalize so the objective measures TIMBRE, not loudness. Without
    # this, a render with the right shape but a different level scores ~1.0-1.6
    # (‖t-r‖/‖t‖ ~= the level ratio) - which was the ~1.2 floor the search kept
    # hitting and "drifting dark" trying to fake a level match. Applied to BOTH
    # target and render so only spectral shape counts.
    return y / (float(np.max(np.abs(y))) + 1e-9)


def build_target_stft(y):
    # precompute the target's multi-resolution STFT once per analyze
    y = peak_norm(y)                         # level-invariant: match shape, not loudness
    mags = [stft_mag(y, f, h) for f, h in zip(STFT_FFTS, STFT_HOPS)]
    norms = [float(np.linalg.norm(m)) + 1e-8 for m in mags]
    logs = [np.log(m + 1e-5) for m in mags]
    return mags, norms, logs


def score_mrstft(render_path):
    # onset-align the render too, THEN match it to the target's length, so a
    # render that recorded 0.4 s longer/shorter isn't penalized for its length.
    y = fix_len(trim_lead(load_render(render_path)), TARGET_LEN)
    y = peak_norm(y)                          # same normalization as the target
    total = 0.0
    for f, h, tm, tn, tlog in zip(
        STFT_FFTS, STFT_HOPS, TARGET_MAGS, TARGET_MAG_NORMS, TARGET_LOGMAGS
    ):
        rm = stft_mag(y, f, h)
        sc = float(np.linalg.norm(tm - rm)) / tn                 # spectral convergence
        lm = float(np.mean(np.abs(tlog - np.log(rm + 1e-5))))    # log-magnitude L1
        total += sc + lm
    return total / len(STFT_FFTS)


STALE_SECONDS = 120   # a render older than this is a leftover, NOT this batch


def wait_for_file(path, tries=8, delay=0.1):
    # A render can look "missing" simply because Max sent the paths the instant
    # recording stopped, before the OS finished writing/closing the file (the
    # LAST track's file is the last flushed, so it's the usual victim). Present
    # files return instantly; only a missing one costs the short wait.
    #
    # It must also be FRESH: filenames get reused across sessions, so a failed
    # record leaves an OLD file at the same path. Scoring that silently
    # optimizes a previous run's audio - so an out-of-date file counts as
    # missing (penalized + logged) instead of being trusted.
    if not path:
        return False
    p = Path(path)
    for _ in range(tries):
        if p.is_file() and p.stat().st_size > 44:        # exists and > WAV header
            if time.time() - p.stat().st_mtime <= STALE_SECONDS:
                return True                              # fresh -> use it
        time.sleep(delay)
    return False


def score_paths(paths):
    # Score a whole batch of renders in order. Missing file -> worst score.
    fitnesses = []
    for path in paths:
        if wait_for_file(path):
            fitnesses.append(score_mrstft(path))
        else:
            log("[CMA] WARNING: missing render, penalizing:", path)
            fitnesses.append(1e9)
    return fitnesses


# =========================
# PATCH BUILDERS
# A patch dict is 16 continuous (0..1) + 4 categorical (integer index).
# =========================

def params_from(cont_vec, cats_tuple):
    result = {}
    for i, name in enumerate(CONTINUOUS):
        result[name] = float(np.clip(cont_vec[i], 0.0, 1.0))
    for j, name in enumerate(CATEGORICAL):
        result[name] = int(cats_tuple[j])
    return result


def categoricals_of(cats_tuple):
    return json.dumps({CATEGORICAL[j]: int(cats_tuple[j]) for j in range(N_CAT)})


def build_cat_candidates(cat_ranking, n):
    # Candidate categorical configs, drawn from the CNN's OWN ranking per head.
    #   1. cartesian product of the top-2 per head  (CNN's most-likely combos)
    #   2. deeper single-head swaps (3rd, 4th choice) for extra coverage
    #   3. pad with the argmax config (harmless duplicate renders)
    # Deterministic, and always exactly n configs so Max gets a full batch.
    argmax = tuple(r[0] for r in cat_ranking)
    seen, out = set(), []

    def add(cfg):
        cfg = tuple(cfg)
        if cfg not in seen and len(out) < n:
            seen.add(cfg)
            out.append(cfg)

    for cfg in product(*[r[:2] for r in cat_ranking]):
        add(cfg)

    k = 3
    deepest = max((len(r) for r in cat_ranking), default=0)
    while len(out) < n and k <= deepest:
        for j in range(N_CAT):
            if len(cat_ranking[j]) >= k:
                cfg = list(argmax)
                cfg[j] = cat_ranking[j][k - 1]
                add(cfg)
        k += 1

    while len(out) < n:
        out.append(argmax)

    return out


def head_sweep_batch(cats, head, n):
    # One batch that sweeps a single categorical HEAD over all its values,
    # holding the other heads at `cats`. Padded to n with the baseline config
    # (harmless duplicate renders) so Max always gets a full batch. Only the
    # first CATEGORY_SIZES[head] entries are the real variants.
    size = CATEGORY_SIZES[head]
    configs = []
    for c in range(size):
        cfg = list(cats)
        cfg[head] = c
        configs.append(tuple(cfg))
    while len(configs) < n:
        configs.append(tuple(cats))
    return configs[:n]


# =========================
# STATE
# =========================

start = None
end = None

TARGET_LEN = 1               # target length in samples; render is matched to it
TARGET_MAGS = None           # target multi-resolution STFT magnitudes
TARGET_MAG_NORMS = None      # their Frobenius norms (spectral-convergence denom)
TARGET_LOGMAGS = None        # their log-magnitudes (log-mag L1 term)

phase = None                 # "categorical" (Stage A) or "continuous" (Stage B)
cnn_cont = None              # CNN's 16 continuous values (Stage B seed)
cat_candidates = []          # the categorical configs sent in Stage A
frozen_cats = None           # winning categorical config, fixed through Stage B

es = None
population = []              # Stage B: this generation's 16-D continuous vectors

current_parameters = None    # best full patch so far
current_error = None         # its score
stale = 0
done = False
verify_pending = False       # measure objective NOISE on the final identical batch

gen_count = 0                # recording cycles used this analyze (hard-budget counter)

# --- categorical RE-OPEN (escape a wrong-frozen oscillator when Stage B stalls) ---
phase_reopen = "reopen"
reopen_count = 0             # how many re-opens this analyze has used
reopen_head = 0              # which categorical head the sweep is on (0..N_CAT-1)
reopen_cats = None           # working config being swept, one head at a time
reopen_cont = None           # best continuous, frozen during the sweep
reopen_start_cats = None     # config at the start of THIS re-open (to detect change)
reopen_base_err = None       # best error when this re-open began
reopen_head_err = None       # best error found while sweeping the current head
reopen_configs = []          # the configs sent in the current head-sweep batch


# =========================
# MAIN LOOP
# =========================

for line in sys.stdin:

    line = line.strip()
    if not line:
        continue

    data = json.loads(line)


    # ------------------------------------------------
    # ANALYZE: CNN prediction, then launch STAGE A (categorical search)
    # ------------------------------------------------

    if data["type"] == "analyze":

        original_path = data["path"]
        start = data["start"]
        end = data["end"]

        # fresh debug log for this run, stamped so you can always tell which
        # run the lines below belong to (and spot stray re-spawned processes).
        try:
            with open(DEBUG_LOG, "w") as f:
                f.write("=== NEW ANALYZE  " +
                        time.strftime("%Y-%m-%d %H:%M:%S") +
                        "  pid=" + str(os.getpid()) + " ===\n")
        except Exception:
            pass

        # Guard: the Max side must send a real audio file, not a directory
        # or an empty/default path. Skip instead of crashing the process.
        if not original_path or not Path(original_path).is_file():
            log("[CMA] ERROR: analyze path is not an audio file:",
                original_path)
            continue

        # --- CNN path: original preprocessing, untouched ---
        mel = get_mel(original_path, start, end)
        x = torch.from_numpy(mel).unsqueeze(0).unsqueeze(0)

        with torch.no_grad():
            continuous, categories = model(x)

        cnn_cont = np.clip(continuous[0].numpy(), 0.0, 1.0)

        # rank each categorical head by the CNN's confidence (logits -> order)
        cat_ranking = [
            torch.argsort(head[0], descending=True).tolist()
            for head in categories
        ]
        cat_candidates = build_cat_candidates(cat_ranking, CMA_POPULATION)

        # --- scoring target: computed once, reused every generation ---
        # onset-trim the target, cap at 2 s, and match every render to that
        # length so the multi-resolution STFT frames align.
        target_y = load_onset(original_path, start, end)
        TARGET_LEN = min(len(target_y), 2 * 44100)
        target_y = target_y[:TARGET_LEN]
        TARGET_MAGS, TARGET_MAG_NORMS, TARGET_LOGMAGS = build_target_stft(target_y)

        # --- Stage A: freeze CNN continuous, vary categoricals ---
        phase = "categorical"
        es = None
        frozen_cats = None
        current_parameters = params_from(cnn_cont, cat_candidates[0])
        current_error = None
        stale = 0
        done = False
        reopen_count = 0

        # fresh budget + patch-history folder for this run
        gen_count = 0
        patch_index = 0
        patch_session = PATCH_DIR / time.strftime("%Y%m%d_%H%M%S")
        try:
            patch_session.mkdir(parents=True, exist_ok=True)
        except Exception:
            patch_session = None

        log("[CMA] STAGE A: categorical search,", len(cat_candidates),
            "configs | CNN argmax:", categoricals_of(cat_candidates[0]))

        for cfg in cat_candidates:
            send(params_from(cnn_cont, cfg))


    # ------------------------------------------------
    # REFINE: score the batch, advance whichever stage we're in
    # ------------------------------------------------

    elif data["type"] == "refineIteration":

        if done:
            # The CONVERGED batch renders the SAME best patch on all tracks.
            # Scoring those identical renders measures the objective's NOISE:
            # if they disagree, the fitness isn't repeatable and THAT is the
            # wall CMA kept hitting (flat sigma, stalled early), not the search.
            if verify_pending:
                verify_pending = False
                v = np.array(score_paths(data.get("paths", [])))
                v = v[v < 1e9]   # drop any missing-file penalties
                if len(v):
                    log("[CMA] OBJECTIVE NOISE on identical patch:",
                        "min", round(float(v.min()), 5),
                        "mean", round(float(v.mean()), 5),
                        "max", round(float(v.max()), 5),
                        "spread", round(float(v.max() - v.min()), 5),
                        "(best was", round(current_error, 5), ")")
            continue

        # HARD BUDGET: end after MAX_GENERATIONS recording cycles, no matter what
        # phase we're in. Guarantees a predictable, bounded run.
        gen_count += 1
        if gen_count > MAX_GENERATIONS:
            done = True
            verify_pending = True
            log("[CMA] BUDGET REACHED -", MAX_GENERATIONS,
                "generations - applying best, error:", current_error)
            for _ in range(CMA_POPULATION):
                send(current_parameters)
            continue

        paths = data.get("paths", [])


        # ---- STAGE A: pick the best categorical config, then start CMA ----
        if phase == "categorical":

            if len(paths) != len(cat_candidates):
                log("[CMA] ERROR: expected", len(cat_candidates),
                    "paths, got", len(paths))
                continue

            fitnesses = score_paths(paths)
            best_index = int(np.argmin(fitnesses))
            frozen_cats = cat_candidates[best_index]

            current_parameters = params_from(cnn_cont, frozen_cats)
            current_error = fitnesses[best_index]
            stale = 0
            save_patch(current_parameters, current_error)

            log("[CMA] STAGE A done - chose", categoricals_of(frozen_cats),
                "| error:", current_error)

            # Stage B: CMA-ES over the 16 continuous dims, categoricals frozen.
            es = cma.CMAEvolutionStrategy(
                cnn_cont.tolist(),
                CMA_SIGMA,
                {"bounds": [0.0, 1.0], "popsize": CMA_POPULATION, "verbose": -9}
            )
            population = es.ask()
            phase = "continuous"

            log("[CMA] STAGE B: CMA over", N_CONT, "continuous dims")
            for vec in population:
                send(params_from(vec, frozen_cats))
            continue


        # ---- RE-OPEN: sweep ONE categorical head per batch, keep its best ----
        # Around the current-best continuous (real renders), so it can escape a
        # wrong-frozen oscillator instead of polishing it forever.
        if phase == phase_reopen:

            if len(paths) != len(reopen_configs):
                log("[CMA] ERROR: expected", len(reopen_configs),
                    "paths, got", len(paths))
                continue

            fitnesses = score_paths(paths)
            size = CATEGORY_SIZES[reopen_head]
            head_fits = fitnesses[:size]                 # only the real variants
            bi = int(np.argmin(head_fits))
            reopen_cats[reopen_head] = bi                # keep this head's best
            reopen_head_err = head_fits[bi]
            reopen_head += 1

            if reopen_head < N_CAT:
                # sweep the next head, previous heads already updated
                reopen_configs = head_sweep_batch(reopen_cats, reopen_head, CMA_POPULATION)
                log("[CMA] RE-OPEN sweeping", CATEGORICAL[reopen_head])
                for cfg in reopen_configs:
                    send(params_from(reopen_cont, cfg))
                continue

            # all heads swept: reopen_head_err = the fully-swept config's error
            swept = tuple(reopen_cats)
            if swept != reopen_start_cats and reopen_head_err < reopen_base_err:
                frozen_cats = swept
                current_error = reopen_head_err
                current_parameters = params_from(reopen_cont, frozen_cats)
                stale = 0
                save_patch(current_parameters, current_error)
                log("[CMA] RE-OPEN adopted", categoricals_of(frozen_cats),
                    "| error:", current_error)
                # restart the continuous search on the new categoricals
                es = cma.CMAEvolutionStrategy(
                    reopen_cont.tolist(), CMA_SIGMA,
                    {"bounds": [0.0, 1.0], "popsize": CMA_POPULATION, "verbose": -9})
                population = es.ask()
                phase = "continuous"
                for vec in population:
                    send(params_from(vec, frozen_cats))
                continue

            # re-open found nothing better -> converge
            done = True
            verify_pending = True
            log("[CMA] RE-OPEN no improvement - CONVERGED, error:", current_error)
            for _ in range(CMA_POPULATION):
                send(current_parameters)
            continue


        # ---- STAGE B: score renders, drive CMA one generation ----
        if len(paths) != len(population):
            log("[CMA] ERROR: expected", len(population),
                "paths, got", len(paths))
            continue

        fitnesses = score_paths(paths)
        es.tell(population, fitnesses)
        log("[CMA] sigma:", es.sigma)

        best_index = int(np.argmin(fitnesses))
        best_error = fitnesses[best_index]

        # save THIS generation's best as a recallable variation
        save_patch(params_from(population[best_index], frozen_cats), best_error)

        if current_error is None or best_error < current_error:
            current_parameters = params_from(population[best_index], frozen_cats)
            current_error = best_error
            stale = 0
            log("[CMA] NEW BEST error:", current_error)
        else:
            stale += 1
            log("[CMA] no improvement", stale, "/", STALE_LIMIT,
                "- best stays", current_error)

        # Stage B stalled. Before giving up, RE-OPEN the categoricals: sweep them
        # around the current-best continuous to escape a wrong-frozen oscillator.
        if stale >= STALE_LIMIT or es.stop():
            if reopen_count < REOPEN_LIMIT:
                reopen_count += 1
                reopen_cont = np.array([current_parameters[n] for n in CONTINUOUS])
                reopen_cats = list(frozen_cats)
                reopen_start_cats = tuple(frozen_cats)
                reopen_base_err = current_error
                reopen_head = 0
                phase = phase_reopen
                reopen_configs = head_sweep_batch(reopen_cats, reopen_head, CMA_POPULATION)
                log("[CMA] RE-OPEN", reopen_count, "/", REOPEN_LIMIT,
                    "- sweeping", CATEGORICAL[reopen_head], "| best error:", current_error)
                for cfg in reopen_configs:
                    send(params_from(reopen_cont, cfg))
                continue

            # out of re-opens: apply the best patch to every track and stop.
            done = True
            verify_pending = True
            log("[CMA] CONVERGED - applying best, error:", current_error)
            for _ in range(CMA_POPULATION):
                send(current_parameters)
            continue

        # next generation: ask N continuous vectors, send all N at once
        population = es.ask()
        log("[CMA] sending batch of", len(population))
        for vec in population:
            send(params_from(vec, frozen_cats))

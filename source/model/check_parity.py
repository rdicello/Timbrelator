"""
check_parity.py - compare the PyTorch/librosa pipeline (variations.py) against
timbre.onnx fed by a hand-rolled numpy STFT (the same algorithm the JS uses).

Run from Audio Recreator/Models:
    venv/bin/python onnx/check_parity.py file1.wav file2.wav ...
Also writes onnx/parity_fixture.json (file paths + expected outputs) so the JS
side can be checked against the same numbers.
"""
import json
import sys
from pathlib import Path

import librosa
import numpy as np
import onnxruntime as ort
import torch

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from model import SynthCNN  # noqa: E402

SR, N_FFT, HOP = 44100, 4096, 512


def ref_mel(audio):  # identical to variations.get_mel after loading
    mel = librosa.feature.melspectrogram(y=audio, sr=SR, n_fft=N_FFT, hop_length=HOP, n_mels=256)
    mel = librosa.power_to_db(mel, ref=np.max)
    if mel.shape[1] < 200:
        mel = np.pad(mel, ((0, 0), (0, 200 - mel.shape[1])), constant_values=-80)
    else:
        mel = mel[:, :200]
    return np.clip((mel.astype(np.float32) + 80) / 80, 0, 1)


def numpy_power(audio):  # what stft.js does
    x = np.pad(audio.astype(np.float32), N_FFT // 2)            # center=True, zeros
    n_frames = 1 + (len(x) - N_FFT) // HOP
    win = (0.5 - 0.5 * np.cos(2 * np.pi * np.arange(N_FFT) / N_FFT)).astype(np.float32)
    frames = np.stack([x[t * HOP:t * HOP + N_FFT] * win for t in range(n_frames)])
    spec = np.fft.rfft(frames.astype(np.float64), axis=1)
    return (np.abs(spec) ** 2).T.astype(np.float32)               # [2049, T]


def main(paths):
    ck = torch.load(HERE.parent / "best.pth", map_location="cpu")
    s = ck["schema"]
    model = SynthCNN(len(s["continuous"]), s["category_sizes"])
    model.load_state_dict(ck["model"])
    model.eval()
    sess = ort.InferenceSession(str(HERE / "timbre.onnx"))

    worst = 0.0
    all_match = True
    fixture = []
    for p in paths:
        audio, _ = librosa.load(p, sr=SR, mono=True)
        with torch.no_grad():
            c_ref, cats_ref = model(torch.from_numpy(ref_mel(audio))[None, None])
        c_ref = c_ref[0].numpy()
        top_ref = [int(h[0].argmax()) for h in cats_ref]

        out = sess.run(None, {"power": numpy_power(audio)})
        c_onx = out[0][0]
        top_onx = [int(h[0].argmax()) for h in out[1:]]

        d = float(np.abs(c_ref - c_onx).max())
        worst = max(worst, d)
        match = top_ref == top_onx
        all_match &= match
        print(f"{Path(p).name:28s} {len(audio) / SR:5.2f}s  max|dcont|={d:.2e}  "
              f"cats ref={top_ref} onnx={top_onx} {'OK' if match else 'MISMATCH'}")
        fixture.append({"path": str(Path(p).resolve()), "continuous": c_ref.tolist(), "cats": top_ref})

    (HERE / "parity_fixture.json").write_text(json.dumps(fixture))
    print(f"\nworst continuous diff: {worst:.2e}   categorical argmax all match: {all_match}")


if __name__ == "__main__":
    main(sys.argv[1:])

"""
export_onnx.py - convert best.pth into a self-contained timbre.onnx.

The ONNX graph takes a POWER spectrogram |STFT|^2 of shape [2049, T]
(n_fft=4096, hop=512, hann, center=True, zero-padded - exactly what librosa
0.11 does) and runs everything after that:

    mel filterbank (librosa slaney, baked in as a constant)
    power_to_db(ref=max, amin=1e-10, top_db=80)
    pad (-80) / trim to 200 frames
    (x + 80) / 80, clip 0..1
    SynthCNN -> continuous [1,16] (sigmoid), 4 categorical logit heads

The STFT itself is done in JS (simple FFT) so the model file stays small and
doesn't depend on onnxruntime-web supporting the STFT op.

Run from Audio Recreator/Models:
    venv/bin/python onnx/export_onnx.py
"""
import json
import sys
from pathlib import Path

import librosa
import numpy as np
import torch
import torch.nn as nn

HERE = Path(__file__).resolve().parent
MODELS = HERE.parent
sys.path.insert(0, str(MODELS))
from model import SynthCNN  # noqa: E402

SR, N_FFT, HOP, N_MELS, WIDTH = 44100, 4096, 512, 256, 200


class FullPipeline(nn.Module):
    def __init__(self, cnn):
        super().__init__()
        self.cnn = cnn
        mel_fb = librosa.filters.mel(sr=SR, n_fft=N_FFT, n_mels=N_MELS)
        self.register_buffer("mel_fb", torch.from_numpy(mel_fb.astype(np.float32)))

    def forward(self, power):                       # power: [2049, T]
        mel = self.mel_fb @ power                   # [256, T]
        db = 10.0 * torch.log10(torch.clamp(mel, min=1e-10))
        db = db - 10.0 * torch.log10(torch.clamp(mel.max(), min=1e-10))
        db = torch.maximum(db, db.max() - 80.0)
        filler = torch.full((N_MELS, WIDTH), -80.0, dtype=db.dtype)
        db = torch.cat([db, filler], dim=1)[:, :WIDTH]   # pad/trim to 200
        db = db.reshape(N_MELS, WIDTH)              # pin static shape for the CNN
        x = torch.clamp((db + 80.0) / 80.0, 0.0, 1.0)
        cont, cats = self.cnn(x.unsqueeze(0).unsqueeze(0))
        return (cont, *cats)


def main():
    ck = torch.load(MODELS / "best.pth", map_location="cpu")
    schema = ck["schema"]
    cnn = SynthCNN(len(schema["continuous"]), schema["category_sizes"])
    cnn.load_state_dict(ck["model"])
    cnn.eval()
    pipe = FullPipeline(cnn).eval()

    n_cat = len(schema["category_sizes"])
    out_names = ["continuous"] + [f"cat{i}" for i in range(n_cat)]
    example = torch.rand(N_FFT // 2 + 1, 180)

    onnx_path = HERE / "timbre.onnx"
    torch.onnx.export(
        pipe, (example,), str(onnx_path),
        input_names=["power"], output_names=out_names,
        dynamic_axes={"power": {1: "frames"}},
        opset_version=17, dynamo=False,
    )

    # schema travels with the model so JS knows param names / head sizes
    meta = {
        "continuous": schema["continuous"],
        "categorical": schema["categorical"],
        "category_sizes": schema["category_sizes"],
        "sr": SR, "n_fft": N_FFT, "hop": HOP,
    }
    (HERE / "timbre_schema.json").write_text(json.dumps(meta, indent=2))
    print("wrote", onnx_path, f"({onnx_path.stat().st_size / 1e6:.1f} MB)")


if __name__ == "__main__":
    main()

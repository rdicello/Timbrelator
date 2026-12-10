"""
make_fp16_weights.py - store timbre.onnx's large weights as float16 and cast
them back to float32 at load. Halves the file; all math still runs in float32
(works on every onnxruntime backend, incl. wasm).
    venv/bin/python onnx/make_fp16_weights.py
"""
from pathlib import Path
import numpy as np
import onnx
from onnx import helper, numpy_helper, TensorProto

HERE = Path(__file__).resolve().parent
m = onnx.load(str(HERE / "timbre.onnx"))
g = m.graph
new_inits, casts = [], []
for init in list(g.initializer):
    arr = numpy_helper.to_array(init)
    if arr.dtype == np.float32 and arr.size >= 1024:
        half = numpy_helper.from_array(arr.astype(np.float16), init.name + "_fp16")
        new_inits.append(half)
        casts.append(helper.make_node("Cast", [half.name], [init.name], to=TensorProto.FLOAT))
        g.initializer.remove(init)
g.initializer.extend(new_inits)
for c in reversed(casts):
    g.node.insert(0, c)
onnx.checker.check_model(m)
out = HERE / "timbre_fp16w.onnx"
onnx.save(m, str(out))
print("wrote", out, f"({out.stat().st_size / 1e6:.1f} MB), converted {len(casts)} weights")

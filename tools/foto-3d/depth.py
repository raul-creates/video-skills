"""Depth map for one photo with Depth Anything V2 Small (Apache-2.0), CPU.
Usage: python depth.py photo.jpg depth.onnx out_depth.png
The ONNX file ships inside the npm package img-auto-parallax (models/depth-anything-v2-small-q4f16.onnx)."""
import sys, numpy as np, onnxruntime as ort
from PIL import Image
src, model, out = sys.argv[1:4]
im = Image.open(src).convert('RGB'); W, H = im.size
s = ort.InferenceSession(model, providers=['CPUExecutionProvider'])
inp = s.get_inputs()[0]
w = 518 if W <= H else int(round(W / H * 518 / 14)) * 14
h = int(round(H / W * w / 14)) * 14
x = np.asarray(im.resize((w, h), Image.BICUBIC), dtype=np.float32) / 255.
x = ((x - [0.485, 0.456, 0.406]) / [0.229, 0.224, 0.225]).transpose(2, 0, 1)[None].astype(np.float32)
d = s.run(None, {inp.name: x})[0].squeeze().astype(np.float32)
d = (d - d.min()) / (d.max() - d.min())
Image.fromarray((d * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC).save(out)

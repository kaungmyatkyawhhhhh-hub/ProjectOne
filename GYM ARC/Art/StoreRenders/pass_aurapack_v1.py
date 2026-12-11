# AURA PACK pass art from the real aura shots (A8_*, the store aura cards' own raws): the 5 pack auras side by side, the
# middle one biggest, on a transparent square (the PASSES card draws its own tinted face + glow behind the art).
#   python pass_aurapack_v1.py -> out7/pass_AuraPack.png
import sys, os, numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from compose_v7 import layer, OUT
from cards_v8 import layer_body
S = 1024
ORDER = [("BloodMoon", 0.12, 0.58), ("Neon", 0.88, 0.58), ("Void", 0.31, 0.70), ("Galaxy", 0.69, 0.70), ("Inferno", 0.5, 0.84)]

def cut(n):
    a = np.asarray(layer_body("A8_" + n))[..., 3] > 128
    ys, xs = np.where(a)
    cx = (xs.min() + xs.max()) // 2
    fig = layer("A8_" + n, "full34")
    w = 520
    f = fig.crop((cx - w // 2, ys.min() - 30, cx + w // 2, ys.min() - 30 + 700))
    # soft edges: the aura light fades out before the crop's sides and top (no hard rectangle)
    a = np.asarray(f).astype(np.float32)
    yy, xx = np.mgrid[0:a.shape[0], 0:a.shape[1]].astype(np.float32)
    fx = np.clip(np.minimum(xx, a.shape[1] - 1 - xx) / 110, 0, 1)
    fy = np.clip(yy / 60, 0, 1)
    body = np.asarray(layer_body("A8_" + n).crop((cx - w // 2, ys.min() - 30, cx + w // 2, ys.min() - 30 + 700))).astype(np.float32)[..., 3] / 255
    m = np.maximum(fx * fy, body)
    a[..., 3] *= m
    return Image.fromarray(a.astype(np.uint8), "RGBA")

out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
for n, x, sc in ORDER:
    f = cut(n)
    h = int(S * 0.98 * sc); w = int(f.width * h / f.height)
    f = f.resize((w, h), Image.LANCZOS)
    out.alpha_composite(f, (int(S * x - w / 2), S - h - 10))
out.save(f"{OUT}/pass_AuraPack.png")
print("ok")

# Aura portrait matte (7 Dec 2026, store-design worker).
# Studio captures of the SAME frozen frame (aura particles TimeScale 0) on a black and a white backdrop, plus the two
# empty backdrop plates (subject moved away). alpha = 1 - (W - B) / (Wplate - Bplate); colour = (B - (1-alpha)*Bplate) / alpha.
# usage: python -I matte.py <name>   (reads raw/<name>_b.jpg, raw/<name>_w.jpg, raw/plate_b.jpg, raw/plate_w.jpg; writes out/<name>.png 512x512)
import sys
import numpy as np
from PIL import Image
name = sys.argv[1]
ld = lambda p: np.asarray(Image.open(p).convert("RGB")).astype(np.float32)
B, W, PB, PW = ld(f"raw/{name}_b.jpg"), ld(f"raw/{name}_w.jpg"), ld("raw/plate_b.jpg"), ld("raw/plate_w.jpg")
span = np.maximum((PW - PB).mean(axis=2), 30)
a = np.clip(1 - (W - B).mean(axis=2) / span, 0, 1)
a = np.clip((a - 0.06) / 0.94, 0, 1)  # jpeg noise on the empty backdrop
s = np.maximum(a, 0.02)[..., None]
rgb = np.clip((B - (1 - a)[..., None] * PB) / s, 0, 255)
im = Image.fromarray(np.dstack([rgb, a * 255]).astype(np.uint8), "RGBA")
# crop: a square around the body and its aura (camera is fixed for every aura)
cx, top, size = 677, 120, 680
im = im.crop((cx - size // 2, top, cx + size // 2, top + size)).resize((512, 512), Image.LANCZOS)
im.save(f"out/{name}.png")
print("out", name)

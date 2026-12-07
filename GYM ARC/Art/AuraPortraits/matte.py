# Aura portrait matte (7 Dec 2026, store-design worker).
# Two Studio captures of the SAME frozen frame (particles TimeScale 0): one on a pure black backdrop, one on pure white.
# alpha = 1 - (white - black) / 255 ; colour = black / alpha. Gives a transparent PNG with the soft aura edges kept.
# usage: python -I matte.py <black.jpg> <white.jpg> <out.png> <cx> <cy> <size>   (crop square centred on cx,cy; output 512)
import sys
import numpy as np
from PIL import Image

b_path, w_path, out, cx, cy, size = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5]), int(sys.argv[6])
B = np.asarray(Image.open(b_path).convert("RGB")).astype(np.float32)
W = np.asarray(Image.open(w_path).convert("RGB")).astype(np.float32)
diff = (W - B).mean(axis=2)
a = np.clip(1.0 - diff / 255.0, 0, 1)
a[a < 0.04] = 0  # jpeg noise on the empty backdrop
safe = np.maximum(a, 1e-3)[..., None]
rgb = np.clip(B / safe, 0, 255)
rgba = np.dstack([rgb, a * 255]).astype(np.uint8)
im = Image.fromarray(rgba, "RGBA")
h = size // 2
im = im.crop((cx - h, cy - h, cx + h, cy + h)).resize((512, 512), Image.LANCZOS)
im.save(out)
print(out, im.size)

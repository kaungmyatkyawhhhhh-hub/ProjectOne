# 7 Dec 2026 (owner: "more contrast and saturation and brightness ... like the 2nd one"): re-grade the North Star card art.
# Contrast + brightness on everything; saturation mainly on the background (reds/greens/gold), skin protected.
import sys, colorsys, numpy as np
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
a = np.asarray(Image.open(src).convert("RGB")).astype(np.float32) / 255
a = np.clip(a * 1.07 + 0.012, 0, 1)                      # brightness
a = np.clip(0.5 + (a - 0.5) * 1.16, 0, 1)                # contrast
mx, mn = a.max(-1), a.min(-1)
d = np.maximum(mx - mn, 1e-5)
r, g, b = a[..., 0], a[..., 1], a[..., 2]
h = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) / 6
sat = d / np.maximum(mx, 1e-5)
skin = np.clip(1 - np.abs(h - 0.075) / 0.04, 0, 1) * np.clip((mx - 0.45) / 0.2, 0, 1) * np.clip((0.75 - sat) / 0.2, 0, 1)
k = (1.22 + 0.25 * (1 - np.clip(sat * 1.6, 0, 1))) * (1 - skin) + 1.04 * skin
lum = (a * [0.299, 0.587, 0.114]).sum(-1)
a = np.clip(lum[..., None] + (a - lum[..., None]) * k[..., None], 0, 1)
hi = np.clip((lum - 0.78) / 0.22, 0, 1)[..., None]       # hotter highlights
a = np.clip(a + hi * np.array([0.06, 0.04, 0.0]), 0, 1)
Image.fromarray((a * 255 + 0.5).astype(np.uint8)).save(dst)

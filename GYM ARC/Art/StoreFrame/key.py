# Key the flat magenta out of a ChatGPT asset (store frame / header plaque) -> transparent PNG, cropped to content.
# python key.py raw/frame.png out/frame.png
import sys, numpy as np
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
im = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
r, g, b = im[..., 0], im[..., 1], im[..., 2]
# magenta-ness: high R and B, low G
m = np.clip(((r + b) / 2 - g - 60) / 120, 0, 1)
alpha = 1 - m
# despill: pull magenta tint out of the soft edge
spill = np.minimum(r, b) - g
fix = np.clip(spill, 0, None) * (m > 0.02)
r2 = r - fix * 0.8; b2 = b - fix * 0.8
out = np.dstack([np.clip(r2, 0, 255), g, np.clip(b2, 0, 255), alpha * 255]).astype(np.uint8)
img = Image.fromarray(out, "RGBA")
bbox = img.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
img = img.crop(bbox)
img.save(dst)
print(dst, img.size, bbox)

# Warm "late-afternoon" grade + gentle vignette for loading art (reviewers: midday light looked cold/matte).
import sys
import numpy as np
from PIL import Image, ImageEnhance
src, dst = sys.argv[1], sys.argv[2]
im = Image.open(src).convert("RGB")
im = ImageEnhance.Color(im).enhance(1.10)
im = ImageEnhance.Contrast(im).enhance(1.05)
a = np.asarray(im).astype(np.float32) / 255
lum = a.mean(axis=2, keepdims=True)
warm = np.array([1.05, 1.015, 0.94], np.float32)  # warm the highlights more than the shadows
a = a * (1 + (warm - 1) * lum)
h, w = a.shape[:2]
yy, xx = np.mgrid[0:h, 0:w]
r = np.sqrt(((xx - w / 2) / (w / 2)) ** 2 + ((yy - h / 2) / (h / 2)) ** 2) / np.sqrt(2)
a = a * (1 - 0.18 * np.clip(r - 0.35, 0, 1) ** 1.5)[..., None]
Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8)).save(dst)
print("graded", dst)

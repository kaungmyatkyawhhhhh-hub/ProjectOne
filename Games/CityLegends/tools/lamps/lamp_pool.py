"""The light pool under a street lamp (24 Dec 2026, client/LampPools.lua): white with alpha, 256 px, a broad soft middle
that falls to 0 before the edge. The same both ways round (a Beam may turn it), a rounded oval, never a square.
Pools overlap: a pool is OVERLAP x the distance to the next lamp long, so between two lamps the two tails add up.
Writes imports/ui_pack/lamp_pool.png and prints how even the road is between two lamps.
Run: python tools/lamps/lamp_pool.py [preview.png]"""
import os
import sys
import numpy as np
from PIL import Image

N, CORE, EDGE, POWER, OVERLAP = 256, 0.42, 0.97, 2.4, 1.35


def fall(r):
    """1 in the middle, a cosine tail from CORE to EDGE, a slightly brighter heart under the lamp"""
    t = np.clip((r - CORE) / (EDGE - CORE), 0, 1)
    return (0.5 + 0.5 * np.cos(np.pi * t)) * (0.86 + 0.14 * np.exp(-(r / 0.28) ** 2))


def alpha(x, y):
    return fall((np.abs(x) ** POWER + np.abs(y) ** POWER) ** (1 / POWER))


c = (np.arange(N) + 0.5) / N * 2 - 1
X, Y = np.meshgrid(c, c)
A = np.round(alpha(X, Y) * 255).astype(np.uint8)
assert A[0].max() == 0 and A[:, 0].max() == 0 and A[N // 2, N // 2] > 245
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
out = os.path.normpath(os.path.join(root, "imports", "ui_pack", "lamp_pool.png"))
Image.fromarray(np.dstack([np.full_like(A, 255)] * 3 + [A]), "RGBA").save(out)
print(out, os.path.getsize(out), "bytes")

for gap in (105, 130, 160):
    half = np.clip(OVERLAP * gap, 110, 215) / 2
    s = np.linspace(0, gap, 200)
    line = sum(alpha((s - k * gap) / half, np.zeros_like(s)) for k in (-1, 0, 1, 2))
    print("lamps %d apart, pool %d long: darkest spot is %.0f%% of the brightest" % (gap, half * 2, 100 * line.min() / line.max()))

if len(sys.argv) > 1:  # a picture from the driving camera: a straight road, lamps 105 apart on both kerbs (staggered)
    W, H, fov, cam = 1280, 720, 70, 11.0
    f = H / 2 / np.tan(np.radians(fov / 2))
    px, py = np.meshgrid(np.arange(W) - W / 2, np.arange(H) - H / 2 + 40)
    z = np.where(py > 0.5, cam * f / np.maximum(py, 0.5), 1e9)
    x = px * z / f
    lit = np.zeros_like(z)
    for k in range(-1, 8):
        for lane, shift in ((-18, 0), (18, 40)):
            at = k * 105 + shift
            d = np.clip((700 - at) / 270, 0, 1)
            lit += 0.25 * d * alpha((z - at) / 70, (x - lane) / 30)
    base = np.where(z < 1e8, 26.0, 8.0)[..., None] * np.array([1, 1, 1.0])
    img = base + (lit * 255)[..., None] * np.array([250, 246, 238]) / 255
    for lane in (-12, 0, 12):  # painted dashes, to see that they stay readable
        dash = (np.abs(x - lane) < 0.35) & (z % 24 < 10) & (z < 1000)
        img[dash] += 60
    Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(sys.argv[1])

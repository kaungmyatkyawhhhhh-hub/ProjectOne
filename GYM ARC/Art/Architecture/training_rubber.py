"""GYM ARC training rubber islands (15 Dec 2026). ChatGPT T48/T49: 4 x 4-stud rubber tiles, seams 0.025, R .92.
GA_GymRubberTile's dark colour map rendered the islands pure black next to the new GA_PorcelainTile, so this map is
near-neutral (mean ~0.75) and the Part colour (#34363B / #2B2D31) sets the shade. Fine dark fleck at ~2x base only, faint
per-tile tone, soft wear; 16 studs = 4 x 4 tiles. GA_TrainingRubber, base Rubber."""
import os
import numpy as np
from PIL import Image
N = 1024; out = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'maps')
KF = np.fft.fftfreq(N); YY, XX = np.mgrid[0:N, 0:N].astype(float)
def blur(a, s):
    g = np.exp(-2 * np.pi ** 2 * ((s * KF[:, None]) ** 2 + (s * KF[None, :]) ** 2)); return np.real(np.fft.ifft2(np.fft.fft2(a) * g))
def noise(rng, s):
    g = blur(rng.standard_normal((N, N)), s); return (g - g.mean()) / g.std()
def groove(c, p, w):
    d = np.abs(((c + p / 2) % p) - p / 2); return np.clip(1 - (d - w / 2) / 1.0, 0, 1)
def nmap(h, k):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * .5 * k; dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * .5 * k
    n = np.dstack([-dx, dy, np.ones_like(h)]); n /= np.linalg.norm(n, axis=2, keepdims=True); return ((n * .5 + .5) * 255).astype(np.uint8)
rng = np.random.default_rng(4801)
tile = (XX // 256) + 4 * (YY // 256); tone = np.zeros((N, N))
for k in range(16): tone[tile == k] = rng.normal(0, 0.02)
j = np.maximum(groove(XX, 256, 2.5), groove(YY, 256, 2.5))
fleck = (rng.random((N, N)) < 0.13).astype(float); fleck = np.clip(blur(fleck, 0.6) * 2.2, 0, 1)
v = 0.74 + tone + 0.05 * fleck + 0.012 * noise(rng, 30) - 0.30 * j
h = -1.2 * j + 0.25 * fleck + 0.1 * noise(rng, 1.2)
r = 0.92 - 0.04 * fleck
sv = lambda n, a, m: Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8) if a.dtype != np.uint8 else a, m).save(os.path.join(out, n))
sv('training_rubber_color.png', np.dstack([v, v, v]), 'RGB'); sv('training_rubber_normal.png', nmap(h, 1.8), 'RGB'); sv('training_rubber_roughness.png', r, 'L')
print('mean %.3f' % v.mean())

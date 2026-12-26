"""Concrete for the flyovers (26 Dec 2026): the kerb texture showed dark blotches like camouflage on a big wall.
    python bridge_concrete.py <out dir>         -> YgnBridge_C/N/R.png, 1024 px, tileable, made for 28 studs a tile, seeded, all our own.
    python bridge_concrete.py <out dir> kerb    -> YgnKerb2_C/N/R.png for 12 studs a tile: same concrete, no streaks and no pour lines, neutral grey,
                                                   mean 0.878 like the old kerb picture so the part colours stay right.
Calm light grey: broad soft clouds, fine grain, small pores, a few soft rain streaks from the top, two faint pour lines. No panels."""
import os, sys
import numpy as np
from PIL import Image
N = 1024
KERB = len(sys.argv) > 2 and sys.argv[2] == 'kerb'
NAME = 'YgnKerb2' if KERB else 'YgnBridge'
r = np.random.default_rng(26)
fy, fx = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N, indexing='ij')


def cloud(lo, hi, p=1.0, ax=1.0, ay=1.0):
    """tileable noise with waves between lo and hi per tile; ax, ay stretch it"""
    f = np.hypot(fx * ax, fy * ay)
    a = np.where((f >= lo) & (f <= hi), 1 / np.maximum(f, 1) ** p, 0)
    g = np.fft.ifft2(np.fft.fft2(r.standard_normal((N, N))) * a).real
    return g / g.std()


def soft(a, s):
    return np.fft.ifft2(np.fft.fft2(a) * np.exp(-(fx ** 2 + fy ** 2) / (2 * (N / (2 * np.pi * s)) ** 2))).real


L = np.full((N, N), 0.735)
L += (0.006 if KERB else 0.012) * cloud(1, 6, 1.2) + 0.010 * cloud(6, 40, 1.0) + 0.012 * cloud(60, 400, 0.4)
streak = np.clip(cloud(3, 60, 0.8, 1.0, 9.0) - 0.9, 0, None)              # long down, narrow across
L -= (0 if KERB else 0.020) * streak * np.clip(0.6 + 0.4 * cloud(1, 4, 1.0), 0, 1.5)
H = 0.25 * cloud(30, 400, 0.6)
yy = np.arange(N)[:, None]
for y, k in () if KERB else ((190, 1.0), (640, 0.7)):                                     # where one day's pour met the next: a wavy hair line
    c = y + 2.5 * soft(r.standard_normal((N, N)), 40)[0] / 0.01 * 0.02
    d = np.abs(yy - c)
    L -= 0.035 * k * np.exp(-(d / 1.6) ** 2) + 0.010 * k * np.exp(-(d / 9) ** 2)
    H -= 3.0 * k * np.exp(-(d / 1.6) ** 2)
pore = np.zeros((N, N))
for x, y, s in zip(r.integers(0, N, 900), r.integers(0, N, 900), r.uniform(0.7, 1.9, 900)):
    q = int(np.ceil(s * 3))
    a, b = np.meshgrid(np.arange(-q, q + 1), np.arange(-q, q + 1))
    np.maximum.at(pore, ((y + b) % N, (x + a) % N), np.exp(-(a * a + b * b) / (s * s)))
L -= 0.075 * pore
H -= 2.2 * pore
C = np.stack([L + 0.878 - L.mean()] * 3, 2) if KERB else np.stack([L * 1.0, L * 0.988, L * 0.962], 2)
gx, gy = np.roll(H, -1, 1) - np.roll(H, 1, 1), np.roll(H, -1, 0) - np.roll(H, 1, 0)
n = np.stack([-gx * 0.08, gy * 0.08, np.ones_like(H)], 2)      # 0.22 sparkled at night where a lamp grazes the wall
n /= np.linalg.norm(n, axis=2, keepdims=True)
R = np.clip(0.93 + 0.02 * cloud(4, 80, 0.8) + 0.05 * pore, 0, 1)
d = sys.argv[1]
os.makedirs(d, exist_ok=True)
Image.fromarray(np.clip(C * 255 + r.uniform(-.5, .5, C.shape), 0, 255).round().astype(np.uint8)).save(os.path.join(d, NAME + '_C.png'))
Image.fromarray(((n * .5 + .5) * 255).round().astype(np.uint8)).save(os.path.join(d, NAME + '_N.png'))
Image.fromarray((R * 255).round().astype(np.uint8)).convert('RGB').save(os.path.join(d, NAME + '_R.png'))
print('mean', C.mean().round(3), 'spread', L.std().round(4))

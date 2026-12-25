"""fx_pictures.py: our own small effect pictures (26 Dec 2026): a hot spark streak, a broken-glass shard and a rubber mark.
  python tools/fx_pictures.py -> imports/sync/fx/{spark,shard,rubber,streak,rain}.png"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
O = os.path.join(os.path.dirname(__file__), '..', 'imports', 'sync', 'fx'); os.makedirs(O, exist_ok=True)
rng = np.random.default_rng(7)
# spark: a thin upright streak (VelocityParallel lays it along its flight), white-hot head at the top, thinning tail
N = 128; y, x = np.mgrid[0:N, 0:N] / (N - 1.0)
w = .012 + .035 * (1 - y); a = np.exp(-((x - .5) / w) ** 2) * np.clip((1 - y) * 1.15, 0, 1) ** .8 * np.clip(y / .05, 0, 1)
Image.fromarray(np.dstack([np.full((N, N, 3), 255, 'uint8'), np.uint8(a * 255)])).save(os.path.join(O, 'spark.png'))
# shard: an uneven four-sided bit of glass, bright edge, a clear glint
S = 512; im = Image.new('RGBA', (S, S)); d = ImageDraw.Draw(im); p = [(120, 380), (190, 96), (404, 170), (330, 420)]
d.polygon(p, fill=(150, 160, 164, 235)); d.polygon([p[0], p[1], (250, 300)], fill=(226, 234, 236, 245)); d.polygon([p[2], p[3], (262, 292)], fill=(92, 100, 106, 235))
d.line(p + [p[0]], fill=(255, 255, 255, 255), width=12); im.resize((128, 128), Image.LANCZOS).save(os.path.join(O, 'shard.png'))
# rubber: u across the tyre, v along it (tiles): soft shoulders, uneven tread ribs, nothing cut off hard
W, H = 64, 256; u = (np.arange(W) + .5) / W
side = np.clip(np.minimum(u, 1 - u) / .2, 0, 1); side = side * side * (3 - 2 * side)
rib = 1 - .42 * sum(np.exp(-((u - c) / .018) ** 2) for c in (.3, .5, .7))
f = np.fft.fft2(rng.standard_normal((H, W))); ky = np.abs(np.fft.fftfreq(H) * H)[:, None]; kx = np.abs(np.fft.fftfreq(W) * W)[None]
n = np.real(np.fft.ifft2(f * np.exp(-(ky / 5) ** 2 - (kx / 14) ** 2))); n = (n - n.mean()) / n.std()
a = np.clip(side * rib * (.86 + .13 * n), 0, 1)
Image.fromarray(np.dstack([np.full((H, W, 3), (16, 16, 18), 'uint8'), np.uint8(a * 255)])).save(os.path.join(O, 'rubber.png'))
# streak: a lamp mirrored in a wet road, along the picture's height: soft everywhere, broken into short bright dashes by the stones
W, H = 64, 512; u = (np.arange(W) + .5) / W * 2 - 1; v = (np.arange(H) + .5) / H
f = np.fft.fft2(rng.standard_normal((H, W))); ky = np.abs(np.fft.fftfreq(H) * H)[:, None]; kx = np.abs(np.fft.fftfreq(W) * W)[None]
n = np.real(np.fft.ifft2(f * np.exp(-(ky / 60) ** 2 - (kx / 3) ** 2))); n = (n - n.mean()) / n.std()
a = np.exp(-(u[None] / (.34 + .10 * n)) ** 2) * np.sin(np.pi * v)[:, None] ** .8 * np.clip(.72 + .26 * n, 0, 1) * np.clip((1 - np.abs(u)) / .15, 0, 1)[None]
Image.fromarray(np.dstack([np.full((H, W, 3), 255, 'uint8'), np.uint8(np.clip(a, 0, 1) * 255)])).save(os.path.join(O, 'streak.png'))
# rain: seven hair-thin drops of uneven length in ONE picture: dense rain from few particles
N = 256; y, x = np.mgrid[0:N, 0:N] + .5; a = np.zeros((N, N))
for k in range(7):
    cx, cy, half, w, s_ = 26 + 34 * k + rng.uniform(-9, 9), rng.uniform(80, 176), rng.uniform(38, 74), rng.uniform(1.1, 1.9), rng.uniform(.45, 1)
    t = np.clip(1 - np.abs(y - cy) / half, 0, 1); a = np.maximum(a, s_ * np.exp(-((x - cx) / w) ** 2) * t ** .7)
Image.fromarray(np.dstack([np.full((N, N, 3), 255, 'uint8'), np.uint8(np.clip(a, 0, 1) * 255)])).save(os.path.join(O, 'rain.png'))
s = Image.new('RGB', (840, 530), (40, 40, 42))
for k, f_ in enumerate(('spark', 'shard', 'rubber', 'streak', 'rain')):
    i = Image.open(os.path.join(O, f_ + '.png')); s.paste(i, (10 + 180 * k, 7), i)
s.save(os.path.join(O, '_sheet.jpg'))

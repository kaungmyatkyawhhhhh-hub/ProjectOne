"""wet_film.py (2 Jan 2027, owner: "the old one was realistic, its just that the patterns keep repeating and looks like a rug"): the strong
wet look again, but the picture now covers 15 studs instead of 5 (the stones are in it three times each way, the water film only once)
and Roblox turns every tile (MaterialPattern.Organic): no row to see.
  python tools/road_surface/wet_film.py -> imports/sync/wet/film_{color,normal,rough}.png"""
import os
import numpy as np
from PIL import Image
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
S = os.path.join(R, 'imports', 'road_surface'); O = os.path.join(R, 'imports', 'sync', 'wet')
N, K = 1024, 3
def load(n, mode):
    im = Image.open(os.path.join(S, n)).convert(mode)
    w = im.width; big = Image.new(mode, (w * K, w * K))
    for i in range(K * K): big.paste(im, (i % K * w, i // K * w))
    return np.asarray(big.resize((N, N), Image.LANCZOS), float)
c = load('asphalt_color.png', 'RGB'); n = load('asphalt_normal.png', 'RGB') / 127.5 - 1; rough = load('asphalt_roughness.png', 'L') / 255
rng = np.random.default_rng(7)
def noise(lo, hi, p):
    f = np.fft.fftfreq(N) * N; k = np.hypot(*np.meshgrid(f, f)); a = np.where((k >= lo) & (k <= hi), 1 / np.maximum(k, 1) ** p, 0)
    z = np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * a)); return (z - z.mean()) / z.std()
# water: no single big blot in it that would show as a mark in every tile (nothing wider than a fifth of the tile)
f = .75 * noise(5, 22, .5) + .65 * noise(22, 120, .9)
film = np.clip(f / 1.7 + .5, 0, 1); film = film * film * (3 - 2 * film)
low = np.asarray(Image.fromarray(np.uint8(np.clip(c.mean(-1), 0, 255))), float); low = (low - low.mean()) / low.std()
r = .40 - .28 * film + .05 * np.clip(low, -2, 2) * (1 - film) + .15 * (rough - rough.mean()) * (1 - film)
w = (.62 - .54 * film)[..., None]
m = np.concatenate([n[..., :2] * w, n[..., 2:]], -1); m /= np.linalg.norm(m, axis=-1, keepdims=True)
c = c.mean((0, 1)) + (c - c.mean((0, 1))) * (1 - .35 * film[..., None]); c *= (1 - .12 * (film - film.mean()))[..., None]
for name, a in (('color', c), ('normal', (m + 1) * 127.5), ('rough', np.clip(r, .07, 1) * 255)):
    Image.fromarray(np.uint8(np.clip(a, 0, 255))).save(os.path.join(O, 'film_%s.png' % name))
print('rough', r.min().round(2), r.mean().round(2), r.max().round(2))

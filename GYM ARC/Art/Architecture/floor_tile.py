"""GYM ARC public floor tile (15 Dec 2026, owner: "does the current textures like floor textures even fit? i dont think it does").
ChatGPT T47: large-format public floor tile, 4 x 4 studs, #86827C, seams 0.035, R .65, subtle normal. Replaces the blotchy
GA_GymFloorTile on walkways. 16 studs per map = 4 x 4 tiles (64 px/stud), per-tile tone low, crisp 2 px grout,
faint fine speckle (porcelain), satin. No big soft blobs (skill lesson). GA_PorcelainTile, base Rubber (keeps footsteps)."""
import os
import numpy as np
from PIL import Image
N = 1024
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'maps')
KF = np.fft.fftfreq(N)
YY, XX = np.mgrid[0:N, 0:N].astype(float)
def blur(a, s):
    g = np.exp(-2 * np.pi ** 2 * ((s * KF[:, None]) ** 2 + (s * KF[None, :]) ** 2))
    return np.real(np.fft.ifft2(np.fft.fft2(a) * g))
def noise(rng, s):
    g = blur(rng.standard_normal((N, N)), s); return (g - g.mean()) / g.std()
def groove(c, p, w):
    d = np.abs(((c + p / 2) % p) - p / 2); return np.clip(1 - (d - w / 2) / 1.0, 0, 1)
def nmap(h, k):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5 * k; dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5 * k
    n = np.dstack([-dx, dy, np.ones_like(h)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
    return ((n * 0.5 + 0.5) * 255).astype(np.uint8)
rng = np.random.default_rng(4701)
tile = (XX // 256) + 4 * (YY // 256)
tone = np.zeros((N, N))
for k in range(16): tone[tile == k] = rng.normal(0, 0.012)
j = np.maximum(groove(XX, 256, 2.2), groove(YY, 256, 2.2))
speck = noise(rng, 0.8)
veil = noise(rng, 22) * 0.006   # very faint stone-like cloud, small scale
v = 0.78 + tone + veil + 0.010 * speck - 0.22 * j
h = -1.4 * j + 0.04 * speck
r = 0.62 + 0.015 * speck + 0.25 * j
save = lambda n, a, m: Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8) if a.dtype != np.uint8 else a, m).save(os.path.join(out, n))
save('porcelain_tile_color.png', np.dstack([v, v, v]), 'RGB')
save('porcelain_tile_normal.png', nmap(h, 2.0), 'RGB')
save('porcelain_tile_roughness.png', r, 'L')
print('mean %.3f' % v.mean())
im = Image.open(os.path.join(out, 'porcelain_tile_color.png')).resize((512, 512))
t = Image.new('RGB', (1024, 1024)); [t.paste(im, (a, b)) for a in (0, 512) for b in (0, 512)]
t.save(os.path.join(os.path.dirname(out), 'preview_porcelain.jpg'), quality=85)

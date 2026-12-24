"""wet_floor.py (24 Dec 2026): the ground of the crate opening, wet dark concrete, our own tileable maps, 1024 x 1024 for 26 studs.
All from seeded noise, no photo in it.
  color: light grey (the part's Color makes it dark: so the ground is dark too before this picture has loaded), roughness: puddles 0.09, wet film 0.32, drier patches 0.55, normal: flat in the puddles
Also the box of lights that paint and glass mirror in the opening (a sky of our own, used only while the scene is up):
  studio_side 512 (all four sides), studio_up 512, studio_down 64: black, a square ring of soft light overhead and a low soft strip
Usage: python tools/market/container/wet_floor.py -> imports/market/*.png"""
import os
import numpy as np
from PIL import Image
G = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../..'); OUT = G + '/imports/market/'; N = 1024
rng = np.random.default_rng(24)
f = np.fft.fftfreq(N) * N; R = np.hypot(*np.meshgrid(f, f))
def noise(lo, hi, p):                                                                       # tileable: waves lo..hi per tile, 0..1
    a = np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * np.where((R >= lo) & (R <= hi), np.maximum(R, 1) ** -p, 0)).real
    return (np.argsort(np.argsort(a, axis=None)).reshape(N, N) / (N * N - 1)).astype('f4')  # flat spread: a threshold = a share of the ground
step = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
blur = lambda a, r: np.fft.ifft2(np.fft.fft2(a) * np.exp(-(R / r) ** 2)).real
pud = step(noise(1, 9, 1.4) + .10 * (noise(9, 60, 1.2) - .5), .76, .80)                    # about a fifth is puddles
damp = blur(step(noise(1, 14, 1.3), .25, .85), 60)
sand, blot = noise(90, 480, .35), noise(6, 60, 1.1); pit = step(noise(70, 260, .3), .985, .995) * (1 - pud)
crack = np.zeros((N, N), 'f4')                                                              # a few hairline cracks that run on over the tile's edge
for _ in range(5):
    x, y, d = rng.uniform(0, N), rng.uniform(0, N), rng.uniform(0, 6.283)
    for _ in range(int(rng.uniform(300, 700))):
        crack[int(y) % N, int(x) % N] = 1; d += rng.normal(0, .16); x += np.cos(d); y += np.sin(d)
crack = np.clip(blur(crack, 330) * 1.6, 0, 1)
col = 213 + (sand - .5) * 26 + (blot - .5) * 26 - 30 * damp - 60 * pit - 55 * crack; col = col * (1 - .22 * blur(pud, 200))
rough = .56 - .24 * damp + (sand - .5) * .10; rough = rough * (1 - pud) + .09 * pud
h = (sand * .5 + blot * 1.2 - 1.6 * pit - 1.4 * crack) * (1 - blur(pud, 200)) * .8
nx, ny = np.roll(h, 1, 1) - np.roll(h, -1, 1), np.roll(h, 1, 0) - np.roll(h, -1, 0); z = 1 / np.sqrt(nx * nx + ny * ny + 1)
nm = np.dstack([nx * z, -ny * z, z]) * 127.5 + 127.5
Image.fromarray(np.clip(np.dstack([col, col, col * 1.02]), 0, 255).astype('uint8')).save(OUT + 'floor_color.png')
Image.fromarray(np.clip(rough * 255, 0, 255).astype('uint8')).convert('RGB').save(OUT + 'floor_roughness.png')
Image.fromarray(np.clip(nm, 0, 255).astype('uint8')).save(OUT + 'floor_normal.png')
print('floor: color %.0f, roughness %.2f, puddles %.0f %%' % (col.mean(), rough.mean(), pud.mean() * 100))
# the dealer's studio (client/CarStudio): dry polished concrete, 512 x 512 for 26 studs. Faint clouds, no puddles, nearly flat
n512 = lambda a: a.reshape(N // 2, 2, N // 2, 2).mean((1, 3)); cloud, haze = n512(noise(2, 12, 1.5)), n512(noise(8, 70, 1.1)); fine = n512(noise(60, 240, .4))
c5 = 216 + (cloud - .5) * 34 + (haze - .5) * 18 + (fine - .5) * 12; r5 = .34 + (cloud - .5) * .12 + (haze - .5) * .10 + (fine - .5) * .05
h5 = haze * .12 + fine * .02; nx, ny = np.roll(h5, 1, 1) - np.roll(h5, -1, 1), np.roll(h5, 1, 0) - np.roll(h5, -1, 0); z = 1 / np.sqrt(nx * nx + ny * ny + 1)
Image.fromarray(np.clip(np.dstack([c5, c5, c5 * 1.01]), 0, 255).astype('uint8')).save(OUT + 'studiofloor_color.png')
Image.fromarray(np.clip(r5 * 255, 0, 255).astype('uint8')).convert('RGB').save(OUT + 'studiofloor_roughness.png')
Image.fromarray(np.clip(np.dstack([nx * z, -ny * z, z]) * 127.5 + 127.5, 0, 255).astype('uint8')).save(OUT + 'studiofloor_normal.png')
def light(x, y, z):                                                                         # the same on all four sides, so no face can be the wrong way round
    m = np.maximum(np.abs(x), np.abs(z)); q = m / np.maximum(y, 1e-6); up = y > 0
    ring = step(q, .50, .56) * (1 - step(q, .74, .80)) * up
    e = np.degrees(np.arctan2(y, np.hypot(x, z))); a = np.degrees(np.arctan2(np.minimum(np.abs(x), np.abs(z)), m))
    low = step(e, 21, 23.5) * (1 - step(e, 29, 32)) * (1 - step(a, 24, 34)) * .62
    return np.clip(ring + low + .10 * step(e, 8, 75) * up, 0, 1)
def face(n, kind):
    v, u = np.mgrid[0:n, 0:n]; u = (u + .5) / n * 2 - 1; v = 1 - (v + .5) / n * 2; o = np.ones_like(u)
    l = light(u, v, o) if kind == 'side' else light(u, o, v)
    a = 255 * l ** (1 / 2.2); return Image.fromarray(np.dstack([a, a * .985, a * .955]).astype('uint8'))
face(512, 'side').save(OUT + 'studio_side.png'); face(512, 'up').save(OUT + 'studio_up.png'); Image.new('RGB', (64, 64)).save(OUT + 'studio_down.png')

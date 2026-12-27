"""arc_art.py (27 Dec 2026): the glass picture of tools/cars/glass_film.py without its painted wiper arcs, and one wiper's arc on
its own. CarMoves.film puts the arc where this car's own wipers turn, as wide as its own blades.
  glass_plain.png 1024 x 512, wiper_arc.png 512 x 512 (the hinge in the middle, the blade lies to the right and turns up to the left)
  python tools/moves/arc_art.py [preview]"""
import os, sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
src = open(os.path.join(ROOT, 'tools/cars/glass_film.py'), encoding='utf8').read().split("\no = ")[0]
for a, b in (('veil + a + dust', 'veil + dust'), ('clean[py, px], .4, 1', 'clean[py, px], .7, .7')):
    assert src.count(a) == 1, a
    src = src.replace(a, b)
g = {}; exec(src, g)
OUT = os.path.join(ROOT, 'imports/sync/moves')
Image.fromarray(g['film'](1.6), 'RGBA').save(os.path.join(OUT, 'glass_plain.png'))
N = 512; y, x = np.mgrid[0:N, 0:N]; X, Y = (x + .5 - N / 2) / (N / 2), -(y + .5 - N / 2) / (N / 2)
d, t = np.hypot(X, Y), np.degrees(np.arctan2(Y, X)); r = np.random.default_rng(7)
blot = gaussian_filter(r.standard_normal((N, N)), 40); blot /= blot.std()
E = .985                                                                    # the blade's tip (a hair inside the picture)
edge = np.exp(-((d - E) / .006) ** 2) * .045                                # the line where the rubber ends
wave = np.sin(d * 230 + 2.5 * blot)                                         # tracks along the way of the blade
a = edge + np.where(d < E, .007 * (wave > .55), 0) * np.clip((d - .3) / .15, 0, 1)
side = np.exp(-((t - 85) / 1.1) ** 2) * .02 * (d < E) * np.clip((d - .35) / .2, 0, 1)    # water pushed off at the turn
a = (gaussian_filter(a, .6) * np.clip(.7 + .35 * blot, .15, 1.3) * np.clip((t + 1) / 3, 0, 1) * np.clip((87 - t) / 4, 0, 1) + side) * 1.6
a = np.clip(a + r.uniform(-.5, .5, a.shape) / 255 * (a > .002), 0, 1); a[(d > .999)] = 0
Image.fromarray(np.stack([np.full((N, N), c, 'u1') for c in (238, 240, 240)] + [np.round(a * 255).astype('u1')], -1), 'RGBA').save(os.path.join(OUT, 'wiper_arc.png'))
if 'preview' in sys.argv:                                                   # every car's glass as the driver sees it, arcs four times as strong
    import re
    s = open(os.path.join(ROOT, 'src/client/CarMovesData.lua'), encoding='utf8').read()
    print(len(re.findall(r'Wiper\d = ', s)), 'wipers', a.max(), a.mean())

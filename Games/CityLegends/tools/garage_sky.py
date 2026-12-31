"""garage_sky.py (31 Dec 2026): the upgrade garage as a sky picture, so the paint mirrors its ceiling tubes (Roblox paint mirrors only the
sky). The room of client/Workshop.lua (56 x 46 half, 26 high), seen from 3 studs over the floor. Two sides, as the room is the same turned round.
(Tubes 3 x as wide and walls brighter than built: a sky can not be brighter than white, so thin ones were lost in dark paint.)
    python tools/garage_sky.py   -> imports/sync/garage_sky/{up,dn,ft,rt}.png"""
import os
import numpy as np
from PIL import Image
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "imports", "sync", "garage_sky")
os.makedirs(OUT, exist_ok=True)
RW, RD, RH, EYE, N, SS = 56., 46., 26., 3., 512, 3
n = N * SS
a = (np.arange(n) + .5) / n * 2 - 1
U, V = np.meshgrid(a, -a)          # U right, V up
one = np.ones_like(U)
FACES = {"ft": (U, V, -one), "rt": (one, V, U), "up": (-V * 0 + U, one, V), "dn": (U, -one, -V)}
def shade(d):
    x, y, z = d
    eps = 1e-6
    t = np.minimum(np.minimum(RW / np.maximum(abs(x), eps), RD / np.maximum(abs(z), eps)),
                   np.where(y > 0, (RH - EYE) / np.maximum(y, eps), EYE / np.maximum(-y, eps)))
    px, py, pz = x * t, y * t + EYE, z * t
    ceil, floor = py > RH - .01, py < .01
    c = np.zeros(x.shape + (3,))
    w = 34 + 92 * np.clip(py / RH, 0, 1) ** 1.3                       # walls: brighter towards the lamps
    c[:] = (w * 1.0)[..., None] * np.array([1.0, .97, .93])
    band = (py < 6) & ~floor
    c[band] *= .8
    c[(abs(py - 6.1) < .22)] = (80, 16, 18)
    c[ceil] = (11, 11, 12)
    c[floor] = (17, 17, 19)
    lit = np.zeros(x.shape)
    for z0 in (-24, 0, 24):
        for x0 in (-30, 0, 30):
            dx, dz = np.maximum(abs(px - x0) - 12, 0), np.maximum(abs(pz - z0) - 2.6, 0)
            r = np.hypot(dx, dz)
            lit = np.maximum(lit, np.where(ceil, np.where(r == 0, 1, .30 * np.exp(-r / 3.5)), 0))
    c = c + (np.array([255, 246, 230]) - c) * np.clip(lit, 0, 1)[..., None]
    return c
for k, d in FACES.items():
    im = Image.fromarray(np.clip(shade(d), 0, 255).astype(np.uint8)).resize((N, N), Image.BOX)
    im.save(os.path.join(OUT, k + ".png"))

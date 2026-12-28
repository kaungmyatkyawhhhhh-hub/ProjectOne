"""facade_maps.py (28 Dec 2026): two tileable materials for the big glass towers and malls, made here (seeded, no photo).
  glass: tinted mirror glass in upright panes 5 studs wide; each pane leans up to 1.2 degrees and differs a little in tone, so
         the sky breaks from pane to pane the way it does on a real curtain wall. Metalness 1: the part's Color is the mirror tint.
  panel: white painted metal panels 5 studs wide: thin dark joints, a tone per panel, faint rain streaks.
Only upright joints: floors of the real models do not sit on a tile grid. 40 studs a tile. -> imports/sync/facade/*.png"""
import os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
OUT = 'imports/sync/facade'; N = 512; P = 8; r = np.random.default_rng(28)
x = np.arange(N); pane = x * P // N; u = (x * P / N) % 1; edge = np.minimum(u, 1 - u) * N / P      # pixels to the joint
def save(n, a): Image.fromarray(np.clip(np.round(a), 0, 255).astype('u1')).save(f'{OUT}/{n}.png')
def rows(v): return np.repeat(np.asarray(v, float)[None], N, 0)
def normal(nx, ny): nz = np.sqrt(1 - nx ** 2 - ny ** 2); return np.stack([nx, ny, nz], -1) * 127.5 + 127.5
def noise(sy, sx): f = gaussian_filter(r.standard_normal((N, N)), (sy, sx), mode='wrap'); return f / f.std()
# glass
tone = r.uniform(.84, 1, P)[pane]; tx = np.radians(r.uniform(-1.2, 1.2, P))[pane]; ty = np.radians(r.uniform(-1.0, 1.0, P))[pane]
c = rows(tone)[..., None] * np.array([246, 250, 255.]); save('glass_c', c)
w = noise(60, 22) * .0022                                    # float glass is never quite flat
save('glass_n', normal(rows(tx) + w, rows(ty) + np.roll(w, 90, 1)))
save('glass_r', np.full((N, N), 14.) + np.clip(noise(40, 10), 0, 3) * 5); save('glass_m', np.full((N, N), 255.))
# panel
t = rows(r.uniform(.955, 1, P)[pane]); joint = rows(np.clip(1 - edge / 1.3, 0, 1)); soft = rows(np.exp(-edge / 5))
streak = np.clip(noise(70, 1.6), 0, 3) * .016 + np.clip(noise(26, 26), -1, 2) * .012
k = t * (1 - streak) * (1 - .05 * soft) * (1 - .55 * joint)
save('panel_c', k[..., None] * np.array([248, 246, 240.]))
d = np.where(u < .5, 1, -1) * np.exp(-edge / 1.6) * .35; save('panel_n', normal(rows(d) * -1 + noise(30, 30) * .004, noise(30, 30) * .004))
save('panel_r', 96 + noise(24, 24) * 9 + streak * 500 + joint * 80)

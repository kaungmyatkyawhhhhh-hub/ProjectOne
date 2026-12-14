# GYM ARC body v7 (Silver's Gym study): GEOMETRY = ~12 big Blocky-style masses per side (rounded boxes,
# crisp creases between them). DETAIL = painted: every small muscle of v6 (sdf/build_sdf_body.py) becomes a
# soft dark separation line on the surface + darker big creases (baked into vertex colour, later a texture).
# Units studs, -y = front, +z up, T-pose giant. Usage (from BodyMid): python sdf/build_big_masses.py [voxel] [sizes.json]
import sys, json, re, numpy as np
from scipy import ndimage, sparse
from skimage import measure

VOX = float(sys.argv[1]) if len(sys.argv) > 1 else 0.03
SIZE = json.load(open(sys.argv[2])) if len(sys.argv) > 2 else {}
BOUND = np.array([[-5.0, 5.0], [-2.5, 2.5], [0.45, 9.8]])
nx, ny, nz = [int(round((b[1] - b[0]) / VOX)) + 1 for b in BOUND]
gx, gy, gz = [BOUND[i, 0] + np.arange(n) * VOX for i, n in enumerate((nx, ny, nz))]
FIELD = np.full((nx, ny, nz), 1.0, np.float32)
MASSES = []


def sz(ids):
    return float(np.mean([SIZE.get(i, 1.0) for i in ids]))


def box(name, ids, c, h, p=3.0, k=0.05, mirror=True):
    """rounded box (superellipsoid) centre c, half extents h, exponent p; joined with smooth-min k."""
    s = sz(ids)
    for side in ((1, -1) if mirror else (1,)):
        C = np.array(c, float) * [side, 1, 1]; H = np.array(h, float) * s
        MASSES.append((f'{name}_{"L" if side > 0 else "R"}' if mirror else name, ids, C, H, p))
        lo, hi = C - H - k - 2 * VOX, C + H + k + 2 * VOX
        sl = [slice(*np.clip(np.searchsorted(g, [l, u]), 0, len(g))) for g, l, u in zip((gx, gy, gz), lo, hi)]
        X, Y, Z = np.meshgrid(gx[sl[0]] - C[0], gy[sl[1]] - C[1], gz[sl[2]] - C[2], indexing='ij')
        n = (np.abs(X / H[0]) ** p + np.abs(Y / H[1]) ** p + np.abs(Z / H[2]) ** p) ** (1 / p)
        d = ((n - 1) * H.min()).astype(np.float32)
        f = FIELD[sl[0], sl[1], sl[2]]
        hh = np.clip(0.5 + 0.5 * (f - d) / k, 0, 1)
        FIELD[sl[0], sl[1], sl[2]] = f * (1 - hh) + d * hh - k * hh * (1 - hh)


# ---- trunk (soft joins: one torso with a V-taper) ----
box('Chest', ['Core'], (0, .15, 7.85), (2.05, 1.5, 1.2), 3.2, .3, False)
box('Waist', ['Obliques'], (0, -.1, 5.95), (1.55, 1.3, 1.05), 3.2, .3, False)
box('Pelvis', ['Glutes'], (0, .12, 4.6), (2.0, 1.3, .72), 3.0, .25, False)
box('Neck', ['Traps'], (0, .2, 9.35), (.66, .62, .5), 2.6, .12, False)
# ---- big masses (crisp creases) ----
box('Pec', ['UpperChest', 'MidChest'], (1.12, -1.25, 8.05), (1.12, .55, .78), 2.7, .05)
box('Trap', ['Traps'], (.95, .55, 9.12), (1.1, .78, .48), 2.5, .07)
box('Delt', ['FrontDelts', 'SideDelts', 'RearDelts'], (2.78, .05, 8.6), (.98, 1.15, .95), 2.6, .05)
box('UpperArm', ['Biceps', 'Triceps'], (3.12, .05, 7.95), (.72, .86, 1.04), 3.0, .05)
box('Forearm', ['Forearms'], (4.28, .0, 7.95), (.74, .8, 1.0), 3.0, .05)
box('Lat', ['Lats', 'Rhomboids'], (1.7, .8, 7.05), (.75, .6, 1.15), 2.7, .13)
box('UpperBack', ['Rhomboids', 'RearDelts'], (1.05, 1.25, 8.1), (.95, .5, .75), 2.6, .08)
box('LowerBack', ['LowerBack'], (0, .9, 5.9), (.95, .32, .85), 2.8, .15, False)
box('AbsPack', ['Abs'], (0, -1.15, 6.15), (.82, .35, 1.0), 3.4, .05, False)
box('Glute', ['Glutes'], (.95, 1.0, 4.5), (.9, .6, .66), 2.6, .05)
box('Quad', ['Quads'], (1.3, -.25, 3.7), (1.2, 1.25, 1.05), 3.0, .06)
box('Hamstring', ['Hamstrings'], (1.3, .62, 3.55), (1.0, .7, .9), 2.6, .05)
box('Knee', ['Quads'], (1.3, -.05, 2.55), (.92, .98, .5), 3.0, .22)
box('Calf', ['Calves'], (1.3, .18, 1.62), (1.18, 1.08, .86), 3.0, .05)
box('Ankle', ['Calves'], (1.3, .0, .7), (.82, .82, .38), 3.0, .2)
print('grid', nx, ny, nz, 'masses', len(MASSES))

F = ndimage.gaussian_filter(FIELD, 0.6)
v, f, _, _ = measure.marching_cubes(F, 0.0, spacing=(VOX, VOX, VOX))
v = v + BOUND[:, 0]
# Taubin smoothing (no shrink)
e = np.vstack([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]); n = len(v)
W = sparse.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)).tocsr(); W = ((W + W.T) > 0).astype(float)
deg = np.asarray(W.sum(1)).ravel(); deg[deg == 0] = 1
for _ in range(4):
    for c in (.45, -.47): v = v + c * (W @ v / deg[:, None] - v)

# ---- painted detail ----
# 1) big creases: where two masses are (almost) equally close
dm = np.stack([((np.abs((v - C) / H) ** p).sum(1) ** (1 / p) - 1) * H.min() for _, _, C, H, p in MASSES], 1)
ds = np.sort(dm, 1)
crease = np.clip(1 - (ds[:, 1] - ds[:, 0]) / 0.16, 0, 1) ** 2
# 2) small-muscle separation lines: Voronoi edges of the v6 muscle eggs on this surface
SMALL = []
src = open('sdf/build_sdf_body.py', encoding='utf-8').read()
body = src[src.index('# ---------------- chest'):src.index("print('grid'")]
FWD, BACK, Z3 = (0, -1, 0), (0, 1, 0), (0, 0, 1)


def egg(name, gid, a, b, r1, r2, t0=.5, hint=(0, 0, 1), p=2.2, k=.05, mirror=True):
    for side in ((1, -1) if mirror else (1,)):
        A = np.array(a, float) * [side, 1, 1]; B = np.array(b, float) * [side, 1, 1]; Hh = np.array(hint, float) * [side, 1, 1]
        L = np.linalg.norm(B - A); u = (B - A) / L; e1 = Hh - Hh.dot(u) * u; e1 /= np.linalg.norm(e1); e2 = np.cross(u, e1)
        SMALL.append((name, gid, A + u * L * t0, u, e1, e2, L * t0, L * (1 - t0), r1, r2))


exec(body)
ns = []
for _, _, C, u, e1, e2, la, lb, r1, r2 in SMALL:
    q = v - C; s = q @ u; ax = np.where(s < 0, s / la, s / lb)
    ns.append(np.sqrt(ax ** 2 + (q @ e1 / r1) ** 2 + (q @ e2 / r2) ** 2))
ns = np.stack(ns, 1); o = np.argsort(ns, 1)[:, :2]
n1 = np.take_along_axis(ns, o[:, :1], 1)[:, 0]; n2 = np.take_along_axis(ns, o[:, 1:2], 1)[:, 0]
line = np.clip(1 - (n2 - n1) / (0.14 * n1 + 0.05), 0, 1) ** 1.3
line *= np.clip(1.6 - n1 / 1.6, 0, 1)            # fade far from any muscle
belly = np.clip(1 - n1, 0, 1) * (1 - line)
owner = o[:, 0]
skin = np.array([.80, .47, .33]); dark = np.array([.42, .19, .11])
col = skin[None] * (1 + .07 * belly[:, None])
col = col * (1 - .55 * line[:, None]) + dark[None] * (.42 * line[:, None]) * 0
col = col * (1 - .5 * crease[:, None]) + dark[None] * .5 * crease[:, None] * .6
col = np.clip(col, 0, 1)
np.save('sdf/v7_color.npy', col.astype(np.float32))
np.save('sdf/v7_owner.npy', owner.astype(np.int16))
json.dump([(s[0], s[1]) for s in SMALL], open('sdf/v7_small_muscles.json', 'w'))
with open('sdf/v7_body.obj', 'w') as fo:
    fo.write(''.join(f'v {a:.4f} {b:.4f} {c:.4f}\n' for a, b, c in v))
    fo.write(''.join(f'f {a} {c} {b}\n' for a, b, c in f + 1))
X, Y, Zg = np.meshgrid(gx, gy, gz, indexing='ij')
waist = 5.15 - 0.12 * np.clip(-Y, 0, None); leg = 3.05 + 0.48 * np.abs(X) + 0.1 * np.clip(Y, 0, None)
BR = np.maximum.reduce([F - 0.05, Zg - waist, leg - Zg]).astype(np.float32)
bv, bf, _, _ = measure.marching_cubes(BR, 0.0, spacing=(VOX, VOX, VOX)); bv += BOUND[:, 0]
with open('sdf/v7_briefs.obj', 'w') as fo:
    fo.write(''.join(f'v {a:.4f} {b:.4f} {c:.4f}\n' for a, b, c in bv))
    fo.write(''.join(f'f {a} {c} {b}\n' for a, b, c in bf + 1))
print('body', len(v), 'verts', len(f), 'faces; small muscles painted', len(SMALL), '; briefs', len(bf))

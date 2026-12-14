# GYM ARC body from SDF muscles (ChatGPT recipe 4): every muscle = its own asymmetric superellipsoid "egg",
# joined with a small polynomial smooth-min so real creases stay. Core volumes blend softly underneath.
# Briefs = separate shell (body inflated 0.045, cut by waistband + leg openings).
# Units: studs. +x = character's left/right (mirrored), -y = FRONT, +z up. T-pose giant (sheet: sheets/gymarc_giant_tpose_v1.png).
# Usage (from BodyMid): python sdf/build_sdf_body.py [voxel=0.025] [sizes.json]
# Each muscle carries its GAME id (18 stats + Serratus) so stats can scale it independently (uneven training).
import sys, json, numpy as np
from scipy import ndimage, sparse
from skimage import measure

VOX = float(sys.argv[1]) if len(sys.argv) > 1 else 0.025
SIZE = json.load(open(sys.argv[2])) if len(sys.argv) > 2 else {}
BOUND = np.array([[-5.0, 5.0], [-2.5, 2.5], [0.45, 9.75]])
nx, ny, nz = [int(round((b[1] - b[0]) / VOX)) + 1 for b in BOUND]
gx = BOUND[0, 0] + np.arange(nx) * VOX; gy = BOUND[1, 0] + np.arange(ny) * VOX; gz = BOUND[2, 0] + np.arange(nz) * VOX
FIELD = np.full((nx, ny, nz), 1.0, np.float32)
OWNER = np.full((nx, ny, nz), -1, np.int16)
NAMES = []
KMUL = 1.6


def V(*a): return np.array(a, float)


def egg(name, gid, a, b, r1, r2, t0=0.5, hint=(0, 0, 1), p=2.2, k=0.05, mirror=True):
    """belly between a..b, cross radii r1 (along hint, made perpendicular to the axis) and r2."""
    s = SIZE.get(gid, 1.0)
    for side in ((1, -1) if mirror else (1,)):
        A = V(*a) * [side, 1, 1]; B = V(*b) * [side, 1, 1]; H = V(*hint) * [side, 1, 1]
        _egg(f'{name}_{"L" if side > 0 else "R"}' if mirror else name, gid, A, B, r1 * s, r2 * s, t0, H, p, k)


def _egg(name, gid, A, B, r1, r2, t0, H, p, k):
    k = k * KMUL if gid != 'Core' else k
    L = np.linalg.norm(B - A); u = (B - A) / L
    e1 = H - H.dot(u) * u
    if np.linalg.norm(e1) < 1e-6: e1 = np.cross(u, [1, 0, 0])
    e1 /= np.linalg.norm(e1); e2 = np.cross(u, e1)
    C = A + u * L * t0; la, lb = L * t0, L * (1 - t0)
    pad = max(r1, r2) + k + VOX * 2
    lo = np.minimum(A, B) - pad; hi = np.maximum(A, B) + pad
    ix = slice(*np.clip(np.searchsorted(gx, [lo[0], hi[0]]), 0, nx))
    iy = slice(*np.clip(np.searchsorted(gy, [lo[1], hi[1]]), 0, ny))
    iz = slice(*np.clip(np.searchsorted(gz, [lo[2], hi[2]]), 0, nz))
    X, Y, Z = np.meshgrid(gx[ix] - C[0], gy[iy] - C[1], gz[iz] - C[2], indexing='ij')
    s = X * u[0] + Y * u[1] + Z * u[2]
    q1 = X * e1[0] + Y * e1[1] + Z * e1[2]
    q2 = X * e2[0] + Y * e2[1] + Z * e2[2]
    ax = np.where(s < 0, s / la, s / lb)
    n = (np.abs(ax) ** p + np.abs(q1 / r1) ** p + np.abs(q2 / r2) ** p) ** (1 / p)
    d = ((n - 1) * min(r1, r2, la, lb)).astype(np.float32)
    f = FIELD[ix, iy, iz]
    h = np.clip(0.5 + 0.5 * (f - d) / k, 0, 1)
    FIELD[ix, iy, iz] = f * (1 - h) + d * h - k * h * (1 - h)
    idx = len(NAMES); NAMES.append((name, gid))
    o = OWNER[ix, iy, iz]; o[d < np.minimum(f, 0.03)] = idx; OWNER[ix, iy, iz] = o


Z3 = (0, 0, 1); FWD = (0, -1, 0); BACK = (0, 1, 0)
# ---------------- core (soft blends, under the muscles) ----------------
egg('Ribcage', 'Core', (0, .15, 9.05), (0, .15, 6.3), 1.55, 1.95, .42, FWD, 2.2, .3, False)
egg('Abdomen', 'Core', (0, -.2, 7.1), (0, -.15, 4.8), 1.2, 1.42, .5, FWD, 2.3, .3, False)
egg('Pelvis', 'Core', (-1.95, .1, 4.6), (1.95, .1, 4.6), .8, 1.15, .5, Z3, 2.3, .3, False)
egg('Neck', 'Core', (0, .2, 8.9), (0, .15, 9.8), .66, .66, .5, FWD, 2.4, .15, False)
egg('ShoulderGirdle', 'Core', (.2, .3, 8.7), (2.55, .2, 8.4), .62, .75, .5, Z3, 2.2, .25)
egg('UpperArmCore', 'Core', (2.2, .05, 8.05), (3.7, .05, 8.0), .78, .72, .5, Z3, 2.2, .2)
egg('ForearmCore', 'Core', (3.5, .02, 8.0), (5.0, .02, 7.92), .78, .7, .4, Z3, 2.2, .2)
egg('ThighCore', 'Core', (1.15, .0, 4.7), (1.25, .0, 2.5), 1.15, 1.0, .5, FWD, 2.3, .25)
egg('KneeCore', 'Core', (1.25, -.05, 3.0), (1.28, -.05, 2.1), .85, .8, .5, FWD, 2.2, .2)
egg('ShinCore', 'Core', (1.28, .1, 2.45), (1.3, .05, .45), .78, .72, .4, FWD, 2.2, .2)
# ---------------- chest ----------------
egg('PecClavicular', 'UpperChest', (.28, -1.35, 8.6), (2.5, -1.0, 8.65), .45, .5, .45, Z3, 2.3, .07)
egg('PecSternal', 'MidChest', (.28, -1.35, 7.85), (2.6, -.9, 8.25), .78, .66, .4, Z3, 2.3, .07)
egg('PecCostal', 'MidChest', (.35, -1.3, 7.2), (2.35, -.85, 7.75), .4, .5, .4, Z3, 2.2, .07)
for i, z in enumerate((7.25, 6.95, 6.65, 6.35)):
    egg(f'Serratus{i}', 'Serratus', (1.5, -.95, z), (1.95, -.45, z + .22), .14, .12, .45, (.5, -1, 0), 2.3, .05)
# ---------------- shoulders ----------------
egg('DeltFront', 'FrontDelts', (2.2, -.85, 8.85), (3.3, -.7, 8.05), .5, .56, .4, (0, -1, .3), 2.1, .075)
egg('DeltSide', 'SideDelts', (2.4, .05, 9.2), (3.4, .02, 8.35), .56, .68, .4, (.3, 0, 1), 2.1, .075)
egg('DeltRear', 'RearDelts', (2.2, .95, 8.85), (3.3, .75, 8.05), .48, .52, .4, (0, 1, .3), 2.1, .075)
egg('Infraspinatus', 'RearDelts', (1.1, 1.5, 8.4), (2.1, 1.2, 8.0), .22, .5, .45, BACK, 2.6, .07)
# ---------------- arms ----------------
egg('BicepsLong', 'Biceps', (2.55, -.45, 8.05), (3.55, -.3, 7.95), .52, .45, .55, (0, -1, .2), 2.1, .07)
egg('BicepsShort', 'Biceps', (2.55, -.45, 7.6), (3.5, -.3, 7.72), .45, .4, .55, (0, -1, -.3), 2.1, .07)
egg('Brachialis', 'Biceps', (2.95, -.15, 7.45), (3.62, -.2, 7.65), .35, .4, .5, (0, -.5, -1), 2.1, .06)
egg('TricepsLong', 'Triceps', (2.35, .4, 7.45), (3.5, .35, 7.65), .55, .5, .45, (0, .5, -1), 2.1, .07)
egg('TricepsLateral', 'Triceps', (2.5, .6, 8.1), (3.4, .5, 7.9), .45, .45, .4, (0, 1, .2), 2.1, .07)
egg('TricepsMedial', 'Triceps', (2.9, .45, 7.3), (3.58, .35, 7.6), .3, .35, .5, (0, .3, -1), 2.1, .06)
egg('Brachioradialis', 'Forearms', (3.45, -.35, 8.35), (4.9, -.25, 8.1), .48, .45, .3, (0, -.4, 1), 2.1, .07)
egg('ForearmExtensors', 'Forearms', (3.6, .35, 8.4), (4.95, .25, 8.15), .45, .42, .35, (0, .6, 1), 2.1, .07)
egg('ForearmFlexors', 'Forearms', (3.6, -.3, 7.45), (4.95, -.2, 7.55), .5, .48, .3, (0, -.5, -1), 2.1, .07)
egg('FlexorUlnaris', 'Forearms', (3.6, .35, 7.45), (4.95, .25, 7.55), .42, .4, .3, (0, .5, -1), 2.1, .07)
# ---------------- back ----------------
egg('TrapUpper', 'Traps', (.3, .55, 9.45), (2.2, .45, 9.0), .38, .55, .3, (0, .3, 1), 2.2, .08)
egg('TrapMid', 'Traps', (.2, 1.55, 8.65), (1.9, 1.35, 8.7), .35, .45, .4, BACK, 2.1, .075)
egg('TrapLower', 'Traps', (.25, 1.55, 8.3), (.9, 1.4, 7.1), .25, .4, .35, BACK, 2.1, .07)
egg('Rhomboid', 'Rhomboids', (.35, 1.5, 8.4), (1.3, 1.4, 7.8), .28, .35, .5, BACK, 2.1, .07)
egg('TeresMajor', 'Lats', (1.65, 1.35, 7.8), (2.45, .9, 8.0), .24, .3, .5, BACK, 2.4, .06)
egg('LatUpper', 'Lats', (1.75, 1.3, 7.7), (1.0, 1.05, 5.75), .34, .85, .3, (.35, 1, 0), 2.3, .075)
egg('LatFlare', 'Lats', (2.1, .55, 7.55), (1.45, .55, 6.0), .32, .6, .35, (1, .4, 0), 2.3, .075)
egg('Erector', 'LowerBack', (.4, .72, 6.9), (.42, .78, 4.95), .28, .34, .6, BACK, 2.2, .065)
# ---------------- core muscles ----------------
for i, z in enumerate((6.85, 6.3, 5.75)):
    egg(f'Abs{i}', 'Abs', (.1, -1.18, z), (.66, -1.18, z), .25 - .01 * i, .2, .5, Z3, 2.8, .04)
egg('AbsLower', 'Abs', (.1, -1.12, 5.3), (.6, -1.1, 5.25), .22, .18, .5, Z3, 2.6, .04)
egg('ObliqueExt', 'Obliques', (1.25, -.75, 6.9), (1.05, -.85, 5.0), .38, .5, .4, (1, -.5, 0), 2.1, .075)
egg('ObliqueFlank', 'Obliques', (1.45, -.2, 5.65), (1.2, -.6, 4.95), .3, .35, .5, (1, -.3, 0), 2.1, .07)
# ---------------- hips + legs ----------------
egg('GluteMax', 'Glutes', (.35, 1.05, 4.95), (1.75, .85, 3.95), .6, .75, .45, BACK, 2.1, .08)
egg('GluteMed', 'Glutes', (1.2, .6, 5.35), (2.1, .3, 4.6), .4, .5, .45, (.6, .8, 0), 2.1, .075)
egg('TensorFasciae', 'Quads', (2.0, -.35, 4.75), (2.15, -.15, 4.05), .28, .3, .5, (1, -.3, 0), 2.1, .07)
egg('RectusFemoris', 'Quads', (1.2, -.75, 4.5), (1.22, -.8, 2.8), .5, .45, .5, FWD, 2.1, .075)
egg('VastusLateralis', 'Quads', (1.85, -.25, 4.3), (1.85, -.45, 2.7), .55, .6, .55, (1, -.5, 0), 2.1, .075)
egg('VastusMedialis', 'Quads', (.7, -.55, 3.6), (.88, -.75, 2.6), .45, .45, .7, (-.5, -1, 0), 2.1, .07)
egg('Sartorius', 'Quads', (1.85, -.8, 4.5), (.55, -.45, 2.6), .16, .2, .5, (-.3, -1, 0), 2.1, .04)
egg('Adductors', 'Quads', (.35, -.15, 4.25), (.75, 0, 2.9), .42, .5, .35, (-1, 0, 0), 2.1, .075)
egg('Gracilis', 'Quads', (.3, .2, 4.1), (.75, .25, 2.55), .2, .25, .5, (-1, 0, 0), 2.1, .05)
egg('BicepsFemoris', 'Hamstrings', (1.7, .75, 4.1), (1.75, .6, 2.55), .45, .45, .45, (.5, 1, 0), 2.1, .07)
egg('SemiMembranosus', 'Hamstrings', (.85, .8, 4.1), (.95, .6, 2.55), .45, .45, .5, (-.3, 1, 0), 2.1, .07)
egg('Patella', 'Quads', (1.25, -.85, 2.75), (1.25, -.85, 2.4), .25, .3, .5, FWD, 2.0, .05)
egg('GastrocMedial', 'Calves', (.95, .55, 2.4), (.9, .7, 1.3), .5, .55, .35, (-.5, 1, 0), 2.1, .07)
egg('GastrocLateral', 'Calves', (1.7, .5, 2.4), (1.7, .65, 1.4), .48, .6, .35, (.5, 1, 0), 2.1, .07)
egg('Soleus', 'Calves', (1.3, .6, 1.75), (1.3, .4, .8), .4, .8, .3, BACK, 2.1, .07)
egg('TibialisAnterior', 'Calves', (1.45, -.45, 2.35), (1.35, -.45, .9), .3, .28, .3, (.3, -1, 0), 2.1, .06)
egg('Peroneus', 'Calves', (2.0, -.1, 2.35), (1.85, -.05, 1.0), .3, .28, .35, (1, 0, 0), 2.1, .06)

print('grid', nx, ny, nz, 'muscles', len(NAMES))
F = ndimage.gaussian_filter(FIELD, 0.6)


def taubin(v, f, it=4, lam=.45, mu=-.47):
    n = len(v); e = np.vstack([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]])
    W = sparse.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)).tocsr()
    W = ((W + W.T) > 0).astype(float); deg = np.asarray(W.sum(1)).ravel(); deg[deg == 0] = 1
    for _ in range(it):
        for c in (lam, mu): v = v + c * (W @ v / deg[:, None] - v)
    return v


def mesh(field, fn, owner=None):
    v, f, _, _ = measure.marching_cubes(field, 0.0, spacing=(VOX, VOX, VOX))
    vi = np.clip(np.round(v / VOX).astype(int), 0, [nx - 1, ny - 1, nz - 1])
    v = taubin(v, f) + BOUND[:, 0]
    with open(fn, 'w') as o:
        o.write(''.join(f'v {a:.4f} {b:.4f} {c:.4f}\n' for a, b, c in v))
        o.write(''.join(f'f {a} {c} {b}\n' for a, b, c in f + 1))
    if owner is not None:
        ow = owner[vi[:, 0], vi[:, 1], vi[:, 2]]
        np.save(fn.replace('.obj', '_owner.npy'), ow)
    print(fn, len(v), 'verts', len(f), 'faces')


mesh(F, 'sdf/giant_body.obj', OWNER)
json.dump(NAMES, open('sdf/giant_muscles.json', 'w'))
X, Y, Zg = np.meshgrid(gx, gy, gz, indexing='ij')
waist = 5.15 - 0.12 * np.clip(-Y, 0, None)                      # front dips a little
leg = 3.05 + 0.48 * np.abs(X) + 0.1 * np.clip(Y, 0, None)       # leg openings rise to the hip
BR = np.maximum.reduce([F - 0.045, Zg - waist, leg - Zg]).astype(np.float32)
mesh(BR, 'sdf/giant_briefs.obj')

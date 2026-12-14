# GYM ARC final-stage giant v8: built to ChatGPT's paintover (sheets/gymarc_giant_paintover_v1.png).
# Lessons from v7 ("super trash"): masses must OVERLAP (each muscle a rounded egg pushing over its neighbour,
# crisp union, k small), the body must be TOP-HEAVY (arms+delts+traps a continuous wing 3 studs tall, pecs that
# overhang the abs, waist +-1.35), and the paint is warm orange skin with DEEP dark creases (cavity + mass-crease).
# Silhouette numbers measured from the paintover (front view, scaled to our 10.6-stud height).
# Units studs, -y = front, +z up, T-pose. Usage (from BodyMid): python sdf/build_paintover_v8.py [voxel] [sizes.json]
import sys, json, numpy as np
from scipy import ndimage, sparse
from skimage import measure

VOX = float(sys.argv[1]) if len(sys.argv) > 1 else 0.03
SIZE = json.load(open(sys.argv[2])) if len(sys.argv) > 2 else {}
BOUND = np.array([[-5.4, 5.4], [-2.7, 2.7], [0.45, 10.2]])
nx, ny, nz = [int(round((b[1] - b[0]) / VOX)) + 1 for b in BOUND]
gx, gy, gz = [BOUND[i, 0] + np.arange(n) * VOX for i, n in enumerate((nx, ny, nz))]
FIELD = np.full((nx, ny, nz), 1.0, np.float32)
MASSES = []


def rot(r):
    """r = (rx, ry, rz) degrees -> matrix world->local."""
    ax, ay, az = np.radians(r)
    Rx = np.array([[1, 0, 0], [0, np.cos(ax), -np.sin(ax)], [0, np.sin(ax), np.cos(ax)]])
    Ry = np.array([[np.cos(ay), 0, np.sin(ay)], [0, 1, 0], [-np.sin(ay), 0, np.cos(ay)]])
    Rz = np.array([[np.cos(az), -np.sin(az), 0], [np.sin(az), np.cos(az), 0], [0, 0, 1]])
    return (Rz @ Ry @ Rx).T


def sdist(L, H, p, tp, side):
    """superellipsoid distance in local coords L (3,...); tp = (a, b, t): half-size of axis a scaled by
    1 + t * (local axis b / H[b]) -> triangles/wedges (exploded sheet: lat, traps)."""
    Hs = [np.full(L[0].shape, H[i]) for i in range(3)]
    if tp:
        ax, bx, t = tp
        drv = np.clip(L[bx] / H[bx] * (side if bx == 0 else 1), -1, 1)
        Hs[ax] = H[ax] * np.maximum(1 + t * drv, .12)
    n = (np.abs(L[0] / Hs[0]) ** p + np.abs(L[1] / Hs[1]) ** p + np.abs(L[2] / Hs[2]) ** p) ** (1 / p)
    return (n - 1) * H.min()


def egg(name, ids, c, h, p=2.3, k=0.035, r=(0, 0, 0), mirror=True, tp=None):
    """superellipsoid muscle mass; k = smooth-min radius (small = crisp overlap crease)."""
    s = float(np.mean([SIZE.get(i, 1.0) for i in ids]))
    for side in ((1, -1) if mirror else (1,)):
        C = np.array(c, float) * [side, 1, 1]; H = np.array(h, float) * s
        R = rot((r[0], -r[1], -r[2]) if side < 0 else r)
        MASSES.append((f'{name}_{"L" if side > 0 else "R"}' if mirror else name, ids, C, H, p, R, tp, side))
        ext = np.abs(np.linalg.inv(R)) @ (H * (1 + (abs(tp[2]) if tp else 0)))
        lo, hi = C - ext - k - 2 * VOX, C + ext + k + 2 * VOX
        sl = [slice(*np.clip(np.searchsorted(g, [l, u]), 0, len(g))) for g, l, u in zip((gx, gy, gz), lo, hi)]
        X, Y, Z = np.meshgrid(gx[sl[0]] - C[0], gy[sl[1]] - C[1], gz[sl[2]] - C[2], indexing='ij')
        L = np.einsum('ij,jxyz->ixyz', R, np.stack([X, Y, Z]))
        d = sdist(L, H, p, tp, side).astype(np.float32)
        f = FIELD[sl[0], sl[1], sl[2]]
        hh = np.clip(0.5 + 0.5 * (f - d) / k, 0, 1)
        FIELD[sl[0], sl[1], sl[2]] = f * (1 - hh) + d * hh - k * hh * (1 - hh)


# ---- cores (soft) ----
egg('Ribcage', ['Core'], (0, .25, 7.7), (1.95, 1.4, 1.45), 2.6, .25, mirror=False)
egg('UpperBackDome', ['Traps', 'Rhomboids', 'Lats'], (0, .95, 8.0), (1.65, .95, 1.15), 2.4, .25, mirror=False)   # back as thick as the chest
egg('Waist', ['Obliques'], (0, .05, 5.55), (1.45, 1.05, 1.0), 2.6, .3, mirror=False)
egg('Pelvis', ['Glutes'], (0, .1, 4.5), (1.8, 1.15, .62), 2.8, .25, mirror=False)
egg('Neck', ['Traps'], (0, .3, 9.4), (.75, .6, .65), 2.4, .2, mirror=False)
# ---- traps: rise to the ears, diamond down the back ----
egg('TrapUpper', ['Traps'], (1.1, .6, 9.2), (1.4, 1.0, .7), 2.0, .18, (0, -16, 0))   # rounded hump, no flat ledge
egg('TrapMid', ['Traps', 'Rhomboids'], (.6, 1.68, 8.3), (.8, .46, 1.15), 2.5, .07, (0, 6, 0), tp=(0, 2, .3))   # flat diamond half
egg('TrapLower', ['Traps'], (.38, 1.52, 6.85), (.48, .4, 1.05), 2.5, .07, (0, 8, 0), tp=(0, 2, .45))   # triangle pointing down
# ---- chest: two shields that overhang the abs ----
egg('PecUpper', ['UpperChest'], (1.25, -1.05, 8.4), (1.3, .72, .65), 2.3, .08, (0, 8, 0))
egg('Pec', ['MidChest'], (1.35, -1.2, 7.8), (1.42, .8, 1.08), 2.25, .05, (0, -6, 0))
# ---- abs 4 rows + obliques + serratus ----
for i, z in enumerate((6.55, 6.05, 5.55, 5.08)):
    egg(f'Abs{i}', ['Abs'], (.42, -1.08 + .05 * i, z), (.4, .3, .25 - .01 * i), 2.4, .04)
egg('Oblique', ['Obliques'], (1.3, -.3, 5.6), (.45, .85, .8), 2.5, .12, (0, 10, 0))
for i, z in enumerate((7.05, 6.65, 6.25)):
    egg(f'Serratus{i}', ['Obliques'], (1.75 - .1 * i, -.6, z), (.3, .38, .2), 2.4, .06, (0, 20, 0))
# ---- back ----
egg('Lat', ['Lats'], (1.9, .85, 6.75), (.78, .62, 1.3), 2.4, .07, (0, 12, 0), tp=(0, 2, .5))   # triangle: wide under armpit, point at waist
egg('LatLower', ['Lats'], (1.25, 1.12, 5.95), (.52, .42, .9), 2.5, .08, (0, 18, 0))
egg('Infraspinatus', ['Rhomboids', 'RearDelts'], (1.6, 1.5, 7.9), (.75, .45, .58), 2.4, .05, (0, -25, 0))
egg('TeresMajor', ['Lats'], (2.1, 1.25, 7.5), (.65, .42, .36), 2.4, .05, (0, 30, 0))
egg('Erector', ['LowerBack'], (.42, 1.15, 5.7), (.38, .42, 1.3), 2.5, .06)
# ---- delts: three boulders ----
egg('DeltSide', ['SideDelts'], (2.95, .05, 8.6), (1.1, 1.0, 1.0), 2.3, .05)
egg('DeltFront', ['FrontDelts'], (2.4, -.75, 8.45), (.9, .65, .92), 2.3, .05, (0, -10, 0))
egg('DeltRear', ['RearDelts'], (2.4, .8, 8.5), (.9, .6, .9), 2.3, .05, (0, -10, 0))
# ---- upper arm ----
egg('Biceps', ['Biceps'], (3.75, -.4, 8.05), (.9, .65, .8), 2.3, .05)
egg('Brachialis', ['Biceps'], (4.15, -.15, 7.5), (.42, .55, .48), 2.4, .04)
egg('TricepsLong', ['Triceps'], (3.45, .25, 7.0), (1.1, .75, .85), 2.3, .05)
egg('TricepsLat', ['Triceps'], (3.75, .62, 7.75), (.75, .45, .62), 2.3, .04)
egg('UpperArmCore', ['Biceps', 'Triceps'], (3.6, 0, 7.7), (1.0, .78, .9), 2.6, .15)
# ---- forearm ----
egg('Brachioradialis', ['Forearms'], (4.6, -.25, 7.95), (.65, .62, .72), 2.3, .05)
egg('ForearmFlexor', ['Forearms'], (4.55, .15, 7.25), (.65, .7, .72), 2.3, .05)
egg('ForearmCore', ['Forearms'], (4.7, 0, 7.65), (.6, .72, .85), 2.6, .15)
egg('Wrist', ['Forearms'], (5.0, 0, 7.95), (.25, .55, .55), 2.6, .15)
# ---- hips / thighs ----
egg('Glute', ['Glutes'], (.85, .95, 4.35), (.9, .65, .75), 2.3, .05)
egg('ThighCore', ['Quads', 'Hamstrings'], (1.2, 0, 3.6), (.82, .78, 1.0), 2.5, .2)   # small core: heads must stand proud
egg('VastusLat', ['Quads'], (1.9, -.15, 3.45), (.62, .82, 1.05), 2.3, .06, (0, 6, 0))
egg('RectusFem', ['Quads'], (1.15, -.72, 3.7), (.62, .6, 1.05), 2.3, .06)
egg('VastusMed', ['Quads'], (.7, -.6, 2.95), (.52, .55, .6), 2.3, .04, tp=(0, 2, -.6))   # teardrop: fat at the knee
egg('Adductor', ['Quads'], (.55, .05, 3.75), (.5, .65, .85), 2.4, .08, tp=(0, 2, .6))
egg('BicepsFemoris', ['Hamstrings'], (1.62, .85, 3.4), (.52, .55, 1.1), 2.4, .05, (0, 6, 0))
egg('Semitendinosus', ['Hamstrings'], (.9, .85, 3.4), (.5, .55, 1.1), 2.4, .05, (0, -4, 0))
egg('Knee', ['Quads'], (1.22, -.1, 2.5), (.78, .78, .42), 2.8, .18)
# ---- calves ----
egg('ShinCore', ['Calves'], (1.22, 0, 1.45), (.82, .72, .95), 2.6, .18)
egg('GastrocLat', ['Calves'], (1.85, .45, 1.95), (.55, .62, .8), 2.3, .04, (0, 8, 0))
egg('Peroneus', ['Calves'], (1.95, -.2, 1.6), (.3, .36, .7), 2.4, .05)
egg('GastrocMed', ['Calves'], (.7, .45, 1.95), (.6, .66, .85), 2.3, .04, (0, -8, 0))
egg('Tibialis', ['Calves'], (1.5, -.62, 1.65), (.36, .38, .75), 2.4, .04)
egg('Ankle', ['Calves'], (1.25, 0, .7), (.72, .72, .35), 2.8, .2)
print('grid', nx, ny, nz, 'masses', len(MASSES))

F = ndimage.gaussian_filter(FIELD, 0.6)
v, f, _, _ = measure.marching_cubes(F, 0.0, spacing=(VOX, VOX, VOX))
v = v + BOUND[:, 0]
e = np.vstack([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]); n = len(v)
W = sparse.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)).tocsr(); W = ((W + W.T) > 0).astype(float)
deg = np.asarray(W.sum(1)).ravel(); deg[deg == 0] = 1
for _ in range(4):
    for c in (.45, -.47): v = v + c * (W @ v / deg[:, None] - v)

# ---- paint ----
# vertex normals
fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
vn = np.zeros_like(v); np.add.at(vn, f[:, 0], fn); np.add.at(vn, f[:, 1], fn); np.add.at(vn, f[:, 2], fn)
vn /= np.linalg.norm(vn, axis=1, keepdims=True) + 1e-9
# 1) cavity: smoothed mean-curvature sign (concave = dark), several scales
cav = np.zeros(n)
x = v.copy()
for it in range(24):
    x = W @ x / deg[:, None]
    if it in (3, 9, 23):
        cav += np.einsum('ij,ij->i', x - v, vn) * (1.0 if it == 3 else .6 if it == 9 else .35)
cav = np.clip(cav / 0.03, 0, 1) ** 1.2
# 2) mass creases: two masses almost equally close (seams where eggs overlap)
dm = np.stack([sdist(((v - C) @ R.T).T, H, p, tp, sd) for _, _, C, H, p, R, tp, sd in MASSES], 1)
ds = np.sort(dm, 1)
crease = np.clip(1 - (ds[:, 1] - ds[:, 0]) / 0.12, 0, 1) ** 1.5
owner = np.argmin(dm, 1)
# 3) belly highlight: how deep inside its own mass (centre of each egg lighter)
belly = np.clip(-ds[:, 0] / 0.25, 0, 1)
# 4) fibres: soft stripes across each mass's short axis, faint
fib = np.zeros(n)
for i, (_, _, C, H, p, R, tp, sd) in enumerate(MASSES):
    m = owner == i
    if not m.any(): continue
    L = (v[m] - C) @ R.T
    ax_long = int(np.argmax(H)); ax_short = [a for a in range(3) if a != ax_long]
    t = L[:, ax_short[0]] + .6 * L[:, ax_short[1]]
    fib[m] = (.5 + .5 * np.sin(t / .11 * np.pi)) ** 4
skin = np.array([.62, .19, .060])     # linear; sRGB ~ (206,120,68) = paintover mid skin
lite = np.array([.80, .32, .12])
dark = np.array([.10, .022, .007])    # sRGB ~ (90,40,18) crease
col = skin[None] + (lite - skin)[None] * (.55 * belly[:, None])
col = col * (1 - .32 * fib[:, None] * np.clip(belly * 1.8, 0, 1)[:, None])
touch = np.clip(1 - ds[:, 1] / 0.3, 0, 1)                       # neighbour mass really meets here
wide = np.clip(1 - (ds[:, 1] - ds[:, 0]) / 0.33, 0, 1) ** 1.6      # broad shadow falling into each seam
# SDF ambient occlusion: march along the normal, a nearby mass (field < step) = occluded
def field_at(P):
    idx = ((P - BOUND[:, 0]) / VOX).T
    return ndimage.map_coordinates(F, idx, order=1, mode='nearest')
occ = np.zeros(n)
for dstep, wgt in ((.08, 1.0), (.18, .7), (.32, .45), (.5, .3)):
    occ += wgt * np.clip(.78 * dstep - field_at(v + vn * dstep), 0, None) / dstep
occ = np.clip(occ / .7, 0, 1)
print('normal check (should be ~+.08):', round(float(np.median(field_at(v + vn * .08))), 3), 'occ pcts', np.percentile(occ, [50, 75, 90, 95]).round(2))
k = np.clip(np.maximum.reduce([occ ** .9, .6 * wide * touch, cav]), 0, 1)
k = k[:, None] * .88
col = col * (1 - k) + dark[None] * k
col = np.clip(col, 0, 1)
np.save('sdf/v8_color.npy', col.astype(np.float32))
np.save('sdf/v8_owner.npy', owner.astype(np.int16))
json.dump([(m[0], m[1]) for m in MASSES], open('sdf/v8_masses.json', 'w'))
with open('sdf/v8_body.obj', 'w') as fo:
    fo.write(''.join(f'v {a:.4f} {b:.4f} {c:.4f}\n' for a, b, c in v))
    fo.write(''.join(f'f {a} {c} {b}\n' for a, b, c in f + 1))
X, Y, Zg = np.meshgrid(gx, gy, gz, indexing='ij')
waist = 5.0 - 0.1 * np.clip(-Y, 0, None) + 0.05 * np.clip(Y, 0, None)
leg = 3.1 + 0.42 * np.abs(X) + 0.1 * np.clip(Y, 0, None)
BR = np.maximum.reduce([F - 0.05, Zg - waist, leg - Zg]).astype(np.float32)
bv, bf, _, _ = measure.marching_cubes(BR, 0.0, spacing=(VOX, VOX, VOX)); bv += BOUND[:, 0]
with open('sdf/v8_briefs.obj', 'w') as fo:
    fo.write(''.join(f'v {a:.4f} {b:.4f} {c:.4f}\n' for a, b, c in bv))
    fo.write(''.join(f'f {a} {c} {b}\n' for a, b, c in bf + 1))
print('body', len(v), 'verts', len(f), 'faces; masses', len(MASSES), '; briefs', len(bf),
      'cav>0.5', round(float((cav > .5).mean()), 3), 'crease>0.5', round(float((crease > .5).mean()), 3))

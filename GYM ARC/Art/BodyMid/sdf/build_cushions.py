# GYM ARC R6 bodies, from scratch (16 Dec): every muscle is ONE real 3D pillow (superellipsoid) half-sunk into the
# R6 box, so it is round and puffy in every view; touching pillows crease against each other; the box shows at the
# hand/foot ends like Silver's. Layout copied from the owner's marked Silver's frames (bench front, back, shoulder).
# Usage: python sdf/build_cushions.py "8,16,25" [OUTDIR]  -> same files as build_pads.py (render with render_pads.py)
import sys, os, json, math, numpy as np
from scipy import ndimage
from skimage import measure

STAGES = [int(s) for s in sys.argv[1].split(',')]
OUT = sys.argv[2] if len(sys.argv) > 2 else 'sdf/rcush'; os.makedirs(OUT, exist_ok=True)
VOX = float(os.environ.get('VOX', '.02')); NEXP = float(os.environ.get('NEXP', '3.2')); OVER = float(os.environ.get('OVER', '1.2')); HMUL = float(os.environ.get('HMUL', '1.35'))   # cushion footprint shape; overlap
SKIN = np.array([.86, .86, .86]); SHORTS = np.array([.05, .05, .055])
BOX = {'Torso': ((-1, -.5, 2), (1, .5, 4)), 'ArmR': ((1, -.5, 2), (2, .5, 4)), 'LegR': ((0, -.5, 0), (1, .5, 2))}
# face -> (normal, u axis, v axis) in world
FR = {'F': ((0, -1, 0), (1, 0, 0), (0, 0, 1)), 'B': ((0, 1, 0), (1, 0, 0), (0, 0, 1)),
      'O': ((1, 0, 0), (0, 1, 0), (0, 0, 1)), 'I': ((-1, 0, 0), (0, 1, 0), (0, 0, 1)), 'T': ((0, 0, 1), (1, 0, 0), (0, 1, 0))}
C = []
def cu(part, face, u, v, fu, fv, h, rot=0, mir=False, ov=None, n=None):
    C.append((part, face, u, v, fu, fv, h, rot, ov, n))
    if mir: C.append((part, {'O': 'I', 'I': 'O'}.get(face, face), -u if face in 'FBT' else u, v, fu, fv, h, -rot if face in 'FBT' else rot, ov, n))

T, A, L = 'Torso', 'ArmR', 'LegR'
# ---- torso front (bench frame + owner drawing): thin upper-chest band, one pec dome, then a full pillow grid
cu(T, 'F', .50, 3.47, .48, .33, .32, rot=6, mir=True)            # pec: one big dome per side
cu(T, 'F', .50, 3.89, .46, .08, .13, rot=8, mir=True)            # upper chest band, dips to the sternum
for z in (3.06, 2.83, 2.60, 2.37):
    cu(T, 'F', .21, z, .20, .12, .19, mir=True, ov=1.0, n=2.6)   # abs: chunky blocks, deep creases on every side
    cu(T, 'F', .61, z, .20, .12, .16, mir=True, ov=1.0, n=2.6)   # obliques, same rows
    cu(T, 'F', .92, z, .12, .12, .13, mir=True, ov=1.0, n=2.6)   # edge column wraps the side
cu(T, 'O', 0, 3.10, .42, .50, .15, mir=True)                     # lat seen from the side
# ---- torso back
cu(T, 'B', .30, 3.86, .30, .13, .17, mir=True)                   # upper traps
cu(T, 'B', .47, 3.50, .30, .22, .20, rot=-8, mir=True)           # scapula pads
cu(T, 'B', .62, 2.98, .36, .40, .26, rot=10, mir=True)           # lats
cu(T, 'B', .16, 2.62, .14, .40, .18, mir=True)                   # erectors
cu(T, 'B', .62, 2.36, .30, .17, .13, mir=True)                   # lower back side
# ---- arm (x 1..2): stacked shoulder (cap over the top, big delt pillow), biceps, forearm; hand end bare
cu(A, 'T', 1.50, 0, .46, .46, .22)                               # cap over the top
cu(A, 'F', 1.50, 3.83, .46, .15, .24)                            # top cap, front
cu(A, 'F', 1.50, 3.47, .44, .25, .34)                            # front delt pillow
cu(A, 'F', 1.50, 3.00, .40, .23, .32)                            # biceps
cu(A, 'F', 1.45, 2.53, .38, .21, .22)                            # forearm
cu(A, 'O', 0, 3.60, .46, .34, .32)                               # side delt
cu(A, 'O', .12, 3.02, .32, .23, .22)                             # triceps lateral
cu(A, 'O', -.10, 2.54, .34, .21, .20)                            # brachioradialis
cu(A, 'B', 1.50, 3.62, .44, .29, .28)                            # rear delt
cu(A, 'B', 1.33, 3.05, .26, .29, .30)                            # triceps long
cu(A, 'B', 1.75, 3.10, .22, .27, .26)                            # triceps lateral
cu(A, 'B', 1.50, 2.54, .38, .21, .18)                            # forearm back
cu(A, 'I', 0, 3.10, .30, .25, .08)                               # inner arm (touches the torso: keep low)
# ---- leg (x 0..1); shorts cover z 1.25..2
cu(L, 'F', .74, 1.40, .24, .45, .30)                             # vastus lateralis
cu(L, 'F', .42, 1.48, .22, .42, .30)                             # rectus femoris
cu(L, 'F', .30, 0.98, .20, .21, .28)                             # vastus medialis teardrop
cu(L, 'F', .62, 0.95, .24, .20, .24)                             # lower vastus lateralis (knee, outer)
cu(L, 'F', .62, 0.45, .26, .28, .20)                             # tibialis
cu(L, 'F', .26, 0.45, .18, .26, .16)                             # inner shin / medial calf seen from the front
cu(L, 'O', 0, 1.40, .42, .45, .24)                               # outer thigh
cu(L, 'O', .05, 0.50, .40, .33, .24)                             # outer calf (peroneus + soleus)
cu(L, 'O', 0, 0.98, .42, .18, .20)                               # outer knee
cu(L, 'B', .50, 1.84, .44, .16, .24)                             # glute fold
cu(L, 'B', .30, 1.30, .20, .40, .25)                             # hamstrings
cu(L, 'B', .72, 1.30, .20, .40, .25)
cu(L, 'B', .32, 0.58, .20, .30, .30)                             # gastroc medial
cu(L, 'B', .70, 0.62, .19, .27, .26)                             # gastroc lateral

def surf_point(part, face, u, v):
    lo, hi = np.array(BOX[part][0], float), np.array(BOX[part][1], float)
    n, eu, ev = map(np.array, FR[face]); c = (lo + hi) / 2; e = (hi - lo) / 2
    p = c + n * (np.abs(n) @ e)                                  # face centre
    p = p + eu * (u - p @ eu) + ev * (v - p @ ev) if face != 'T' else np.array([u, c[1] + v, hi[2]])
    return p, n, eu, ev

def build(part, g):
    lo, hi = np.array(BOX[part][0], float), np.array(BOX[part][1], float); m = .6
    ax_ = [np.arange(lo[i] - m, hi[i] + m + VOX, VOX) for i in range(3)]
    X, Y, Z = np.meshgrid(*ax_, indexing='ij'); P = np.stack([X, Y, Z], -1)
    c = (lo + hi) / 2; e = (hi - lo) / 2
    q = np.abs(P - c) - e
    D = np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0)     # the R6 box
    hs, fs = .2 + .8 * g, .72 + .28 * g                                           # height and footprint grow with the stage
    for (pt, face, u, v, fu, fv, h, rot, ov, nx) in C:
        if pt != part: continue
        p0, n, eu, ev = surf_point(part, face, u, v)
        a = math.radians(rot); eu, ev = eu * math.cos(a) + ev * math.sin(a), -eu * math.sin(a) + ev * math.cos(a)
        h *= hs * HMUL; fu *= fs; fv *= fs
        ov = OVER if ov is None else ov; NX = NEXP if nx is None else nx; fu *= ov; fv *= ov                                                     # pillows overlap and push into each other
        rd = 1.7 * h; k = math.sqrt(1 - ((rd - h) / rd) ** 2)                      # pillow sunk so it sticks out h
        ru, rv = fu / k, fv / k; ctr = p0 - n * (rd - h)
        d = P - ctr; lu, lv, ln = d @ eu / ru, d @ ev / rv, d @ n / rd
        S = np.sqrt((np.abs(lu) ** NX + np.abs(lv) ** NX) ** (2 / NX) + ln ** 2)   # rounded-rect footprint, domed profile
        D = np.minimum(D, (S - 1) * min(ru, rv, rd))                              # union: sharp creases between pillows
    D = ndimage.gaussian_filter(D, float(os.environ.get('SMOOTH', '1.0')))
    v, f, _, _ = measure.marching_cubes(D, 0, spacing=(VOX, VOX, VOX))
    v = v + np.array([a[0] for a in ax_])
    from scipy.sparse import coo_matrix, csr_matrix
    from scipy.sparse.csgraph import connected_components
    e_ = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]])
    n_, lab_ = connected_components(coo_matrix((np.ones(len(e_)), (e_[:, 0], e_[:, 1])), shape=(len(v), len(v))), directed=False)
    if n_ > 1:                                                    # tiny islands render as specks
        keep = np.bincount(lab_)[lab_] > .01 * len(v)
        f = f[keep[f[:, 0]]]; remap = -np.ones(len(v), int); remap[keep] = np.arange(keep.sum()); v = v[keep]; f = remap[f]
    e2 = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]], f[:, [1, 0]], f[:, [2, 1]], f[:, [0, 2]]])
    Wm = csr_matrix((np.ones(len(e2)), (e2[:, 0], e2[:, 1])), shape=(len(v), len(v))); Wm.data[:] = 1
    deg = np.asarray(Wm.sum(1)).ravel(); deg[deg == 0] = 1
    for _ in range(4):                                            # Taubin: smooth without shrinking
        for lam in (.5, -.53): v = v + lam * (Wm @ v / deg[:, None] - v)
    return v, f

def mirror(v, f):
    v = v.copy(); v[:, 0] *= -1; return v, f[:, ::-1]

def save(name, v, f):
    shorts = (v[:, 2] < 2.25) & (v[:, 2] > 1.25) if name != 'Torso' else (v[:, 2] < 2.25)
    if name.startswith('Arm'): shorts[:] = False
    col = np.where(shorts[:, None], SHORTS, SKIN).astype(np.float32)
    with open(f'{OUT}/{tag}_{name}.obj', 'w') as o:
        o.write(''.join(f'v {a:.4f} {b:.4f} {c:.4f}\n' for a, b, c in v))
        o.write(''.join(f'f {a+1} {b+1} {c+1}\n' for a, b, c in f))
    np.save(f'{OUT}/{tag}_{name}.npy', col)

for gs in STAGES:
    g = gs / 25; tag = f'gs{gs:02d}'; ntri = 0
    vt, ft = build('Torso', g); save('Torso', vt, ft); ntri += len(ft)
    va, fa = build('ArmR', g); save('ArmR', va, fa); save('ArmL', *mirror(va, fa)); ntri += 2 * len(fa)
    vl, fl = build('LegR', g); save('LegR', vl, fl); save('LegL', *mirror(vl, fl)); ntri += 2 * len(fl)
    w = 2 * float(va[:, 0].max())
    json.dump(dict(gs=gs, height=5.0, head=[[0, 0, 4.5], [1.2, 1.2, 1.0]], width=w), open(f'{OUT}/{tag}.json', 'w'))
    print(tag, 'width', round(w, 2), 'tris', ntri, flush=True)

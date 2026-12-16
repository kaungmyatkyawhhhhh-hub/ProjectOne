# GYM ARC R6 bodies, "pads" method (16 Dec 2026).
# Owner: Silver's muscles are "irregular shapes that look rough and they dont stick out ... like muscle flaps put on a body",
# "shaped like inflated cushions / padding ... realistic, study human muscle anatomy".
# Method: every muscle is a 2D anatomical outline drawn on a face of the stock R6 box (Torso 2x2x1, arms/legs 1x2x1),
# inflated like a cushion (rounded rim, gently domed top, low relief), with gaps where the box shows through.
# Usage: python sdf/build_pads.py "5,12,25" [OUTDIR]   -> OUTDIR/gsNN_{Torso,ArmR,ArmL,LegR,LegL}.obj/.npy + gsNN.json
import sys, os, json, math, numpy as np
from scipy import ndimage
from skimage import measure

STAGES = [int(s) for s in sys.argv[1].split(',')]
OUT = sys.argv[2] if len(sys.argv) > 2 else 'sdf/rpads'; os.makedirs(OUT, exist_ok=True)
VOX = float(os.environ.get('VOX', '.02')); RES = 120          # voxel size; face map px per stud
SKIN = np.array([.86, .86, .86]); SHORTS = np.array([.026, .027, .03])
HS = float(os.environ.get('HS', '1.0'))                        # global pad thickness
rng = np.random.default_rng(7)

# ---------- R6 boxes (studs; z up, front = -y) ----------
BOX = {'Torso': ((-1, -.5, 2), (1, .5, 4)), 'ArmR': ((1, -.5, 2), (2, .5, 4)), 'LegR': ((0, -.5, 0), (1, .5, 2))}
# face key -> (axis, sign); map coords: x/y faces use (other horizontal, z); z faces use (x, y)
FACES = {'F': (1, -1), 'B': (1, 1), 'O': (0, 1), 'I': (0, -1), 'T': (2, 1)}

# ---------- anatomy: pad(face, cu, cz, rx, ry, rot, taper, h, p) in world coords on that face plane ----------
# taper > 0 = wider at the top, < 0 = wider at the bottom (teardrop); p = outline squareness (2 ellipse, 3+ cushion-rect)
PADS = {'Torso': [], 'ArmR': [], 'LegR': []}
def pad(part, face, cu, cz, rx, ry, h, rot=0, taper=0, p=2.2, mir=False, m=''):
    PADS[part].append(dict(face=face, cu=cu, cz=cz, rx=rx, ry=ry, h=h, rot=rot, taper=taper, p=p, m=m,
                           ph=rng.uniform(0, 6.28, 4)))
    if mir: PADS[part].append(dict(face=face, cu=-cu, cz=cz, rx=rx, ry=ry, h=h, rot=-rot, taper=taper, p=p, m=m,
                                   ph=rng.uniform(0, 6.28, 4)))
T, A, L = 'Torso', 'ArmR', 'LegR'
# torso front: pecs, 4 rows of abs, serratus fingers, obliques
pad(T, 'F', .50, 3.58, .47, .33, .30, rot=-6, taper=.15, p=2.4, mir=True, m='Chest')
for z, h, ry, tp in ((3.06, .15, .12, 0), (2.79, .14, .12, 0), (2.52, .13, .12, 0), (2.25, .11, .13, -.35)):
    pad(T, 'F', .19, z, .16, ry, h, p=3.2, taper=tp, mir=True, m='Abs')
for z in (3.12, 2.94):
    pad(T, 'F', .80, z, .13, .07, .09, rot=22, mir=True, m='Obliques')
pad(T, 'F', .80, 2.45, .17, .28, .13, rot=6, taper=.25, mir=True, m='Obliques')
# torso back: upper traps, mid traps, infraspinatus/teres, lats, erectors
pad(T, 'B', .26, 3.76, .27, .21, .20, rot=28, mir=True, m='Traps')
pad(T, 'B', .12, 3.30, .12, .36, .14, taper=.6, mir=True, m='Traps')
pad(T, 'B', .56, 3.42, .30, .20, .19, rot=-14, mir=True, m='Back')
pad(T, 'B', .62, 2.86, .34, .50, .22, rot=14, taper=.55, mir=True, m='Lats')
pad(T, 'B', .14, 2.42, .10, .40, .14, p=2.6, mir=True, m='LowerBack')
# torso sides (u = y) and top (u = x, z-coord = y)
pad(T, 'O', .12, 3.00, .30, .50, .15, taper=.4, m='Lats'); pad(T, 'O', -.22, 3.12, .15, .20, .09, m='Obliques')
pad(T, 'O', -.12, 2.40, .26, .26, .12, m='Obliques')
pad(T, 'T', .56, .08, .34, .30, .20, mir=True, m='Traps')
# arm (right arm, x 1..2): delts wrap top/outer/front/back, biceps, triceps horseshoe, forearm pads
pad(A, 'T', 1.50, 0, .44, .44, .20, m='Shoulders')
pad(A, 'O', 0, 3.64, .46, .34, .30, taper=.55, m='Shoulders')
pad(A, 'F', 1.50, 3.70, .41, .27, .22, taper=.45, m='Shoulders')
pad(A, 'B', 1.50, 3.70, .41, .27, .22, taper=.45, m='Shoulders')
pad(A, 'F', 1.50, 3.04, .36, .33, .30, p=2.2, m='Biceps')
pad(A, 'O', -.24, 2.95, .20, .22, .16, m='Biceps')
pad(A, 'B', 1.31, 3.10, .21, .40, .26, rot=4, taper=.3, m='Triceps')
pad(A, 'B', 1.70, 3.20, .22, .32, .24, rot=-6, m='Triceps')
pad(A, 'O', .24, 3.14, .22, .30, .22, m='Triceps')
pad(A, 'F', 1.62, 2.56, .30, .28, .22, taper=.5, m='Forearms')
pad(A, 'F', 1.33, 2.48, .19, .28, .16, taper=.4, m='Forearms')
pad(A, 'O', -.08, 2.56, .32, .30, .20, taper=.5, m='Forearms')
pad(A, 'B', 1.50, 2.56, .30, .30, .16, taper=.45, m='Forearms')
pad(A, 'I', .0, 2.95, .25, .3, .10, m='Biceps')
# leg (right leg, x 0..1): quads teardrops, hamstrings, glutes, calves two heads, tibialis
pad(L, 'F', .74, 1.36, .25, .45, .25, taper=.3, m='Quads')
pad(L, 'F', .30, 1.04, .22, .22, .24, taper=-.35, m='Quads')
pad(L, 'F', .50, 1.56, .20, .34, .20, m='Quads')
pad(L, 'F', .60, .60, .16, .30, .12, taper=.2, m='Calves')
pad(L, 'O', -.05, 1.36, .35, .45, .22, m='Quads')
pad(L, 'O', .26, .66, .22, .30, .20, taper=.5, m='Calves')
pad(L, 'B', .30, 1.40, .20, .40, .20, m='Hamstrings'); pad(L, 'B', .70, 1.40, .20, .40, .20, m='Hamstrings')
pad(L, 'B', .50, 1.86, .46, .24, .25, p=2.6, m='Glutes')
pad(L, 'B', .30, .72, .22, .35, .30, taper=.5, m='Calves'); pad(L, 'B', .70, .76, .20, .30, .26, taper=.5, m='Calves')
pad(L, 'I', .20, .70, .20, .30, .20, taper=.5, m='Calves'); pad(L, 'I', .0, 1.50, .30, .35, .15, m='Quads')

def face_rect(part, face):
    lo, hi = BOX[part]; ax, sg = FACES[face]
    if ax == 2: return (lo[0], hi[0]), (lo[1], hi[1])        # (u range = x, v range = y)
    ua = 1 if ax == 0 else 0
    return (lo[ua], hi[ua]), (lo[2], hi[2])

def face_map(part, face, g):
    (u0, u1), (v0, v1) = face_rect(part, face)
    nu, nv = int((u1 - u0) * RES) + 1, int((v1 - v0) * RES) + 1
    U, V = np.meshgrid(np.linspace(u0, u1, nu), np.linspace(v0, v1, nv), indexing='ij')
    H = np.zeros_like(U)
    sz = float(os.environ.get('SZ0', '.6')) + float(os.environ.get('SZG', '.62')) * g
    hg = HS * g ** 1.25 * (1 + float(os.environ.get('HG', '.7')) * g)
    S, Q = [], []
    for q in PADS[part]:
        if q['face'] != face: continue
        c, s = math.cos(math.radians(q['rot'])), math.sin(math.radians(q['rot']))
        x = (U - q['cu']) * c + (V - q['cz']) * s; y = -(U - q['cu']) * s + (V - q['cz']) * c
        ry = q['ry'] * sz; yn = y / ry
        rx = q['rx'] * sz * np.clip(1 + q['taper'] * yn, .25, 2)
        th = np.arctan2(yn, x / rx); ph = q['ph']
        edge = 1 + .07 * np.sin(3 * th + ph[0]) + .04 * np.sin(5 * th + ph[1]) + .025 * np.sin(9 * th + ph[2])
        f = (np.abs(x / rx) ** q['p'] + np.abs(yn) ** q['p']) ** (1 / q['p'])
        S.append(edge - f); Q.append((q, x, yn, rx))
    if not S: return (u0, v0, nu, nv), H
    S = np.stack(S); lab = np.argmax(S, 0); inside = S.max(0) > 0
    for i, (q, x, yn, rx) in enumerate(Q):                     # touching pads press together with a crease
        mask = inside & (lab == i)
        if not mask.any(): continue
        cc, n = ndimage.label(mask)                             # keep the pad's main piece only (no specks)
        if n > 1: mask = cc == (1 + np.argmax(ndimage.sum(mask, cc, range(1, n + 1))))
        if mask.sum() < (.06 * RES) ** 2: continue
        d = ndimage.distance_transform_edt(mask) / RES
        dmax = d.max(); rim = min(.10 * sz + .03, dmax)
        t = np.clip(d / rim, 0, 1)
        h = q['h'] * hg * np.sqrt(1 - (1 - t) ** 2) * (.78 + .22 * np.clip(d / dmax, 0, 1) ** .7)
        h *= 1 + .06 * np.sin(4 * x / max(rx.max(), 1e-3) + q['ph'][3]) * np.sin(3 * yn + q['ph'][0])
        H = np.maximum(H, h * mask)
    return (u0, v0, nu, nv), ndimage.gaussian_filter(H, .8)

def build(part, g):
    lo, hi = np.array(BOX[part][0], float), np.array(BOX[part][1], float)
    pad_ = .75 * HS + 4 * VOX
    ax_ = [np.arange(lo[i] - pad_, hi[i] + pad_ + VOX, VOX) for i in range(3)]
    X, Y, Z = np.meshgrid(*ax_, indexing='ij'); P = np.stack([X, Y, Z])
    c = (lo + hi) / 2; e = (hi - lo) / 2
    q = np.abs(P - c[:, None, None, None]) - e[:, None, None, None]
    D = np.linalg.norm(np.maximum(q, 0), axis=0) + np.minimum(q.max(0), 0)    # box SDF
    for face, (ax, sg) in FACES.items():
        (u0, v0, nu, nv), H = face_map(part, face, g)
        if H.max() <= 0: continue
        t = sg * (P[ax] - c[ax]) - e[ax]
        if ax == 2: U_, V_ = P[0], P[1]; ru, rv = (0, 1)
        else: U_, V_ = (P[1] if ax == 0 else P[0]), P[2]; ru, rv = ((1 if ax == 0 else 0), 2)
        hu = ndimage.map_coordinates(H, [(U_ - u0) * RES, (V_ - v0) * RES], order=1, mode='constant', cval=0)
        rect = np.maximum(np.abs(U_ - c[ru]) - e[ru], np.abs(V_ - c[rv]) - e[rv])
        slab = np.maximum(np.maximum(t - hu, -t), rect)
        D = np.minimum(D, slab)
    D = ndimage.gaussian_filter(D, 1.1)
    v, f, n, _ = measure.marching_cubes(D, 0, spacing=(VOX, VOX, VOX))
    v += np.array([a[0] for a in ax_])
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
    g = gs / 25; tag = f'gs{gs:02d}'; ntri = 0; xmax = 0
    vt, ft = build('Torso', g); save('Torso', vt, ft); ntri += len(ft)
    va, fa = build('ArmR', g); save('ArmR', va, fa); save('ArmL', *mirror(va, fa)); ntri += 2 * len(fa)
    vl, fl = build('LegR', g); save('LegR', vl, fl); save('LegL', *mirror(vl, fl)); ntri += 2 * len(fl)
    w = 2 * float(va[:, 0].max())
    json.dump(dict(gs=gs, height=5.0, head=[[0, 0, 4.5], [1.2, 1.2, 1.0]], width=w), open(f'{OUT}/{tag}.json', 'w'))
    print(tag, 'width', round(w, 2), 'tris', ntri, flush=True)

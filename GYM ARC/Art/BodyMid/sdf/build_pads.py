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
HS = float(os.environ.get('HS', '.5'))                        # global pad thickness
rng = np.random.default_rng(7)

# ---------- R6 boxes (studs; z up, front = -y) ----------
BOX = {'Torso': ((-1, -.5, 2), (1, .5, 4)), 'ArmR': ((1, -.5, 2), (2, .5, 4)), 'LegR': ((0, -.5, 0), (1, .5, 2))}
# face key -> (axis, sign); map coords: x/y faces use (other horizontal, z); z faces use (x, y)
FACES = {'F': (1, -1), 'B': (1, 1), 'O': (0, 1), 'I': (0, -1), 'T': (2, 1)}

# ---------- anatomy: pad(face, cu, cz, rx, ry, rot, taper, h, p) in world coords on that face plane ----------
# taper > 0 = wider at the top, < 0 = wider at the bottom (teardrop); p = outline squareness (2 ellipse, 3+ cushion-rect)
PADS = {'Torso': [], 'ArmR': [], 'LegR': []}
def pad(part, face, cu, cz, rx, ry, h, rot=0, taper=0, p=2.2, mir=False, m='', g0=0.0, g1=9.0):
    PADS[part].append(dict(face=face, cu=cu, cz=cz, rx=rx, ry=ry, h=h, rot=rot, taper=taper, p=p, m=m, g0=g0, g1=g1,
                           ph=rng.uniform(0, 6.28, 4)))
    if mir: PADS[part].append(dict(face=face, cu=-cu, cz=cz, rx=rx, ry=ry, h=h, rot=-rot, taper=taper, p=p, m=m, g0=g0, g1=g1,
                                   ph=rng.uniform(0, 6.28, 4)))
T, A, L = 'Torso', 'ArmR', 'LegR'
# Layout from "2026-12-16 Muscle anatomy for R6 pads.md": max-stage sizes; teardrops taper into bare tendon areas.
# torso front
pad(T, 'F', .50, 3.50, .48, .32, .36, rot=6, taper=.1, p=2.3, mir=True, m='Chest')    # one big dome per side, runs straight into the abs (no lower chest)
pad(T, 'F', .50, 3.90, .47, .065, .14, rot=-9, p=2.6, mir=True, m='Chest')            # upper chest: thin band along the top, dips to the sternum (owner's green line)
for z, h, rx, ry, tp in ((3.10, .24, .19, .13, 0), (2.85, .26, .20, .13, 0), (2.60, .26, .20, .13, 0), (2.35, .22, .19, .13, .3)):
    pad(T, 'F', .23, z, rx, ry, h, p=2.5, taper=tp, mir=True, m='Abs')
for z in (3.10, 2.85, 2.60, 2.35):                                                    # side columns: obliques in the same rows as the abs
    pad(T, 'F', .70, z, .24, .13, .20, p=2.5, mir=True, m='Obliques')
# torso back
pad(T, 'B', .28, 3.78, .30, .22, .20, rot=25, mir=True, m='Traps')
pad(T, 'B', .13, 3.25, .13, .32, .15, taper=.7, mir=True, m='Traps')
pad(T, 'B', .59, 3.45, .19, .20, .20, rot=-10, mir=True, m='Back')
pad(T, 'B', .84, 3.18, .14, .12, .16, rot=30, mir=True, m='Back')
pad(T, 'B', .66, 2.86, .34, .43, .24, rot=12, taper=.6, mir=True, m='Lats', g1=.7)
pad(T, 'B', .72, 3.05, .27, .22, .25, rot=18, taper=.3, mir=True, m='Lats', g0=.7)        # upper lat
pad(T, 'B', .55, 2.66, .26, .26, .22, rot=30, taper=.4, mir=True, m='Lats', g0=.7)        # lower lat sweep
pad(T, 'B', .155, 2.60, .105, .35, .16, taper=-.4, p=2.6, mir=True, m='LowerBack')
# torso sides (u = y; both sides, not mirrored) and top
for fc in ('O', 'I'):
    pad(T, fc, .20, 2.95, .28, .45, .17, taper=.4, m='Lats')
    for z in (3.15, 3.0): pad(T, fc, -.30, z, .17, .06, .08, rot=-25, m='Obliques')
    pad(T, fc, -.20, 2.45, .27, .22, .14, m='Obliques')
pad(T, 'T', .55, .05, .36, .30, .20, mir=True, m='Traps')
# arm (right, x 1..2): deltoid cap, biceps, brachialis, triceps horseshoe + bare tendon plate, diagonal forearm pads
pad(A, 'T', 1.50, 0, .47, .47, .30, m='Shoulders')                                        # cap rolls over the top (owner drawing, back view)
pad(A, 'O', 0, 3.62, .48, .38, .32, taper=.3, m='Shoulders')
pad(A, 'O', -.15, 3.17, .15, .17, .14, m='Biceps')
pad(A, 'O', .28, 3.45, .20, .22, .20, m='Triceps')
pad(A, 'O', -.08, 2.82, .30, .38, .22, rot=-8, taper=.65, m='Forearms')
pad(A, 'F', 1.50, 3.84, .46, .17, .30, m='Shoulders')                                     # top cap, stacked over the front delt (owner drawing, front view)
pad(A, 'F', 1.47, 3.45, .40, .26, .36, m='Shoulders')                                     # front delt: one big pillow
pad(A, 'F', 1.93, 3.15, .06, .42, .15, m='Shoulders')                                     # thin strip down the outer edge
pad(A, 'F', 1.50, 3.00, .38, .22, .30, m='Biceps')
pad(A, 'F', 1.30, 2.68, .20, .28, .17, taper=.6, m='Forearms')
pad(A, 'F', 1.72, 2.85, .20, .33, .20, taper=.6, m='Forearms')
pad(A, 'B', 1.50, 3.78, .42, .22, .22, taper=.5, m='Shoulders')
pad(A, 'B', 1.265, 3.50, .185, .35, .26, taper=.3, m='Triceps')
pad(A, 'B', 1.75, 3.57, .20, .27, .25, m='Triceps')
pad(A, 'B', 1.50, 2.68, .30, .28, .16, taper=.6, m='Forearms')
pad(A, 'I', -.10, 3.35, .25, .25, .12, m='Biceps')
pad(A, 'I', .30, 3.25, .15, .15, .10, m='Triceps')
pad(A, 'I', -.10, 2.70, .25, .25, .13, taper=.5, m='Forearms')
# leg (right, x 0..1): quads (VL sweep, RF teardrop, VM teardrop), hamstrings, glutes, calf diamond, soleus, tibialis
pad(L, 'F', .80, 1.45, .20, .50, .24, taper=.3, m='Quads')                                # vastus lateralis sweep
pad(L, 'F', .50, 1.55, .20, .42, .24, taper=.5, m='Quads')                                # rectus femoris
pad(L, 'F', .27, 1.15, .22, .20, .30, taper=-.4, m='Quads')                               # vastus medialis teardrop
pad(L, 'F', .40, 1.45, .05, .42, .12, rot=-28, m='Quads', g0=.7)                          # sartorius strip
pad(L, 'F', .66, .62, .20, .33, .20, taper=.5, m='Calves')                                # tibialis anterior
pad(L, 'F', .22, .62, .16, .28, .16, taper=.5, m='Calves')                                # inner calf peeking at the front
pad(L, 'O', 0, 1.45, .44, .50, .24, m='Quads')
pad(L, 'O', .25, .72, .22, .27, .24, taper=.5, m='Calves')                                # lateral gastrocnemius
pad(L, 'O', -.18, .60, .22, .30, .18, taper=.4, m='Calves')                               # peroneus / soleus
pad(L, 'B', .72, 1.50, .18, .40, .24, taper=.3, m='Hamstrings'); pad(L, 'B', .28, 1.50, .18, .40, .24, taper=.3, m='Hamstrings')
pad(L, 'B', .50, 1.82, .46, .20, .25, p=2.6, m='Glutes')
pad(L, 'B', .29, .70, .23, .30, .36, taper=.55, m='Calves'); pad(L, 'B', .72, .76, .21, .25, .32, taper=.55, m='Calves')   # calf diamond
pad(L, 'B', .50, .42, .40, .12, .14, m='Calves')                                          # soleus under the diamond
pad(L, 'I', 0, 1.55, .40, .42, .18, m='Quads'); pad(L, 'I', -.20, 1.15, .22, .20, .20, m='Quads')
pad(L, 'I', .20, .70, .24, .30, .30, taper=.5, m='Calves'); pad(L, 'I', -.18, .50, .20, .20, .14, m='Calves')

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
    sz = float(os.environ.get('SZ0', '.55')) + float(os.environ.get('SZG', '.68')) * g
    hg = HS * g ** .85 * (1 + float(os.environ.get('HG', '.7')) * g)
    S, Q = [], []
    for q in PADS[part]:
        if q['face'] != face or not (q['g0'] <= g < q['g1']): continue
        c, s = math.cos(math.radians(q['rot'])), math.sin(math.radians(q['rot']))
        x = (U - q['cu']) * c + (V - q['cz']) * s; y = -(U - q['cu']) * s + (V - q['cz']) * c
        ry = q['ry'] * sz; yn = y / ry
        rx = q['rx'] * sz * np.clip(1 + .45 * q['taper'] * yn, .6, 1.6)
        th = np.arctan2(yn, x / rx); ph = q['ph']
        edge = 1 + .07 * np.sin(3 * th + ph[0]) + .04 * np.sin(5 * th + ph[1]) + .025 * np.sin(9 * th + ph[2])
        f = (np.abs(x / rx) ** q['p'] + np.abs(yn) ** q['p']) ** (1 / q['p'])
        S.append(edge - f); Q.append((q, x, yn, rx))
    if not S: return (u0, v0, nu, nv), H
    S = np.stack(S)
    wob = np.sin(9.0 * U + 3.0 * np.sin(7.0 * V)) * np.sin(8.0 * V + 2.5 * np.sin(6.0 * U)) + .5 * np.sin(17 * U - 13 * V)
    lab = np.argmax(S + .12 * wob * np.linspace(.3, 1.0, len(S))[:, None, None] * np.sign(np.arange(len(S)) % 2 - .5)[:, None, None], 0)
    # high stages: pads spread until they press into their neighbours (owner ref: packed cushions, only hands/feet bare)
    fill = float(os.environ.get('FILL', '3.0')) * max(0.0, (g - .35) / .65) ** 1.3
    inside = S.max(0) > -fill
    if part == 'ArmR' and face != 'T': inside &= V > 2.14
    if part == 'LegR' and face != 'T': inside &= V > .14
    for i, (q, x, yn, rx) in enumerate(Q):                     # touching pads press together with a crease
        mask = inside & (lab == i)
        if not mask.any(): continue
        cc, n = ndimage.label(mask)                             # keep the pad's main piece only (no specks)
        if n > 1: mask = cc == (1 + np.argmax(ndimage.sum(mask, cc, range(1, n + 1))))
        if mask.sum() < (.06 * RES) ** 2: continue
        # big cells split into several smaller cushions (owner ref: many small packed cushions)
        CELL = float(os.environ.get('CELL', '.50'))
        area = mask.sum() / RES ** 2
        k = 1 if (os.environ.get('SPLIT', '0') == '0' or g < .75 or q['m'] == 'Abs') else max(1, int(round(area / CELL ** 2)))
        pts = np.argwhere(mask)
        if k > 1:
            prng = np.random.default_rng(int(q['ph'][0] * 1000))
            seeds = [pts[prng.integers(len(pts))]]
            dmin = np.full(len(pts), np.inf)
            for _ in range(k - 1):                                 # farthest-point seeds = even cells
                dmin = np.minimum(dmin, ((pts - seeds[-1]) ** 2).sum(1)); seeds.append(pts[np.argmax(dmin)])
            seeds = np.array(seeds, float)
            seeds += prng.uniform(-.25, .25, seeds.shape) * CELL * RES
            dd = ((pts[:, None, :] - seeds[None]) ** 2).sum(2) ** .5
            dd += .18 * CELL * RES * np.sin(.11 * pts[:, :1] + np.arange(k)) * np.cos(.09 * pts[:, 1:] - np.arange(k))
            sub = np.argmin(dd, 1)
        else:
            sub = np.zeros(len(pts), int)
        for j in range(k):
            m2 = np.zeros_like(mask); sel = pts[sub == j]
            if len(sel) < (.05 * RES) ** 2: continue
            m2[sel[:, 0], sel[:, 1]] = True
            d = ndimage.distance_transform_edt(m2) / RES
            dmax = d.max(); rim = min((.05 if q['m'] in ('Abs', 'Obliques') else 0.11 if part == 'ArmR' else float(os.environ.get('RIM', '.09'))) if k == 1 else .13, dmax)
            t = np.clip(d / rim, 0, 1)
            var = 1 + (.15 * np.sin(7.3 * j + q['ph'][1]) if k > 1 else 0)
            DOME = float(os.environ.get('DOME', '.3')) + .6 * np.clip((dmax - .08) / .2, 0, 1);   # big muscles dome round, small ones (abs) are flat-top pillows
            big = np.clip(.45 + 2.4 * dmax, .7, 1.6)   # bigger bellies stand taller
            h = q['h'] * hg * var * big * np.sqrt(1 - (1 - t) ** 2) * ((1 - DOME) + DOME * np.clip(d / dmax, 0, 1) ** .5)
            h *= 1 + .06 * np.sin(4 * x / max(rx.max(), 1e-3) + q['ph'][3]) * np.sin(3 * yn + q['ph'][0])
            # aesthetic V-taper: wide side delts + upper lats, tight small waist
            h *= {'Shoulders': 1.25, 'Lats': 1.2, 'Obliques': .9, 'Abs': 1.1}.get(q['m'], 1.0) * (1.15 if part == 'ArmR' else 1.0)   # arms: big round cushions (owner drawing)
            # ripped: fine fibre grooves (striations) on delts, chest, triceps, quads at high stages
            STR = float(os.environ.get('STR', '0')) * max(0.0, (g - .6) / .4)
            if STR > 0 and face != 'T' and q['m'] in ('Shoulders', 'Chest', 'Triceps', 'Quads'):
                along = yn if q['m'] == 'Chest' else x / max(rx.max(), 1e-3)          # pec fibres run to the armpit; others run lengthwise
                h *= 1 - .22 * STR * (.5 + .5 * np.cos(np.pi * 9 * along + q['ph'][2])) ** 10 * np.clip(d / dmax * 3, 0, 1)
            H = np.maximum(H, h * m2)
    # Silver's: pads reach and roll over the edges, but each box corner still peeks out a little
    dcu = np.minimum(U - u0, u1 - U); dcv = np.minimum(V - v0, v1 - V)
    CR = float(os.environ.get('CORNER', '.16'))
    near = (dcu < CR) & (dcv < CR)
    H *= np.where(near, np.clip(np.hypot(dcu, dcv) / CR, 0, 1) ** .8, 1.0)
    return (u0, v0, nu, nv), ndimage.gaussian_filter(H, .8)

def build(part, g):
    lo, hi = np.array(BOX[part][0], float), np.array(BOX[part][1], float)
    pad_ = 1.1 + 4 * VOX                                         # must exceed the tallest pad + roll, or peaks get clipped into holes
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
        hu = ndimage.map_coordinates(H, [(U_ - u0) * RES, (V_ - v0) * RES], order=1, mode='nearest')
        ext = (0.0 if face == 'T' else .35 if part.startswith('Arm') else 1.0) * float(os.environ.get('WRAP', '.9')) * np.sqrt(np.maximum(hu ** 2 - np.maximum(t, 0) ** 2, 0))
        rect = np.maximum(np.abs(U_ - c[ru]) - e[ru] - ext, np.abs(V_ - c[rv]) - e[rv])   # pads roll sideways over edges, never up over the top (that left pockets)
        slab = np.maximum(np.maximum(t - hu, -t), rect)
        D = np.minimum(D, slab)
    D = ndimage.gaussian_filter(D, float(os.environ.get('SMOOTH', '1.7')))
    v, f, n, _ = measure.marching_cubes(D, 0, spacing=(VOX, VOX, VOX))
    v += np.array([a[0] for a in ax_])
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    e_ = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]])
    n_, lab_ = connected_components(coo_matrix((np.ones(len(e_)), (e_[:, 0], e_[:, 1])), shape=(len(v), len(v))), directed=False)
    if n_ > 1:                                                    # keep the main surface only: tiny islands render as specks
        cnt_ = np.bincount(lab_); keep = cnt_[lab_] > .01 * len(v)   # drop only tiny specks
        f = f[keep[f[:, 0]]]; remap = -np.ones(len(v), int); remap[keep] = np.arange(keep.sum()); v = v[keep]; f = remap[f]
    from scipy.sparse import csr_matrix                          # Taubin smoothing (no shrink) removes MC specks
    e2 = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]], f[:, [1, 0]], f[:, [2, 1]], f[:, [0, 2]]])
    Wm = csr_matrix((np.ones(len(e2)), (e2[:, 0], e2[:, 1])), shape=(len(v), len(v))); Wm.data[:] = 1
    deg = np.asarray(Wm.sum(1)).ravel(); deg[deg == 0] = 1
    for _ in range(int(os.environ.get('TAUBIN', '6'))):
        for lam in (.5, -.53):
            v = v + lam * (Wm @ v / deg[:, None] - v)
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

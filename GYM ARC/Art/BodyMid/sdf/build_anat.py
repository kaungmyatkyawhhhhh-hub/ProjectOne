# GYM ARC R6 bodies built STRAIGHT FROM THE ANATOMY MAP (sdf/anatomy_map.py, owner-approved 16 Dec).
# 1) every face's muscle outlines + flat tendon/bone zones are rasterised exactly as drawn (later items win, like the drawing)
# 2) each muscle is inflated inside its own outline: h = Hmax * sqrt(d / dmax) (round, puffy, highest in its thick middle,
#    zero on its border -> creases between muscles); flat zones stay at 0 on the box
# 3) the R6 box is offset outward by the height, blended between faces near edges, so muscles wrap corners (no shelves)
# Usage: python sdf/build_anat.py "8,16,25" [OUTDIR]   -> same files as build_pads.py; render with sdf/render_pads.py
import sys, os, json, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from skimage import measure

src = open(os.path.join(os.path.dirname(__file__), 'anatomy_map.py'), encoding='utf8').read()
NS = {}; exec(src[:src.index('W_, H_ =')], NS)                   # the map's data only (no drawing)
spline = NS['spline']
STAGES = [int(s) for s in sys.argv[1].split(',')]
OUT = sys.argv[2] if len(sys.argv) > 2 else 'sdf/ranat'; os.makedirs(OUT, exist_ok=True)
RES = 100; VOX = float(os.environ.get('VOX', '.02'))
K = float(os.environ.get('K', '1.15')); MASSK = float(os.environ.get('MASSK', '1.25')); DET = float(os.environ.get('DET', '.45')); HCAP = float(os.environ.get('HCAP', '.38'))                         # height = K * inscribed radius (puffiness)
PAD = 40                                                       # px of edge replication: muscles continue past the box edge
SKIN = np.array([.86, .86, .86]); SHORTS = np.array([.05, .05, .055])
BOX = {'Torso': ((-1, -.5, 2), (1, .5, 4)), 'ArmR': ((1, -.5, 2), (2, .5, 4)), 'LegR': ((0, -.5, 0), (1, .5, 2))}
GAIN = {'delt': .45, 'pec': 1.0, 'lat': .9, 'trap': .85, 'abs': 1.5, 'obl': .6, 'ser': .5, 'bi': 1.05, 'tri': 1.0, 'fore': .9,
        'brach': .7, 'quad': 1.0, 'ham': .9, 'calf': 1.05, 'glute': .9, 'tib': .7, 'fib': .55, 'add': .7, 'sart': .5, 'cuff': .8, 'ere': .7}
# face key -> (axis, sign, u-axis, v-axis, map items, u-range, v-range)
def mirror_items(items): return [((([(-u, v) for u, v in it[0]]),) + tuple(it[1:])) for it in items]
FACES = {
 'Torso': {('y', -1): ('x', 'z', NS['TF']), ('y', 1): ('x', 'z', NS['TB']), ('x', 1): ('y', 'z', NS['TS']), ('x', -1): ('y', 'z', NS['TS'])},
 'ArmR': {('y', -1): ('x', 'z', NS['AF']), ('y', 1): ('x', 'z', NS['AB']), ('x', 1): ('y', 'z', NS['AO']), ('x', -1): ('y', 'z', NS['AI']),
          ('z', 1): ('x', 'y', NS['AT'])},
 'LegR': {('y', -1): ('x', 'z', NS['LF']), ('y', 1): ('x', 'z', NS['LB']), ('x', 1): ('y', 'z', NS['LO']), ('x', -1): ('y', 'z', NS['LI'])}}
AX = {'x': 0, 'y': 1, 'z': 2}
AMP = float(os.environ.get('AMP', '2.0'))
_bd = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'baked')
BAKED = {}
if os.environ.get('BAKE', '1') == '1' and os.path.exists(os.path.join(_bd, 'TF.npy')):
    _ts = np.load(os.path.join(_bd, 'TS.npy')); _ts = _ts * np.clip(np.linspace(-1, 3, _ts.shape[0]), 0, 1)[:, None]   # sides: fade out under the arm
    BAKED = {('Torso', 'y', -1): np.load(os.path.join(_bd, 'TF.npy')), ('Torso', 'y', 1): np.load(os.path.join(_bd, 'TB.npy')),
             ('Torso', 'x', 1): _ts, ('Torso', 'x', -1): _ts}

def height_map(part, ua, va, items, g, FACEG=1.0):
    lo, hi = BOX[part][0], BOX[part][1]
    u0, u1, v0, v1 = lo[AX[ua]], hi[AX[ua]], lo[AX[va]], hi[AX[va]]
    W, H = int(round((u1 - u0) * RES)), int(round((v1 - v0) * RES))
    lab = Image.new('I', (W + 2 * PAD, H + 2 * PAD), 0); d = ImageDraw.Draw(lab); keys = {}
    for k, it in enumerate(items, 1):
        pts, key = it[0], it[1]; smooth = it[3] if len(it) > 3 else True
        P = spline(pts) if smooth else pts
        poly = [((u - u0) * RES + PAD, (v1 - v) * RES + PAD) for u, v in P]
        d.polygon(poly, fill=k); keys[k] = key
    L = np.array(lab)
    core = L[PAD:PAD + H, PAD:PAD + W]                             # muscles drawn past the face edge are kept; elsewhere replicate the edge
    L = np.pad(core, PAD, mode='edge')
    Hm = np.zeros(L.shape, float)
    for k, key in keys.items():
        if key == 'flat': continue
        m = L == k
        if not m.any(): continue
        dist = ndimage.distance_transform_edt(m) / RES
        dmax = dist[PAD:PAD + H, PAD:PAD + W].max() if m[PAD:PAD + H, PAD:PAD + W].any() else dist.max()
        hmax = min(K * dmax * GAIN.get(key, 1.0), HCAP) * FACEG * (.08 + .92 * g ** 1.4)
        ds = ndimage.gaussian_filter(dist, .45 * dmax * RES) * m       # blur the distance: no ridge on the medial axis -> a round dome
        t = np.clip(ds / max(ds[PAD:PAD + H, PAD:PAD + W].max() if m[PAD:PAD + H, PAD:PAD + W].any() else ds.max(), 1e-4), 0, 1)
        Hm = np.maximum(Hm, hmax * np.sqrt(1 - (1 - t) ** 2))           # circular profile: steep at the border (crease), round top
    # (owner 16 Dec: "dont look realistic or aesthetic") two layers: the BIG smooth mass (wide blur) carries the volume, the
    # muscle edges are only shallow lines on it (detail x DET). Equal-height pillows with deep gaps read as inflated bags.
    Hm = ndimage.gaussian_filter(Hm, float(os.environ.get('CREASE', '2.2')))
    mass = ndimage.gaussian_filter(Hm, float(os.environ.get('MASS', '9')))
    Hm = MASSK * mass + {'Torso': DET, 'ArmR': .28, 'LegR': .22}[part] * (Hm - mass)
    return Hm, (u0 - PAD / RES, v1 + PAD / RES)                     # origin of pixel (0,0) in (u, v)

def build(part, g):
    lo, hi = np.array(BOX[part][0], float), np.array(BOX[part][1], float); m = .7
    ax_ = [np.arange(lo[i] - m, hi[i] + m + VOX, VOX) for i in range(3)]
    X, Y, Z = np.meshgrid(*ax_, indexing='ij'); P = np.stack([X, Y, Z])
    c = ((lo + hi) / 2)[:, None, None, None]; e = ((hi - lo) / 2)[:, None, None, None]; rb = .04
    q = np.abs(P - c) - (e - rb)
    Dbox = np.linalg.norm(np.maximum(q, 0), axis=0) + np.minimum(q.max(0), 0) - rb
    a = np.abs(P - c) / e                                          # 1 on the faces
    Hsum = np.zeros(X.shape); Wsum = np.zeros(X.shape) + 1e-9
    for (axn, sg), (ua, va, items) in FACES[part].items():
        i = AX[axn]
        w = np.where(np.sign(P[i] - c[i][0]) == sg, a[i] ** 10, 0.0)
        bk = BAKED.get((part, axn, sg))
        if bk is not None:                                       # (16 Dec) real anatomy: relief baked from a CC0 statue scan
            G = .08 + .92 * g ** 1.4
            Hm = np.pad(np.clip(bk, -.07, None) * AMP * G + .05 * G, PAD, mode='edge')
            lo_, hi_ = BOX[part][0], BOX[part][1]
            ou, ov = lo_[AX[ua]] - PAD / RES, hi_[AX[va]] + PAD / RES
        else:
          Hm, (ou, ov) = height_map(part, ua, va, items, g, .35 if (part == 'ArmR' and (axn, sg) == ('x', -1)) else .55 if (part == 'Torso' and axn == 'x') else .0 if axn == 'z' else 1.0)
        pu = (P[AX[ua]] - ou) * RES; pv = (ov - P[AX[va]]) * RES
        h = ndimage.map_coordinates(Hm, [pv, pu], order=1, mode='nearest')
        Hsum += w * h; Wsum += w
    for axn in 'xyz':                                             # faces with no muscles (torso top, hand/foot ends) pull the height to 0
        for sg in (-1, 1):
            if (axn, sg) in FACES[part]: continue
            i = AX[axn]; Wsum += np.where(np.sign(P[i] - c[i][0]) == sg, a[i] ** 10, 0.0)
    Hh = Hsum / Wsum
    zc = P[2]
    sh = ((zc < 2.3) if part == 'Torso' else ((zc > 1.2) & (zc < 2.3)) if part == 'LegR' else np.zeros_like(zc, bool)).astype(float)
    sh = ndimage.gaussian_filter(sh, 3)
    Hh = Hh * (1 - sh) + (ndimage.gaussian_filter(Hh, 10) * .35 + .03) * sh    # shorts: plain cloth over the shape, no muscle detail
    D = Dbox - Hh
    if part == 'ArmR':                                            # the delt as ONE round ball over the shoulder (owner: rounder shoulders)
        G = g ** 1.4
        r = np.array([.48 + .10 * G, .50 + .10 * G, .24 + .16 * G])
        ctr = np.array([1.56, 0, 4.0 - .2 * r[2]])
        qq = (P - ctr[:, None, None, None]) / r[:, None, None, None]
        E = (np.sqrt((qq ** 2).sum(0)) - 1) * r.min()
        kb = .12; hh = np.clip(.5 + .5 * (E - D) / kb, 0, 1); D = E * (1 - hh) + D * hh - kb * hh * (1 - hh)   # smooth union: the delt flows into the arm
    D = ndimage.gaussian_filter(D, float(os.environ.get('SMOOTH', '.8')))
    v, f, _, _ = measure.marching_cubes(D, 0, spacing=(VOX, VOX, VOX))
    v = v + np.array([x[0] for x in ax_])
    from scipy.sparse import coo_matrix, csr_matrix
    from scipy.sparse.csgraph import connected_components
    e_ = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]])
    n_, lab_ = connected_components(coo_matrix((np.ones(len(e_)), (e_[:, 0], e_[:, 1])), shape=(len(v), len(v))), directed=False)
    if n_ > 1:
        keep = np.bincount(lab_)[lab_] > .01 * len(v)
        f = f[keep[f[:, 0]]]; remap = -np.ones(len(v), int); remap[keep] = np.arange(keep.sum()); v = v[keep]; f = remap[f]
    e2 = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]], f[:, [1, 0]], f[:, [2, 1]], f[:, [0, 2]]])
    Wm = csr_matrix((np.ones(len(e2)), (e2[:, 0], e2[:, 1])), shape=(len(v), len(v))); Wm.data[:] = 1
    deg = np.asarray(Wm.sum(1)).ravel(); deg[deg == 0] = 1
    for _ in range(3):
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

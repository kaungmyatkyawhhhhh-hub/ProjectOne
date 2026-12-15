# v22 (16 Dec 2026): owner 'arms, back, legs not the same' -> quilt construction: many medium cushions packed
# edge to edge per face (arms all faces, thighs, back spine columns + stacked lats), big limb lumps capped so they don't balloon.
# v21 (16 Dec 2026): ChatGPT audit of all 220 live frames (chatgpt_specs/silver_220frame_audit_2026-12-16.md):
# wide overhanging pecs, deep abs, boss-scale legs/shoulders/lats, X/Y drift with growth, crease blend by stage.
# v20 (15 Dec 2026): flat packed cushions + full ab brick grid, from silvers_ref_live (400 current refs). Base: v19.
# v19 (15 Dec 2026): Silver's Gym lumps built to ChatGPT's sculpting guide (chatgpt_specs/silver_lump_guide_2026-12-15.md)
# stock Blocky boxes unchanged; each lump = asymmetric inflated cushion (superellipsoid family + front-outline width
# profile + side depth profile that tucks under), placed by per-face layout (X,Y 0..1 from top-left, W/H fractions),
# low-level sizes at GS5, grows to giant multipliers G, late lumps emerge by activation. Hard union to the box.
# usage: python sdf/build_v19.py "0,5,10,15,20,25" [SIZE.json]
import sys, os, json, numpy as np
from scipy import ndimage, sparse
from skimage import measure
STAGES = [int(s) for s in sys.argv[1].split(',')]
SIZE = json.load(open(sys.argv[2])) if len(sys.argv) > 2 else {}
OUT = 'sdf/r22'; os.makedirs(OUT, exist_ok=True)
SKIN = np.array([.558, .361, .205]); SHORTS = np.array([.026, .027, .03])     # #C5A27D, #202123 (linear)
rng = np.random.default_rng(19)
FAM = {  # exponents (across, depth, vertical) + profile: width at [top..bottom], depth at [top..bottom]
    'pec':     ((3.1, 2.3, 2.9), [.78, .95, 1, 1, .92, .7, .5], [.35, .8, 1, .98, .85, .55, .1]),
    'delt':    ((2.5, 2.4, 2.4), [.6, .9, 1, .98, .88, .7, .5], [.5, .85, 1, .97, .8, .55, .2]),
    'biceps':  ((2.75, 2.5, 2.3), [.7, .93, 1, .97, .88, .7, .5], [.4, .82, 1, .98, .82, .55, .15]),
    'triceps': ((2.5, 2.4, 2.3), [.65, .9, 1, .95, .85, .7, .55], [.45, .8, 1, .95, .8, .6, .25]),
    'forearm': ((2.8, 2.2, 2.7), [.85, 1, .98, .9, .78, .62, .45], [.55, .9, 1, .92, .75, .5, .2]),
    'thigh':   ((3.1, 2.4, 2.6), [.85, .97, 1, .98, .9, .75, .55], [.45, .85, 1, .97, .85, .6, .2]),
    'pad':     ((2.6, 2.3, 2.5), [.7, .92, 1, .96, .86, .68, .5], [.4, .8, 1, .96, .8, .55, .15]),
    'belly':   ((2.8, 2.3, 2.5), [.75, .95, 1, .98, .9, .72, .5], [.45, .85, 1, .97, .85, .55, .1]),
    'ab':      ((4.0, 3.2, 3.2), [.92, 1, 1, 1, 1, .97, .9], [.8, .97, 1, 1, 1, .95, .75]),
    'kite':    ((3.4, 2.4, 3.0), [1, 1, .92, .72, .5, .3, .12], [.9, 1, 1, .9, .75, .55, .3]),   # wide top -> point (trapezius)
    'dot':     ((2.2, 2.2, 2.2), [.8, .95, 1, 1, .95, .85, .7], [.6, .9, 1, 1, .9, .7, .4]),
}
PF = [0, .15, .35, .55, .75, .9, 1.0]                               # profile sample points, fraction from top
L = []
def lump(m, part, face, X, Y, W, H, D, fam='pad', rot=0, act=.05, G=(1, 1, 1), mirror=True, X2=None, Y2=None):
    if part in ('A', 'L') or m in ('Back', 'Lats'): G = tuple(1 + (g - 1) * (.3 if part == 'A' else .55) for g in G)
    L.append(dict(X2=X if X2 is None else X2, Y2=Y if Y2 is None else Y2, m=m, part=part, face=face, X=X, Y=Y, W=W, H=H, D=D, fam=fam, rot=rot, act=act, G=np.array(G, float), mir=mirror))
# ---- torso (W=2, H=2, D=1 stock); X < .5 entries are mirrored ----
lump('Chest', 'T', 'F', .245, .23, .48, .34, .12, 'pec', -3, .02, (2.8, 3.6, 1.5), X2=.15, Y2=.25)
lump('Chest', 'T', 'F', .2, .1, .4, .16, .14, 'pad', -4, .35, X2=.14)                                  # upper chest (giant)
lump('Abs', 'T', 'F', .5, .8, .5, .32, .13, 'belly', 0, 2.0, (.45, .45, .45), False)        # central belly
lump('Abs', 'T', 'F', .23, .9, .18, .13, .055, 'pad', 5, .08, (1.5, 1.8, 1.4))                  # lower side clusters
for i, a in enumerate((.25, .27, .3, .33)):
    lump('Abs', 'T', 'F', .36, .52 + .12 * i, .36, .19 if i < 3 else .21, .16, 'ab', 0, a)            # ab grid, inner column
    lump('Abs', 'T', 'F', .12, .52 + .12 * i, .22, .18, .12, 'ab', 6, a + .1, X2=.08)       # outer column
for i in range(3):
    lump('Obliques', 'T', 'F', .05, .36 + .08 * i, .09, .055, .06, 'pad', -15, .4 + .05 * i)   # serratus fingers                  # giant ab rows
lump('Obliques', 'T', 'F', .1, .56, .055, .035, .02, 'dot', 0, .05, (2.6, 3.0, 2.6))            # flank dots -> serratus
lump('Obliques', 'T', 'F', .12, .69, .06, .04, .02, 'dot', 0, .07, (2.6, 3.0, 2.6))
lump('Obliques', 'T', 'O', .45, .68, .6, .36, .18, 'pad', 8, .3)
lump('Obliques', 'T', 'O', .4, .4, .35, .2, .1, 'pad', -10, .55)                                # serratus lobe
lump('Lats', 'T', 'B', .14, .45, .32, .55, .15, 'triceps', 8, .2, (2.6, 3.0, 1.5), X2=.05)
lump('Lats', 'T', 'O', .65, .4, .6, .5, .2, 'triceps', 0, .3)
# lower back (owner markup 16 Dec): one big rounded mass per side, a deep U crease round it (spine inside, waist below, lat edge outside)
lump('LowerBack', 'T', 'B', .34, .74, .28, .46, .13, 'belly', 0, .04, (1.5, 2.2, 1.35))
lump('Traps', 'T', 'T', .23, .5, .76, .75, .27, 'delt', 0, .25)        # trap: rounded mass at the neck edge, rolls down into the shoulder (f56, f208)        # low flat slope beside the neck (f56, f208)                 # T face: Y = front..back
# trapezius = one kite on the back (owner's diagram 16 Dec): upper traps neck->shoulders, middle across to the blades, lower narrowing to a point on the spine
lump('Traps', 'T', 'B', .16, .18, 1.15, .38, .09, 'kite', 0, .03, (1.7, 2.4, 1.5))
lump('Traps', 'T', 'B', .38, .42, .26, .46, .08, 'kite', -8, .06, (1.6, 2.0, 1.3))
# ---- arm (W=1, H=2, D=1 stock), one arm, X > .5 = outer on F/B; O face X 0 = front .. 1 = back ----
lump('Shoulders', 'A', 'F', .5, .21, .62, .21, .11, 'delt', 0, .05, (2.6, 4.2, 2.8))
lump('Shoulders', 'A', 'T', .6, .5, .7, .7, .14, 'delt', 0, .3)
lump('Biceps', 'A', 'F', .48, .46, .87, .29, .19, 'biceps', 6, .03, (1.7, 3.2, 2.3))
lump('Forearms', 'A', 'F', .27, .78, .42, .26, .1, 'forearm', -10, .08, (1.6, 2.3, 1.9))
lump('Forearms', 'A', 'F', .76, .79, .43, .25, .12, 'forearm', 8, .1, (1.6, 2.3, 1.9))
lump('Shoulders', 'A', 'O', .5, .18, .39, .2, .12, 'delt', 0, .03, (3.4, 4.4, 2.6))
lump('Biceps', 'A', 'O', .23, .43, .53, .24, .17, 'biceps', 7, .05, (1.5, 2.1, 2.3))
lump('Triceps', 'A', 'O', .75, .49, .53, .27, .19, 'triceps', -6, .06, (1.5, 2.1, 2.3))
lump('Forearms', 'A', 'O', .53, .8, .43, .18, .13, 'forearm', 5, .1, (1.8, 2.1, 1.5))
lump('Shoulders', 'A', 'O', .5, .33, .55, .18, .2, 'delt', -8, .5, (1.4, 1.4, 1.4))             # giant lobe under the cap
lump('Triceps', 'A', 'B', .5, .4, .7, .3, .15, 'triceps', 0, .05, (1.9, 3.0, 2.3))
lump('Triceps', 'A', 'B', .5, .74, .65, .22, .14, 'triceps', 0, .3)
lump('Triceps', 'A', 'O', .8, .3, .4, .25, .15, 'triceps', -5, .35)
lump('Shoulders', 'A', 'B', .5, .18, .55, .2, .12, 'delt', 0, .3, (1.9, 2.8, 1.9))
lump('Forearms', 'A', 'B', .5, .78, .5, .25, .12, 'forearm', 0, .35, (1.6, 2.0, 1.4))
lump('Biceps', 'A', 'I', .4, .45, .4, .25, .08, 'pad', 0, .5)
# ---- leg (W=1, H=2, D=1 stock); O face X 0 = front .. 1 = back ----
lump('Quads', 'L', 'F', .5, .3, .9, .48, .1, 'thigh', 0, .03, (1.3, 1.3, 1.2), X2=.6)
lump('Quads', 'L', 'O', .45, .32, .7, .4, .1, 'thigh', 0, .04, (1.3, 1.3, 1.2))
lump('Quads', 'L', 'F', .27, .4, .45, .24, .14, 'thigh', 8, .05, (2.0, 2.8, 1.5))
lump('Quads', 'L', 'F', .75, .38, .45, .24, .14, 'thigh', -8, .06, (2.0, 2.8, 1.5))
lump('Hamstrings', 'L', 'B', .3, .3, .45, .25, .14, 'thigh', 0, .06, (2.0, 2.8, 1.5))
lump('Quads', 'L', 'F', .5, .5, .2, .09, .06, 'pad', 0, .05, (1.6, 2.0, 1.6))                   # drip below the hem
lump('Quads', 'L', 'I', .5, .3, .45, .35, .05, 'pad', 0, 2.0)
lump('Quads', 'L', 'F', .3, .52, .3, .16, .09, 'pad', 10, .45)                                  # teardrop
lump('Hamstrings', 'L', 'B', .5, .32, .8, .45, .15, 'thigh', 0, .15, (1.3, 1.3, 1.2))
lump('Glutes', 'L', 'B', .55, .1, .8, .24, .15, 'pad', 0, .12, (1.9, 2.6, 1.4))
lump('Calves', 'L', 'B', .5, .7, .6, .28, .13, 'forearm', 0, .12, (2.3, 3.6, 1.7))
lump('Calves', 'L', 'O', .55, .74, .5, .28, .15, 'forearm', 0, .25, (1.6, 2.4, 1.4))
lump('Calves', 'L', 'I', .55, .74, .45, .25, .12, 'forearm', 0, .3, (1.5, 2.2, 1.4))
lump('Calves', 'L', 'F', .6, .72, .3, .25, .09, 'forearm', 0, .4)                                   # tibialis

# ---- late crowding lobes (Silver's high-level players: many medium lobes, box hidden) ----
lump('Biceps', 'A', 'F', .25, .33, .4, .2, .16, 'biceps', 8, .4)
lump('Biceps', 'A', 'F', .78, .36, .38, .2, .15, 'biceps', -8, .5)
lump('Triceps', 'A', 'O', .5, .63, .5, .2, .18, 'triceps', 5, .45)
lump('Triceps', 'A', 'B', .3, .62, .4, .2, .15, 'triceps', 6, .5)
lump('Triceps', 'A', 'B', .72, .6, .4, .2, .15, 'triceps', -6, .55)
lump('Forearms', 'A', 'F', .5, .92, .6, .14, .1, 'forearm', 0, .55)
lump('Quads', 'L', 'F', .3, .18, .5, .28, .2, 'thigh', 6, .35)
lump('Quads', 'L', 'F', .72, .2, .5, .28, .2, 'thigh', -6, .45)
lump('Quads', 'L', 'O', .3, .48, .45, .25, .16, 'pad', 0, .5)
lump('Hamstrings', 'L', 'B', .3, .45, .45, .25, .15, 'pad', 0, .45)
lump('Calves', 'L', 'B', .3, .82, .4, .2, .12, 'forearm', 5, .4)
lump('Calves', 'L', 'B', .72, .82, .4, .2, .12, 'forearm', -5, .5)

lump('Shoulders', 'A', 'F', .78, .14, .4, .16, .14, 'delt', -10, .35)
lump('Biceps', 'A', 'O', .5, .26, .45, .18, .15, 'biceps', 4, .3)
lump('Forearms', 'A', 'O', .25, .78, .4, .18, .13, 'forearm', -6, .3)
lump('Forearms', 'A', 'B', .25, .9, .4, .15, .11, 'forearm', 6, .45)
lump('Forearms', 'A', 'I', .5, .78, .45, .2, .1, 'forearm', 0, .4)
lump('Triceps', 'A', 'I', .6, .45, .45, .25, .1, 'triceps', 0, .55)

# ---- v22 quilt: many medium cushions per face, switching on progressively (Silver's frames 43-61, 81-82, 114, 202-216) ----
qr = np.random.default_rng(22)
def quilt(m, part, face, xs, ys, W, H, D, fam, a0, a1, mirror=True):
    cells = [(x, y) for y in ys for x in xs]; acts = np.linspace(a0, a1, len(cells)); qr.shuffle(acts)
    for (x, y), a in zip(cells, acts):
        lump(m, part, face, x + qr.uniform(-.05, .05), y + qr.uniform(-.04, .04), W * qr.uniform(.9, 1.12), H * qr.uniform(.88, 1.15),
             D * qr.uniform(.9, 1.1), fam, qr.uniform(-12, 12), a, (1.25, 1.5, 1.2), mirror); L[-1]['q'] = 1
for f in ('F', 'B'):
    quilt('Biceps' if f == 'F' else 'Triceps', 'A', f, (.3, .72), (.2, .4, .6, .8), .56, .3, .24, 'biceps', .26, .55)
for f in ('O', 'I'):
    quilt('Shoulders' if f == 'O' else 'Forearms', 'A', f, (.3, .72), (.25, .5, .75), .56, .33, .2, 'triceps', .28, .6)
quilt('Quads', 'L', 'F', (.28, .72), (.12, .3, .48), .55, .27, .19, 'thigh', .08, .45)
quilt('Quads', 'L', 'O', (.3, .72), (.15, .35), .55, .3, .17, 'thigh', .15, .45)
quilt('Hamstrings', 'L', 'B', (.3, .72), (.15, .35, .52), .55, .27, .17, 'thigh', .1, .45)
quilt('Calves', 'L', 'F', (.5,), (.7, .86), .5, .16, .08, 'forearm', .5, .65)
# back: tall columns either side of a deep spine groove (newbie 114/159), then stacked lat lobes outward
# upper-back detail on top of the trap kite: middle-trap lobes, rhomboids, shoulder-blade masses
quilt('Traps', 'T', 'B', (.12, .26), (.24, .4), .22, .17, .13, 'pad', .12, .4)
lump('Back', 'T', 'B', .17, .34, .25, .2, .14, 'pad', -10, .22)
quilt('Lats', 'T', 'B', (.11, .26), (.42, .56), .22, .2, .14, 'triceps', .2, .55)
for l_ in L: l_['ph'] = rng.uniform(0, 6.28, 3); l_['asym'] = 1 + rng.uniform(-.08, .08, 3); l_['crown'] = rng.uniform(-.06, .06)


def taubin(v, f, n=4):
    e = np.vstack([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]); N = len(v)
    W = sparse.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(N, N)).tocsr(); W = ((W + W.T) > 0).astype(float)
    deg = np.asarray(W.sum(1)).ravel(); deg[deg == 0] = 1
    for _ in range(n):
        for c in (.45, -.47): v = v + c * (W @ v / deg[:, None] - v)
    return v


def scale_at(l_, t):
    g = min(t * SIZE.get(l_['m'], 1.0), 1.3)
    if g < l_['act']: return None, None
    if l_['act'] < .2:                                    # early lump: spec size at GS5, grows to G at the top
        if g < .2: s = np.full(3, .35 + .65 * (g - l_['act']) / max(.2 - l_['act'], 1e-3))
        else: s = 1 + (l_['G'] - 1) * ((g - .2) / .8) ** 1.15
        x = min(g / .2, 1)
    else:                                                 # late lump: spec size = its size at the top
        x = (g - l_['act']) / (1 - l_['act']); s = np.full(3, .3 + .7 * min(x, 1.3) ** .8)
    l_['p'] = float(np.clip((g - .2) / .8, 0, 1)) if l_['act'] < .2 else float(np.clip(x, 0, 1))
    return s, x


def build(gs):
    t = gs / 25
    hz = (5.18 * (1 + .3 * t) - 1.18) / 4.0
    box = {'T': np.array([2 * (1 + .3 * t), 1 * (1 + .55 * t), 2 * hz]),
           'A': np.array([1 * (1 + .5 * t), 1 * (1 + .55 * t), 2 * hz]),
           'L': np.array([1 * (1 + .4 * t), 1 * (1 + .4 * t), 2 * hz])}
    VOX = .02 + .012 * t
    parts = {}
    for P in ('T', 'A', 'L'):
        h = box[P] / 2; lumps = []
        for l_ in L:
            if l_['part'] != P: continue
            s, x = scale_at(l_, t)
            if s is None: continue
            f = l_['face']
            # face size (across, vertical) and normal axis in this part's frame
            if f in ('F', 'B'): fw, fh = 2 * h[0], 2 * h[2]
            elif f in ('O', 'I'): fw, fh = 2 * h[1], 2 * h[2]
            else: fw, fh = 2 * h[0], 2 * h[1]
            bur = np.interp(x, [0, 1], [.55, .3])
            r = np.array([l_['W'] * fw / 2, 0, l_['H'] * fh / 2]) * s[[0, 0, 2]] * l_['asym']
            r[1] = l_['D'] * (2 * h[0] if P == 'T' else fw) * s[1] / (2 * (1 - .3)) * l_['asym'][1]   # depth from D (fraction of face W)
            if l_['m'] != 'Abs': r[0] *= 1.12; r[2] *= 1.08
            if l_['fam'] not in ('thigh', 'ab') and not l_.get('q'): r[1] *= .74
            if r.min() < 2.2 * VOX: continue
            sides = (1, -1) if (P == 'T' and l_['mir']) else (1,)
            for side in sides:
                Xe = l_['X'] + (l_['X2'] - l_['X']) * l_['p']; Ye = l_['Y'] + (l_['Y2'] - l_['Y']) * l_['p']
                u = (Xe - .5) * 2; v = (.5 - Ye) * 2
                if f == 'F': n, e, c0 = np.array([0., -1, 0]), np.array([1., 0, 0]), np.array([u * h[0], -h[1], v * h[2]])
                elif f == 'B': n, e, c0 = np.array([0., 1, 0]), np.array([1., 0, 0]), np.array([u * h[0], h[1], v * h[2]])
                elif f == 'O': n, e, c0 = np.array([1., 0, 0]), np.array([0., 1, 0]), np.array([h[0], u * h[1], v * h[2]])
                elif f == 'I': n, e, c0 = np.array([-1., 0, 0]), np.array([0., 1, 0]), np.array([-h[0], u * h[1], v * h[2]])
                else: n, e, c0 = np.array([0., 0, 1]), np.array([1., 0, 0]), np.array([u * h[0], (Ye - .5) * 2 * h[1], h[2]])
                if P == 'T':
                    if f in ('F', 'B', 'T'): c0[0] = -abs(c0[0]) * side if l_['mir'] else c0[0]
                    else: c0[0] = c0[0] * side; n = n * [side, 1, 1]
                rr = r.copy()
                if P == 'T' and f in ('F', 'B') and l_['mir']: rr[0] = min(rr[0], abs(c0[0]) * 1.0 + (.03 if f == 'F' else -.02))   # sternum gap
                C = c0 + n * rr[1] * (1 - 2 * bur)
                up = np.cross(n, e) if f != 'T' else np.array([0., 1, 0])
                if f != 'T' and up[2] < 0: up = -up
                if f == 'T': up = np.array([0., 1, 0])
                ang = np.radians(l_['rot']) * (side if P == 'T' else 1)
                e2 = e * np.cos(ang) + up * np.sin(ang); z2 = -e * np.sin(ang) + up * np.cos(ang)
                lumps.append((C, np.stack([e2, n, z2]), rr, l_, side))
        ext = h.copy()
        for C, R, r, _, _ in lumps: ext = np.maximum(ext, np.abs(C) + r.max() * 1.25)
        ax = [np.arange(-e_ - 3 * VOX, e_ + 3 * VOX, VOX) for e_ in ext]
        X, Y, Z = np.meshgrid(*ax, indexing='ij')
        q = np.abs(np.stack([X, Y, Z])) - (h - .03)[:, None, None, None]
        F = (np.linalg.norm(np.maximum(q, 0), axis=0) + np.minimum(q.max(0), 0) - .03).astype(np.float32)
        del q
        for C, R, r, l_, side in lumps:
            rm = r.max() * 1.3
            sl = tuple(slice(np.searchsorted(a, c - rm), np.searchsorted(a, c + rm)) for a, c in zip(ax, C))
            Lc = np.einsum('ij,jxyz->ixyz', R, np.stack([X[sl] - C[0], Y[sl] - C[1], Z[sl] - C[2]]))
            Ln = Lc / r[:, None, None, None]
            ft = np.clip((1 - Ln[2]) / 2, 0, 1)                                  # fraction from the top
            (px, pd, pz), wp, dp = FAM[l_['fam']]
            wf = np.interp(ft, PF, wp); df = np.interp(ft, PF, dp)
            xx = (Ln[0] - l_['crown'] * side) / wf
            yy = np.where(Ln[1] > 0, Ln[1] / np.maximum(df, .08), Ln[1])          # outward side follows the profile; root stays full
            k = (np.abs(xx) ** px + np.abs(yy) ** pd + np.abs(Ln[2]) ** pz) ** (1 / ((px + pd + pz) / 3))
            d = (k - 1) * r.min() * .9
            ph = l_['ph']
            Lx = Ln[0] * (side if (l_['part'] == 'T' and l_['face'] in ('F', 'B', 'T')) else 1)
            d += (.015 if l_['fam'] == 'ab' else .045) * r.max() * np.sin(2.2 * Lx + ph[0]) * np.sin(2.0 * Ln[2] + ph[1]) + .02 * r.max() * np.sin(3.1 * Lx + 1.7 * Ln[2] + ph[2])
            kk = max((.02 + .12 * max(t - .2, 0)) * r.min(), 1e-4) if t > .2 else 1e-4
            fo = F[sl]; hh = np.clip(.5 + .5 * (fo - d) / kk, 0, 1)
            F[sl] = (fo * (1 - hh) + d * hh - kk * hh * (1 - hh)).astype(np.float32)
        F = ndimage.gaussian_filter(F, .6)
        v, fc, _, _ = measure.marching_cubes(F, 0.0, spacing=(VOX, VOX, VOX))
        org = np.array([a[0] for a in ax]); v += org
        vs = taubin(v, fc, 8)
        Fb = ndimage.gaussian_filter(F, 2.2)
        cav = ndimage.map_coordinates(Fb, ((v - org) / VOX).T, order=1, mode='nearest')
        ao = np.clip(-cav / (2.5 * VOX), 0, .55)
        col = SKIN[None] * (1 - ao[:, None])
        parts[P] = (vs, fc, col, h)
    hT, hA, hL = parts['T'][3], parts['A'][3], parts['L'][3]
    out = {}
    zL = hL[2]; zT = 2 * hL[2] + hT[2]; lx = max(hL[0], hT[0] / 2)
    for nm, (P, off, mir) in {'Torso': ('T', (0, 0, zT), 1), 'LegR': ('L', (lx, 0, zL), 1), 'LegL': ('L', (-lx, 0, zL), -1)}.items():
        v, fc, c, _ = parts[P]; out[nm] = (v * [mir, 1, 1] + off, fc if mir > 0 else fc[:, ::-1], c)
    vT = parts['T'][0]; vA = parts['A'][0]
    band = vT[vT[:, 2] > -hT[2] * .2]
    tw = hT[0] + .15 * (band[:, 0].max() - hT[0])
    ain = vA[vA[:, 2] > -hA[2] * .1][:, 0].min()
    ax_ = tw - ain; zA = zT + hT[2] - hA[2]
    out['ArmR'] = (vA + [ax_, 0, zA], parts['A'][1], parts['A'][2])
    out['ArmL'] = (vA * [-1, 1, 1] + [-ax_, 0, zA], parts['A'][1][:, ::-1], parts['A'][2])
    waist = zT - hT[2] * .86; hem = zL + hL[2] * (.1 - .5 * t)
    for nm in ('Torso', 'LegR', 'LegL'):
        v, fc, c = out[nm]; c = c.copy()
        m = (v[:, 2] < waist) & (v[:, 2] > hem)
        sh = SHORTS[None] * (1 + 2.0 * (c[:, :1] / SKIN[0] - 1)) + .006; c[m] = np.clip(sh[m], 0, 1)
        out[nm] = (v, fc, c)
    tag = f'gs{gs:02d}'; tris = 0
    for nm, (v, fc, c) in out.items():
        with open(f'{OUT}/{tag}_{nm}.obj', 'w') as fo:
            fo.write(''.join(f'v {a:.4f} {b_:.4f} {c_:.4f}\n' for a, b_, c_ in v))
            fo.write(''.join(f'f {a} {c_} {b_}\n' for a, b_, c_ in fc + 1))
        np.save(f'{OUT}/{tag}_{nm}.npy', c.astype(np.float32)); tris += len(fc)
    width = float(max(v[:, 0].max() for v, _, _ in out.values()) * 2)
    json.dump(dict(gs=gs, height=zT + hT[2] + 1.18, head=([0, 0, zT + hT[2] + .59], [1.159, 1.161, 1.182]), width=width),
              open(f'{OUT}/{tag}.json', 'w'))
    print(tag, 'h %.2f w %.2f tris %d' % (zT + hT[2] + 1.18, width, tris), flush=True)


for s in STAGES: build(s)

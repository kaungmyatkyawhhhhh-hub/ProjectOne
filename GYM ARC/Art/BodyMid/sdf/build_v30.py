# v29 (16 Dec 2026): ChatGPT (chatgpt_specs/v29_fix_2026-12-16.txt): envelope fades late, late lobes exposed, blend shrinks with stage, staggered arm lobes, round pecs, thigh-hugging shorts.
# v28 (16 Dec 2026): ChatGPT fix of v27 pills (chatgpt_specs/v27b_fix_2026-12-16.txt): continuous envelope, embedded lobes, stronger fusion.
# v27 (16 Dec 2026): ChatGPT method rebuild from all 220 Silver's refs (chatgpt_specs/v27_method_rebuild_2026-12-16.md):
# new lump table, BULB/CUSHION/BRICK/TEAR profiles, exposure-based depth, per-muscle depth limits, gradient SDF, finer voxels.
# v23 (16 Dec 2026): owner in Play 'looks like a muscle suit' -> shallower lumps + softer creases, forearms/calves
# taper into the stock hand/foot, slight elbow/knee pinch, neutral light skin (client tints it to the player's skin).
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
OUT = 'sdf/r30'; os.makedirs(OUT, exist_ok=True)
SKIN = np.array([.86, .86, .86]); SHORTS = np.array([.026, .027, .03])     # #C5A27D, #202123 (linear)
rng = np.random.default_rng(19)
FAM = {
    'BASE': (
        (3.0, 2.6, 3.0),
        [.94, 1, 1, 1, 1, .96, .90],
        [.80, .96, 1, 1, 1, .96, .80]
    ),

    'MASS': (
        (2.15, 2.10, 2.15),
        [.85, .98, 1, 1, .96, .85, .70],
        [.75, .95, 1, 1, .96, .85, .65]
    ),

    'CHUNK': (
        (2.60, 2.25, 2.55),
        [.90, .98, 1, 1, .99, .94, .82],
        [.80, .96, 1, 1, 1, .92, .75]
    ),

    'LOBE': (
        (2.0, 2.0, 2.0),
        [.82, .96, 1, 1, .94, .82, .65],
        [.72, .95, 1, 1, .95, .82, .65]
    ),

    'TAPER': (
        (2.25, 2.10, 2.25),
        [.98, 1, 1, .94, .83, .68, .50],
        [.85, 1, 1, .96, .86, .73, .55]
    ),

    'SLAB': (
        (3.25, 2.50, 3.0),
        [.94, 1, 1, 1, 1, .96, .90],
        [.85, .98, 1, 1, 1, .97, .82]
    ),

    'PEC': (
        (3.0, 2.35, 2.75),
        [.91, .98, 1, 1, 1, .96, .84],
        [.75, .90, .98, 1, 1, .95, .78]
    ),

    'WEDGE': (
        (2.40, 2.20, 2.40),
        [1, 1, .96, .90, .82, .72, .60],
        [.85, 1, 1, .96, .86, .78, .60]
    ),

    # NEW: inflated shoulder and arm masses
    'BULB': (
        (1.95, 2.05, 2.10),
        [.85, .98, 1, 1, .98, .87, .72],
        [.80, .97, 1, 1, .98, .90, .72]
    ),

    # NEW: broad irregular muscle cushions
    'CUSHION': (
        (2.55, 2.30, 2.40),
        [.88, .98, 1, .99, .95, .91, .80],
        [.82, .97, 1, 1, .97, .91, .75]
    ),

    # NEW: thick abdominal blocks
    'BRICK': (
        (3.10, 2.40, 2.85),
        [.94, .99, 1, 1, .99, .95, .88],
        [.85, .98, 1, 1, .99, .96, .83]
    ),

    # NEW: hanging quad and triceps masses
    'TEAR': (
        (2.20, 2.10, 2.25),
        [.68, .83, .97, 1, .96, .81, .55],
        [.65, .85, .98, 1, .96, .82, .55]
    ),
}

FAM['ROUNDPEC'] = (
    (2.65, 2.05, 2.35),
    [.82, .96, 1, 1, .96, .85, .70],
    [.82, .97, 1, 1, .96, .88, .70]
)

PF = [0, .15, .35, .55, .75, .9, 1.0]
L = []
# limb segment maps: R15 upper arm = top 52.4% of our arm box, forearm next 31.5%; upper leg = top 31.4%, lower leg next 60%
SEG = {
    None: (0.0, 1.0),
    'ua': (0.0, .524),
    'fa': (.524, .315),
    'ul': (0.0, .314),
    'll': (.314, .601),
}
def P_(m, part, face, X, Y, W, H, D, A, prof, rot=0, mir=True, seg=None, sec=False, bD=.12):
    y0, sc = SEG[seg]
    if face != 'T': Y = y0 + sc * Y; H = sc * H
    L.append(dict(m=m, part=part, face=face, X=X, Y=Y, W=W, H=H, D=D, act=A, fam=prof, rot=rot, mir=mir, sec=sec,
                  base=prof == 'BASE', bD=bD, ph=rng.uniform(0, 6.28, 3), asym=np.ones(3), crown=0.0))
T = 'T'
A_ = 'A'
G_ = 'L'

# =============================================
# TORSO FRONT — V27
# =============================================

# Broad underlying foundations
P_('Chest', T, 'F', .50,.20,.98,.43,.08,0,'BASE',
   mir=False)
P_('Abs', T, 'F', .50,.70,.82,.62,.045,0,'BASE',
   mir=False)

P_('Chest', T, 'F', .245,.235,.56,.45,.79,0,
   'ROUNDPEC')

P_('Chest', T, 'F', .245,.075,.44,.19,.38,3,
   'CUSHION',rot=8,sec=True)

P_('Chest', T, 'O', .12,.24,.40,.32,.26,5,
   'TEAR',sec=True)

# Four rows of separate abdominal bricks
P_('Abs', T, 'F', .365,.445,.275,.145,.35,0,'BRICK',
   rot=3,bD=.025)
P_('Abs', T, 'F', .355,.585,.29,.155,.39,2,'BRICK',
   rot=-2,bD=.025)
P_('Abs', T, 'F', .365,.730,.275,.155,.37,4,'BRICK',
   rot=3,bD=.025)
P_('Abs', T, 'F', .380,.880,.245,.175,.31,6,'BRICK',
   rot=-4,bD=.025)

# Serratus — staggered short cushions
P_('Obliques', T, 'F', .115,.435,.235,.145,.26,4,'CUSHION',
   rot=17,bD=.035)
P_('Obliques', T, 'F', .130,.565,.235,.155,.29,5,'CUSHION',
   rot=12,bD=.035)
P_('Obliques', T, 'F', .135,.685,.23,.145,.27,7,'CHUNK',
   rot=10,bD=.035)

# Thick lower obliques
P_('Obliques', T, 'F', .130,.840,.265,.27,.34,2,'CUSHION',
   rot=-8,bD=.040)

# Side wall
P_('Obliques', T, 'O', .34,.555,.65,.32,.23,3,'CUSHION',
   bD=.035)
P_('Obliques', T, 'O', .38,.815,.76,.30,.28,2,'MASS',
   bD=.035)

# Upper trapezius — around neck, not a collar
P_('Traps', T, 'T', .225,.59,.47,.75,.24,2,'CUSHION',
   bD=.025)
P_('Traps', T, 'F', .205,.035,.40,.18,.20,3,'TAPER',
   rot=-13,bD=.025)

# =============================================
# TORSO BACK — V27
# =============================================

# Foundations
P_('Back', T, 'B', .50,.28,.95,.55,.075,0,'BASE',
   mir=False)
P_('LowerBack', T, 'B', .50,.77,.80,.45,.06,0,'BASE',
   mir=False)

# UPPER / MID / LOWER TRAPS
P_('Traps', T, 'B', .300,.095,.41,.27,.40,0,
   'CUSHION',rot=-15)

P_('Traps', T, 'B', .365,.285,.28,.28,.35,3,
   'CUSHION',rot=-12)

P_('Traps', T, 'B', .395,.490,.20,.28,.29,5,
   'WEDGE',rot=8)

# Rhomboid minor
P_('Back', T, 'B', .405,.155,.175,.17,.24,5,'CHUNK',
   rot=-8,sec=True,bD=.030)

# Rhomboid major
P_('Back', T, 'B', .355,.365,.26,.235,.32,4,'CUSHION',
   rot=-13,bD=.035)

# Upper scapular mass
P_('Back', T, 'B', .175,.235,.34,.31,.40,0,'CUSHION',
   rot=12,bD=.045)

# Teres region
P_('Back', T, 'B', .105,.400,.29,.225,.35,3,'BULB',
   rot=8,bD=.035)

# Levator scapulae
P_('Back', T, 'B', .370,.060,.19,.17,.21,6,'TEAR',
   rot=-18,sec=True,bD=.025)

# UPPER / MIDDLE/ LOWER LATS
P_('Lats', T, 'B', .090,.460,.39,.34,.55,0,
   'CUSHION',rot=-10)

P_('Lats', T, 'B', .140,.635,.38,.31,.53,2,
   'BULB',rot=-15)

P_('Lats', T, 'B', .215,.790,.29,.28,.39,5,
   'TEAR',rot=-18)

# SIDE WRAPS
P_('Lats', T, 'O', .78,.440,.60,.43,.40,2,
   'CUSHION')

P_('Lats', T, 'O', .72,.680,.47,.30,.31,5,
   'TEAR')

# Erector spinae — paired vertical columns
P_('LowerBack', T, 'B', .405,.650,.165,.36,.26,1,'MASS',
   rot=3,bD=.030)
P_('LowerBack', T, 'B', .390,.875,.20,.27,.29,3,'TEAR',
   rot=-5,bD=.030)

# Lower lateral back
P_('LowerBack', T, 'B', .220,.870,.28,.25,.27,4,'CUSHION',
   rot=9,bD=.030)

# UPPER ARM — V28 (v29)
# FRONT DELTOID
P_('Shoulders', A_, 'F',
   .59,.13,.82,.69,.56,0,'BULB',
   seg='ua',rot=-13)

# LATERAL DELTOID
P_('Shoulders', A_, 'O',
   .48,.13,.88,.84,.63,0,'CUSHION',
   seg='ua',rot=9)

# REAR DELTOID
P_('Shoulders', A_, 'B',
   .65,.19,.80,.70,.55,0,'TEAR',
   seg='ua',rot=12)

# INNER BICEPS
P_('Biceps', A_, 'F',
   .26,.61,.59,.75,.61,0,'BULB',
   seg='ua',rot=12)

# OUTER BICEPS
P_('Biceps', A_, 'F',
   .77,.67,.57,.66,.64,2,'TEAR',
   seg='ua',rot=-12)

# BRACHIALIS
P_('Biceps', A_, 'O',
   .21,.66,.53,.66,.47,3,'BULB',
   seg='ua',rot=12)

P_('Biceps', A_, 'I',
   .30,.59,.72,.76,.22,0,'MASS',
   seg='ua')

# TRICEPS LONG HEAD
P_('Triceps', A_, 'B',
   .26,.65,.65,.83,.61,0,'TEAR',
   seg='ua',rot=9)

# TRICEPS LATERAL HEAD
P_('Triceps', A_, 'B',
   .76,.52,.58,.75,.63,2,'BULB',
   seg='ua',rot=-13)

P_('Triceps', A_, 'O',
   .77,.57,.57,.72,.48,3,'TEAR',
   seg='ua',rot=-12)

P_('Triceps', A_, 'I',
   .74,.65,.68,.76,.22,0,'MASS',
   seg='ua')

# FOREARM — V28 (v29)
P_('Forearms', A_, 'F',
   .25,.40,.62,.98,.48,0,'TEAR',
   seg='fa',rot=12)

P_('Forearms', A_, 'F',
   .76,.29,.59,.88,.53,2,'TAPER',
   seg='fa',rot=-12)

P_('Forearms', A_, 'B',
   .26,.34,.62,.93,.48,0,'TEAR',
   seg='fa',rot=-8)

P_('Forearms', A_, 'B',
   .75,.44,.58,.90,.51,2,'TAPER',
   seg='fa',rot=12)

P_('Forearms', A_, 'O',
   .36,.26,.69,.90,.50,0,'TAPER',
   seg='fa',rot=10)

P_('Forearms', A_, 'I',
   .54,.44,.76,.94,.23,0,'TAPER',
   seg='fa')

# THIGH — V28 (v29)
# INNER QUAD
P_('Quads', G_, 'F',
   .29,.49,.59,.99,.62,0,'TEAR',
   seg='ul',rot=5)

# OUTER QUAD
P_('Quads', G_, 'F',
   .76,.40,.67,1.02,.69,0,'CUSHION',
   seg='ul',rot=-9)

# LOWER INNER QUAD
P_('Quads', G_, 'F',
   .25,.77,.52,.48,.48,3,'BULB',
   seg='ul')

# OUTER THIGH
P_('Quads', G_, 'O',
   .28,.46,.71,1.02,.50,0,'TEAR',
   seg='ul')

# INNER THIGH — REDUCED
P_('Quads', G_, 'I',
   .34,.48,.70,.88,.085,0,'TEAR',
   seg='ul')

# GLUTES
P_('Glutes', G_, 'B',
   .53,.19,.84,.68,.46,0,'CUSHION',
   seg='ul')

P_('Glutes', G_, 'O',
   .77,.23,.59,.70,.30,0,'TEAR',
   seg='ul')

# HAMSTRINGS
P_('Hamstrings', G_, 'B',
   .27,.65,.62,.85,.54,0,'TEAR',
   seg='ul',rot=7)

P_('Hamstrings', G_, 'B',
   .77,.59,.63,.91,.60,0,'TEAR',
   seg='ul',rot=-8)

P_('Hamstrings', G_, 'O',
   .77,.60,.62,.90,.40,0,'TEAR',
   seg='ul')

P_('Hamstrings', G_, 'I',
   .74,.62,.62,.83,.085,0,'TAPER',
   seg='ul')

# CALF (v29)
P_('Calves', G_, 'B',
   .25,.29,.59,.72,.49,0,'TEAR',
   seg='ll',rot=6)

P_('Calves', G_, 'B',
   .76,.23,.62,.66,.47,0,'BULB',
   seg='ll',rot=-7)

P_('Calves', G_, 'O',
   .65,.29,.71,.73,.45,0,'TEAR',
   seg='ll')

P_('Calves', G_, 'I',
   .62,.34,.69,.70,.13,0,'TAPER',
   seg='ll')

P_('Calves', G_, 'F',
   .61,.32,.72,.76,.23,0,'TAPER',
   seg='ll',rot=-5)

for l_ in L:
    l_['ph'] = rng.uniform(0, 6.28, 3)

    l_['asym'] = (
        1 + rng.uniform(-.035, .035, 3)
    )

    l_['crown'] = float(
        rng.uniform(-.045, .045)
    )


# V30 FLAPS (owner 16 Dec: "irregular shapes that look rough and they dont stick out ... like muscle flaps put on a body")
FD=float(os.environ.get('FD','.5')); FW=float(os.environ.get('FW','1.2')); FP=float(os.environ.get('FP','4.0'))
for l_ in L:
    if l_['base']: continue
    l_['D'] *= FD; l_['W'] *= FW; l_['H'] *= 1 + (FW-1)*.6
    if l_['part'] == 'L': l_['W'] *= 1.25; l_['H'] *= 1.15; l_['D'] *= 1.3
for k_,(e_,w_,d_) in list(FAM.items()):
    if k_!='BASE': FAM[k_]=((e_[0],max(e_[1],FP),e_[2]), w_, [min(1,x*1.15) for x in d_])

# V26 curves (ChatGPT): regional F, muscle exposure M, foundation dominance B
GK = [0, 3, 5, 8, 10, 12, 15, 18, 20, 22, 25]

# Foundation growth
FC = [0, .12, .25, .43, .56, .68,
      .80, .90, .96, .99, 1.0]

# Main muscle growth
MC = [0, .035, .09, .18, .27, .38,
      .55, .72, .83, .92, 1.0]

# Foundation dominance
BC = [1, 1, 1, .98, .94, .88,
      .80, .72, .65, .59, .52]

KG = [0, 5, 8, 12, 15, 18, 20, 22, 25]

# Foundation blend
KB = [.26, .28, .25, .22, .19,
      .16, .14, .12, .10]

# Primary muscle blend
KP = [.19, .20, .18, .15, .12,
      .10, .085, .075, .065]

# Secondary muscle blend
KS = [.17, .18, .16, .13, .10,
      .085, .075, .065, .055]

CAP = float(os.environ.get('CAP', 1.0))
DS = float(os.environ.get('DS', 1.0))

cv = lambda c, s: float(np.interp(s, GK, c))


def taubin(v, f, n=4):
    e = np.vstack([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]); N = len(v)
    W = sparse.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(N, N)).tocsr(); W = ((W + W.T) > 0).astype(float)
    deg = np.asarray(W.sum(1)).ravel(); deg[deg == 0] = 1
    for _ in range(n):
        for c in (.45, -.47): v = v + c * (W @ v / deg[:, None] - v)
    return v


def build(gs):
    t = gs / 25
    hz = (5.18 * (1 + .3 * t) - 1.18) / 4.0
    box = {'T': np.array([2 * (1 + .3 * t), 1 * (1 + .55 * t), 2 * hz]),
           'A': np.array([1 * (1 + .5 * t), 1 * (1 + .55 * t), 2 * hz]),
           'L': np.array([1 * (1 + .4 * t), 1 * (1 + .4 * t), 2 * hz])}
    VOX = float(os.environ.get('VOX', .020))
    parts = {}
    for P in ('T', 'A', 'L'):
        h = box[P] / 2; lumps = []
        for l_ in L:
            if l_['part'] != P: continue
            A = l_['act']
            if gs < A: continue
            f = l_['face']
            if f in ('F', 'B'): fw, fh, th = 2 * h[0], 2 * h[2], 2 * h[1]
            elif f in ('O', 'I'): fw, fh, th = 2 * h[1], 2 * h[2], 2 * h[0]
            else: fw, fh, th = 2 * h[0], 2 * h[1], 2 * h[1]
            g = float(np.interp(
                gs,
                [0, 5, 12, 18, 25],
                [0, .24, .52, .80, 1]
            ))

            if gs <= A:
                continue

            ga = float(np.interp(
                A,
                [0, 5, 12, 18, 25],
                [0, .24, .52, .80, 1]
            ))

            ex = np.clip(
                (g - ga) / (1 - ga),
                0, 1
            )

            # Continuous envelope replaces
            # individual BASE primitives.
            if l_['base']:
                continue

            late = float(np.interp(
                gs,
                [0, 5, 12, 18, 25],
                [0, 0, .18, .65, 1]
            ))

            sw = 1.06 - .06 * late
            sh = 1.04 - .04 * late

            rw = l_['W'] * fw * .5 * sw * l_['asym'][0]
            rh = l_['H'] * fh * .5 * sh * l_['asym'][2]

            tip = l_['D'] * th * ex * DS

            if tip < .25 * VOX:
                continue

            rn = max(
                tip / (.70 + .20 * late),
                (.48 - .13 * late) * min(rw, rh),
                2.3 * VOX
            )

            r = np.array([rw, rn, rh])
            prot = tip
            sides = (1, -1) if (P == 'T' and l_['mir']) else (1,)
            for side in sides:
                Xe, Ye = l_['X'], l_['Y']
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
                if P == 'T' and l_['mir']:

                    if f == 'F' and l_['m'] == 'Chest':
                        if l_['X'] > .15:
                            rr[0] = min(
                                rr[0],
                                abs(c0[0]) + .025
                            )

                    elif f == 'F' and l_['m'] == 'Abs':
                        rr[0] = min(
                            rr[0],
                            max(.001, abs(c0[0]) - .012)
                        )

                    elif f == 'B' and l_['m'] == 'LowerBack':
                        if l_['X'] > .32:
                            rr[0] = min(
                                rr[0],
                                max(.001, abs(c0[0]) - .018)
                            )
                C = c0 + n * (prot - rr[1])                                  # V26: buried centre, tip at the exposure height
                up = np.cross(n, e) if f != 'T' else np.array([0., 1, 0])
                if f != 'T' and up[2] < 0: up = -up
                if f == 'T': up = np.array([0., 1, 0])
                ang = np.radians(l_['rot']) * (side if P == 'T' else 1)
                e2 = e * np.cos(ang) + up * np.sin(ang); z2 = -e * np.sin(ang) + up * np.cos(ang)
                lumps.append((C, np.stack([e2, n, z2]), rr, l_, side))
        ext = h.copy() * 1.8
        for C, R, r, _, _ in lumps: ext = np.maximum(ext, np.abs(C) + r.max() * 1.25)
        ax = [np.arange(-e_ - 3 * VOX, e_ + 3 * VOX, VOX) for e_ in ext]
        X, Y, Z = np.meshgrid(*ax, indexing='ij')
        rb = .03                                                     # v23a box limbs (owner)
        q = np.abs(np.stack([X, Y, Z])) - (h - rb)[:, None, None, None]
        F = (np.linalg.norm(np.maximum(q, 0), axis=0) + np.minimum(q.max(0), 0) - rb).astype(np.float32)
        del q
        # =====================================
        # V28 CONTINUOUS MUSCLE ENVELOPE
        # =====================================

        g = float(np.interp(
            gs,
            [0, 5, 12, 18, 25],
            [0, .24, .52, .80, 1]
        ))

        if g > 0:

            # Fraction measured downward
            # from top of complete part.
            yf = .5 - Z / (2 * h[2])

            if P == 'A':

                knots = [
                    0, .12, .35, .524,
                    .63, .74, .839, 1
                ]

                dx = [
                    .12, .30, .27, .19,
                    .24, .13, 0, 0
                ]

                dy = [
                    .12, .30, .29, .20,
                    .25, .13, 0, 0
                ]

            elif P == 'L':

                knots = [
                    0, .12, .25, .314,
                    .43, .58, .76, .915, 1
                ]

                dx = [
                    .12, .18, .17, .10,
                    .16, .13, .06, 0, 0
                ]

                dy = [
                    .18, .30, .25, .14,
                    .23, .17, .07, 0, 0
                ]

            else:

                knots = [
                    0, .15, .40, .65, .88, 1
                ]

                dx = [
                    .07, .12, .12, .09, .07, .03
                ]

                dy = [
                    .10, .25, .24, .17, .15, .05
                ]

            env = g * float(np.interp(
                gs,
                [0, 5, 8, 12, 15, 18, 20, 22, 25],
                [float(x) for x in os.environ.get('EN', '1,1,.98,.93,.86,.80,.76,.73,.70').split(',')]
            ))
            rx = (
                h[0] + env * DS *
                np.interp(yf, knots, dx) * (2 * h[0])
            )

            ry = (
                h[1] + env * DS *
                np.interp(yf, knots, dy) * (2 * h[1])
            )

            # Rounded superellipse section.
            qx = X / rx
            qy = Y / ry

            e = (
                np.abs(qx)**3.5 +
                np.abs(qy)**3.5
            )**(1 / 3.5)

            radial = (
                (e - 1) *
                np.minimum(rx, ry)
            )

            vertical = np.abs(Z) - h[2]

            # Intersection with vertical extent.
            E = (
                np.hypot(
                    np.maximum(radial, 0),
                    np.maximum(vertical, 0)
                )
                +
                np.minimum(
                    np.maximum(radial, vertical),
                    0
                )
            )

            # Preserve original block geometry.
            F = np.minimum(F, E).astype(np.float32)

            del yf, rx, ry, qx, qy
            del e, radial, vertical, E
        for C, R, r, l_, side in lumps:
            rm = r.max() * 1.5 + .20
            sl = tuple(slice(np.searchsorted(a, c - rm), np.searchsorted(a, c + rm)) for a, c in zip(ax, C))
            Lc = np.einsum('ij,jxyz->ixyz', R, np.stack([X[sl] - C[0], Y[sl] - C[1], Z[sl] - C[2]]))
            Ln = Lc / r[:, None, None, None]
            ft = np.clip((1 - Ln[2]) / 2, 0, 1)                                  # fraction from the top
            (px, pd, pz), wp, dp = FAM[l_['fam']]
            wf = np.interp(ft, PF, wp); df = np.interp(ft, PF, dp)
            xx = (Ln[0] - l_['crown'] * side) / wf
            yy = np.where(Ln[1] > 0, Ln[1] / np.maximum(df, .08), Ln[1])          # outward side follows the profile; root stays full
            phi = (
                np.abs(xx) ** px +
                np.abs(yy) ** pd +
                np.abs(Ln[2]) ** pz - 1.0
            )

            gx = (
                px * np.sign(xx) *
                np.abs(xx) ** (px - 1)
                / np.maximum(r[0] * wf, 1e-6)
            )

            df_out = np.where(
                Ln[1] > 0,
                np.maximum(df, .08),
                1.0
            )

            gy = (
                pd * np.sign(yy) *
                np.abs(yy) ** (pd - 1)
                / np.maximum(r[1] * df_out, 1e-6)
            )

            gz = (
                pz * np.sign(Ln[2]) *
                np.abs(Ln[2]) ** (pz - 1)
                / max(r[2], 1e-6)
            )

            grad = np.sqrt(gx * gx + gy * gy + gz * gz)

            grad = np.maximum(
                grad,
                0.65 / max(r.max(), 1e-6)
            )

            d = phi / grad

            d = np.clip(
                d,
                -2.0 * r.max(),
                 2.0 * r.max()
            )
            ph = l_['ph']
            Lx = Ln[0] * (side if (l_['part'] == 'T' and l_['face'] in ('F', 'B', 'T')) else 1)
            if not l_['base']:

                amp = .022 if l_['m'] in (
                    'Biceps',
                    'Triceps',
                    'Forearms',
                    'Shoulders',
                    'Quads',
                    'Hamstrings'
                ) else .015

                RA=float(os.environ.get('RA','3.0'))
                edge = np.clip((np.sqrt(Ln[0]**2 + Ln[2]**2) - .55) / .45, 0, 1)   # rough outline, smooth middle
                d += amp * r.min() * np.sin(2.2 * Lx + ph[0]) * np.sin(2.0 * Ln[2] + ph[1])
                d += RA * amp * r.min() * edge * (
                    np.sin(3.1 * np.arctan2(Ln[2], Lx) + ph[2]) + .5 * np.sin(5.7 * np.arctan2(Ln[2], Lx) + ph[0]))
            blend = float(np.interp(
                gs,
                [0, 5, 8, 12, 15, 18, 20, 22, 25],
                [float(x) for x in os.environ.get('BL', '.14,.14,.13,.115,.10,.09,.085,.08,.075').split(',')]
            ))

            if P == 'A':
                blend *= .90

            if l_['sec']:
                blend *= .85

            kk = max(
                .8 * VOX,
                min(blend, .38 * min(r[0], r[2]))
            )

            fo = F[sl]

            hh = np.clip(
                .5 + .5 * (fo - d) / kk,
                0, 1
            )

            F[sl] = (
                fo * (1 - hh) +
                d * hh -
                kk * hh * (1 - hh)
            ).astype(np.float32)
        F = ndimage.gaussian_filter(
            F,
            np.interp(gs, [0, 12, 25],
                      [1.15, 1.0, .72]) * .020 / VOX
        )
        v, fc, _, _ = measure.marching_cubes(F, 0.0, spacing=(VOX, VOX, VOX))
        org = np.array([a[0] for a in ax]); v += org
        vs = taubin(
            v, fc,
            int(round(np.interp(
                gs, [0, 12, 25], [5, 4, 2]
            )))
        )
        if P == 'T':                                                     # paintover: V-taper toward the waist
            zf = np.clip((-vs[:, 2] / h[2] - .1) / .9, 0, 1); vs[:, 0] *= 1 - .1 * t * zf
        if P in ('A', 'L'):

            # Fraction measured downwards from top of box.
            yf = .5 - vs[:, 2] / (2 * h[2])

            if P == 'A':
                joint = .524
                taper_start = .735
                taper_end = .839
            else:
                joint = .314
                taper_start = .785
                taper_end = .915

            w = np.clip(
                (yf - taper_start) /
                (taper_end - taper_start),
                0, 1
            )

            w = w * w * (3 - 2 * w)

            # Limit volume near actual hand/foot transition.
            for axis in (0, 1):

                near_end = np.abs(
                    yf - taper_end
                ) < .035

                if near_end.any():
                    current = np.max(
                        np.abs(vs[near_end, axis])
                    )
                else:
                    current = h[axis]

                target = h[axis] * 1.04

                k = min(
                    1.0,
                    target / max(current, 1e-5)
                )

                vs[:, axis] *= 1 - (1 - k) * w

                # Very subtle joint indentation.
                pinch = 1 - (
                    .0 * t *
                    np.exp(
                        -((yf - joint) / .035) ** 2
                    )
                )

                vs[:, axis] *= pinch
            if P == 'L':
                medial = vs[:,0] < -h[0]

                thigh = 1 - np.clip(
                    (yf - .25) / .13, 0, 1
                )

                vs[medial,0] += (
                    -h[0] - vs[medial,0]
                ) * .90 * thigh[medial]
        Fb = ndimage.gaussian_filter(F, 2.2)
        cav = ndimage.map_coordinates(Fb, ((v - org) / VOX).T, order=1, mode='nearest')
        ao = np.clip(-cav / (2.5 * VOX), 0, .18)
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
    waist = zT - hT[2] * .86; hem = zL + hL[2] * .372          # paintover: short shorts end at the R15 knee split (= in-game shorts layer)
    for nm in ('Torso', 'LegR', 'LegL'):
        v, fc, c = out[nm]; c = c.copy()
        m = (v[:, 2] < waist) & (v[:, 2] > hem)
        sh = SHORTS[None] * (1 + .8 * (c[:, :1] / SKIN[0] - 1)) + .012; c[m] = np.clip(sh[m], 0, 1)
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

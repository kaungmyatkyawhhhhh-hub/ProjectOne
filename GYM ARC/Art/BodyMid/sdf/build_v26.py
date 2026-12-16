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
OUT = 'sdf/r26'; os.makedirs(OUT, exist_ok=True)
SKIN = np.array([.86, .86, .86]); SHORTS = np.array([.026, .027, .03])     # #C5A27D, #202123 (linear)
rng = np.random.default_rng(19)
FAM = {  # V26 profiles (ChatGPT): exponents (across, depth, vertical), width [top..bottom], depth [top..bottom]
    'BASE':  ((3.0, 2.6, 3.0), [.95, 1, 1, 1, 1, .98, .92], [.7, .95, 1, 1, 1, .95, .7]),
    'MASS':  ((2.05, 2.05, 2.05), [.75, .95, 1, .98, .92, .8, .6], [.5, .9, 1, .98, .9, .7, .35]),
    'CHUNK': ((2.45, 2.3, 2.45), [.85, .98, 1, 1, .96, .88, .75], [.6, .93, 1, 1, .95, .8, .5]),
    'LOBE':  ((1.9, 1.9, 1.9), [.7, .92, 1, .98, .9, .75, .55], [.45, .88, 1, .97, .85, .6, .3]),
    'TAPER': ((2.3, 2.2, 2.3), [.95, 1, 1, .96, .9, .84, .78], [.65, .95, 1, .97, .9, .78, .6]),
    'SLAB':  ((3.0, 2.4, 2.8), [.9, 1, 1, 1, 1, .97, .9], [.62, .95, 1, 1, .98, .88, .6]),
    'PEC':   ((3.2, 2.9, 2.8), [1, 1, 1, 1, .99, .95, .88], [.5, .82, .97, 1, 1, .96, .72]),
    'WEDGE': ((2.4, 2.2, 2.4), [1, 1, .96, .9, .84, .78, .72], [.7, .96, 1, .96, .88, .75, .58]),
}
PF = [0, .15, .35, .55, .75, .9, 1.0]
L = []
# limb segment maps: R15 upper arm = top 52.4% of our arm box, forearm next 31.5%; upper leg = top 31.4%, lower leg next 60%
SEG = {None: (0, 1), 'ua': (0, .524), 'fa': (.524, .315), 'ul': (.14, .6), 'll': (.56, .34)}
def P_(m, part, face, X, Y, W, H, D, A, prof, rot=0, mir=True, seg=None, sec=False, bD=.12):
    y0, sc = SEG[seg]
    if face != 'T': Y = y0 + sc * Y; H = sc * H
    L.append(dict(m=m, part=part, face=face, X=X, Y=Y, W=W, H=H, D=D, act=A, fam=prof, rot=rot, mir=mir, sec=sec,
                  base=prof == 'BASE', bD=bD, ph=rng.uniform(0, 6.28, 3), asym=np.ones(3), crown=0.0))
T = 'T'
# ---- torso front ----
P_('Chest', T, 'F', .50, .22, .96, .45, .11, 0, 'BASE', mir=False)
P_('Chest', T, 'F', .25, .265, .53, .40, .70, 0, 'MASS', bD=.11)
P_('Chest', T, 'F', .26, .12, .46, .26, .46, 3, 'CHUNK', rot=10, sec=True, bD=.11)
P_('Chest', T, 'F', .075, .27, .24, .32, .34, 5, 'LOBE', bD=.11)
P_('Chest', T, 'O', .12, .25, .38, .39, .23, 5, 'TAPER', bD=.05)
P_('Abs', T, 'F', .50, .69, .85, .64, .085, 0, 'BASE', mir=False)
for Y, H, D, A, pr in ((.465, .17, .34, 3, 'CHUNK'), (.6, .16, .38, 4, 'CHUNK'), (.735, .17, .4, 4, 'CHUNK'), (.875, .2, .37, 5, 'CHUNK')):  # paintover: 4 rows
    P_('Abs', T, 'F', .375, Y, .29, H, D, A, pr, bD=.085)
for X, Y, W, D, A, pr in ((.12, .47, .32, .33, 5, 'WEDGE'), (.13, .61, .33, .37, 6, 'MASS')):
    P_('Obliques', T, 'F', X, Y, W, .15, D, A, pr, rot=18, bD=.09)
P_('Obliques', T, 'O', .20, .52, .50, .36, .29, 5, 'TAPER', bD=.05)
P_('Obliques', T, 'F', .15, .69, .36, .63, .09, 0, 'BASE')
P_('Obliques', T, 'F', .13, .835, .37, .28, .46, 2, 'MASS', bD=.09)
P_('Obliques', T, 'F', .15, .945, .34, .18, .38, 4, 'CHUNK', bD=.09)
P_('Obliques', T, 'O', .42, .78, .90, .43, .40, 1, 'MASS', bD=.05)
# ---- traps ----
P_('Traps', T, 'T', .25, .55, .56, .89, .29, 2, 'MASS', bD=0)
P_('Traps', T, 'F', .23, .035, .45, .23, .24, 3, 'TAPER', rot=-12, bD=.05)
P_('Traps', T, 'B', .29, .095, .47, .29, .42, 2, 'MASS', rot=-12, bD=.14)
# ---- back ----
P_('Back', T, 'B', .50, .25, .99, .49, .14, 0, 'BASE', mir=False)
P_('Lats', T, 'B', .18, .46, .43, .77, .12, 0, 'BASE')
P_('Back', T, 'B', .50, .48, .55, .85, .10, 0, 'BASE', mir=False)
P_('LowerBack', T, 'B', .50, .81, .84, .38, .10, 0, 'BASE', mir=False)
P_('Traps', T, 'B', .37, .30, .31, .35, .34, 3, 'TAPER', sec=True, bD=.14)
P_('Traps', T, 'B', .40, .48, .25, .33, .27, 5, 'WEDGE', sec=True)
P_('Back', T, 'B', .22, .23, .48, .38, .49, 2, 'MASS', bD=.14)
P_('Back', T, 'B', .15, .415, .36, .25, .43, 3, 'MASS')
P_('Back', T, 'B', .18, .345, .30, .15, .27, 6, 'TAPER', sec=True)
P_('Back', T, 'B', .40, .40, .25, .30, .26, 5, 'CHUNK', sec=True)
P_('Back', T, 'B', .41, .225, .22, .18, .22, 6, 'WEDGE', sec=True, bD=.14)
P_('Back', T, 'B', .37, .075, .19, .18, .21, 5, 'TAPER', sec=True, bD=.14)
P_('Lats', T, 'B', .13, .49, .46, .65, .58, 0, 'TAPER')
P_('Lats', T, 'B', .075, .34, .34, .37, .49, 2, 'MASS')
P_('Lats', T, 'B', .22, .68, .33, .36, .35, 4, 'TAPER', bD=.10)
P_('Lats', T, 'O', .78, .44, .62, .66, .44, 1, 'MASS', bD=.05)
P_('LowerBack', T, 'B', .385, .73, .24, .49, .30, 2, 'TAPER', bD=.10)
P_('LowerBack', T, 'B', .405, .48, .18, .29, .19, 4, 'TAPER', sec=True, bD=.10)
P_('LowerBack', T, 'B', .22, .83, .32, .31, .31, 3, 'MASS', bD=.10)
# ---- arm (X > .5 = outer on F/B; O face X 0 front .. 1 back) ----
A_ = 'A'
P_('Shoulders', A_, 'O', .50, .18, .98, .48, .14, 0, 'BASE', seg='ua')
P_('Shoulders', A_, 'F', .62, .18, .78, .43, .47, 1, 'MASS', seg='ua', bD=.15)
P_('Shoulders', A_, 'O', .48, .18, 1.04, .49, .63, 0, 'LOBE', seg='ua', bD=.14)
P_('Shoulders', A_, 'B', .62, .19, .83, .44, .46, 2, 'MASS', seg='ua', bD=.14)
P_('Shoulders', A_, 'T', .50, .50, .91, .90, .22, 2, 'CHUNK', bD=0)
P_('Biceps', A_, 'F', .50, .51, .99, .96, .15, 0, 'BASE', seg='ua')
P_('Biceps', A_, 'O', .50, .49, .98, .94, .12, 0, 'BASE', seg='ua')
P_('Biceps', A_, 'F', .48, .49, .94, .63, .65, 0, 'MASS', seg='ua', bD=.15)
P_('Biceps', A_, 'F', .72, .43, .52, .67, .50, 4, 'TAPER', seg='ua', sec=True, bD=.15)
P_('Biceps', A_, 'O', .22, .63, .67, .48, .43, 3, 'LOBE', seg='ua')
P_('Triceps', A_, 'B', .50, .51, .98, .96, .14, 0, 'BASE', seg='ua')
P_('Triceps', A_, 'B', .30, .46, .65, .80, .58, 0, 'MASS', seg='ua', bD=.14)
P_('Triceps', A_, 'B', .74, .39, .66, .69, .61, 2, 'MASS', seg='ua', bD=.14)
P_('Triceps', A_, 'B', .46, .79, .64, .39, .35, 5, 'LOBE', seg='ua', sec=True, bD=.14)
P_('Triceps', A_, 'O', .76, .48, .58, .75, .40, 3, 'TAPER', seg='ua')
P_('Forearms', A_, 'F', .50, .40, .98, .78, .13, 0, 'BASE', seg='fa')
P_('Forearms', A_, 'B', .50, .40, .98, .78, .13, 0, 'BASE', seg='fa')
P_('Forearms', A_, 'F', .30, .37, .69, .76, .46, 1, 'MASS', seg='fa', bD=.13)
P_('Forearms', A_, 'F', .76, .27, .65, .68, .54, 0, 'TAPER', seg='fa', bD=.13)
P_('Forearms', A_, 'B', .57, .35, .91, .76, .49, 1, 'MASS', seg='fa', bD=.13)
P_('Forearms', A_, 'O', .43, .32, .83, .71, .40, 2, 'TAPER', seg='fa', bD=.05)
P_('Forearms', A_, 'I', .44, .40, .74, .68, .29, 3, 'TAPER', seg='fa', bD=.05)
# ---- leg (X > .5 = outer on F/B; O face X 0 front .. 1 back) ----
G_ = 'L'
P_('Glutes', G_, 'B', .46, .12, .99, .58, .47, 0, 'MASS', seg='ul', bD=.15)
P_('Glutes', G_, 'O', .70, .09, .65, .35, .31, 2, 'LOBE', seg='ul', bD=.15)
P_('Glutes', G_, 'B', .47, .35, .88, .41, .24, 3, 'TAPER', seg='ul', sec=True, bD=.15)
P_('Quads', G_, 'F', .5, .46, 1.0, 1.0, .17, 0, 'BASE', seg='ul')
P_('Quads', G_, 'O', .5, .44, 1.0, 1.0, .15, 0, 'BASE', seg='ul')
P_('Hamstrings', G_, 'B', .5, .45, .98, .98, .15, 0, 'BASE', seg='ul')
P_('Quads', G_, 'I', .5, .5, .95, .97, .10, 0, 'BASE', seg='ul')
P_('Quads', G_, 'F', .49, .43, .69, .93, .63, 0, 'MASS', seg='ul', bD=.17)
P_('Quads', G_, 'F', .79, .40, .72, .98, .69, 1, 'MASS', seg='ul', bD=.17)
P_('Quads', G_, 'F', .24, .73, .64, .55, .51, 3, 'LOBE', seg='ul', bD=.17)
P_('Quads', G_, 'O', .37, .45, .99, .99, .59, 1, 'MASS', seg='ul', bD=.15)
P_('Quads', G_, 'I', .38, .36, .85, .78, .38, 2, 'TAPER', seg='ul', bD=.10)
P_('Hamstrings', G_, 'B', .74, .47, .69, .92, .51, 2, 'MASS', seg='ul', bD=.15)
P_('Hamstrings', G_, 'B', .27, .51, .67, .92, .48, 3, 'TAPER', seg='ul', bD=.15)
P_('Hamstrings', G_, 'O', .82, .52, .52, .83, .34, 4, 'TAPER', seg='ul', bD=.15)
P_('Quads', G_, 'F', .75, .045, .72, .21, .35, 3, 'TAPER', seg='ll', bD=.10)
P_('Quads', G_, 'F', .49, .035, .66, .19, .29, 3, 'TAPER', seg='ll', bD=.10)
P_('Quads', G_, 'F', .22, .035, .59, .18, .31, 4, 'LOBE', seg='ll', bD=.10)
P_('Quads', G_, 'O', .40, .055, .79, .24, .30, 3, 'TAPER', seg='ll', bD=.10)
P_('Calves', G_, 'F', .5, .09, .91, .23, .10, 0, 'BASE', seg='ll')
P_('Calves', G_, 'I', .43, .08, .69, .21, .12, 3, 'TAPER', seg='ll', bD=0)
P_('Calves', G_, 'O', .43, .08, .72, .21, .13, 3, 'TAPER', seg='ll', bD=.075)
P_('Calves', G_, 'B', .5, .075, .74, .19, .07, 4, 'BASE', seg='ll')
P_('Calves', G_, 'B', .5, .40, .97, .78, .10, 0, 'BASE', seg='ll')
P_('Calves', G_, 'O', .55, .39, .93, .76, .075, 0, 'BASE', seg='ll')
P_('Calves', G_, 'B', .27, .30, .73, .59, .38, 2, 'MASS', seg='ll', bD=.10)
P_('Calves', G_, 'B', .73, .25, .65, .53, .34, 2, 'MASS', seg='ll', bD=.10)
P_('Calves', G_, 'I', .66, .31, .68, .65, .31, 3, 'TAPER', seg='ll', bD=0)
P_('Calves', G_, 'O', .70, .27, .66, .59, .29, 3, 'MASS', seg='ll', bD=.075)
P_('Calves', G_, 'B', .5, .52, .80, .49, .22, 5, 'TAPER', seg='ll', bD=.10)
P_('Calves', G_, 'B', .5, .77, .30, .36, .035, 7, 'TAPER', seg='ll', bD=.0)
P_('Calves', G_, 'F', .5, .42, .93, .78, .045, 0, 'BASE', seg='ll')
P_('Calves', G_, 'F', .65, .37, .42, .70, .085, 4, 'TAPER', seg='ll', bD=.045)
P_('Calves', G_, 'O', .22, .42, .37, .66, .095, 5, 'TAPER', seg='ll', bD=.075)
for l_ in L: l_['ph'] = rng.uniform(0, 6.28, 3); l_['asym'] = 1 + rng.uniform(-.04, .04, 3); l_['crown'] = 0.0


# ---- blind ChatGPT round 1 (6.5/10): more mass, heavier shoulders/forearms/thighs, chunkier pecs/abs, softer grooves ----
for l_ in L:
    m, f, b = l_['m'], l_['face'], l_['base']
    if b: continue
    if m == 'Shoulders':
        l_['D'] *= 1.3 if f == 'O' else 1.22; l_['H'] *= 1.2; l_['Y'] += .02; l_['W'] *= 1.08
        if l_['fam'] == 'LOBE': l_['fam'] = 'CHUNK'
    elif m == 'Biceps': l_['D'] *= 1.2; l_['W'] *= 1.05
    elif m == 'Triceps': l_['D'] *= 1.28; l_['W'] *= 1.05
    elif m == 'Forearms': l_['D'] *= 1.35; l_['H'] *= 1.25; l_['Y'] += .02
    elif m == 'Chest':
        l_['W'] *= 1.12
        if l_['fam'] == 'MASS': l_['fam'] = 'CHUNK'; l_['H'] *= 1.1; l_['Y'] += .015
    elif m == 'Quads': l_['D'] *= 1.18; l_['W'] *= 1.12
    elif m == 'Hamstrings': l_['D'] *= 1.25
    elif m == 'Calves': l_['D'] *= 1.22; l_['W'] *= 1.06
    elif m == 'Abs':
        l_['D'] *= 1.2; l_['W'] *= 1.06
        if l_['Y'] > .7: l_['H'] *= 1.15
    elif m == 'Obliques': l_['D'] *= 1.25
    elif m == 'Lats': l_['W'] *= 1.2; l_['D'] *= 1.1
    elif m == 'Traps': l_['D'] *= 1.15; l_['W'] *= 1.1
    l_['asym'] = 1 + rng.uniform(-.08, .08, 3)


# ---- blind ChatGPT round 2 (6.5/7.5): legs, slab pecs, compact shoulders, heavier arms, simpler abs ----
for l_ in L:
    m, f, b = l_['m'], l_['face'], l_['base']
    if b: continue
    l_['W'] *= 1.12; l_['H'] *= 1.06                                  # broader attachments, overlap
    if m == 'Quads': l_['D'] *= 1.4; l_['W'] *= 1.2
    elif m == 'Hamstrings': l_['D'] *= 1.35; l_['W'] *= 1.1
    elif m == 'Glutes': l_['D'] *= 1.1
    elif m == 'Chest' and l_['fam'] in ('CHUNK',) and l_['Y'] > .2: l_['fam'] = 'SLAB'; l_['D'] *= 1.2; l_['W'] *= 1.06
    elif m == 'Chest' and l_['Y'] < .2: l_['Y'] += .04; l_['sec'] = True
    elif m == 'Shoulders':
        if f == 'O': l_['D'] *= .82
        else: l_['D'] *= 1.2
        l_['H'] *= 1.15; l_['sec'] = True
    elif m == 'Biceps':
        l_['D'] *= 1.17
        if l_['fam'] == 'LOBE': l_['fam'] = 'WEDGE'
    elif m == 'Triceps': l_['D'] *= 1.2
    elif m == 'Forearms': l_['D'] *= 1.3; l_['H'] *= 1.2; l_['Y'] += .03
    elif m == 'Abs': l_['W'] *= 1.1; l_['D'] *= 1.15; l_['sec'] = True
    elif m == 'Obliques': l_['D'] *= 1.15; l_['H'] *= 1.1
    elif m == 'Traps': l_['D'] *= 1.17
    elif m == 'LowerBack': l_['D'] *= 1.15
    elif m == 'Lats' and l_['Y'] > .6: l_['W'] *= 1.2


for l_ in L:                                                          # round 2b: calves read from the front (side wraps), shin fuller
    if l_['m'] == 'Calves' and not l_['base']:
        if l_['face'] in ('O', 'I'): l_['D'] *= 1.6; l_['H'] *= 1.15
        elif l_['face'] == 'B': l_['D'] *= 1.25
        elif l_['face'] == 'F': l_['D'] *= 1.6; l_['W'] *= 1.3


# ---- blind ChatGPT round 3 (7.5/8.5) ----
for l_ in L:
    m, f, b = l_['m'], l_['face'], l_['base']
    if b: continue
    if m in ('Biceps', 'Triceps'):
        l_['D'] *= 1.2; l_['H'] *= 1.35; l_['W'] *= .9
        if l_['fam'] in ('CHUNK', 'WEDGE'): l_['fam'] = 'MASS'
    elif m == 'Chest' and l_['fam'] == 'SLAB': l_['fam'] = 'PEC'; l_['H'] *= 1.12; l_['Y'] += .02; l_['D'] *= 1.1
    elif m == 'Quads':
        l_['D'] *= 1.25
        if l_['face'] == 'F' and l_['X'] < .3 and l_['Y'] > .2: l_['Y'] -= .06; l_['W'] *= 1.1; l_['D'] *= 1.15
    elif m == 'Shoulders': l_['D'] *= 1.12; l_['W'] *= .9; l_['H'] *= 1.12; l_['fam'] = 'MASS' if l_['fam'] != 'CHUNK' else 'LOBE'
    elif m == 'Abs': l_['D'] *= 1.15; l_['fam'] = 'MASS'
    elif m == 'Obliques': l_['rot'] += rng.uniform(-8, 8)
    elif m == 'Lats': l_['W'] *= 1.12
    elif m in ('Traps', 'Back', 'LowerBack') and l_['sec']: l_['sec'] = False; l_['D'] *= 1.3


# ---- blind ChatGPT round 4 (7.6/8.5) ----
P_('Lats', T, 'B', .1, .55, .2, .16, .4, 8, 'MASS', rot=15, sec=True)      # secondary bulges break the smooth lat
P_('Lats', T, 'B', .2, .62, .18, .14, .36, 9, 'LOBE', rot=-10, sec=True)
P_('Forearms', A_, 'F', .55, .62, .45, .35, .45, 4, 'LOBE', seg='fa', bD=.13)
for l_ in L:
    m, f, b = l_['m'], l_['face'], l_['base']
    if b: continue
    l_['asym'] = 1 + rng.uniform(-.12, .12, 3)
    if m == 'Chest' and l_['fam'] == 'PEC': l_['W'] *= 1.17; l_['H'] *= .88
    elif m == 'Shoulders': l_['D'] *= 1.15; l_['fam'] = 'CHUNK'
    elif m == 'Abs': l_['W'] *= 1.17; l_['H'] *= .92; l_['fam'] = 'CHUNK'
    elif m == 'Obliques' and l_['face'] == 'F' and l_['Y'] < .65: l_['rot'] = 6; l_['fam'] = 'MASS'
    elif m in ('Biceps', 'Triceps'): l_['D'] *= 1.12
    elif m == 'Forearms':
        l_['D'] *= 1.2
        if l_['fam'] == 'TAPER': l_['fam'] = 'MASS'
    elif m == 'Lats': l_['D'] *= 1.15
    elif m == 'Traps': l_['W'] *= 1.15; l_['fam'] = 'CHUNK' if l_['fam'] == 'MASS' else l_['fam']


# ---- blind ChatGPT round 5 (7.6/8.5): no diamonds, overlapping arm lobes, vertical thigh lobes, flatter upper back ----
for l_ in L:
    m, f, b = l_['m'], l_['face'], l_['base']
    if b: continue
    if m in ('Shoulders', 'Biceps', 'Triceps', 'Forearms'):
        l_['sec'] = True; l_['H'] *= 1.12; l_['D'] *= 1.1
        if m == 'Forearms': l_['H'] *= 1.15; l_['fam'] = 'MASS' if l_['fam'] in ('TAPER', 'LOBE') else l_['fam']
    elif m == 'Chest' and l_['fam'] == 'PEC': l_['H'] *= 1.15; l_['W'] *= 1.06
    elif m == 'Back' and l_['Y'] < .3 and l_['X'] < .3: l_['D'] *= .78; l_['W'] *= 1.2; l_['fam'] = 'CHUNK'
    elif m == 'Abs': l_['W'] *= 1.1; l_['fam'] = 'SLAB'
    elif m == 'Obliques' and l_['Y'] > .65: l_['D'] *= 1.15; l_['W'] *= 1.15
    elif m == 'Lats' and not l_['sec']: l_['W'] *= 1.1
    elif m in ('Quads', 'Hamstrings'):
        if f == 'O': l_['D'] *= .8
        else: l_['D'] *= 1.25; l_['H'] *= 1.1; l_['W'] *= .95
    elif m == 'Glutes' and f == 'O': l_['D'] *= .75


for l_ in L:                                                          # width check (ChatGPT: 5.8-6.5 head widths): trim arm sides
    if l_['part'] == 'A' and not l_['base']:
        if l_['face'] == 'O': l_['D'] *= .78
        elif l_['face'] == 'I': l_['D'] *= .55


# ---- blind round 6 (7.5/8.5): taller rounded forearms, wide flat pecs, slab abs ----
for l_ in L:
    m, b = l_['m'], l_['base']
    if b: continue
    if m == 'Forearms': l_['H'] *= 1.3; l_['W'] *= .85; l_['Y'] += .04; l_['fam'] = 'MASS'
    elif m == 'Chest' and l_['fam'] == 'PEC': l_['W'] *= 1.15
    elif m == 'Abs': l_['W'] *= 1.1; l_['H'] *= .92
    elif m in ('Biceps', 'Shoulders') and l_['face'] in ('O', 'F'): l_['W'] *= 1.1; l_['asym'] = 1 + rng.uniform(-.15, .15, 3)


# ---- paintover pass: legs = big bare quad lobes down to ~60% + side-bulging calves; calves bigger ----
for l_ in L:
    if l_['base']: continue
    if l_['m'] == 'Quads' and l_['face'] in ('F', 'I'): l_['D'] *= 1.15
    if l_['m'] == 'Calves' and l_['face'] in ('O', 'I', 'B'): l_['D'] *= 1.25; l_['W'] *= 1.1


# ---- slab fix: drop knee/continuation discs, keep lumps out of the hand/foot zone, inner thigh shallower ----
L[:] = [l_ for l_ in L if not (l_['part'] == 'L' and ((l_['m'] == 'Quads' and l_['Y'] > .5) or (l_['m'] == 'Calves' and l_['Y'] < .57 and l_['H'] < .12)))]
for l_ in L:
    lim = .80 if l_['part'] == 'A' else (.86 if l_['part'] == 'L' else 9)
    if l_['Y'] + l_['H'] / 2 > lim and l_['face'] != 'T':
        H2 = max(lim - (l_['Y'] - l_['H'] / 2), .08); l_['Y'] = lim - H2 / 2; l_['H'] = H2
    if l_['part'] == 'L' and l_['face'] == 'I' and not l_['base']: l_['D'] *= .5


for l_ in L:                                                          # legs = two vertical columns ~torso width (paintover)
    if l_['part'] == 'L' and not l_['base']:
        if l_['face'] == 'O': l_['D'] *= .45
        elif l_['face'] in ('F', 'B'): l_['W'] *= .8; l_['H'] *= 1.15


for l_ in L:                                                          # blind J fixes: pecs +20%, delts +15%, arms more bulbous, abs thicker
    if l_['base']: continue
    m_ = l_['m']
    if m_ == 'Chest': l_['D'] *= 1.2; l_['W'] *= 1.05
    elif m_ == 'Shoulders': l_['D'] *= 1.15; l_['asym'] = l_['asym'] * [1.08, 1, .95]
    elif m_ in ('Biceps', 'Triceps'): l_['D'] *= 1.12
    elif m_ == 'Abs': l_['D'] *= 1.15; l_['W'] *= 1.1
    elif m_ == 'Obliques': l_['D'] *= 1.1

# V26 curves (ChatGPT): regional F, muscle exposure M, foundation dominance B
GK = [0, 3, 5, 8, 10, 12, 15, 18, 20, 22, 25]
FC = [0, .18, .34, .56, .69, .80, .91, .97, 1, 1, 1]
MC = [0, .035, .08, .18, .28, .40, .56, .72, .82, .91, 1]
BC = [1, 1, 1, 1, 1, .97, .88, .78, .72, .67, .62]
KG = [0, 5, 8, 12, 15, 18, 20, 22, 25]
KB = [.38, .40, .38, .35, .32, .29, .27, .25, .23]
KP = [.32, .34, .30, .25, .20, .15, .125, .105, .085]
KS = [.36, .38, .34, .32, .29, .27, .25, .24, .22]
CAP = float(os.environ.get('CAP', 1.0))                     # projection never exceeds the footprint radius
DS = float(os.environ.get('DS', .65))                       # global depth scale (D units -> our boxes)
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
    VOX = .02 + .012 * t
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
            tt = min((gs - A) / max(25 - A, 1), 1)
            fade = np.clip((gs - A) / 3, 0, 1); fade = fade * fade * (3 - 2 * fade)
            if l_['base']:
                tip = l_['D'] * th * cv(FC, gs) * cv(BC, gs) / .62
                Rn = max(l_['D'] * th, 2.3 * VOX); sw, sh = .85 + .15 * tt, .87 + .13 * tt
            else:
                m0 = cv(MC, A); ex = np.clip((cv(MC, gs) - m0) / max(1 - m0, 1e-4), 0, 1) * (fade if A > 0 else 1)
                tip = l_['bD'] * th * cv(FC, gs) * cv(BC, gs) / .62 + max(l_['D'] - l_['bD'], 0) * th * ex
                Rn = max(l_['D'] * th * (.6 + .65 * tt), 2.3 * VOX); sw, sh = .85 + .15 * tt, .87 + .13 * tt
            if tip < .5 * VOX and l_['base']: continue
            r = np.array([l_['W'] * fw / 2 * sw, Rn, l_['H'] * fh / 2 * sh]) * l_['asym']
            if min(r[0], r[2]) < 2.2 * VOX: continue
            tip = min(tip * DS, CAP * min(r[0], r[2])); r[1] = float(np.clip(r[1] * DS, max(tip * .62, 2.3 * VOX), max(.85 * min(r[0], r[2]), tip * .62, 2.3 * VOX)))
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
                if P == 'T' and f in ('F', 'B') and l_['mir']: rr[0] = min(rr[0], abs(c0[0]) * 1.0 + (.01 if f == 'F' else -.02))   # sternum gap
                C = c0 + n * (prot - rr[1])                                  # V26: buried centre, tip at the exposure height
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
        rb = .03                                                     # v23a box limbs (owner)
        q = np.abs(np.stack([X, Y, Z])) - (h - rb)[:, None, None, None]
        F = (np.linalg.norm(np.maximum(q, 0), axis=0) + np.minimum(q.max(0), 0) - rb).astype(np.float32)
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
            if not l_['base']: d += (.05 if l_['m'] in ('Biceps', 'Triceps', 'Forearms', 'Shoulders') else .035) * r.max() * np.sin(2.2 * Lx + ph[0]) * np.sin(2.0 * Ln[2] + ph[1])   # 5-10% irregular contour
            kk = max(float(np.interp(gs, KG, KB if l_['base'] else (KS if l_['sec'] else KP))) * r.min(), 1e-4)
            fo = F[sl]; hh = np.clip(.5 + .5 * (fo - d) / kk, 0, 1)
            F[sl] = (fo * (1 - hh) + d * hh - kk * hh * (1 - hh)).astype(np.float32)
        F = ndimage.gaussian_filter(F, .6)
        v, fc, _, _ = measure.marching_cubes(F, 0.0, spacing=(VOX, VOX, VOX))
        org = np.array([a[0] for a in ax]); v += org
        vs = taubin(v, fc, 8)
        if P == 'T':                                                     # paintover: V-taper toward the waist
            zf = np.clip((-vs[:, 2] / h[2] - .1) / .9, 0, 1); vs[:, 0] *= 1 - .1 * t * zf
        if P == 'L':
            H2 = h[2]; fb = (vs[:, 2] + H2) / (2 * H2)                      # 0 = bottom (wrist/ankle end) .. 1 = top
            endf = .161 if P == 'A' else .085                                # wrist / ankle height fraction
            jf = .476 if P == 'A' else .686                                  # elbow / knee
            sl = np.abs(fb - endf) < .03
            tgt = .54 * (1 + 1.1 * t)                                          # half width at the wrist/ankle: stock hand/foot + a bit
            for ax_i in (0, 1):
                cur = max(np.abs(vs[sl, ax_i]).max(), 1e-3) if sl.any() else tgt
                k = min(1.0, tgt / cur)
                w = np.clip((.36 - fb) / (.36 - endf), 0, 1); w = w * w * (3 - 2 * w)   # 0 above mid .. 1 at the wrist and below
                pinch = 1 - .07 * np.exp(-((fb - jf) / .06) ** 2) * min(1, t * 3)
                vs[:, ax_i] *= (1 - (1 - k) * w) * pinch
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
    waist = zT - hT[2] * .86; hem = zL + hL[2] * .372          # paintover: short shorts end at the R15 knee split (= in-game shorts layer)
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

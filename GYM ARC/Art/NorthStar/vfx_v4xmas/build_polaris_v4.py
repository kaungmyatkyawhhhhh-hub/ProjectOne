# POLARIS COMPASS v3 (23 Dec 2026, lifting). Vault skill roblox-3d-model-from-sheet (1, 1a, 1e, 2-4).
# Shapes: sheet/polaris_sheet_v3_gemini.jpg, radii measured by analyse_sheet.py + the ray scan written in "00 build notes.md".
# Same piece names, pivots and frame as v2, so Shared.VFX.PolarisCompass places them unchanged:
#   face-on in the XZ plane, -Y = the front (away from the back); SIGIL flat in XY, +Z up; units = studs, star 4.2 tall.
# Corner colours hold a multiplier for the part's Color: metal tone x soft contact shadow (short rays, no sun, no lines).
# Run: blender -b --python build_polaris_v3.py
import bpy, bmesh, math, json, os
from mathutils import Vector
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = HERE + '/mesh'
bpy.ops.wm.read_factory_settings(use_empty=True); scene = bpy.context.scene
COL = dict(light='#FFF3C4', gold='#FFC94D', ice='#A6DBF7', white='#FFFFFF', red='#A81E2E')
DEEP = (0.54, 0.35, 0.07)  # #8A5A12
rgb = lambda h: tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))
P = lambda x, z, y=0.0: Vector((x, y, z))
pol = lambda r, a, y=0.0: P(r * math.sin(a), r * math.cos(a), y)  # a from north, clockwise seen from the front
D2 = math.radians
parts = {}

def solid(name, v, f, tone=1.0, smooth=False):  # tone = metal brightness of this shell
    parts.setdefault(name, []).append(([Vector(q) for q in v], [list(q) for q in f], tone, smooth))

def lathe(name, prof, seg, tone=1.0):  # closed profile of (r, y) round the Y axis; r = 0 is not used
    n = len(prof); v = [pol(r, 2 * math.pi * s / seg, y) for s in range(seg) for r, y in prof]
    solid(name, v, [[s * n + q, s * n + (q + 1) % n, ((s + 1) % seg) * n + (q + 1) % n, ((s + 1) % seg) * n + q] for s in range(seg) for q in range(n)], tone, True)

def disc(name, prof, seg, tone=1.0):  # profile front centre -> back centre
    v = [P(0, 0, prof[0][1])] + [pol(r, 2 * math.pi * s / seg, y) for r, y in prof[1:-1] for s in range(seg)] + [P(0, 0, prof[-1][1])]
    k = len(prof) - 2; f = []
    for s in range(seg):
        t = (s + 1) % seg; f.append([0, 1 + s, 1 + t]); f.append([len(v) - 1, 1 + (k - 1) * seg + t, 1 + (k - 1) * seg + s])
        for i in range(k - 1): f.append([1 + i * seg + s, 1 + (i + 1) * seg + s, 1 + (i + 1) * seg + t, 1 + i * seg + t])
    solid(name, v, f, tone, True)

def pointer(name, a, r0, rw, r1, hw, h, tone=1.0, back=True):  # needle: inner point, widest at rw, outer point, a ridge crest both sides
    u, t = pol(1, a), pol(1, a + math.pi / 2)
    v = [u * r0, u * rw + t * hw, u * r1, u * rw - t * hw, u * rw + P(0, 0, -h), u * rw + P(0, 0, h if back else 0.02)]
    solid(name, v, [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [1, 0, 5], [2, 1, 5], [3, 2, 5], [0, 3, 5]], tone)

def block(name, a, r0, r1, hw, y0, y1, tone=1.0):
    u, t = pol(1, a), pol(1, a + math.pi / 2)
    v = [u * r + t * s * hw + P(0, 0, y) for y in (y0, y1) for r, s in ((r0, -1), (r0, 1), (r1, 1), (r1, -1))]
    solid(name, v, [[0, 1, 2, 3], [7, 6, 5, 4]] + [[i, (i + 1) % 4, 4 + (i + 1) % 4, 4 + i] for i in range(4)], tone)

def ball(name, c, rx, ry, seg=8, tone=1.0):  # flattened dome, ry along the depth
    v = [c + P(0, 0, -ry)] + [c + pol(rx * math.sin(p), 2 * math.pi * s / seg, -ry * math.cos(p)) for p in (D2(50), D2(90), D2(130)) for s in range(seg)] + [c + P(0, 0, ry)]
    f = []
    for s in range(seg):
        t = (s + 1) % seg; f += [[0, 1 + s, 1 + t], [len(v) - 1, 1 + 2 * seg + t, 1 + 2 * seg + s]] + [[1 + i * seg + s, 1 + (i + 1) * seg + s, 1 + (i + 1) * seg + t, 1 + i * seg + t] for i in range(2)]
    solid(name, v, f, tone, True)

# ---- STAR: long rays 1.0, diagonals 0.832, valleys 0.431 of the half height (sheet); ridge + thin bevelled rim
R = 2.1; HD = 0.33; RC = 0.3  # the halves start at RC, hidden under the collar, so nothing meets on the axis
lit = lambda k, side: pol(1, D2(45 * k) + side * D2(90)).dot(Vector((-0.6, 0, 0.8))) > 0  # light from the upper left
half = [(k, side) for k in range(8) for side in (-1, 1)]  # clockwise; neighbours of one colour become ONE closed shell
st = next(i for i in range(16) if lit(*half[i]) != lit(*half[i - 1])); half = half[st:] + half[:st]; runs = []
for q in half:
    if runs and lit(*runs[-1][-1]) == lit(*q): runs[-1].append(q)
    else: runs.append([q])
for run in runs:
    v, f, ix = [], [], {}
    def I(key, co):
        if key not in ix: ix[key] = len(v); v.append(co)
        return ix[key]
    for n, (k, side) in enumerate(run):
        a = D2(45 * k); L = R * (1.0 if k % 2 == 0 else 0.81); w = (2 * k + side) % 16; av = a + side * D2(22.5)
        rid = lambda r, y0=HD, y1=0.07: y0 + (y1 - y0) * r / (L * 0.93)
        val = lambda r, y0=HD, y1=0.12: y0 + (y1 - y0) * r / (0.392 * R)
        g = {}
        for sg in (-1, 1):
            g[sg] = [I(('r', k, sg), pol(RC, a, sg * rid(RC))), I(('t', k, sg), pol(L * 0.93, a, sg * 0.07)), I(('v', w, sg), pol(0.392 * R, av, sg * 0.12)), I(('i', w, sg), pol(RC, av, sg * val(RC)))]
        tip, vo = I(('tip', k), pol(L, a)), I(('vo', w), pol(0.431 * R, av))
        for sg in (-1, 1): q = g[sg]; f += [q[:], [q[1], tip, vo, q[2]]]
        f.append([g[-1][0], g[-1][3], g[1][3], g[1][0]])
        ridge, valley = [g[-1][0], g[-1][1], tip, g[1][1], g[1][0]], [g[-1][3], g[-1][2], vo, g[1][2], g[1][3]]
        first, last = (ridge, valley) if side == 1 else (valley, ridge)  # clockwise order: a side -1 half runs valley -> ridge
        if n == 0: f.append(first)
        if n == len(run) - 1: f.append(last)
    solid('NSC_StarLight' if lit(*run[0]) else 'NSC_StarMain', v, f, 1.0)
# collar the diamond sits on (sheet: bevelled step round the hub), a smaller stepped boss behind
disc('NSC_StarMain', [(0, -0.24), (0.50, -0.24), (0.525, -0.20), (0.525, -0.10), (0.42, 0.20), (0.40, 0.36), (0.32, 0.41), (0, 0.41)], 24, 0.86)
# ---- CORE: round diamond (table to the front), gold bezel, eight claws. Sheet side view: table 0.21, bezel 0.125, point 0.28 of the width
yb = -0.24; G = 0.445; yg = yb - 0.07
lathe('NSC_StarMain', [(0.43, yb), (0.43, yb - 0.11), (0.455, yb - 0.135), (0.485, yb - 0.115), (0.495, yb - 0.02), (0.495, yb)], 32)
for i in range(8):
    a = D2(45 * i); pointer('NSC_StarLight', a, 0.36, 0.475, 0.52, 0.042, 0, 1.0)
    vs, fs, tn, sm = parts['NSC_StarLight'].pop(); u, t = pol(1, a), pol(1, a + math.pi / 2)
    v = [u * 0.365 + P(0, 0, yb - 0.215), u * 0.455 + t * 0.045 + P(0, 0, yb - 0.10), u * 0.525 + t * 0.03 + P(0, 0, yb), u * 0.525 - t * 0.03 + P(0, 0, yb), u * 0.455 - t * 0.045 + P(0, 0, yb - 0.10), u * 0.46 + P(0, 0, yb - 0.20), u * 0.40 + P(0, 0, yb - 0.02)]
    solid('NSC_StarLight', v, [[0, 5, 1], [0, 4, 5], [1, 5, 2], [5, 3, 2], [5, 4, 3], [0, 1, 6], [1, 2, 6], [2, 3, 6], [3, 4, 6], [4, 0, 6]], tn)
yt = yb - 0.29; T = 0.265
tb = [pol(T, D2(45 * i), yt) for i in range(8)]; gd = [pol(G, D2(22.5 * i), yg) for i in range(16)]; f = [[i for i in range(8)]]
v = tb + gd + [P(0, 0, yb + 0.20)]
for i in range(8):
    j = (i + 1) % 8; f += [[i, j, 8 + 2 * i + 1], [i, 8 + (2 * i - 1) % 16, 8 + 2 * i], [i, 8 + 2 * i, 8 + 2 * i + 1]]
f += [[8 + i, 8 + (i + 1) % 16, 24] for i in range(16)]
solid('NSC_Core', v, f)
disc('NSC_CoreGlow', [(0, yt - 0.022), (T * 0.36, yt - 0.018), (T * 0.42, yt + 0.02), (0, yt + 0.02)], 8)
# ---- RING A: proportions from the ASSEMBLED sheet (the star reaches past it), section from the parts sheet: sunk channel with
#      raised ticks, raised outer lip, four pointers. It lies behind the star.
A = 1.66  # v4 (owner 23 Dec: "north star is a christmas aura so it must look like that theme too"): the dial is a fir wreath
lathe('NSC_RingA', [(r, y) for r, y in ((1.24, -.03), (1.28, -.09), (1.34, -.09), (1.38, -.03), (1.38, .05), (1.24, .05))], 48, 0.9)  # thin gold hoop inside
import random; rnd = random.Random(7); W = 'NSC_Wreath'
G1, G2, SNOW, CR, AU, IC = (.05, .30, .16), (.13, .50, .27), (.90, .95, 1.0), (.80, .07, .10), (1.0, .74, .25), (.55, .82, 1.0)
v = []; f = []; n = 32  # a dark round core, so no gap shows between the sprigs
for s_ in range(n):
    for k in range(6): q = 2 * math.pi * k / 6; v.append(pol(1.62 + .15 * math.cos(q), 2 * math.pi * s_ / n, .02 + .13 * math.sin(q)))
f = [[s_ * 6 + k, s_ * 6 + (k + 1) % 6, ((s_ + 1) % n) * 6 + (k + 1) % 6, ((s_ + 1) % n) * 6 + k] for s_ in range(n) for k in range(6)]; solid(W, v, f, (.03, .17, .09), True)
def sprig(a, r, ln, wd, turn, lift, col, snow):  # one fir leaf: a ridged blade, root on the core, tip out; snow on the tip half
    o = pol(r, a, -.06 - .05 * lift); u = (pol(1, a) * math.cos(turn) + pol(1, a + math.pi / 2) * math.sin(turn) + P(0, 0, -.45 * lift)).normalized(); w = u.cross(P(0, 0, 1)).normalized(); nrm = w.cross(u).normalized(); nrm = nrm if nrm.y < 0 else -nrm
    vs = [o - w * wd * .35, o + u * ln * .45 - w * wd, o + u * ln, o + u * ln * .45 + w * wd, o + w * wd * .35, o + u * ln * .4 + nrm * wd * .8, o + u * ln * .3 - nrm * wd * .4]
    fs = [[0, 1, 5], [1, 2, 5], [2, 3, 5], [3, 4, 5], [4, 0, 5], [1, 0, 6], [2, 1, 6], [3, 2, 6], [4, 3, 6], [0, 4, 6]]; dk = tuple(c * .55 for c in col)
    solid(W, vs, fs, [dk, col, SNOW if snow else col, col, dk, SNOW if snow else col, dk])
for k in range(44):
    a = 2 * math.pi * k / 44
    for side in (-1, 1):  # leaves run clockwise and lean out / in, like a tied wreath
        for lf in (0, 1):
            tn = (math.pi / 2 - side * (.50 + .35 * rnd.random())) if side == 1 else (math.pi / 2 + .55 + .3 * rnd.random())
            sprig(a + rnd.uniform(-.03, .03), 1.62 + side * .05, .44 + .12 * rnd.random(), .075, tn, .3 + 1.1 * lf * rnd.random(), G2 if rnd.random() < .5 else G1, lf == 1 and pol(1, a).z > -.35 and rnd.random() < .42)
for k in range(12):  # baubles, none under the bow
    a = D2(30 * k + 15); c = pol(1.62 + (.10 if k % 2 else -.06), a, -.24); ball(W, c, .125, .125, 10, (CR, AU, IC)[k % 3]); ball(W, c + pol(.12, a, 0), .04, .04, 6, AU)
for k in range(24):  # string lights (their own part: NSC_RingANotch, neon)
    a = D2(15 * k + 7.5 * 0); ball('NSC_RingANotch', pol(1.62 + .13 * math.sin(k * 2.4), a, -.25), .05, .06, 6)
def bow(c, s):  # red ribbon bow: two fat loops, a knot, two tails; gold edge comes from the lighter outer faces
    for sd in (-1, 1):
        o = [(.03, .07), (.20, .22), (.44, .33), (.64, .27), (.69, .04), (.58, -.15), (.36, -.16), (.15, -.08), (.03, -.05)]; n = len(o); mid = (.40, .07)  # a plump loop with a dark fold inside
        ins = [(mid[0] + (x - mid[0]) * .48, mid[1] + (z - mid[1]) * .42) for x, z in o]; vs = [c + Vector((sd * x, y, z)) * s for q, y in ((o, .04), (o, -.10), (ins, -.20), (ins, -.10)) for x, z in q] + [c + Vector((sd * mid[0], -.10, mid[1])) * s, c + Vector((sd * mid[0], .06, mid[1])) * s]; f = []
        for i in range(n):
            q = (i + 1) % n; f += [[i, q, n + q, n + i], [n + i, n + q, 2 * n + q, 2 * n + i], [2 * n + i, 2 * n + q, 3 * n + q, 3 * n + i], [3 * n + i, 3 * n + q, 4 * n], [q, i, 4 * n + 1]]
        solid(W, vs, f, [CR] * (3 * n) + [tuple(q * .35 for q in CR)] * (n + 1) + [CR], True)
        t = [(0, -.02), (.12, -.05), (.40, -.56), (.27, -.50), (.17, -.62)]; vs = [c + Vector((sd * x, y, z)) * s for y in (-.10, -.04) for x, z in t]
        solid(W, vs, [[0, 1, 2, 3, 4], [9, 8, 7, 6, 5]] + [[i, (i + 1) % 5, 5 + (i + 1) % 5, 5 + i] for i in range(5)], CR)
    ball(W, c + P(0, 0, -.14 * s), .12 * s, .13 * s, 10, CR); ball(W, c + P(0, 0, -.25 * s), .06 * s, .05 * s, 8, AU)
bow(pol(1.72, math.pi, -.50), 1.15)
# ---- RING B: a thin bronze gimbal just OUTSIDE the star tips (2.1), so it turns without cutting the rays; red enamel, studs, pins
B = 2.36; t = 0.085; BR = 0.66
lathe('NSC_RingB', [(B * r, t * y) for r, y in ((.918, -.6), (.93, -1), (.988, -1), (1.0, -.6), (1.0, .6), (.988, 1), (.93, 1), (.918, .6))], 48, BR)
for q in range(4):
    a = D2(90 * q); ball('NSC_RingB', pol(B * .959, a), 0.07, t * 1.6, 6, 1.0)
    if q % 2 == 0: ball('NSC_RingB', pol(B * 1.012, a), 0.10, 0.10, 6, 1.0)
    m = D2(45 + 90 * q); n = 5; v = []
    for s in range(n + 1):
        b = m + D2(-15 + 30 * s / n); v += [pol(B * r, b, y) for r, y in ((.942, -t * 1.1), (.976, -t * 1.1), (.976, t * 1.1), (.942, t * 1.1))]
    solid('NSC_RingBNotch', v, [[0, 1, 2, 3], [n * 4 + 3, n * 4 + 2, n * 4 + 1, n * 4]] + [[s * 4 + e, s * 4 + (e + 1) % 4, s * 4 + 4 + (e + 1) % 4, s * 4 + 4 + e] for s in range(n) for e in range(4)])
# ---- SHARD: kite 0.468 wide, 0.231 deep, widest 78% down; a gold frame with a sunk edge round a ridged white blade
SH, SW, SD = 1.2, 0.468 * 1.2, 0.231 * 1.2; yw = SH / 2 - 0.78 * SH
kite = lambda k, y, e=(1, 1, 1): [P(0, yw + (SH / 2 - yw) * k, y * e[0]), P(-SW / 2 * k, yw, y * e[1]), P(0, yw + (-SH / 2 - yw) * k, y * e[2]), P(SW / 2 * k, yw, y * e[1])]
E = (.32, 1, .75)  # the frame's crest is highest at the shoulders and thins out to the tips
v = kite(1, 0) + kite(.80, -.105, E) + kite(.62, -.05, E) + kite(.80, .105, E) + kite(.62, .05, E)
f = []
for i in range(4):
    j = (i + 1) % 4; f += [[i, j, 4 + j, 4 + i], [4 + i, 4 + j, 8 + j, 8 + i], [j, i, 12 + i, 12 + j], [12 + j, 12 + i, 16 + i, 16 + j]]
solid('NSC_Shard', v, f + [[8, 9, 10, 11], [19, 18, 17, 16]])
v = kite(.60, 0) + [P(0, yw, -SD / 2), P(0, yw, SD / 2)]
solid('NSC_ShardCore', v, [q for i in range(4) for q in ([i, (i + 1) % 4, 4], [(i + 1) % 4, i, 5])])
# ---- SIGIL: rings 0.93-1.0 and 0.72-0.775, E S W needles 0.60-0.94, diagonal ticks, small ticks, N
S = 3.0; ST = 0.08; Q = lambda r, a, z: Vector((r * math.sin(a), r * math.cos(a), z))
def flat(r0, r1, z, seg=36):
    v = [Q(S * r, 2 * math.pi * s / seg, h) for s in range(seg) for r, h in ((r0, 0), (r1, 0), (r1, z), (r0, z))]
    solid('NSC_Sigil', v, [[s * 4 + q, s * 4 + (q + 1) % 4, ((s + 1) % seg) * 4 + (q + 1) % 4, ((s + 1) % seg) * 4 + q] for s in range(seg) for q in range(4)])
def plate(name, pts, z):
    n = len(pts); solid(name, [Vector((x, y, 0)) for x, y in pts] + [Vector((x, y, z)) for x, y in pts], [list(range(n))[::-1], list(range(n, 2 * n))] + [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)])
flat(.924, 1.0, ST); flat(.715, .778, ST)
for i in range(1, 16):
    a = D2(22.5 * i); r = lambda k, o=0: tuple((Q(S * k, a, 0) + Q(1, a + math.pi / 2, 0) * o)[:2])
    if i % 4 == 0: plate('NSC_Sigil', [r(.60), r(.735, .17), r(.94), r(.735, -.17)], ST * 1.5)
    elif i % 2 == 0: plate('NSC_Sigil', [r(.67), r(.75, .06), r(.94, .02), r(.94, -.02), r(.75, -.06)], ST * 1.3)
    else: plate('NSC_Sigil', [r(.79, .02), r(.85, .02), r(.85, -.02), r(.79, -.02)], ST)
nx, y0, y1, w = .40, S * .60, S * .895, .13
plate('NSC_SigilN', [(-nx, y0), (-nx + w, y0), (-nx + w, y1 - .24), (nx - w, y0), (nx, y0), (nx, y1), (nx - w, y1), (nx - w, y0 + .24), (-nx + w, y1), (-nx, y1)], ST * 1.8)

LOOK = dict(NSC_StarMain='gold', NSC_StarLight='light', NSC_Core='ice', NSC_CoreGlow='white', NSC_RingA='gold', NSC_RingANotch='light', NSC_Wreath='white', NSC_RingB='gold', NSC_RingBNotch='red', NSC_Shard='gold', NSC_ShardCore='white', NSC_Sigil='gold', NSC_SigilN='white')
GLOW = {'NSC_RingANotch', 'NSC_CoreGlow', 'NSC_ShardCore', 'NSC_Sigil', 'NSC_SigilN'}
SET = lambda n: 'RingA' if n == 'NSC_Wreath' else 'star' if 'Star' in n or 'Core' in n and 'Shard' not in n else n[4:9]
objs = {}; TONES = {}
BACK = .34  # the wreath hangs behind the star, so all eight points stay in front of it
for name in ('NSC_RingA', 'NSC_RingANotch', 'NSC_Wreath'):
    for sh in parts[name]:
        for q in sh[0]: q.y += BACK
for name, shells in parts.items():
    V, F, tone, sm = [], [], [], []
    for v, f, tn, s in shells:
        o = len(V); V += v; F += [[i + o for i in q] for q in f]; tone += (tn if isinstance(tn, list) else [tn] * len(v)); sm += [s] * len(v)
    me = bpy.data.meshes.new(name); me.from_pydata(V, [], F); bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.triangulate(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = sm[p.vertices[0]]
    me.set_sharp_from_angle(angle=D2(20)); ob = bpy.data.objects.new(name, me); scene.collection.objects.link(ob); objs[name] = ob
    c = tuple(x ** 2.2 for x in rgb(COL[LOOK[name]])); m = bpy.data.materials.new(name + ('_glow' if name in GLOW else '')); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (*c, 1)
    if name in GLOW: b.inputs['Emission Color'].default_value = (*c, 1); b.inputs['Emission Strength'].default_value = 1.5
    me.materials.append(m); TONES[name] = tone
# ---- soft contact shadow per corner: 96 short rays over the open side, only parts that move together shade each other
N, REACH = 96, 0.85; dirs = []
for i in range(N):
    z = math.sqrt(1 - (i + .5) / N); r = math.sqrt(1 - z * z); q = i * 2.39996; dirs.append((r * math.cos(q), r * math.sin(q), z))
tree = {}
for n, ob in objs.items(): tree[n] = BVHTree.FromPolygons([v.co for v in ob.data.vertices], [p.vertices for p in ob.data.polygons])
for n, ob in objs.items():
    me = ob.data; col = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER'); tone = TONES[n]; memo = {}; near = [tree[k] for k in objs if SET(k) == SET(n)]
    for p in me.polygons:
        facet = 1.0
        if n == 'NSC_Core': facet = 0.86 + 0.14 * abs(math.sin(7.3 * p.center.x + 11.1 * p.center.z + 2))
        for li, vi in zip(p.loop_indices, p.vertices):
            if n in GLOW: col.data[li].color = (1, 1, 1, 1); continue
            nr = me.corner_normals[li].vector.normalized(); key = (vi, round(nr.x, 1), round(nr.y, 1), round(nr.z, 1))
            if key not in memo:
                a = nr.orthogonal().normalized(); b = nr.cross(a); c = me.vertices[vi].co.lerp(p.center, .06) + nr * .012; h = 0
                for d in dirs:
                    w = a * d[0] + b * d[1] + nr * d[2]; best = 0
                    for tr in near:
                        q = tr.ray_cast(c, w, REACH)
                        if q[0] is not None: best = max(best, (1 - q[3] / REACH) ** .7)
                    h += best
                memo[key] = min(h / N, .8)
            sh = min(1, memo[key] * 1.15) * .72; tn = tone[vi]; rgbv = isinstance(tn, tuple); g = (1, 1, 1) if rgbv else rgb(COL[LOOK[n]])
            deep = [min(1, DEEP[i] / g[i] * .75) if n != 'NSC_Core' else (.45, .62, .8)[i] for i in range(3)]
            if rgbv: col.data[li].color = (*[tn[i] * (1 - sh + sh * (.30, .34, .42)[i]) for i in range(3)], 1); continue
            tn *= facet
            col.data[li].color = (*[tn * (1 - sh + sh * deep[i]) for i in range(3)], 1)
    me.color_attributes.active_color = col; me.color_attributes.render_color_index = 0
# ---- report, silhouettes for the gate, export
rep, proj, tot = {}, {}, 0
for n, ob in objs.items():
    me = ob.data; bm = bmesh.new(); bm.from_mesh(me); op = sum(not e.is_manifold for e in bm.edges); vol = bm.calc_volume(signed=True); bm.free(); tot += len(me.polygons)
    rep[n] = dict(tris=len(me.polygons), open_edges=op, signed_volume=round(vol, 4), size=[round(max(v.co[i] for v in me.vertices) - min(v.co[i] for v in me.vertices), 3) for i in range(3)])
    top = 'Sigil' in n; T3 = [[me.vertices[i].co for i in p.vertices] for p in me.polygons]
    proj[n] = [[[c.x, c.y if top else c.z] for c in q] for q in T3]; proj[n + '|side'] = [[[c.y, c.z] if not top else [c.x, c.z] for c in q] for q in T3]; proj[n + '|edge'] = [[[c.x, -c.y] for c in q] for q in T3]
rep['_total'] = tot; json.dump(rep, open(HERE + '/gate/build_report.json', 'w'), indent=1); json.dump(proj, open(HERE + '/gate/_proj.json', 'w'))
for n in rep: print(n, rep[n])
bpy.ops.wm.save_as_mainfile(filepath=OUT + '/polaris_v4.blend')
for ob in objs.values():  # preview material: vertex colour x part colour
    ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT + '/PolarisCompass_v4.glb', use_selection=True, export_apply=True, export_vertex_color='ACTIVE', export_active_vertex_color_when_no_material=True)

# NORTH STAR serpent dragon v5 (8 Dec 2026, worker north-star). Owner on v4: "dont put legs and hands on the dragon. he
# still dont look cool or tough" -> v5: NO limbs, chest keel swell, tall dark-red blade spikes, darker red under the
# bands for weight, aggressive head (heavy brow, narrow slanted eyes, open jaw + fangs, cheek spikes). Sheet: turnaround_v5.png.
# (v4 notes follow) Owner on v3: "serpent body is too thin and looks like
# skinny bone ... no shape ... just a stick with a head of an old dragon". v4 follows the new Gemini sheet
# (sheet/turnaround_v4.png): body LOFTED from the sheet's measured side + top profiles (gate/profile_v4.json, by
# profile_v4.py): full at the neck, tapering to a fine tail with a gold flame fin; cream segmented belly band; a short red
# spike per segment; two pairs of clawed legs traced from the sheet; young head (v3 skull/horns/mane/crest, NO
# whiskers, bigger eyes). Piece names unchanged (Head, Head_Glow, Head_Edge, Seg01..12, Tail, Tail_Glow).
# Units: y = (px - 1231) / 100 (neck at y 0, snout +y), z = (300 - py) / 100.
import bpy, math, os, json, random
from mathutils import Vector, geometry

HERE = os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarDragon'
_src = open(os.path.join(HERE, 'build_dragon_v3.py'), encoding='utf-8').read()
exec(_src[:_src.index('def run():')], globals())  # v2 palette/Mesh/tube + v3 head parts, star4, fin, edge_strip
OFFS.clear()
OFFS.update(json.load(open(os.path.join(HERE, 'head_offsets_v5.json'))) if os.path.exists(os.path.join(HERE, 'head_offsets_v5.json')) else json.load(open(os.path.join(HERE, 'head_offsets_v4.json'))))
random.seed(4)
PAL['cream'] = (0.93, 0.85, 0.66)
PAL['cream2'] = (0.83, 0.74, 0.55)
PAL['dred'] = (0.545, 0.04, 0.10)  # #8B0A1A: weight under the bands + the blade spikes
PAL['mouth'] = (0.80, 0.33, 0.38)
NAMES[:] = list(PAL)

P = json.load(open(os.path.join(HERE, 'gate', 'profile_v5.json')))
PX = P['x']
JOINTS = [1240, 1136, 1039, 927, 823, 723, 622, 522, 426, 337, 255, 180, 106]  # neck, the sheet's mint gems, tail root
SKULL_T, SKULL_B, SKULL_HW = 266, 334, 0.30  # v3 skull back ring (px rows) the neck blends into


def interp(key, px):
    px = min(max(px, PX[0]), PX[-1])
    for i in range(len(PX) - 1):
        if PX[i] <= px <= PX[i + 1]:
            f = (px - PX[i]) / (PX[i + 1] - PX[i])
            return P[key][i] + (P[key][i + 1] - P[key][i]) * f
    return P[key][-1]


def prof(px):
    """(centre z, half-height, half-width) in units at side px; neck blends into the skull past px 1160"""
    t, b, hw = interp('top', px), interp('bot', px), interp('hw', px) / 100 * 1.05
    if px > 1170:
        f = min((px - 1170) / (1270 - 1170), 1.0)
        f = f * f * (3 - 2 * f)
        t = t + (SKULL_T + OFFS.get('skull', (0, 0))[1] - t) * f
        b = b + (SKULL_B + OFFS.get('skull', (0, 0))[1] - b) * f
        hw = hw + (SKULL_HW - hw) * f
    return Z((t + b) / 2), (b - t) / 200, hw


SEG_PX = [(JOINTS[i] + JOINTS[i + 1]) / 2 for i in range(12)]
SEG_LEN = [(JOINTS[i] - JOINTS[i + 1]) / 100 for i in range(12)]
SEG_Y = [Y(p) for p in SEG_PX]
SEG_Z = [prof(p)[0] for p in SEG_PX]
NS = 8  # ring sides


def body_ring(px, cz, k, sl):
    zc, hh, hw = prof(px)
    rg = []
    for j in range(NS):
        a = (k % 2) * math.pi / NS + math.pi / NS + 2 * math.pi * j / NS
        p = Vector((math.cos(a) * hw, Y(px), zc - cz + math.sin(a) * hh))
        p.y += sl * (p.z - (zc - cz))
        rg.append(p + Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-1, 1))) * 0.025 * hh)
    return rg


def segment(i):
    a, b = JOINTS[i], JOINTS[i + 1]
    ov = 0.04 * (a - b)  # overlap so the coil's bends never open a gap
    cy, cz = SEG_Y[i], SEG_Z[i]
    m = Mesh()
    NR = 5  # 4 ring segments = one red + one white band (2 ring segments each)
    rings = []
    for k in range(NR):
        f = k / (NR - 1)
        px = (a + ov) + ((b - ov) - (a + ov)) * f
        sl = 0.0 if k in (0, NR - 1) else SLANT
        rg = body_ring(px, cz, k, sl)
        rings.append([p - Vector((0, cy, 0)) for p in rg])

    def col(ri, k, cen):
        zc = 0.0
        # belly plate band: the faces under the body (segmented: one plate per ring segment)
        if cen.z < -0.62 * prof(SEG_PX[i])[1] and abs(cen.x) < 0.62 * prof(SEG_PX[i])[2]:
            return 'cream' if ri % 2 == 0 else 'cream2'
        if ri // 2 == 0:
            return 'dred' if cen.z < -0.25 * prof(SEG_PX[i])[1] else 'red'
        return 'white'
    tube(m, rings, col, cap0='white2', cap1='white2')
    # back spike: the sheet's spike inside this segment (short, swept back)
    zc, hh, hw = prof(SEG_PX[i])
    for sp, top_raw, top_fit in P['spikes']:
        if b <= sp < a:
            h = (top_fit - top_raw) / 100 + 0.05
            L, t = h * 1.35, 0.07 * hh / 0.5
            y = Y(sp) - cy + L * 0.55  # the sheet peak is the tip: base sits ahead of it
            zb = Z(top_fit) - cz - 0.03
            bf = [m.add_v(Vector((s * t, y + L * 0.5, zb))) for s in (-1, 1)]
            bb = [m.add_v(Vector((s * t * 0.6, y - L * 0.5, zb))) for s in (-1, 1)]
            tip = m.add_v(Vector((0, y - L * 0.55, zb + h)))
            # blade: a mid ridge so each flank is two facets (dark red + red), white leading edge
            rm = m.add_v(Vector((0, y + L * 0.05, zb + h * 0.45)))
            for sx, (p, q) in ((-1, (bf[0], bb[0])), (1, (bf[1], bb[1]))):
                m.face([p, q, rm] if sx < 0 else [q, p, rm], 'dred')
                m.face([q, tip, rm] if sx < 0 else [tip, q, rm], 'dred' if sx > 0 else 'red2')
                m.face([rm, tip, p] if sx < 0 else [rm, p, tip], 'red')
            m.face([bf[1], bf[0], rm], 'white')
            m.face([bf[0], bf[1], tip], 'white')
            m.face([bb[0], bb[1], tip], 'dred')
            m.face([bf[0], bf[1], bb[1], bb[0]], 'dred')
    # mint gems set in the front joint (the sheet's green diamonds)
    if i > 0:
        zc0, hh0, hw0 = prof(a)
        for sx in (-1, 1):
            mint_gem(m, Vector((sx * hw0 * 0.97, Y(a) - cy, zc0 - cz)), 0.10 + 0.06 * hh0, Vector((sx, 0, 0)))
    # v5: NO legs (owner)
    for L in []:
        x0, y0, w, h = L['bbox']
        sh = LEG_SHIFT[P['legs'].index(L)]
        hip = x0 + w * 0.62 + sh
        if b <= hip < a:
            leg(m, L, cy, cz, sh)
    return m


def inset2d(poly, d):
    n = len(poly)
    out = []
    area = sum(poly[k][0] * poly[(k + 1) % n][1] - poly[(k + 1) % n][0] * poly[k][1] for k in range(n))
    sgn = 1 if area > 0 else -1
    for k in range(n):
        p0, p1, p2 = Vector(poly[k - 1]), Vector(poly[k]), Vector(poly[(k + 1) % n])
        e0, e1 = (p1 - p0).normalized(), (p2 - p1).normalized()
        n0, n1 = Vector((-e0.y, e0.x)) * sgn, Vector((-e1.y, e1.x)) * sgn
        nb = (n0 + n1)
        nb = nb.normalized() if nb.length > 1e-6 else n0
        out.append(p1 + nb * d)
    return out


def slab(m, poly_px, x0, thick, colfn, cy, cz, cap_in=0.022):
    """side-view outline (px) -> lens slab: full outline at x0, inset caps at x0 +- thick/2 (bevelled low-poly)"""
    pts = [Vector((Y(px) - cy, Z(py) - cz)) for px, py in poly_px]
    inn = inset2d([tuple(p) for p in pts], cap_in)
    # make sure the inset went inward (test area)
    def area(q): return sum(q[k][0] * q[(k + 1) % len(q)][1] - q[(k + 1) % len(q)][0] * q[k][1] for k in range(len(q)))
    if abs(area([tuple(p) for p in inn])) > abs(area([tuple(p) for p in pts])):
        inn = inset2d([tuple(p) for p in pts], -cap_in)
    n = len(pts)
    mid = [m.add_v(Vector((x0, p.x, p.y))) for p in pts]
    fr = [m.add_v(Vector((x0 + thick / 2, p.x, p.y))) for p in inn]
    bk = [m.add_v(Vector((x0 - thick / 2, p.x, p.y))) for p in inn]
    tri = geometry.tessellate_polygon([[Vector((p.x, p.y, 0)) for p in inn]])
    for t in tri:
        c = sum((inn[j] for j in t), Vector((0, 0))) / 3
        col = colfn(c)
        m.face([fr[t[0]], fr[t[1]], fr[t[2]]], col)
        m.face([bk[t[2]], bk[t[1]], bk[t[0]]], col)
    for k in range(n):
        k2 = (k + 1) % n
        c = (pts[k] + pts[k2]) / 2
        col = colfn(c)
        m.face([mid[k], mid[k2], fr[k2], fr[k]], col)
        m.face([mid[k2], mid[k], bk[k], bk[k2]], col)


def leg(m, L, cy, cz, sh=0):
    cols = P['legcol']

    def colfn(c):
        px, py = int(round(c.x * 100 + 1231 + cy * 100 - sh)), int(round(300 - (c.y + cz) * 100))
        best, bd = 'white', 1e9
        for dx in range(-3, 4):
            for dy in range(-3, 4):
                k = '%d,%d' % (px + dx, py + dy)
                if k in cols and dx * dx + dy * dy < bd:
                    best, bd = cols[k], dx * dx + dy * dy
        return {'cream': 'white2', 'red2': 'red2'}.get(best, best)
    # extend the outline up into the body so the hip roots inside
    poly = [[p[0] + sh, p[1]] for p in L['poly']]
    hw = prof(L['bbox'][0] + L['bbox'][2] * 0.62 + sh)[2]
    zh = Z(L['belly']) - cz + 0.05  # hip line (local z)
    for s in (-1, 1):
        n0 = len(m.v)
        slab(m, poly, s * hw * LEG_X, 0.24, colfn, cy, cz)
        # splay: shear the leg out below the hip (top view: the sheet's feet stand wide of the body); the side
        # silhouette is unchanged by a shear
        for vi in range(n0, len(m.v)):
            v = m.v[vi]
            if v.z < zh:
                m.v[vi] = Vector((v.x + s * (zh - v.z) * LEG_SPLAY, v.y, v.z))


def tail():
    """tail root cone + the sheet's gold flame fin (traced outline, a thin bevelled slab) -> local to Tail's origin"""
    m = Mesh()
    a = JOINTS[-1]
    cy, cz = Y(a), prof(a)[0]
    rings = []
    for k, px in enumerate([a + 4, a - 8, a - 18]):
        zc, hh, hw = prof(max(px, 100))
        f = [1.0, 0.75, 0.45][k]
        rings.append([Vector((math.cos(t) * hw * f, Y(px) - cy, zc - cz + math.sin(t) * hh * f)) for t in
                      [(k % 2) * math.pi / 6 + 2 * math.pi * j / 6 for j in range(6)]])
    tube(m, rings, lambda ri, k, c: 'red' if ri == 0 else 'white', cap0='white2', cap1='white')
    fl = P['flame']
    slab(m, fl, 0.0, 0.18, lambda c: 'gold' if c.y > -0.02 else 'gold2', cy, cz, cap_in=0.015)
    return m, cy, cz


def tail_glow(cy, cz):
    """neon core of the flame: a smaller copy of the outline, thicker than the fin so it shows on both faces"""
    m = Mesh()
    fl = P['flame']
    cx = sum(p[0] for p in fl) / len(fl)
    cyy = sum(p[1] for p in fl) / len(fl)
    small = [(cx + (px - cx) * 0.45 + 6, cyy + (py - cyy) * 0.45) for px, py in fl]
    slab(m, small, 0.0, 0.22, lambda c: 'glow', cy, cz, cap_in=0.006)
    return m


EYE_SCALE = 1.35  # (v5: eyes narrow + slanted, see head4)
LEG_SPLAY = 0.0  # outward run per unit drop
LEG_SHIFT = [0, 0]  # px toward the head: the sheet's top view puts the legs further forward than its side view (split the difference)
MANE_X = 1.1
LEG_X = 0.62  # legs tucked under the body's sides (the sheet's top view hides them; its leg spots disagree with the side)
HORN_X1 = (0.95, 0.70)
SKULL_WX = 1.3  # skull (+ eyes, jaw) wider: the sheet's top view head is broad; side view unchanged
HORN_R = 1.3  # horn tips spread wide (top view)  # blade tips' x (v3 0.66): the top view's mane fans wide


_v3 = open(os.path.join(HERE, 'build_dragon_v3.py'), encoding='utf-8').read()
_sk = _v3[_v3.index('def skull(m):'):_v3.index('def tapered(')]
for _a, _b in (("(1.00 * hw + 0.035 * e, T - 0.22 * H)", "(1.00 * hw + 0.11 * e, T - 0.17 * H)"),
               ("(0.86 * hw - 0.06 * e, T - 0.42 * H)", "(0.84 * hw - 0.10 * e, T - 0.42 * H)"),
               ("J = [(1398, 304, 312, 0.27), (1440, 306, 318, 0.22), (1480, 307, 320, 0.16), (1496, 306, 316, 0.10)]",
                "J = [(1392, 312, 336, 0.27), (1420, 320, 348, 0.25), (1448, 330, 362, 0.19), (1472, 342, 360, 0.11)]"),
               ("m.face([a[4], a[0], b[0], b[4]], 'dark')", "m.face([a[4], a[0], b[0], b[4]], 'mouth')"),
               ("((1455, 337, 13), (1470, 330, 8))", "((1452, 330, 13), (1478, 326, 9), (1430, 324, 10))")):
    assert _a in _sk, _a
    _sk = _sk.replace(_a, _b)
exec(_sk, globals())
_bl = _v3[_v3.index('def blades(m):'):_v3.index('def crest(m):')]
_a = "nrm2 = Vector((0, -d.z, d.y)).normalized()"
assert _a in _bl
_bl = _bl.replace(_a, "nrm2 = (Vector((0, -d.z, d.y)).normalized() * (1 - BLADE_TILT) + Vector((s, 0, 0)) * BLADE_TILT).normalized()  # v5: tilted out so the fan has width from above")
exec(_bl, globals())
BLADE_TILT = 0.65


def lower_fangs(m):
    """fangs rising from the open lower jaw (sheet v5: white fangs up and down)"""
    for s in (-1, 1):
        for px, base, tip, w in ((1440, 328, 312, 9), (1462, 338, 322, 8)):
            hw = 0.19 * SKULL_WX
            b = [m.add_v(Vector((s * (hw * 0.8 + dx), Y(px + dy), Z(base)))) for dx, dy in ((0.03, 0), (-0.03, 0), (0, -w * 0.6))]
            tp = m.add_v(Vector((s * hw * 0.8, Y(px + 1), Z(tip))))
            for k in range(3):
                m.face([b[k], b[(k + 1) % 3], tp], 'white')


CHEEK = [((1398, 318), (1318, 352), 26), ((1392, 300), (1300, 316), 22), ((1405, 334), (1352, 378), 20)]


def head4():
    m = Mesh()
    for k, bl in enumerate(BLADES):
        if len(bl) == 3:
            BLADES[k] = bl + (0.26, MANE_X)
    skull(m)
    for vi in range(len(m.v)):
        m.v[vi] = Vector((m.v[vi].x * SKULL_WX, m.v[vi].y, m.v[vi].z))
    # bigger, brighter eyes: grow the lens + pupil about the eye centre
    ec = Vector((0, Y(1394), Z(264)))
    for idx, col in m.f:
        if col in ('eye', 'dark'):
            for vi in idx:
                v = m.v[vi]
                if abs(v.y - ec.y) < 0.2 and abs(v.x) > 0.3:
                    s = 1 if v.x > 0 else -1
                    dy, dz = v.y - ec.y, v.z - ec.z
                    m.v[vi] = Vector((v.x + s * 0.012 * SKULL_WX, ec.y + dy * 1.3, ec.z + dz * 0.62 - dy * 0.32))
    for k in range(2):
        HORNS[k] = HORNS[k][:2] + (HORNS[k][2] * HORN_R, HORNS[k][3], HORN_X1[k])
    lower_fangs(m)
    for c in CHEEK:
        if c not in BLADES:
            BLADES.append(c + (0.30, 0.75))
    horns(m)
    blades(m)
    crest(m)  # the v3 peppermint disc: reads as the candy (a ball read as a beach ball, 8 Dec)
    _MARKS.append((len(m.v), len(m.f), None))
    parts = {}
    for (v0, f0, nm), (v1, f1, _) in zip(_MARKS, _MARKS[1:]):
        dx, dy = OFFS.get(nm, (0, 0))
        for i in range(v0, v1):
            m.v[i] = m.v[i] + Vector((0, dx / 100, -dy / 100))
        parts.setdefault(nm, []).extend(range(f0, f1))
    dump = {}
    for nm, fl in parts.items():
        tl = []
        for fi in fl:
            idx = m.f[fi][0]
            for k in range(1, len(idx) - 1):
                tl.append([[m.v[idx[0]].y, m.v[idx[0]].z], [m.v[idx[k]].y, m.v[idx[k]].z], [m.v[idx[k + 1]].y, m.v[idx[k + 1]].z]])
        dump[nm] = tl
    json.dump(dump, open(os.path.join(HERE, 'gate', 'head_parts_v5.json'), 'w'))
    global HEAD_EDGE
    HEAD_EDGE = Mesh()
    for nm, p0, p1, r0 in EDGES:
        o = Vector((0, OFFS.get(nm, (0, 0))[0] / 100, -OFFS.get(nm, (0, 0))[1] / 100))
        edge_strip(HEAD_EDGE, p0 + o, p1 + o, r0)
    # spark points for DragonAura (TipA/TipB): the two gold horn tips (whiskers are gone)
    tips = []
    for s in (1, -1):
        pts, g, rpx, x0, x1 = HORNS[0]
        o = OFFS.get('horn0', (0, 0))
        tips.append(Vector((s * x1, Y(pts[-1][0] + o[0]), Z(pts[-1][1] + o[1]))))
    return m, tips


def crest_ball(m):
    """the sheet draws the crest as a full peppermint disc from the side, the top AND the front: a candy ball.
    Low-poly sphere, swirl wedges round the x axis, a gold star + ruby on both sides and on top."""
    mark(m, 'crest')
    c = Vector((0, Y(1397), Z(207)))
    R, NL, NA = 0.47, 6, 12
    rings = []
    for i in range(1, NL):
        t = math.pi * i / NL
        rings.append([c + Vector((math.cos(t) * R, math.sin(t) * R * math.cos(2 * math.pi * k / NA + (i % 2) * math.pi / NA),
                                  math.sin(t) * R * math.sin(2 * math.pi * k / NA + (i % 2) * math.pi / NA))) for k in range(NA)])
    ids = [[m.add_v(p) for p in rg] for rg in rings]
    pa, pb = m.add_v(c + Vector((R, 0, 0))), m.add_v(c - Vector((R, 0, 0)))
    def col(i, k): return 'red' if ((k + (i if i < NL // 2 else NL - 1 - i)) // 1) % 2 == 0 else 'white'
    for k in range(NA):
        k2 = (k + 1) % NA
        m.face([pa, ids[0][k2], ids[0][k]], col(0, k))
        m.face([pb, ids[-1][k], ids[-1][k2]], col(NL - 1, k))
        for i in range(len(ids) - 1):
            a, b = ids[i], ids[i + 1]
            m.face([a[k], a[k2], b[k2]], col(i, k))
            m.face([a[k], b[k2], b[k]], col(i, k))
    for nrm in (Vector((1, 0, 0)), Vector((-1, 0, 0)), Vector((0, 0, 1))):
        ex = Vector((0, 0, 1)) if abs(nrm.z) < 0.5 else Vector((0, 1, 0))
        ey = nrm.cross(ex)
        sc = c + nrm * (R * 0.93)
        pts = [sc + (ex * math.sin(math.pi / 2 + k * math.pi / 5) + ey * math.cos(math.pi / 2 + k * math.pi / 5)) * (0.25 if k % 2 == 0 else 0.10) for k in range(10)]
        idp = [m.add_v(p) for p in pts]
        fr, bk = m.add_v(sc + nrm * 0.10), m.add_v(sc - nrm * 0.06)
        for k in range(10):
            k2 = (k + 1) % 10
            m.face([idp[k], idp[k2], fr], 'gold' if k % 2 else 'gold2')
            m.face([idp[k2], idp[k], bk], 'gold2')
        rb = [m.add_v(sc + nrm * 0.09 + (ex * math.cos(a) + ey * math.sin(a)) * 0.06) for a in (0, 1.571, 3.142, 4.712)]
        rt = m.add_v(sc + nrm * 0.17)
        for k in range(4):
            m.face([rb[k], rb[(k + 1) % 4], rt], 'ruby')


def head_glow4():
    """neon eyes: a thin glowing almond just proud of each enlarged lens"""
    m = Mesh()
    ec = Vector((0, Y(1394), Z(264)))
    pts = [(Y(1368), Z(257)), (Y(1386), Z(254)), (Y(1410), Z(259)), (Y(1421), Z(268)), (Y(1400), Z(275)), (Y(1378), Z(268))]
    for s in (-1, 1):
        rim = [m.add_v(Vector((s * 0.364 * SKULL_WX, ec.y + (y - ec.y) * 1.3 * 0.62, ec.z + ((z - ec.z) * 0.62 - (y - ec.y) * 0.32) * 0.62 + 0.012))) for y, z in pts]
        top = m.add_v(Vector((s * 0.392 * SKULL_WX, ec.y, ec.z + 0.012)))
        for k in range(6):
            m.face([rim[k], rim[(k + 1) % 6], top], 'glow')
    return m


def run():
    scn = bpy.data.scenes.get('NorthStarDragon') or bpy.data.scenes.new('NorthStarDragon')
    if bpy.context.window: bpy.context.window.scene = scn
    coll = scn.collection
    for ob in list(coll.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    img = palette_image()
    img.filepath_raw = os.path.join(HERE, 'mesh', 'nsd_palette_v5.png')
    img.save()
    mat = material(img)
    info = {'pieces': []}
    hm, tips = head4()
    hm.build('Head', mat, coll)
    head_glow4().build('Head_Glow', mat, coll)
    HEAD_EDGE.build('Head_Edge', mat, coll)
    info['tips'] = [list(t) for t in tips]
    info['pieces'].append({'name': 'Head', 'len': 0.0})
    for i in range(12):
        ob = segment(i).build('Seg%02d' % (i + 1), mat, coll)
        ob.location = (0, SEG_Y[i], SEG_Z[i])
        info['pieces'].append({'name': ob.name, 'len': round(SEG_LEN[i], 4), 'y': round(SEG_Y[i], 4), 'z': round(SEG_Z[i], 4)})
    tm, ty, tz = tail()
    t = tm.build('Tail', mat, coll)
    t.location = (0, ty, tz)
    tg = tail_glow(ty, tz).build('Tail_Glow', mat, coll)
    tg.location = (0, ty, tz)
    info['pieces'].append({'name': 'Tail', 'len': round((JOINTS[-1] - 12) / 100, 4), 'y': round(ty, 4), 'z': round(tz, 4)})
    info['tris'] = sum(len(o.data.polygons) for o in coll.objects)
    info['diam'] = round(2 * prof(SEG_PX[0])[1], 4)
    info['diam_w'] = round(2 * prof(SEG_PX[0])[2], 4)
    with open(os.path.join(HERE, 'build_info_v5.json'), 'w') as f:
        json.dump(info, f, indent=1)
    print('tris', info['tris'], 'objects', len(coll.objects), 'diam', info['diam'])
    return info


if __name__ == '__main__' or True:
    run()

# NORTH STAR serpent dragon v3 (8 Dec 2026, worker ns-gauntlets). Founder review of v2:
#   1. head too big, sat on the player  -> (DragonAura) head sized to the player's head, path keeps >= 2 studs clear
#   2. head crude flat slabs, IoU 0.69  -> sleek Eastern head traced from the v2 sheet's side view: long snout loft,
#      carved eye socket + brow ledge, separate lower jaw, 2 swept antler horns a side with sharp gold tips, mane of
#      separate sharp blades, whiskers on the sheet's paths, a peppermint crest wheel (gold star both faces)
#   3. body fat + on the floor          -> body 60 % thick (DragonAura keeps it in the air)
#   4. zig-zag stripes noisy            -> clean diagonal bands: slanted rings, 2 ring segments per colour band;
#      small sharp swept spine fins instead of the big cones
# Coordinates: sheet px -> units: y = (px - 1231) / 100 (neck at y 0, snout +y), z = (300 - py) / 100.
import bpy, math, os, json, random
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarDragon'
_src = open(os.path.join(HERE, 'build_dragon_v2.py'), encoding='utf-8').read()
exec(_src[:_src.index('# ---------- body segments')], globals())  # palette, material, Mesh, ring, tube, mint_gem
random.seed(11)

THIN = 0.60  # founder: body about 60 % of the v2 thickness
GEM_PX = [1185, 1093, 990, 873, 770, 669, 568, 470, 378, 293, 213, 149]
NECK_PX = 1231
_J = [NECK_PX] + [(GEM_PX[i] + GEM_PX[i + 1]) / 2 for i in range(11)] + [GEM_PX[11] - (GEM_PX[10] - GEM_PX[11]) / 2]
SEG_LEN = [(_J[i] - _J[i + 1]) / 100 for i in range(12)]
SEG_Y = [(GEM_PX[i] - NECK_PX) / 100 for i in range(12)]
SEG_Z = [-0.01 * k * 1.3 for k in range(12)]
SEG_D = [d * THIN for d in [1.19, 1.22, 1.17, 1.19, 1.10, 1.09, 1.02, 1.00, 0.85, 0.72, 0.58, 0.45]]
WIDE = 1.08
SLANT = math.tan(math.radians(34))  # stripe slant (side view)


def Y(px): return (px - NECK_PX) / 100
def Z(py): return (300 - py) / 100


def star4(m, c, size, col, thick=0.08, inner=0.22, normal=Vector((1, 0, 0))):
    n = normal.normalized()
    u = Vector((0, 0, 1)) if abs(n.z) < 0.9 else Vector((0, 1, 0))
    u = (u - n * u.dot(n)).normalized()
    w = n.cross(u)
    ids = []
    for k in range(8):
        a = k * math.pi / 4
        rr = size if k % 2 == 0 else size * inner
        ids.append(m.add_v(c + (u * math.cos(a) + w * math.sin(a)) * rr))
    f, b = m.add_v(c + n * thick), m.add_v(c - n * thick)
    for k in range(8):
        k2 = (k + 1) % 8
        m.face([ids[k], ids[k2], f], col)
        m.face([ids[k2], ids[k], b], col)


# ---------- body ----------
def fin(m, y, z, D):
    """small sharp swept-back spine fin: thin wedge, red flanks, white leading edge"""
    h, L, t = 0.36 * D, 0.30 * D + 0.06, 0.035
    bf = [m.add_v(Vector((s * t, y + L * 0.5, z - 0.05))) for s in (-1, 1)]
    bb = [m.add_v(Vector((s * t * 0.6, y - L * 0.5, z - 0.05))) for s in (-1, 1)]
    tip = m.add_v(Vector((0, y - L * 0.85, z + h)))
    m.face([bf[0], bb[0], tip], 'red')
    m.face([bb[1], bf[1], tip], 'red2')
    m.face([bf[1], bf[0], tip], 'white')
    m.face([bb[0], bb[1], tip], 'red2')


def segment(i, band0):
    L, D = SEG_LEN[i] * 1.05, SEG_D[i]
    Dn = SEG_D[i + 1] if i + 1 < 12 else D * 0.8
    r0, r1 = D / 2, (D + Dn) / 4
    m = Mesh()
    NR = 5  # 4 ring segments = 2 colour bands of 2 ring segments
    rings = []
    for k in range(NR):
        f = k / (NR - 1)
        y = L / 2 - L * f
        r = (r0 + (r1 - r0) * f) * (0.94 + 0.10 * math.sin(math.pi * f))
        sl = 0.0 if k in (0, NR - 1) else SLANT  # interior rings slanted: the band edges read as clean diagonals
        rg = []
        for j in range(8):
            a = (k % 2) * math.pi / 8 + math.pi / 8 + 2 * math.pi * j / 8
            p = Vector((math.cos(a) * r * WIDE, y, math.sin(a) * r))
            p.y += sl * p.z
            rg.append(p + Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-1, 1))) * 0.025 * r)
        rings.append(rg)
    def col(ri, k, cen):
        band = band0 + ri // 2
        return 'red' if band % 2 == 0 else 'white'
    tube(m, rings, col, cap0='white2', cap1='white2')
    fin(m, 0.0, r0 * 0.92, D)
    for sx in (-1, 1):
        mint_gem(m, Vector((sx * r0 * WIDE * 0.97, L / 2 - 0.05, 0)), 0.15 * max(D, 0.55), Vector((sx, 0, 0)))
    return m


def tail():
    m = Mesh()
    r0 = SEG_D[-1] / 2 * 0.85
    ys = [0.35, 0.12, -0.10, -0.30]
    rs = [r0, r0 * 0.72, r0 * 0.42, r0 * 0.15]
    rings = [ring(Vector((0, y, 0)), r, 6, (k % 2) * math.pi / 6, jit=0.03) for k, (y, r) in enumerate(zip(ys, rs))]
    tube(m, rings, lambda ri, k, c: 'red' if ri == 1 else 'white', cap0='white2', cap1='white')
    star4(m, Vector((0, -0.12, 0)), 0.57, 'gold', 0.06, inner=0.30)
    return m


def tail_glow():
    m = Mesh()
    star4(m, Vector((0, 0, 0)), 0.28, 'glow', 0.03)
    return m


# ---------- head ----------
# per-part landmark fit: every head part is registered on the sheet's side view by its own small shift (px),
# found by fit_head_parts.py (coordinate descent on the side IoU) and stored in head_offsets.json
_MARKS = []
OFFS_PATH = os.path.join(HERE, 'head_offsets.json')
OFFS = json.load(open(OFFS_PATH)) if os.path.exists(OFFS_PATH) else {}


def mark(m, name):
    _MARKS.append((len(m.v), len(m.f), name))


# glowing cutting edges (founder: Blade Ball's blades have white-hot edges): (part name, from, to, radius). Built as one
# Neon piece Head_Edge that rides the head; each strip is a thin 3-sided prism ROUND the edge line (never coplanar with a
# face, so no z-fighting), tapering to nothing at the tip.
EDGES = []


def edge_strip(m, p0, p1, r0, phase=0.0):
    d = (p1 - p0).normalized()
    u = d.cross(Vector((1, 0, 0)))
    u = u.normalized() if u.length > 1e-4 else Vector((0, 0, 1))
    w = d.cross(u).normalized()
    ring0 = [m.add_v(p0 + (u * math.cos(phase + 2.094 * k) + w * math.sin(phase + 2.094 * k)) * r0) for k in range(3)]
    mid = p0 + (p1 - p0) * 0.6
    ring1 = [m.add_v(mid + (u * math.cos(phase + 2.094 * k) + w * math.sin(phase + 2.094 * k)) * r0 * 0.7) for k in range(3)]
    tip = m.add_v(p1)
    m.face(list(reversed(ring0)), 'glow')
    for k in range(3):
        k2 = (k + 1) % 3
        m.face([ring0[k], ring0[k2], ring1[k2], ring1[k]], 'glow')
        m.face([ring1[k], ring1[k2], tip], 'glow')

# skull stations traced from the v2 sheet side view (px): x, top row, bottom row (upper jaw), half-width units
# (half-widths from the front view, scaled to the side view by the skull height: front 150 px = side 73 px)
SKULL = [(1236, 266, 334, 0.27), (1290, 250, 330, 0.31), (1340, 238, 318, 0.35), (1368, 236, 312, 0.36),
         (1395, 238, 307, 0.35), (1422, 242, 305, 0.31), (1448, 252, 306, 0.25), (1474, 266, 307, 0.20),
         (1492, 266, 306, 0.17), (1501, 262, 304, 0.14), (1509, 280, 298, 0.07)]
EYE = (1368, 1422)  # socket span (px) on the side


def skull(m):
    mark(m, 'skull')
    rings = []
    for k, (px, tp, bt, hw) in enumerate(SKULL):
        T, B = Z(tp), Z(bt)
        H = T - B
        eye = EYE[0] <= px <= EYE[1]
        e = math.sin(math.pi * (px - EYE[0]) / (EYE[1] - EYE[0])) if eye else 0.0
        prof = [(0.0, T), (0.55 * hw, T - 0.02),                      # flat brow plane
                (1.00 * hw + 0.035 * e, T - 0.22 * H),                # brow ledge (proud over the eye)
                (0.86 * hw - 0.06 * e, T - 0.42 * H),                 # eye socket (carved in)
                (0.97 * hw, T - 0.68 * H),                            # cheek
                (0.70 * hw, B), (0.0, B - 0.01)]
        pts = [Vector((x, Y(px), z)) for x, z in prof] + [Vector((-x, Y(px), z)) for x, z in reversed(prof[1:-1])]
        rings.append(pts)
    def col(ri, k, cen):
        if ri < 2:  # neck: the body's diagonal peppermint bands carry on up to the skull
            return 'red' if math.floor((cen.y + SLANT * cen.z) / 0.27) % 2 == 0 else 'white'
        if k in (3, 9) and EYE[0] - 15 <= SKULL[ri][0] <= EYE[1]: return 'white2'
        return 'white2' if cen.z < Z(SKULL[ri][2]) + 0.06 else 'white'
    n = len(rings[0])
    ids = [[m.add_v(p) for p in rg] for rg in rings]
    for i in range(len(ids) - 1):
        a, b = ids[i], ids[i + 1]
        for k in range(n):
            k2 = (k + 1) % n
            cen = (m.v[a[k]] + m.v[a[k2]] + m.v[b[k]] + m.v[b[k2]]) / 4
            c = col(i, k, cen)
            m.face([a[k], a[k2], b[k]], c)
            m.face([a[k2], b[k2], b[k]], c)
    m.face(list(reversed(ids[0])), 'white2')
    m.face(ids[-1], 'white')
    # eye: almond lens set in the socket, a little proud of the socket floor
    for s in (-1, 1):
        cy, cz = Y(1394), Z(259)
        hw = 0.355
        cz = Z(264)
        pts = [(Y(1368), Z(257)), (Y(1386), Z(254)), (Y(1410), Z(259)), (Y(1421), Z(268)), (Y(1400), Z(275)), (Y(1378), Z(268))]
        rim = [m.add_v(Vector((s * 0.325, y, z))) for y, z in pts]
        top = m.add_v(Vector((s * 0.365, cy, cz)))
        for k in range(6):
            m.face([rim[k], rim[(k + 1) % 6], top], 'eye')
        # slit pupil, a hair proud of the lens
        pu = [m.add_v(Vector((s * 0.368, cy + dy, cz + dz))) for dy, dz in ((0, 0.075), (0.022, 0), (0, -0.075), (-0.022, 0))]
        m.face(pu, 'dark')
        # nostril
        nn = [m.add_v(Vector((s * 0.185, Y(p[0]), Z(p[1])))) for p in ((1470, 281), (1484, 286), (1476, 290))]
        m.face(nn, 'dark')
    # lower jaw: slim wedge under the upper jaw, mouth line dark
    J = [(1398, 304, 312, 0.27), (1440, 306, 318, 0.22), (1480, 307, 320, 0.16), (1496, 306, 316, 0.10)]
    rings = []
    for px, tp, bt, hw in J:
        T, B = Z(tp), Z(bt)
        rings.append([Vector((hw, Y(px), T)), Vector((hw * 0.9, Y(px), B + 0.02)), Vector((0, Y(px), B)),
                      Vector((-hw * 0.9, Y(px), B + 0.02)), Vector((-hw, Y(px), T))])
    ids = [[m.add_v(p) for p in rg] for rg in rings]
    for i in range(len(ids) - 1):
        a, b = ids[i], ids[i + 1]
        for k in range(4):
            m.face([a[k], a[k + 1], b[k + 1], b[k]], 'white2' if k in (1, 2) else 'white')
        m.face([a[4], a[0], b[0], b[4]], 'dark')
    m.face(list(reversed(ids[0])), 'white2')
    m.face(ids[-1], 'white')
    # fangs (sheet: two sharp fangs hang past the lower jaw)
    for s in (-1, 1):
        for px, tipy, w in ((1455, 337, 13), (1470, 330, 8)):
            b = [m.add_v(Vector((s * (0.17 + dx), Y(px + dy), Z(306)))) for dx, dy in ((0.03, 0), (-0.03, 0), (0, -w * 0.6))]
            tp = m.add_v(Vector((s * 0.17, Y(px + 1), Z(tipy))))
            for k in range(3):
                m.face([b[k], b[(k + 1) % 3], tp], 'white')


def tapered(m, pts, r0, r1, sides, colfn, xs):
    """tube along a centreline (px points), radius r0 -> r1 (units), ends in a sharp point; xs = x offset per point"""
    P = [Vector((xs[i], Y(px), Z(py))) for i, (px, py) in enumerate(pts)]
    prev = None
    n = len(P)
    for i in range(n - 1):
        d = (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized()
        u = d.cross(Vector((1, 0, 0)))
        u = u.normalized() if u.length > 1e-4 else Vector((0, 0, 1))
        w = d.cross(u).normalized()
        r = r0 + (r1 - r0) * i / (n - 2)
        cur = [m.add_v(P[i] + (u * math.cos(2 * math.pi * k / sides + i * 0.4) + w * math.sin(2 * math.pi * k / sides + i * 0.4)) * r) for k in range(sides)]
        if prev:
            for k in range(sides):
                m.face([prev[k], prev[(k + 1) % sides], cur[(k + 1) % sides], cur[k]], colfn(i, k))
        else:
            m.face(list(reversed(cur)), colfn(0, 0))
        prev = cur
    tip = m.add_v(P[-1])
    for k in range(sides):
        m.face([prev[k], prev[(k + 1) % sides], tip], colfn(n - 1, k))
    return P[-1]


HORNS = [  # centreline px (root -> tip), gold from this index on, root radius px, x root -> tip (units)
    ([(1348, 212), (1300, 196), (1258, 176), (1225, 157), (1200, 142), (1180, 130)], 3, 17, 0.20, 0.52),
    ([(1372, 198), (1335, 184), (1300, 172), (1276, 160), (1262, 146), (1253, 131)], 3, 19, 0.13, 0.36),
]
BLADES = [  # mane: root (px), tip (px), root width (px) -> each a separate sharp blade, white with a red band
    ((1346, 226), (1182, 200), 44), ((1346, 256), (1168, 258), 48), ((1350, 282), (1196, 328), 44),
    ((1352, 298), (1252, 364), 34), ((1362, 304), (1312, 354), 24), ((1318, 224), (1206, 226), 40),
    ((1330, 270), (1186, 292), 40), ((1300, 300), (1222, 344), 30), ((1342, 306), (1262, 368), 30),
    ((1300, 232), (1226, 180), 36),
    ((1320, 215), (1238, 190), 30), ((1330, 250), (1248, 243), 30),
    ((1424, 262), (1452, 227), 44, 0.26, 0.29),  # brow fin behind the crest (sheet: a white point rises at 1447, 229)
]
WHISK = {  # whisker centrelines (px) per side, star at the end?
    'A': [(1404, 292), (1384, 302), (1362, 322), (1344, 346), (1323, 370), (1293, 381), (1260, 379)],
    'B+': [(1458, 303), (1444, 314), (1425, 336), (1403, 364), (1380, 390)],
    'B-': [(1484, 316), (1480, 338), (1470, 360), (1453, 377)],
}


def horns(m):
    for s in (-1, 1):
        for hi, (pts, g, rpx, x0, x1) in enumerate(HORNS):
            mark(m, 'horn%d' % hi)
            n = len(pts)
            xs = [s * (x0 + (x1 - x0) * i / (n - 1)) for i in range(n)]
            tapered(m, pts, rpx / 100, 0.025, 6, lambda i, k, g=g: ('gold' if k % 2 else 'gold2') if i >= g else ('white' if k % 3 else 'white2'), xs)
            P = [Vector((xs[i], Y(px), Z(py))) for i, (px, py) in enumerate(pts)]
            rg = rpx / 100 + (0.025 - rpx / 100) * (g - 1) / (n - 2)
            dd = (P[-1] - P[g - 1]).normalized()
            upv = (Vector((0, 0, 1)) - dd * dd.z).normalized()
            EDGES.append(('horn%d' % hi, P[g - 1] + upv * rg * 0.95, P[-1], 0.016))


def blades(m):
    for s in (-1, 1):
        for bi, bl in enumerate(BLADES):
            mark(m, 'blade%d' % bi)
            (rx, ry), (tx, ty), w = bl[:3]
            xr, xt = bl[3:] if len(bl) > 3 else (0.26, 0.66)
            R, T = Vector((s * xr, Y(rx), Z(ry))), Vector((s * xt, Y(tx), Z(ty)))
            d = (T - R)
            # blade plane: spanned by d and the side-view normal of d
            nrm2 = Vector((0, -d.z, d.y)).normalized()
            hw = w / 200
            if abs(d.y) < 1e-6: continue
            a, b = R + nrm2 * hw, R - nrm2 * hw
            out = Vector((s, 0, 0))
            ridge_o = R + d * 0.38 + out * 0.07
            ridge_i = R + d * 0.38 - out * 0.05
            ia, ib, it, ro, ri = [m.add_v(p) for p in (a, b, T, ridge_o, ridge_i)]
            brow = bi == len(BLADES) - 1  # the brow point is plain white on the sheet
            m.face([ia, ro, it], 'white')      # upper outer facet
            m.face([ro, ib, it], 'white2' if brow else 'red')  # lower outer facet: the red band
            m.face([ia, ro, ib], 'white2')
            m.face([it, ri, ia], 'white2')
            m.face([it, ib, ri], 'white2' if brow else 'red2')
            m.face([ib, ri, ia], 'white2')
            EDGES.append(('blade%d' % bi, a + (T - a) * 0.3, T, 0.017))


def crest(m):
    mark(m, 'crest')
    """peppermint crest wheel standing on the brow (faces the sides; side view = the sheet's full disc), gold star +
    ruby on both faces"""
    c = Vector((0, Y(1397), Z(207)))
    DR, NS = 0.50, 30
    nrm = Vector((1, 0.18, 0.10)).normalized()
    ex = Vector((0, 0, 1))
    ex = (ex - nrm * ex.dot(nrm)).normalized()
    ey = nrm.cross(ex)
    RAD, TW = [1.0, 0.70, 0.42, 0.18], [0.0, 0.32, 0.70, 1.15]
    for side in (1, -1):
        rings = [[m.add_v(c + nrm * side * (0.035 + 0.012 * q) + (ex * math.cos(2 * math.pi * k / NS + TW[q] * side) + ey * math.sin(2 * math.pi * k / NS + TW[q] * side)) * DR * RAD[q]) for k in range(NS)] for q in range(4)]
        cen = m.add_v(c + nrm * side * 0.08)
        wcol = lambda k: 'red' if (k // 3) % 2 == 0 else 'white'
        for q in range(3):
            A, B = rings[q], rings[q + 1]
            for k in range(NS):
                k2 = (k + 1) % NS
                m.face([A[k], A[k2], B[k2], B[k]], wcol(k))
        for k in range(NS):
            m.face([rings[3][k], rings[3][(k + 1) % NS], cen], wcol(k))
        if side == 1:
            rim1 = rings[0]
        else:
            for k in range(NS):  # the candy's rim
                k2 = (k + 1) % NS
                m.face([rim1[k], rim1[k2], rings[0][k2], rings[0][k]], 'white2')
        sc = Vector((0, Y(1410) - c.y, Z(195) - c.z)) + c
        sc = sc + nrm * side * 0.09
        pts = []
        for k in range(10):
            a = math.pi / 2 + k * math.pi / 5
            rr = 0.27 if k % 2 == 0 else 0.11
            pts.append(sc + (ex * math.sin(a) + ey * math.cos(a)) * rr)
        ids = [m.add_v(p) for p in pts]
        fr, bk = m.add_v(sc + nrm * side * 0.08), m.add_v(sc - nrm * side * 0.03)
        for k in range(10):
            k2 = (k + 1) % 10
            m.face([ids[k], ids[k2], fr], 'gold' if k % 2 else 'gold2')
            m.face([ids[k2], ids[k], bk], 'gold2')
        rb = [m.add_v(sc + nrm * side * 0.07 + (ex * math.cos(a) + ey * math.sin(a)) * 0.07) for a in (0, 1.571, 3.142, 4.712)]
        rt = m.add_v(sc + nrm * side * 0.16)
        for k in range(4):
            m.face([rb[k], rb[(k + 1) % 4], rt], 'ruby')


def whiskers(m):
    tips = []
    for s in (-1, 1):
        for key in ('A', 'B+' if s > 0 else 'B-'):
            mark(m, 'wh' + key)
            pts = WHISK[key]
            n = len(pts)
            xs = [s * (0.20 + 0.10 * i / (n - 1)) for i in range(n)]
            tip = tapered(m, pts, 0.055, 0.035, 4, lambda i, k, key=key: ('white', 'white2', 'red', 'white')[k] if key == 'A' else ('white' if i < n - 2 else 'emerald'), xs)
            if key != 'A':
                tips.append(tip + (tip - Vector((xs[-2], Y(pts[-2][0]), Z(pts[-2][1])))).normalized() * 0.09)
    return tips


def head():
    m = Mesh()
    skull(m)
    horns(m)
    blades(m)
    crest(m)
    tips = whiskers(m)
    _MARKS.append((len(m.v), len(m.f), None))
    parts = {}
    for (v0, f0, nm), (v1, f1, _) in zip(_MARKS, _MARKS[1:]):
        dx, dy = OFFS.get(nm, (0, 0))
        for i in range(v0, v1):
            m.v[i] = m.v[i] + Vector((0, dx / 100, -dy / 100))
        parts.setdefault(nm, []).extend(range(f0, f1))
    keys = ['whB-', 'whB+']  # whiskers() runs side -1 first
    tips = [t + Vector((0, OFFS.get(k, (0, 0))[0] / 100, -OFFS.get(k, (0, 0))[1] / 100)) for t, k in zip(tips, keys)]
    # side-view triangles per part (for the fitter)
    dump = {}
    for nm, fl in parts.items():
        tl = []
        for fi in fl:
            idx = m.f[fi][0]
            for k in range(1, len(idx) - 1):
                tl.append([[m.v[idx[0]].y, m.v[idx[0]].z], [m.v[idx[k]].y, m.v[idx[k]].z], [m.v[idx[k + 1]].y, m.v[idx[k + 1]].z]])
        dump[nm] = tl
    for t, k in zip(tips, keys):  # the Neon star on each whisker tip rides with its whisker
        st = []
        for j in range(8):
            a0, a1 = j * math.pi / 4, (j + 1) * math.pi / 4
            r0, r1 = (0.23 if j % 2 == 0 else 0.06), (0.23 if j % 2 else 0.06)
            st.append([[t.y, t.z], [t.y + math.cos(a0) * r0, t.z + math.sin(a0) * r0], [t.y + math.cos(a1) * r1, t.z + math.sin(a1) * r1]])
        dump[k] += [[[p[0] - OFFS.get(k, (0, 0))[0] / 100, p[1] + OFFS.get(k, (0, 0))[1] / 100] for p in tri] for tri in st]
    json.dump(dump, open(os.path.join(HERE, 'gate', 'head_parts_v3.json'), 'w'))
    global HEAD_EDGE
    HEAD_EDGE = Mesh()
    for nm, p0, p1, r0 in EDGES:
        o = Vector((0, OFFS.get(nm, (0, 0))[0] / 100, -OFFS.get(nm, (0, 0))[1] / 100))
        edge_strip(HEAD_EDGE, p0 + o, p1 + o, r0)
    return m, tips


def head_glow(tips):
    m = Mesh()
    for t in tips:
        star4(m, t, 0.23, 'glow', 0.03, inner=0.26)
    return m


def run():
    scn = bpy.data.scenes.get('NorthStarDragon') or bpy.data.scenes.new('NorthStarDragon')
    if bpy.context.window: bpy.context.window.scene = scn
    coll = scn.collection
    for ob in list(coll.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    img = palette_image()
    mat = material(img)
    info = {'pieces': []}
    hm, tips = head()
    hm.build('Head', mat, coll)
    head_glow(tips).build('Head_Glow', mat, coll)
    HEAD_EDGE.build('Head_Edge', mat, coll)
    info['tips'] = [list(t) for t in tips]
    info['pieces'].append({'name': 'Head', 'len': 0.0})
    for i in range(12):
        ob = segment(i, 0).build('Seg%02d' % (i + 1), mat, coll)
        ob.location = (0, SEG_Y[i], SEG_Z[i])
        info['pieces'].append({'name': ob.name, 'len': round(SEG_LEN[i], 4), 'y': round(SEG_Y[i], 4)})
    yb = (_J[12] - NECK_PX) / 100
    t = tail().build('Tail', mat, coll)
    t.location = (0, yb - 0.33, SEG_Z[-1] - 0.01)
    tg = tail_glow().build('Tail_Glow', mat, coll)
    tg.location = (0, (62 - NECK_PX) / 100, SEG_Z[-1] + 0.02)
    info['pieces'].append({'name': 'Tail', 'len': 0.7, 'y': round(yb - 0.33, 4)})
    info['tris'] = sum(len(o.data.polygons) for o in coll.objects)
    info['diam'] = SEG_D[0]
    with open(os.path.join(HERE, 'build_info_v3.json'), 'w') as f:
        json.dump(info, f, indent=1)
    print('tris', info['tris'], 'objects', len(coll.objects))
    return info


if __name__ == '__main__' or True:
    run()

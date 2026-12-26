"""The gun kit, from sheet_guns.png (both guns) and the bottom row of sheet_props.png (crate, bag, shutter).
Guns: one mesh each, 150 sheet pixels = 1 stud, muzzle to -Z, the origin is where the hand holds the grip (px 384,186 / 412,410).
Colours are plain screen colours in the corners. Kite, Monsoon, Crate, Bag, Shutter, Flash."""
from kitlib import *
from mathutils.geometry import tessellate_polygon

STEEL, DARK, HOLE = (92, 96, 103), (58, 61, 67), (20, 21, 24)
TEAK, TEAKD = (166, 98, 58), (118, 66, 38)
BRASS, BRASSD = (226, 182, 88), (150, 110, 46)
S = 1 / 150.


def offset(P, d):
    """The outline moved in by d (counter-clockwise or not: it finds out)."""
    n = len(P); A = sum(P[i][0] * P[(i + 1) % n][1] - P[(i + 1) % n][0] * P[i][1] for i in range(n)); s = 1 if A > 0 else -1; out = []
    for i in range(n):
        a, b, c = V(P[i - 1]), V(P[i]), V(P[(i + 1) % n]); u, w = (b - a).normalized(), (c - b).normalized()
        n0, n1 = V((-u.y, u.x)) * s, V((-w.y, w.x)) * s; m = (n0 + n1); m = m / max(.35, m.dot(n0) if m.length else 1); out.append(tuple(b + m * d))
    return out


def slab(m, px, half, bevel, col, at, edge=1.3, both=True, x0=0., inset=None, hole=None, pit=0):
    """A sheet outline (px) pushed out to both sides of the middle (X), its edges taken off by `bevel` px: the lighter rim the sheet draws.
    both=False: a thin plate on each side only, from x0 px out to half px. hole = an outline left open in the side faces (a plate
    sits there, so no face hides close under another), with pit px deep walls and floor when pit is given."""
    f = lambda q, x: (x * S, (at[1] - q[1]) * S, (q[0] - at[0]) * S)
    A = sum(px[i][0] * px[(i + 1) % len(px)][1] - px[(i + 1) % len(px)][0] * px[i][1] for i in range(len(px)))
    P = px if A > 0 else px[::-1]; I = offset(P, inset or bevel); n = len(P); Q = I + list(hole or []); tri = tessellate_polygon([[V((*q, 0)) for q in L] for L in (I, hole) if L]); e = mul(col, edge)
    def put(a, b, c, want, colr):
        g = (V(b) - V(a)).cross(V(c) - V(a)); q = [a, b, c] if g.dot(V(want)) > 0 else [a, c, b]; m.face(q, colr)
    for s in (-1, 1):
        for t in tri: put(*[f(Q[i], s * half) for i in t], (s, 0, 0), col)
        if pit:
            hm = V((0, 0, 0))
            for q in hole: hm += V(f(q, s * half)) / len(hole)
            for t in tessellate_polygon([[V((*q, 0)) for q in hole]]): put(*[f(hole[i], s * (half - pit)) for i in t], (s, 0, 0), mul(TEAKD, .9))
            for i in range(len(hole)):
                a, b = hole[i], hole[(i + 1) % len(hole)]; w = hm - (V(f(a, s * half)) + V(f(b, s * half))) / 2; k = (f(a, s * half), f(b, s * half), f(b, s * (half - pit)), f(a, s * (half - pit))); put(k[0], k[1], k[2], w, TEAKD); put(k[0], k[2], k[3], w, TEAKD)
        for i in range(n):
            j = (i + 1) % n; d = V(P[j]) - V(P[i]); o = V((0, d.x, d.y)).normalized()      # outwards: outline runs clockwise on screen (y down)
            a, b, c, e_ = f(P[i], s * (half - bevel)), f(P[j], s * (half - bevel)), f(I[j], s * half), f(I[i], s * half); w = (s * .7, o.y, -o.z) if False else None
            mid = (V(a) + V(b)) / 2 - (V(c) + V(e_)) / 2; w = V((s * .5, mid.y, mid.z)); put(a, b, c, w, e); put(a, c, e_, w, e)
            w = V((0, mid.y, mid.z)); lo = 0 if both else x0
            a2, b2 = f(P[i], s * lo), f(P[j], s * lo); put(a, b, b2, w, col); put(a, b2, a2, w, col)


def strip(m, px, wide, thick, col, at):
    """A bent band (trigger ring, trigger): the middle line in px, thick px in the picture, wide px across."""
    n = len(px); L, R = [], []
    for i in range(n):
        a, b = V(px[max(0, i - 1)]), V(px[min(n - 1, i + 1)]); d = (b - a).normalized(); k = V((-d.y, d.x)) * thick / 2; L.append(V(px[i]) + k); R.append(V(px[i]) - k)
    f = lambda q, x: V((x * S, (at[1] - q[1]) * S, (q[0] - at[0]) * S))
    for i in range(n - 1):
        q = [f(L[i], -wide / 2), f(L[i + 1], -wide / 2), f(R[i + 1], -wide / 2), f(R[i], -wide / 2)]; r = [f(p, wide / 2) for p in (L[i], L[i + 1], R[i + 1], R[i])]
        F = [q, r, [q[0], q[1], r[1], r[0]], [q[2], q[3], r[3], r[2]]]
        if i == 0: F.append([q[3], q[0], r[0], r[3]])
        if i == n - 2: F.append([q[1], q[2], r[2], r[1]])
        m.solid(F, sum(q + r, V((0, 0, 0))) / 8, [col, col, mul(col, 1.15), mul(col, .9)] + [col] * (len(F) - 4))


def wall(m, z0, z1, y0, y1, x, holes, deep, col, dark, s):
    """A flat side face at x, with pressed-in slots (z0, z1, y0, y1)."""
    zs = sorted({z0, z1, *[h[0] for h in holes], *[h[1] for h in holes]}); ys = sorted({y0, y1, *[h[2] for h in holes], *[h[3] for h in holes]})
    def quad(a, b, c, d, want, colr):
        g = (V(b) - V(a)).cross(V(c) - V(a)); m.face([a, b, c, d] if g.dot(V(want)) > 0 else [d, c, b, a], colr)
    for i in range(len(zs) - 1):
        for j in range(len(ys) - 1):
            c = ((zs[i] + zs[i + 1]) / 2, (ys[j] + ys[j + 1]) / 2)
            if any(h[0] < c[0] < h[1] and h[2] < c[1] < h[3] for h in holes): continue
            quad((x, ys[j], zs[i]), (x, ys[j], zs[i + 1]), (x, ys[j + 1], zs[i + 1]), (x, ys[j + 1], zs[i]), (s, 0, 0), col)
    for a, b, c, d in holes:
        w = x - s * deep
        quad((w, c, a), (w, c, b), (w, d, b), (w, d, a), (s, 0, 0), dark)
        quad((x, c, a), (x, c, b), (w, c, b), (w, c, a), (0, 1, 0), mul(dark, 1.7)); quad((x, d, a), (x, d, b), (w, d, b), (w, d, a), (0, -1, 0), dark)
        quad((x, c, a), (x, d, a), (w, d, a), (w, c, a), (0, 0, 1), dark); quad((x, c, b), (x, d, b), (w, d, b), (w, c, b), (0, 0, -1), mul(dark, 1.4))


def grip(m, px, at, half=21, bevel=9):
    slab(m, px, half, bevel, TEAK, at, edge=1.12)


def guard(m, px, tr, at):
    m.tag = 'guard'; strip(m, px, 15, 8, STEEL, at); m.tag = 'trigger'; strip(m, tr, 8, 7, mul(STEEL, 1.25), at)


def kite():
    m = Mesh('Kite'); at = (384, 186); f = lambda x, y, z: (x * S, (at[1] - y) * S, (z - at[0]) * S)
    # the eight-sided block: ring by ring, front to back (z, how far the outline is pulled in)
    m.tag = 'block'
    def octa(z, k):
        w, t, b = 34.5 - k, 67 + k, 155 - k
        return [f(-w + 13, t, z), f(w - 13, t, z), f(w, t + 11, z), f(w, b - 17, z), f(w - 17, b, z), f(-w + 17, b, z), f(-w, b - 17, z), f(-w, t + 11, z)]
    R = [octa(148, 7), octa(155, 0), octa(266, 0), octa(284, 11)]; mid = V(f(0, 111, 212))
    lite = [mul(STEEL, 1.28), mul(STEEL, 1.2), None, mul(STEEL, .95), mul(STEEL, .8), mul(STEEL, .95), None, mul(STEEL, 1.2)]
    for r in range(3):
        for i in range(8):
            j = (i + 1) % 8; c = lite[i] or STEEL
            if r == 1 and lite[i] is None: continue
            q = [R[r][i], R[r][j], R[r + 1][j], R[r + 1][i]]; m.solid([q], mid, mul(STEEL, 1.4) if r == 0 else mul(STEEL, .9) if r == 2 else c)
    m.solid([R[0]], mid, mul(STEEL, .85)); m.solid([R[3]], mid, DARK)
    for s in (-1, 1):
        y0, y1 = f(0, 138, 0)[1], f(0, 78, 0)[1]; z = lambda p: (p - at[0]) * S
        wall(m, z(155), z(266), y0, y1, s * 34.5 * S, [(z(172), z(214), f(0, y + 3.2, 0)[1], f(0, y - 3.2, 0)[1]) for y in (96, 107, 118)], 6 * S, STEEL, HOLE, s)
        # the kite badge
        m.tag = 'badge'; b = [f(s * 37, 77, 252), f(s * 37, 107, 272), f(s * 37, 137, 252), f(s * 37, 107, 232)]; lo = [f(s * 34, 77, 252), f(s * 34, 107, 272), f(s * 34, 137, 252), f(s * 34, 107, 232)]; top = f(s * 45, 105, 252)
        m.solid([[b[i], b[(i + 1) % 4], top] for i in range(4)] + [[b[i], b[(i + 1) % 4], lo[(i + 1) % 4], lo[i]] for i in range(4)], f(s * 36, 107, 252), [mul(BRASS, k) for k in (1.02, .74, .86, 1.12)] + [BRASSD] * 4); m.tag = 'block'
    # muzzle: a collar and the hole
    m.tag = 'muzzle'; c = f(0, 102, 150)
    m.lathe(c, [(23 * S, 0), (23 * S, 7 * S), (20.5 * S, 10 * S), (15 * S, 10 * S), (14 * S, 7 * S), (13.5 * S, -20 * S), (0, -20 * S)], 16, [DARK, mul(STEEL, 1.35), mul(STEEL, 1.1), STEEL, HOLE, HOLE], axis=(0, 0, -1))
    m.tag = 'bead'; m.lathe(f(0, 69, 166), [(3 * S, 0), (3.5 * S, 3 * S), (7.5 * S, 6 * S), (8 * S, 10 * S), (5.5 * S, 15 * S), (0, 17 * S)], 10, BRASS)
    # frame, its raised plate and pin
    pl = [(292, 95), (346, 95), (352, 101), (352, 113), (346, 119), (292, 119)]
    m.tag = 'frame'; slab(m, [(268, 74), (334, 74), (341, 67.5), (357, 67.5), (390, 97), (390, 122), (376, 134), (352, 151), (268, 151)], 27, 8, STEEL, at, hole=pl)
    m.tag = 'plate'; slab(m, pl, 30, 3, mul(STEEL, 1.08), at, both=False, x0=26)
    for s in (-1, 1): m.cyl(f(s * 29.5, 107, 337), f(s * 32.5, 107, 337), 4.5 * S, 8, mul(STEEL, 1.4), caps='+')
    guard(m, [(276, 150), (281, 172), (290, 182), (306, 186), (324, 184), (338, 176), (346, 160), (352, 150)], [(322, 150), (325, 161), (322, 171), (314, 178)], at)
    m.tag = 'grip'; grip(m, [(343, 154), (374, 131), (386, 131), (391, 152), (402, 178), (425, 212), (423, 221), (380, 237), (372, 234), (363, 196), (350, 168)], at)
    return m


def monsoon():
    m = Mesh('Monsoon'); at = (412, 410); f = lambda x, y, z: (x * S, (at[1] - y) * S, (z - at[0]) * S)
    m.tag = 'barrel'; c = f(0, 328, 292)
    L = lambda c, prof, n, cols: m.lathe(c, [(r * S, h * S) for r, h in prof], n, cols, axis=(0, 0, -1))
    L(c, [(25, 0), (25, 184)], 20, STEEL)
    m.tag = 'funnel'      # brass: a neck ring, the flare, a rolled lip, the dark throat
    L(c, [(24, 183), (28, 184), (28, 192), (25.5, 194), (27, 200), (31, 209), (35, 214), (35, 220), (32, 221.5), (28, 219), (21, 206), (19.5, 190), (19, 150), (0, 150)], 20,
      [BRASSD, BRASS, BRASSD, mul(BRASS, .92), BRASS, BRASS, mul(BRASS, 1.15), mul(BRASS, 1.1), mul(BRASS, .9), mul(BRASS, .7), HOLE, HOLE, HOLE])
    m.tag = 'tube'; c2 = f(0, 378, 224); L(c2, [(10.5, 0), (10.5, 118)], 12, DARK); L(c2, [(10.5, 114), (13, 115), (13, 122), (10, 125), (0, 125)], 12, [STEEL, STEEL, mul(STEEL, 1.35), mul(STEEL, 1.1)])
    m.tag = 'drum'; c3 = f(0, 378, 286)
    L(c3, [(0, 0), (47, 0), (50, 3), (50, 9), (46, 12), (46, 53), (50, 56), (50, 62), (47, 65), (30, 65), (27, 62), (0, 62)], 22, [DARK, mul(STEEL, 1.35), STEEL, DARK, STEEL, DARK, STEEL, mul(STEEL, 1.35), STEEL, DARK, mul(STEEL, .9)])
    pl = [(296, 309), (354, 309), (374, 331), (358, 350), (296, 348)]
    m.tag = 'body'; slab(m, [(284, 293), (354, 293), (415, 333), (415, 352), (398, 362), (372, 374), (340, 376), (284, 358)], 34, 11, STEEL, at, hole=pl)
    m.tag = 'plate'; slab(m, pl, 37, 3, mul(STEEL, 1.1), at, both=False, x0=33)
    m.tag = 'pump'
    P = [(113, 361), (117, 357), (203, 357), (207, 361), (207, 398), (203, 402), (117, 402), (113, 398)]; slab(m, P, 22, 7, TEAK, at, edge=1.12, hole=[(121, 374), (199, 374), (199, 394), (121, 394)], pit=5)
    z = lambda p: (p - at[0]) * S
    for s in (-1, 1):      # the ribbed pad on each side: bars that stand proud, dark wood between them
        for i in range(6): q = 124 + i * 13; m.box((min(s * 17, s * 25) * S, (at[1] - 393.9) * S, z(q)), (max(s * 17, s * 25) * S, (at[1] - 374.1) * S, z(q + 7)), mul(TEAK, 1.06), skip='-x' if s > 0 else '+x')
    guard(m, [(302, 362), (304, 385), (311, 399), (324, 408), (345, 408), (360, 400), (372, 382), (378, 370)], [(344, 372), (348, 384), (345, 394), (337, 401)], at)
    m.tag = 'grip'; grip(m, [(372, 374), (400, 356), (412, 355), (416, 374), (427, 400), (452, 437), (450, 444), (407, 461), (400, 458), (391, 424), (379, 396)], at)
    return m


def crate():
    """3.9 wide, 1.75 high (3.5 with the lid up), 2.1 deep; bottom middle = origin, front -Z. The two guns lie on the foam as parts of their own."""
    m = Mesh('Crate'); W, H, Dp = 1.95, 1.7, 1.05; r = random.Random(4); wood = lambda: mul(TEAK, r.uniform(.88, 1.06))
    m.tag = 'planks'
    for i in range(3):
        y0, y1 = .06 + i * .54, .06 + i * .54 + .54
        for z0, z1, up in ((-Dp, -Dp + .12, '-z'), (Dp - .12, Dp, '+z')): m.plank((-W, y0, z0), (W, y1, z1), 0, up, wood(), .035, caps='-+', cuts=[-.65, .65])
        for x0, x1, up in ((-W, -W + .12, '-x'), (W - .12, W, '+x')): m.plank((x0, y0, -Dp + .12), (x1, y1, Dp - .12), 2, up, wood(), .035, caps='')
    m.box((-W + .1, .06, -Dp + .1), (W - .1, .12, Dp - .1), TEAKD, skip='+y')
    # the top rim and the foam, a hand under it
    for lo, hi in (((-W + .02, 1.66, -Dp + .02), (W - .02, 1.74, -Dp + .16)), ((-W + .02, 1.66, Dp - .16), (W - .02, 1.74, Dp - .02)), ((-W + .02, 1.66, -Dp + .16), (-W + .16, 1.74, Dp - .16)), ((W - .16, 1.66, -Dp + .16), (W - .02, 1.74, Dp - .16))): m.box(lo, hi, mul(TEAK, 1.12))
    m.tag = 'foam'; nx, nz = 12, 7; X = lambda i: -W + .13 + (2 * W - .26) * i / nx; Z = lambda k: -Dp + .13 + (2 * Dp - .26) * k / nz; h = [[1.4 + .05 * noise.noise(V((i * .9, k * .9, 2))) for k in range(nz + 1)] for i in range(nx + 1)]
    for i in range(nx):
        for k in range(nz):
            q = [(X(i), h[i][k], Z(k)), (X(i), h[i][k + 1], Z(k + 1)), (X(i + 1), h[i + 1][k + 1], Z(k + 1)), (X(i + 1), h[i + 1][k], Z(k))]; c = mul((52, 54, 59), 1.08 if (i + k) % 2 else .96); m.face([q[0], q[1], q[2]], c); m.face([q[0], q[2], q[3]], c)
    # steel corners, straps with their clasps
    m.tag = 'steel'
    for sx in (-1, 1):
        for sz in (-1, 1):
            for y0, y1 in ((0, .42), (1.36, 1.8)):
                x0, z0 = sx * W, sz * Dp; g = .055; a = lambda u, v: (min(u, v), max(u, v)); xx = a(x0 + sx * g, x0 - sx * .36)
                zi = a(z0 - sz * .05, z0 - sz * .36)      # (an L: the side leg starts where the front leg ends)
                m.box((xx[0], y0, min(z0 + sz * g, z0 - sz * .05)), (xx[1], y1, max(z0 + sz * g, z0 - sz * .05)), STEEL)
                m.box((min(x0 + sx * g, x0 - sx * .05), y0, zi[0]), (max(x0 + sx * g, x0 - sx * .05), y1, zi[1]), STEEL)
    for x in (-1.02, 1.02):
        m.tag = 'strap'; m.box((x - .17, .02, -Dp - .07), (x + .17, 1.7, -Dp + .02), TEAKD, skip='+z'); m.tag = 'steel'; m.box((x - .13, 1.2, -Dp - .16), (x + .13, 1.56, -Dp - .07), STEEL, skip='+z'); m.box((x - .06, 1.28, -Dp - .21), (x + .06, 1.46, -Dp - .16), BRASS, skip='+z')
    # the lid, leaning back on its hinge
    old = m.M; m.M = Matrix.Translation(V((0, 1.72, Dp - .02))) @ Matrix.Rotation(math.radians(24), 4, 'X') @ Matrix.Identity(4)
    m.tag = 'lid'
    for i in range(3): m.plank((-W + .04, .04 + i * .6, .0), (W - .04, .64 + i * .6, .13), 0, '+z', wood(), .035, caps='-+', cuts=[-.65, .65])
    m.box((-W + .135, .02, -.06), (W - .135, 1.725, -.0), mul(TEAK, .8), skip='+z')
    for lo, hi in (((-W, .02, -.2), (-W + .13, 1.86, .0)), ((W - .13, .02, -.2), (W, 1.86, .0)), ((-W + .13, 1.73, -.2), (W - .13, 1.86, .0))): m.box(lo, hi, wood())
    m.tag = 'steel'
    for sx in (-1, 1):
        a, b = sorted((sx * (W + .05), sx * (W - .34))); m.box((a, 1.5, -.25), (b, 1.92, .18), STEEL)
    for x in (-1.02, 1.02): m.tag = 'strap'; m.box((x - .17, .0, .13), (x + .17, 1.9, .19), TEAKD, skip='-z')
    m.M = old
    return m


def bag():
    """The falling cash bag: 1.5 wide, 1.95 high, origin at its bottom."""
    m = Mesh('Bag'); G = (58, 132, 78); n = 14; rows = [(0, 0), (.42, .02), (.62, .1), (.74, .34), (.72, .62), (.58, .95), (.38, 1.2), (.21, 1.36), (.19, 1.43), (.3, 1.6), (.37, 1.78)]
    def pt(i, k):
        r, y = rows[k]; a = 2 * math.pi * i / n; fold = 1 + (.1 if k >= 6 else .035) * (1 if i % 2 else -1) * (k > 1); sag = 1 + .05 * math.sin(a * 2 + 1) * (2 <= k <= 5); return V((math.cos(a) * r * fold * sag, y + (.05 if k == 10 and i % 2 else 0), math.sin(a) * r * fold * sag * .92))
    m.tag = 'cloth'
    for k in range(len(rows) - 1):
        for i in range(n):
            q = [pt(i, k), pt(i + 1, k), pt(i + 1, k + 1), pt(i, k + 1)]; mid = V((0, .7 if k < 7 else rows[k][1], 0)); c = mul(G, (.78, .86, 1, 1.05, 1.08, 1.1, 1, .8, .95, 1.18)[k] * (1.05 if i % 2 else .95))
            N = [V((p.x, (.5 - 0) * (p.y - .65) if k < 6 else -.2 if k > 7 else .4, p.z)).normalized() for p in q]
            if (q[1] - q[0]).cross(q[2] - q[0]).dot(sum(q, V((0, 0, 0))) / 4 - mid) < 0: q, N = q[::-1], N[::-1]
            m.face(q, c, N) if k else m.solid([[q[0], q[1], q[2]] if (q[0] - q[1]).length > 1e-6 else [q[0], q[2], q[3]]], (0, .7, 0), c)
    top = [pt(i, 10) for i in range(n)]; low = [V((p.x * .4, 1.52, p.z * .4)) for p in top]
    for i in range(n): j = (i + 1) % n; m.face([top[i], low[i], low[j], top[j]] if (low[i] - top[i]).cross(low[j] - top[i]).y > 0 else [top[j], low[j], low[i], top[i]], mul(G, .55))
    m.face(low[::-1] if (low[1] - low[0]).cross(low[2] - low[0]).y < 0 else low, mul(G, .35))
    m.tag = 'rope'; m.ring((0, 1.4, 0), (0, 1, 0), .215, .05, 14, 6, BRASS); m.tag = 'clasp'; m.lathe((0, 1.4, -.2), [(.12, 0), (.12, .06), (.09, .09), (0, .09)], 8, [BRASSD, mul(BRASS, 1.15), BRASS], axis=(0, 0, -1))
    for sx, l in ((-1, .3), (1, .42)): m.cyl((sx * .03, 1.36, -.27), (sx * .1, 1.36 - l, -.46 - l * .3), .025, 6, BRASS, caps='+')
    return m


def shutter():
    """The roller shutter, 10 x 10, .3 thick; the game stretches it to the doorway. 26 ribs, a brass strip at the bottom."""
    m = Mesh('Shutter'); n = 26; W = 5; st = (128, 133, 140); h = 9.6 / n
    m.tag = 'ribs'
    for s in (-1, 1):
        for i in range(n):
            y = -4.6 + i * h; a, b, c, d = (y, .07), (y + h * .22, .13), (y + h * .72, .13), (y + h, .07)
            for (p, q, k) in ((a, b, .82), (b, c, 1.0), (c, d, 1.28)):
                w = W - .22; F = [(-w, p[0], s * p[1]), (w, p[0], s * p[1]), (w, q[0], s * q[1]), (-w, q[0], s * q[1])]; m.face(F if s > 0 else F[::-1], mul(st, k))
    m.tag = 'foot'; m.box((-W, -5, -.15), (W, -4.75, .15), BRASS); m.box((-W, -4.75, -.11), (W, -4.6, .11), DARK, skip='-y')
    m.tag = 'rails'
    for s in (-1, 1): a, b = sorted((s * W, s * (W - .22))); m.box((a, -4.6, -.15), (b, 5, .15), mul(st, .8), cuts=[0], axis=1)
    return m


def flash():
    """The muzzle flash: a six-point star with a long front spike, one plain colour (Neon in the game). -Z = where the shot goes."""
    m = Mesh('Flash'); C = (255, 214, 120); H = (255, 246, 214); n = 6; ring = []
    for i in range(n * 2):
        a = math.pi * i / n; r = (.62 if i % 4 == 0 else .46) if i % 2 == 0 else .17; ring.append(V((math.cos(a) * r, math.sin(a) * r, -.1 if i % 2 == 0 else -.04)))
    tip, back = V((0, 0, -1.15)), V((0, 0, .1)); hub = [V((math.cos(math.pi * i / n) * .15, math.sin(math.pi * i / n) * .15, -.28)) for i in range(n * 2)]
    F, K = [], []
    for i in range(n * 2):
        j = (i + 1) % (n * 2); F += [[ring[i], ring[j], hub[j]], [ring[i], hub[j], hub[i]], [hub[i], hub[j], tip], [ring[j], ring[i], back]]; K += [C, C, H, C]
    m.solid(F, (0, 0, -.1), K); return m


ALL = dict(kite=kite, monsoon=monsoon, crate=crate, bag=bag, shutter=shutter, flash=flash)
NAMES = dict(kite='Kite', monsoon='Monsoon', crate='Crate', bag='Bag', shutter='Shutter', flash='Flash')
REACH = dict(kite=.3, monsoon=.35, crate=.9, bag=.5, shutter=.4)


def build(which):
    m = ALL[which](); out = [m]
    if which in REACH: bake(out, out, REACH[which], k=.85, cap=.45, rays=48)
    return out


LOOK = dict(Kite=(.42, .1), Monsoon=(.42, .1), Crate=(.7, 0), Bag=(.85, 0), Shutter=(.4, .2))
GLOW = {'Flash': 2.}
WORLD = ((.6, .62, .66), .75)


def views(parts):
    P = [p for t in parts[0].T for p in t[0]]; lo = [min(p[k] for p in P) for k in range(3)]; hi = [max(p[k] for p in P) for k in range(3)]; c = tuple((a + b) / 2 for a, b in zip(lo, hi)); s = [b - a for a, b in zip(lo, hi)]; big = max(s); o = big * 1.12; d = big * 3
    e = lambda x, y, z: (c[0] + x * d, c[1] + y * d, c[2] + z * d)
    return [('side', e(-1, 0, 0), c, 0, o, (), (900, 620)), ('front', e(0, 0, -1), c, 0, o, (), (700, 620)), ('back', e(0, 0, 1), c, 0, o, (), (700, 620)), ('top', e(0, 1, .0001), c, 0, o, (), (900, 620)), ('threequarter', e(-.5, .33, -.42), c, 32, 0, (), (1000, 720)), ('threequarter2', e(.42, .3, .5), c, 32, 0, (), (1000, 720))]


def lights(area, point):
    area((-3, 5, -4), (0, 0, 0), 3, 330); area((4, 3, 3), (0, 0, 0), 4, 160, (.85, .92, 1))

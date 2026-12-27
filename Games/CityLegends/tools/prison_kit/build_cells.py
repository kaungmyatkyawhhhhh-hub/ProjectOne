"""The cell house: outside, inside, roof (sheet/outside_sheet.jpg, sheet/cellhouse_sheet.jpg, the roof at night in sheet/rooms_sheet.jpg).
All numbers from plan.py CELLS. Rows: front = ground floor z 127.2..141 (its 8 cells belong to the players), back = z 171..184.8.
In a cell: u = studs from the wall on its -X side line, d = studs from the hall into the cell."""
import math
from base import *
import plan as PL

GROUP = 'PrisonCells'; GLOW = ('Tubes', 'GlassLit'); REACH = 3.4
K = PL.CELLS; X0, X1, Z0, Z1 = K['box']; T = K['wall']; F1, F2, RF, TOP = PL.FLOOR, K['floor2'], K['roof'], K['top']; C1, C2 = F2 - K['slab'], RF - K['slab']
XA, XB = X0 + T, X1 - T; CX = [K['x'][0] + K['pitch'] * i for i in range(9)]; ZF, ZB = K['hall']; GA = K['gallery']; EZ = X1 - 12.6                  # EZ -300.6: the stairwell's side of the wall behind cell 8
SKY = (-385.5, -359.5, -333.5); SKZ = (147., 165.)                      # skylights: middles, from and to
DOOR = (4.85, 10.15); BARS = (.55, 4.85); DH = 9.2                      # in a cell's front: the door's hole, the bars beside it (PrisonData: the door hangs at u 7.5)

BRICK, CRM, CRMD, CEM, MOSS = (172, 74, 56), (232, 216, 184), (214, 196, 162), (178, 172, 160), (132, 136, 98)
IN, RED, LINE, CEIL = (250, 230, 188), (190, 66, 50), (250, 244, 230), (240, 230, 208)
TEAL, TEALD, TEALL = (46, 112, 112), (40, 74, 78), (70, 138, 134); RUST = (134, 106, 84); SKYB = (132, 168, 188)
TILE, WORN, CELLF, STRIP = (196, 62, 46), (212, 118, 90), (186, 124, 100), (236, 216, 180); FRM = (62, 98, 98); WD, WDD = (168, 114, 74), (134, 90, 58)
CLAY, CLAYD, IRON = (178, 98, 64), (140, 72, 48), (74, 80, 84)
LIT = ((150, 112, 60), (128, 94, 48), (96, 70, 36))
band = lambda f: ((f + 3.8, RED), (f + 4.1, LINE), (999, IN))
LONGYI = (((176, 50, 46), (240, 226, 206)), ((44, 84, 142), (222, 228, 232)), ((46, 110, 70), (232, 204, 112)), ((104, 62, 128), (228, 214, 232)), ((210, 146, 48), (124, 58, 44)), ((32, 106, 112), (232, 222, 190)), ((60, 58, 72), (198, 88, 72)))


# ---- tools ------------------------------------------------------------------------------------------------------------------
def wall(name, tag, ax, at, side, a, b, y0, y1, holes=(), bands=((999, CRM),), gx=(), gy=(), pts=(), stains=(), outline=None):
    """One side of a wall with only the points it is given (base.face sets many more). stains: (s, y, length, half width, dark) = rain running
    down from there. outline: (s, y) corners when it isn't a rectangle."""
    m = ME(name); n0 = len(m.T)
    if ax == 0: o, u, f = ((b, y0, at), (-1, 0, 0), lambda s: b - s) if side < 0 else ((a, y0, at), (1, 0, 0), lambda s: s - a)
    else: o, u, f = ((at, y0, a), (0, 0, 1), lambda s: s - a) if side < 0 else ((at, y0, b), (0, 0, -1), lambda s: b - s)
    w, h = b - a, y1 - y0; L = []; Q = []; mark_ = {}; runs = []
    hs = [(min(f(p), f(r)), max(q - y0, 0), max(f(p), f(r)), min(t - y0, h)) for p, q, r, t in holes if t > y0 and q < y1]
    inh = lambda x, y, g=0.: any(p - g < x < r + g and q - g < y < t + g for p, q, r, t in hs)
    for p, q, r, t in hs: L.append([(p, q), (r, q), (r, t), (p, t), (p, q)])
    ln = [y for y, _ in bands if y0 + .05 < y < y1 - .05]
    for y in ln: L.append([(0, y - y0), (w, y - y0)])
    out = [(f(s), y - y0) for s, y in outline] if outline else None
    if out: L.append(out + out[:1])
    for x in gx:
        for y in list(gy) + ln:
            if not inh(f(x), y - y0, .3) and (not out or inside(out, f(x), y - y0)): Q.append((f(x), y - y0))
    Q += [(f(s), y - y0) for s, y in pts]
    for s, y, l, g, k in stains:
        x, y = f(s), y - y0; Q.append((x, y)); L.append([(x - g, y), (x - g * .8, y - l * .55), (x, y - l), (x + g * .8, y - l * .55), (x + g, y), (x - g, y)] if y < h - .01 else [(x - g, y), (x - g * .8, y - l * .55), (x, y - l), (x + g * .8, y - l * .55), (x + g, y)])
        runs.append([(x - g, y + .01), (x - g * .8, y - l * .55), (x, y - l), (x + g * .8, y - l * .55), (x + g, y + .01)]); c = V(o) + V(u) * x + UP * y; mark_[tuple(round(e, 1) for e in c)] = k
    def col(x, y):
        if inh(x, y) or (out and not inside(out, x, y)): return None
        for t, c in bands:
            if y + y0 < t: return c
    m.panel(o, u, (0, 1, 0), (w, h), col, L, Q, tag)
    if mark_:
        for t in m.T[n0:]:
            q = (t[0][0] + t[0][1] + t[0][2]) / 3 - V(o); x, y = q.dot(V(u)), q.y
            if not any(inside(e, x, y) for e in runs): continue
            for i, p in enumerate(t[0]):
                k = mark_.get(tuple(round(e, 1) for e in p))
                if k: t[2][i] = mix(mul(t[2][i], k), (92, 92, 76), .18)


def tiles(name, tag, xs, zs, y, col, holes=(), side=1):
    """A floor of tiles: col(x, z, i, j) at each corner of tile i, j."""
    m = ME(name, tag)
    for i, (a, b) in enumerate(zip(xs, xs[1:])):
        for j, (c, d) in enumerate(zip(zs, zs[1:])):
            if any(p < (a + b) / 2 < r and q < (c + d) / 2 < s for p, q, r, s in holes): continue
            p = [(a, y, c), (a, y, d), (b, y, d), (b, y, c)]; quad(m, p, UP * side, None, [col(q[0], q[2], i, j) for q in p])


def ceil(xs, zs, y, col=CEIL, holes=()):
    m = ME('Ceiling', 'ceil')
    for a, b in zip(xs, xs[1:]):
        for c, d in zip(zs, zs[1:]):
            if not any(p < (a + b) / 2 < r and q < (c + d) / 2 < s for p, q, r, s in holes): quad(m, [(a, y, c), (b, y, c), (b, y, d), (a, y, d)], -UP, col)


def strip(m, p, q, up, w, h, col, ends=False):
    """A thin bar lying on something from p to q: its top and two sides."""
    p, q, n = V(p), V(q), V(up).normalized(); d = (q - p).normalized(); s = d.cross(n).normalized() * w / 2; t = n * h
    quad(m, [p - s + t, p + s + t, q + s + t, q - s + t], n, col)
    for k in (1, -1): quad(m, [p + s * k, p + s * k + t, q + s * k + t, q + s * k], s * k, col)
    if ends:
        for e, k in ((p, -1), (q, 1)): quad(m, [e - s, e + s, e + s + t, e - s + t], d * k, col)


def bar(m, p, q, r, col, n=4): m.cyl(p, q, r, n, col, phase=.785)


def rail(m, a, b, n, h=3.3, rows=(.36, .68), drop=.8, first=True, last=True, w=.15):
    """A railing from floor point a to b (may climb): posts and three rails."""
    a, b = V(a), V(b)
    for i in range(n + 1):
        if (i == 0 and not first) or (i == n and not last): continue
        p = a.lerp(b, i / n); m.box((p.x - w, p.y - drop, p.z - w), (p.x + w, p.y + h - .1, p.z + w), TEAL, '-y+y')
    for f in rows: bar(m, a + UP * h * f, b + UP * h * f, .1, TEALL)
    bar(m, a + UP * h, b + UP * h, .17, TEALL)


def lines(xs, y): return [(x, y) for x in xs]


NUM = {}
def digits(n, p, u, h, col):
    """A number painted with a broad brush, p = middle of its foot."""
    def arc(cx, cy, rx, ry, a, b, k): return [(cx + rx * math.cos(math.radians(a + (b - a) * i / k)), cy + ry * math.sin(math.radians(a + (b - a) * i / k))) for i in range(k + 1)]
    if not NUM:
        NUM.update({0: [arc(.45, .5, .34, .44, 90, 450, 8)], 1: [[(.52, 1.), (.52, 0)], [(.2, .74), (.5, .93)]], 2: [arc(.45, .68, .34, .27, 165, -35, 5) + [(.16, .1)], [(.08, .06), (.86, .06)]], 3: [arc(.42, .73, .32, .22, 150, -80, 4), arc(.42, .27, .37, .24, 80, -150, 5)],
                    4: [[(.66, 0), (.66, .98)], [(.62, .93), (.1, .32)], [(.04, .28), (.92, .28)]], 5: [[(.8, .93), (.2, .93), (.16, .55)], arc(.42, .32, .36, .28, 125, -140, 5)], 6: [arc(.45, .3, .33, .26, 90, 450, 7), [(.72, .95), (.3, .72), (.13, .36)]], 7: [[(.1, .93), (.84, .93)], [(.8, .9), (.36, 0)]],
                    8: [arc(.45, .27, .35, .24, 90, 450, 7), arc(.45, .74, .27, .2, -90, 270, 6)], 9: [arc(.45, .68, .33, .26, 90, 450, 7), [(.77, .62), (.6, .28), (.2, .05)]]})
    m = ME('Lines', 'num'); u = V(u); f = u.cross(UP); s = str(n); W = h * .62; p = V(p) - u * (W * (len(s) - 1) / 2 + h * .45 * .62)
    for g, c in enumerate(s):
        for j, line in enumerate(NUM[int(c)]):
            q = [p + u * (W * g + a * h * .62) + UP * b * h + f * .055 * j for a, b in line]; L, R_ = [], []; loop = (q[0] - q[-1]).length < .01
            for i, e in enumerate(q):
                d = [(q[-1] - q[-2]).normalized(), (q[1] - q[0]).normalized()] if loop and i in (0, len(q) - 1) else [(q[k + 1] - q[k]).normalized() for k in (i - 1, i) if 0 <= k < len(q) - 1]; k = d[0] + d[-1]; k = k.normalized() if k.length > .3 else d[0]; w = f.cross(k).normalized() * h * .07 / max(.55, k.dot(d[0])); L.append(e + w); R_.append(e - w)
            for i in range(len(q) - 1): quad(m, [L[i], L[i + 1], R_[i + 1], R_[i]], f, col)


# ---- outside -----------------------------------------------------------------------------------------------------------------
B0, B1, B2, B3 = 1.5, 12.9, 14.3, 26.6                                   # plinth, belt from and to, top band
WY = (7.2, 21.0); WW, WH = 4.8, 2.9                                      # window foot on both floors, its size
OUTP = .45; OUTB = .6


def out(ax, at, side):
    """Local place on an outside wall: (s, y, o) -> world, o = studs out of the wall."""
    return (lambda s, y, o: V((s, y, at + side * o))) if ax == 0 else (lambda s, y, o: V((at + side * o, y, s)))


def obox(m, ax, at, side, s0, s1, y0, y1, o0, o1, col, skip='', cuts=None):
    """A box on a wall; skip: o = the wall side, t top, b bottom, e both ends."""
    p, q = out(ax, at, side)(s0, y0, o0), out(ax, at, side)(s1, y1, o1); lo, hi = [min(a, b) for a, b in zip(p, q)], [max(a, b) for a, b in zip(p, q)]
    k = 'z' if ax == 0 else 'x'; e = 'x' if ax == 0 else 'z'; sk = ''
    if 'o' in skip: sk += ('-' if side > 0 else '+') + k
    if 'f' in skip: sk += ('+' if side > 0 else '-') + k
    if 't' in skip: sk += '+y'
    if 'b' in skip: sk += '-y'
    if 'e' in skip: sk += '-%s+%s' % (e, e)
    m.box(lo, hi, col, sk, cuts, 0 if ax == 0 else 2)


def window(ax, at, side, c, y, w=WW, h=WH, lit=None, hole=False, n=4):
    """A cream frame standing on the wall, dark bars in it. lit None = dark glass. hole = a real way to look through."""
    R_, C, S = ME('Render', 'rib'), ME('Concrete', 'win'), ME('Steel', 'bar'); x = w / 2; o = out(ax, at, side); nrm = o(0, 0, 1) - o(0, 0, 0)
    obox(C, ax, at, side, c - x - .5, c + x + .5, y - .4, y, 0, .75, CRM, 'o'); obox(R_, ax, at, side, c - x - .35, c + x + .35, y + h, y + h + .4, 0, .55, CRM, 'ot')
    for k in (-1, 1): obox(R_, ax, at, side, c + k * x, c + k * (x + .35), y, y + h, 0, .45, CRM, 'otb')
    for i in range(1, n + 1): q = c - x + w * i / (n + 1); obox(S, ax, at, side, q - .09, q + .09, y, y + h, .14, .32, IRON, 'tb' + ('' if hole else 'o'))
    if not hole: quad(ME('Glass' if lit is None else 'GlassLit', 'glass'), [o(c - x, y, .06), o(c + x, y, .06), o(c + x, y + h, .06), o(c - x, y + h, .06)], nrm, (52, 66, 74) if lit is None else LIT[lit])


def vent(ax, at, side, c, y, w, h, lit, nx=4, ny=2):
    """Breeze blocks: the cream lattice every Yangon house has."""
    o = out(ax, at, side); nrm = o(0, 0, 1) - o(0, 0, 0); m = ME('Render' if lit is not None else 'InWalls', 'rib' if lit is not None else 'lat'); x = w / 2; col = CRM if lit is not None else (250, 236, 206)
    quad(ME('GlassLit', 'glass'), [o(c - x, y, .06), o(c + x, y, .06), o(c + x, y + h, .06), o(c - x, y + h, .06)], nrm, LIT[lit] if lit is not None else SKYB)
    for a, b in ((c - x - .3, c - x), (c + x, c + x + .3)): obox(m, ax, at, side, a, b, y - .3, y + h + .3, 0, .4, col, 'otb')
    for a, b in ((y - .3, y), (y + h, y + h + .3)): obox(m, ax, at, side, c - x, c + x, a, b, 0, .4, col, 'oe')
    f = lambda p, q, e, g: quad(m, [o(p[0] - g[0], p[1] - g[1], e), o(p[0] + g[0], p[1] + g[1], e), o(q[0] + g[0], q[1] + g[1], e), o(q[0] - g[0], q[1] - g[1], e)], nrm, col)
    for i in range(1, nx): f((c - x + w * i / nx, y), (c - x + w * i / nx, y + h), .3, (.1, 0))
    for j in range(1, ny): f((c - x, y + h * j / ny), (c + x, y + h * j / ny), .355, (0, .1))
    for i in range(nx):
        for j in range(ny): a, b = (c - x + w * i / nx, y + h * j / ny), (c - x + w * (i + 1) / nx, y + h * (j + 1) / ny); f(a, b, .18, (.08, -.08)); f((a[0], b[1]), (b[0], a[1]), .24, (.08, .08))


def outside():
    XS = [X0] + CX + [X1]; ZS = [Z0, ZF, 156., ZB, Z1]; H = TOP - .4; Rn, Cc, S = ME('Render'), ME('Concrete'), ME('Steel'); pas = (-403.5, 0., -393.5, 10.); rr = random.Random(5)
    sides = [(0, Z0, -1, XS), (0, Z1, 1, XS), (2, X0, -1, ZS), (2, X1, 1, ZS)]
    lit = {(0, 1): 1, (0, 4): 0, (0, 5): 1, (0, 8): 0, (1, 3): 0, (1, 6): 1, (1, 9): 0}
    for si, (ax, at, side, L) in enumerate(sides):
        o = out(ax, at, side); nrm = o(0, 0, 1) - o(0, 0, 0); east = si == 3
        for i, (a, b) in enumerate(zip(L, L[1:])):
            a, b = a + (.95 if i == 0 else .75), b - (.95 if i == len(L) - 2 else .75); c = (a + b) / 2
            if ax == 0 and 0 < i < 9: c = L[i] + 6.5
            for fl, (y0, y1) in enumerate(((B0, B1), (B2, B3))):
                if east and fl == 0: continue
                gate = si == 1 and i == 1 and fl == 0; mine = si == 0 and fl == 0 and 1 <= i <= 8; ven = ax == 2 and i in (1, 2); W = WW if ax == 0 and i else 4.
                holes = [pas] if gate else [(c - WW / 2, WY[0], c + WW / 2, WY[0] + WH)] if mine else []
                y = WY[fl]; q = [] if gate or ven else [(c + k * (W / 2 + .3), y - .42, rr.uniform(3., 4.9), .42, rr.uniform(.62, .76)) for k in (-1, 1)]
                wall('Brick', 'ext', ax, at, side, a, b, y0 - (0 if not gate else B0), y1, holes, ((999, mul(BRICK, rr.uniform(.94, 1.07))),), stains=q)
                if mine: reveal('Render', ax, at, at + T, holes[0], CRMD)
                if ven and fl: vent(ax, at, side, c, 19.6, 8., 3.4, i - 1)
                elif not gate: window(ax, at, side, c, y, W, WH, lit.get((si, i)) if fl or si == 1 else None, mine)
            if not east:                                                   # the plinth, green at its foot
                if si == 1 and i == 1: runs = [(L[1] + .75, pas[0]), (pas[2], L[2] - .75)]
                else: runs = [(a, b)]
                for p, q in runs:
                    quad(Cc, [o(p, 0, .2), o(q, 0, .2), o(q, B0, .2), o(p, B0, .2)], nrm, None, [MOSS, MOSS, CEM, CEM]) if V((q - p, 0, 0)).length > .1 else None
                    quad(Cc, [o(p, B0, .2), o(q, B0, .2), o(q, B0, 0), o(p, B0, 0)], UP, CEM)
        # pillars between the bays, the belt between the floors, the band over the windows
        Rn.tag = 'rib'
        for s in L[1:-1]:
            for y0, y1 in ((0, B1), (B2, B3)):
                if not (east and y0 == 0): obox(Rn, ax, at, side, s - .8, s + .8, y0, y1, 0, OUTP, CRM, 'otb')
        ends = (L[0] - (0 if ax else OUTB), L[-1] + (0 if ax else OUTB)); cu = L[1:-1] if ax == 0 else L[2:3]
        if not east: obox(Rn, ax, at, side, ends[0], ends[1] if ax else X1, B1, B2, 0, OUTB, CRM, 'o' + ('e' if ax else ''), cu)
        quad(Rn, [o(ends[0], B3, 0), o(ends[1], B3, 0), o(ends[1], B3, OUTB), o(ends[0], B3, OUTB)], -UP, CRMD)
        n = 9 if ax == 0 else 4; e = 0 if ax == 0 else OUTB; W = ends[1] - ends[0]; st = [(ends[0] + W * (i + rr.uniform(.25, .75)) / n, H, rr.uniform(3., 3.7), rr.uniform(.25, .6), rr.uniform(.85, .93)) for i in range(n)]
        wall('Render', 'ext', ax, at + side * OUTB, side, ends[0] - e, ends[1] + e, B3, H, bands=((999, CRM),), stains=st)
    for x, sx in ((X0, -1), (X1, 1)):                                      # corner pillars
        for z, sz in ((Z0, -1), (Z1, 1)):
            for y0, y1 in ((0, B1), (B2, B3)):
                e = 0. if x == X1 and y0 == 0 else OUTP; lo = (min(x + sx * e, x - sx), y0, min(z + sz * OUTP, z - sz)); hi = (max(x + sx * e, x - sx), y1, max(z + sz * OUTP, z - sz)); Rn.box(lo, hi, CRM, '-y+y')
    # parapet inside, coping
    for ax, at, s, a, b in ((0, Z0 + T, 1, XA, K['hut'][0]), (0, Z1 - T, -1, XA, XB), (2, XA, 1, Z0 + T, Z1 - T), (2, XB, -1, 144., Z1 - T)): wall('Render', 'ext', ax, at, s, a, b, RF, H, bands=((999, CRMD),), pts=[(a + (b - a) * i / 6, y) for i in range(1, 6) for y in (RF, H)])
    Cc.tag = 'coping'; e, g = OUTB + .2, T + .2
    hx, i_ = K['hut'][0], T - .1; Cc.box((X0 - e, H, Z0 - e), (hx, TOP, Z0 + g), CRM, '+x', CX[1:-1:2], 0); Cc.box((hx, H, Z0 - e), (X1 + e, TOP, Z0 + i_), CRM, '-x'); Cc.box((X0 - e, H, Z1 - g), (X1 + e, TOP, Z1 + e), CRM, cuts=CX[1::2], axis=0)
    Cc.box((X0 - e, H, Z0 + g), (X0 + g, TOP, Z1 - g), CRM, '-z+z', [146., 166.], 2); Cc.box((X1 - i_, H, Z0 + i_), (X1 + e, TOP, TAIL[1]), CRM, '-z+z'); Cc.box((X1 - g, H, TAIL[1]), (X1 + e, TOP, Z1 - g), CRM, '+z', [166.], 2)
    # rain pipes, the roof over the yard door with its lamp
    S.tag = 'pipe'
    for x, z, k in ((CX[2] + 1.2, Z0, -1), (CX[7] + 1.2, Z0, -1), (CX[3] + 1.2, Z1, 1), (CX[7] + 1.2, Z1, 1)):
        zz = z + k * .84; S.cyl((x, .1, zz), (x, 27.4, zz), .24, 5, (108, 112, 110))
        for y in (5., 21.): S.box((x - .34, y, min(z, zz + k * .3)), (x + .34, y + .3, max(z, zz + k * .3)), IRON, '+z' if k < 0 else '-z')
    obox(Cc, 0, Z1, 1, pas[0] - 1.2, pas[2] + 1.2, 10.5, 10.95, 0, 2.6, CRM, 'o'); lampbox((-398.5, 11.6, Z1 + .3), (0, 0, 1))
    reveal('InWalls', 0, Z1 - T, Z1, pas, FRM, sill=False)


def lampbox(p, n, wide=1.7):
    """A closed wall lamp (it glows)."""
    n = V(n); u = n.cross(UP); a = ME('Tubes', 'lamp'); h = ME('Things', 'lamp'); p = V(p); w = u * wide / 2
    for m, g, y0, y1, d, c in ((h, 1.12, -.12, 1.02, .0, IRON), (a, 1., 0., .9, .14, (255, 236, 200))):
        q = [p - w * g + UP * y0 + n * d, p + w * g + UP * y0 + n * d, p + w * g + UP * y1 + n * d, p - w * g + UP * y1 + n * d]; e = n * (.34 if m is a else .14); f = [x + e for x in q]
        quad(m, f, n, c)
        for i, v in enumerate((-UP, u, UP, -u)): quad(m, [q[i], q[(i + 1) % 4], f[(i + 1) % 4], f[i]], v, c)


# ---- a row of cells -------------------------------------------------------------------------------------------------------------
class Row:
    def __init__(s, back): s.back = back; s.k = 1 if back else -1; s.z = ZB if back else ZF; s.n = V((0, 0, -s.k))     # n: from the cell to the hall
    def Z(s, d): return s.z + s.k * d
    def box(s, m, u0, u1, y0, y1, d0, d1, col, skip='', cuts=None):
        """skip: h = the side to the hall, w = the window's side, l / r = -X / +X, t, b."""
        z = sorted((s.Z(d0), s.Z(d1))); m.box((u0, y0, z[0]), (u1, y1, z[1]), col, ''.join(dict(h='+-'[s.back] + 'z', w='-+'[s.back] + 'z', l='-x', r='+x', t='+y', b='-y')[c] for c in skip), cuts, 0)
    def solid(s, name, u0, u1, y0, y1, d0, d1, **f): solid(name, (u0, y0, s.Z(d0)), (u1, y1, s.Z(d1)), **f)


def number_of(back, fl, i): return i + 1 if not fl and not back else 8 + i if not fl else (24 if back else 16) + i


def bardoor(r, u, f, d, h=9.):
    """A shut door of bars like the one the game hangs (its unseen back is left out)."""
    m = ME('Bars1' if f < 5 else 'Bars2', 'door'); x = 2.65; b = lambda *a: r.box(m, *a)
    for k in (-1, 1): b(min(u + k * x, u + k * (x - .3)), max(u + k * x, u + k * (x - .3)), f + .05, f + h, d - .15, d + .15, TEALD, 'wtb')
    for y0, y1 in ((.1, .5), (h - .4, h)): b(u - x + .3, u + x - .3, f + y0, f + y1, d - .13, d + .13, TEALD, 'wlr')
    b(u - x + .3, u + x - .3, f + 3.5, f + 4.9, d - .13, d + .13, mul(TEALD, 1.12), 'wlr')
    for i in range(1, 6): q = u - x + 2 * x * i / 6; b(q - .1, q + .1, f + .5, f + h - .4, d - .07, d + .1, TEALD, 'wtb')
    b(u + x - 1.15, u + x - .1, f + 3.65, f + 4.75, d - .3, d - .13, IRON, 'w'); n = r.n; z = r.Z(d - .2)
    c = mix(TEALD, RUST, .55); e = -1 if int(u) % 2 else 1
    for p in (((-2.2, 3.53), (.2, 3.53), (-.5, 3.72), (-1.6, 3.86)), ((-.4, 4.87), (.9, 4.87), (.5, 4.66))): quad(m, [(u + a * e, f + y, z) for a, y in p], n, c)          # where the paint came off


def longyi(at, n, y, k, cols=4, rows=5, w=1.9, h=4.2):
    """A checked longyi on a peg: at = its place on the wall, n = away from the wall."""
    m = ME('Cloth', 'longyi'); n = V(n); u = n.cross(UP); a, b = LONGYI[k % len(LONGYI)]; at = V(at); bulge = (.07, .3, .16, .34, .07) if cols == 4 else (.07, .32, .18, .07)
    pt = lambda i, j: at + u * w * ((i / cols - .5) * (.62 + .38 * min(1, j / rows * 1.8))) + UP * (y - h * j / rows) + n * bulge[i] * (.75 + .25 * (j % 2))
    for i in range(cols):
        for j in range(rows):
            d = (i % 2) + (j % 2); c = (b, mix(a, b, .42), a)[d]; quad(m, [pt(i, j), pt(i + 1, j), pt(i + 1, j + 1), pt(i, j + 1)], n, c)
    if cols == 4: ME('Wood', 'peg').box([min(p, q) for p, q in zip(at + UP * (y - .1) - u * w * .36, at + UP * (y + .12) + u * w * .36 + n * .4)], [max(p, q) for p, q in zip(at + UP * (y - .1) - u * w * .36, at + UP * (y + .12) + u * w * .36 + n * .4)], WDD, '-x-y' if n.x > 0 else '+x-y')


def pot(p, s=1., n=8, col=CLAY):
    """The clay water pot with its lid."""
    m = ME('Things', 'pot'); d = mul(col, .8); m.lathe(p, [(.55 * s, 0), (.96 * s, .55 * s), (.94 * s, 1.15 * s), (.52 * s, 1.68 * s), (.66 * s, 1.92 * s), (0, 2.2 * s)], n, [col, mul(col, 1.04), mul(col, 1.08), d, mul(col, 1.05)], sharp=60)


def blanket(r, u, y, d, k, w=1.7, dd=1.5, two=True):
    m = ME('Cloth', 'blanket'); c = ((58, 118, 112), (72, 96, 146), (168, 82, 62), (112, 124, 74))[k % 4]
    r.box(m, u - w / 2, u + w / 2, y, y + .32, d - dd / 2, d + dd / 2, c, 'bw')
    if two: r.box(m, u - w / 2 + .1, u + w / 2 - .06, y + .32, y + .62, d - dd / 2 + .08, d + dd / 2, mul(c, 1.12), 'bw')


def cell(back, fl, i):
    r = Row(back); f = (F1, F2)[fl]; c = (C1, C2)[fl]; b0 = CX[i]; mine = not back and not fl; no = number_of(back, fl, i); q = 2 if mine else 1; bd = band(f); D = K['depth']; dw = D                       # dw: the wall with the window
    z0, z1 = sorted((r.Z(T), r.Z(D))); zz = lambda *d: [r.Z(e) for e in d]; xl, xr = b0 + .4, b0 + 12.6; win = (b0 + 6.5 - WW / 2, WY[fl], b0 + 6.5 + WW / 2, WY[fl] + WH)
    for x, s in ((xl, 1), (xr, -1)): wall('InWalls', 'body', 2, x, s, z0, z1, f, c, bands=bd, gx=zz(3.4, 11.4) if q > 1 else (), gy=(f + 1.6, c - 2.4))
    wall('InWalls', 'body', 0, r.Z(D), -r.k, xl, xr, f, c, [win] if mine else (), bd, gx=(xl + 1.6, xr - 1.6) if q > 1 else (), gy=(f + 1.6, c - 1.8), pts=[(xl + 1.7, f + 7.4), (xr - 1.7, f + 7.4), (b0 + 6.5, c - 1.3)] if q > 1 else ())
    I = ME('InWalls', 'sill')
    if mine:
        r.box(I, win[0] - .3, win[2] + .3, win[1] - .3, win[1], D - .5, D, CRM, 'w'); wall('InWalls', 'body', 0, r.Z(T), r.k, xl, xr, f, c, [(b0 + BARS[0], f, b0 + DOOR[1], f + DH)], bd, gx=(b0 + 11.4,), gy=(f + 1.6, f + 7., c - 1.8))
    else:                                                                 # a pane with three bars: nobody gets close to it
        z = r.Z(D - .07); quad(ME('Glass', 'glass'), [(win[0], win[1], z), (win[2], win[1], z), (win[2], win[3], z), (win[0], win[3], z)], r.n, (150, 180, 190)); r.box(I, win[0] - .3, win[2] + .3, win[1] - .3, win[1], D - .4, D, CRM, 'wblr')
        z = r.Z(D - .2)
        for k in (1, 2, 3): x = win[0] + WW * k / 4; quad(ME('Bars1' if not fl else 'Bars2', 'win'), [(x - .1, win[1], z), (x + .1, win[1], z), (x + .1, win[3], z), (x - .1, win[3], z)], r.n, IRON)
    fx = [xl, b0 + 4.6, b0 + 8.6, xr] if q > 1 else [xl, b0 + 6.5, xr]; fz = sorted(zz(T, 5., 9.4, D) if q > 1 else zz(T, 6., D)); wear = lambda x, z: math.exp(-((x - b0 - 7.5) / 2.6) ** 2 - (max(0, abs(z - r.z) - 6.) / 3.) ** 2)
    tiles('InFloor', 'floor', fx, fz, f, lambda x, z, a, b: mix(mul(CELLF, 1 + .05 * ((a + b) % 2)), (206, 164, 140), .55 * wear(x, z))); ceil([xl, b0 + 3., b0 + 10., xr] if q > 1 else [xl, xr], [z0, z0 + 2.5, z1 - 2.5, z1] if q > 1 else [z0, z1], c)
    # the bunk along the window's wall: two beds, folded blankets
    W, H = ME('Wood', 'bunk'), ME('Cloth', 'ext'); a, b, d = b0 + 4.3, xr, D - 2.9; m0 = (246, 234, 206)
    for y in (1.35, 4.75):
        r.box(W, a + .06, b, f + y, f + y + .32, d, D, WDD, 'twr' if y > 2 else 'twrb'); r.box(H, a + .38, b - .38, f + y + .32, f + y + .72, d + .12, D, m0, 'bwr')
        if mine or y < 2: r.box(H, b - 1.95, b - .5, f + y + .72, f + y + 1.02, d + .35, D - .25, (250, 244, 230), 'bwr')
    for x in (a, b - .3): r.box(W, x, x + .3, f, f + 5.95, d - .1, d + .2, mul(WDD, .85), 'bwt' if x == a else 'bwrt')
    if mine: r.box(W, a, a + .26, f, f + 5.95, D - .3, D, mul(WDD, .85), 'bwrt')
    blanket(r, a + 1.45, f + 2.07, d + 1.3, no, two=mine)
    if mine: blanket(r, a + 1.55, f + 5.47, d + 1.3, no + 1, two=mine)
    # a shelf with what he owns, the longyi, the water pot
    s = 1 if no % 2 else -1; wx = xl if s > 0 else xr; y = f + 6.4; dz = 6.2; e = sorted((wx, wx + s * 1.3))
    if fl == 0:
        Th = ME('Things', 'shelf'); r.box(W, e[0], e[1], y, y + .2, dz - 1.6, dz + 1.6, WD, 'l' if s > 0 else 'r')
        for k in (-1.1, 1.1): W.prism([(wx, y - .9), (wx, y), (wx + s * 1.05, y)], 2, r.Z(dz + k) - .08, r.Z(dz + k) + .08, WDD, drop=(0, 1))
        if mine: r.box(Th, *sorted((wx + s * .15, wx + s * 1.1)), y + .2, y + .95, dz - 1.2, dz - .1, (198, 152, 98), 'b'); Th.cyl((wx + s * .65, y + .2, r.Z(dz + .8)), (wx + s * .65, y + .85, r.Z(dz + .8)), .36, 6, ((232, 232, 224), (70, 112, 160), (206, 86, 66))[no % 3], '+', r1=.4)
    if fl == 0 or no % 2: longyi((xl if s < 0 else xr, 0, r.Z(5.4 if s > 0 else 6.4)), (-s, 0, 0), f + 7.4, no, 4 if fl == 0 else 3, 4)
    if mine: pot((xr - 1.15, f, r.Z(9.2)))
    if mine:
        lampbox((b0 + 7.5, f + 10.2, r.Z(T)), (0, 0, r.k), 1.3)
        r.solid('Bunk', a, b, f, f + 2., d, D); r.solid('Bunk', a, b, f + 4.8, f + 5.4, d, D); r.solid('Pot', xr - 2., xr - .3, f, f + 2.1, 8.4, 10.)
        mark('Cell%d' % no, (b0 + 7.5, f, 135.5), (0, 0, 1)); mark('CellDoor%d' % no, (b0 + 7.5, f, 141.42))


def front(back, fl, i):
    """A cell's face to the hall."""
    r = Row(back); f = (F1, F2)[fl]; c = (C1, C2)[fl]; b0 = CX[i]; mine = not back and not fl; no = number_of(back, fl, i); u0 = BARS[0] if not fl else DOOR[0]; hole = (b0 + u0, f, b0 + DOOR[1], f + DH); g = .4 if not fl else 0.
    wall('InWalls', 'body', 0, r.z, -r.k, b0 + g, b0 + 13. - g, f, c, [hole], band(f), gx=(b0 + 11.5,) if not fl else (b0 + 2.4,), gy=(f + 1.6, f + 7., c - 1.4))
    reveal('InWalls', 0, min(r.z, r.Z(T)), max(r.z, r.Z(T)), hole, FRM, sill=False)
    quad(ME('InFloor', 'floor'), [(hole[0], f, r.z), (hole[2], f, r.z), (hole[2], f, r.Z(T)), (hole[0], f, r.Z(T))], UP, mix(CELLF, WORN, .4))
    if not fl:                                                            # the bars beside the door, the rail the door hangs on
        m = ME('Bars1', 'fix')
        for k in range(1, 5): u = b0 + BARS[0] + (BARS[1] - BARS[0]) * k / 5; r.box(m, u - .1, u + .1, f, f + DH, .5, .7, TEALD, 'tb' if mine else 'tbw')
        for y in (.15, 4.4): r.box(m, b0 + BARS[0], b0 + BARS[1] - .3, f + y, f + y + .34, .42, .78, TEALD, 'lr' if mine else 'lrw')
        r.box(m, b0 + BARS[1] - .3, b0 + BARS[1], f, f + DH, .4, .8, TEALD, 'tb' if mine else 'tbw')
        r.box(m, b0 + .62, b0 + 10.9, f + 9.05, f + 9.4, -.6, -.2, IRON, '' if mine else 'w')
        for u in (.5, 10.6): r.box(m, b0 + u, b0 + u + .44, f + 8.94, f + 9.52, -.68, -.06 if mine else 0, IRON, 't' if mine else 'wt')
    if not mine: bardoor(r, b0 + 7.5, f, -.42 if not fl else .3)
    digits(no, (b0 + 7.5, f + (10.1 if not fl else 9.9), r.Z(-.06)), (-r.k, 0, 0), 1.5, (150, 48, 40))
    # solids: the wall between two doors, bars and door
    if mine: r.solid('Bars', b0 + BARS[0], b0 + BARS[1], f, f + DH, .35, .85, glass=True)
    else: r.solid('CellShut', hole[0], hole[2], f, f + DH, -.4 if not fl else .1, .8, glass=True)


def closed(r, f, c, x0, x1, door, win=False):
    """A shut room at the end of a row: the wall with a steel door in it."""
    wall('InWalls', 'body', 0, r.z, -r.k, x0, x1, f, c, bands=band(f), gx=(x0 + 1.2, x1 - 1.2), gy=(f + 1.6, c - 1.4)); m = ME('Bars1' if f < 5 else 'Bars2', 'sdoor'); b = lambda *a: r.box(m, *a)
    for u in (door - 2.2, door + 1.9): b(u, u + .3, f, f + 8.3, -.3, 0, TEALD, 'wtb')
    b(door - 2.2, door + 2.2, f + 8.3, f + 8.6, -.3, 0, TEALD, 'w'); b(door - 1.9, door + 1.9, f + .1, f + 8.3, -.14, 0, TEAL, 'wlrtb')
    for y0, y1 in ((.6, 3.6), (4.6, 7.8)): z = r.Z(-.2); quad(m, [(door - 1.45, f + y0, z), (door + 1.45, f + y0, z), (door + 1.45, f + y1, z), (door - 1.45, f + y1, z)], r.n, None, [TEALL, TEALL, TEAL, TEAL])
    b(door + 1.2, door + 1.7, f + 3.85, f + 4.3, -.5, -.14, (196, 176, 110), 'w')
    if win:                                                               # the guards' little window: a lamp is on behind it
        a, e, y0, y1 = win; o = -.08; z = r.Z(o); quad(ME('GlassLit', 'glass'), [(a, y0, z), (e, y0, z), (e, y1, z), (a, y1, z)], r.n, LIT[0])
        b(a - .3, e + .3, y0 - .35, y0, -.7, 0, CRM, 'w'); b(a - .3, e + .3, y1, y1 + .3, -.4, 0, TEALD, 'w'); b(a - .3, a, y0, y1, -.4, 0, TEALD, 'wtb'); b(e, e + .3, y0, y1, -.4, 0, TEALD, 'wtb')
        for k in range(1, 5): u = a + (e - a) * k / 5; b(u - .08, u + .08, y0, y1, -.34, -.2, TEALD, 'wtb')


def rows():
    for back in (False, True):
        r = Row(back)
        for fl in (0, 1):
            f = (F1, F2)[fl]; c = (C1, C2)[fl]
            for i in range(8):
                if back and not fl and i == 0: continue
                cell(back, fl, i); front(back, fl, i)
            # what stands between the holes, over them, between two cells
            u0 = BARS[0] if not fl else DOOR[0]; first = 1 if back and not fl else 0
            for i in range(first, 9):
                a = CX[i] + (-13. + DOOR[1] if i > first else -.4 if i else XA - CX[0]); b = CX[i] + (u0 if i < 8 else .3)
                r.solid('Front', a + (.13 if i > first else 0), b - .13, f - .4, c, .13, T - .13)
            r.solid('FrontTop', CX[first], CX[8], f + DH + .13, c, .13, T - .13)
            for x in CX: r.solid('Part', x - .27, x + .27, f - .4, c, T - .1, K['depth'])
            if not fl:                                                    # pillars and the brackets that carry the gallery
                for i in range(9):
                    x = CX[i]; bd = band(f); y = f
                    m = ME('InWalls', 'body'); s = .45; o = .5
                    for t, col in ((bd[0][0], RED), (bd[1][0], LINE), (c, IN)): r.box(m, x - s, x + s, y, t, -o, 0, col, 'wtb'); y = t
                    p = [(c - 2., r.Z(-o)), (c, r.Z(-o)), (c, r.Z(-3.4)), (c - .7, r.Z(-3.4))]; ME('Ceiling', 'corbel').prism(p, 0, x - s, x + s, CRMD, drop=(0, 1)); r.solid('Pier', x - s + .06, x + s - .06, f, c - .1, -o + .06, -.02)
    # the shut rooms at the ends; the open corner under the second stair
    a, b = Row(False), Row(True)
    closed(a, F1, C1, XA, CX[0], -409.2); closed(a, F2, C2, XA, CX[0], -409.2); closed(b, F1, C1, XA, CX[0], -409.2); closed(b, F2, C2, XA, CX[0], -409.2)
    closed(b, F1, C1, CX[8], XB, -298., (-295.2, -290.6, F1 + 4.4, F1 + 7.8)); closed(b, F2, C2, CX[8], XB, -295.)
    for x0, x1, r, f, c in ((CX[8], XB, b, F1, C1), (CX[8], XB, b, F2, C2)): r.solid('Shut', x0 + .4, x1, f, c, .13, T - .13)


def passage():
    """From the hall to the yard: the game hangs a gate of bars in its hall end (it slides into the wall on the -X side)."""
    x0, x1 = CX[0] + .4, CX[1] - .4; h = (-403., F1, -394., 9.6); g = (-403.5, F1, -393.5, 10.); bd = band(F1); za, zb = ZB + T, Z1 - T; r = Row(True)
    wall('InWalls', 'body', 0, ZB, -1, CX[0], CX[1], F1, C1, [h], bd, gx=(-404., -393.), gy=(2., C1 - 1.5)); reveal('InWalls', 0, ZB, za, h, FRM, sill=False); wall('InWalls', 'body', 0, za, 1, x0, x1, F1, C1, [h], bd, gy=(2.,)); wall('InWalls', 'body', 0, zb, -1, x0, x1, F1, C1, [g], bd)
    for x, s in ((x0, 1), (x1, -1)): wall('InWalls', 'body', 2, x, s, za, zb, F1, C1, bands=bd, gx=(174.6, 182.4), gy=(2., C1 - 2.))
    ceil([x0, -402., -395., x1], [za, 175., 182., zb], C1); wear = lambda x, z: math.exp(-((x + 398.5) / 2.8) ** 2)
    tiles('InFloor', 'floor', [x0, -402., -398.5, -395., x1], [za, 178.5, zb], F1, lambda x, z, i, j: mix(mul(TILE, 1 + .06 * ((i + j) % 2)), WORN, .75 * wear(x, z)))
    for a, b, q in ((ZB, za, h), (zb, Z1, g)): quad(ME('InFloor', 'floor'), [(q[0], F1, a), (q[2], F1, a), (q[2], F1, b), (q[0], F1, b)], UP, mix(TILE, WORN, .6))
    quad(ME('Concrete', 'step'), [(g[0], 0, Z1), (g[2], 0, Z1), (g[2], F1, Z1), (g[0], F1, Z1)], (0, 0, 1), CEM); r.solid('PassTop', CX[0] + .4, CX[1] - .4, 9.7, C1, .13, T - .13); r.solid('Pass', CX[0], h[0] - .1, F1, C1, .13, T - .13); r.solid('Pass', h[2] + .1, CX[1], F1, C1, .13, T - .13)
    lampbox((-398.5, 10.7, za), (0, 0, 1)); mark('PrisonGate1', (-398.5, F1, 171.6), (0, 0, 1)); mark('PrisonGate2', (X1 - T / 2, F1, 156.), (1, 0, 0))
    m = ME('Wood', 'bench'); m.box((x1 - 1.6, 1.9, 174.), (x1 - .1, 2.2, 181.), WD, '+x', [177.5], 2)                                       # where you wait for the gate
    for z in (174.6, 180.): m.box((x1 - 1.5, F1, z), (x1 - .2, 1.9, z + .4), WDD, '-y+y+x')
    solid('Bench', (x1 - 1.6, 0, 174.), (x1, 2.2, 181.)); longyi((x0, 0, 180.5), (1, 0, 0), 8., 4)


# ---- the hall --------------------------------------------------------------------------------------------------------------------
PATHS = [((-409, 148.6), (-303, 148.6)), ((-409, 163.4), (-303, 163.4)), ((-398.5, 171), (-398.5, 156)), ((-398.5, 156), (-331, 156)), ((-331, 161.5), (-289, 156)), ((-345, 156), (-331, 156))]


def worn(x, z, w=2.7):
    k = 0
    for (a, b), (c, d) in PATHS:
        l = (c - a) ** 2 + (d - b) ** 2; t = min(1, max(0, ((x - a) * (c - a) + (z - b) * (d - b)) / l)); k = max(k, math.exp(-((x - a - t * (c - a)) ** 2 + (z - b - t * (d - b)) ** 2) / w ** 2))
    return k


def hall():
    n = 14; xs = [XA + (XB - XA) * i / n for i in range(n + 1)]; zs = [ZF, 146., 146.9, 151.45, 156., 160.55, 165.1, 166., ZB]
    tiles('InFloor', 'floor', xs, zs, F1, lambda x, z, i, j: mix(mul(STRIP if j in (1, 6) else TILE, 1 + .04 * math.sin(i * 7.3 + j * 3.1)), WORN if j not in (1, 6) else (206, 160, 130), (.8 if j not in (1, 6) else .35) * worn(x, z)))
    G = ME('Lines', 'grout'); gc = (142, 54, 44); y = F1 + .06; w = .05                                                                     # the joints between the tiles
    for i in range(1, 4 * n): x = XA + (XB - XA) * i / 4 / n; quad(G, [(x - w, y, ZF), (x + w, y, ZF), (x + w, y, ZB), (x - w, y, ZB)], UP, gc)
    for z in [143.5] + [146.9 + 18.2 * k / 8 for k in range(1, 8)] + [168.5]:
        for a, b in ((XA, -351.), (-351., XB)): quad(G, [(a, y + .055, z - w), (b, y + .055, z - w), (b, y + .055, z + w), (a, y + .055, z + w)], UP, gc)
    # galleries, bridge, landing: floor, underside, edge
    gt = lambda x, z, i, j: mul(mix(mul(TILE, 1 + .07 * ((i + j) % 2)), WORN, .7 * math.exp(-min(abs(z - 143.4), abs(z - 168.6), abs(x + 307.5) + (0 if 146 < z < 166 else 9)) ** 2 / 4)), 1.)
    x2 = [x for x in xs if x < -316.] + [-314., -307.5, EZ]
    for zz in ((ZF, 143.5, 146.), (166., 168.5, ZB)): tiles('InFloor', 'floor', x2, zz, F2, gt)
    tiles('InFloor', 'floor', [-314., -307.5, EZ], [146., 150., 154., 158.5, 162.5, 166.], F2, gt); tiles('InFloor', 'floor', [EZ, -295., XB], [150., 154., 158.5, 162.5, 166., ZB], F2, gt)
    ceil([XA] + CX + [XB], [ZF, 142.6, 146.], C1); ceil([XA] + CX + [XB], [166., 169.4, ZB], C1); ceil([-314., CX[8], XB], [146., 153., 159., 166.], C1)
    E = ME('Ceiling', 'edge')
    for z, s in ((146., 1), (166., -1)):
        for a, b in zip(CX[:-2], CX[1:-1]): quad(E, [(a, C1, z), (b, C1, z), (b, F2, z), (a, F2, z)], (0, 0, s), CRMD)
        quad(E, [(XA, C1, z), (CX[0], C1, z), (CX[0], F2, z), (XA, F2, z)], (0, 0, s), CRMD)
    for a, b in ((146., 153.5), (153.5, 158.5), (158.5, 166.)): quad(E, [(-314., C1, a), (-314., C1, b), (-314., F2, b), (-314., F2, a)], (-1, 0, 0), CRMD)
    # end walls
    W = [156. + k * 7.2 for k in (-1, 0, 1)]
    wall('InWalls', 'body', 2, XA, 1, ZF, ZB, F1, C2, bands=band(F1), gx=(142.4, 146.4, 151., 156., 161., 165.6, 169.6), gy=(2., 10.6, 15.6, C2 - 1.6))
    for c in W: vent(2, XA, 1, c, 19.4, 5., 3.2, None)
    door = K['canteen_door']; d = (door['z'][0], F1, door['z'][1], door['h']); wall('InWalls', 'body', 2, XB, -1, ZF, ZB, F1, C1, [d], band(F1), gx=(143., 149., 163., 169.), gy=(2., C1 - 1.6)); reveal('InWalls', 2, XB, X1, d, FRM, sill=False)
    quad(ME('InFloor', 'floor'), [(XB, F1, d[0]), (X1, F1, d[0]), (X1, F1, d[2]), (XB, F1, d[2])], UP, mix(TILE, WORN, .7))
    wall('InWalls', 'body', 2, XB, -1, Z0 + T, ZB, F2, C2, bands=((999, IN),), gx=(131., 141., 150., 158., 169.), gy=(F2 + 2., C2 - 1.6)); vent(2, XB, -1, 156., 19.4, 6., 3.2, None); vent(2, XB, -1, 164.4, 19.4, 6., 3.2, None)
    # the ceiling: beams, skylights, lamps
    hs = [(c - 4.5, SKZ[0], c + 4.5, SKZ[1]) for c in SKY] + [(EZ, ZF - 1, XB + 1, 143.6)]
    xs = sorted([XA, -398.5, -372.5, -346.5, -321., -311., EZ, XB] + [c + k for c in SKY for k in (-4.5, 4.5)]); ceil(xs, [ZF, 143.6, SKZ[0], 156., SKZ[1], 168., ZB], C2, CEIL, hs); B = ME('Ceiling', 'beam')
    for x in CX: B.box((x - .5, C2 - 1.1, ZF), (x + .5, C2, ZB), CEIL, '+y-z+z', [146., 166.], 2)
    k = 0
    for x in (-398.5, -372.5, -346.5, -320.5):
        for z in (149.4, 162.6): lamp(x, z)
    for x in (-392., -359.5, -327.):
        for z in (143.4, 168.6): lampdown(x, C1, z)
    lampdown(-301., C1, 156.); lampdown(-295., C1, 134.)
    # railings: the galleries, the bridge
    R_ = ME('Bars2', 'rail')
    for z in (146.1, 165.9): rail(R_, (XA + .2, F2, z), (-314., F2, z), 15, last=True)
    rail(R_, (-313.9, F2, 146.1), (-313.9, F2, 153.3), 1, first=False); rail(R_, (-313.9, F2, 158.7), (-313.9, F2, 165.9), 1, last=False)
    for a, b in ((146.1, 153.4), (158.6, 165.9)): solid('Rail', (-314.05, F2, a), (-313.75, F2 + 3.4, b), clear=True)
    for z in (146.1, 165.9): solid('Rail', (XA, F2, z - .15), (-313.8, F2 + 3.4, z + .15), clear=True)
    for x, z, s, k in ((-380.4, 146.1, 1, 1), (-366., 165.9, -1, 0)):                                                   # washing over the railing
        m = ME('Cloth', 'longyi'); a, b = LONGYI[k]
        for i in range(4):
            for j in range(4):
                u0, u1 = x + i * .62, x + (i + 1) * .62; y = F2 + 3.5; c = (b, mix(a, b, .42), a)[i % 2 + j % 2]; o = lambda q: .26 + .06 * (q % 2); quad(m, [(u0, y - j * .8, z + s * o(i)), (u1, y - j * .8, z + s * o(i + 1)), (u1, y - j * .8 - .8, z + s * o(i + 1)), (u0, y - j * .8 - .8, z + s * o(i))], (0, 0, s), c)
            quad(m, [(x + i * .62, F2 + 3.5, z + s * .26), (x + (i + 1) * .62, F2 + 3.5, z + s * .26), (x + (i + 1) * .62, F2 + 3.5, z - s * .26), (x + i * .62, F2 + 3.5, z - s * .26)], UP, mix(a, b, .42 * (i % 2)))
        for j in range(2): quad(m, [(x, F2 + 3.5 - j * .9, z - s * .26), (x + 2.48, F2 + 3.5 - j * .9, z - s * .26), (x + 2.48, F2 + 2.6 - j * .9, z - s * .26), (x, F2 + 2.6 - j * .9, z - s * .26)], (0, 0, -s), mix(a, b, .5 * j))


TUBE = [0]
def tube(p): TUBE[0] += 1; mark('Tube%d' % TUBE[0], p)


def lamp(x, z):
    """The green enamel lamps on long rods."""
    y = 20.6; m = ME('Things', 'lamp'); g = (62, 96, 82); m.cyl((x, y + 1.5, z), (x, C2, z), .07, 3, IRON)
    m.lathe((x, y, z), [(1.4, 0), (.5, .85), (.24, 1.6)], 8, [g, mul(g, .9)]); m.lathe((x, y, z), [(.4, .8), (1.4, 0)], 8, (244, 236, 212))
    ME('Tubes', 'bulb').lathe((x, y, z), [(0, -.12), (.42, .14), (.36, .7)], 6, (255, 236, 200)); tube((x, y - .8, z))


def lampdown(x, y, z):
    h, a = ME('Things', 'lamp'), ME('Tubes', 'bulb'); h.box((x - 1.1, y - .2, z - .5), (x + 1.1, y, z + .5), IRON, '+y'); a.box((x - .9, y - .48, z - .34), (x + .9, y - .2, z + .34), (255, 236, 200), '+y'); tube((x, y - 1.2, z))


def stair():
    """The middle stair: closed underneath, teal sides."""
    x0, x1, z0, z1 = K['stair']; n = 17; t, r = (x1 - x0) / n, (F2 - F1) / n; S, W, B = ME('InFloor', 'step'), ME('InWalls', 'step'), ME('Bars1', 'stair')
    for k in range(n):
        x, y = x0 + k * t, F1 + k * r; c = [mix(TILE, WORN, .85), mix(TILE, WORN, .85), mix(TILE, WORN, .25), mix(TILE, WORN, .25)]
        quad(W, [(x, y, z0), (x, y, z1), (x, y + r, z1), (x, y + r, z0)], (-1, 0, 0), None, [mul(TEAL, .85)] * 2 + [TEALL] * 2); quad(S, [(x, y + r, z0), (x, y + r, z1), (x + t, y + r, z1), (x + t, y + r, z0)], UP, None, c)
    for z, s in ((z0, -1), (z1, 1)):
        wall('InWalls', 'body', 0, z, s, x0, x1, F1, F2, bands=band(F1), outline=[(x0, F1), (x1, F1), (x1, F2)], pts=[(x1, C1)])
        B.prism([(x0 - .3, F1), (x0 + .5, F1 - 0.), (x1, F2 - .75), (x1, F2 + .3), (x0 - .3, F1 + 1.05)], 2, min(z, z + s * .3), max(z, z + s * .3), TEAL)
        rail(B, (x0 - .1, F1 + .1, z + s * .15), (x1 + .1, F2 + .05, z + s * .15), 3, drop=0., last=False, w=.095)
        for i in range(4): a = x0 + 4 * i; h = F1 + (i + 1) * 4 * r / t; solid('Rail', (a, h - 3.4 * 1.1, z + s * .02), (a + 4, h + 3.2, z + s * .3), clear=True)
    solid('Stair', (x0, F1, z0), (x1, F2, z1), ramp=True, rise='+x'); solid('StairLow', (x0 + 9, F1, z0 + .1), (x1 - .1, 7.4, z1 - .1)); wall('InWalls', 'body', 2, x1, 1, z0, z1, F1, C1, bands=band(F1), gx=(156.,), gy=(C1 - 2.,))
    # under it a cupboard door
    r = lambda *a: B.box(*a); B.box((-321., F1, z0 - .16), (-317.4, 7., z0), TEALD, '+z-y'); B.box((-320.6, F1 + .5, z0 - .26), (-317.8, 6.6, z0 - .16), TEAL, '+z'); B.box((-318.4, 3.6, z0 - .46), (-318., 4., z0 - .26), (196, 176, 110), '+z')


def stair2():
    """From the bridge up into the roof hut."""
    z1, z0 = K['stair2'][3], K['stair2'][2]; n = 18; t, r = (z1 - z0) / n, (RF - F2) / n; S, W, B = ME('InFloor', 'step'), ME('InWalls', 'step'), ME('Bars2', 'stair')
    for k in range(n):
        z, y = z1 - k * t, F2 + k * r; c = [mix(TILE, WORN, .85), mix(TILE, WORN, .85), mix(TILE, WORN, .25), mix(TILE, WORN, .25)]
        quad(W, [(EZ, y, z), (XB, y, z), (XB, y + r, z), (EZ, y + r, z)], (0, 0, 1), None, [mul(TEAL, .85)] * 2 + [TEALL] * 2); quad(S, [(EZ, y + r, z), (XB, y + r, z), (XB, y + r, z - t), (EZ, y + r, z - t)], UP, None, c)
    yl = lambda z: F2 + (z1 - z) * (RF - F2) / (z1 - z0)
    wall('InWalls', 'body', 2, EZ, -1, ZF, z1, F2, yl(ZF), bands=((F2 + 3.8, RED), (F2 + 4.1, LINE), (999, IN)), outline=[(z1, F2), (ZF, F2), (ZF, yl(ZF))])
    B.prism([(F2, z1 + .3), (F2, z1 - .5), (yl(ZF) - .75, ZF), (yl(ZF) + .3, ZF), (F2 + 1.05, z1 + .3)], 0, EZ - .3, EZ, TEAL)
    rail(B, (EZ - .15, F2 + .1, z1 + .1), (EZ - .15, yl(ZF) + .05, ZF), 2, drop=0., last=False, w=.095)
    a, b = V((XB - .3, F2 + 3.2, z1 - .4)), V((XB - .3, RF + 3.2, z0)); bar(B, a, b, .14, TEALL)                                              # the hand rail along the outer wall
    for f in (.06, .5, .94): p = a.lerp(b, f); B.box((p.x, p.y - .5, p.z - .08), (XB, p.y - .3, p.z + .08), IRON, '+x')
    solid('Stair2', (EZ, F2, z0), (XB, RF, z1), ramp=True, rise='-z')
    for a, b, h in ((145.5, z1, F2 + 7.4), (ZF, 145.5, F2 + 11.4)): solid('Rail', (EZ - .3, F2, a), (EZ, h, b), clear=True)


# ---- the roof -----------------------------------------------------------------------------------------------------------------------
HT = 38.2; TAIL = (140., 144., 36.4, 30.)                                # the hut's ceiling; its sloping tail over the stair: z from, to, y outside there


def hut():
    """The stair's house on the roof. Behind it a sloping tail, or the stair would have no room for a head (headroom is 7 at least)."""
    x0, z0 = K['hut'][0], Z0 + .3; x1 = X1 - .3; z1, z2, ya, yb = TAIL; dz = K['hut_door']['z']; H = TOP; Rn, S = ME('Render', 'rib'), ME('Steel', 'hut'); C = ((999, CRM),)
    dr = (dz[0], RF, dz[1], RF + DH)
    wall('Render', 'ext', 0, z0, -1, x0, x1, H - .2, HT + .5, stains=[(x0 + 2, HT + .5, 3., .5, .66), (x1 - 3.4, HT + .5, 3.6, .5, .7)]); window(0, z0, -1, -294.6, 32.6, 3.8, 2.4, 0, n=4)
    wall('Render', 'ext', 2, x1, 1, z0, z1, H - .2, HT + .5, stains=[(131., HT + .5, 3.4, .5, .68)]); wall('Render', 'ext', 2, x1, 1, z1, z2, H - .2, ya, outline=[(z1, H - .2), (z2 - .37, H - .2), (z1, ya)])
    wall('Render', 'ext', 2, x0, -1, Z0 + T, z1, RF, HT + .5, [dr], gx=(128.6, 138.6), gy=(RF + 2., HT - 1.), stains=[(138.8, HT + .5, 3.2, .4, .7)]); wall('Render', 'ext', 2, x0, -1, z1, z2, RF, ya, outline=[(z1, RF), (z2, RF), (z2, yb), (z1, ya)])
    wall('Render', 'ext', 2, x0, -1, z0, Z0 + T, H - .2, HT + .5); wall('Render', 'ext', 0, z2, 1, x0, x1 - .9, RF, yb); wall('Render', 'ext', 0, z1, 1, x0, x1, ya - .6, HT + .5)
    reveal('Render', 2, x0, EZ, dr, CRMD, sill=False); quad(ME('Concrete', 'roof'), [(x0, RF, dz[0]), (EZ, RF, dz[0]), (EZ, RF, 134.), (x0, RF, 134.)], UP, CEM); quad(ME('Concrete', 'roof'), [(x0, RF, 134.), (EZ, RF, 134.), (EZ, RF, dz[1]), (x0, RF, dz[1])], UP, CEM)
    # flat roof with a lip, the sloping one over the tail
    ME('Roof', 'hut').box((x0 - .6, HT + .5, z0 - .5), (x1 + .4, HT + .95, z1 + .6), TEAL, '', [131., 136.], 2); Q = ME('Roof', 'hut'); u = V((0, z2 - z1, ya - yb)); n = V((0, z2 - z1, ya - yb)).normalized()
    p = [V((x, y, z)) for x, y, z in ((x0 - .4, ya + .05, z1), (x1 + .3, ya + .05, z1), (x1 + .3, yb - .75, z2 + .45), (x0 - .4, yb - .75, z2 + .45))]; q = [e + n * .3 for e in p]
    for a, b, nn in ((q[0:4], None, n), ([p[3], p[2], q[2], q[3]], None, (0, -.3, 1)), ([p[0], p[3], q[3], q[0]], None, (-1, 0, 0)), ([p[1], p[2], q[2], q[1]], None, (1, 0, 0))): quad(Q, a, nn, TEAL)
    quad(Q, p, -n, mul(TEAL, .7))
    for f in (.2, .4, .6, .8): strip(Q, q[0].lerp(q[1], f), q[3].lerp(q[2], f), n, .22, .16, TEALL)
    # the two leaves of its door stand open against the wall
    for a, b in ((dz[0] - 2.5, dz[0] - .1), (dz[1] + .1, dz[1] + 2.5)): S.box((x0 - .34, RF + .15, a), (x0 - .12, RF + 8.9, b), TEAL, '-y+x'); S.box((x0 - .42, RF + .8, a + .4), (x0 - .34, RF + 4., b - .4), TEALL, '+x'); S.box((x0 - .42, RF + 5., a + .4), (x0 - .34, RF + 8.2, b - .4), TEALL, '+x')
    lampbox((x0, RF + 9.35, 133.5), (-1, 0, 0), 1.4); mark('HutDoor', (x0, RF, 133.5), (-1, 0, 0)); tube((-295., RF + 7., 131.))
    # inside
    sl = lambda z: ya - .2 - (z - z1 + .4) * (ya - yb) / (z2 - z1); zi, ze = z1 - .4, z2 - .4; bd = ((999, IN),)
    wall('InWalls', 'body', 2, EZ, 1, Z0 + T, ZF, F2, C2, bands=bd, gx=(134.,), gy=(24.,)); wall('InWalls', 'body', 2, EZ, 1, Z0 + T, zi, C2, HT, [dr], bd, pts=[(128.6, 33.)]); wall('InWalls', 'body', 2, EZ, 1, zi, ze, C2, sl(zi), bands=bd, outline=[(zi, C2), (ze, C2), (ze, sl(ze)), (zi, sl(zi))])
    wall('InWalls', 'body', 2, XB, -1, Z0 + T, zi, C2, HT, bands=bd, pts=[(133., 33.)]); wall('InWalls', 'body', 2, XB, -1, zi, ze, C2, sl(zi), bands=bd, outline=[(zi, C2), (ze, C2), (ze, sl(ze)), (zi, sl(zi))])
    wall('InWalls', 'body', 0, Z0 + T, 1, EZ, XB, RF, HT, bands=bd, pts=[(-295., 33.)]); quad(ME('InWalls', 'body'), [(EZ, C2, ze), (XB, C2, ze), (XB, sl(ze), ze), (EZ, sl(ze), ze)], (0, 0, -1), IN)
    quad(ME('InWalls', 'body'), [(EZ, sl(zi), zi), (XB, sl(zi), zi), (XB, HT, zi), (EZ, HT, zi)], (0, 0, -1), IN); quad(ME('Ceiling', 'ceil'), [(EZ, sl(zi), zi), (XB, sl(zi), zi), (XB, sl(ze), ze), (EZ, sl(ze), ze)], (0, -1, -.6), CEIL)
    ceil([EZ, -295., XB], [Z0 + T, 133., zi], HT); tiles('InFloor', 'floor', [EZ, -295., XB], [Z0 + T, 130.6, 134.], RF, lambda x, z, i, j: mix(mul(TILE, 1 + .07 * ((i + j) % 2)), WORN, .6)); lampdown(-295., HT, 131.)
    # solids
    solid('Hut', (x0 + .06, RF, Z0 + .4), (EZ - .06, HT + .3, dz[0] - .1)); solid('Hut', (x0 + .06, RF, dz[1] + .1), (EZ - .06, HT + .3, z1 - .1)); solid('Hut', (x0 + .06, RF + DH + .1, dz[0]), (EZ - .06, HT + .3, dz[1])); solid('Hut', (x0 + .06, TOP, z0 + .1), (x1 - .06, HT + .3, Z0 + T - .1)); solid('Hut', (XB + .1, TOP, z0 + .1), (x1 - .1, HT + .3, z1 - .1))
    solid('HutTop', (x0 - .5, HT + .1, z0 - .4), (x1 + .3, HT + .9, z1 + .5)); solid('HutLand', (EZ, C2, Z0 + T), (XB, RF, z0 + 7.7))
    solid('HutTail', (x0 + .06, RF, z1), (EZ - .06, 32.9, z1 + 2)); solid('HutTail', (x0 + .06, RF, z1 + 2), (EZ - .06, 29.8, z2)); solid('HutTail', (XB + .1, TOP - .5, z1), (x1 - .1, 32.9, z1 + 2)); solid('HutTail', (x0, RF, z2 - .34), (x1, yb - .1, z2 - .06), thing=True)
    for i in range(4): z = z1 + i; y = ya - (i + 1) * 1.6; solid('HutTail', (x0, y + .35, z), (x1, y + 1.7, z + 1), thing=True)


def skylights():
    G, F, C = ME('GlassLit', 'glass'), ME('Roof', 'sky'), ME('Concrete', 'curb'); I = ME('Ceiling', 'well'); IB = ME('Bars2', 'sky'); z0, z1 = SKZ
    for c in SKY:
        a, b, e0, e1 = c - 4.9, c + 4.9, z0 - .4, z1 + .4; h, y = 29.35, 31.5
        C.box((a, RF, e0), (b, h, e1), CEM, '-y+y')
        for s in (-1, 1):
            x = c + s * 4.9; n = V((s * (y - h), 4.9, 0)).normalized(); P0 = lambda z, f: V((x + (c - x) * f, h + (y - h) * f, z)); N = 4
            for i in range(N): p, q = e0 + (e1 - e0) * i / N, e0 + (e1 - e0) * (i + 1) / N; quad(G, [P0(p, 0), P0(q, 0), P0(q, 1), P0(p, 1)], n, LIT[(i + (s > 0)) % 2])
            for i in range(N + 1): z = e0 + (e1 - e0) * i / N + (.12 if i == 0 else -.12 if i == N else 0); strip(F, P0(z, 0), P0(z, .965), n, .24, .14, TEAL)
            strip(F, P0(e0 - .1, .035), P0(e1 + .1, .035), n, .4, .22, TEAL, True)
            nn = -n; xi = c + s * 4.5; Q = lambda z, f: V((xi + (c - xi) * f, 29. + 2.05 * f, z)); quad(G, [Q(z0, 0), Q(z1, 0), Q(z1, 1), Q(z0, 1)], nn, SKYB)
            for i in range(1, 4): z = z0 + (z1 - z0) * i / 4; strip(IB, Q(z, 0), Q(z, .965), nn, .3, .2, TEAL)
        strip(F, (c, y - .04, e0 - .1), (c, y - .04, e1 + .1), UP, .44, .26, TEALL, True); strip(IB, (c, 31., z0), (c, 31., z1), -UP, .3, .2, TEAL)
        for z, s, zi in ((e0, -1, z0), (e1, 1, z1)): quad(G, [(a, h, z), (b, h, z), (c, y, z)], (0, 0, s), LIT[1]); quad(G, [(c - 4.5, 29., zi), (c + 4.5, 29., zi), (c, 31.05, zi)], (0, 0, -s), mul(SKYB, .85)); quad(I, [(c - 4.5, C2, zi), (c + 4.5, C2, zi), (c + 4.5, 29., zi), (c - 4.5, 29., zi)], (0, 0, -s), CEIL)
        for s in (-1, 1): x = c + s * 4.5; quad(I, [(x, C2, z0), (x, C2, z1), (x, 29., z1), (x, 29., z0)], (-s, 0, 0), CEIL)
        solid('Skylight', (a + .05, RF, e0 + .05), (b - .05, 29.4, e1 - .05), glass=True); solid('Skylight', (c - 2.8, 29.4, e0 + .05), (c + 2.8, 30.5, e1 - .05), glass=True)


def roof():
    e = [x for c in SKY for x in (c - 4.9, c + 4.9)]; xs = sorted([XA, -405., -397.6, -372.5, -346.5, -319.8, -310.4, K['hut'][0], XB] + e); zs = [Z0 + T, 135.6, 144., SKZ[0] - .4, 156., SKZ[1] + .4, 175., Z1 - T]; rr = random.Random(3); tone = {}
    hs = [(c - 4.9, SKZ[0] - .4, c + 4.9, SKZ[1] + .4) for c in SKY] + [(K['hut'][0], 120., X1, 144.)]
    def col(x, z, i, j): return mul(CEM, tone.setdefault((i, j), rr.uniform(.955, 1.03)) * (1 + .09 * math.exp(-((z - 133 - (-301 - x) * .2) / 5) ** 2)))
    tiles('Concrete', 'roof', xs, zs, RF, col, hs); skylights(); hut()
    # water tanks on their stand
    S, Tk = ME('Steel', 'tank'), ME('Tanks', 'tank'); y = RF + 2.4; x0 = -372.; zt = 179.; sil = (190, 196, 198); Rs = (128, 74, 56)
    for x in (x0 - 3.4, x0, x0 + 3.4):
        for z in (zt - 2.6, zt + 2.6): S.box((x - .2, RF, z - .2), (x + .2, y, z + .2), Rs, '-y+y')
    for z in (zt - 2.6, zt + 2.6): S.box((x0 - 6.4, y, z - .25), (x0 + 6.4, y + .4, z + .25), Rs, '', None)
    for k in (-1, 1): strip(S, (x0 + k * 3.4, RF + .3, zt - 2.85), (x0 + k * .2, y - .2, zt - 2.85), (0, 0, -1), .22, .12, Rs)
    for k in (-1, 1):
        r = 2.75; Tk.lathe((x0 + k * 3.1, y + .4, zt), [(r, 0), (r, 1.7), (r + .14, 1.85), (r, 2.), (r, 3.7), (r + .14, 3.85), (r, 4.), (r, 5.4), (.7, 6.3), (0, 6.4)], 10, [sil, mul(sil, 1.1), mul(sil, .84), sil, mul(sil, 1.1), mul(sil, .84), sil, mul(sil, 1.06), mul(sil, .8)])
    S.tag = 'pipe'; bar(S, (x0 + 6., RF + .35, zt), (x0 + 6., RF + 2.9, zt), .16, Rs, 5); S.cyl((x0 + 6., RF + .35, zt), (-318., RF + .35, zt), .16, 5, Rs); S.cyl((-318., RF + .35, zt), (-318., RF + .35, Z1 - T), .16, 5, Rs)
    solid('Tank', (x0 - 5.8, RF, zt - 2.7), (x0 + 5.8, RF + 8.4, zt + 2.7), thing=True)
    # vents: round, with a hat
    for x, z in ((-346.5, 134.), (-398., 139.), (-312., 172.)):
        S.tag = 'vent'; S.cyl((x, RF, z), (x, RF + 1.7, z), .62, 7, (168, 170, 164)); S.lathe((x, RF + 1.6, z), [(.5, .05), (1.1, 0), (.3, .7), (0, .75)], 7, [IRON, (184, 186, 180), (184, 186, 180)]); solid('Vent', (x - .7, RF, z - .7), (x + .7, RF + 2.2, z + .7))
    pole()


def pole():
    """The timber post the power cable leaves from: arm, slanting foot, concrete block, two stay wires."""
    ax, ay, az = PL.CABLE['frm']; x = ax + 1.7; W, C, S = ME('Wood', 'pole'), ME('Concrete', 'pole'), ME('Steel', 'pole'); c = (134, 88, 58); z = az; t = ay + 2.2
    C.box((x - 1.3, RF, z - 1.3), (x + 1.3, RF + 1.2, z + 1.3), CEM, '-y'); W.box((x - .5, RF + 1.2, z - .5), (x + .5, t, z + .5), c, '-y', [34.], 1); W.box((ax - 1.3, ay + .5, z - .4), (x + 1.5, ay + 1.4, z + .4), mul(c, 1.12))
    W.prism([(ax + .1, ay + .5), (ax + .9, ay + .5), (x - .5, ay - 1.7), (x - .5, ay - 2.6)], 2, z - .22, z + .22, mul(c, .9)); W.prism([(RF, z + 3.9), (RF, z + 3.1), (RF + 6.6, z + .5), (RF + 7.6, z + .5)], 0, x - .3, x + .3, mul(c, .9))
    S.box((ax - .22, ay - .1, z - .3), (ax + .22, ay + .5, z + .3), IRON, '+y'); S.cyl((ax, ay, z - .42), (ax, ay, z + .42), .5, 8, (92, 98, 102), '-+')
    for a in (-1, 1):
        for b in (-1, 1): S.box((x + a * .9 - .15, RF + 1.2, z + b * .9 - .15), (x + a * .9 + .15, RF + 1.45, z + b * .9 + .15), IRON, '-y')
        w = ME('Wire', 'stay'); q = (-399.4, RF + .2, z + a * 4.6); w.cyl((x, t - .5, z), q, .06, 3, (70, 72, 74)); C.box((q[0] - .5, RF, q[2] - .5), (q[0] + .5, RF + .35, q[2] + .5), CEM, '-y')
    solid('Pole', (x - .5, RF, z - .5), (x + .5, t, z + .5), thing=True); solid('PoleFoot', (x - 1.3, RF, z - 1.3), (x + 1.3, RF + 1.2, z + 1.3)); mark('CableTop', (ax, ay, az), (-1, 0, 0))


# ---- things in the hall ------------------------------------------------------------------------------------------------------------
def things():
    W, Th = ME('Wood', 'hall'), ME('Things', 'hall')
    for x, z, k in ((-370., 159.6, 0), (-347., 158.6, 1)):                  # two tables with benches
        W.box((x - 4., 2.9, z - 1.3), (x + 4., 3.2, z + 1.3), WOODL, '', [x], 0)
        for s in (-1, 1):
            [W.box((x + s * 3.3 - .2, F1, z + e * .95 - .2), (x + s * 3.3 + .2, 2.9, z + e * .95 + .2), WDD, '-y+y') for e in (-1, 1)]; W.box((x + s * 3.3 - .12, .95, z - .75), (x + s * 3.3 + .12, 1.25, z + .75), WDD, '-z+z'); W.box((x - 3.8, 1.75, z + s * 2.7 - .55), (x + 3.8, 2., z + s * 2.7 + .55), WD, '', None)
            for e in (-1, 1): W.box((x + e * 3. - .18, F1, z + s * 2.7 - .45), (x + e * 3. + .18, 1.75, z + s * 2.7 + .45), WDD, '-y+y')
        solid('Table', (x - 4., 0, z - 1.3), (x + 4., 3.2, z + 1.3), thing=True)
        for s in (-1, 1): solid('Bench', (x - 3.8, 0, z + s * 2.7 - .55), (x + 3.8, 2., z + s * 2.7 + .55))
        for a, b in (((-1.2, .3), (1.5, -.4)) if k else ((2.4, .4), (2.9, -.3))): Th.cyl((x + a, 3.2, z + b), (x + a, 3.75, z + b), .28, 6, ((232, 232, 224), (70, 112, 160))[a > 0], '+', r1=.32)
    x, z = -371.6, 159.4; q = Th.box((x - .9, 3.2, z - .9), (x + .9, 3.32, z + .9), (232, 206, 150), '-y')                                    # a game of draughts with bottle tops, the cane ball
    for i in range(3):
        for j in range(3): a, b = x - .6 + i * .44 + (j % 2) * .22, z - .5 + j * .44; quad(Th, [(a - .1, 3.38, b - .1), (a - .1, 3.38, b + .1), (a + .1, 3.38, b + .1), (a + .1, 3.38, b - .1)], UP, ((176, 58, 46), (46, 96, 104))[j > 1])
    Th.lathe((-346., 3.2, 158.4), [(0, 0), (.36, .1), (.5, .5), (.36, .9), (0, 1.)], 8, [(204, 156, 86), (178, 128, 64), (204, 156, 86), (178, 128, 64)])
    # the water stand on the end wall: two clay pots, a tin mug, a small roof (every street has one)
    x = XA; z = 151.; W.box((x + .1, 2., z - 2.4), (x + 2.2, 2.25, z + 2.4), WD, '-x', [z], 2)
    for a in (-2.1, 2.1): W.box((x + 1.8, F1, z + a - .15), (x + 2.1, 7., z + a + .15), WDD, '-y+y'); W.box((x + .1, F1, z + a - .15), (x + .3, 7.6, z + a + .15), WDD, '-y+y-x')
    p = [(x + .02, 7.9), (x + 2.8, 6.8), (x + 2.8, 7.05), (x + .02, 8.15)]; ME('Bars1', 'eave').prism([(a, b) for a, b in p], 2, z - 2.8, z + 2.8, TEAL, drop=(3,))
    for a in (-1.1, 1.1): pot((x + 1.15, 2.25, z + a), .92, 8, CLAY if a < 0 else CLAYD)
    Th.cyl((x + 1.9, 2.25, z), (x + 1.9, 2.8, z), .24, 6, (214, 218, 218), '+', r1=.28); solid('Water', (x, 0, z - 2.4), (x + 2.2, 4.4, z + 2.4), thing=True)
    # the board with pictures, the clock, a bench, two plants
    z = 161.; W.box((x, 5., z - 3.4), (x + .14, 9.2, z + 3.4), WDD, '-x', [z], 2); quad(Th, [(x + .2, 5.25, z - 3.15), (x + .2, 5.25, z + 3.15), (x + .2, 8.95, z + 3.15), (x + .2, 8.95, z - 3.15)], (1, 0, 0), (198, 154, 104)); rr = random.Random(8)
    for i, c in enumerate(((240, 236, 222), (126, 172, 196), (238, 214, 132), (150, 186, 128), (236, 178, 158), (240, 236, 222), (190, 170, 206))):
        a, b = z - 2.85 + (i % 4) * 1.5, 7.3 - (i // 4) * 1.75 + rr.uniform(-.1, .1); quad(Th, [(x + .26, b, a), (x + .26, b, a + 1.15), (x + .26, b + 1.35, a + 1.15), (x + .26, b + 1.35, a)], (1, 0, 0), c)
        if c[2] < 215: quad(Th, [(x + .32, b + .15, a + .15), (x + .32, b + .15, a + 1.), (x + .32, b + .65, a + .7), (x + .32, b + .5, a + .15)], (1, 0, 0), mul(c, .62))
    Th.lathe((x + .02, 12.4, 156.), [(1.3, 0), (1.3, .2), (1.1, .24), (0, .2)], 10, [IRON, IRON, (244, 240, 228)], axis=(1, 0, 0))
    for (a, b), (c, d), w in (((0, -.1), (.42, .55), .08), ((0, -.1), (-.1, .9), .055)):
        e = V((0, b, a)); g = V((0, d, c)); s = V((1, 0, 0)).cross((g - e).normalized()) * w; o = V((x + .3 + (.06 if w < .06 else 0), 12.4, 156.)); quad(Th, [o + e - s, o + e + s, o + g + s, o + g - s], (1, 0, 0), IRON)
    W.box((x + .3, 1.75, 158.), (x + 1.9, 2., 164.4), WD, '', [161.], 2)
    for a in (158.6, 163.4): W.box((x + .5, F1, a), (x + 1.7, 1.75, a + .4), WDD, '-y+y')
    solid('Bench', (x, 0, 158.), (x + 1.9, 2., 164.4))
    for x, z in ((-331.9, 151.9), (XB - 1.5, 163.)): plant(x, z)
    # the corner under the second stair: shelves with blankets, a basket, the broom
    B = ME('Bars1', 'shelf'); r = Row(False); xs, xe, d = -298.6, -291.2, 13.8
    for u in (xs, xe - .2): B.box((u, F1, Z0 + T + .1), (u + .2, 8.4, Z0 + T + .3), TEAL, '-y+y'); B.box((u, F1, Z0 + T + 2.1), (u + .2, 8.4, Z0 + T + 2.3), TEAL, '-y+y')
    for i, y in enumerate((1.4, 3.9, 6.4)):
        B.box((xs + .06, y, Z0 + T + .06), (xe - .06, y + .16, Z0 + T + 2.4), TEALL, '-z')
        for j in range(3): blanket(r, xs + 1.4 + j * 2.3, y + .16, 12.6, i * 2 + j, 1.8, 1.7, two=j != i)
    solid('Shelf', (xs, 0, Z0 + T), (xe, 8.4, Z0 + T + 2.3), thing=True)
    Th.lathe((-292., F1, 134.6), [(1., 0), (1.3, 1.9), (1.16, 1.9), (.8, 2.25), (0, 2.4)], 9, [(200, 160, 100), (176, 134, 78), (92, 122, 168), (222, 222, 216)]); solid('Basket', (-293.1, 0, 133.5), (-290.9, 2., 135.7))
    W.cyl((EZ + .5, 1.6, 133.), (EZ + .25, 6.8, 133.), .09, 4, WOODL); Th.prism([(EZ + .2, F1), (EZ + 1., F1), (EZ + .7, 1.8), (EZ + .3, 1.8)], 2, 132.4, 133.6, (206, 170, 96))
    # walls and floor of that corner
    a, b, z0 = EZ, XB, Z0 + T
    wall('InWalls', 'body', 2, a, 1, z0, ZF, F1, C1, bands=band(F1), gx=(129.6, 138.6), gy=(2., C1 - 2.)); wall('InWalls', 'body', 2, b, -1, z0, ZF, F1, C1, bands=band(F1), gx=(129.6, 138.6), gy=(2., C1 - 2.)); wall('InWalls', 'body', 0, z0, 1, a, b, F1, C1, bands=band(F1), gx=(a + 2, b - 2), gy=(2., C1 - 2.))
    quad(ME('InWalls', 'end'), [(CX[8] - .4, F1, ZF), (a, F1, ZF), (a, C1, ZF), (CX[8] - .4, C1, ZF)], (0, 0, 1), IN); quad(ME('InWalls', 'end'), [(CX[8] - .4 + .4, F2, ZF), (a, F2, ZF), (a, C2, ZF), (CX[8], C2, ZF)], (0, 0, 1), IN)
    tiles('InFloor', 'floor', [a, -296.8, -293., b], [z0, 131.8, 136.4, ZF], F1, lambda x, z, i, j: mix(mul(TILE, 1 + .07 * ((i + j) % 2)), WORN, .5)); ceil([a, -297., -293., b], [z0, 131., 137., ZF], C1)


def plant(x, z):
    T_ = ME('Things', 'plant'); T_.lathe((x, F1, z), [(.75, 0), (1.05, 1.5), (.9, 1.5), (0, 1.35)], 8, [(172, 96, 66), (150, 82, 58), (74, 58, 44)]); q = V((x, F1, z)); solid('Plant', (x - .9, 0, z - .9), (x + .9, 1.9, z + .9))
    for i in range(8):
        a = i * 2.4; d = V((math.cos(a), 0, math.sin(a))); s = d.cross(UP) * .5; h = 1.7 + (i % 3) * .8; c = ((74, 124, 66), (92, 142, 74), (60, 108, 60))[i % 3]; b, m, e = q + UP * 1.35, q + UP * (1.35 + h) + d * .7, q + UP * (1.1 + h * .85) + d * 1.9
        for f in (1, -1):
            for t in ([b, m + s, m - s], [m + s, e, m - s]): T_.face(t if f > 0 else t[::-1], c)


def solids():
    """The walls, floors and roof you can't walk through (furniture, rails and cell fronts have theirs next to the shapes)."""
    H = TOP - .1; ws = [(CX[i] + 6.5 - WW / 2, WY[0], CX[i] + 6.5 + WW / 2, WY[0] + WH) for i in range(8)]
    wallbox('Out', 0, Z0, T, X0, X1, 0, F2, ws); wallbox('Out', 0, Z0, T, X0, X1, F2 - .13, H); wallbox('Out', 0, Z1 - T, T, X0, X1, 0, H, [(-403.5, 0, -393.5, 10.)]); wallbox('Out', 2, X0, T, Z0 + T, Z1 - T, 0, H, inset=.13)
    d = K['canteen_door']; wallbox('Out', 2, X1 - T, T, Z0 + T, Z1 - T, 0, H, [(d['z'][0], 0, d['z'][1], d['h'])])
    for i, (a, y, b, t) in enumerate(ws): solid('CellWin%d' % (i + 1), (a, y, Z0 + .3), (b, t, Z0 + .8), glass=True)
    solid('Floor', (X0, -1, Z0), (X1, F1, Z1))
    for lo, hi in (((XA, C1, Z0 + T), (XB, F2, 146.)), ((XA, C1, 166.), (XB, F2, Z1 - T)), ((-314., C1, 146.), (XB, F2, 166.))): solid('Slab', lo, hi)
    x = X0 + .2
    for c in SKY: solid('Roof', (x, C2, Z0 + .2), (c - 4.5, RF, Z1 - .2)); solid('Roof', (c - 4.5, C2, Z0 + .2), (c + 4.5, RF, SKZ[0])); solid('Roof', (c - 4.5, C2, SKZ[1]), (c + 4.5, RF, Z1 - .2)); x = c + 4.5
    solid('Roof', (x, C2, Z0 + .2), (EZ, RF, Z1 - .2)); solid('Roof', (EZ, C2, 143.6), (X1 - .2, RF, Z1 - .2))


def build():
    import sys, os; sys.modules['__main__'].D = os.path.dirname(os.path.abspath(__file__))   # (run.py: `from base import *` turns its D into jail_kit)
    TUBE[0] = 0; outside(); rows(); passage(); hall(); stair(); stair2(); roof(); things(); solids()


NOIN = ('Bars1', 'Bars2')
VIEWS = [('front', (-351, 46, 30), (-351, 15, 126), 66, None, (), (1600, 760)), ('back', (-351, 48, 284), (-351, 14, 186), 66, None, (), (1600, 760)), ('side', (-490, 40, 150), (-414, 15, 156), 62, None, (), (1400, 850)), ('threequarter', (-452, 62, 58), (-352, 12, 156), 56, None, (), (1600, 950)),
         ('top', (-351, 190, 155.9), (-351, 0, 156), 45, None, (), (1600, 850)), ('wall', (-362, 6, 98), (-350, 12, 126), 70, None, (), (1500, 900)), ('yarddoor', (-386, 6, 210), (-400, 8, 186), 66, None, (), (1300, 850)),
         ('roofrun', (-304, 33.6, 133.5), (-392, 29, 156), 74, None, (), (1500, 850)), ('pole', (-392, 33.6, 147), (-410, 35, 156), 66, None, (), (1200, 900)), ('hut', (-322, 33.8, 146), (-297, 33, 134), 66, None, (), (1300, 850)),
         ('hall', (-406, 5.6, 158.5), (-330, 9, 155), 80, None, (), (1600, 900)), ('hallback', (-331, 5.6, 146), (-408, 9, 159), 80, None, (), (1600, 900)), ('hallhigh', (-318, 19.4, 164), (-396, 8, 150), 80, None, (), (1600, 900)),
         ('cell', (-360.5, 5.6, 139.2), (-358.5, 4.4, 127), 88, None, (), (1300, 900)), ('cellout', (-364.2, 5.6, 131.5), (-357, 5.4, 143), 88, None, (), (1300, 900)), ('cellfront', (-352, 5.6, 154), (-359, 6.4, 141), 78, None, (), (1300, 900)),
         ('gallery', (-398, 19.4, 143.4), (-352, 17.6, 145), 78, None, (), (1500, 850)), ('stairs', (-324, 5.6, 146.5), (-300, 14, 154), 84, None, (), (1300, 900)), ('stair2', (-309, 19.4, 163), (-295, 20, 140), 78, None, (), (1300, 900)), ('hutin', (-295, 33.6, 129), (-302, 30, 140), 88, None, (), (1200, 900)),
         ('corner', (-303, 5.6, 146.5), (-294, 4, 128), 78, None, (), (1200, 850)), ('passage', (-399, 5.6, 166), (-398.5, 5, 186), 78, None, (), (1200, 850)), ('east', (-240, 44, 96), (-288, 18, 150), 60, None, (), (1300, 850))]
LIGHTS = [((x, 19., z), 1500) for x in (-398, -372, -346, -320, -298) for z in (150, 162)] + [((x, 9.6, z), 420) for x in (-392, -359.5, -327, -300) for z in (147, 165)] + [((CX[i] + 7., 9.6, 135.), 330) for i in range(8)] + [((CX[i] + 7., 23., z), 260) for i in range(8) for z in (135., 177.)] + [((CX[i] + 7., 9.6, 177.), 260) for i in range(8)] + [((-295, 9.8, 134), 330), ((-295, 34, 131), 300)]
LOOKS = dict(Glass=(.12, 0), Steel=(.5, .1), Bars1=(.45, .1), Bars2=(.45, .1), InFloor=(.32, 0), Tanks=(.35, .5))

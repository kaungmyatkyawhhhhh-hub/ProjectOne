"""mc31_mall.py: Myanmar Plaza (mall podium) and its two office towers. Heights measured in photo 01 (work/cam01.py), 30, IMG_5386, IMG_5111."""
import math
import numpy as np
from shapely.geometry import Polygon, Point, LineString
import shapely
import mc31_spec as S
from mc31_kit import M, WH, g, quad, tri, ring, out, off, move, edges, wall, band, lid, flat, box, beam, UW, ROW
R = np.random.default_rng(310)
PW = 5.                                                    # a window pane is about 5 studs wide
LITROW = dict(cold=0, warm=1, room=2, hall=3)


def glass(k, p, q, y0, y1, rows, lit=0., kinds=("cold",), n=None, run=(3, 8), v_all=True):
    """panes from p to q; rows = picture rows to choose from; some runs of panes also get a night layer"""
    N, per = (8, 4) if k == "GLP" else (10, 8); L = math.dist(p, q); c = max(1, round(L / PW)); n = out(p, q) if n is None else np.array(n); at = lambda i, d=0.: np.array(p) + (np.array(q) - p) * i / c + n * d; i = 0; nn = (n[0], 0, n[1])
    while i < c:
        m = min(c - i, int(R.integers(N, 2 * N))); r = int(rows[R.integers(len(rows))]); o = int(R.integers(N)); a, b = at(i), at(i + m); u0, u1 = o / N, (o + m) / N; v0, v1 = r / per, (r + 1) / per
        quad(k, (a[0], y1, a[1]), (b[0], y1, b[1]), (b[0], y0, b[1]), (a[0], y0, a[1]), nn, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]); i += m
    i = 0
    while lit and i < c:
        m = min(c - i, int(R.integers(*run)))
        if R.random() < lit:
            w = LITROW[kinds[R.integers(len(kinds))]]; o = int(R.integers(10)); a, b = at(i, .09), at(i + m, .09); u0, u1 = o / 10, (o + m) / 10
            quad("LIT", (a[0], y1, a[1]), (b[0], y1, b[1]), (b[0], y0, b[1]), (a[0], y0, a[1]), nn, [(u0, w / 4), (u1, w / 4), (u1, (w + 1) / 4), (u0, (w + 1) / 4)])
        i += m


def ribbon(key, rg, y, first=False, skip=(), lit=.3, kinds=("hall", "warm")):
    """one storey: stone, thin dark strip, white bar, tall glass; the next storey's stone closes the top. y = floor"""
    if first:                                               # the cream ledge over the street and the soffit behind it
        band(key, rg, y - .5, y + .9, "whi", 1.3, skip=skip); lid(key, rg, .5, 1.3, y + .9, True, "whi", 1, skip); lid(key, rg, -6.4, 1.3, y - .5, False, "pla", .62, skip)
        s0, s1, b1, g1 = y + .9, y + 5., y + 6.5, y + 13.5
    else: s0, s1, b1, g1 = y - 1.5, y + 2., y + 3.75, y + 13.5
    band(key, rg, s0, s1, "gra", .5, skip=skip); lid(key, rg, -.02, .5, s1, True, "gra", .9, skip)
    if not first: lid(key, rg, -.02, .5, s0, False, "gra", .5, skip)
    for a, b, i in edges(rg):
        if i in skip or math.dist(a, b) < 1.5: continue
        glass("GLP", a, b, s1 - .02, b1 - .68, (2,)); glass("GLP", a, b, b1 - .02, g1, (0, 1, 2, 3, 2, 1), lit, kinds)
    band(key, rg, b1 - .7, b1, "whi", .95, skip=skip); lid(key, rg, -.02, .95, b1, True, "whi", 1, skip); lid(key, rg, -.02, .95, b1 - .7, False, "whi", .55, skip)


def tower(rg, y0, n, pitch, crown, lit, kinds, split=.46, key="TWR", rows=(0, 1, 2, 3), skip=(), roof=True):
    """cream bands in front of the glass, floor by floor; crown = the plain top"""
    for f in range(n):
        y = y0 + f * pitch; b = y + pitch * split; big = [i for a, c, i in edges(rg) if math.dist(a, c) > 1.2]
        band(key, rg, y, b, "cre", .75, skip=skip); lid(key, rg, -.02, .75, b, True, "cre", .92, skip); lid(key, rg, -.02, .75, y, False, "cre", .48, skip)
        if y > 135:                                          # (round 2) night only: dark sheets before the upper bands
            for a, c, i in edges(move(rg, 1.05)):
                if i in big and i not in skip and math.dist(a, c) > 3: wall("NIT", a, c, y - .1, b + .1, "blk")
        for a, c, i in edges(rg):
            if i in big and i not in skip: glass("GLT", a, c, b - .02, y + pitch + .02, rows, lit, kinds)
    if crown < 1: return y0 + n * pitch
    y = y0 + n * pitch; h = crown / 2; lid(key, rg, -.02, .75, y, False, "cre", .48)
    for j in (0, 1): band(key, rg, y + j * h, y + (j + 1) * h, "cre", .75)
    if roof: lid(key, rg, -.8, .75, y + crown, True, "cre", 1); band(key, rg, y + crown - 5, y + crown, "pla", -.8, True); flat(key, move(rg, -.8), y + crown - 5, uv=lambda x, z: (x / 64, .94), col=g(.8))
    return y + crown


def plant(rg, y, h, d, key="TWR"):
    P = Polygon(rg).buffer(-d, join_style=2)
    if not P.is_empty: r = ring(max(getattr(P, "geoms", [P]), key=lambda s: s.area).simplify(3).exterior.coords[:-1]); band(key, r, y, y + h, "pla"); flat(key, r, y + h, uv=lambda x, z: (x / 64, .94), col=g(.75))


def corner(y1, y2):
    """the plain stone block with the screen, the terrace over it under the tilted dark plate"""
    k = "MAL"; s = [-47, -36, -24, -12, 0, 12, 24, 35, 46]; D = 1.9; P = [S.corner(t, D)[0] for t in s]; B = [S.corner(t, 0)[0] for t in s]; u = 0
    for i in range(len(s) - 1):
        a, b, n = P[i], P[i + 1], S.corner((s[i] + s[i + 1]) / 2)[1]; h = [y1, (y1 + y2) / 2, y2]
        for j in (0, 1): wall(k, a, b, h[j], h[j + 1], "gra", u + .37 * j, n)
        u += math.dist(a, b) / 48
        for y, up, c in ((y1, -1, .5), (y2, 1, 1.)): quad(k, (a[0], y, a[1]), (b[0], y, b[1]), (B[i + 1][0], y, B[i + 1][1]), (B[i][0], y, B[i][1]), (0, up, 0), [(0, .1), (.2, .1), (.2, .12), (0, .12)], g(c))
    for i, t in ((0, -1), (-1, 1)): d = S.corner(s[i] + t, 0)[0] - S.corner(s[i] - t, 0)[0]; wall(k, P[i], B[i], y1, y2, "gra", 0, d / np.hypot(*d))
    c, n = S.corner(-1.2, D + .55); t = np.array((-n[1], n[0])); yaw = math.atan2(t[1], t[0])           # frame of the screen: 54 x 26.5, middle y 95
    for sx, sy, o, y in ((57, 1.3, 0, 81.1), (57, 1.3, 0, 107.9), (1.3, 25.5, 27.85, 82.4), (1.3, 25.5, -27.85, 82.4)): box(k, (c[0] + t[0] * o, y, c[1] + t[1] * o), sx, sy, 1.1, yaw, "whi", "tnsewb", .86)
    m, _ = S.corner(-1.2, 1.5 + D * 0 + 1.05); return m, n


def terrace(y2, ytop):
    """After 8: glass wall set back, balustrade, V struts and the dark plate, higher towards the street"""
    k = "MAL"; c, n = S.corner(-2, 0); t = np.array((-n[1], n[0])); at = lambda a, d, y: (c[0] + t[0] * a + n[0] * d, y, c[1] + t[1] * a + n[1] * d); t2 = lambda a, d: at(a, d, 0)[::2]
    for a, b, d in (((-43, -13), (43, -13), n), ((-43, -13), (-43, 1), t), ((43, -13), (43, 1), -t)): 
        if d is n: quad("GLP", at(*a, 124), at(*b, 124), at(*b, y2), at(*a, y2), (n[0], 0, n[1]), [(0, .5), (2.1, .5), (2.1, .75), (0, .75)]); wall(k, t2(*a), t2(*b), 124, 127.6, "blk", 0, n)
        else: wall(k, t2(*a), t2(*b), y2, ytop, "gra", 0, d)
    quad(k, at(-43, -13, y2 + .06), at(43, -13, y2 + .06), at(43, 1.7, y2 + .06), at(-43, 1.7, y2 + .06), (0, 1, 0), [(0, .9), (1.3, .9), (1.3, .98), (0, .98)], g(.8))
    F, K = 5.5, -24; y = lambda d: 122.5 + (d - K) / (F - K) * 7.3; hw = lambda d: 35. if d > 0 else 39.      # the plate
    e = [(-36, F), (36, F), (43, -6), (43, K), (-43, K), (-43, -6)]
    for up, h, c0 in ((1, 1.5, .9), (-1, 0., .75)):
        p = [at(a, d, y(d) + h) for a, d in e]
        for i in range(1, 5): tri(k, p[0], p[i], p[i + 1], (0, up, 0), [(q[0] / 40, .81) for q in (p[0], p[i], p[i + 1])], g(c0))
    for i in range(6):
        a, b = e[i], e[(i + 1) % 6]; q = np.subtract(b, a); o = t * q[1] - n * q[0]; o = -o if np.dot(o, t * (a[0] + b[0]) / 2 + n * ((a[1] + b[1]) / 2 - (F + K) / 2)) < 0 else o; o = o / np.hypot(*o)
        quad(k, at(*a, y(a[1]) + 1.5), at(*b, y(b[1]) + 1.5), at(*b, y(b[1])), at(*a, y(a[1])), (o[0], 0, o[1]), [(0, .755), (1.5, .755), (1.5, .865), (0, .865)], g(1))
    for a in range(-32, 33, 8):                              # ribs under the plate
        beam(k, at(a, F - .4, y(F) - .35), at(a, -12.5, y(-12.5) - .35), .5, .7, "blk", 1., False)
    for i in range(6):
        a = -30 + 12 * i - 0; f = at(a, .9, y2 + .1)
        for b in (-5.2, 5.2): beam(k, f, at(a + b, 4.2, y(4.2) - .1), .55, .55, "whi", .92, False)
    return [at(-43, 1.45, y2), at(43, 1.45, y2)]


def canopy():
    """the wide white canopy with bent ends on four tan columns"""
    k = "MAL"; y0, y1 = 64.4, 69.; f = lambda s_, d: S.corner(s_, d)[0]; c, n = S.corner(-4, 0); t = np.array((-n[1], n[0])); q = lambda a, d: c + t * a + n * d
    A = [f(-61, .9), q(39, 15), q(-38, 15), f(57, .9)]; 
    A = sorted(A, key=lambda p: np.dot(p - c, t)); back = [f(x, .9) for x in np.linspace(*((57, -61) if np.dot(f(57, 0) - c, t) > 0 else (-61, 57)), 9)]
    P = [A[0], A[1], A[2], A[3]]
    for i in range(3):
        a, b = P[i], P[i + 1]; d = b - a; o = np.array((d[1], -d[0])) / np.hypot(*d); o = o if np.dot(o, n) > 0 else -o
        wall(k, a, b, y0 + 1.5, y1, "whi", 0, o); a2, b2 = a + n * .5, b + n * .5; wall(k, a2, b2, y0, y0 + 1.2, "whi", .3, o, col=g(.9)); wall(k, a, b, y0 + 1.2, y0 + 1.5, "blk", 0, o)
        quad(k, (*a2, 0)[:1] + (y0 + 1.2,) + (a2[1],), (b2[0], y0 + 1.2, b2[1]), (b[0], y0 + 1.2, b[1]), (a[0], y0 + 1.2, a[1]), (0, 1, 0), [(0, .52), (1, .52), (1, .53), (0, .53)])
        P[i] = a
    top = ring([tuple(p) for p in P] + [tuple(p) for p in back[1:-1]]); low = ring([tuple(p + n * .5) for p in P] + [tuple(p) for p in back[1:-1]])
    flat(k, top, y1, True, lambda x, z: (x / 64, .62 + z % 1 * 0), g(.8)); flat(k, low, y0, False, lambda x, z: (x / 64, .5 + (z % 50) / 50 * .24), g(.66))
    for s_ in (28.8, 6.6, -12., -33.): p, m = S.corner(s_, 12.4); box(k, (p[0], 45.2, p[1]), 2.2, y0 - 45.2, 2.2, math.atan2(m[1], m[0]), "pla", "nsew", 1.); M[k].C[-24:] = [(158, 116, 82)] * 24
    return top


def west():
    """entrance on Kabar Aye Pagoda Road: a flat canopy; its letters stand on it (mc31_extra.letters)"""
    k = "MAL"; T, N, C = S.WT, S.WN, S.WM; q = lambda a, d: C + T * a + N * d; y0, y1 = 59.1, 62.6; H = 30
    for a, b, o in ((q(-H, 1.4), q(-H, 9), -T), (q(-H, 9), q(H, 9), N), (q(H, 9), q(H, 1.4), T)): wall(k, a, b, y0, y1, "whi", 0, o)
    c = [q(-H, .5), q(H, .5), q(H, 9), q(-H, 9)]; P = lambda y: [(p[0], y, p[1]) for p in c]
    quad(k, *P(y1), (0, 1, 0), [(0, .52), (.9, .52), (.9, .56), (0, .56)]); quad(k, *P(y0), (0, -1, 0), [(0, .52), (.9, .52), (.9, .7), (0, .7)], g(.66)); return q(0, 8.6), N, T, y1

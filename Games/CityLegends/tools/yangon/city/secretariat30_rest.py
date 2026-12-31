"""secretariat30_rest.py: middle blocks with a road through them, the north range with its gate (f418, f421), the old hall in the court, fence, trees"""
import pickle
from secretariat30_front import *
from station30_yard import bush, tree, palm


def through(q, sides, side_bays, v0, v1, top_, ground):
    """a block with our service road running through: flat arch of v0..v1 in the west and east face, dark lined passage"""
    u0, u1, a0, a1 = q; h = {"w": [(v0, v1, BASE, top_, False)], "e": [(-v1, -v0, BASE, top_, False)]}; Q = rect(*q); block(q, sides, side_bays, h, True, (v0 - 1.95, v1 + 1.95), top_); rise = 3.4; m, w = (v0 + v1) / 2, (v1 - v0) / 2
    for s in "we":
        e = Q[s][0]; c = m if s == "w" else -m; A = [(c - w * math.cos(math.pi * i / 10), top_ - rise + rise * math.sin(math.pi * i / 10)) for i in range(11)]
        for sg in (0, 1):
            k = (c - w, top_) if not sg else (c + w, top_); B_ = A[:6] if not sg else A[5:]
            for p, p1 in zip(B_, B_[1:]): tri("BRK", *[e.P(x, 0, y) for x, y in (k, p, p1)], e.N); quad("ART", e.P(*p[:1], 0, p[1]), e.P(p1[0], 0, p1[1]), e.P(p1[0], -1.2, p1[1]), e.P(p[0], -1.2, p[1]), (0, -1, 0), None, LOW)
        for p, p1 in zip(A, A[1:]): d = lambda z: (c + (z[0] - c) * (1 + 1.0 / w), z[1] + 1.0 * (1 if abs(z[0] - c) < w * .99 else 0)); quad("ART", *[e.P(x, .14, y) for x, y in (p, p1, d(p1), d(p))], e.N)
        for x0, x1 in ((c - w - 1.9, c - w - .05), (c + w + .05, c + w + 1.9)): e.box("ART", x0, x1, 0, .5, max(BASE, ground - 1), top_ - rise, "fse", W_, cell("ART", "quo"))
    W_1 = u1 - u0 - 2.1
    for v, n in ((v0, 1), (v1, -1)): [quad("ART", (x, ground - 2.5, v), (x + W_1 / 3, ground - 2.5, v), (x + W_1 / 3, top_, v), (x, top_, v), (0, 0, n), cell("ART", "walk"), (226, 214, 196)) for x in (u0 + 1.05 + W_1 * i / 3 for i in range(3))]
    quad("ART", (u0 + 1.3, top_, v0), (u1 - 1.3, top_, v0), (u1 - 1.3, top_, v1), (u0 + 1.3, top_, v1), (0, -1, 0), None, (120, 112, 100)); [quad("LIT", (u, top_ - .08, m - 1), (u + 3, top_ - .08, m - 1), (u + 3, top_ - .08, m + 1), (u, top_ - .08, m + 1), (0, -1, 0), cell("ART", "glow")) for u in (u0 + 14, (u0 + u1) / 2, u1 - 17)]
    solid("Block", u0, u1, BASE, G + 54, a0, v0); solid("Block", u0, u1, BASE, G + 54, v1, a1); solid("Over", u0, u1, top_, G + 54, v0, v1)


def rangeN(u0, u1, v0, v1, dy, gate=None):
    """north range: fluted pilasters, square windows over arches; dy = its floor against ours"""
    Q = rect(u0, u1, v0, v1); y = G + dy
    for s in "nswe":
        e, a, b = Q[s]; c = None if gate is None or s not in "ns" else (gate if s == "s" else -gate); runs = [(a, b)] if c is None else [(a, c - 18), (c + 18, b)]
        for a_, b_ in runs:
            n = max(1, round((b_ - a_) / 17)); w = (b_ - a_) / n; [art(e, "pair", a_ + w * i, a_ + w * i + w, 0, y, y + 26, .3) for i in range(n)]; e.face("BRK", a_, b_, .2, BASE + dy, y, None, (214, 206, 200))
            for i in range(0, 2 * n + 1, 2): x = a_ + w * i / 2; x0, x1 = max(a_, x - .8), min(b_, x + .8); e.box("ART", x0, x1, 0, .55, y, y + 26, "fse")
            e.box("ART", a_, b_, 0, .9, y + 12.0, y + 14.0, "ftb"); e.box("ART", a_, b_, 0, 1.0, y + 26, y + 29.5, "ftb"); dent(e, a_, b_, 1.06, y + 26.4, y + 28.6); z = 1.0 if s in "we" else 0; e.box("BRK", a_ + z, b_ - z, -1, .1, y + 29.5, y + 31.4, "ftse"); e.box("ART", a_ + z, b_ - z, -1, .35, y + 31.4, y + 32, "ftbse")
    hip("ROF", u0 + 1, u1 - 1, v0 + 1, v1 - 1, y + 29, y + 36, eave=0, col=ROOF)
    if gate is None: solid("Range", u0, u1, BASE + dy, y + 31, v0, v1); return
    g = gate; solid("Range", u0, g - 6.4, BASE + dy, y + 31, v0, v1); solid("Range", g + 6.4, u1, BASE + dy, y + 31, v0, v1); solid("Over", g - 6.4, g + 6.4, y + 18, y + 44, v0, v1)
    for s in "ns":
        e = Q[s][0]; c = g if s == "s" else -g; e.wall("ART", c - 18, c + 18, 0, y - 7, y + 26, [(c - 6.2, c + 6.2, y - 7, y + 11, True)], 1.6, 8, f="s"); [art(e, "rusty", *q, .08, z, z + 9.4) for q in ((c - 17.8, c - 8.2), (c + 8.2, c + 17.8)) for z in (y, y + 9.4)]; archivolt(e, c, y + 11, 6.2, 2.0, .12, 10)
        for x in (c - 15.8, c - 9.0, c + 9.0, c + 15.8): A = Edge(e.P(x, 1.2, 0)[[0, 2]], e.P(x + 1, 1.2, 0)[[0, 2]]); p = e.P(x, .9, 0); lathe("ART", (p[0], p[2]), [(1.45, y - 1), (1.45, y + 1), (1.15, y + 1.4), (1.0, y + 21.5), (1.5, y + 23)], 8); e.box("ART", x - 1.0, x + 1.0, 0, 1.6, y + 31, y + 39, "fse")
        e.box("ART", c - 18, c + 18, 0, 2.6, y + 23, y + 27, "ftbse"); e.wall("BRK", c - 18, c + 18, .3, y + 27, y + 43, [], 1); [art(e, "rnd", x - 2.9, x + 2.9, .4, y + 31, y + 37.8) for x in (c - 12.4, c + 12.4)]; art(e, "tri", c - 6, c - 3, .4, y + 31, y + 38); art(e, "tri", c + 3, c + 6, .4, y + 31, y + 38); art(e, "bq", c - 3, c + 3, .4, y + 31, y + 38, .8)
        e.box("ART", c - 18, c + 18, .3, 1.8, y + 38.6, y + 41, "ftbse"); e.box("ART", c - 18, c + 18, .3, .9, y + 43, y + 43.8, "ftbse")
    for u, sd in ((g - 18, "w"), (g + 18, "e")): e = front(u, sd); a, b = (v0, v1) if sd == "w" else (-v1, -v0); e.face("BRK", a - .3, b + .3, 0, y + 29, y + 43)
    flat("ART", g - 18, g + 18, v0 - .3, v1 + .3, y + 42.6, (180, 168, 150)); [lathe("ART", (g + k, v1 - 5), [(3.0, y + 42.6), (3.0, y + 44.6), (2.3, y + 44.8), (2.3, y + 50), (3.1, y + 50.6), (2.6, y + 52.4), (1.4, y + 54), (.3, y + 54.6), (.1, y + 56.4)], 8) for k in (-12.4, 12.4)]
    for u, n in ((g - 6.2, 1), (g + 6.2, -1)): quad("ART", (u, y - 7, v0 + 1.6), (u, y - 7, v1 - 1.6), (u, y + 17.2, v1 - 1.6), (u, y + 17.2, v0 + 1.6), (n, 0, 0), cell("ART", "walk"))
    quad("ART", (g - 6.2, y + 17.2, v0), (g + 6.2, y + 17.2, v0), (g + 6.2, y + 17.2, v1), (g - 6.2, y + 17.2, v1), (0, -1, 0), None, (120, 112, 100))


def hall(u0, u1, v0, v1, y=G, h=14):
    Q = rect(u0, u1, v0, v1)
    for s in "nswe":
        e, a, b = Q[s]; n = max(1, round((b - a) / 40)); w = (b - a) / n; [art(e, "hallw", a + w * i, a + w * i + w, 0, y - 1, y + h, .2) for i in range(n)]; e.face("ART", a, b, 0, y - 7, y - 1, cell("ART", "grey"), (150, 140, 126))
    hip("ROF", u0 - 2, u1 + 2, v0 - 2, v1 + 2, y + h, y + h + min(u1 - u0, v1 - v0) * .26, eave=.6, ek="ART", col=(190, 170, 160)); solid("Hall", u0, u1, y - 7, y + h, v0, v1)


def grounds():
    from ot30_ground import heights
    from shapely.geometry import Point, LineString, box as bx
    H = heights(); U = pickle.load(open(B + "/work/U.pkl", "rb")); g = lambda u, v: H(u, v) - 23.0; n = 0; free = lambda u, v, r: U.distance(Point(u, v)) > r and U.distance(Point(u, v)) < 200
    S = lambda P: [n_ for n_ in P if n_]
    def rail(a, b):
        """one 13-stud piece of the bent-bar fence between two points of the plan"""
        d = np.subtract(b, a); q = np.array([d[1], -d[0]]) / np.linalg.norm(d); [quad("CUT", (*P, )[0], P[1], P[2], P[3], (q[0], 0, q[1]), cell("CUT", "fence")) for P in [[(a[0], g(*a) - .6, a[1]), (b[0], g(*b) - .6, b[1]), (b[0], g(*b) + 7.4, b[1]), (a[0], g(*a) + 7.4, a[1])]]]
    def edge(fix, along, lo, hi, axis):
        """first pavement point going outward from `lo` to `hi`"""
        L = LineString([(along, lo), (along, hi)] if axis == "v" else [(lo, along), (hi, along)]); x = L.intersection(U)
        if x.is_empty: return None
        x = min((abs((q.bounds[1] if hi > lo else q.bounds[3]) - lo) if axis == "v" else abs((q.bounds[0] if hi > lo else q.bounds[2]) - lo)) for q in getattr(x, "geoms", [x])); return None if x < 12 else lo + (x - 1.5) * (1 if hi > lo else -1)
    for lo, hi, A, ax in ((150, 260, range(-352, 420, 13), "v"), (330, 460, range(-470, 200, 13), "u"), (-345, -470, range(-440, 190, 13), "u")):
        P = [(k, edge(0, k, lo, hi, ax)) for k in A]
        for (k, a), (k1, b) in zip(P, P[1:]):
            if a is None or b is None or abs(a - b) > 4: continue
            p, q = ((k, a), (k1, b)) if ax == "v" else ((a, k), (b, k1))
            if U.distance(LineString([p, q])) > .8: rail(p, q); n += 1
    keep = ART["plain"]; ART["plain"] = ART["white"]                                # trunks are tinted on white, not on the yellow trim
    print("fence pieces", n); T = [(-300, 130), (-215, 172), (-120, 128), (-48, 176), (62, 176), (130, 128), (340, 60), (330, -60), (-300, -300), (72, -130), (-72, -118)]
    for i, (u, v) in enumerate(T):
        if free(u, v, 8): h = 40 + (i * 7) % 16; tree((u, v), h, h * .52, g(u, v), 44, 1.7)
        else: print("no room for tree", u, v)
    for s in (-1, 1):
        for k in range(4): u, v = .7 + s * 17, 108 + k * 28; free(u, v, 4) and palm((u, v), 40 + 5 * (k % 3), g(u, v) + .3)
        for u in (18, 30, 60, 78, 98): x = .7 + s * u; free(x, 71.4, 1.2) and bush((x, 70.4), 2.2, g(x, 70.4) + 2.0, 8, "leafB", .9)
    ART["plain"] = keep

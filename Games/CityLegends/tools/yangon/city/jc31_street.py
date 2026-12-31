"""jc31_street.py: what one sees from the car at Junction City: thin canopy with light bars, tall stone columns, two-storey shop glass, New Bogyoke Market
wall, the tower's lobby, the back lane with the car park, the south-west corner with the slanted board, the footbridge."""
import math
import numpy as np
from shapely.geometry import Polygon, LineString, Point
import jc31_spec as S, mc31_kit as K
from jc31_spec import Wall, R, box, flat, coll, letters, P, G, COLL
from jc31_mall import ARC, strip, W1
from mc31_kit import g, quad
F0 = 2.0                                    # the paving at the building, over G (it falls a little to the east)
EDGE = [(-27., 186.), (-27., 66.), (-15., 58.), (-15., 24.)] + ARC(18., 23., 33., 180, 270, 12) + [(374., -10.)]
BACK = [(374., 15.), (36., 15.)] + ARC(36., 33., 18., 270, 180, 4) + [(18., 186.)]


def light(u, v, h, yaw, L=5., w=.42, k="LET"):
    c, s = math.cos(yaw) * L / 2, math.sin(yaw) * L / 2; a, b = -math.sin(yaw) * w / 2, math.cos(yaw) * w / 2; quad(k, *[(P(u + x, v + z)[0], G + h, P(u + x, v + z)[1]) for x, z in ((-c - a, -s - b), (c - a, s - b), (c + a, s + b), (-c + a, -s + b))], (0, -1, 0), W1)


def canopy():
    i4 = Polygon(EDGE + [(374, 40), (60, 40), (60, 186)]); band = lambda i: [(i * .3, .70), (i * .3 + .25, .70), (i * .3 + .25, .73), (i * .3, .73)]
    strip("CAN", EDGE, 31.3, 32.5, band, sh=.7); strip("CAN", EDGE, 32.5, 32.85, band, sh=.95)
    inn = LineString(EDGE).parallel_offset(7, "right", join_style=2); q = list(inn.coords); n = len(EDGE)
    ring = Polygon(EDGE + BACK[0:0] + [(374, 2.0), (374, 15)] + BACK[1:]).buffer(0); near = LineString(EDGE).buffer(7, cap_style=2); slope = ring.intersection(near); mid = ring.difference(near)
    e = LineString(EDGE); hh = lambda u, v: 31.3 - 1.9 * min(1., e.distance(Point(u, v)) / 7)
    for pg, sh in ((slope, 1.), (mid, .86)):                                                       # soffit: its edge bends up to a thin rim
        for p in getattr(pg, "geoms", [pg]):
            import shapely
            for t in shapely.constrained_delaunay_triangles(p).geoms: c = t.exterior.coords[:3]; K.tri("CAN", *[(P(*x)[0], G + hh(*x), P(*x)[1]) for x in c], (0, -1, 0), [(x[0] / 60, .70 + (x[1] + 14) / 2400) for x in c], g(sh * .7))
    top = Polygon(EDGE + [(374, 1.4), (43, 1.4), (43, 14), (2.7, 17), (2.7, 186)]).buffer(0); K.flat("CAN", Polygon([P(*x) for x in top.exterior.coords]), G + 32.85, True, lambda x, z: (x / 64, .72 + .03 * math.sin(z / 9)), g(.8))
    for a, b, nn in (((-27, 186), (18, 186), (0, 1)), ((374, -10), (374, 15), (1, 0))): w = Wall(a, b, nn); w.face("CAN", 0, w.L, 29.4, 32.8, 0, "pla", .5)
    n = 0                                                                                         # white light bars, thrown about as in the real ceiling
    for u in np.arange(-16, 372, 9.5):
        for v in (-6.5, 2.2, 9.5):
            if R.random() < .74 and ring.buffer(-3).contains(Point(u, v)) and not near.buffer(-.2).contains(Point(u, v)) or v == 2.2 and u > 30 and R.random() < .5: light(u + R.uniform(-2, 2), max(v, -2.6) + R.uniform(-.8, .8), 29.33, R.choice([.5, .62, -.55, .56]), R.uniform(3.5, 6)); n += 1
    for v in np.arange(24, 182, 9.):
        for u in (-15.5, -8, 0, 9.5):
            if R.random() < .6: light(u + R.uniform(-1.5, 1.5), v + R.uniform(-2, 2), 29.33, R.choice([1.0, 1.1, 2.1, 1.05]), R.uniform(3.5, 6)); n += 1
    return n


def column(u, v, a=5.2, b=3.8, h=29.42, k="POD"):
    box(k, u - a / 2, u + a / 2, v - b / 2, v + b / 2, 1, h, "gra", "nsew", 1.); box(k, u - a / 2 - .15, u + a / 2 + .15, v - b / 2 - .15, v + b / 2 + .15, 1, 3.4, "blk", "tnsew", 1.); w = Wall((u - a / 2, v - b / 2), (u + a / 2, v - b / 2), (0, -1)); w.face(k, a * .62, a * .62 + .3, 3.4, h, .06, "blk", 1.); w = Wall((u - a / 2, v - b / 2), (u - a / 2, v + b / 2), (-1, 0)); w.face(k, b * .3, b * .3 + .3, 3.4, h, .06, "blk", 1.); coll(u - a / 2, u + a / 2, v - b / 2, v + b / 2, 0, 29)


def ground_floor():
    for u in (39., 62., 97.4, 119.6, 142., 164.): column(u, 2.2, 3.7, 3.5)
    for v in (17, 41, 65, 89, 113, 137, 161): column(5.4, v, 5., 6.2)
    gl = [(18., 171.), (18., 33.)] + ARC(36., 33., 18., 180, 270, 4) + [(68., 15.)]; at = 0.                 # shop glass, lit shops at night
    for a, b in zip(gl, gl[1:]):
        if math.dist(a, b) < .02: continue
        d = np.subtract(b, a); d = d / np.hypot(*d); w = Wall(a, b, (d[1], -d[0])); w.glass("GLP", 0, w.L, 2.5, 29.4, (0,), per=4); w.bar("POD", 0, w.L, 1, 3.2, 0, .5, "blk", 1.2, False); w.bar("POD", 0, w.L, 18.6, 19.8, 0, .45, "blk", 1.2, False)
        x = 0
        while x < w.L: m = min(w.L, x + 26); (w.lit(x + .2, m - .2, 3.2, 29., 1) if R.random() < .8 else None); x = m
        for x in np.arange(4, w.L - 1, 9.6):  w.pier("POD", x - .06, x + .06, 3.2, 29.4, 0, .5, "whi", .6)
    # main entrance: a deep portal, doors, the hanging name box
    w = Wall((68, 21), (92, 21), (0, -1)); w.glass("GLP", 0, 24, 1.8, 24, (0,), per=4); w.lit(.2, 23.8, 2, 24, 1); w.face("POD", 0, 24, 24, 29.4, 0, "blk", 1.1)
    for u, n in ((68, 1), (92, -1)): e = Wall((u, 15), (u, 21), (n, 0)); e.face("POD", 0, 6, 1, 29.4, 0, "gra", .9)
    for x in (4, 8, 12, 16, 20): w.pier("POD", x - .2, x + .2, 1.8, 12, 0, .5, "whi", .7)
    w.bar("POD", 0, 24, 11.6, 12.4, 0, .9, "whi", .9, False); w = Wall((81.6, 4.5), (91.6, 4.5), (0, -1)); w.pier("LET", 0, 10, 19.4, 27, -.9, 0, "gra", 1., True); K.M["LET"].U[-30:] = [(.012, .03)] * 30; letters("JUNCTION CITY", w, 5, 21, 1.1, .12, "seguisb.ttf", "BLK", d=.03)
    for u in (82.6, 90.6): box("POD", u - .1, u + .1, 4.8, 5., 27, 29.4, "blk", "nsew")
    w = Wall((92, 15), (166, 15), (0, -1)); w.glass("GLP", 0, 74, 2.5, 29.4, (0,), per=4); w.bar("POD", 0, 74, 1, 3.2, 0, .5, "blk", 1.2, False); w.lit(1, 73, 3.2, 29., 1); [w.pier("POD", x - .06, x + .06, 3.2, 29.4, 0, .5, "whi", .6) for x in np.arange(5, 73, 9.6)]; w.bar("POD", 0, 74, 18.6, 19.8, 0, .45, "blk", 1.2, False)
    # New Bogyoke Market: ribbed silver wall with open slots, low shutters, three steps
    e = Wall((166, 5), (166, 15), (-1, 0)); e.face("POD", 0, 10, 1, 29.4, 0, "rib", .9); w = Wall((166, 5), (357, 5), (0, -1)); L = w.L
    for i in range(4): a, b = i * L / 4, (i + 1) * L / 4; w.face("POD", a, b, 12.4, 29.4, 0, "rib", 1.02, i * 23)
    w.flat("POD", 0, L, -5, 0, 12.4, False, "blk", .9); s = Wall((166, 10), (357, 10), (0, -1)); s.glass("GLP", 0, L, 1, 12.4, (3, 0, 3), per=4); w.bar("POD", 0, L, 12.2, 13.2, 0, .5, "whi", 1., False)
    for i in range(9): x = 10 + i * 21.4; w.pier("POD", x - 1.5, x + 1.5, 1, 12.3, -5, -.05, "gra", 1.)
    for i in range(16): light(172 + i * 12, 3.6, 29.33, 0, 1.6, .7)
    w.pier("POD", 40, 80, 17.4, 24.2, .06, .5, "whi", .42, True); letters("NEW BOGYOKE", w, 60, 21.2, 2.1, .85, "seguisb.ttf", "LET"); letters("MARKET", w, 60, 18.1, 2.1, .85, "seguisb.ttf", "LET"); coll(166, 357, 5.2, 15, 0, 29)
    c = Wall((357, 13), (366, 13), (0, -1)); c.face("POD", 0, 9, 1, 30, 0, "gra", 1.); w = Wall((374, 2.2), (398, 2.2), (0, -1)); w.pier("POD", 0, 24, 0, 30, -10.8, 0, "gra", 1.05); letters("JUNCTION CITY", w, 12, 21.6, 1.9, .3, "seguisb.ttf", "LET"); letters("TOWER", w, 12, 18.6, 1.3, .3, "seguisb.ttf", "LET"); coll(374, 398, 2.2, 13, 0, 30)


def lobby():
    """the office tower's tall glass hall, white stone inside, own small canopy and light strip"""
    w = Wall((398.3, 9), (487.5, 9), (0, -1)); w.glass("GLP", 0, w.L, 1.4, 27, (0,), per=4); w.lit(2, w.L - 14, 2, 26.6, 1)
    for x in (9, 26, 43, 60, 77): w.pier("OFF", x - 1.6, x + 1.6, 0, 27.4, 0, 3.4, "gra", 1.); coll(398.3 + x - 1.6, 398.3 + x + 1.6, 5.6, 9, 0, 27)
    r = [(398.3, -5), (487.5, -5), (487.5, 9), (398.3, 9)]; flat("OFF", r, 27.4, False, "whi", .72); flat("OFF", [(398.3, -5), (487.5, -5), (487.5, 5.0), (398.3, 5.0)], 29.6, sh=.8); f = Wall((398.3, -5), (487.5, -5), (0, -1)); f.face("OFF", 0, f.L, 27.4, 29.6, 0, "pla", .55)
    for u, n, v in ((398.3, -1, 2.0), (487.5, 1, 9)): e = Wall((u, -5), (u, v), (n, 0)); e.face("OFF", 0, e.L, 27.4, 29.6, 0, "pla", .55)
    for i in range(14): light(404 + i * 6.1, 1. + 2 * (i % 2), 27.33, .5, 4.6)
    e = Wall((487.5, 9), (487.5, 197), (1, 0)); e.face("OFF", 0, e.L, 0, 14, 0, "gra", .95); e.glass("GLP", 0, e.L, 14, 30, (2, 3), per=4); coll(398.3, 487.5, 9.3, 197, -2, 30)
    d = Wall((436, -8.6), (460, -8.6), (0, -1)); d.pier("POD", 0, 24, 0, 5.4, -2, 0, "gra", 1.1, True); letters("JUNCTION CITY", d, 12, 3., 1.5, .2, "seguisb.ttf", "LET"); coll(436, 460, -8.6, -6.6, 0, 5.4)      # low name wall before the hall
    e = Wall((398.3, 2.2), (398.3, 9), (1, 0)); e.face("OFF", 0, e.L, 0, 27.4, 0, "gra", .8)


def back():
    """south side: white panels, louvres, loading doors, car park with solar roof, height gate; south-west wedge with the slanted board"""
    w = Wall((215, 195), (487, 195), (0, 1)); w.face("POD", 0, 183, 0, 40, 0, "whi", .96); w.face("POD", 0, 272, -8, 0, 0, "gra", .8)
    for x, a, b, h0, h1 in ((30, 0, 15, 2, 15), (52, 0, 15, 2, 15), (90, 0, 10, 2, 12), (128, 0, 24, 21, 33), (20, 0, 26, 23, 35), (78, 0, 30, 23, 36)): w.pier("POD", x, x + b, h0, h1, 0, .35, "blk", 1.2); w.glass("GLP", x + .8, x + b - .8, h0, h1 - .8, (3,), .4, per=4)
    for x in (30, 52, 90): w.bar("POD", x - 1, x + 17, 17, 17.7, 0, 5, "whi", .9)
    for x in (72, 112, 160): w.pier("POD", x, x + 1.2, 0, 92, 0, 1.2, "whi", .85)
    u0, u1, v0, v1 = 105, 217, 191, 263.6; T = 62
    for a, b, n in (((u0, v1), (u1, v1), (0, 1)), ((u1, 195), (u1, v1), (1, 0)), ((u0, v0), (u0, v1), (-1, 0))):
        w = Wall(a, b, n); w.face("POD", 0, w.L, -8, 10, 0, "whi", .92)
        for i in range(4): h = 10 + i * 13; w.glass("GLP", 0, w.L, h, h + 9, (3,), per=4); w.bar("POD", 0, w.L, h + 9, h + 13, 0, .6, "whi", .97)
    w = Wall((u1, 200), (u1, 222), (1, 0)); w.face("BLK", 0, 22, 1, 14, .3, "blk"); w.bar("SIT", 0, 22, 13.4, 14.6, 1.2, 1.9, "blk", 1.); K.M["SIT"].U[-30:] = [(i / 30, .06) for i in range(30)]
    flat("POD", [(u0, v0), (u1, v0), (u1, v1), (u0, v1)], T, sh=.8); K.flat("SIT", [P(*q) for q in ((u0 + 3, 198), (u1 - 3, 198), (u1 - 3, v1 - 3), (u0 + 3, v1 - 3))], G + T + 1.6, True, lambda x, z: (x / 32, .378 + .12 * ((z / 9) % 1)))
    coll(u0, u1, 195, v1, -2, T)
    # the wedge
    q = [(-22, 183), (-14, 178), (2.8, 171.3), (105, 171.3), (105, 262), (-6, 262), (-9, 240)]; hs = 72
    for a, b in zip(q[4:], q[5:] + q[:1]):
        d = np.subtract(b, a); L = np.hypot(*d); d = d / L; w = Wall(a, b, (-d[1], d[0]) if (-d[1] * (40 - a[0]) + d[0] * (215 - a[1])) < 0 else (d[1], -d[0])); w.face("POD", 0, w.L, -8, 2.4, 0, "gra", .9); w.glass("GLP", 0, w.L, 2.4, 26, (0,), per=4); w.lit(1, w.L - 1, 3, 25, 1)
        for i in range(3): h = 26 + i * 15.3; w.bar("POD", 0, w.L, h, h + 4, 0, .8, "whi", 1.); w.glass("GLT", 0, w.L, h + 4, h + 15.3, (0, 2), 0)
    w = Wall((-22, 183), (-14, 178), (-.53, -.85)); w.face("POD", 0, w.L, 0, hs, 0, "whi"); w = Wall((-14, 178), (2.8, 171.3), (-.37, -.93)); w.face("POD", 0, w.L, 0, hs, 0, "whi")
    flat("POD", q, hs, sh=.85); b = Wall((-9.6, 237), (-21.5, 185.5), (-.975, .225)); b.bar("POD", 0, b.L, 34, 70, .4, 2.6, "whi", 1.02); b.face("LED", 1.2, b.L - 1.2, 35.2, 68.8, 2.75, uvq=[(.003, .003), (.997, .003), (.997, .997), (.003, .997)]); box("POD", 20, 95, 185, 250, hs, hs + 11, "whi", "tnsew", .97); coll(-14, 105, 178, 262, -2, hs)


def footbridge():
    """over Bogyoke Road to the market: glass box with slanted bars, flat roof, long stairs behind the pavement"""
    k = "FBR"; a, b = np.array(P(389.6, 2.2)), np.array((34719.3, 43389.)); L = math.dist(a, b); t = (b - a) / L; s = np.array((-t[1], t[0])); y0, y1, y2, w = 51.4, 52.9, 63.0, 4.6; at = lambda x, d, y: (a[0] + t[0] * x + s[0] * d, y, a[1] + t[1] * x + s[1] * d); v = lambda r: [q / 1024 for q in K.ROW[r]]
    for y, up, r, sh, e in ((y0, False, "whi", .55, .5), (y1, True, "pla", .8, .3), (y2, False, "whi", .7, .9), (y2 + 1.3, True, "whi", .95, .9)): m = v(r); quad(k, at(0, -w - e, y), at(L, -w - e, y), at(L, w + e, y), at(0, w + e, y), (0, 1 if up else -1, 0), [(0, m[0]), (L / 48, m[0]), (L / 48, m[1]), (0, m[1])], g(sh))
    n = 12
    for d in (-1, 1):
        o = (s[0] * d, 0, s[1] * d); m = v("whi")
        for h0, h1, e in ((y0, y1 + .6, .5), (y2, y2 + 1.3, .9)): quad(k, at(0, d * (w + e), h1), at(L, d * (w + e), h1), at(L, d * (w + e), h0), at(0, d * (w + e), h0), o, [(0, m[0]), (L / 48, m[0]), (L / 48, m[0] + .03), (0, m[0] + .03)], g(1.))
        for i in range(n + 1): K.beam(k, at(L * i / n, d * w, y1), at(L * i / n, d * w, y2), .5, .5, "whi", .95, False)
        for i in range(2, n - 1): p, q = (y1 + .5, y2 - .3) if i % 2 else (y2 - .3, y1 + .5); K.beam(k, at(L * (i + .04) / n, d * w, p), at(L * (i + .96) / n, d * w, q), .4, .4, "whi", .9, False)
        K.beam(k, at(17, d * w, y1 + 3.6), at(L - 7, d * w, y1 + 3.6), .3, .3, "whi", .8, False); quad("GLR", at(17, d * (w - .35), y2), at(L - 7, d * (w - .35), y2), at(L - 7, d * (w - .35), y1 + .6), at(17, d * (w - .35), y1 + .6), o, [(0, 0)] * 4)
    for x in (L - 7,): K.box(k, (at(x, 0, 0)[0], 28, at(x, 0, 0)[2]), 4, y0 - 28, 2.6, 0, "gra", "nsew"); COLL.append([at(x, 0, 0)[0], 44, at(x, 0, 0)[2], 4, 20, 2.6, 0, 0])
    c = (a + b) / 2 ; COLL.append([c[0], y1 - .6, c[1], 9.2, 1.2, L, -math.atan2(s[1], s[0]), 0])
    for d in (-w, w): e = at((17 + L - 7) / 2, d, 0); COLL.append([e[0], y1 + 5, e[2], .4, 10, L - 24, -math.atan2(s[1], s[0]), 0])
    # stairs: south one runs east behind the pavement, north one runs east to the market side
    for x0, z0, x1, z1, yb in ((34720.6, 43485.0, 34762., 43486.1, 34.5), (34710.6, 43484.8, 34671., 43483.8, 34.95), (34724.4, 43392., 34764., 43393.5, 34.0)):
        n = 22; A, B = np.array((x0, z0)), np.array((x1, z1)); D = (B - A) / n; q = np.array((-D[1], D[0])); q = q / np.hypot(*q); r = (y1 - yb) / n; f = lambda i, e, y: (A[0] + D[0] * i + q[0] * e, y, A[1] + D[1] * i + q[1] * e); hw = 2.9; m = v("gra"); T = [(0, m[0]), (.2, m[0]), (.2, m[0] + .03), (0, m[0] + .03)]; ex = (D[0], 0, D[1])
        for i in range(n):
            y = y1 - r * (i + 1)
            if i < n - 1: quad(k, f(i, -hw, y), f(i, hw, y), f(i + 1, hw, y), f(i + 1, -hw, y), (0, 1, 0), T, g(.95))
            quad(k, f(i, -hw, y + r), f(i, hw, y + r), f(i, hw, y), f(i, -hw, y), ex, T, g(.7))
        for d in (-1, 1):
            e = d * (hw + .06); o = (q[0] * d, 0, q[1] * d); quad(k, f(0, e, y1 + 3.4), f(n, e, yb + 3.4), f(n, e, yb - 1.2), f(0, e, y1 - 2.4), o, [(0, m[0]), (1.3, m[0]), (1.3, m[0] + .02), (0, m[0] + .02)], g(1.)); quad(k, f(0, e, y1 + 3.4), f(n, e, yb + 3.4), f(n, e, yb - 1.2), f(0, e, y1 - 2.4), (-o[0], 0, -o[2]), [(0, m[0]), (1.3, m[0]), (1.3, m[0] + .02), (0, m[0] + .02)], g(.8))
            K.beam(k, f(0, e, y1 + 3.5), f(n, e, yb + 3.5), .5, .3, "whi", .9)
        quad(k, f(0, -hw, y1 - 2.4), f(n, -hw, yb - 1.2), f(n, hw, yb - 1.2), f(0, hw, y1 - 2.4), (0, -1, 0), [(0, m[0]), (1.3, m[0]), (1.3, m[1]), (0, m[1])], g(.5)); c = (A + B) / 2; Ls = math.dist(A, B); COLL.append([c[0], (y1 + yb) / 2 - .5, c[1], math.hypot(Ls, y1 - yb), 1., 5.8, -math.atan2(D[1], D[0]), -math.atan2(y1 - yb, Ls)])
    for z, h, x in ((43485., 0, 34719.8), (43484.8, 0, 34711.6), (43392., 1, 34722)): K.box(k, (x, y0 - .1, z), 7, y1 - y0 + .04, 5.6, 0, "whi", "tbnsew", .8)
    return [round(float(x), 1) for x in (*a, *b)]

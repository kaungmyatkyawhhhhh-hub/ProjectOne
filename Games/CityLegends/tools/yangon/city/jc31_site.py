"""jc31_site.py: the ground round Junction City: paving that meets the game's pavement at its own height, hotel drive, back lane, hedges in granite
planters, name wall on the corner, young trees, bollards, thin poles. The game's roads and pavements are read from work/road.pkl, roadtri.npz."""
import math, os, pickle
import numpy as np
from shapely.geometry import Polygon, Point, LineString, box as sbox
from shapely.ops import unary_union
import shapely
import jc31_spec as S, mc31_kit as K
from jc31_spec import Wall, R, box, flat, coll, letters, P, G, uv, COLL
from mc31_kit import g, quad
WK = os.path.join(S.MY, "work"); road = pickle.load(open(os.path.join(WK, "road.pkl"), "rb")); ALLR = unary_union([v.buffer(0) for v in road.values()])
_t = np.load(os.path.join(WK, "roadtri.npz")); _p = np.concatenate([_t[k].reshape(-1, 3) for k in _t.files if k[0] == "P"])
fr = lambda *q: Polygon([P(*c) for c in q])                                 # own frame -> world polygon
big = lambda p: max(getattr(p, "geoms", [p]), key=lambda s: s.area)
region = sbox(34264, 43461, 34836, 43772).difference(ALLR.buffer(.02, join_style=2)); region = max(getattr(region, "geoms", [region]), key=lambda s: s.area)
region = region.intersection(fr((-70, -40), (520, -40), (520, 232), (222, 232), (222, 264), (-70, 264))).buffer(-.6, join_style=2).buffer(.6, join_style=2).intersection(region); region = big(region)
_b = region.boundary; _s = {}
for x, y, z in _p:
    if y > 32.5 and _b.distance(Point(x, z)) < 1.2: k = (round(x), round(z)); _s[k] = max(_s.get(k, 0), y)
KEY = np.array([(x, z, y) for (x, z), y in _s.items()])


def y_of(x, z):
    """height of the paving: exactly the pavement's at its edge, smooth between"""
    d2 = (KEY[:, 0] - x) ** 2 + (KEY[:, 1] - z) ** 2; i = np.argsort(d2)[:14]; w = 1 / (d2[i] + .02) ** 1.3; return float((KEY[i, 2] * w).sum() / w.sum())


def slab(k, poly, dy, uvf, step=14., col=(255, 255, 255)):
    """paving over a polygon, bent to the ground: cut into cells so that it follows y_of"""
    a, b, c, d = poly.bounds
    for i in range(int((c - a) / 28) + 1):
        for j in range(int((d - b) / 28) + 1):
            q = poly.intersection(sbox(a + i * 28, b + j * 28, a + i * 28 + 28, b + j * 28 + 28))
            for p in getattr(q, "geoms", [q]):
                if p.geom_type == "Polygon" and p.area > .05: K.flat(k, shapely.segmentize(p, step), 0, True, uvf, col, lambda x, z: y_of(x, z) + dy)


pv = lambda x, z: (uv(x, z)[0] / 24, uv(x, z)[1] / 24)
asp = lambda x, z: (x / 48, .51 + .23 * abs(((z / 24) % 2) - 1))
SPOTS, PLAN = [], {}


def planter(p, hh=3.4, hedge=True, h=1.5, key="SIT"):
    """granite trough with a clipped hedge"""
    r = K.ring(p.exterior.coords[:-1]); c = p.centroid; y = min(y_of(*q) for q in r) - .3; top = y_of(c.x, c.y) + h; s = 0; SPOTS.append([round(v, 1) for v in p.bounds])
    i = K.ring(p.buffer(-.7, join_style=2).exterior.coords[:-1])
    def around(rg, y0, y1, v0, v1, uw, sh=1., side=1):
        s = 0.
        for a, b, _ in K.edges(rg): L = math.dist(a, b); n = K.out(a, b) * side; quad(key, (a[0], y1, a[1]), (b[0], y1, b[1]), (b[0], y0, b[1]), (a[0], y0, a[1]), (n[0], 0, n[1]), [(s, v0), (s + L / uw, v0), (s + L / uw, v1), (s, v1)], g(sh)); s += L / uw
    around(r, y, top, .128, .19, 32); K.flat(key, p.difference(Polygon(i)), top, True, lambda x, z: (x / 32, .158 + .02 * math.sin(z)), g(1.05))
    if hedge: around(i, top - .1, top + hh, .76, .99, 16, .92); K.flat(key, Polygon(i), top + hh, True, lambda x, z: (x / 16, .765 + .22 * abs(((z / 6) % 2) - 1)), g(1.12))
    else: K.flat(key, Polygon(i), top - .15, True, lambda x, z: (x / 16, .765 + .22 * abs(((z / 6) % 2) - 1)), g(.6))
    q = p.minimum_rotated_rectangle.exterior.coords; a, b, c2 = np.array(q[0]), np.array(q[1]), np.array(q[2]); m = (a + c2) / 2; COLL.append([m[0], top - .3 + hh / 2, m[1], math.dist(a, b), 2.4 + hh, math.dist(b, c2), -math.atan2(*(b - a)[::-1]), 0])


def tree(x, z, h=17., r=5.6, seed=0):
    """a young street tree: thin stem, forks, crown of leaf sprays"""
    q = np.random.default_rng(900 + seed); y = y_of(x, z); stem = lambda a, b, w: K.beam("POD", a, b, w, w, "gra", .55, False); f = (x + q.uniform(-.5, .5), y + h * .46, z + q.uniform(-.5, .5)); stem((x, y - .3, z), f, .62); c = np.array((x, y + h * .74, z)); m = K.mesh("LEA"); COLL.append([x, y + 4, z, 1.2, 8, 1.2, 0, 0])
    for i in range(4): t = 1.57 * i + q.uniform(0, 1); stem(f, (x + math.cos(t) * r * .55, y + h * q.uniform(.66, .8), z + math.sin(t) * r * .55), .3)
    for i in range(44):                                                       # leaves sit in loose clumps at the ends of the branches
        t = 1.257 * (i % 5) + seed; e = c + np.array((math.cos(t) * r * .55, h * (.03 + .09 * ((i % 5) % 2)), math.sin(t) * r * .55)); d = q.normal(size=3); d /= np.linalg.norm(d); p = e + d * (r * .5, h * .11, r * .5) * q.uniform(.5, 1.); n = d * (.6, 1, .6) + (0, .35, 0) + q.normal(0, .3, 3); n /= np.linalg.norm(n); a = np.cross(n, q.normal(size=3)); a /= np.linalg.norm(a); b = np.cross(n, a); s = r * q.uniform(.30, .46); quad("LEA", p - a * s + b * s, p + a * s + b * s, p + a * s - b * s, p - a * s - b * s, n, [(0, 0), (1, 0), (1, 1), (0, 1)])


def build():
    core = fr((40, 20), (394, 20), (394, 13), (470, 13), (470, 190), (232, 190), (112, 190), (112, 258), (-4, 258), (-4, 205), (24, 175), (24, 40)); T = region.difference(core)
    lane = fr((217.3, 197.6), (560, 197.6), (560, 217), (217.3, 217)).intersection(region); drive = fr((-32, 28), (-9, 28), (-9, 160), (-32, 160)).union(fr((-60, 160), (-9, 160), (-9, 184), (-60, 184))).union(fr((-60, 28), (-9, 28), (-9, 50), (-60, 50))).intersection(region)
    drive = big(drive.buffer(-5, join_style=1).buffer(5, join_style=1).intersection(region)); lane = big(lane); pave = T.difference(lane).difference(drive)
    slab("PAV", pave, 0., pv); slab("SIT", drive, 0., asp, col=g(1.08)); slab("SIT", lane, 0., asp, col=g(.95))
    er = K.ring(region.simplify(.2).exterior.coords[:-1])                      # a stone foot where the paving ends in free ground
    for a, b, _ in K.edges(er):
        m = Point((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        if ALLR.distance(m) > 1.5 and math.dist(a, b) > .5: n = K.out(a, b); L = math.dist(a, b) / 32; quad("SIT", (a[0], y_of(*a), a[1]), (b[0], y_of(*b), b[1]), (b[0], 26, b[1]), (a[0], 26, a[1]), (n[0], 0, n[1]), [(0, .13), (L, .13), (L, .245), (0, .245)], g(.9))
    # name wall in its hedge on the corner, in front of the screen
    c0, d, n = np.array(P(-15.5, 1.5)), np.array((.7071, -.7071)), np.array((-.7071, -.7071)); at = lambda a, b: tuple(c0 + d * a + n * b)
    planter(Polygon([at(-10, 2.0), at(10, 2.0), at(10, 6.2), at(-10, 6.2)]), 1.5, True, 1.2); y = y_of(*c0); K.box("SIT", (c0[0], y - .2, c0[1]), 16.5, 5.4, 1.8, math.atan2(d[1], d[0]), "gra", "tnsew"); m = K.M["SIT"]; m.U[-30:] = [(u, .128 + (v - S.K.ROW["gra"][0] / 1024) * .3) for u, v in m.U[-30:]]; COLL.append([c0[0], y + 2.6, c0[1], 16.5, 6, 1.8, -math.atan2(d[1], d[0]), 0])
    w = Wall((0, 0), (1, 0), (0, -1)); w.a = np.array(at(9, .9)); w.b = np.array(at(-9, .9)); w.L = 18; w.t = -d; w.n = n; letters("JUNCTION CITY", w, 9, y + 3.2 - G, 1.3, .2, "seguisb.ttf", "BLK")
    # clipped hedges along both streets, open where people walk in
    for u0, u1 in ((18, 40), (56, 66), (104, 124), (136, 160)): planter(fr((u0, -9.4), (u1, -9.4), (u1, -5.8), (u0, -5.8)), 2.8)
    for v0, v1 in ((56, 76), (80, 100), (104, 124), (128, 154)): planter(fr((-40, v0), (-34.5, v0), (-34.5, v1), (-40, v1)), 2.4)
    for i, v in enumerate((58, 74, 90, 114, 132, 150)): p = P(-37.2 if i % 2 else -37.6, v); tree(p[0], p[1], 17 + i % 3 * 1.6, 5.2, i)
    for i, (u, v) in enumerate(((27, -12.6), (74, -12.6), (130, -12.6), (166, -12.6))): p = P(u, v); tree(p[0], p[1], 18 + i % 2 * 2, 5., 40 + i)
    planter(fr((-37, 196), (-27, 196), (-24, 256), (-34, 256)).intersection(region), .2, False)
    for i, (u, v) in enumerate(((-32, 204), (-30, 222), (-29, 243))): p = P(u, v); tree(p[0], p[1], 19, 6, 20 + i)
    for i in range(12): p = P(-6.2, 34 + i * 11); y = y_of(*p); K.box("SIT", (p[0], y - .1, p[1]), .55, 3.1, .55, 0, "gra", "tnsew"); m = K.M["SIT"]; m.U[-30:] = [(.2, .26)] * 30
    for u, v in ((10, -12.4), (50, -12.4), (98, -12.4), (150, -12.4), (-24, 46)):                       # thin poles with cross bars
        p = P(u, v)
        if ALLR.buffer(.5).contains(Point(p)): print("pole on pavement", u, v); continue
        y = y_of(*p); K.beam("POD", (p[0], y - .2, p[1]), (p[0], y + 25, p[1]), .36, .36, "whi", .8, False)
        for h, l in ((13, 2.6), (15, 2.), (17, 1.4)): K.beam("POD", (p[0] - l, y + h, p[1]), (p[0] + l, y + h, p[1]), .18, .18, "whi", .8, False)
        COLL.append([p[0], y + 5, p[1], .8, 10, .8, 0, 0])
    # back lane: cream wall and red-white kerb on its south side, as in the photo of 17 June 2022
    a, b = P(219, 217.6), P(484, 217.6); m = 8
    for i in range(m):
        p, q = [tuple(np.array(a) + (np.array(b) - a) * (i + e) / m) for e in (0, 1)]; yp, yq = y_of(*p), y_of(*q)
        for o, d2, h in ((1, 0, 9.), (-1, 1., 9.)): x = (S.E2 * d2); quad("SIT", (p[0] + x[0], yp + h, p[1] + x[1]), (q[0] + x[0], yq + h, q[1] + x[1]), (q[0] + x[0], yq - .5, q[1] + x[1]), (p[0] + x[0], yp - .5, p[1] + x[1]), (-S.E2[0] * o, 0, -S.E2[1] * o), [(i, .135), (i + 1, .135), (i + 1, .24), (i, .24)], g(1.2))
        x = S.E2; quad("SIT", (p[0], yp + 9, p[1]), (q[0], yq + 9, q[1]), (q[0] + x[0], yq + 9, q[1] + x[1]), (p[0] + x[0], yp + 9, p[1] + x[1]), (0, 1, 0), [(i, .14), (i + 1, .14), (i + 1, .15), (i, .15)], g(1.2))
        x = -S.E2 * 1.3; L = math.dist(p, q) / 32; quad("SIT", (p[0] + x[0], yp + .6, p[1] + x[1]), (q[0] + x[0], yq + .6, q[1] + x[1]), (q[0] + x[0], yq - .3, q[1] + x[1]), (p[0] + x[0], yp - .3, p[1] + x[1]), (x[0], 0, x[1]), [(i * L, .005), (i * L + L, .005), (i * L + L, .12), (i * L, .12)]); quad("SIT", (p[0] + x[0], yp + .6, p[1] + x[1]), (q[0] + x[0], yq + .6, q[1] + x[1]), (q[0], yq + .6, q[1]), (p[0], yp + .6, p[1]), (0, 1, 0), [(i * L, .02), (i * L + L, .02), (i * L + L, .1), (i * L, .1)])
    c = (np.array(a) + b) / 2 + S.E2 * .5; COLL.append([c[0], y_of(*c) + 4, c[1], math.dist(a, b), 10, 1, -S.YAW, 0])
    f = lambda p: [[[round(x, 2), round(z, 2)] for x, z in q.exterior.coords] for q in getattr(p.simplify(.1), "geoms", [p.simplify(.1)]) if q.geom_type == "Polygon" and q.area > 4]
    hs = [round(y_of(*p), 2) for p in (P(-30, 0), P(100, -12), P(300, -10), P(480, -8), P(-30, 150), P(300, 207), P(500, 207))]; print("paving heights", hs)
    import jc31_floor; fl = jc31_floor.boxes(T); print("floor boxes", len(fl))
    keep = [[34283, 43478, 34325, 43757], [34325, 43482, 34822, 43500], [34540, 43684, 34818, 43711]]
    return dict(floor=fl, keep=keep, outline=f(region), pave=f(pave), drive=f(drive), lane=f(lane), spots=SPOTS, heights=[[round(float(v), 2) for v in k] for k in KEY[::max(1, len(KEY) // 60)]])

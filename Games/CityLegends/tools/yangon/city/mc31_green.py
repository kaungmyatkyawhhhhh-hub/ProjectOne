"""mc31_green.py: palms, shrubs, parasols for myanmar_centre31 (one picture: plants.png of the City Hall front)"""
import math, random
import numpy as np, shapely
from shapely.geometry import Point
import mc31_kit as K
from mc31_kit import quad, tri, g
import chfront30_plants as CP
RND = random.Random(31); _cache = {}
uv = lambda x, y: (x / 1024, y / 1024)


def put(src, x, y, z, s, yaw, key="PLT"):
    m = K.mesh(key); c, d = math.cos(yaw), math.sin(yaw); P, N = np.array(src.P), np.array(src.N); f = lambda A, t: np.stack([A[:, 0] * c - A[:, 2] * d, A[:, 1], A[:, 0] * d + A[:, 2] * c], 1) * t; Q = f(P, s) + (x, y, z); i = len(m.P)
    m.P += [tuple(p) for p in Q.tolist()]; m.N += [tuple(p) for p in f(N, 1).tolist()]; m.U += list(src.U); m.C += list(src.C); m.T += [t + i for t in src.T]


def palm(x, y, z, s=1., tall=False, key="PLT"):
    k = ("t" if tall else "y") + str(RND.randrange(2))
    if k not in _cache: _cache[k] = CP.palm(tall, 3 + int(k[1]) * 5)
    put(_cache[k], x, y - .1, z, s, RND.uniform(0, 6.28), key)


def bush(x, y, z, w, h, key="PLT"):
    """a loose shrub: a low closed body and leaf sprays round it"""
    n = 6; ph = RND.uniform(0, 6.28); mid = np.array((x, y + h * .35, z)); rr = [w * .5 * RND.uniform(.8, 1.1) for _ in range(n)]; lo = [(x + math.cos(ph + 6.2832 * i / n) * rr[i], y - .05, z + math.sin(ph + 6.2832 * i / n) * rr[i]) for i in range(n)]; hi = [(x + (p[0] - x) * .72, y + h * RND.uniform(.62, .82), z + (p[2] - z) * .72) for p in lo]; top = (x, y + h * .9, z); u0 = RND.random()
    for i in range(n):
        j = (i + 1) % n; o = np.array(((lo[i][0] + lo[j][0]) / 2 - x, .25 * w, (lo[i][2] + lo[j][2]) / 2 - z)); a, b = (u0 + i / n * .5) * 1024, (u0 + (i + 1) / n * .5) * 1024
        quad(key, hi[i], hi[j], lo[j], lo[i], o, [uv(a, 470), uv(b, 470), uv(b, 604), uv(a, 604)]); tri(key, hi[i], hi[j], top, (0, 1, 0), [uv(a, 440), uv(b, 440), uv((a + b) / 2, 380)])
    for i in range(5):
        t = ph + 1.3 * i; c = np.array((x + math.cos(t) * w * .42, y + h * RND.uniform(.55, .95), z + math.sin(t) * w * .42)); o = np.array((math.cos(t), .7, math.sin(t))); o /= np.linalg.norm(o); r = np.cross((0, 1, 0), o); r /= np.linalg.norm(r); v = np.cross(o, r); s = w * .3; q = RND.randrange(5) * 204
        p = [c - r * s + v * s, c + r * s + v * s, c + r * s - v * s, c - r * s - v * s]; quad(key, *p, o, [uv(q + 2, 634), uv(q + 190, 634), uv(q + 190, 822), uv(q + 2, 822)]); quad(key, *p, -o, [uv(q + 2, 634), uv(q + 190, 634), uv(q + 190, 822), uv(q + 2, 822)])


def block(P, y, h, key="PLS"):
    """(round 2) a closed, joined hedge: leafy sides and an uneven top. y = foot, a number or f(x, z)"""
    f = y if callable(y) else (lambda x, z: y); r0 = lambda x, z: math.sin(x * .9 + z * .43) * .16 + math.sin(z * 1.7 - x * .31) * .10; t = lambda x, z: f(x, z) + h * (1 + r0(x, z)); w = 1 / 14.
    for p in getattr(P, "geoms", [P]):
        if p.is_empty or p.geom_type != "Polygon" or p.area < .8: continue
        p = shapely.segmentize(p.simplify(.25), 5.); q = p.buffer(-.22, join_style=2); q = q if q.geom_type == "Polygon" and not q.is_empty else p
        for a in shapely.constrained_delaunay_triangles(q if q.area > .5 else p).geoms: c = a.exterior.coords[:3]; tri(key, *[(x, t(x, z), z) for x, z in c], (0, 1, 0), [(x * w, .385 + (z * w * .24) % 1 * 0 + (math.sin(z * .55) * .5 + .5) * .16) for x, z in c])
        for e in [p.exterior] + list(p.interiors):
            r = K.ring(e.coords[:-1]); s = 1 if e is p.exterior else -1; u = 0
            for a, b, _ in K.edges(r):
                n = K.out(a, b) * s; L = math.dist(a, b) * w; m = lambda v: (v[0] - n[0] * .22, t(*v), v[1] - n[1] * .22); quad(key, m(a), m(b), (b[0], f(*b) - .2, b[1]), (a[0], f(*a) - .2, a[1]), (n[0], .1, n[1]), [(u, .42), (u + L, .42), (u + L, .60), (u, .60)]); u += L


def cover(P, y, key="PLS"):
    """low dark ground cover over the whole bed"""
    for p in getattr(P, "geoms", [P]):
        if p.geom_type == "Polygon" and p.area > .5: K.strips(key, shapely.segmentize(p, 8), 0, 6.5, .405, .53, 26., y_of=y if callable(y) else (lambda x, z: y))


def shrubs(poly, y, h, n, key="PLS", y_of=None):
    """beds of the first round: now one joined hedge along the edge, or the whole bed when it is narrow"""
    f = y_of or y; h = min(h, 2.5) * .9
    for p in getattr(poly, "geoms", [poly]):
        if p.is_empty or p.geom_type != "Polygon": continue
        q = p.buffer(-.25)
        if q.is_empty: continue
        wide = not p.buffer(-2.6).is_empty; block(q.difference(q.buffer(-1.9)) if wide else q, f, h)


def parasol(x, y, z, r=3.6):
    top = (x, y + 8.6, z); n = 8; P = [(x + math.cos(6.2832 * i / n) * r, y + 7.1, z + math.sin(6.2832 * i / n) * r) for i in range(n)]
    for i in range(n):
        a, b = P[i], P[(i + 1) % n]; o = (a[0] + b[0] - 2 * x, 3, a[2] + b[2] - 2 * z); tri("HTL", a, b, top, o, [(0, .7), (.05, .7), (.02, .52)], g(.97 if i % 2 else .9)); tri("HTL", a, b, top, (-o[0], -3, -o[2]), [(0, .7), (.05, .7), (.02, .52)], g(.6))
    K.beam("HTL", (x, y, z), (x, y + 8.4, z), .22, .22, "whi", .7, False)

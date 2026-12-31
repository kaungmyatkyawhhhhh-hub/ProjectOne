"""mc31_green.py: palms, shrubs, parasols for myanmar_centre31 (one picture: plants.png of the City Hall front)"""
import math, random
import numpy as np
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


def shrubs(poly, y, h, n, key="PLT", y_of=None):
    if poly.is_empty: return
    done, tries = [], 0; a, b, c, d = poly.bounds
    while len(done) < n and tries < n * 60:
        tries += 1; x, z = RND.uniform(a, c), RND.uniform(b, d); w = h * RND.uniform(1.1, 1.7)
        if not poly.buffer(-min(w * .3, .8)).contains(Point(x, z)) or any(math.hypot(x - p, z - q) < w * .75 for p, q in done): continue
        done.append((x, z)); bush(x, (y_of(x, z) if y_of else y), z, w, h * RND.uniform(.75, 1.15), key)


def parasol(x, y, z, r=3.6):
    top = (x, y + 8.6, z); n = 8; P = [(x + math.cos(6.2832 * i / n) * r, y + 7.1, z + math.sin(6.2832 * i / n) * r) for i in range(n)]
    for i in range(n):
        a, b = P[i], P[(i + 1) % n]; o = (a[0] + b[0] - 2 * x, 3, a[2] + b[2] - 2 * z); tri("HTL", a, b, top, o, [(0, .7), (.05, .7), (.02, .52)], g(.97 if i % 2 else .9)); tri("HTL", a, b, top, (-o[0], -3, -o[2]), [(0, .7), (.05, .7), (.02, .52)], g(.6))
    K.beam("HTL", (x, y, z), (x, y + 8.4, z), .22, .22, "whi", .7, False)

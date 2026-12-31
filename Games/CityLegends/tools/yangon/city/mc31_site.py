"""mc31_site.py: the ground pieces: round platform with pools and timber decks, planters, P totem, flagpoles, booth, hotel garden and pond.
Every piece is cut to the site's own paving (work/hm.npz: 3 = site paving), never on a road (1), free pavement (2) or drive (4)."""
import math, os
import numpy as np, cv2
from shapely.geometry import Polygon, LineString, Point, box as sbox
import shapely
import mc31_spec as S, mc31_kit as K, mc31_green as G
from mc31_kit import g, quad, tri, ring, out, edges, wall, flat, box, beam, band
_d = np.load(os.path.join(S.ROOT, "build/swarm31/plaza_melia/work/hm.npz")); KIND, HM = _d["K"], _d["H"]
def _poly(mask):
    c, h = cv2.findContours(mask.astype(np.uint8), cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE); P = [Polygon([(34560 + p[0][0] / 2 + .25, 27020 + p[0][1] / 2 + .25) for p in q]).buffer(0) if len(q) > 2 else Polygon() for q in c]; o = shapely.union_all([p for p, k in zip(P, h[0]) if k[3] < 0]); return o.difference(shapely.union_all([p for p, k in zip(P, h[0]) if k[3] >= 0]))
FREE = _poly(KIND == 3).buffer(-1.2).simplify(.4)
import mc31b_use as U
GY = lambda x, z: max(S.PLANE(x, z) + .07, float(U.F(x, z)))                                    # paving that lies there now
COLL = []                                                                 # x, y, z, sx, sy, sz, yaw: invisible boxes
SPOTS = []                                                                # x0, z0, x1, z1 of every new ground piece
WC = lambda c: tuple(int(255 * v) for v in c)


def big(p): return max(getattr(p, "geoms", [p]), key=lambda s: s.area)
def spot(p): b = p.bounds; SPOTS.append([round(v, 1) for v in b])


def slab(k, P, dy, h, uv, col=(255, 255, 255), side="SIT", row=(.375, .5), vh=None, sidecol=(255, 255, 255)):
    """a flat piece lying on the sloping site: top at paving + dy + h, sides down into the paving"""
    P = shapely.segmentize(P, 14) if P.length > 60 else P
    flat(k, P, 0, True, uv, col, lambda x, z: GY(x, z) + dy + h)
    for q in [big(P).exterior] + list(big(P).interiors):
        r = ring(q.coords[:-1]); u = 0; ho = q is not big(P).exterior
        for a, b, _ in edges(r):
            n = out(a, b) * (-1 if ho else 1); L = math.dist(a, b); t = lambda p, d: (p[0], GY(*p) + d, p[1]); quad(side, t(a, dy + h), t(b, dy + h), t(b, -.4), t(a, -.4), (n[0], 0, n[1]), [(u, row[0]), (u + L / 24, row[0]), (u + L / 24, row[1]), (u, row[1])], sidecol); u += L / 24


def fence(P, h):
    """collision along the wall of a planter or pond"""
    for a, b, _ in edges(ring(P.simplify(1.2).exterior.coords[:-1])):
        m = (np.array(a) + b) / 2; L = math.dist(a, b)
        if L > 1.5: COLL.append([round(float(v), 2) for v in (m[0], GY(*m) + h / 2 - .5, m[1], L, h + 1, .8, -math.atan2(b[1] - a[1], b[0] - a[0]))])


def sector(c, r0, r1, a0, a1, n=20):
    t = np.linspace(a0, a1, n); return Polygon([(c[0] + r1 * math.cos(v), c[1] + r1 * math.sin(v)) for v in t] + [(c[0] + r0 * math.cos(v), c[1] + r0 * math.sin(v)) for v in t[::-1]])


def polar(k, c, r0, r1, a0, a1, dy, n, rows=1, col=(255, 255, 255)):
    """paving laid in rings"""
    t = np.linspace(a0, a1, n + 1); R = np.linspace(r0, r1, rows + 1); p = lambda r, v: (c[0] + r * math.cos(v), GY(c[0] + r * math.cos(v), c[1] + r * math.sin(v)) + dy, c[1] + r * math.sin(v))
    for j in range(rows):
        m = max((R[j] + R[j + 1]) / 2, 6) / 24
        for i in range(n): quad(k, p(R[j + 1], t[i]), p(R[j + 1], t[i + 1]), p(R[j], t[i + 1]), p(R[j], t[i]), (0, 1, 0), [(t[i] * m, R[j + 1] / 24), (t[i + 1] * m, R[j + 1] / 24), (t[i + 1] * m, R[j] / 24), (t[i] * m, R[j] / 24)], col)


def platform():
    c = S.PC; f = math.atan2(S.PF[1], S.PF[0]); D = math.radians; W = (255, 252, 246)
    polar("PAV", c, 0.01, 29.4, -math.pi, math.pi, .16, 48, 6, (236, 228, 218)); polar("PAV", c, 39.6, 46.2, f - D(84), f + D(84), .16, 24, 1, (214, 208, 200))
    arcs = [(-78, -36), (-24, 24), (36, 78)]                              # three pools, two decks between them
    for a, b in arcs:
        P = sector(c, 30.2, 38.4, f + D(a), f + D(b), 14); rim = P.buffer(.9, join_style=2).difference(P); slab("SIT", rim, 0, 1.05, lambda x, z: (x / 24, .382), (255, 255, 250), row=(.376, .388)); flat("WAT", P, 0, True, col=(74, 104, 98), y_of=lambda x, z: GY(x, z) + .45)
    for a in (-30, 30):                                                   # timber decks run out from the platform
        v = f + D(a); d = np.array((math.cos(v), math.sin(v))); e = np.array((-d[1], d[0])); hw = 2.75; P = Polygon([tuple(c + d * r + e * s) for r, s in ((29.6, -hw + .55), (40.2, -hw), (40.2, hw), (29.6, hw - .55))])
        slab("SIT", P, 0, .82, lambda x, z, e=e, d=d: (np.dot((x - c[0], z - c[1]), e) / 24, .01 + (np.dot((x - c[0], z - c[1]), d) - 28) / 13 * .22), W, row=(.01, .03))
    seg = 14; t = np.linspace(f - D(38), f + D(30), seg + 1)              # the long curved bench
    for i in range(seg):
        q = [sector(c, 42.6, 44.6, t[i], t[i + 1], 2)][0]; r = ring(q.exterior.coords[:-1]); m = np.array(q.centroid.coords[0]); y = GY(*m)
        flat("SIT", q, y + 1.55, uv=lambda x, z: ((x + z) / 24, .02 + (math.hypot(x - c[0], z - c[1]) - 42.5) / 2.2 * .045), col=(200, 184, 170)); flat("SIT", q, y + 1.25, False, uv=lambda x, z: (x / 24, .1), col=(120, 110, 100))
        for a, b, _ in edges(r): n = out(a, b); quad("SIT", (a[0], y + 1.55, a[1]), (b[0], y + 1.55, b[1]), (b[0], y + 1.25, b[1]), (a[0], y + 1.25, a[1]), (n[0], 0, n[1]), [(0, .06), (.2, .06), (.2, .07), (0, .07)], (150, 135, 122))
        if i % 2 == 0:
            for r_ in (42.9, 44.3): p = c + np.array((math.cos(t[i]), math.sin(t[i]))) * r_; beam("SIT", (p[0], y - .1, p[1]), (p[0], y + 1.3, p[1]), .22, .22, "blk", .25, False)
    for s in (-1, 1):                                                     # two thin tiled troughs on the mall side
        P = sector(c, 34, 36.6, f + math.pi + s * D(14), f + math.pi + s * D(52), 9); P = P if P.exterior.is_ccw else P.reverse(); rim = P.buffer(.8, join_style=2).difference(P); slab("SIT", rim, 0, 1.3, lambda x, z: (x / 24, .39), row=(.255, .32)); flat("WAT", P, 0, True, col=(74, 104, 98), y_of=lambda x, z: GY(x, z) + .8)
    z = FREE.intersection(sector(c, 47, 58, f - D(66), f + D(66), 24))    # white setts between platform and pavement
    if not z.is_empty: K.strips("SIT", big(z), 0, 3., .752, .873, 24., W, lambda x, z: GY(x, z) + .16, f + math.pi / 2)
    spot(Point(c).buffer(47))


def planter(P, h=1.7, n=14, high=2.4, key="PLS"):
    P = big(P.intersection(FREE)); P = P.simplify(.3)
    if P.area < 12: print("planter dropped", P.bounds); return None
    W = P.difference(P.buffer(-.7, join_style=2)); slab("SIT", W, 0, h, lambda x, z: ((x + z) / 24, .38), (255, 250, 240)); I = P.buffer(-.68, join_style=2)
    if I.is_empty: return P
    K.strips("SIT", I, 0, 5., .885, .99, 48., y_of=lambda x, z: GY(x, z) + h - .25); G.shrubs(big(I), 0, high, n, key, lambda x, z: GY(x, z) + h - .4); spot(P); fence(P, h + .6); return P


def mall_strip():
    line = lambda z, d: S.WM + S.WT * ((z - S.WM[1]) / S.WT[1]) + S.WN * d
    quad4 = lambda z0, z1, d0, d1: Polygon([tuple(line(z0, d0)), tuple(line(z1, d0)), tuple(line(z1, d1)), tuple(line(z0, d1))])
    planter(quad4(27424, 27488, 9, 14.5), 1.6, 16); planter(quad4(27432, 27484, 24.5, 29), 1.5, 12, 2.)
    p = planter(Polygon([(34624, 27626), (34629, 27620), (34640, 27621), (34646, 27632), (34641, 27676), (34616, 27682), (34616, 27660)]), 1.9, 20, 2.6)
    x, z = 34631., 27626.; y = GY(x, z) + 1.6; yaw = 0.12; COLL.append([x, y + 3, z, 2, 6, .6, -.12])                     # the steel P totem, no letters but P and an arrow
    box("LET", (x, y, z), 2.0, 5.9, .55, yaw, "whi", "tnsew"); m = K.M["LET"]; m.C[-30:] = [(168, 170, 170)] * 30; ca, sa = math.cos(yaw), math.sin(yaw); R = (228, 74, 30)
    for s in (-1, 1):
        q = lambda u, v, s=s: (x + ca * u * s - sa * s * .3, y + v, z + sa * u * s + ca * s * .3)
        for a, b, c_, d in ((-.42, -.2, 4.1, 5.5), (-.2, .36, 5.28, 5.5), (-.2, .36, 4.6, 4.82), (.16, .38, 4.82, 5.28), (-.45, .45, 3.42, 3.56)): quad("LET", q(a, d), q(b, d), q(b, c_), q(a, c_), (-sa * s, 0, ca * s), [(0, 0)] * 4, R)
        tri("LET", q(-.75, 3.49), q(-.3, 3.85), q(-.3, 3.13), (-sa * s, 0, ca * s), col=R)
        n = 10
        for i in range(n): u = [2 * math.pi * (i + e) / n for e in (0, 1)]; tri("LET", q(0, 2.3), q(.46 * math.cos(u[0]), 2.3 + .46 * math.sin(u[0])), q(.46 * math.cos(u[1]), 2.3 + .46 * math.sin(u[1])), (-sa * s, 0, ca * s), col=R)


def build():
    import mc31b_site as B
    platform(); mall_strip(); b = B.build(); return dict(spots=SPOTS, coll=COLL + b["coll"], floor=b["floor"], ramps=b["ramps"], trees=b["trees"])

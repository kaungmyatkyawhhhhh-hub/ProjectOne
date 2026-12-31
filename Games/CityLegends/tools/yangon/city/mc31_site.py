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
GY = lambda x, z: S.PLANE(x, z) + .07                                     # paving that lies there now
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


def edge_step():
    """closes the 2 stud slot between the free pavement and the site's paving, 1.1 studs higher: a sloping granite edge"""
    L = []
    for z in range(27240, 27702, 11):
        j = int((z - 27020) * 2); r = KIND[j]; hit = None
        for i in range(40, 300):
            if r[i] == 2 and r[i + 1] == 0:
                e = next((e for e in range(i + 1, i + 9) if r[e] == 3), None)
                if e: hit = ((34560 + (i + 1) / 2 - .1, HM[j, i] + .03, z), (34560 + e / 2 + .5, HM[j, e] + .06, z)); break
        L.append(hit)
    for a, b in zip(L, L[1:]):
        if a and b and abs(a[0][0] - b[0][0]) < 4: quad("SIT", a[0], a[1], b[1], b[0], (-.3, 1, 0), [(a[0][2] / 24, .386), (a[0][2] / 24, .377), (b[0][2] / 24, .377), (b[0][2] / 24, .386)], (236, 230, 220))
    print("edge step rows", sum(h is not None for h in L), "of", len(L))


def mall_strip():
    edge_step()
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


def hotel():
    a, b = np.array((34616.5, 27694.)), np.array((34610., 27746.)); d = (b - a) / np.hypot(*(b - a)); e = np.array((-d[1], d[0]))      # 17 bare flagpoles in a low planter
    planter(Polygon([tuple(a - d * 2 + e * 1.8), tuple(b + d * 2 + e * 1.8), tuple(b + d * 2 - e * 1.8), tuple(a - d * 2 - e * 1.8)]), 1.4, 14, 1.3)
    for i in range(17):
        p = a + (b - a) * i / 16; y = GY(*p) + 1.; beam("LET", (p[0], y, p[1]), (p[0], y + 21, p[1]), .28, .28, "whi", .9); K.M["LET"].C[-36:] = [(206, 208, 208)] * 36
    c = np.array((34613., 27765.)); y = GY(*c)                            # booth: dark tiled hip roof, yellow and black kerb
    P = Polygon([tuple(c + d * u + e * v) for u, v in ((-5.2, -3.6), (5.2, -3.6), (5.2, 3.6), (-5.2, 3.6))]); assert FREE.contains(P), "booth"; slab("SIT", P, 0, .55, lambda x, z: (x / 24, .92), (150, 146, 140), row=(.63, .745)); yaw = math.atan2(d[1], d[0]); spot(P); COLL.append([float(c[0]), y + 5, float(c[1]), 6.6, 10, 4.8, -yaw]); COLL.append([float(c[0]), y + .2, float(c[1]), 10.4, .7, 7.2, -yaw])
    box("HTL", (c[0], y + .5, c[1]), 6.4, 3.1, 4.6, yaw, "whi", "nsew"); box("HTL", (c[0], y + 7.7, c[1]), 6.6, 1.2, 4.8, yaw, "whi", "nsewb"); q = lambda u, v, h: (c[0] + d[0] * u + e[0] * v, y + h, c[1] + d[1] * u + e[1] * v)
    for (u0, v0, u1, v1) in ((-3.1, -2.2, 3.1, -2.2), (3.1, -2.2, 3.1, 2.2), (3.1, 2.2, -3.1, 2.2), (-3.1, 2.2, -3.1, -2.2)):
        n = np.subtract(q((u0 + u1) / 2, (v0 + v1) / 2, 0), q(0, 0, 0)); L = math.hypot(u1 - u0, v1 - v0); quad("GLP", q(u0, v0, 7.8), q(u1, v1, 7.8), q(u1, v1, 3.5), q(u0, v0, 3.5), n, [(0, .5), (L / 20, .5), (L / 20, .74), (0, .74)]); beam("HTL", q(u0, v0, 3.5), q(u0, v0, 7.8), .4, .4, "whi", .9, False)
    E = [(-5.2, -4.2), (5.2, -4.2), (5.2, 4.2), (-5.2, 4.2)]; T = [(-1.6, 0), (1.6, 0)]; H = 11.4
    for (p0, p1, t0, t1) in ((E[0], E[1], T[0], T[1]), (E[2], E[3], T[1], T[0])): n = np.subtract(q(*((np.add(p0, p1)) / 2), 0), q(0, 0, 0)) + (0, 3, 0); quad("HTL", q(*p0, 8.7), q(*p1, 8.7), q(*t1, H), q(*t0, H), n, [(0, .86), (.26, .86), (.2, .76), (.05, .76)], g(1.))
    for (p0, p1, t0) in ((E[1], E[2], T[1]), (E[3], E[0], T[0])): n = np.subtract(q(*((np.add(p0, p1)) / 2), 0), q(0, 0, 0)) + (0, 3, 0); tri("HTL", q(*p0, 8.7), q(*p1, 8.7), q(*t0, H), n, [(0, .86), (.2, .86), (.1, .76)])
    quad("HTL", *[q(*p, 8.7) for p in E], (0, -1, 0), [(0, .52), (.1, .52), (.1, .6), (0, .6)], g(.7))
    F = np.array((34670., 27748.)); pond = shapely.affinity.rotate(shapely.affinity.scale(Point(F).buffer(1, 7), 6.2, 12.5), 10); bed = big(shapely.affinity.scale(pond, 1.75, 1.5).intersection(FREE).intersection(Polygon(S.S1).buffer(400).difference(Polygon(S.S1).buffer(3.2)))); rim = pond.buffer(.8).difference(pond)      # pond and palms north of the drop-off
    if bed.contains(pond.buffer(1)):
        slab("SIT", bed.difference(pond.buffer(.75)), 0, 1.1, lambda x, z: (x / 48, .89 + (z - bed.bounds[1]) / 60 * .1)); slab("SIT", rim, 0, 1.45, lambda x, z: (x / 24, .39), row=(.255, .3)); flat("WAT", pond, 0, True, col=(74, 122, 104), y_of=lambda x, z: GY(x, z) + .6); G.shrubs(bed.difference(pond.buffer(1.6)).buffer(-.6), 0, 1.9, 22, "PLS", lambda x, z: GY(x, z) + 1.); spot(bed); fence(bed, 1.5)
    else: print("pond does not fit", bed.bounds)
    w = lambda z, o: S.west(z) - o; bed = planter(Polygon([(w(27826, 6), 27826), (34642, 27829), (34636, 27838), (34633, 27868), (34630, 27900), (34627, 27930), (w(27930, 6), 27930)]), 1.8, 34, 3.4)
    for x, z in ((34640, 27846), (34636, 27872), (34634, 27898), (34632, 27922), (34656, 27834), (34657, 27751), (34678, 27729)):
        if (bed and bed.contains(Point(x, z))) or z < 27800: G.palm(x, GY(x, z) + 1., z, 1.05, False, "PLM") if FREE.contains(Point(x, z)) else print("palm off", x, z)


def build():
    platform(); mall_strip(); hotel(); return dict(spots=SPOTS, coll=COLL)

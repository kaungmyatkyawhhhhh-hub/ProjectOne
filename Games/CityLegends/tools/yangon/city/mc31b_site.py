"""mc31b_site.py (round 2): the hotel's stone floor, three kerbed islands with hedges, pond, booth, lobby steps, drain lines, night strings.
Replaces mc31_site.hotel(). Heights from mc31b_use.F. Photos: 29 (from above), 19, 33, 34."""
import math
import numpy as np, shapely
from shapely.geometry import Polygon, Point, LineString, box as sbox
from scipy.spatial import Delaunay
import mc31_spec as S, mc31_kit as K, mc31_green as G, mc31b_use as U
from mc31_kit import g, quad, tri, ring, out, edges, wall, flat, box, beam
F = lambda x, z: float(U.F(x, z)); W = (255, 252, 246); KH = .62
D_ = np.array((-.145, .989)); D_ /= np.hypot(*D_); E_ = np.array((D_[1], -D_[0]))     # along the road, away from it
TREES, COLL = [], []


def drape(k, P, dy, uv, col=W, grid=9., seg=6.):
    """a sheet that follows the floor"""
    for p in getattr(P, "geoms", [P]):
        if p.is_empty or p.area < .3: continue
        p = shapely.segmentize(p, seg); x0, z0, x1, z1 = p.bounds; X, Z = np.meshgrid(np.arange(x0 + grid / 2, x1, grid), np.arange(z0 + grid / 2, z1, grid)); I = np.stack([X.ravel(), Z.ravel()], 1); I = I[shapely.contains_xy(p.buffer(-grid * .4), I[:, 0], I[:, 1])]
        if grid == 8:                                          # closer points where the floor bends (over the old kerbs)
            X, Z = [v.ravel() for v in np.meshgrid(np.arange(x0 + 1, x1, 2.5), np.arange(z0 + 1, z1, 2.5))]; b = np.abs(U.F(X + 4, Z) + U.F(X - 4, Z) + U.F(X, Z + 4) + U.F(X, Z - 4) - 4 * U.F(X, Z)) > .16; J = np.stack([X, Z], 1)[b]; J = J[shapely.contains_xy(p.buffer(-1), J[:, 0], J[:, 1])]; I = np.concatenate([J, I[[not len(J) or np.hypot(*(J - q).T).min() > 3 for q in I]]])
        for t in shapely.constrained_delaunay_triangles(p).geoms if not len(I) else tiles(p, I):
            c = list(t.exterior.coords[:3]) if hasattr(t, "exterior") else t; tri(k, *[(x, F(x, z) + dy, z) for x, z in c], (0, 1, 0), [uv(x, z) for x, z in c], col)


def tiles(p, I):
    """triangles over the edge points and the grid points, kept inside"""
    C = np.concatenate([np.array(r.coords[:-1]) for r in [p.exterior] + list(p.interiors)] + [I]); T = C[Delaunay(C).simplices]; m = T.mean(1); q = p.buffer(.05); whole = shapely.contains(q, shapely.polygons(T)); o = [t.tolist() for t in T[whole]]
    for t in T[~whole & shapely.intersects(p, shapely.polygons(T))]:
        c = Polygon(t).intersection(p)
        for v in getattr(c, "geoms", [c]):
            if v.geom_type == "Polygon" and v.area > .02: o += [list(w.exterior.coords[:3]) for w in shapely.constrained_delaunay_triangles(v).geoms]
    return o


def skirt(P, k="PAV"):
    for r in [P.exterior] + list(P.interiors):
        q = ring(r.coords[:-1]); s = 1 if r is P.exterior else -1
        for a, b, _ in edges(q):
            n = out(a, b) * s; L = math.dist(a, b) / 24; quad(k, (a[0], F(*a), a[1]), (b[0], F(*b), b[1]), (b[0], F(*b) - 1.3, b[1]), (a[0], F(*a) - 1.3, a[1]), (n[0], 0, n[1]), [(0, 0), (L, 0), (L, .054), (0, .054)], (214, 208, 200))


def floor():
    uv = lambda x, z: ((x * E_[0] + z * E_[1]) / 24, (x * D_[0] + z * D_[1]) / 24); steps = sbox(34660, 27770, 34690, 27812)
    drape("PAV", U.FLOOR.difference(sbox(34560, 27500, 34860, 27640)), 0, uv, W, 8, 5); drape("PAV", U.FLOOR.intersection(sbox(34560, 27500, 34860, 27640)), 0, uv, W, 16, 9); skirt(U.REGION.simplify(.4))
    for a, b in (((34644, 27700), (34630, 27800)), ((34603, 27782), (34603, 27796)), ((34640, 27684), (34690, 27664))):      # dark drain lines
        drape("SIT", LineString([a, b]).buffer(.3, cap_style=2).intersection(U.FLOOR), .05, lambda x, z: ((x + z) / 24, .94), (150, 170, 205), 50, 9)


def kerb(P, h=KH, w=.55):
    """stone kerb round an island, h over the floor"""
    I = P.buffer(-w, join_style=1).simplify(.15); top = max(getattr(P.difference(I), "geoms", [P.difference(I)]), key=lambda s: s.area)
    for t in shapely.constrained_delaunay_triangles(shapely.segmentize(top, 7)).geoms: c = t.exterior.coords[:3]; tri("SIT", *[(x, F(x, z) + h, z) for x, z in c], (0, 1, 0), [((x + z) / 24, .382) for x, z in c], W)
    r = ring(shapely.segmentize(P, 9).exterior.coords[:-1]); u = 0
    for a, b, _ in edges(r): n = out(a, b); L = math.dist(a, b) / 24; quad("SIT", (a[0], F(*a) + h, a[1]), (b[0], F(*b) + h, b[1]), (b[0], F(*b) - 1.7, b[1]), (a[0], F(*a) - 1.7, a[1]), (n[0], 0, n[1]), [(u, .377), (u + L, .377), (u + L, .387), (u, .387)], (214, 208, 198)); u += L
    return I


def island(P, inner=None, tall=2.1, gap=()):
    """kerb, low green cover, a joined hedge along the edge; gap = places without hedge"""
    I = kerb(P); hole = inner or Polygon(); y = lambda x, z: F(x, z) + KH - .12; G.cover(I.buffer(.05).difference(hole), y); h = I.difference(I.buffer(-1.9)).difference(hole.buffer(.6))
    for q in gap: h = h.difference(q)
    G.block(h, y, tall); return I


def booth():
    from mc31_site import slab
    d, e = D_, np.array((-D_[1], D_[0])); c = np.array((34613., 27765.)); y = F(*c); q = lambda u, v, h: (c[0] + d[0] * u + e[0] * v, y + h, c[1] + d[1] * u + e[1] * v); yaw = math.atan2(d[1], d[0])
    P = Polygon([q(u, v, 0)[::2] for u, v in ((-5.2, -3.6), (5.2, -3.6), (5.2, 3.6), (-5.2, 3.6))]); kerb_stripes(P); COLL.extend([[*q(0, 0, 5), 6.6, 10, 4.8, -yaw], [*q(0, 0, .2), 10.4, .7, 7.2, -yaw]])
    box("HTL", (c[0], y + .5, c[1]), 6.4, 3.1, 4.6, yaw, "whi", "nsew"); box("HTL", (c[0], y + 7.7, c[1]), 6.6, 1.2, 4.8, yaw, "whi", "nsewb")
    for (u0, v0, u1, v1) in ((-3.1, -2.2, 3.1, -2.2), (3.1, -2.2, 3.1, 2.2), (3.1, 2.2, -3.1, 2.2), (-3.1, 2.2, -3.1, -2.2)):
        n = np.subtract(q((u0 + u1) / 2, (v0 + v1) / 2, 0), q(0, 0, 0)); L = math.hypot(u1 - u0, v1 - v0); quad("GLP", q(u0, v0, 7.8), q(u1, v1, 7.8), q(u1, v1, 3.5), q(u0, v0, 3.5), n, [(0, .5), (L / 20, .5), (L / 20, .74), (0, .74)]); beam("HTL", q(u0, v0, 3.5), q(u0, v0, 7.8), .4, .4, "whi", .9, False)
    E = [(-5.2, -4.2), (5.2, -4.2), (5.2, 4.2), (-5.2, 4.2)]; T = [(-1.6, 0), (1.6, 0)]; H = 11.4; up = lambda *p: np.subtract(q(*p, 0), q(0, 0, 0)) + (0, 3, 0); mid = lambda a, b: np.add(a, b) / 2
    for (p0, p1, t0, t1) in ((E[0], E[1], T[0], T[1]), (E[2], E[3], T[1], T[0])): quad("HTL", q(*p0, 8.7), q(*p1, 8.7), q(*t1, H), q(*t0, H), up(*mid(p0, p1)), [(0, .86), (.26, .86), (.2, .76), (.05, .76)], g(1.))
    for (p0, p1, t0) in ((E[1], E[2], T[1]), (E[3], E[0], T[0])): tri("HTL", q(*p0, 8.7), q(*p1, 8.7), q(*t0, H), up(*mid(p0, p1)), [(0, .86), (.2, .86), (.1, .76)])
    quad("HTL", *[q(*p, 8.7) for p in E], (0, -1, 0), [(0, .52), (.1, .52), (.1, .6), (0, .6)], g(.7))


def kerb_stripes(P, h=.55):
    r = ring(P.exterior.coords[:-1]); u = 0; flat("SIT", P, 0, True, lambda x, z: (x / 24, .82), (190, 186, 180), lambda x, z: F(x, z) + h)
    for a, b, _ in edges(r): n = out(a, b); L = math.dist(a, b) / 10.4; quad("SIT", (a[0], F(*a) + h, a[1]), (b[0], F(*b) + h, b[1]), (b[0], F(*b) - .4, b[1]), (a[0], F(*a) - .4, a[1]), (n[0], 0, n[1]), [(u, .63), (u + L, .63), (u + L, .745), (u, .745)], W); u += L


def steps():
    """the lobby's steps where the old white ones hung out: solid grey granite, 6 of 0.6"""
    a, b, n = np.array((34681.2, 27777.)), np.array((34676.3, 27806.6)), np.array((-.9866, -.1631)); y1 = 43.36; y0 = min(F(*(p + n * 13)) for p in (a, b)); N = 6; r = (y1 - y0) / N; t = 1.9; yaw = math.atan2((b - a)[1], (b - a)[0]); L = math.dist(a, b)
    for i in range(N):
        p0, p1 = [q + n * (t * i if i else -.5) for q in (a, b)]; q0, q1 = [q + n * t * (i + 1) for q in (a, b)]; y = y1 - r * i; v = [(0, .04), (L / 48, .04), (L / 48, .06), (0, .06)]
        quad("HTL", (p0[0], y, p0[1]), (p1[0], y, p1[1]), (q1[0], y, q1[1]), (q0[0], y, q0[1]), (0, 1, 0), v, g(1.)); quad("HTL", (q0[0], y, q0[1]), (q1[0], y, q1[1]), (q1[0], y - r - .3 * (i == N - 1), q1[1]), (q0[0], y - r - .3 * (i == N - 1), q0[1]), (n[0], 0, n[1]), v, g(.78))
        for p, q, s in ((p0, q0, -1), (p1, q1, 1)): d = (b - a) / L * s; quad("HTL", (p[0], y, p[1]), (q[0], y, q[1]), (q[0], y0 - .4, q[1]), (p[0], y0 - .4, p[1]), (d[0], 0, d[1]), [(0, .04), (.05, .04), (.05, .2), (0, .2)], g(.85))
    run = t * N; m = (a + b) / 2 + n * run / 2; s = math.hypot(run, y1 - y0); u = np.array((n[0] * (y1 - y0) / s, run / s, n[1] * (y1 - y0) / s)); c = np.array((m[0], (y0 + y1) / 2, m[1])) - u * .45; return [[*c.round(3), s, 1, L, *u.round(4), *np.array((n[0] * run / s, -(y1 - y0) / s, n[1] * run / s)).round(4)]]


def strings(a, b, h=1.6, off=0):
    """one picture of gold lights along the face of a hedge (night only)"""
    n = out(a, b); L = math.dist(a, b) / 12; f = lambda p, y: (p[0] + n[0] * .2, F(*p) + KH + y, p[1] + n[1] * .2); quad("STR", f(a, h + .5), f(b, h + .5), f(b, h - 1.6), f(a, h - 1.6), (n[0], 0, n[1]), [(off, 0), (off + L, 0), (off + L, .5), (off, .5)])


def lit_bush(x, z, h=7.6, r=2.3):
    """a clipped cone of leaves; at night wound with lights"""
    y = F(x, z) + KH - .1; n = 7; P = [(x + math.cos(6.2832 * i / n) * r, z + math.sin(6.2832 * i / n) * r) for i in range(n)]
    for i in range(n):
        a, b = P[i], P[(i + 1) % n]; o = (a[0] + b[0] - 2 * x, r, a[1] + b[1] - 2 * z); tri("PLS", (a[0], y, a[1]), (b[0], y, b[1]), (x, y + h, z), o, [(i / n * .5, .59), ((i + 1) / n * .5, .59), ((i + .5) / n * .5, .38)])
        k = np.array(o) / np.linalg.norm(o) * .14; tri("STR", *[tuple(np.add(p, k)) for p in ((a[0], y + .3, a[1]), (b[0], y + .3, b[1]), (x, y + h, z))], o, [(i / n, 1), ((i + 1) / n, 1), ((i + .5) / n, .5)])


def build():
    from mc31_site import GY, big, FREE, planter
    floor(); booth(); ramp = steps(); I = U.ISL
    c = np.array((34669.5, 27737.)); pond = shapely.affinity.rotate(shapely.affinity.scale(Point(c).buffer(1, 7), 7., 14.5), 9)      # pond with its hedge and two royal palms
    ip = island(I["pond"], pond.buffer(.8)); rim = pond.buffer(.8).difference(pond)
    drape("SIT", rim, KH + .3, lambda x, z: (x / 24, .382), W, 50, 9); flat("WAT", pond, 0, True, col=(62, 98, 88), y_of=lambda x, z: F(x, z) + KH - .05)
    for r, s in ((rim.exterior, 1),): q = ring(r.coords[:-1]); [quad("SIT", (a[0], F(*a) + KH + .3, a[1]), (b[0], F(*b) + KH + .3, b[1]), (b[0], F(*b) + KH - .3, b[1]), (a[0], F(*a) + KH - .3, a[1]), (*(out(a, b)[:1]), 0, out(a, b)[1]), [(0, .377), (.1, .377), (.1, .387), (0, .387)], (214, 208, 198)) for a, b, _ in edges(q)]
    ig = island(I["garden"]); strip = I["strip"]; ist = island(strip.buffer(.7, join_style=2), None, 1.7)
    for x, z in ((34640, 27838), (34637, 27862), (34634, 27888), (34631, 27914), (34655, 27832), (34660.5, 27709), (34656.5, 27759)):
        if ig.contains(Point(x, z)) or ip.contains(Point(x, z)): G.palm(x, F(x, z) + .4, z, 1.3, False, "PLM")
        else: print("palm off", x, z)
    for x, z, rad in ((34645, 27850, 3.2), (34641, 27875, 3.6), (34638, 27903, 3.4), (34634, 27930, 3.)):       # dark shrubs joined into groups between the palms
        P = Point(x, z).buffer(rad, 3).union(Point(x - 3, z + 5).buffer(rad * .75, 3)); G.block(P.intersection(ig.buffer(-2.2)), lambda a, b: F(a, b) + KH - .1, 3.)
    for x, z, h, k in ((34606, 27860, 30, 1), (34601.5, 27896, 32, 3), (34598, 27930, 29, 2), (34636, 27936, 30, 3)): TREES.append([x, round(F(x, z) + .3, 2), z, h, k])
    a, b = np.array((34616.5, 27694.)), np.array((34610., 27746.)); d = (b - a) / np.hypot(*(b - a)); e = np.array((-d[1], d[0]))      # 17 bare flagpoles in a low planter, a tree at its end
    planter(Polygon([tuple(a - d * 2 + e * 1.8), tuple(b + d * 2 + e * 1.8), tuple(b + d * 2 - e * 1.8), tuple(a - d * 2 - e * 1.8)]), 1.4, 14, 1.3); TREES.append([float(b[0]), round(F(*b) + 1., 2), float(b[1] + .8), 27, 3])
    for i in range(17):
        p = a + (b - a) * i / 17.6; y = F(*p) + 1.; beam("LET", (p[0], y, p[1]), (p[0], y + 21, p[1]), .28, .28, "whi", .9, False); K.M["LET"].C[-24:] = [(206, 208, 208)] * 24
    from mc31_site import fence
    for P in I.values(): fence(big(P.buffer(-1.4)), KH + 2.)      # nobody drives through a hedge
    west = lambda P: [(p, q) for p, q, _ in edges(ring(P.buffer(-.55).simplify(.8).exterior.coords[:-1])) if out(p, q)[0] < -.5 and math.dist(p, q) > 3]
    for P, h in ((strip, 1.7), (I["garden"], 2.1), (I["pond"], 2.1)):
        for i, (p, q) in enumerate(west(P)): strings(p, q, h, i * .37)
    for x, z in ((34609.5, 27808), (34605.5, 27857), (34600.5, 27900), (34637, 27823)): lit_bush(x, z) if any(P.buffer(-1.2).contains(Point(x, z)) for P in I.values()) else print("lit bush off", x, z)
    return dict(ramps=ramp, trees=TREES, coll=COLL, floor=U.boxes(KH))

"""station30_yard.py: the worn car park with the oval garden, clipped trees, benches, barriers and the big tree at the west tower.
Where the yard meets a pavement it rises to that pavement's height; those drawn triangles are also the floor you stand on (TRIS)."""
import pickle
from shapely.geometry import box as bx, Polygon, Point
from shapely.ops import unary_union
from shapely import constrained_delaunay_triangles as cdt
from station30_tower import *
TRIS = []; FLOOR = 25.8


def ground(folder):
    """yard = everything between the building and the pavements; z file: this place's road and pavement triangles in local u v, y"""
    T = np.load(folder + "/work/ground.npy"); U = unary_union([p for p in (Polygon(t[:, [0, 2]]).buffer(.03) for t in T) if p.is_valid]); V = T.reshape(-1, 3); site = bx(-400, -215, 186, 0); F = site.difference(U.buffer(.02)); F = max(F.geoms, key=lambda g: g.intersection(bx(-380, -120, 60, -20)).area) if hasattr(F, "geoms") else F
    F = Polygon(F.exterior).simplify(.8).difference(U.buffer(.02)); F = max(getattr(F, "geoms", [F]), key=lambda g: g.area); low = F.difference(U.buffer(34, join_style=2)).simplify(1.0); low = max(getattr(low, "geoms", [low]), key=lambda g: g.area); rise = F.difference(low)
    def y(p):
        d = U.distance(Point(p))
        if d > 3: return 0.0 if d > 20 else None
        i = np.argmin(np.hypot(V[:, 0] - p[0], V[:, 2] - p[1])); return float(V[i, 1]) - FLOOR - .04
    quads = lambda t, h: tri("YRD", *[(p[0], q, p[1]) for p, q in zip(t, h)], (0, 1, 0))
    for g in getattr(rise, "geoms", [rise]):
        if g.area < 1: continue
        g = g.segmentize(40)
        for t in cdt(g).geoms:
            t = list(t.exterior.coords)[:3]; h = [y(p) for p in t]; h = [0.0 if q is None else q for q in h]; quads(t, h); TRIS.append([round(v, 3) for p, q in zip(t, h) for v in world((p[0], q, p[1]))])
    for i in range(-400, 200, 50):
        for j in range(-250, 1, 50):
            g = low.intersection(bx(i, j, i + 50, j + 50))
            for q in getattr(g, "geoms", [g]):
                if q.geom_type == "Polygon" and q.area > .5: [quads(list(t.exterior.coords)[:3], (0, 0, 0)) for t in cdt(q).geoms]
    x0, z0, x1, z1 = low.bounds; n = 0                                         # flat part: floor boxes in strips of 20
    u = -400
    while u < 186:
        g = low.intersection(bx(u + .5, -250, u + 19.5, 0)); a = min((q.bounds[1] for q in getattr(g, "geoms", [g]) if not q.is_empty), default=None)
        if a is not None: solid("Yard", u, u + 20, -3, 0, a, 3)
        u += 20
    quad("YRD", (-218, .02, 0), (-192, .02, 0), (-192, .02, 24), (-218, .02, 24), (0, 1, 0)); return F, low, U, y


def bush(c, r, y, n, name="leaf", flat_=.8, col=W_):
    """a dense crown of leaf clumps round a middle; every clump looks outward and is lit from above"""
    for i in range(n):
        h = 1 - (i + .5) * 1.7 / n; a = i * 2.39996 + rng.random() * .5; s = math.sqrt(max(0, 1 - h * h)); d = np.array([s * math.cos(a), h, s * math.sin(a)]); m = np.array([c[0], y, c[1]]) + d * (r * .62, r * .62 * flat_, r * .62); t = np.cross(d, (0, 1, .01)); t /= np.linalg.norm(t); b = np.cross(t, d); w = r * rng.uniform(.62, .80)
        k = .62 + .38 * (h * .5 + .5); P = [m - t * w - b * w, m + t * w - b * w, m + t * w + b * w, m - t * w + b * w]; quad("CUT", *P, d, cell("CUT", name), tuple(int(q * k) for q in col))


def tree(c, h, r, y=0, n=60, tr=1.1):
    lathe("ART", c, [(tr * 1.5, y - 1), (tr, y + 3), (tr * .8, y + h * .45), (tr * .4, y + h * .7)], 7, (122, 108, 90), 0, None)
    for k in range(6):
        a = k * 1.05 + rng.random(); q = (c[0] + math.cos(a) * r * .55, c[1] + math.sin(a) * r * .55); p0, p1 = np.array([c[0], y + h * (.32 + .04 * (k % 3)), c[1]]), np.array([q[0], y + h * .66, q[1]]); w = np.array([math.sin(a), 0, -math.cos(a)]) * tr * .35; quad("ART", p0 - w * 1.6, p0 + w * 1.6, p1 + w * .5, p1 - w * .5, (math.cos(a), -.5, math.sin(a)), cell("ART", "bark")); quad("ART", p0 - w * 1.6, p0 + w * 1.6, p1 + w * .5, p1 - w * .5, (-math.cos(a), .5, -math.sin(a)), cell("ART", "bark"))
        bush(q, r * .50, y + h * (.52 + .16 * (k % 3)), n // 7, "leafB" if k % 2 else "leaf", .8)
    bush(c, r * .60, y + h * .84, n // 6, "leaf", .9); solid("Trunk", c[0] - tr, c[0] + tr, -1, 12, c[1] - tr, c[1] + tr)


def palm(c, h, y=.9):
    lathe("ART", c, [(.9, y - 1), (.62, y + 3), (.5, y + h)], 6, (214, 208, 196))
    for i in range(11): a = i * .571 + rng.random() * .3; e0 = .9 - .35 * (i % 3); d = np.array([math.cos(a), 0, math.sin(a)]); w = np.array([-d[2], 0, d[0]]) * 1.9; m = np.array([c[0], y + h, c[1]]); p = m + d * 4 + (0, 3.2 * e0, 0); q = m + d * 8.6 + (0, 3.2 * e0 - 5.0, 0); C = cell("CUT", "frond", 0, 0, .5, 1), cell("CUT", "frond", .5, 0, 1, 1); quad("CUT", m - w, p - w, p + w, m + w, (0, 1, 0), C[0]); quad("CUT", p - w, q - w, q + w, p + w, (0, 1, 0), C[1])


def garden(cu=-70.0, cv=-116.0, a=112.0, b=27.0):
    """the long oval bed before the clock, hedge ring, pond, palms, clipped round trees"""
    n = 40; E = lambda k, r: (cu + (a + r) * math.cos(2 * math.pi * k / n), cv + (b + r) * math.sin(2 * math.pi * k / n)); P = [E(i, 0) for i in range(n)]; Q = [E(i, -.9) for i in range(n)]
    for i in range(n):
        j = (i + 1) % n; o = np.add(P[i], P[j]) / 2 - (cu, cv); quad("ART", (P[i][0], -.5, P[i][1]), (P[j][0], -.5, P[j][1]), (P[j][0], .9, P[j][1]), (P[i][0], .9, P[i][1]), (o[0] / a, 0, o[1] / b), cell("ART", "white" if i % 2 else "red")); quad("ART", (P[i][0], .9, P[i][1]), (P[j][0], .9, P[j][1]), (Q[j][0], .9, Q[j][1]), (Q[i][0], .9, Q[i][1]), (0, 1, 0), cell("ART", "white" if i % 2 else "red")); tri("ART", (cu, .7, cv), (Q[i][0], .7, Q[i][1]), (Q[j][0], .7, Q[j][1]), (0, 1, 0), [(c[0], c[1]) for c in cell("ART", "soil")[:3]], (150, 230, 110)); mid = np.add(E(i, -3), E(j, -3)) / 2
        if i % 5: bush(mid, 4.2, 2.5, 7, "leafB" if i % 7 else "flower", .7)
    for i in range(6): solid("Bed", cu - a * .92 + a * .307 * i, cu - a * .92 + a * .307 * (i + 1), -1, .8, cv - b * (.55, .85, .97, .97, .85, .55)[i], cv + b * (.55, .85, .97, .97, .85, .55)[i])
    for _ in range(46): t, d = rng.random() * 6.283, rng.uniform(.2, .84); q = (cu + a * d * math.cos(t), cv + (b - 3) * d * math.sin(t)); math.hypot(q[0] - cu + 20, q[1] - cv) > 15 and bush(q, rng.uniform(3, 5), 2.6, 7, rng.choice(["leaf", "leafB", "leaf", "leafB", "flower"]), .75); z = rng.uniform(-.7, .7); x = -cu + rng.uniform(-1, 1) * (a * math.sqrt(1 - z * z) * .9 - 5); z = cv + z * b; front(z).face("CUT", x - 4, x + 4, 0, .7, 3.6, cell("CUT", "tuft"))
    [palm((cu + d, cv + z), h) for d, z, h in ((-86, 3, 24), (-70, -7, 29), (-58, 8, 26), (40, -8, 28), (52, 6, 24), (66, -4, 30), (80, 5, 25))]; [tree((cu + d, cv + z), h, h * .42, .7, 42, .55) for d, z, h in ((-38, -10, 17), (16, 11, 19), (28, -12, 15))]
    c = (cu - 20, cv); lathe("ART", c, [(12, .6), (12, 2.4), (11, 2.4), (11, 1.6)], 20, (240, 240, 232)); prism("ART", (ngon(c, 11, 20), ngon(c, 11, 20)), 1.55, 1.6, (120, 150, 150), tk="ART", tcol=(96, 128, 130)); lathe("ART", c, [(2.4, 1.6), (1.0, 3.4), (1.0, 6), (4.0, 7.6), (4.2, 8), (0.1, 7.7)], 12, (236, 234, 226)); solid("Pond", c[0] - 9, c[0] + 9, 0, 2.4, c[1] - 9, c[1] + 9)
    for i in range(1, n, 4): p = E(i, 3.2); front(p[1]).box("ART", -p[0] - 2.6, -p[0] + 2.6, 0, 1.4, 1.2, 1.7, "ftse"); [front(p[1]).box("ART", -p[0] + s - .3, -p[0] + s + .3, .2, 1.2, 0, 1.2, "fse") for s in (-1.9, 1.9)]


def things():
    for u in (-46, -37, -23, 23, 37, 46):                                      # clipped round trees in green tubs before the clock front
        lathe("ART", (u, -8.5), [(2.6, 0), (3.0, 2.4), (3.0, 2.8), (2.6, 2.8), (2.6, 2.4)], 12, (74, 158, 104), 0, None); prism("ART", ngon((u, -8.5), 2.6, 12), 2.3, 2.4, (150, 130, 100), tk="ART"); bush((u, -8.5), 5.4, 7.6, 20, "leafB", 1.0); solid("Tub", u - 2.6, u + 2.6, -1, 3, -11.1, -5.9)
    for x0, x1 in ((-49.5, -13), (13, 49.5)): e = front(-4.0); e.box("ART", -x1, -x0, 0, 10.5, 0, .5, "ftse", W_, cell("ART", "green"), (104, 116, 74)); solid("Kerb", x0, x1, -1, .5, -14.5, -4.0)
    tree((-226, -14), 46, 25, 0, 90, 1.9)
    for u, v, t in ((-14, -26, 0), (-3, -27, .2), (9, -26, -.1), (-128, -78, .1), (-140, -77, 0), (104, -80, .2), (116, -79, .1)): d = (math.cos(t) * 4.6, math.sin(t) * 4.6); quad("CUT", (u - d[0], 0, v - d[1]), (u + d[0], 0, v + d[1]), (u + d[0], 3.6, v + d[1]), (u - d[0], 3.6, v - d[1]), (0, 0, -1), cell("CUT", "grid"))
    for i in range(12): u, v = -215 + 13 * i, -80 + (i % 2) * .8; k = "red" if i % 2 else "white"; prism("ART", ([(u - 2, v - .8), (u + 2, v - .8), (u + 2, v + .8), (u - 2, v + .8)], [(u - 1.6, v - .35), (u + 1.6, v - .35), (u + 1.6, v + .35), (u - 1.6, v + .35)]), 0, 2.7, W_ if k == "white" else (255, 90, 84), tk="ART")
    for u, v in ((-206, -62), (-70, -80), (60, -84), (-300, -60)):                              # lamp posts with two arms
        prism("ART", ngon((u, v), .22, 6), 0, 24, (150, 152, 150), tk="ART"); solid("Lamp", u - .4, u + .4, -1, 24, v - .4, v + .4)
        for s in (-1, 1): front(v).slab("ART", [(-u, 23), (-u, 23.5), (-u + s * 5, 25.5), (-u + s * 5, 25.25)], -.1, .1, (150, 152, 150)); front(v).box("ART", *sorted((-u + s * 5, -u + s * 8)), -.6, .6, 25.0, 25.45, "ftbse", W_, cell("ART", "iron")); quad("LIT", (u - s * 5.2, 24.93, v - .5), (u - s * 7.8, 24.93, v - .5), (u - s * 7.8, 24.93, v + .5), (u - s * 5.2, 24.93, v + .5), (0, -1, 0), cell("ART", "white"))

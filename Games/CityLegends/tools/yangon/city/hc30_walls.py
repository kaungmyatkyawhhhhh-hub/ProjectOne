"""hc30_walls.py: the street walls of the High Court: flank bay, corner section, tower bay, cupola, lion, the plain side, the courtyard.
Heights over the floor (cameras of four photos solved, work/cams.py): ground cornice 16.7, first cornice 34.4, top cornice 46, parapet 49.6"""
from hc30_sweep import *
G, C1, E1, C2, E2, PT = 16.7, 30.5, 34.4, 43.6, 46.0, 49.6
S1, SE, S2, SP = 34.6, 39.7, 50.7, 57.0                  # the corner sections stand higher: column heads, cornice, column heads, parapet
K, D = ("CRM", None, W_), ("CRM", None, SOOT)


def ent(b, h, p=1.5, plain=None):
    """cream band, tooth cornice with mould, dark ledge: from b to b + h"""
    return [(0, b), K, (.28, b + .12), K, (.28, b + h - 1.95), ("ORN", "dent", W_), (.62, b + h - .85), K, (p, b + h - .6), D, (p, b + h - .08), D, (-.2, b + h)]


def para(y0, y1): return [(-.15, y0), ("BRK", None, W_), (-.15, y1 - .62), D, (.22, y1 - .5), D, (.22, y1), D, (-1.2, y1)]


PLINTH = [(.25, -7), ("CRM", None, SHADE), (.25, 1.0), ("CRM", None, SHADE), (0, 1.3)]


def stripe(e, a, b, holes=(), d=0.0, y0=1.2, y1=13.4, back=.8, f="tbse", rk="BRK", seg=8):
    v0, v1 = orn("stripe", 0, 1)[0][1], orn("stripe", 0, 1)[2][1]; e.wall("ORN", a, b, d, y0, y1, holes, back, seg, lambda x, y: (x / 20.8, v0 + (v1 - v0) * (y - y0) / (y1 - y0)), rk, f)


def voussoirs(e, c, y, r, d, n=9, w=2.0):
    """red and cream wedges round a striped arch"""
    for i in range(n):
        a, b = 180 * i / n, 180 * (i + 1) / n; ww = w * (1.25 if i == n // 2 else 1); g = [math.radians(v) for v in (a, b)]; Q = lambda q, t: e.P(c + q * math.cos(t), d, y + q * math.sin(t))
        quad("CRM" if i % 2 == 0 else "BRK", Q(r, g[0]), Q(r + ww, g[0]), Q(r + ww, g[1]), Q(r, g[1]), e.N)


def low_bay(e, a, b, d=0.0, lit=.05):
    """ground floor: a pair of barred windows under blank cream panels"""
    c = (a + b) / 2; w = (b - a) / 2 - 1.15; H = [(c - w + .25, c - .55, 3.2, 8.3, 0), (c + .55, c + w - .25, 3.2, 8.3, 0)]; e.wall("BRK", a, b, d, 1.2, 13.4, H, .6, f="tbse")
    for h in H: e.pic("grd", h[0], h[1], d - .6, h[2], h[3], lit); e.box("CRM", h[0] - .15, h[1] + .15, d, d + .2, 9.0, 13.3, "f")
    e.box("CRM", c - w, c + w, d, d + .35, 8.35, 8.95, "fb"); e.box("CRM", c - .3, c + .3, d, d + .45, 9.0, 13.2, "f", SHADE)


def bay(e, a, b, i=0, n=1):
    """10 studs of the flank: low pair, great arch with the stone ring over a twin opening, two small arched windows"""
    c, w = (a + b) / 2, b - a; low_bay(e, a, b); r = min(3.75, w / 2 - .95); sp = 25.7
    e.wall("BRK", a, b, 0, G, C1, [(c - r, c + r, 16.75, sp, 1)], 1.7, 8); e.pic("ver", c - r, c, -1.7, 16.75, 24.8, .1); e.pic("ver", c, c + r, -1.7, 16.75, 24.8, .1); e.pic("lun", c - r, c + r, -1.7, 24.8, sp + r)
    e.box("CRM", c - r, c + r, -1.0, -.2, 24.6, 25.6, "fb"); e.box("BRK", c - .5, c + .5, -.9, -.25, 19.4, 24.6, "fse"); e.ring("CRM", c, 27.45, 1.05, 1.62, -.95, .1, 10, f="i"); e.box("CRM", c - .45, c + .45, 0, .55, 28.9, C1, "fse")
    e.ring("BRK", c, sp, r, r + .75, 0, .28, 8, 0, 180, W_, "")
    for s in (-1, 1): x0, x1 = sorted((c + s * r, c + s * (w / 2 - .4))); e.box("CRM", x0, x1, 0, .4, 24.6, 25.6, "fb")
    e.box("ORN", c - r, c + r, -1.0, -.05, 16.75, 19.3, "ft", W_, orn("bal", 0, 2 * r))
    q = w / 4 - .05; H = [(c - q - 1.28, c - q + 1.28, 37.1, 41.1, 1), (c + q - 1.28, c + q + 1.28, 37.1, 41.1, 1)]; e.wall("BRK", a, b, 0, E1 - .05, C2, H, .7, 5, f="tse")
    for j, h in enumerate(H):
        m = (h[0] + h[1]) / 2; e.pic(("casA", "casA", "casC", "casB")[rng.randrange(4)], h[0], h[1], -.7, 37.1, 41.0, .12); e.face("CRM", h[0], h[1], -.62, 41.0, 42.4)
        e.box("ORN", m - 1.75, m + 1.75, 0, .35, 34.5, 36.9, "ft", W_, orn("bal", 0, 3.5)); e.box("CRM", m - .27, m + .27, 0, .5, 42.3, C2, "f")
    for x0, x1 in ((c - w / 2 + .5, H[0][0]), (H[0][1], H[1][0]), (H[1][1], c + w / 2 - .5)): e.box("CRM", x0, x1, 0, .3, 40.5, 41.1, "fb")


def posts(e, xs, top=True):
    for x in xs:
        e.col(x, 0, G, C1)
        if top: e.col(x, 0, E1, C2, .5, 1.5)


def flank(p, q, n, balcony=None):
    e = Edge(p, q); w = e.L / n
    for i in range(n): bay(e, i * w, (i + 1) * w)
    posts(e, [i * w for i in range(1, n)])
    for i in range(n + 1): x0, x1 = max(0, i * w - .95), min(e.L, i * w + .95); e.box("BRK", x0, x1, 0, .55, 1.2, 13.4, "fse"); e.box("BRK", x0, x1, -.15, .2, E2 + .05, PT - .6, "f")
    if balcony is not None: bow(e, (balcony + .5) * w)
    line([p, q])


def cheap_bay(e, a, b):
    """a tall bay on the sides nobody photographed: same windows, flat"""
    c, w = (a + b) / 2, b - a; e.face("ORN", a, b, 0, 1.2, 13.4, orn("stripe", a, b)); e.pic("slim", c - 1.3, c + 1.3, .06, 3.2, 10.0, .1); e.face("BRK", a, b, 0, G, 53.2)
    for y0, y1, h, n in ((21.4, 28.6, 1.6, "tall"), (44.0, 48.3, 1.0, "casA")): e.pic(n, c - h, c + h, .06, y0, y1, .15); [e.box("CRM", c + s * (h + .45) - .45, c + s * (h + .45) + .45, 0, .35, y0, y1, "fse") for s in (-1, 1)]; e.box("CRM", c - h - 1.3, c + h + 1.3, 0, .9, y1, y1 + 1.6, "ftbse"); e.box("CRM", c - h - 1.3, c + h + 1.3, 0, .7, y0 - 1.6, y0, "ftb")
    gable(e, a, b)


def cheap_mid(p, q):
    e = Edge(p, q); n = max(3, round(e.L / 10)); w = e.L / n
    for i in range(n): a, b = i * w, (i + 1) * w; e.pic("side0", a, b, 0, 1.2, 13.4); e.pic("side1", a, b, 0, G, S1); e.pic("side2", a, b, 0, SE, S2)
    cornices(p, q)


def line(path, caps=(False, False)):
    sweep(path, PLINTH, caps=caps); sweep(path, ent(13.4, 3.3, 1.1), caps=caps); sweep(path, ent(C1, 3.9), caps=caps); sweep(path, ent(C2, 2.4, 1.0), caps=caps); sweep(path, para(E2, PT), caps=caps)


def bow(e, c, y=16.8):
    """the shell balcony"""
    n = 5; g = [math.pi * i / n for i in range(n + 1)]; R = lambda r, t, yy: e.P(c + 4.3 * r * math.cos(t), 1.0 + 3.1 * r * math.sin(t), yy)
    for t, w in zip(g, g[1:]):
        m = (t + w) / 2; nn = e.U * math.cos(m) + e.N * math.sin(m); quad("ORN", R(1, t, y), R(1, w, y), R(1, w, y + 2.6), R(1, t, y + 2.6), nn, orn("bal", 0, 2)); quad("CRM", R(1.05, t, y - .8), R(1.05, w, y - .8), R(1.05, w, y), R(1.05, t, y), nn, None, SOOT)
        quad("CRM", R(.72, t, y - 2.6), R(.72, w, y - 2.6), R(1, w, y - .8), R(1, t, y - .8), nn - np.array([0, .4, 0])); quad("CRM", R(.10, t, y - 4.0), R(.10, w, y - 4.0), R(.72, w, y - 2.6), R(.72, t, y - 2.6), nn * .5 - np.array([0, 1, 0]), None, SHADE); tri("CRM", e.P(c, 1, y + .05), R(1.05, t, y + .05), R(1.05, w, y + .05), (0, 1, 0), None, SOOT); quad("CRM", R(1, t, y + 2.6), R(1, w, y + 2.6), R(.9, w, y + 2.6), R(.9, t, y + 2.6), (0, 1, 0), None, SOOT)


def aedicule(e, c, y0, y1, w, head, d=0.0, name="slim", foot=True, back=.7):
    """cream frame round an opening that wall() has cut: jambs, sill, a pointed or curved hood"""
    e.pic(name, c - w / 2, c + w / 2, d - back, y0, y1, .15); j = w / 2 + .95
    for s in (-1, 1): x0, x1 = sorted((c + s * w / 2, c + s * j)); e.box("CRM", x0, x1, d, d + .35, y0, y1 + .1, "fse")
    e.box("CRM", c - j, c + j, d, d + .4, y1 + .1, y1 + 1.5, "fse"); z = y1 + 1.5; k = j + .45; e.box("CRM", c - k, c + k, d, d + .95, z, z + .45, "fbse")
    if foot: e.box("CRM", c - k, c + k, d, d + .75, y0 - .55, y0, "ftb"); e.box("CRM", c - j, c + j, d, d + .25, y0 - 2.3, y0 - .55, "f")
    P_ = [(c - k, z + .45), (c + k, z + .45), (c, z + 2.0)] if head == "tri" else [(c - k * math.cos(math.pi * i / 6), z + .45 + 1.6 * math.sin(math.pi * i / 6)) for i in range(7)]
    e.slab("CRM", P_, d, d + .8, W_, SOOT, True); q = [((x - c) * .66 + c, (y - z - .45) * .6 + z + .7) for x, y in P_]; e.poly("BRK", q, d + .86)


def tall_bay(e, a, b):
    """the plain red bay with two framed windows and the curved gable"""
    c, w = (a + b) / 2, b - a; stripe(e, a, b, [(c - 1.3, c + 1.3, 3.2, 9.4, 1)]); e.pic("arch", c - 1.3, c + 1.3, -.8, 3.2, 10.7, .1)
    e.wall("BRK", a, b, 0, G, 36, [(c - 1.6, c + 1.6, 21.4, 28.6, 0)], .7); aedicule(e, c, 21.4, 28.6, 3.2, "tri", 0, rng.choice(("tall", "tallO")))
    e.wall("BRK", a, b, 0, 36, 53.2, [(c - 1.0, c + 1.0, 44.0, 48.3, 0)], .7); aedicule(e, c, 44.0, 48.3, 2.0, "arc", 0, "casA")
    gable(e, a, b)


def gable(e, a, b):
    c, w = (a + b) / 2, b - a; e.box("CRM", a - .1, b + .1, 0, .6, 52.6, 53.2, "ftbse", W_, None, SOOT); h = 6.0; R = (w * w / 4 + h * h) / 2 / h; y = 53.2 + h - R; g = math.degrees(math.asin(min(1, (53.2 - y) / R)))
    A = [(c + (R - .5) * math.cos(math.radians(g + (180 - 2 * g) * i / 8)), y + (R - .5) * math.sin(math.radians(g + (180 - 2 * g) * i / 8))) for i in range(9)]; T = orn("tym", 0, 690 / 49.23)
    U = lambda p: (T[1][0] * (p[0] - a) / w, T[0][1] + (T[2][1] - T[0][1]) * min(1, max(0, (p[1] - 53.2) / 5.4)))
    for i in range(1, 8): tri("ORN", *[e.P(p[0], .05, p[1]) for p in (A[0], A[i], A[i + 1])], e.N, [U(p) for p in (A[0], A[i], A[i + 1])])
    e.ring("CRM", c, y, R - .75, R + .25, 0, .7, 9, g - 3, 183 - g, f="i")


def mid_part(p, q):
    """three bays between the two tall ones: ring arches small, large, small; seven little windows; a wide plain cream band"""
    e = Edge(p, q); L = e.L; cut = [0, .29 * L, .71 * L, L]
    for i, (a, b) in enumerate(zip(cut, cut[1:])):
        c, w = (a + b) / 2, b - a; big = i == 1; r = (4.5 if big else 3.2) * min(1.12, L / 30); sp = 28.6 if big else 28.9; low_bay(e, a, b); r = min(r, w / 2 - .8)
        e.wall("BRK", a, b, 0, G, S1, [(c - r, c + r, 21.4, sp, 1)], .8, 8); k = r * .36; [e.pic("twin", c + s * r * .46 - k, c + s * r * .46 + k, -.8, 21.4, 28.0 if big else 27.4, .12) for s in (-1, 1)]; e.box("CRM", c - .3, c + .3, -.8, -.4, 25.6, 26.1, "fse"); e.face("BRK", c - r, c + r, -.88, 21.4, sp + r)
        e.box("CRM", c - r, c + r, -.8, .3, 26.1, 26.7, "fb"); e.ring("CRM", c, sp + (1.9 if big else 1.3), 1.25 if big else .95, 1.95 if big else 1.45, -.8, .2, 10, f="i"); e.box("CRM", c - .45, c + .45, 0, .5, sp + r - .2, S1, "fse"); e.ring("BRK", c, sp, r, r + .75, 0, .28, 8, 0, 180, W_, "")
        e.box("ORN", c - r - .4, c + r + .4, 0, .45, 18.2, 20.7, "ftse", W_, orn("bal", 0, 2 * r)); m = 3 if big else 2; q_ = w / (m + .55); H = [(c + (j - (m - 1) / 2) * q_ - 1.1, c + (j - (m - 1) / 2) * q_ + 1.1, 43.4, 47.5, 1) for j in range(m)]
        e.wall("BRK", a, b, 0, SE - .05, S2, H, .7, 5, f="tse")
        for h in H:
            t = (h[0] + h[1]) / 2; e.pic(("casA", "casB", "casC")[rng.randrange(3)], h[0], h[1], -.7, 43.4, 47.3, .12); e.face("CRM", h[0], h[1], -.62, 47.3, 48.6); e.box("ORN", t - 1.5, t + 1.5, 0, .35, 40.0, 42.9, "ft", W_, orn("bal", 0, 3)); e.box("CRM", t - .25, t + .25, 0, .45, 48.6, S2, "f")
    for x in cut[1:3]: e.col(x, 0, G, S1); e.col(x, 0, SE, S2, .5, 1.5)
    cornices(p, q)


def cornices(p, q):
    sweep([p, q], PLINTH, caps=(0, 0)); sweep([p, q], ent(13.4, 3.3, 1.0), caps=(0, 0)); sweep([p, q], ent(S1, SE - S1, 1.15), caps=(0, 0)); sweep([p, q], [(0, S2), K, (.28, S2 + .1), ("ORN", "small", W_), (.28, S2 + 1.5), D, (.95, S2 + 1.9), D, (.95, S2 + 2.4), D, (-.2, S2 + 2.5)], caps=(0, 0)); sweep([p, q], para(S2 + 2.4, SP), caps=(0, 0))

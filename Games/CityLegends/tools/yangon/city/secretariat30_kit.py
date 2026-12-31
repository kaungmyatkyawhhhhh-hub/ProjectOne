"""secretariat30_kit.py: pieces of the Secretariat. Heights from f022 (8.9 px a stud): ground G, band 16-18.5, cornice 33.5-38 and 49-51, wing parapet 34"""
from ot30_kit import *
from secretariat30_maps import ART, CUT
B = R + "build/famous30/secretariat"; setup(2.4, (38250.0, 44960.0), dict(BRK=8.0, ROF=16.0), dict(ART=ART, CUT=CUT), dict(ART=(1024, 1024), CUT=(1024, 512)))
G = -2.0; BASE = -9.0; ROOF = (236, 226, 226); L_ = (255, 255, 255); LOW = (206, 200, 192)


def line(e, a, b, y0, y1, d, f="ftb", col=W_, d0=0): e.box("ART", a, b, d0, d, y0, y1, f, col)


def dent(e, a, b, d, y0, y1):
    n = max(1, round((b - a) / 26)); s = (b - a) / n
    for i in range(n): art(e, "dent", a + s * i, a + s * i + s, d, y0, y1)


def rect(u0, u1, v0, v1): return dict(n=(front(v0), -u1, -u0), s=(front(v1, "s"), u0, u1), w=(front(u0, "w"), v0, v1), e=(front(u1, "e"), -v1, -v0))


def band(q, y0, y1, d, sides="nswe", teeth=False, col=W_, k="ART", und=True, gap=None):
    """a moulding all round a rectangle, mitred, so nothing overlaps at the corners"""
    u0, u1, v0, v1 = q
    if gap:                                                                    # a road runs through: west and east side stop at the opening
        band(q, y0, y1, d, sides.replace("w", "").replace("e", ""), teeth, col, k, und); Q = rect(*q)
        for s in "we":
            e, a, b = Q[s]; g = gap if s == "w" else (-gap[1], -gap[0])
            for x0, x1, f in ((a - d, g[0], "ftbe"), (g[1], b + d, "ftbs")): e.box(k, x0, x1, 0, d, y0, y1, f, col)
        return
    for s, (a, b, c, e_, n) in dict(n=((u0, v0), (u1, v0), (u1 + d, v0 - d), (u0 - d, v0 - d), (0, -1)), s=((u0, v1), (u1, v1), (u1 + d, v1 + d), (u0 - d, v1 + d), (0, 1)), w=((u0, v0), (u0, v1), (u0 - d, v1 + d), (u0 - d, v0 - d), (-1, 0)), e=((u1, v0), (u1, v1), (u1 + d, v1 + d), (u1 + d, v0 - d), (1, 0))).items():
        if s not in sides: continue
        quad(k, (e_[0], y0, e_[1]), (c[0], y0, c[1]), (c[0], y1, c[1]), (e_[0], y1, e_[1]), (n[0], 0, n[1]), None, col)
        if d: quad(k, (a[0], y1, a[1]), (b[0], y1, b[1]), (c[0], y1, c[1]), (e_[0], y1, e_[1]), (0, 1, 0), None, col); und and quad(k, (a[0], y0, a[1]), (b[0], y0, b[1]), (c[0], y0, c[1]), (e_[0], y0, e_[1]), (0, -1, 0), None, LOW)


def archivolt(e, x, y, r, w, d, seg=6):
    P = [[e.P(x - q * math.cos(math.pi * i / seg), d, y + q * math.sin(math.pi * i / seg)) for q in (r, r + w)] for i in range(seg + 1)]
    for p, q in zip(P, P[1:]): quad("ART", p[0], q[0], q[1], p[1], e.N)


def arcade(e, a, b, real=True, deep=4.0):
    """two storeys of round arches in groups of three between wide quoin piers; real: open walks with a lit back wall"""
    n = max(1, round((b - a) / 25)); s = (b - a) / n; up, lo = G + 16.3, G + 14.0
    e.face("BRK", a, b, .25, BASE, G + 1.4, None, (214, 206, 200)); line(e, a, b, G + 1.4, G + 2.0, .45)
    for i in range(n):
        x0 = a + s * i; w = s - 3.2; X = [x0 + 1.6 + w * (k + .5) / 3 for k in range(3)]; r = min(3.0, w / 6 - .55)
        if real:
            e.wall("BRK", x0, x0 + s, 0, G + 2.0, lo, [(x - r, x + r, G + 2.0, G + 7.6, True) for x in X], 1.2, 6, f="s"); e.wall("BRK", x0, x0 + s, 0, up, G + 28.5, [(x - r, x + r, up, G + 24.0, True) for x in X], 1.2, 6, f="s")
            for y0, y1, c in ((G + 2, lo + 1, "walk"), (up, G + 28.4, "walkU")): art(e, c, x0, x0 + s, -deep, y0, y1, .9)
            for x in X: archivolt(e, x, G + 7.6, r, .75, .12); archivolt(e, x, G + 24.0, r, .75, .12); e.face("CUT", x - r, x + r, -.35, up, up + 2.6, cell("CUT", "bal", 0, 0, .42, 1))
            for x in [x0 + 1.6 + w * k / 3 for k in (1, 2)]: [e.face("ART", x - .95, x + .95, .14, y, y + 1.0) for y in (G + 6.8, G + 23.2)]
        else: art(e, "arcG", x0, x0 + s, 0, G + 2.0, lo, .5); art(e, "arcU", x0, x0 + s, 0, up, G + 28.5, .4)
        for y0, y1 in ((G + 2.0, lo), (up, G + 28.5)): [e.box("ART", *q, 0, .5, y0, y1, "fse", W_, cell("ART", "quo")) for q in ((x0 + .02, x0 + 1.6), (x0 + s - 1.6, x0 + s - .02))]
    line(e, a, b, lo, up, .95); line(e, a, b, G + 28.5, G + 31.5, 1.2); dent(e, a, b, 1.26, G + 28.8, G + 30.6); e.box("BRK", a, b, -1, .1, G + 31.5, G + 33.6, "ft"); line(e, a, b, G + 33.6, G + 34.2, .35, "ftb", W_, -1)
    if real: quad("ART", e.P(a, 0, lo), e.P(b, 0, lo), e.P(b, -deep, lo), e.P(a, -deep, lo), (0, -1, 0), None, (150, 144, 132)); quad("ART", e.P(a, 0, G + 28.5), e.P(b, 0, G + 28.5), e.P(b, -deep, G + 28.5), e.P(a, -deep, G + 28.5), (0, -1, 0), None, (150, 144, 132)); quad("ART", e.P(a, 0, up), e.P(b, 0, up), e.P(b, -deep, up), e.P(a, -deep, up), (0, 1, 0), cell("ART", "pave"))


def wing(u0, u1, v0, v1, faces, real):
    """a two-storey range between two blocks: faces that show, real = those with open arches"""
    Q = rect(u0, u1, v0, v1)
    for s in faces: arcade(*Q[s], real=s in real)
    hip("ROF", u0 + 1, u1 - 1, v0 - .5, v1 + .5, G + 32.0, G + 41.0, ends="--", eave=0, col=ROOF); solid("Wing", u0, u1, BASE, G + 33, v0, v1)


WIN = dict(tw=(3.3, 3.4, 13.2), sg=(2.4, 19.4, 31.0), tw1=(3.3, 19.6, 33.0), sp=(3.7, 39.4, 47.6), sgT=(2.1, 39.4, 47.6), ga1=(3.5, 19.4, 33.0), tri=(3.0, 39.2, 47.8), bq=(2.7, 4.2, 13.4))


def bay(e, x, kinds, d=0):
    """ground, first and second floor window of one bay; the pictures carry their own frame, a thick sill and head stand proud"""
    for k in kinds:
        if not k: continue
        w, y0, y1 = WIN[k]; c = {"tw1": "tw", "sgT": "sg", "ga1": "ga"}.get(k, k); art(e, c, x - w, x + w, d + .15, G + y0, G + y1, .35); e.box("ART", x - w, x + w, d, d + .55, G + y0 - .5, G + y0 + .15, "ftse")


def storeys(q, sides, top_=54.0, gap=None, over=0):
    """walls, mouldings and corner quoins of a three-storey block"""
    u0, u1, v0, v1 = q; Q = rect(*q)
    g = lambda y: gap if gap and y < over else None
    band(q, BASE, G + 1.6, .3, sides, col=(214, 206, 200), k="BRK", und=False, gap=g(0)); band(q, G + 1.6, G + 2.2, .5, sides, gap=g(0)); band(q, G + 16.0, G + 18.5, .8, sides, gap=g(G + 16)); band(q, G + 33.5, G + 38.0, 1.0, sides); band(q, G + 49.0, G + 51.2, 1.2, sides); band(q, G + top_ - .7, G + top_, .3, sides)
    for s in sides:
        e, a, b = Q[s]; dent(e, a, b, 1.06, G + 35.0, G + 36.8); dent(e, a, b, 1.26, G + 49.2, G + 50.9)
        for x0, x1 in ((a, a + 2.4), (b - 2.4, b)): art(e, "quo", x0, x1, .22, G + 2.2, G + 16.0)
        for x0, x1 in ((a + .3, a + 1.7), (b - 1.7, b - .3)):
            for y0, y1 in ((18.5, 31.8), (38.0, 47.4)): e.box("BRK", x0, x1, 0, .5, G + y0, G + y1, "fse"); e.box("ART", x0 - .3, x1 + .3, 0, .8, G + y1, G + y1 + 1.6, "fse", W_, cell("ART", "cap"))


def block(q, sides, bays, holes=None, roof=True, gap=None, over=0):
    """bays: side -> list of (x in 0..1 of the side, (ground, first, second)); holes: side -> openings cut to the ground"""
    u0, u1, v0, v1 = q; Q = rect(*q); holes = holes or {}
    for s in sides:
        e, a, b = Q[s]; e.wall("BRK", a, b, 0, G + 2.2 if s not in holes else BASE, G + 54, holes.get(s, []), 1.0, f="st"); L = bays[s] if s in bays else bays["*"]
        for t, k in L: bay(e, a + (b - a) * t, k)
        T = [t for t, _ in L]; H = {t for t, k in L if k[1] is None}
        for t, t1 in zip(T, T[1:]):
            x = a + (b - a) * (t + t1) / 2
            for y0, y1 in () if len(H) == 3 else ((18.5, 31.8), (38.0, 47.4))[1 if t in H or t1 in H else 0:]: e.box("BRK", x - .7, x + .7, 0, .5, G + y0, G + y1, "fse"); e.box("ART", x - 1.0, x + 1.0, 0, .8, G + y1, G + y1 + 1.6, "fse", W_, cell("ART", "cap"))
    storeys(q, sides, gap=gap, over=over)
    if roof: hip("ROF", u0 + 1.5, u1 - 1.5, v0 + 1.5, v1 - 1.5, G + 52, G + 61, eave=0, col=ROOF); rim_in(q, G + 52, G + 54)


def rim_in(q, y0, y1, w=1.5):
    """back and top of the parapet"""
    u0, u1, v0, v1 = q; C = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]; I = [(u0 + w, v0 + w), (u1 - w, v0 + w), (u1 - w, v1 - w), (u0 + w, v1 - w)]; N = [(0, 0, 1), (-1, 0, 0), (0, 0, -1), (1, 0, 0)]
    for i in range(4): a, b, c, d = C[i], C[(i + 1) % 4], I[(i + 1) % 4], I[i]; quad("ART", (a[0], y1, a[1]), (b[0], y1, b[1]), (c[0], y1, c[1]), (d[0], y1, d[1]), (0, 1, 0)); quad("BRK", (d[0], y0, d[1]), (c[0], y0, c[1]), (c[0], y1, c[1]), (d[0], y1, d[1]), N[i])


def tower(cu, cv, r=8.6):
    """square tower over a block corner: paired windows, heavy cornice, red dome, four turrets, lantern (f037)"""
    q = (cu - r, cu + r, cv - r, cv + r); Q = rect(*q); y = G + 51.3
    for s, (e, a, b) in Q.items(): e.face("BRK", a, b, 0, y, y + 23.0); art(e, "sp", (a + b) / 2 - 4.2, (a + b) / 2 + 4.2, .1, y + 4.6, y + 14.0, .15); e.face("ART", a, b, 1.36, y + 17.2, y + 18.9, cell("ART", "dent", 0, 0, .7, 1))
    band(q, y + 2.6, y + 3.4, .5); band(q, y + 15.0, y + 16.0, .5); band(q, y + 17.0, y + 19.2, 1.3); band(q, y + 22.4, y + 23.0, .35); flat("ART", *q, y + 23.0, (190, 180, 160)); c = (cu, cv); z = y + 23.0
    D = (206, 84, 62); lathe("ART", c, [(6.7, z), (6.7, z + 1.4)], 10, (196, 150, 120), 0); uv = lambda q_, i: cell("ART", "red"); K_ = [(6.4, 1.4), (6.1, 3.6), (5.0, 6.0), (3.2, 7.9), (1.5, 8.6)]
    for (r0, y0), (r1, y1) in zip(K_, K_[1:]):
        A, B_ = ngon(c, r0, 10), ngon(c, r1, 10); [quad("ART", (A[i][0], z + y0, A[i][1]), (A[(i + 1) % 10][0], z + y0, A[(i + 1) % 10][1]), (B_[(i + 1) % 10][0], z + y1, B_[(i + 1) % 10][1]), (B_[i][0], z + y1, B_[i][1]), (math.cos(math.pi * (2 * i + 1) / 10), (r0 - r1) / (y1 - y0), math.sin(math.pi * (2 * i + 1) / 10)), cell("ART", "red"), (255, 232, 226)) for i in range(10)]
    lathe("ART", c, [(1.6, z + 8.5), (1.25, z + 8.9), (1.25, z + 11.6), (1.8, z + 11.9), (1.3, z + 13.0), (.15, z + 14.0), (.08, z + 16.5)], 5)
    for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)): m = (cu + a * (r - 1.5), cv + b * (r - 1.5)); prism("BRK", ngon(m, 1.35, 4, .5), z, z + 3.6, top=False); lathe("ART", m, [(1.8, z + 3.6), (1.8, z + 4.1), (1.0, z + 5.0), (.1, z + 6.6)], 4, rot=.5)
    solid("Tower", cu - r, cu + r, 0, z, cv - r, cv + r)


def corner(u0, u1, v0, v1, faces):
    """the plain two-storey piece in the inner corner of two ranges: small barred window under a pedimented one"""
    q = (u0, u1, v0, v1); Q = rect(*q)
    for s in faces: e, a, b = Q[s]; e.face("BRK", a, b, 0, BASE, G + 33.6); bay(e, (a + b) / 2, ("bq", "sg", None)); dent(e, a, b, 1.26, G + 28.8, G + 30.6)
    band(q, G + 14, G + 16.3, .95, faces); band(q, G + 28.5, G + 31.5, 1.2, faces); band(q, G + 33.6, G + 34.2, .35, faces); flat("ART", *q, G + 34.0, (190, 170, 150)); solid("Corner", u0, u1, BASE, G + 33, v0, v1)

"""High Court 30: the corner sections with their lions and cupolas, the plain long sides and the courtyard walls"""
from hc30_walls import *
TB = 14.2


def section(p, q, first, cheap=False):
    """corner section along p -> q; first: the corner of the building is at p"""
    e = Edge(p, q); L = e.L; T = cheap_bay if cheap else tall_bay; T(e, 0, TB); T(e, L - TB, L); I = lambda x, d: tuple(e.p + e.u * x + e.n * d); (cheap_mid if cheap else mid_part)(I(TB, -1.2), I(L - TB, -1.2))
    for a, b in ((0, TB), (L - TB, L)): sweep([I(a, 0), I(b, 0)], PLINTH, caps=(0, 0)); sweep([I(a, 0), I(b, 0)], ent(13.4, 3.3, 1.1), caps=(1, 1)); (a > 1 or not first) and quad("BRK", *[e.P(a + .06, z, y) for z, y in ((0, -7), (-13, -7), (-13, 53.2), (0, 53.2))], -e.U); (b < L - 1 or first) and quad("BRK", *[e.P(b - .06, z, y) for z, y in ((0, -7), (-13, -7), (-13, 53.2), (0, 53.2))], e.U)
    x = 0 if first else L - TB; cheap or block([I(x + .45, -.5), I(x + TB - .45, -.5), I(x + TB - .45, -13), I(x + .45, -13)], 59.1); x = L - TB if first else 0; block([I(x, -.45), I(x + TB, -.45), I(x + TB, -12), I(x, -12)])
    if not cheap: lion(e, x + TB / 2, 1 if first else -1)


def block(P_, y1=59.2): prism("BRK", P_, 52, y1 - .5, W_, False); c = np.mean(P_, 0); prism("CRM", [tuple(c + (np.array(q) - c) * 1.03) for q in P_], y1 - .5, y1, SOOT)


def egg(c, r, n=6, m=3, col=GREY):
    P = lambda i, j: (c[0] + r[0] * math.sin(math.pi * j / m) * math.cos(2 * math.pi * i / n), c[1] + r[1] * math.cos(math.pi * j / m), c[2] + r[2] * math.sin(math.pi * j / m) * math.sin(2 * math.pi * i / n))
    for j in range(m):
        for i in range(n): a, b, d, e = P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1); quad("CRM", a, b, d, e, np.mean([a, b, d, e], 0) - np.array(c), None, col)


def lion(e, x, s):
    """a lying lion that looks towards the middle of the front"""
    I = lambda dx, y, d=0: e.P(x + s * dx, -3.2 + d, y); u = abs(e.U[0]) > .5; R = lambda al, up, ac: (al, up, ac) if u else (ac, up, al)
    e.box("CRM", x - 4.6, x + 4.6, -5.2, -1.2, 59.1, 60.8, "fse", SOOT); quad("CRM", *[e.P(a, z, 60.8) for a, z in ((x - 4.6, -5.2), (x + 4.6, -5.2), (x + 4.6, -1.2), (x - 4.6, -1.2))], (0, 1, 0), None, SOOT); egg(I(-.8, 62.3), R(3.3, 1.35, 1.3), 7, 4); egg(I(-2.7, 62.2), R(1.4, 1.5, 1.75), 6); egg(I(1.6, 64.1), R(1.45, 2.4, 1.6), 8, 4); egg(I(2.75, 65.1), R(.95, .85, .8), 6); egg(I(3.6, 64.8), R(.6, .45, .45), 5); [egg(I(3.0, 61.3, d), R(1.9, .5, .45), 5, 3) for d in (-.8, .8)]


def cupola(c):
    """square foot, ring drum, dome, little lantern"""
    prism("CRM", [(c[0] + i * 6.5, c[1] + j * 6.5) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))], 58.8, 60.7, SOOT)
    n = 12; lathe("CRM", c, [(6.5, 60.6), (6.5, 64.6), (7.3, 65.2), (7.3, 65.9), (6.2, 66.1)], n, [W_, W_, SOOT, SOOT]); lathe("BRK", c, [(6.1, 66), (6.1, 69)], n); lathe("CRM", c, [(6.1, 68.8), (6.9, 69.4), (6.9, 70.1), (6.2, 70.2)], n, [W_, SOOT, SOOT])
    lathe("CRM", c, [(6.25, 70.2), (6.4, 72.2), (5.9, 74.6), (4.6, 76.8), (2.6, 78.4), (1.8, 78.8)], 14, DOME); lathe("CRM", c, [(1.7, 78.7), (1.5, 80.4), (2.3, 80.8), (1.9, 81.8), (.7, 82.7), (.2, 83.4), (.08, 86.4)], 6, GREY)
    for i in range(n):                                    # a brick field with a cream ring on every face, posts over it
        a = 2 * math.pi * (i + .5) / n; t = np.array([-math.sin(a), math.cos(a)]); o = np.array([math.cos(a), math.sin(a)]); m = np.array(c) + o * 6.5 * math.cos(math.pi / n); e = Edge(tuple(m + t * 1.5), tuple(m - t * 1.5))
        e.face("BRK", 0, 3, .06, 61.1, 64.3); e.ring("CRM", 1.5, 62.7, .8, 1.3, 0, .2, 8, f=""); e.face("CRM", 1.15, 1.85, -.1, 66.1, 68.9) if i % 2 == 0 else None


def side(p, q, n, cols=True):
    """north and south, where no straight photo exists: the same bays as flat pictures between real columns and cornices"""
    e = Edge(p, q); w = e.L / n
    for i in range(n): a, b = i * w, (i + 1) * w; e.pic("side0", a, b, 0, 1.2, 13.4); e.pic("side1", a, b, 0, G, C1); e.pic("side2", a, b, 0, E1, C2)
    if cols: posts(e, [i * w for i in range(1, n)], False)
    line([p, q])


def court(path, n):
    for (p, q), m in zip(zip(path, path[1:]), n):
        e = Edge(p, q); w = e.L / m
        for i in range(m): a, b = i * w, (i + 1) * w; e.pic("court1", a, b, 0, .5, 13.4); e.pic("court1", a, b, 0, G, C1, .04); e.pic("court2", a, b, 0, E1, C2, .04)
    simple = lambda b, h: [(0, b), K, (.28, b + .12), K, (.28, b + h - 1.2), ("ORN", "dent", W_), (1.2, b + h - .3), D, (-.2, b + h)]
    for pr in ([(.25, -7), ("CRM", None, SHADE), (.25, .5)], simple(13.4, 3.3), simple(C1, 3.9), simple(C2, 2.4), para(E2, PT)): sweep(path, pr, caps=(0, 0))

"""secretariat30_front.py: the south middle block: street front with giant arch, clock and drive-through (f022), court front with two carved gables"""
from secretariat30_kit import *
U0, U1, V0, V1 = -42.1, 43.6, -35.0, 67.6; C0 = .7


def step(e, a, b, d, y0, y1, holes=(), f="stb"): e.wall("BRK", a, b, d, y0, y1, holes, 1.0, 6, f=f); [quad("BRK", e.P(x, 0, y0), e.P(x, d, y0), e.P(x, d, y1), e.P(x, 0, y1), e.U * s) for x, s in ((a, -1), (b, 1))] if d else None


def pil(e, x, d, y0, y1, w=.75): e.box("BRK", x - w, x + w, d, d + .45, y0, y1 - 1.7, "fse"); e.box("ART", x - w - .3, x + w + .3, d, d + .75, y1 - 1.7, y1, "fse", W_, cell("ART", "cap"))


def moulds(e, parts, L):
    """a moulding that follows the steps of the front: parts (a, b, depth); L (y0, y1, proud, teeth)"""
    for y0, y1, p, t in L:
        for a, b, d in parts:
            o = 0 if d == 0 else p; e.box("ART", a - o, b + o, 0 if d == 0 else 0, d + p, G + y0, G + y1, "ftbse" if d else "ftb")
            if t: dent(e, a - o, b + o, d + p + .06, G + y0 + .3, G + y1 - .3)


def south():
    e = front(V1, "s"); c = C0; I, M_, O = 9.6, 27.0, 42.9; P = [(c - 42.8, c - M_, 0), (c - M_, c - I, .9), (c + I, c + M_, .9), (c + M_, c + 42.9, 0)]
    for s in (-1, 1):
        X = lambda *q: tuple(sorted(c + s * k for k in q)); a, b = X(M_, 42.85); m = c + s * 32.8; g = c + s * 18.3
        e.wall("BRK", a, b, 0, BASE, G + 54, [], 1.0); step(e, *X(I, M_), .9, BASE, G + 16, [(g - 2.4, g + 2.4, G + 5, G + 14.2, False)]); step(e, *X(I, M_), .9, G + 16, G + 34, [(g - 2.6, g + 2.6, G + 21, G + 29.2, True)]); step(e, *X(I, M_), .9, G + 34, G + 54)
        art(e, "bq", g - 3.2, g + 3.2, -.05, G + 3.9, G + 15.2, .4); art(e, "tw", g - 3.5, g + 3.5, -.08, G + 19.6, G + 32.6, .6); archivolt(e, g, G + 29.2, 2.6, .8, 1.05, 6); art(e, "sp", g - 3.6, g + 3.6, 1.0, G + 39.2, G + 47.6, .5)
        art(e, "bq", m - 2.5, m + 2.5, .1, G + 4.2, G + 14.8, .3); art(e, "sg", m - 2.2, m + 2.2, .1, G + 19.4, G + 31.6, .4); art(e, "sg", m - 2.0, m + 2.0, .1, G + 39.4, G + 48, .4)
        for q, d in ((X(40.5, 42.9), 0), (X(24.7, M_), .9), (X(I + .6, 12.7), .9)): art(e, "quo", *q, d + .2, G + 2.2, G + 16)
        for k, d in ((41.6, 0), (38.6, 0), (25.8, .9), (23.4, .9), (13.4, .9), (11.2, .9)): pil(e, c + s * k, d, G + 18.5, G + 33.5); pil(e, c + s * k, d, G + 38, G + 49)
        moulds(e, [(*X(M_, 42.9), 0), (*X(I, M_), .9)], [(1.6, 2.2, .3, 0), (16.0, 18.5, .8, 0), (33.5, 38.0, .9, 1), (49.0, 51.2, 1.1, 1), (53.3, 54.0, .3, 0)])
        art(e, "carve", *X(5.2, I), .40, G + 44.6, G + 49.0, part=(0, 0, .45, 1))
    # middle: drive-through, two tall windows, the giant arch with the little window pair, all set back
    a, b = c - I, c + I; e.wall("BRK", a, b, -.8, BASE, G + 16.0, [(-7.2, 6.6, BASE, G + 14.6, False)], 1.4, f="st"); e.box("ART", a, b, -.8, .7, G + 14.6, G + 18.5, "ftb"); dent(e, a, b, .76, G + 15.1, G + 17.0)
    e.wall("BRK", a, b, -.8, G + 18.5, G + 34, [(c + k - 2.5, c + k + 2.5, G + 20.4, G + 29.0, True) for k in (-3.7, 3.7)], .9, 6, f="sb")
    for k in (-3.7, 3.7): art(e, "ga", c + k - 3.4, c + k + 3.4, -1.65, G + 20.4, G + 32.0, .8); archivolt(e, c + k, G + 29.0, 2.5, .7, -.68, 6)
    e.box("ART", a, b, -.8, .1, G + 33.5, G + 37.6, "ftb"); dent(e, a, b, .16, G + 34.6, G + 36.4); e.face("ART", a, b, -2.4, G + 37.6, G + 51, None, (232, 224, 210)); art(e, "sp", c - 4.8, c + 4.8, -2.3, G + 39.0, G + 47.4, .8); [art(e, "carve", c + k - 2.1, c + k + 2.1, -2.25, G + 41, G + 44.6, part=(.03, 0, .45, 1)) for k in (-6.2, 6.2)]
    r0, r1, ys, n = 7.7, 9.5, G + 41.3, 12; A = [(math.cos(math.pi * i / n), math.sin(math.pi * i / n)) for i in range(n + 1)]                      # arch ring, reveal, brick corners
    for (x, y), (x1, y1) in zip(A, A[1:]):
        Q = lambda r, p, d: e.P(c + r * p[0], d, ys + r * p[1]); p, q = (x, y), (x1, y1); quad("ART", Q(r0, p, .9), Q(r1, p, .9), Q(r1, q, .9), Q(r0, q, .9), e.N); quad("ART", Q(r0, p, .9), Q(r0, q, .9), Q(r0, q, -2.4), Q(r0, p, -2.4), -e.U * (x + x1) - np.array([0, y + y1, 0]), None, LOW)
        quad("BRK", Q(r1, p, .3), Q(r1, q, .3), e.P(c + r1 * x1, .3, G + 51.6), e.P(c + r1 * x, .3, G + 51.6), e.N); quad("ART", Q(r1, p, .3), Q(r1, q, .3), Q(r1, q, .9), Q(r1, p, .9), e.U * (x + x1) + np.array([0, y + y1, 0]))
    for s in (-1, 1): x0, x1 = sorted((c + s * r0, c + s * r1)); e.face("ART", x0, x1, .9, G + 18.5, ys); quad("ART", e.P(c + s * r0, -2.4, G + 18.5), e.P(c + s * r0, .9, G + 18.5), e.P(c + s * r0, .9, ys), e.P(c + s * r0, -2.4, ys), -e.U * s, None, LOW)
    e.box("ART", c - 1, c + 1, .9, 1.4, G + 48.8, G + 51.6, "ftse"); e.box("ART", a, b, .3, 1.3, G + 51.6, G + 52.3, "ftb")
    # gable with the clock
    F = [(c - 20, G + 54), (c - 9.6, G + 54), (c - 9.6, G + 52.3), (c + 9.6, G + 52.3), (c + 9.6, G + 54), (c + 20, G + 54), (c, G + 61.4)]; e.poly("BRK", [F[6]] + F[:6], .9); s_ = Edge(e.P(0, -.6, 0)[[0, 2]], e.P(-100, -.6, 0)[[0, 2]]); s_.poly("BRK", [(-c - 20, G + 54), (-c + 20, G + 54), (-c, G + 61.4)], 0)
    for s in (-1, 1): p, q = (c + s * 20.8, G + 53.9), (c, G + 61.3); quad("ART", e.P(p[0], 1.3, p[1]), e.P(q[0], 1.3, q[1]), e.P(q[0], 1.3, q[1] + .9), e.P(p[0], 1.3, p[1] + .9), e.N); quad("ART", e.P(p[0], 1.3, p[1] + .9), e.P(q[0], 1.3, q[1] + .9), e.P(q[0], -.7, q[1] + .9), e.P(p[0], -.7, p[1] + .9), e.U * s * .35 + np.array([0, 1, 0])); quad("ART", e.P(p[0], 1.3, p[1]), e.P(q[0], 1.3, q[1]), e.P(q[0], .9, q[1]), e.P(p[0], .9, p[1]), np.array([0, -1.0, 0]), None, LOW)
    e.disc("ART", c, G + 55.6, 3.9, 1.25, 20, lambda x, z: (lambda q: ((q[0][0] + q[1][0]) / 2 + x * (q[1][0] - q[0][0]) / 2, (q[0][1] + q[2][1]) / 2 - z * (q[0][1] - q[2][1]) / 2))(cell("ART", "clock"))); e.disc("LIT", c, G + 55.6, 3.0, 1.32, 16, lambda x, z: (lambda q: ((q[0][0] + q[1][0]) / 2 + .77 * x * (q[1][0] - q[0][0]) / 2, (q[0][1] + q[2][1]) / 2 - .77 * z * (q[0][1] - q[2][1]) / 2))(cell("ART", "clock"))); e.ring("ART", c, G + 55.6, 3.9, 3.95, .9, 1.25, 20, f="o"); e.box("ART", c - 7.8, c + 7.8, .9, 1.5, G + 59.4 - 1.1, G + 59.4 - .4, "ftbse") if False else None


def court():
    e = front(V0, "n"); c = -C0; O, I = 42.8, 21.0; P = [(c - O, c - I, .8), (c + I, c + O, .8)]; D = [(c - I + 1.15, c + I - 1.15, 0)]
    e.wall("BRK", c - I, c + I, 0, BASE, G + 54, [(c - 5, c + 5, BASE, G + 8.4, True)], 1.4, 6, f="s"); archivolt(e, c, G + 8.4, 5, 1.1, .14, 8)
    for a, b, d in P: step(e, a, b, d, BASE, G + 51.2)
    moulds(e, D + P, [(-7.0, 2.2, .25, 0)] if False else [(16.0, 18.5, .8, 0), (33.5, 38.0, .9, 1), (49.0, 51.2, 1.1, 1)]); e.box("ART", c - I, c + I, -.4, .3, G + 53.3, G + 54, "ftb")
    for a, b, d in [(c - I, c - 6.4, 0), (c + 6.4, c + I, 0)] + P: e.face("BRK", a, b, d + .2, BASE, G + 2.2, None, (214, 206, 200)); e.face("ART", a + 2.5, b - 2.5, d + .07, G + 7.6, G + 8.8)
    for x in (c - 13.6, c + 13.6): bay(e, x, ("tw", None, None))
    for x in (c - 13.6, c, c + 13.6): bay(e, x, (None, "ga1", None)); [bay(e, x + k, (None, None, "tri")) for k in (-3.3, 3.3)]
    for x in (c - 20, c - 6.9, c + 6.9, c + 20): pil(e, x, 0, G + 18.5, G + 33.5, .9); pil(e, x, 0, G + 38, G + 49, .8)
    for a, b, d in P:
        m = (a + b) / 2; bay(e, m, ("tw", "ga1", "tri"), d); [(pil(e, x, d, G + 18.5, G + 33.5, .9), pil(e, x, d, G + 38, G + 49, .8)) for x in (a + 1.2, m - 5.6, m + 5.6, b - 1.2)]; [art(e, "quo", *q, d + .2, G + 2.2, G + 16) for q in ((a, a + 2.4), (b - 2.4, b))]
        e.poly("BRK", [(a, G + 51.2), (b, G + 51.2), (b, G + 53.6), (m, G + 61.4), (a, G + 53.6)], d); w = 8.4; e.face("ART", m - w, m + w, d + .12, G + 51.9, G + 57.2 - 1.2, cell("ART", "carve"), W_)
        for s in (-1, 1): p, q = (m + s * 11.8, G + 53.0), (m, G + 61.2); quad("ART", e.P(p[0], d + .7, p[1]), e.P(q[0], d + .7, q[1]), e.P(q[0], d + .7, q[1] + 1.2), e.P(p[0], d + .7, p[1] + 1.2), e.N); quad("ART", e.P(p[0], d + .7, p[1] + 1.2), e.P(q[0], d + .7, q[1] + 1.2), e.P(q[0], -14, q[1] + 1.2), e.P(p[0], -14, p[1] + 1.2), e.U * s * .7 + np.array([0, 1, 0]), None, (200, 160, 150)); quad("ART", e.P(p[0], d + .7, p[1]), e.P(q[0], d + .7, q[1]), e.P(q[0], d, q[1]), e.P(p[0], d, p[1]), np.array([0, -1.0, 0]), None, LOW)


def middle():
    south(); court(); Q = rect(U0, U1, V0, V1)
    for s, cut in (("w", (V0, -17.6, 43.9, V1)), ("e", (V0, -15.4, 47.4, V1))):                      # sides over and beside the wings
        e, a, b = Q[s]; e.face("BRK", a, b, 0, G + 30, G + 54); [e.box("ART", a, b, 0, d, G + y0, G + y1, "ftb") for y0, y1, d in ((33.5, 38, .9), (49, 51.2, 1.1), (53.3, 54, .3))]; dent(e, a, b, .96, G + 35, G + 36.8)
        for v0, v1 in ((cut[0], cut[1]), (cut[2], cut[3])): x0, x1 = sorted((v0, v1) if s == "w" else (-v0, -v1)); e.face("BRK", x0, x1, 0, BASE, G + 30); bay(e, (x0 + x1) / 2, ("bq", "sg", None)); e.box("ART", x0, x1, 0, .8, G + 16, G + 18.5, "ftb")
        [bay(e, a + (b - a) * (i + .5) / 6, (None, None, "sp")) for i in range(6)]
    hip("ROF", U0 + 1.2, U1 - 1.2, V0 + 1, V1 - 1.6, G + 52.5, G + 60.5, 14, eave=0, col=ROOF); g = (150, 140, 124)
    for u, n in ((-7.2, 1), (6.6, -1)): quad("ART", (u, G - .2, V1 - 2.3), (u, G - .2, V0 + 1), (u, G + 14.6, V0 + 1), (u, G + 14.6, V1 - 2.3), (n, 0, 0), cell("ART", "walk"))
    quad("ART", (-7.2, G + 14.6, V1 - 2.3), (6.6, G + 14.6, V1 - 2.3), (6.6, G + 14.6, V0 + 1), (-7.2, G + 14.6, V0 + 1), (0, -1, 0), None, (120, 112, 100)); s = Edge((0, V0 + 1.4), (100, V0 + 1.4)); s.wall("BRK", -7.2, 6.6, 0, G - .2, G + 14.6, [(C0 - 5, C0 + 5, G - .2, G + 8.4, True)], 0, 6, f="")
    for v in range(-30, 66, 12): quad("ART", (-7.2, G + .06, v), (6.6, G + .06, v), (6.6, G + .06, min(v + 12, V1 + .5)), (-7.2, G + .06, min(v + 12, V1 + .5)), (0, 1, 0), cell("ART", "pave"))
    quad("ART", (-7.2, G + .06, -30), (6.6, G + .06, -30), (6.6, G + .06, V0 - 1.0), (-7.2, G + .06, V0 - 1.0), (0, 1, 0), cell("ART", "pave", 0, 0, 1, .5)); solid("Drive", -7.4, 6.8, BASE, G + .06, V0 - 1.2, V1 + .5)
    solid("Middle", U0, -7.2, BASE, G + 54, V0, V1); solid("Middle", 6.6, U1, BASE, G + 54, V0, V1); solid("Middle", -7.2, 6.6, G + 14.6, G + 54, V0, V1); solid("Gate", -7.2, C0 - 5, BASE, G + 14.6, V0, V0 + 1.4); solid("Gate", C0 + 5, 6.6, BASE, G + 14.6, V0, V0 + 1.4)

"""hc30_mid.py: the gabled middle of the Pansodan front with its porch, all the roofs, the courtyard, the collision boxes"""
from hc30_corner import *
from hc30_tower import arcade, terrace, urn, edges, rectangle, TC
CU, V0, V1, PU = 130.0, -19.2, 22.2, 155.2; EV, AP = 55.7, 69.3; VM = (V0 + V1) / 2
YARD = (-94.0, 64.0, -64.0, 71.0)
SOLID = [(-146, 118, -5, 50, -127, -64), (-146, 118, -5, 50, 71, 131), (-146, -94, -5, 50, -64, 71), (64, 118, -5, 50, -64, 71), (-157, -146, -5, 54, -28, 16), (-180, -157, 13, 118, -18, 6), (118, 130, -5, 56, V0, V1), (130, 155, 13, 20, V0, V1), (-181.6, -157, 13, 20, -27, 15)]
SOLID += [(PU - 1.8, PU, -5, 13, a, b) for a, b in ((V0, V0 + 9.4), (V1 - 9.4, V1), (V0 + 13.6, V0 + 15.8), (V1 - 15.8, V1 - 13.6))] + [(CU, CU + 5, -5, 13, a, a + 1.8) for a in (V0, V1 - 1.8)] + [(PU - 5, PU - 1.8, -5, 13, a, a + 1.8) for a in (V0, V1 - 1.8)]
SOLID += [(-181.6, -179.8, -5, 13, TC + a, TC + b) for a, b in ((-21, -14.4), (-9.6, -5), (5, 9.6), (14.4, 21))] + [(u, u + 8, -5, 13, TC + a, TC + a + 1.8) for a in (-21, 19.2) for u in (-179.8, -165)]


def front():
    e = Edge((CU, V1), (CU, V0)); L, c = e.L, e.L / 2; X = (3.9, L - 3.9); e.pic("porch", c - 4.6, c + 4.6, .05, 0, 11.8, .9); e.face("ORN", 0, L, 0, 1.2, 13.4, orn("stripe", 0, L))
    H = [(x - 1.1, x + 1.1, 22.0, 27.4, 0) for x in X] + [(c + s * 8.6 - 1.4, c + s * 8.6 + 1.4, 26.2, 29.6, 0) for s in (-1, 1)] + [(c - 3.9, c + 3.9, 17.4, 25.6, 1)]; e.wall("BRK", 0, L, 0, G, C1, H, .8, 12)
    for x in X: aedicule(e, x, 22.0, 27.4, 2.2, "tri", 0, "louv")
    for s in (-1, 1): x = c + s * 8.6; e.pic("sq", x - 1.4, x + 1.4, -.8, 26.2, 29.6, .2); frame(e, x, 1.4, 26.2, 29.6); e.box("CRM", x - 2.6, x + 2.6, 0, .4, 24.6, 25.4, "ftbse"); e.pic("tall", x - 1.2, x + 1.2, .06, 17.6, 24.4, .2)
    e.face("CRM", c - 3.9, c + 3.9, -.8, 24.9, 25.7); [e.pic("tall", c + (j - 1) * 2.6 - 1.2, c + (j - 1) * 2.6 + 1.2, -.8, 17.4, 24.9, .2) for j in range(3)]; e.pic("lun", c - 3.9, c + 3.9, -.8, 25.7, 29.6)
    [e.box("CRM", c + x - .16, c + x + .16, -.8, -.5, 25.7, 29.2, "fse") for x in (-1.9, 1.9)]; e.ring("CRM", c, 27.2, 1.05, 1.6, -.8, .15, 14); e.disc("LIT", c, 27.2, 1.0, -.6, 10, lambda a, b: (300 / 1024, 700 / 1024)); e.box("CRM", c - 4.6, c + 4.6, 0, .4, 24.8, 25.6, "ftb"); e.box("CRM", c - .5, c + .5, 0, .6, 28.8, C1, "fse"); e.ring("BRK", c, 25.6, 3.9, 4.7, 0, .28, 10, 0, 180, W_, "")
    for x in (c - 11, c - 5.6, c + 5.6, c + 11): e.col(x, 0, G, C1, .55, 1.7)
    r = 9.6; sp = 41.6; e.wall("BRK", 0, L, 0, E1, 52.4, [(X[0] - 1.1, X[0] + 1.1, 37.0, 44.2, 0), (X[1] - 1.1, X[1] + 1.1, 37.0, 44.2, 0), (c - r, c + r, 34.6, sp, 1)], .9, 16); [aedicule(e, x, 37.0, 44.2, 2.2, "arc", 0, "louv", False) for x in X]; [e.box("CRM", x - 2.7, x + 2.7, 0, .7, 36.4, 36.95, "ftbse") for x in X]
    e.face("BRK", c - r, c + r, -.9, 34.6, 51.2); e.ring("BRK", c, sp, r, r + 2.0, 0, .35, 16, 0, 180, W_, ""); e.box("CRM", c - 9.2, c + 9.2, -.9, .1, 43.5, 44.3, "ftb")
    for s in (-8.0, -2.68, 2.68, 8.0): e.pic("tall", c + s - 1.42, c + s + 1.42, -.82, 37.0, 43.5, .35); e.box("ORN", c + s - 1.9, c + s + 1.9, -.9, .1, 34.7, 36.9, "ft", W_, orn("bal", 0, 3.8))
    for s in (-1, 1): e.pic("arch", c + s * 2.68 - 1.35, c + s * 2.68 + 1.35, -.82, 44.9, 48.2, .35); e.ring("BRK", c + s * 2.68, 46.9, 1.4, 2.2, -.9, -.45, 8, 0, 180, W_, ""); e.col(c + s * 5.35, -.6, 36.9, 43.5, .55, 1.4); e.box("CRM", c + s * 5.35 - .5, c + s * 5.35 + .5, -.9, .1, 44.3, 48.0, "fse"); e.pic("sq", c + s * 7.35 - .9, c + s * 7.35 + .9, -.84, 44.4, 46.6)
    e.col(c, -.6, 36.9, 43.5, .45, 1.2); e.box("CRM", c - .4, c + .4, -.9, .2, 44.3, 51.0, "fse"); e.box("CRM", c - .65, c + .65, 0, .7, 50.6, 52.4, "fse")
    for x in (.6, 7.9, L - 7.9, L - .6): e.box("CRM", x - .18, x + .18, 0, .5, E1 + .1, 54.6, "fse", IRON); e.box("CRM", x - .18, x + .18, 0, .5, G, 30.4, "fse", IRON)


def frame(e, c, w, y0, y1):
    for s in (-1, 1): a, b = sorted((c + s * w, c + s * (w + .5))); e.box("CRM", a, b, 0, .3, y0 - .5, y1 + .6, "fse")
    e.box("CRM", c - w, c + w, 0, .3, y1, y1 + .6, "fb"); e.box("CRM", c - w, c + w, 0, .4, y0 - .5, y0, "ft")


def east():
    front(); P = [(EF_, V1), (CU, V1), (CU, V0), (EF_, V0)]
    for e in (Edge(P[0], P[1]), Edge(P[2], P[3])):
        c = e.L / 2; e.face("ORN", 0, e.L, 0, 1.2, 13.4, orn("stripe", 0, e.L))
        for y0, y1, f, t, hd in ((G, C1, 22.0, 27.4, "tri"), (E1, 52.4, 37.0, 44.2, "arc")): e.wall("BRK", 0, e.L, 0, y0, y1, [(c - 1.1, c + 1.1, f, t, 0)], .7); aedicule(e, c, f, t, 2.2, hd, 0, "louv")
    B = 92.0; Q = [(B, V1), (CU, V1), (CU, V0), (B, V0)]; sweep(P, PLINTH, caps=(0, 0)); sweep(P, ent(13.4, 3.3, 1.0), caps=(0, 0)); sweep(P, ent(C1, 3.9), caps=(1, 1)); sweep(Q, [(0, 52.3), K, (.25, 52.4), K, (.25, 53.6), ("ORN", "dent", W_), (.6, 54.7), K, (1.3, 54.95), D, (1.3, EV), D, (-.3, EV + .1)], caps=(1, 1))
    for v, n in ((V1, 1), (V0, -1)): quad("BRK", (B, 49, v), (EF_, 49, v), (EF_, 52.4, v), (B, 52.4, v), (0, 0, n))
    o = 1.6; E, A = EV - .5, AP + .3                       # gable roof, cream gable wall, the raking ledge with its teeth
    for s, v in ((1, V1), (-1, V0)): quad("ROF", (B - 26, E, v + s * o), (CU + o, E, v + s * o), (CU + o, A, VM), (B - 26, A, VM), (0, 1, s * .6))
    e = Edge((CU, V1 + o), (CU, V0 - o)); L, c = e.L, e.L / 2; e.poly("CRM", [(1.6, EV), (L - 1.6, EV), (c, AP - .9)], .05); tri("BRK", (B, EV, V0), (B, EV, V1), (B, AP, VM), (-1, 0, 0))
    for s in (0, 1):
        X = lambda x: x if s == 0 else L - x; T = lambda x, d, y: e.P(X(x), d, y); k = 1.15; a, b = (0, E - k), (c, A - k); nn = np.array([0, 1.0, 0])
        quad("CRM", T(a[0], o, a[1]), T(b[0], o, b[1]), T(b[0], o, b[1] + k), T(a[0], o, a[1] + k), e.N, None, SOOT); quad("CRM", T(a[0], 0, a[1]), T(b[0], 0, b[1]), T(b[0], o, b[1]), T(a[0], o, a[1]), -nn, None, SHADE)
        for i in range(1, 9): x = c * i / 9; y = a[1] + (b[1] - a[1]) * i / 9; q = [T(x + m, .05, y - .75 + (m > 0) * .4) for m in ()]; x0, x1 = sorted((X(x - .35), X(x + .35))); e.box("CRM", x0, x1, .05, 1.1, y - .9, y + .3, "fse", SHADE)
    porch()


EF_ = 116.5


def porch():
    P = [(CU, V1), (PU, V1), (PU, V0), (CU, V0)]; S, F, N = [Edge(p, q) for p, q in zip(P, P[1:])]; c = F.L / 2
    arcade(F, [(c - 11.3, c - 7.1, -5.4, 7.4, 1), (c - 4.9, c + 4.9, -5.4, 6.2, 1), (c + 7.1, c + 11.3, -5.4, 7.4, 1)]); [arcade(e, [(e.L / 2 - 4.8, e.L / 2 + 4.8, -5.4, 6.2, 1)]) for e in (S, N)]
    terrace(P, (1, 1, 1)); quad("CRM", *[(u, 17.28, v) for u, v in rectangle(CU, PU, V0, V1)], (0, 1, 0), None, SOOT); quad("CRM", *[(u, 13.2, v) for u, v in rectangle(CU, PU - 1.8, V0 + 1.8, V1 - 1.8)], (0, -1, 0), None, SHADE)


def hip(u0, u1, v0, v1, y0, y1, along, vent=()):
    """hipped roof; vent: the sides where the ridge ends in a little boarded gable"""
    m = (v0 + v1) / 2 if along == "u" else (u0 + u1) / 2; h = ((v1 - v0) if along == "u" else (u1 - u0)) / 2 - 5; a, b = ((u0 + h, m), (u1 - h, m)) if along == "u" else ((m, v0 + h), (m, v1 - h))
    if a[0] > b[0] or a[1] > b[1]: a = b = ((u0 + u1) / 2, (v0 + v1) / 2)
    E = [(u0, y0, v0), (u1, y0, v0), (u1, y0, v1), (u0, y0, v1)]; A, B = (a[0], y1, a[1]), (b[0], y1, b[1])
    if along == "u": F = [([E[0], E[1], B, A], (0, 1, -1)), ([E[2], E[3], A, B], (0, 1, 1)), ([E[3], E[0], A], (-1, 1, 0)), ([E[1], E[2], B], (1, 1, 0))]
    else: F = [([E[3], E[0], A, B], (-1, 1, 0)), ([E[1], E[2], B, A], (1, 1, 0)), ([E[0], E[1], A], (0, 1, -1)), ([E[2], E[3], B], (0, 1, 1))]
    for P, n in F: (quad if len(P) == 4 else tri)("ROF", *P, n)


def gablet(p, n, y, w=6.5, h=4.2, d=9.0):
    """the white boarded little gable high on a corner roof; p (u, v) = its foot, n = the way it looks"""
    n = np.array(n, float); e = Edge(tuple(np.array(p) - np.array([n[1], -n[0]]) * w), tuple(np.array(p) + np.array([n[1], -n[0]]) * w)); c = e.L / 2; e.poly("CRM", [(.8, y), (e.L - .8, y), (c, y + h - .6)], 0, GREY)
    for s in (0, 1):
        X = lambda x: x if s == 0 else e.L - x; sg = -1 if s == 0 else 1; quad("ROF", e.P(X(0), .7, y - .1), e.P(c, .7, y + h), e.P(c, -d, y + h), e.P(X(0), -d, y - .1), e.U * sg * h + np.array([0, w, 0])); quad("CRM", e.P(X(0), .72, y - .7), e.P(c, .72, y + h - .7), e.P(c, .72, y + h), e.P(X(0), .72, y - .1), e.N, None, (250, 250, 250))


def roofs():
    W, E, N, S = -143.0, 115.0, -113.5, 121.5; a, b, c, d = YARD; y0, y1 = 48.2, 62.3; I = 1.2
    def saddle(u0, u1, v0, v1, along):
        m = (v0 + v1) / 2 if along == "u" else (u0 + u1) / 2
        if along == "u": quad("ROF", (u0, y0, v0), (u1, y0, v0), (u1, y1, m), (u0, y1, m), (0, 1, -.6)); quad("ROF", (u0, y0, v1), (u1, y0, v1), (u1, y1, m), (u0, y1, m), (0, 1, .6))
        else: quad("ROF", (u0, y0, v0), (u0, y0, v1), (m, y1, v1), (m, y1, v0), (-.6, 1, 0)); quad("ROF", (u1, y0, v0), (u1, y0, v1), (m, y1, v1), (m, y1, v0), (.6, 1, 0))
    saddle(-88, 60, N, c - I, "u"); saddle(-88, 60, d + I, S, "u"); saddle(W, a - I, -76, -38, "v"); saddle(W, a - I, 26, 80, "v"); saddle(b + I, E, -76, 80, "v")
    for v, n in ((-38, 1), (26, -1)): tri("CRM", (W, y0, v), (a - I, y0, v), ((W + a) / 2, y1, v), (0, 0, n), None, GREY)
    for u0, u1, su in ((-145.0, -88, -1), (60, 117.0, 1)):
        for v0, v1, sv in ((-126, -70, -1), (75.6, 130, 1)): hip(u0, u1, v0, v1, 55.4, 70.5, "v"); gablet(((u0 + u1) / 2 + su * 9.5, (v0 + v1) / 2), (su, 0), 65.2); inner(u0, u1, v0, v1, su, sv)
    # the middle block of the west wing: flat top, a wide thin tin roof on posts, the big red dome
    u0, u1, v0, v1 = -145, -83, -36, 24; quad("CRM", *[(u, 48.4, v) for u, v in rectangle(u0, u1, v0, v1)], (0, 1, 0), None, SHADE); P = rectangle(-141, -80, -39, 27); q = (-114.0, TC)
    prism("ROF", (P, [(q[0] + x, q[1] + y) for x, y in ((-7, -7), (-7, 7), (7, 7), (7, -7))]), 56.4, 60.4, W_, False); prism("ROF", (P[::-1], [(q[0] + (x - q[0]) * .9, q[1] + (y - q[1]) * .9) for x, y in P[::-1]]), 56.1, 56.0, SHADE, False); quad("CRM", *[(u, 56.1, v) for u, v in P], (0, -1, 0), None, IRON)
    for u, v in [(x, y) for x in (-139, -82) for y in (-37, -6, 25)]: prism("CRM", ngon((u, v), .35, 4), 48.4, 56.1, IRON, False)
    lathe("BRK", q, [(9.3, 48.4), (9.3, 62.0)], 12); lathe("CRM", q, [(9.3, 61.9), (9.9, 62.3), (9.6, 63.0), (9.3, 65.8), (8.2, 69.0), (6.0, 71.6), (3.0, 73.2), (.5, 73.8), (.4, 75.0), (.08, 76)], 12, [SOOT, SOOT] + [DOME] * 5 + [GREY] * 2)


def inner(u0, u1, v0, v1, su, sv):
    """brick under the eaves of a corner roof where it stands over the lower wing roofs"""
    u, v = (u1 if su < 0 else u0), (v1 if sv < 0 else v0); n = (1 if su < 0 else -1); m = 1 if sv < 0 else -1
    quad("BRK", (u, 47, v0), (u, 47, v1), (u, 55, v1), (u, 55, v0), (n, 0, 0)); quad("BRK", (u0, 47, v), (u1, 47, v), (u1, 55, v), (u0, 55, v), (0, 0, m))


def yard():
    """the arcades round the lawn; the middle block of the west wing stands out into it"""
    a, b, c, d = YARD; k = 11.0; court([(a, 24), (a, d), (b, d), (b, c), (a, c), (a, -36), (a + k, -36), (a + k, 24), (a, 24)][::-1], [1, 6, 1, 3, 15, 13, 15, 5])

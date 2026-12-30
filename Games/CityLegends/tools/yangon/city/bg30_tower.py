"""bg30_tower.py: the eight-sided middle with gate, clock and dome, and the two end blocks with the pointed arch"""
from bg30_front import *
CV = -24.3                                                  # the dome's middle, behind the front wall
BODY = [(-15.6, -.4), (15.6, -.4), (22.6, -6.6), (22.6, -42.0), (15.6, -48.2), (-15.6, -48.2), (-22.6, -42.0), (-22.6, -6.6)]


def flank(s):
    """plain wall between the gate and the open walk, with a round-headed niche and a square panel"""
    a, b = (16.0, 28.0) if s > 0 else (-28.0, -16.0); c = (a + b) / 2; e = F
    e.wall("WAL", a, b, 0, BOT, 16.6, [(c - 3.2, c + 3.2, 8.0, 14.4, 0)], .3, f="ts"); e.face("WAL", c - 3.2, c + 3.2, -.3, 8.0, 14.4); e.wall("WAL", a, b, 0, 16.6, 31.2, [(c - 2.4, c + 2.4, 19.2, 24.0, 1)], .35, 8, f="ts"); e.face("WAL", c - 2.4, c + 2.4, -.35, 19.2, 26.5)
    e.box("WAL", a, b, 0, .18, BOT, 1.1, "ftse", RED); quad("WAL", *[e.P(x, d, 31.2) for x, d in ((a, 0), (b, 0), (b, -8), (a, -8))], (0, 1, 0), None, SOOT); x = b if s > 0 else a
    quad("WAL", *[e.P(x, d, y) for d, y in ((0, V0), (-8, V0), (-8, 31.2), (0, 31.2))], e.U * s)
    for x in (a + 1.2, b - 1.2): e.box("WAL", x - 1.0, x + 1.0, 0, .32, 25.6, 26.7, "ftbse", RED); e.box("WAL", x - 1.0, x + 1.0, 0, .2, V0 - .1, V0 + .7, "ftbse", RED)


def gate():
    e = F
    for s in (-1, 1):
        a, b = sorted((s * 10.0, s * 16.0)); e.box("WAL", a, b, -.4, 1.5, BOT, 27.6, "fse"); [e.box("WAL", a - .07, b + .07, 0, 1.62, y, y + .24, "ftbse", RED) for y in [1.2 + 1.72 * i for i in range(15)]]; e.box("WAL", a - .1, b + .1, 0, 1.68, BOT, .9, "ftse", RED)
        e.box("WAL", a - .3, b + .3, 0, 1.9, 27.3, 28.0, "ftbse", RED); e.box("WAL", a - .7, b + .7, 0, 2.3, 28.0, 28.7, "ftbse", RED)
        e.slab("WAL", [(s * 17.4, 28.7), (0, 34.4), (0, 33.2), (s * 13.8, 28.7)], 0, 2.2, RED); art(e, "louT", *sorted((s * 3.0, s * 6.6)), .72, 29.2, 30.6)
        pts = [(s * 10, 15.5), (s * 4.6, 15.5), (s * 4.9, 14.3), (s * 6.6, 14.1), (s * 7.6, 12.9), (s * 8.6, 12.6), (s * 9.2, 11.2), (s * 10, 11.0)]; e.poly("WAL", pts, -.2, RED); [quad("WAL", e.P(p[0], -.2, p[1]), e.P(q[0], -.2, q[1]), e.P(q[0], -.7, q[1]), e.P(p[0], -.7, p[1]), (-s, -1, 0), None, W_) for p, q in zip(pts[1:], pts[2:])]
        [e.face("WAL", *sorted((s * x0, s * x1)), -.12, y, y + .42, None, W_) for x0, x1, y in ((4.7, 6.8, 14.0), (6.6, 8.8, 12.55), (8.8, 10, 11.0))]
        e.face("RAL", s * 5.9 - .6, s * 5.9 + .6, -.35, V0, 26.5, pic("post"))
        quad("WAL", e.P(s * 10, -.4, V0), e.P(s * 10, -.4, 26.6), e.P(s * 10, -8, 26.6), e.P(s * 10, -8, V0), e.U * -s, None, SHADE)
        quad("WAL", *[(s * 10, y, v) for y, v in ((BOT, -.4), (15.5, -.4), (15.5, -48.2), (BOT, -48.2))], (-s, 0, 0), None, SHADE)                                 # the passage to the halls
        for i in range(4): n = Edge((-10, -44 + 10 * i), (-10, -36 + 10 * i)) if s < 0 else Edge((10, -36 + 10 * i), (10, -44 + 10 * i)); n.n, n.N = -n.n if n.n[0] * s > 0 else n.n, -n.N if n.N[0] * s > 0 else n.N; art(n, SHOP[i], .3, 7.7, .06, .4, 9.6, .8)
    e.poly("WAL", [(-13.8, 28.7), (13.8, 28.7), (0, 33.2)], .6); art(e, "louT", -2.1, 2.1, .74, 29.2, 32.0); e.box("WAL", -10, 10, -.6, .9, 26.6, 28.62, "ftb")
    e.box("WAL", -10, 10, -.6, .3, 15.5, V0, "fb"); e.box("WAL", -9.6, 9.6, .3, .42, 15.95, 17.6, "ftbse", BLUE); up(e, -10, 10, "G", "verB")
    quad("WAL", *[(u, 15.45, v) for u, v in ((-10, -.6), (10, -.6), (10, -48.2), (-10, -48.2))], (0, -1, 0), None, SHADE)
    e.box("ART", -10.6, 10.6, 1.2, 2.5, 32.7, 39.0, "f", W_, pic("sign")); e.box("WAL", -10.6, 10.6, 1.2, 2.5, 32.7, 39.0, "tbse", (190, 176, 140)); e.face("LIT", -10.6, 10.6, 2.6, 32.7, 39.0, pic("sign")); e.face("RAL", -9.6, 9.6, -.2, 39.6, 43.4, pic("name"))


def tower():
    n = len(BODY); E = [Edge(BODY[i], BODY[(i + 1) % n]) for i in range(n)]                       # front, then round by the west... each checked to look outward
    for i, e in enumerate(E):
        if (e.p + e.u * e.L / 2 + e.n - (0, CV)) @ e.n < 0: e = Edge(e.q, e.p)
        e.face("WAL", 0, e.L, 0, 15.5 if i == 4 else 28.0 if i in (0, 1, 7) else 30.8, 58.6); e.box("WAL", 0, e.L, 0, .22, 35.1, 36.2, "ftb", RED); c = e.L / 2
        if i == 4: [e.face("WAL", a, b, 0, BOT, 15.5) for a, b in ((0, 5.6), (e.L - 5.6, e.L))]
        if i == 0:
            for s in (-1, 1): e.box("WAL", *sorted((c + s * 10.4, c + s * 15.4)), 0, .4, 36.2, 57.2, "ftse")
            e.box("WAL", c - 6.2, c + 6.2, 0, .22, 56.6, 56.95, "fbse", SHADE); [e.box("WAL", c + s * 6.2 - .15, c + s * 6.2 + .15, 0, .22, 44.6, 56.6, "fse", SHADE) for s in (-1, 1)]
            e.ring("WAL", c, 50.9, 2.7, 4.3, 0, .6, 20, col=RED); q = pic("clock"); m = [(q[0][0] + q[1][0]) / 2, (q[0][1] + q[2][1]) / 2, (q[1][0] - q[0][0]) / 2]; uv = lambda x, y: (m[0] + x * m[2], m[1] - y * m[2]); e.disc("ART", c, 50.9, 2.75, .2, 16, uv); e.disc("LIT", c, 50.9, 2.7, .28, 16, uv); art(e, "win", c - 2.5, c + 2.5, .07, 55.4, 57.9)
        elif i in (1, 7): e.wall("WAL", c - 2.9, c + 2.9, .3, 40.5, 57.5, [(c - 1.8, c + 1.8, 49.8, 54.0, 0)], .25, f="ts"); art(e, "louv", c - 1.8, c + 1.8, .08, 49.8, 54.0)
        elif i in (2, 6): [art(e, "louv", x - 2.2, x + 2.2, .07, 54.6, 57.4) for x in (9, e.L - 9)]
    O, I = 27.6, 17.6; q = lambda h, y: [(x * h, y, CV + z * h) for x, z in ((-1, 1), (1, 1), (1, -1), (-1, -1))]; A, B, C = q(O, 58.9), q(I, 63.9), q(O - .1, 58.3)
    for i, nn in enumerate(((0, 1, .5), (.5, 1, 0), (0, 1, -.5), (-.5, 1, 0))):
        j = (i + 1) % 4; quad("ROF", A[i], A[j], B[j], B[i], nn); quad("WAL", C[i], C[j], A[j], A[i], (nn[0], 0, nn[2]), None, RED)
    quad("WAL", *C, (0, -1, 0), None, SHADE)
    oc = lambda r, h=9.3: [(x, CV + z) for x, z in ((h, r), (r, h), (r, -h), (h, -r), (-h, -r), (-r, -h), (-r, h), (-h, r))]; prism("WAL", oc(19.6), 58.9, 70.4, W_, True); prism("WAL", oc(19.9), 69.8, 70.45, (222, 216, 210)); art(F, "dark", 1.0, 3.8, CV + 19.72, 67.9, 68.8)
    smooth("WAL", (0, CV), [(18.9, 70.4), (18.7, 71.6), (18.0, 73.6), (17.55, 74.8)], 28); smooth("WAL", (0, CV), [(17.8, 74.4), (17.5, 75.8), (17.0, 76.0)], 28, RED); smooth("WAL", (0, CV), [(17.15, 75.7), (15.9, 78.2), (13.6, 81.1), (10.4, 83.6), (6.4, 85.4), (2.6, 86.15), (.05, 86.25)], 28)
    for k in range(4):
        a = k * math.pi / 2; o = np.array([math.cos(a), math.sin(a)]); t = np.array([o[1], -o[0]]); m = np.array([0, CV]) + o * 16.95; e = Edge(tuple(m - t * 3), tuple(m + t * 3)); e = e if e.n @ o > 0 else Edge(tuple(m + t * 3), tuple(m - t * 3))
        e.ring("WAL", 3, 77.9, 1.45, 1.8, -3.5, 0, 10); q = pic("port"); e.disc("ART", 3, 77.9, 1.5, -.25, 10, lambda x, y: (q[0][0] + (q[1][0] - q[0][0]) * (x + 1) / 2, q[0][1] + (q[2][1] - q[0][1]) * (y + 1) / 2))
    lathe("WAL", (0, -4.2), [(.16, 64), (.1, 81)], 5, GREY)


def block(s):
    """end block: striped piers, pointed arch with white iron scrolls, stepped top"""
    e = F; X = lambda *x: sorted(s * (154.3 + v) for v in x); D = .6; c = s * 177.65; a, b = X(7, 39.7)
    for x0, x1 in (X(0, 7), X(39.7, 46.7)):
        m = (x0 + x1) / 2; e.wall("WAL", x0, x1, 0, BOT, 28.8, [(m - 1.3, m + 1.3, V0 + .6, 25.2, 0)], .8, f="ts"); art(e, "dark", m - 1.3, m + 1.3, -.8, V0 + .6, 25.2); e.box("WAL", x0, x1, 0, .18, BOT, 1.1, "ftse", RED); e.box("WAL", x0, x1, 0, .45, 9.25, 10.15, "ftbse", RED); quad("WAL", *[e.P(x, d, 28.8) for x, d in ((x0, 0), (x1, 0), (x1, -8), (x0, -8))], (0, 1, 0), None, SOOT)
    for x, z in ((X(0)[0], -s), (X(46.7)[0], s)): quad("WAL", *[e.P(x, d, y) for d, y in ((0, V0), (-8, V0), (-8, 28.8), (0, 28.8))], e.U * z)
    earch(e, a, b, D, BOT, 47.6, c, 8.0, BOT, 24.0, 13.4, 1.8, 14); hoop(e, c, 24.0, (8.0, 13.4), (9.5, 15.4), D, D + .5, 14); e.box("WAL", c - 1.0, c + 1.0, D, D + .8, 36.6, 40.2, "ftbse", RED)
    fan(e, "grill", c, 24.0, 8.0, 13.4, D - 1.8, 14); e.box("WAL", c - 8, c + 8, D - 3.4, D - .6, 23.2, 24.0, "ftb"); art(e, "verB", c - 8, c + 8, D - 3.4, V0, 23.2, .6); e.box("WAL", c - 8, c + 8, D - 3.4, D - .5, 15.6, V0, "ftb"); e.face("RAL", c - 7.9, c + 7.9, D - .9, V0 + .1, V0 + 3.6, pic("railA")); art(e, "shopC", c - 8, c + 8, D - 3.4, .4, 15.6, .7)
    [quad("WAL", *[e.P(c + z * 8, d, y) for d, y in ((D - 1.8, BOT), (D - 1.8, 24), (D - 3.4, 24), (D - 3.4, BOT))], e.U * -z, None, SHADE) for z in (-1, 1)]; quad("WAL", *[e.P(c + x, d, .4) for x, d in ((-8, D + .1), (8, D + .1), (8, D - 3.4), (-8, D - 3.4))], (0, 1, 0), None, FLOOR); e.face("WAL", c - 8, c + 8, D + .1, BOT, .4, None, FLOOR)
    for z in (-1, 1):
        p, q = sorted((c + z * 9.0, c + z * 15.4)); e.box("WAL", p, q, D, D + 1.3, BOT, 23.0, "fse"); [e.box("WAL", p - .07, q + .07, D, D + 1.42, y, y + .24, "ftbse", RED) for y in [1.2 + 1.72 * i for i in range(13)]]; e.box("WAL", p - .1, q + .1, D, D + 1.48, BOT, .9, "ftse", RED); e.box("WAL", p - .4, q + .4, D, D + 1.9, 23.0, 24.2, "ftbse", RED)
    e.box("WAL", c - 11.5, c + 11.5, -14, D, 47.6, 50.0, "ftse", W_, None, SOOT); e.box("WAL", c - 2.0, c + 2.0, D, D + .2, 42.8, 46.4, "ftbse", GOLD)
    for x, z in ((a, -1), (b, 1)): quad("WAL", *[e.P(x, d, y) for d, y in ((D, BOT), (-.2, BOT), (-.2, 28), (D, 28))], e.U * z); quad("WAL", *[e.P(x, d, y) for d, y in ((D, 28), (-14, 28), (-14, 47.6), (D, 47.6))], e.U * z); t = Edge((x, D), (x, -14)) if z > 0 else Edge((x, -14), (x, D)); art(t, "win", 5.6, 9.6, .07, 40.6, 42.8, .5); t.box("WAL", 5.0, 10.2, 0, .8, 43.0, 43.3, "ftbse")
    quad("WAL", *[e.P(x, d, 47.6) for x, d in ((a, D), (b, D), (b, -14), (a, -14))], (0, 1, 0), None, SOOT); g = Edge((b, -14), (a, -14)); g.face("WAL", 0, g.L, 0, 40, 47.6); g.face("WAL", g.L / 2 - 11.5, g.L / 2 + 11.5, 0, 47.6, 50)

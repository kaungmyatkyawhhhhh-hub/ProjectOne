"""station30_front.py: the two 3-storey blocks with their porches and the low middle with the clock"""
from station30_tower import *


def block(u0, u1):
    """front wall on v -11.8 between two towers: seven wide windows, a narrow one at each end, gold knobs, scalloped eave, double roof"""
    e = front(-11.8); c, W = (u0 + u1) / 2, (u1 - u0) / 2; X = [-c + 13 * k for k in range(-3, 4)]; a, b = -u1, -u0; up, lo = (30.5, 37.6), (17.6, 25.6); top(50.5)
    L, Rr = X[0] - 10.4, X[-1] + 10.4; bays = [(x, 3.7, "win") for x in X] + [(L, 1.65, "winN"), (Rr, 1.65, "winN")]
    e.wall("WAL", a, b, 0, 13.0, 27.0, [(x - w, x + w, *lo, False) for x, w, _ in bays], .5, f="sb"); e.wall("WAL", a, b, 0, 27.0, 41.2, [(x - w, x + w, *up, False) for x, w, _ in bays], .5, f="sb")
    for x, w, n in bays:
        art(e, "win2" if n == "win" and rng.random() < .45 else n, x - w, x + w, -.5, *up, .45); art(e, "low" if n == "win" else "lowN", x - w, x + w, -.5, *lo, .45); e.box("WAL", x - w - .4, x + w + .4, 0, .5, up[0] - .7, up[0] - .1, "ftse")
        e.box("WAL", x - w - .4, x + w + .4, 0, .3, 26.6, 27.4, "ftb"); e.face("CUT", x - .9, x + .9, .14, 38.6, 40.8, cell("CUT", "knob"))
    P = [(p + q) / 2 for p, q in zip(X, X[1:])] + [X[0] - 6.4, X[-1] + 6.4]
    for x in P: e.box("WAL", x - 1.35, x + 1.35, 0, .55, 14.5, 38.0, "fse", (255, 255, 255)); e.box("WAL", x - 2.0, x + 2.0, 0, .55, 38.0, 39.2, "fseb", (255, 255, 255)); e.box("WAL", x - 2.9, x + 2.9, 0, .55, 39.2, 40.2, "fseb", (255, 255, 255))
    i = a
    while i < b - .1: j = min(b, i + 16); art(e, "scal", i, j, 1.3, 41.2, 43.1, part=(0, 0, (j - i) / 16, 1)); i = j                    # scalloped gold edge under the skirt roof
    quad("WAL", e.P(a, 0, 41.2), e.P(b, 0, 41.2), e.P(b, 1.3, 41.2), e.P(a, 1.3, 41.2), (0, -1, 0), None, SHADE)
    v0, v1 = -13.6, 24.6; hr = 6.0; slope("ROF", [(u0, 43.1, v0), (u1, 43.1, v0), (u1, 47.4, v0 + hr), (u0, 47.4, v0 + hr)], (0, 1, -.7)); slope("ROF", [(u0, 43.1, v1), (u1, 43.1, v1), (u1, 47.4, v1 - hr), (u0, 47.4, v1 - hr)], (0, 1, .7))
    p0, p1, s = u0 + 8, u1 - 8, 1.6; top(50.5)                               # white band with the upper roof over it
    for f, a_, b_ in ((front(v0 + hr), -p1, -p0), (front(v1 - hr, "s"), p0, p1), (front(p1, "e"), -(v1 - hr), -(v0 + hr)), (front(p0, "w"), v0 + hr, v1 - hr)): f.face("WAL", a_, b_, 0, 43.4 if f.n[0] else 47.0, 50.0)
    [flat("ROF", *q, v0 + hr, v1 - hr, 47.4) for q in ((u0, p0), (p1, u1))]; hip("ROF", p0 - s, p1 + s, v0 + hr - s, v1 - hr + s, 50.7, 55.4, 7, eave=.9, soffit=1.6)
    k = p0 + 7
    while k <= p1 - 6.9: [e2.face("CUT", x - 1.0, x + 1.0, 0, 55.1, 57.2, cell("CUT", "flame")) for e2, x in ((front(5.5), -k), (front(5.52, "s"), k))]; k += (p1 - p0 - 14) / 7
    for x in np.linspace(p0 + 4, p1 - 4, 8): front(v0 + hr - s).face("CUT", -x - .8, -x + .8, .08, 50.5, 52.3, cell("CUT", "flame"))
    for u, sg in ((p0 - s, 1), (p1 + s, -1)): front(v0 + hr - s).face("CUT", *sorted((-u, -u - sg * 2.4)), .12, 50.6, 53.2, cell("CUT", "horn", *((0, 0, 1, 1) if sg > 0 else (1, 0, 0, 1))))
    # ground floor behind the porch: stepped openings into the lit hall
    e.wall("WAL", a, b, 0, -1, 13.0, [(x - 4.6, x + 4.6, 0, 10.4, False) for x in X], 1.0, f="s", col=(224, 220, 212))
    for x in X: stepped("WAL", e, x - 4.6, x + 4.6, 10.4, 0, 1.0, 2, .8, .7, (214, 210, 200)); art(e, "hall", x - 4.6, x + 4.6, -1.0, 0, 10.4, 1, part=(0, 0, .5, 1) if X.index(x) % 2 else (.5, 0, 1, 1))
    top(47); [f.face("WAL", *q, 0, 0, 43.1, None, (206, 202, 194)) for f, q in ((front(u1 - .1, "e"), (-23, 11.8)), (front(u0 + .1, "w"), (-11.8, 23)))]
    solid("Block", u0 - .5, u1 + .5, -2, 50, -11.8, 24)


def porch(u0, u1):
    """flat terrace one car deep, posts in front, a wide stepped carriage opening in each end, pierced balustrade"""
    v0, v1 = -49.2, -11.8; e, w, x2 = front(v0), front(u0, "w"), front(u1, "e"); top(25); a, b = -u1, -u0; n = round((b - a - 12) / 13); p = (b - a - 7) / n
    e.wall("WAL", a, b, 0, 11.4, 14.4); e.box("WAL", b - 5.2, b, -5.0, 0, -1, 11.4, "fs"); e.box("WAL", a, a + 2.8, -2.8, 0, -1, 11.4, "fe"); solid("Pier", u0, u0 + 5.2, -1, 12, v0, v0 + 5); solid("Pier", u1 - 2.8, u1, -1, 12, v0, v0 + 2.8)
    for i in range(1, n):
        x = a + 1.4 + p * i; e.box("WAL", x - 1.35, x + 1.35, -2.7, 0, -1, 10.4, "fse"); e.box("WAL", x - 1.7, x + 1.7, -3.0, .3, 10.4, 11.4, "fseb"); solid("Post", -x - 1.35, -x + 1.35, -1, 12, v0, v0 + 2.7); Edge((-x, v0 + 2.7), (-x + 100, v0 + 2.7)).face("WAL", -1.35, 1.35, 0, 0, 10.4)
    for f, lo, hi in ((w, v0, v1), (x2, -v1, -v0)):
        o0, o1 = (lo + 5.0, hi - 4.0) if f is w else (lo + 4.0, hi - 2.8); f.wall("WAL", lo, hi, 0, -1, 14.4, [(o0, o1, 0, 11.4, False)], 1.4, f="s"); stepped("WAL", f, o0, o1, 11.4, 0, 1.4, 3, 1.0, .8); quad("WAL", f.P(o0, 0, 11.4), f.P(o1, 0, 11.4), f.P(o1, -1.4, 11.4), f.P(o0, -1.4, 11.4), (0, -1, 0), None, SHADE)
        g = (v1 - 4, v1) if f is w else (v1 - 4, v1); solid("Pier", *((u0, u0 + 1.4) if f is w else (u1 - 1.4, u1)), -1, 12, *g)
    flat("WAL", u0 + .2, u1 - .2, v0 + .2, v1, 11.9, (176, 172, 164), -1)
    for y0, y1, o in ((14.4, 15.1, .9),):
        e.box("WAL", a - o, b + o, 0, o, y0, y1, "fbt"); w.box("WAL", v0, v1 - .9, 0, o, y0, y1, "fbt"); x2.box("WAL", -v1 + .9, -v0, 0, o, y0, y1, "fbt")
    flat("WAL", u0, u1, v0, v1, 15.1, (170, 164, 154)); solid("Terrace", u0 - .8, u1 + .8, 11.9, 15.1, v0 - .8, v1)
    for f, lo, hi, m in ((e, a, b, n // 1), (w, v0 + 1, v1 - 1, 3), (x2, -v1 + 1, -v0 - 1, 3)):                    # balustrade: plain posts, rings between
        s = (hi - lo) / m; f.box("WAL", lo, hi, -.9, .1, 18.0, 18.6, "ftb")
        for i in range(m): x = lo + s * i; f.box("WAL", x, x + 2.2, -.8, 0, 15.1, 18.0, "fse"); f.face("CUT", x + 2.2, x + s, -.3, 15.1, 18.0, cell("CUT", "bal", 0, 0, min(1, (s - 2.2) / 11), 1)); Edge(f.P(0, -.3, 0)[[0, 2]], f.P(-100, -.3, 0)[[0, 2]]).face("CUT", -x - s, -x - 2.2, 0.04, 15.1, 18.0, cell("CUT", "bal", 0, 0, min(1, (s - 2.2) / 11), 1))
    [solid("Rail", *q) for q in ((u0, u1, 15, 18.6, v0, v0 + .9), (u0, u0 + .9, 15, 18.6, v0, v1), (u1 - .9, u1, 15, 18.6, v0, v1))]


def middle(H=50.5):
    e = front(0); X = [-43.6, -30.4, -15.6, 15.6, 30.4, 43.6]; w = lambda x: 3.1 if abs(x) > 40 else 4.6; top(38.2)
    e.wall("WAL", -H, H, 0, 13.2, 29.4, [(x - w(x), x + w(x), 15.4, 25.2, False) for x in X] + [(-5.0, 5.0, 15.4, 24.6, False)], 1.0, f="sbt"); e.wall("WAL", -H, H, 0, -1, 13.2, [(x - w(x), x + w(x), .4, 11.6, False) for x in X] + [(-4.2, 4.2, 0, 11.4, False)], 1.0, f="sbt")
    for x in X:
        k = w(x); art(e, "ver", x - k, x + k, -1.0, 15.4, 25.2, .8, part=(.0, 0, .5, 1) if x in X[::2] else (.5, 0, 1, 1)); e.face("CUT", x - k, x + k, -.25, 15.4, 19.2, cell("CUT", "bal", 0, 0, k / 5.4, 1)); e.box("WAL", x - k, x + k, -.5, .1, 19.2, 19.7, "ftb")
        stepped("WAL", e, x - k, x + k, 11.6, 0, 1.0, 2, .7, .8); art(e, "hall", x - k, x + k, -1.0, .4, 11.6, 1, part=(0, 0, .5, 1) if x in X[::2] else (.5, 0, 1, 1)); e.face("CUT", x - k, x + k, -.4, .4, 4.4, cell("CUT", "rail", 0, 0, .8, 1)); e.face("CUT", x - 1.1, x + 1.1, .2, 26.3, 28.8, cell("CUT", "knob"))
        for a, b, y0, y1 in ((x - k - .9, x - k - .1, 13.4, 25.4), (x + k + .1, x + k + .9, 13.4, 25.4), (x - k - .9, x + k + .9, 25.4, 26.1)): e.box("WAL", a, b, 0, .3, y0, y1, "fseb", (255, 255, 255))
    # rose centre: two thin columns, gold flames, iron gate, thin canopy on brackets
    art(e, "ver", -5, 5, -1.0, 15.4, 24.6, 1, part=(.25, 0, .75, 1)); PK = cell("ART", "pink"); R_ = lambda a, b, y0, y1, d=.35: (e.face("ART", a, b, d, y0, y1, PK), [quad("ART", e.P(x, 0, y0), e.P(x, d, y0), e.P(x, d, y1), e.P(x, 0, y1), e.U * s, PK, SHADE) for x, s in ((a, -1), (b, 1))])
    R_(-7.2, -5, 15.2, 27.6); R_(5, 7.2, 15.2, 27.6); R_(-5, 5, 24.6, 27.6); [R_(x - .45, x + .45, 15.4, 24.6, -.1) for x in (-1.9, 1.9)]; stepped("WAL", e, -5, 5, 24.6, -.05, .8, 2, .6, .6, (244, 216, 196)); e.face("CUT", -5, 5, -.35, 15.4, 19.0, cell("CUT", "bal", 0, 0, .9, 1))
    e.face("CUT", -1.5, 1.5, .5, 26.6, 29.2, cell("CUT", "knob")); [e.face("CUT", *sorted((s * 7.6, s * 5.0)), .5, 25.6, 29.0, cell("CUT", "horn", *((0, 0, 1, 1) if s > 0 else (1, 0, 0, 1)))) for s in (-1, 1)]
    R_(-7.2, -4.2, 0, 13.0); R_(4.2, 7.2, 0, 13.0); art(e, "gate", -4.2, 4.2, -.8, 0, 11.4, 1); [e.face("CUT", x - .9, x + .9, .6, 5.6, 9.4, cell("CUT", "lamp")) for x in (-5.7, 5.7)]
    e.box("WAL", -11, 11, 0, 9.5, 13.4, 14.1, "fbse", (214, 208, 196), None, (150, 146, 136)); e.face("ART", -11, 11, 9.56, 13.75, 14.15, cell("ART", "gold")); [e.slab("WAL", [(x - .4, 13.4), (x + .4, 13.4), (x + .4, 11.2), (x - .4, 11.2)], 0, 5.0, SHADE) for x in (-8.6, 8.6)]; solid("Canopy", -11, 11, 13.2, 14.2, -9.5, 0)
    # black ledge, low row of wide openings, gold band, stepped clock gable
    e.box("WAL", -H, H, 0, 1.3, 29.4, 30.0, "ftb", (150, 146, 138)); top(38.4, .12); L = [(-46, -37.6), (-33.6, -25.4), (-21, -11.4), (-3.2, 3.2), (11.4, 21), (25.4, 33.6), (37.6, 46)]; e.wall("WAL", -H, H, 0, 30.0, 36.4, [(a, b, 30.5, 33.8, False) for a, b in L], 1.0, f="sbt", col=(226, 222, 212)); [art(e, "bar", a, b, -1.0, 30.5, 33.8) for a, b in L]
    [e.face("CUT", x - 1.4, x + 1.4, .15, 30.6, 34.0, cell("CUT", "flame")) for x in (-35.6, -23.2, -8.6, 8.6, 23.2, 35.6)]
    for a, b in ((-H, -7.4), (7.4, H)): m = (b - a) / 2; [art(e, "band", a + m * i, a + m * i + m, .05, 36.4, 38.2, part=(0, 0, 1, 1)) for i in (0, 1)]; quad("WAL", e.P(a, .05, 38.2), e.P(b, .05, 38.2), e.P(b, -1.2, 38.2), e.P(a, -1.2, 38.2), (0, 1, 0), None, (120, 116, 108))
    for a, y0, y1 in ((7.4, 36.4, 39.4), (5.8, 39.4, 41.6), (3.4, 41.6, 43.0)): e.box("WAL", -a, a, -1.2, .1, y0, y1, "ftse", (210, 206, 196)); [e.face("CUT", *sorted((s * a, s * (a - 1.8))), .2, y1 - .3, y1 + 2.3, cell("CUT", "horn", *((0, 0, 1, 1) if s > 0 else (1, 0, 0, 1)))) for s in (-1, 1)]
    art(e, "clock", -2.9, 2.9, .5, 34.6, 40.4, 1); s = Edge(e.P(0, -1.2, 0)[[0, 2]], e.P(-100, -1.2, 0)[[0, 2]]); s.face("WAL", -H, H, 0, 30, 38.2); prism("ART", ngon((0, 1.2), .14, 5), 43, 62, tk="ART")
    hip("ROF", -H, H, 1.6, 23.6, 37.2, 45.0, ends="--", eave=0); solid("Middle", -H, H, -2, 38, 0, 24)

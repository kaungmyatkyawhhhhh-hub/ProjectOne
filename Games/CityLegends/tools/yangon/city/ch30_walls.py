"""ch30_walls.py: the wall pieces of City Hall: the lattice bay, tower piers, narrow ends, the plain back, the courtyard side"""
from ch30_kit import *
ARCH = [(3.45, 24.3), (3.45, 33.2), (3.2, 33.4), (3.2, 34.2), (3.0, 34.4), (3.0, 35.9), (2.8, 36.7), (2.3, 37.9), (1.6, 38.9), (.8, 39.6), (0, 40.0)]   # half width, height
LX, L0, L1 = 4.55, 24.3, 42.2                      # the pierced panel


def ground(e, a, b, h, frame=True):
    """ground floor strip with one barred window"""
    e.column("WAL", a, b, 0, 3.2, 13.9, [h]); e.reveal(h, 0, -1.0); room(e, rng.choice(("gr0", "gr1")), h[0], h[1], -1.0, h[2], h[3], .08)
    if frame:
        x0, x1, y0, y1 = h; w = .75; s = x0
        for (p, q, r, t) in ((x0 - w, x0 - .05, y0 - .1, y1 + w), (x1 + .05, x1 + w, y0 - .1, y1 + w), (x0 - .05, x1 + .05, y1 + .05, y1 + w)): e.face("ORN", p, q, .12, r, t, orn("lil", p, q))


def bracket(e, c, y=46.75, w=.42, d=2.5, h=4.0, k="WAL"):
    S = [(0, y - h), (.7, y - h + .3), (.95, y - 1.7), (d, y - .95), (d, y), (0, y)]
    for x, s in ((c - w, -1), (c + w, 1)):
        for i in range(4): tri(k, e.P(x, *S[5]), e.P(x, *S[i]), e.P(x, *S[i + 1]), e.U * s, None, .85)
    for i in range(4):
        (d0, y0), (d1, y1) = S[i], S[i + 1]; nn = e.N * (y1 - y0) - np.array([0, d1 - d0, 0]); quad(k, e.P(c - w, d0, y0), e.P(c + w, d0, y0), e.P(c + w, d1, y1), e.P(c - w, d1, y1), nn, None, .9)


def lattice(e, c, d):
    """the pierced plaster panel with its cusped arch cut right through"""
    U = lambda x, y: pan("lat", ((x + LX) / 2 / LX,) * 2, ((y - L0) / (L1 - L0),) * 2)[0]
    P = lambda x, y, dd=d: e.P(c + x, dd, y)
    for s in (-1, 1):
        for (x0, y0), (x1, y1) in zip(ARCH, ARCH[1:]):
            if y1 - y0 > .05: quad("PAN", P(s * x0, y0), P(s * LX, y0), P(s * LX, y1), P(s * x1, y1), e.N, [U(s * x0, y0), U(s * LX, y0), U(s * LX, y1), U(s * x1, y1)])
            quad("WAL", P(s * x0, y0), P(s * x1, y1), P(s * x1, y1, d - .45), P(s * x0, y0, d - .45), -e.U * s * (y1 - y0 + .01) - np.array([0, abs(x0 - x1), 0]), None, .74)
    quad("PAN", P(-LX, 40), P(LX, 40), P(LX, L1), P(-LX, L1), e.N, [U(-LX, 40), U(LX, 40), U(LX, L1), U(-LX, L1)])


def balcony(e, c):
    """a bowed front on each arch, dark rail on it"""
    n = 4; A = [(-3.42 + 6.84 * i / n, -.85 + .95 * math.sin(math.pi * i / n)) for i in range(n + 1)]
    for i in range(n):
        (a, p), (b, q) = A[i], A[i + 1]; nn = e.N * (b - a) - e.U * (q - p); G = lambda y0, y1, g=0: (e.P(c + a, p + g, y0), e.P(c + b, q + g, y0), e.P(c + b, q + g, y1), e.P(c + a, p + g, y1))
        quad("WAL", *G(24.3, 28.6), nn, None, .93); quad("ORN", *G(28.6, 29.3, .14), nn, orn("lil", a, b))
        quad("RLG", *G(29.3, 31.9, -.1), nn, [(i / n, 1), ((i + 1) / n, 1), ((i + 1) / n, 0), (i / n, 0)])
        tri("WAL", e.P(c, -.9, 24.3), e.P(c + a, p, 24.3), e.P(c + b, q, 24.3), (0, -1, 0), None, .7)
        quad("WAL", e.P(c + a, p + .14, 29.3), e.P(c + b, q + .14, 29.3), e.P(c + b, -1.6, 29.3), e.P(c + a, -1.6, 29.3), (0, 1, 0), None, .9)


def bay(e, a, b, lit=.13):
    """14.4 studs of the front: barred window, tall recess with room, balcony and lattice arch, mouldings"""
    c = (a + b) / 2; ground(e, a, b, (c - 3.7, c + 3.7, 3.8, 11.0))
    h = (c - LX, c + LX, 17.95, 42.25); e.column("WAL", a, b, 0, 17.6, 45.3, [h]); e.reveal(h, 0, -5.5)
    e.face("WAL", c - LX, c + LX, -1.65, 25.3, 29.25, None, .5); e.box("WAL", c - LX, c + LX, -5.5, -1.0, 24.95, 25.25, "b", None, .6)
    room(e, "lo%d" % rng.randrange(4), c - LX, c + LX, -5.5, 17.95, 24.95, lit); room(e, "up%d" % rng.randrange(4), c - LX, c + LX, -5.5, 25.25, 42.25, lit)
    lattice(e, c, -.9); balcony(e, c)
    for s in (-1, 1):
        x0, x1 = sorted((c + s * 4.75, c + s * 5.45)); e.box("WAL", x0, x1, 0, .35, 17.65, 42.45, "fse")
    e.box("WAL", c - 5.45, c + 5.45, 0, .35, 42.45, 43.2, "fb"); e.box("ORN", c - 5.7, c + 5.7, 0, .6, 43.3, 44.6, "ftbse", orn("hood", a, b))


def loggia(e, xs, w, half=(True, True), lit=.12):
    """top storey: xs = middles of the openings; lotus panels stand between them, a post at each side of an opening"""
    L = e.L; e.face("WAL", 0, L, 0, 49.0, 49.5); e.face("WAL", 0, L, 0, 54.9, 55.8)
    quad("WAL", e.P(0, 0, 49.5), e.P(L, 0, 49.5), e.P(L, -4, 49.5), e.P(0, -4, 49.5), (0, 1, 0), None, [.9, .9, .5, .5])
    quad("WAL", e.P(0, 0, 54.9), e.P(L, 0, 54.9), e.P(L, -4, 54.9), e.P(0, -4, 54.9), (0, -1, 0), None, [.6, .6, .35, .35])
    cut = [0] + [(p + q) / 2 for p, q in zip(xs, xs[1:])] + [L]
    for i, c in enumerate(xs):
        room(e, rng.choice(("lg0", "lg1")), cut[i], cut[i + 1], -4, 49.5, 54.9, lit)
        for s in (-1, 1): x0, x1 = sorted((c + s * 2.35, c + s * 3.6)); e.box("WAL", x0, x1, -1.5, -.2, 49.5, 54.9, "fse")
    for i, x in enumerate(cut):
        x0, x1 = max(0, x - 2.55), min(L, x + 2.55)
        if x1 - x0 > 4: e.box("PAN", x0, x1, -1.5, 0, 49.5, 54.9, "fse", pan("lot"))
        else: e.box("WAL", x0, x1, -1.5, 0, 49.5, 54.9, "fse")


def stack(e, c, half, d=0.0, lotus=True):
    """the narrow windows over each other in tower piers and at the ends of the Sule corner"""
    H = [(c - 1.65, c + 1.65, 19.2, 28.4), (c - 1.65, c + 1.65, 34.8, 42.0)]; e.column("WAL", c - half, c + half, d, 17.6, 45.3, H)
    for h in H: e.reveal(h, d, d - 1.1); room(e, "nar", h[0], h[1], d - 1.1, h[2], h[3], .2)
    if lotus: e.box("PAN", c - 1.75, c + 1.75, d, d + .15, 29.9, 33.4, "f", pan("lot")); e.box("PAN", c - 1.6, c + 1.6, d - .5, d - .4, 26.4, 28.35, "fb", pan("grl", (0, 1), (.3, 1)))
    h = (c - 1.65, c + 1.65, 49.6, 54.2)
    return h


def top_window(e, a, b, h): e.column("WAL", a, b, 0, 45.3, 55.8, [h]); e.reveal(h, 0, -2.2); room(e, "lg0", h[0], h[1], -2.2, h[2], h[3], .2)


def pier(e):
    """the front face of a corner tower's pier: a raised panel with the window stack"""
    L, c = e.L, e.L / 2; ground(e, 0, L, (c - 1.7, c + 1.7, 3.8, 11.0)); w = min(4.6, c - .6)
    e.face("WAL", 0, c - w, 0, 17.6, 45.3); e.face("WAL", c + w, L, 0, 17.6, 45.3); h = stack(e, c, w, .55); e.box("WAL", c - w, c + w, 0, .55, 17.6, 45.3, "tse")
    top_window(e, 0, L, h)


def blank(e):
    e.face("WAL", 0, e.L, 0, 3.2, 13.9); e.face("WAL", 0, e.L, 0, 17.6, 55.8)


def back(e, n, y1=44.6):
    """the plain side (photo 24): piers, paired windows, a panel between the floors"""
    w = e.L / n
    for i in range(n):
        a, b, c = i * w, (i + 1) * w, (i + .5) * w; H = [(c - 4.6, c + 4.6, 18.2, 29), (c - 4.6, c + 4.6, 32.6, 43)]
        ground(e, a, b, (c - 2.6, c + 2.6, 4.6, 10.8), False); e.column("WAL", a, b, 0, 17.6, 45.3, H)
        for h in H: e.reveal(h, 0, -1.2); room(e, "nor", h[0], h[1], -1.2, h[2], h[3], .1)
        e.box("PAN", c - 4.2, c + 4.2, 0, .12, 29.5, 32.1, "f", pan("bpa"))
        for x in ((a, a + 1.3) if i == 0 else (a - 1.3, a + 1.3),) + (((b - 1.3, b),) if i == n - 1 else ()): e.box("WAL", x[0], x[1], 0, .7, 17.65, y1, "fse")


def court(e, n):
    """courtyard arcade (photo 64): square piers, panelled parapets, dark passages. Nobody drives here: kept simple"""
    w = e.L / n; F = ((0, 13), (17, 30), (33.5, 45), (49, 56))
    for i in range(n):
        a, b = i * w, (i + 1) * w
        for j, (y0, y1) in enumerate(F): room(e, "lo%d" % (i % 4) if j < 3 else "lg0", a, b, -3.6, y0, y1, .06); quad("WAL", e.P(a, 0, y1), e.P(b, 0, y1), e.P(b, -3.6, y1), e.P(a, -3.6, y1), (0, -1, 0), None, [.6, .6, .4, .4])
        e.box("WAL", a - (1.5 if i else 0), a + 1.5, -3.6, .5, -6, 56, "fse")
        for j, (y0, y1) in enumerate(F[1:]): e.box("PAN", a + 1.5, b - (1.5 if i < n - 1 else 0), -.4, 0, F[j][1], y0 + 2.9, "ft", pan("bpa"))
    e.face("WAL", 0, e.L, 0, 56, 60)

"""hc30_tower.py: the clock tower in the middle of the west (park) front, its striped porch, scrolls and the two stub wings behind it"""
from hc30_corner import *
TC, TU, TE = -6.1, -180.4, -157.0                        # middle line (v), front and back of the shaft (u)


def rectangle(u0, u1, v0, v1): return [(u0, v0), (u0, v1), (u1, v1), (u1, v0)]          # west side south, south side east, east side north, north side west


def edges(P): return [Edge(p, q) for p, q in zip(P, P[1:] + P[:1])]


def jog(P, w, d):
    """the outline with a pier standing out at every corner"""
    out = []
    for e in edges(P): Q = lambda x, z: tuple(e.p + e.u * x + e.n * z); out += [Q(w, d), Q(w, 0), Q(e.L - w, 0), Q(e.L - w, d), Q(e.L + d, d)]
    return out


def piers(e, w, d, y0, y1, cap):
    """the clustered brick piers at both ends of one face"""
    z = .06 if abs(e.N[0]) > .5 else 0                     # the bands of two faces meet at the corner: never in one plane
    for s in (0, 1):
        X = lambda x: x if s == 0 else e.L - x
        for (a, b, o) in ((-d, w * .62, d), (w * .62, w, d * .62)):
            x0, x1 = sorted((X(a), X(b))); e.face("BRK", x0, x1, o, y0, y1 - cap)
        x = X(w * .62); quad("BRK", e.P(x, d * .62, y0), e.P(x, d, y0), e.P(x, d, y1 - cap), e.P(x, d * .62, y1 - cap), e.U * (1 if s == 0 else -1)); x = X(w); quad("BRK", e.P(x, 0, y0), e.P(x, d * .62, y0), e.P(x, d * .62, y1 - cap), e.P(x, 0, y1 - cap), e.U * (1 if s == 0 else -1))
        x0, x1 = sorted((X(-d), X(w))); m = (x0 + x1) / 2; e.capital(m, 0, y1 - cap, y1, (x1 - x0) / 2 - .02, (x1 - x0) / 2 + .15, d); e.box("CRM", x0 - .1, x1 + .1, 0, d + .18, y0 + 2.0 + z, y0 + 2.5 + z, "ftbse")


def stage(P, w, d, b, y1, row="dent", p=1.2):
    """the ledge that closes a stage: cream band, teeth, dark top; it breaks forward over the piers"""
    sweep(jog(P, w, d), [(0, b), K, (.25, b + .1), K, (.25, y1 - 1.9), ("ORN", row, W_), (p, y1 - .75), D, (p, y1 - .1), D, (-1.3, y1)], True)


def tower():
    R = lambda t: rectangle(TU + t, TE - t, TC - 11.7 + t, TC + 11.7 - t); W1, D1 = 5.0, 1.0
    A, B, C3, D4 = R(.9), R(1.05), R(1.3), R(1.55)
    for i, e in enumerate(edges(A)):                       # stage 1: great blind arch, two arched windows, the ring
        if i == 2: continue
        c = e.L / 2; r = 4.9; e.wall("BRK", 0, e.L, 0, 17.3, 31.2, [(c - r, c + r, 21.0, 25.8, 1)], .7, 10); e.face("BRK", c - r, c + r, -.7, 21.0, 30.8); piers(e, W1, D1, 17.3, 31.2, 1.9)
        for s in (-1, 1): e.pic("arch", c + s * 2.35 - 1.35, c + s * 2.35 + 1.35, -.62, 21.0, 26.2, .5); x0, x1 = sorted((c + s * 3.8, c + s * r)); e.box("CRM", x0, x1, -.7, .15, 25.1, 25.9, "ftb"); e.box("CRM", c + s * 2.35 - 1.7, c + s * 2.35 + 1.7, -.7, .25, 20.56, 20.94, "ftb"); e.ring("BRK", c + s * 2.35, 24.9, 1.38, 2.1, -.7, -.3, 8, 0, 180, W_, "")
        e.ring("CRM", c, 28.6, 1.1, 1.62, -.7, .1, 14); e.ring("BRK", c, 25.8, r, r + .8, 0, .3, 10, 0, 180, W_, ""); e.box("CRM", c - .5, c + .5, 0, .6, 30.1, 31.2, "fse"); e.face("CRM", 5.1, e.L - 5.1, .06, 19.2, 19.7)
    stage(A, W1, D1, 31.2, 34.6, "dent", 1.5)
    [e.orn("garl", 5.05, e.L - 5.05, .36, 31.35, 32.65) for i, e in enumerate(edges(A)) if i != 2]
    for i, e in enumerate(edges(B)):                       # stage 2: two arches with ring tracery over paired tall windows
        if i == 2: continue
        c = e.L / 2; H = [(c + s * 2.95 - 2.65, c + s * 2.95 + 2.65, 37.0, 44.6, 1) for s in (-1, 1)]; e.wall("BRK", 0, e.L, 0, 34.6, 48.6, H, 1.2, 10); piers(e, W1, D1, 34.6, 48.6, 2.1)
        for h in H:
            m = (h[0] + h[1]) / 2; e.face("BRK", h[0], h[1], -1.2, 37, 47.3); e.ring("CRM", m, 46.2, .82, 1.28, -.7, .12, 10, f="i"); e.box("CRM", h[0] - .35, h[1] + .35, -.7, .3, 43.7, 44.4, "ftb"); e.box("CRM", m - .4, m + .4, 0, .5, 47.2, 48.6, "fse"); e.ring("BRK", m, 44.6, 2.65, 3.0, 0, .28, 10, 0, 180, W_, "")
            for s in (-1, 1): e.pic("slim", m + s * 1.32 - 1.02, m + s * 1.32 + 1.02, -1.1, 37.0, 43.8, .6); e.ring("CRM", m + s * 1.32, 44.4, .78, 1.18, -.7, .02, 6, 0, 180)
            e.col(m, -.75, 37, 43.7, .42, 1.2)
        e.col(c, -.35, 37, 43.7, .45, 1.2)
        for h in H: e.box("CRM", h[0] + .2, h[1] - .2, -1.2, .08, 35.3, 36.3, "f"); e.box("CRM", h[0], h[1], 0, .25, 36.6, 37.0, "ftb")
    stage(B, W1, D1, 48.6, 53.5)
    for i, e in enumerate(edges(C3)):                      # stage 3: three arched windows
        c = e.L / 2; H = [(c + s * 3.55 - 1.25, c + s * 3.55 + 1.25, 54.7, 59.7, 1) for s in (-1, 0, 1)]; e.wall("BRK", 0, e.L, 0, 53.5, 64.2, H, .8, 8); piers(e, W1 - .2, D1, 53.5, 64.2, 1.9)
        for h in H: m = (h[0] + h[1]) / 2; e.pic("arch", h[0], h[1], -.8, 54.7, 60.95, .6); e.ring("BRK", m, 59.7, 1.25, 1.75, 0, .3, 8, 0, 180, W_, ""); e.box("CRM", m - .32, m + .32, 0, .55, 61.4, 63.0, "fse")
        for x in (c - 5.2, c - 1.78, c + 1.78, c + 5.2): e.box("CRM", x - .42, x + .42, 0, .4, 58.7, 59.7, "fbse")
    stage(C3, W1 - .2, D1, 64.2, 67.7)
    from hc30_maps import pic
    for i, e in enumerate(edges(D4)):                      # stage 4: the clock between dark slots
        c, w = e.L / 2, 4.0; H = [(w + .1, w + 1.8, 70.6, 79.6, 0), (e.L - w - 1.8, e.L - w - .1, 70.6, 79.6, 0)]; e.wall("BRK", 0, e.L, 0, 67.7, 80.0, H, 1.6); piers(e, w, D1, 67.7, 80.0, 1.6)
        for h in H: e.pic("dark", h[0], h[1], -1.6, 70.6, 79.6)
        e.orn("garl", w + .1, e.L - w - .1, .12, 68.3, 70.3); e.box("CRM", w, e.L - w, 0, .4, 70.3, 70.7, "ftb")
        if i == 2: e.ring("BRK", c, 75.2, 3.4, 4.2, 0, .3, 14, f="oi"); continue        # courtyard side: a blind brick round (photo c_HighCourt)
        t = pic("clock"); mx, my, h_ = (t[0][0] + t[1][0]) / 2, (t[0][1] + t[2][1]) / 2, (t[1][0] - t[0][0]) / 2; uv = lambda x, y: (mx + x * h_, my - y * h_)
        e.disc("WIN", c, 75.2, 4.45, .30, 20, uv); e.ring("CRM", c, 75.2, 4.35, 4.62, 0, .5, 20, f="o")
        e.disc("LIT", c, 75.2, 4.0, .38, 16, lambda x, y: uv(x * .9, y * .9)); e.box("CRM", c - .45, c + .45, 0, .75, 79.3, 80.2, "fse")
    stage(D4, 4.0, D1, 80.0, 82.5, "dent", 1.1)
    crown(((TU + TE) / 2, TC), D4)


def octagon(c, h, m): return [(c[0] + x, c[1] + y) for x, y in ((-h, -m), (-h, m), (-m, h), (m, h), (h, m), (h, -m), (m, -h), (-m, -h))]


def crown(c, base):
    """eight-sided lantern storey, four little gables, the red dome"""
    prism("CRM", base, 82.3, 82.6, SOOT)
    for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        p = (c[0] + x * 9.4, c[1] + y * 9.4); lathe("CRM", p, [(1.7, 82.6), (1.7, 83.4), (1.3, 83.6), (1.3, 86.0), (1.75, 86.4), (1.6, 86.9), (.9, 88.0), (.25, 88.5), (.12, 89.6)], 6, [GREY, GREY, W_, W_, SOOT, GREY, GREY, GREY])
        d = np.array([x, y]) / 2 ** .5; q = np.array(c) + d * 8.2; e = Edge(tuple(q), tuple(q + d * 3.2)); e.slab("CRM", [(0, 82.6), (3.2, 82.6), (2.2, 83.4), (1.2, 85.0), (.6, 87.6), (0, 88.4)], -.4, .4, W_, SOOT)
    O1, O2 = octagon(c, 8.7, 4.4), octagon(c, 8.4, 4.3)
    for j, e in enumerate(edges(O1)):
        n = 3 if j % 2 == 0 else 2; e.face("BRK", 0, e.L, 0, 82.6, 88.2)
        for k in range(n): x = e.L * (k + .5) / n; e.disc("WIN", x, 85.6, .85, .06, 8, lambda a, b: (50 / 1024, 902 / 1024));
    sweep(O1, [(0, 88.0), K, (.8, 88.6), D, (.8, 89.1), D, (-.4, 89.2)], True)
    for j, e in enumerate(edges(O2)):
        n = 4 if j % 2 == 0 else 2; w = e.L / (n + .9); H = [(e.L / 2 + (k - (n - 1) / 2) * w - .55, e.L / 2 + (k - (n - 1) / 2) * w + .55, 91.6, 95.6, 1) for k in range(n)]
        e.wall("BRK", 0, e.L, 0, 89.1, 97.6, H, .6, 4, f="se"); e.face("CRM", .2, e.L - .2, .1, 89.7, 90.3); e.box("BRK", -.1, .55, 0, .3, 90.4, 97.6, "fse"); e.box("BRK", e.L - .55, e.L + .1, 0, .3, 90.4, 97.6, "fse")
        for h in H: e.pic("slim", h[0], h[1], -.6, 91.6, 96.2, .5)
        for k in range(n + 1): x = e.L / 2 + (k - n / 2) * w; e.box("CRM", x - .28, x + .28, 0, .35, 94.9, 95.6, "fb")
        e.box("CRM", H[0][0] - .2, H[-1][1] + .2, 0, .3, 90.7, 91.55, "ftb")
    sweep(O2, [(0, 97.2), K, (.35, 97.6), ("ORN", "dent", W_), (1.2, 98.8), D, (1.2, 99.6), D, (-1.0, 99.8)], True)
    for j, e in enumerate(edges(O2)):
        if j % 2 == 0: e.slab("CRM", [(-.4, 99.6), (e.L + .4, 99.6), (e.L / 2, 103.6)], -2.6, .7, W_, SOOT); egg((e.p + e.u * e.L / 2 + e.n * .4)[[0]].tolist() + [104.1] + (e.p + e.u * e.L / 2 + e.n * .4)[[1]].tolist(), (.3, .7, .3), 5, 3)
    lathe("CRM", c, [(8.5, 99.7), (8.7, 101.8), (8.3, 104.8), (7.3, 107.9), (5.4, 110.8), (3.1, 112.6), (2.1, 113.0)], 16, DOME, .5)
    lathe("CRM", c, [(2.1, 112.9), (1.6, 113.2), (1.5, 116.0), (2.2, 116.4), (2.1, 117.2), (.9, 118.3), (.2, 118.6)], 8, [GREY, IRON, GREY, SOOT, SOOT, SOOT]); lathe("CRM", c, [(.16, 118.5), (.10, 128)], 4, GREY)


def arcade(e, holes, d=1.8, y1=13.4, dress=True):
    """one side of a striped porch, seen from both sides"""
    stripe(e, 0, e.L, holes, 0, -5.5, y1, d, "tse", "BRK", 10); r = Edge(tuple(e.q - e.n * d), tuple(e.p - e.n * d)); r.wall("BRK", d, e.L - d, 0, -5.5, y1, [(e.L - b, e.L - a, f, s, k) for a, b, f, s, k in holes], .1, 6, f="")
    for a, b, f, s, k in holes: voussoirs(e, (a + b) / 2, s, (b - a) / 2, .14 if b - a > 7 else .21, 11 if b - a > 7 else 7, 2.3 if b - a > 7 else 1.6); [e.box("CRM", x0, x1, 0, .3, s - .7, s, "ftb") for x0, x1 in ((a - 1.3, a), (b, b + 1.3))]


def terrace(P, sides):
    """cream band, dark ledge and balustrade of a porch"""
    sweep(P, [(0, 13.3), K, (.35, 13.5), K, (.35, 16.0), D, (1.2, 16.5), D, (1.2, 17.2), D, (-2, 17.3)], caps=(0, 0)); e_ = [Edge(p, q) for p, q in zip(P, P[1:])]
    for e, on, nx in zip(e_, sides, tuple(sides[1:]) + (0,)):
        if not on: continue
        n = max(1, round(e.L / 9)); w = e.L / n
        for i in range(n): a, b = i * w + .8, (i + 1) * w - .8; e.box("ORN", a, b, -.9, -.2, 17.25, 19.9, "f", W_, orn("bal", a, b)); r = Edge(tuple(e.q - e.n * .9), tuple(e.p - e.n * .9)); r.orn("bal", e.L - b, e.L - a, 0, 17.25, 19.9); e.box("CRM", a, b, -1.0, 0, 19.9, 20.5, "ftb", SOOT)
        for i in range(n + 1 - nx): x = min(max(i * w, .8), e.L - .8); q = [tuple(e.p + e.u * (x + a) + e.n * z) for a, z in ((-.85, .1), (.85, .1), (.85, -1.3), (-.85, -1.3))]; prism("BRK", q, 17.2, 20.4, W_, False); prism("CRM", [tuple(np.mean(q, 0) + (np.array(t) - np.mean(q, 0)) * 1.12) for t in q], 20.4, 20.9, SOOT)


def urn(p, y): lathe("CRM", p, [(.75, y), (.5, y + .7), (1.35, y + 1.6), (1.5, y + 2.2), (.7, y + 2.7), (.6, y + 3.4), (.12, y + 4.3)], 5, IRON)


def west_porch():
    u0, u1, h = -181.6, -157.0, 21.0; P = [(u1, TC - h), (u0, TC - h), (u0, TC + h), (u1, TC + h)]; N, W, S = [Edge(p, q) for p, q in zip(P, P[1:])]
    arcade(W, [(h - 14.4, h - 9.6, -5.4, 6.8, 1), (h - 5.0, h + 5.0, -5.4, 5.8, 1), (h + 9.6, h + 14.4, -5.4, 6.8, 1)]); [arcade(e, [(e.L / 2 - 4, e.L / 2 + 4, -5.4, 6.2, 1)]) for e in (N, S)]
    terrace(P, (1, 0, 1)); quad("CRM", *[(u, 17.28, v) for u, v in rectangle(u0, u1, TC - h, TC + h)], (0, 1, 0), None, SOOT); quad("CRM", *[(u, 13.2, v) for u, v in rectangle(u0 + 1.8, u1, TC - h + 1.8, TC + h - 1.8)], (0, -1, 0), None, SHADE)
    for s in (-1, 1):                                      # the scroll at the foot of the shaft, in the plane of its front
        e = Edge((-179.0, TC), (-179.0, TC + s * h)) if s > 0 else Edge((-179.0, TC - h), (-179.0, TC)); X = lambda x: x if s > 0 else h - x
        A = [(11.4 + 9.0 * (1 - math.cos(t)) ** .9, 21.2 + 9.4 * (1 - math.sin(t))) for t in [math.pi / 2 * i / 5 for i in range(6)]]
        for (x0, y0), (x1, y1) in zip(A, A[1:]):
            for d, k in ((0, 1), (-4.2, -1)): quad("BRK", e.P(X(x0), d, 20.8), e.P(X(x1), d, 20.8), e.P(X(x1), d, y1), e.P(X(x0), d, y0), e.N * k)
            quad("CRM", e.P(X(x0), .25, y0), e.P(X(x1), .25, y1), e.P(X(x1), -4.45, y1), e.P(X(x0), -4.45, y0), (0, 1, 0)); quad("CRM", e.P(X(x0), .25, y0 - .75), e.P(X(x1), .25, y1 - .75), e.P(X(x1), .25, y1), e.P(X(x0), .25, y0), e.N)
        a, b = sorted((X(11.4), X(h - .1))); e.box("BRK", a, b, -4.6, .5, 17.25, 20.7, "fse"); e.box("CRM", a, b, -4.7, .8, 20.7, 21.25, "ftbse", SOOT); e.box("CRM", a, b, .5, .62, 18.6, 19.1, "ftb")
        [urn((u, TC + s * 19.7), y) for u, y in ((-181.0, 21.2), (-158.6, 20.8))]


def stubs():
    """the taller stub wings behind the tower, one framed window over the other on each free side"""
    u, z0, z1 = TE, TC - 22, TC + 22; P = [(-143.5, z0), (u, z0), (u, z1), (-143.5, z1)]
    for i, e in enumerate(Edge(p, q) for p, q in zip(P, P[1:])):
        XS = [e.L / 2] if i != 1 else [5.3, e.L - 5.3]; e.face("ORN", 0, e.L, 0, 1.2, 13.4, orn("stripe", 0, e.L))
        for y0, y1, f, t, w, hd in ((G, E1 - 3.9, 20.4, 26.6, 2.6, "tri"), (E1, 48.8, 38.0, 44.0, 2.4, "arc")):
            e.wall("BRK", 0, e.L, 0, y0, y1, [(x - w / 2, x + w / 2, f, t, 0) for x in XS], .7); [aedicule(e, x, f, t, w, hd, 0, "tall") for x in XS]
        for x in ((.5, e.L - .5) if i == 1 else ()): e.box("CRM", x - .2, x + .2, 0, .4, -3, 52, "fse", IRON)
    for pr in (PLINTH, ent(13.4, 3.3, 1.1), ent(C1, 3.9), ent(48.8, 3.0, 1.1), para(51.7, 54.0)): sweep(P, pr, caps=(1, 1))
    quad("CRM", *[(a, 52.6, b) for a, b in rectangle(u, -143.5, z0, z1)], (0, 1, 0), None, SHADE); quad("BRK", *[(-143.5, y, v) for y, v in ((45, z0), (45, z1), (54, z1), (54, z0))], (1, 0, 0))


def west():
    stubs(); west_porch(); tower()

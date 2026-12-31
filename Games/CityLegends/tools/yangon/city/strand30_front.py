"""strand30_front.py: the street front with its gable, and the porch one car deep"""
from strand30_kit import *
S_ = .953; PX = lambda *q: [(p - 747.5) / 7.77 * S_ for p in q]                              # places on the front, from the picture
PIL = [(332, 370), (470, 500), (558, 588), (689, 718)]
WIN = [("winN", 386, 402), ("winM", 411, 441), ("winN", 451, 465), ("winS", 517, 546), ("winS", 595, 618), ("winS", 657, 680)]


def both(L, c=C):
    """left half given, right half mirrored"""
    o = []
    for q in L: a, b = PX(*q[-2:]); o += [(*q[:-2], c + a, c + b), (*q[:-2], c - b, c - a)]
    return sorted(o, key=lambda q: q[-2])


def hood(e, x, w, y):
    """small curved plaster cap"""
    r = 1.25 * w; e.ring("ART", x, y + .75 - .6 * r, r, r + .5, 0, .45, 6, 37, 143, f="oi"); [e.box("ART", *sorted((x + s * (w - .3), x + s * (w + .6))), 0, .52, y + .3, y + .85, "ftbse") for s in (-1, 1)]; e.box("ART", x - .4, x + .4, 0, .6, y + .4, y + .4 * r + 1.5, "fse")


def main():
    e = front(VF, "s"); W2 = both(WIN); P = both(PIL); top(TOPW); G = [(C + s * 41, 4.9, "winG") for s in (-1, 1)] + [(C + s * k, 1.75, "winP") for s in (-1, 1) for k in (27.2, 18.4)]
    e.wall("WAL", U0, U1, 0, 0, 19, [(x - w, x + w, 5.7, 14.6, False) for x, w, _ in G] + [(C - 4.4, C + 4.4, 2.7, 13.4, False)], .9); [art(e, n, x - w, x + w, -.6, 5.7, 14.6, .8, part=(0, 0, 1, 1) if n == "winG" else (.0, 0, .5, 1)) for x, w, n in G]; [trim(e, x - w - .4, x + w + .4, 5.0, 5.7, .4, "ftbse") for x, w, _ in G]
    e.box("ART", U0, C - 7, 0, .5, -.4, 2.7, "fte", STONE, cell("ART", "stone")); e.box("ART", C + 7, U1, 0, .5, -.4, 2.7, "fts", STONE, cell("ART", "stone"))
    for x0, x1 in ((C - 5.6, C - 4.4), (C + 4.4, C + 5.6)): trim(e, x0, x1, 2.7, 14.4, .45, "fse")
    trim(e, C - 6, C + 6, 13.4, 14.8, .6, "ftbse")
    for i in range(4): y1 = 2.7 - .675 * i; e.box("ART", C - 6.9, C + 6.9, .9 * i + (.0 if i else 0), .9 * (i + 1), 0, y1, "ftse", STONE); solid("Step", C - 6.9, C + 6.9, -2, y1, VF + .9 * i, VF + .9 * (i + 1))
    ca, cb = C - 2.45, C + 2.45
    e.wall("WAL", U0, U1, 0, 19, 35.6, [(a, b, 24.8, 31.7, False) for _, a, b in W2] + [(ca - .1, cb + .1, 24.8, 31.7, False)], .7); e.wall("WAL", U0, U1, 0, 35.6, 50, [(a, b, 38.8, 46.1, False) for _, a, b in W2] + [(ca, cb, 38.8, 44.0, True)], .7, 6)
    for n, a, b in W2: art(e, n, a, b, -.5, 24.8, 31.7, .4); art(e, "winM" if n == "winS" else n, a, b, -.5, 38.8, 46.1, .4)
    art(e, "winG", ca - .1, cb + .1, -.5, 24.8, 31.7, .6, part=(0, 0, 1, 1)); art(e, "winA", ca, cb, -.5, 38.8, 46.45, .6); e.slab("ART", [(C - .7, 45.6), (C + .7, 45.6), (C + 1.1, 48.6), (C - 1.1, 48.6)], 0, .6, W_)
    for s in (-1, 1):
        for a, b in (PX(383, 467),): a, b = sorted((C + s * a, C + s * b)); trim(e, a, b, 38.1, 38.8, .4, "ftbse"); trim(e, a, b, 24.1, 24.8, .4, "ftbse"); trim(e, a, b, 33.0, 33.25, .16, "ftb"); trim(e, a, b, 36.6, 36.85, .16, "ftb")
    for n, a, b in W2:
        if n == "winS": trim(e, a - .5, b + .5, 38.1, 38.8, .4, "ftbse"); hood(e, (a + b) / 2, (b - a) / 2 + .55, 31.9)
    trim(e, ca - .5, cb + .5, 38.1, 38.8, .4, "ftbse")
    for a, b in P:
        e.box("WAL", a, b, 0, .7, 19, 49.4, "fse", W_); m = (a + b) / 2; art(e, "panel", m - 1.05, m + 1.05, .77, 45.2, 47.6); trim(e, a - .3, b + .3, 49.4, 50.4, 1.0, "ftbse"); [trim(e, x, x + .28, 21.5, 49.4, .86, "fse", .7) for x in ((a + .35), (b - .63)) if b - a > 4]
        trim(e, a, b, 52.4, 53.6, 1.35, "ftbse", 1.0)
        if abs(m - C) > 23: e.box("WAL", a, b, 0, .8, 53.6, 56.7, "fse"); trim(e, a - .3, b + .3, 56.7, 57.3, 1.1, "ftbse", -1.4); trim(e, m - 1, m + 1, 54.3, 55.9, .95, "fse")
    trim(e, U0, U1, 50.4, 50.8, .5); dents(e, U0, U1, .75, 51.5, 52.4); quad("ART", e.P(U0, 0, 51.5), e.P(U1, 0, 51.5), e.P(U1, .75, 51.5), e.P(U0, .75, 51.5), (0, -1, 0), None, SOFT)
    # gable
    g0, g1, tip = C - 23.6, C + 23.6, 63.4; e.poly("WAL", [(g0 + 1.5, 53.6), (g1 - 1.5, 53.6), (C, tip - .7)], 1.0)
    for s in (-1, 1):
        p, q = np.array([C + s * 24.6, 53.4]), np.array([C, tip]); n = np.array([0, 1.0]); Z = lambda z, o, d: e.P(z[0], d, z[1] + o)
        quad("ART", Z(p, 0, 1.75), Z(q, 0, 1.75), Z(q, 1.0, 1.75), Z(p, 1.0, 1.75), e.N); quad("ART", Z(p, 1.0, 1.75), Z(q, 1.0, 1.75), Z(q, 1.0, -.5), Z(p, 1.0, -.5), e.U * s * .4 + np.array([0, 1, 0])); quad("ART", Z(p, 0, 1.75), Z(q, 0, 1.75), Z(q, 0, 1.0), Z(p, 0, 1.0), np.array([0, -1.0, 0]), None, SOFT)
        for i in range(3): a, b = p + (q - p) * (.06 + .94 * i / 3 if i else .06), p + (q - p) * ((i + 1) / 3); quad("ART", Z(a, -.95, 1.12), Z(b, -.95, 1.12), Z(b, 0, 1.12), Z(a, 0, 1.12), e.N, [cell("ART", "dent")[j] for j in ((0, 1, 2, 3) if s < 0 else (1, 0, 3, 2))])
        quad("ROF", Z(p, .95, -.5), Z(q, .95, -.5), Z(q, .95, -20), Z(p, .95, -20), e.U * s * .4 + np.array([0, 1, 0]))
    e.ring("ART", C, 58.6, 1.7, 2.3, 1.0, 1.35, 20); e.face("CUT", C - 7.4, C + 7.4, 1.25, 54.2, 55.9, cell("CUT", "sign"))


def porch():
    e = front(VP, "s"); k = .0961; cols = [(p - 745) * k for p in (266, 352, 440, 528, 615, 680)]; H = 51.0; top(21.4)
    X = [C + s * x for x in cols for s in (-1, 1)]; X.sort()
    for x in X:
        c = (x, VP - 1.35); lathe("ART", c, [(1.5, 1.7), (1.45, 2.2), (1.16, 2.5), (1.14, 7), (1.0, 14.6), (1.0, 14.9), (1.42, 15.3), (1.42, 15.8)], 14, [W_, W_, (247, 236, 206), (247, 236, 206), W_, W_, W_], 0); e.box("ART", x - 1.7, x + 1.7, -3.0, .25, -1.4, 1.7, "ftse", STONE); solid("Column", x - 1.4, x + 1.4, -1, 16, VP - 2.7, VP)
    for a, b in ((C - H, C - H + 3.6), (C - 11.15, C - 7.8), (C + 7.8, C + 11.15), (C + H - 3.6, C + H)):
        q = Edge((0, VP - 3.4), (-100, VP - 3.4)); e.box("ART", a, b, -3.4, 0, 1.7, 15.8, "f", W_, cell("ART", "block")); front(b, "e").face("ART", -VP, -VP + 3.4, 0, 1.7, 15.8, cell("ART", "block")); front(a, "w").face("ART", VP - 3.4, VP, 0, 1.7, 15.8, cell("ART", "block")); q.face("ART", -b, -a, 0, 1.7, 15.8, cell("ART", "block")); e.box("ART", a - .25, b + .25, -3.6, .3, -1.4, 1.7, "ftse", STONE); solid("Pier", a, b, -1, 16, VP - 3.4, VP); m = (a + b) / 2; e.face("CUT", m - .65, m + .65, .5, 8.2, 11.4, cell("CUT", "lamp"))
    R_ = X[:6], X[6:]; mids = [(p + q) / 2 for g in ((X[0:5]), (X[7:])) for p, q in zip(g, g[1:])]
    e.box("ART", C - H, C - 6.6, -2.9, -.1, -1.4, .9, "ft", STONE); e.box("ART", C + 6.6, C + H, -2.9, -.1, -1.4, .9, "ft", STONE); bk = Edge((0, VP - 2.9), (-100, VP - 2.9)); bk.face("ART", -C + 6.6, -C + H, 0, -.4, .9, None, STONE); bk.face("ART", -C - H, -C - 6.6, 0, -.4, .9, None, STONE); [pot(m, VP - 1.4, .9) for m in mids]
    solid("Kerb", C - H, C - 6.6, -2, .9, VP - 2.9, VP); solid("Kerb", C + 6.6, C + H, -2, .9, VP - 2.9, VP)
    # beams, ceiling, terrace, parapet with iron panels, little gable
    b0, b1 = VF, VP; ends = ((front(C - H, "w"), b0, b1), (front(C + H, "e"), -b1, -b0)); full = [(e, C - H, C + H)] + list(ends)
    for f, a, b in full: f.box("WAL", a, b, -2.6, 0, 15.8, 18.1, "f"); f.face("ART", a, b, .12, 15.8, 16.3)
    flat("WAL", C - H, C + H, VF, VP, 15.8, (214, 208, 196), -1); [e.box("WAL", C + x - .7, C + x + .7, VF - VP + .1, -2.4, 14.9, 15.8, "bse", (224, 218, 206)) for x in (-34, -9.5, 9.5, 34)]
    e.box("ART", C - H - .8, C + H + .8, 0, .8, 18.1, 19.0, "ftbse"); ends[0][0].box("ART", b0, b1, 0, .8, 18.1, 19.0, "ftb"); ends[1][0].box("ART", -b1, -b0, 0, .8, 18.1, 19.0, "ftb"); flat("ART", C - H, C + H, VF, VP, 19.0, (170, 164, 150))
    GR = sorted([C + s * x for x in (42.5, 33.9, 25.4, 16.7) for s in (-1, 1)]); e.wall("WAL", C - H, C + H, 0, 19, 21.0, [(x - 2, x + 2, 19.5, 20.8, False) for x in GR], .6); i_ = Edge((0, VP - .6), (-100, VP - .6)); i_.wall("WAL", -C - H, -C + H, 0, 19, 21.0, [(-x - 2, -x + 2, 19.5, 20.8, False) for x in GR], 0, f=""); [(e.face("CUT", x - 2, x + 2, -.2, 19.5, 20.8, cell("CUT", "grille"))) for x in GR]
    for f, a, b in ends: f.face("WAL", a, b, 0, 19, 21.0); f.box("ART", a, b, -.7, .25, 21.0, 21.5, "ftb")
    e.box("ART", C - H - .25, C + H + .25, -.75, .25, 21.0, 21.5, "ftbse"); e.slab("ART", [(C - 7.2, 19.0), (C + 7.2, 19.0), (C, 21.7)], 0, .75, W_); e.poly("WAL", [(C - 5.2, 19.25), (C + 5.2, 19.25), (C, 21.15)], .85, (226, 220, 208)); e.face("CUT", C - 6.4, C + 6.4, .16, 16.45, 17.75, cell("CUT", "signB"))
    solid("Roof", C - H, C + H, 15.8, 19, VF, VP); [solid("Parapet", *q) for q in ((C - H, C + H, 19, 21.5, VP - .7, VP), (C - H, C - H + .7, 19, 21.5, VF, VP), (C + H - .7, C + H, 19, 21.5, VF, VP))]
    for sg in (-1, 1): u = C + sg * (H - 1.35); lathe("ART", (u, VF + 4.2), [(1.5, 1.2), (1.16, 1.9), (1.0, 14.6), (1.42, 15.3), (1.42, 15.8)], 14, [W_, (247, 236, 206), W_, W_], 0); prism("ART", [(u - 1.6, VF + 2.6), (u + 1.6, VF + 2.6), (u + 1.6, VF + 5.8), (u - 1.6, VF + 5.8)], -1.4, 1.2, STONE); solid("Column", u - 1.4, u + 1.4, -1, 16, VF + 2.8, VF + 5.6); f = front(u + sg * 1.35, "e" if sg > 0 else "w"); v0, v1 = VF + .05, VF + 2.4; a, b = (-v1, -v0) if sg > 0 else (v0, v1); f.box("ART", a, b, -2.6, 0, -.4, 15.8, "fse", W_, cell("ART", "block"))
    [lantern(C + x, 15.7, (VF + VP) / 2 - 1, 1.25) for x in (-38, -21, 0, 21, 38)]

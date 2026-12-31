"""station30_tower.py: one of the four towers of the station: base with door, white shaft with slot windows, open top room, five gold roofs, needle"""
import math, numpy as np
from ot30_kit import *
GOLD = (255, 255, 255); DG = (168, 160, 150); WHITE = (250, 250, 250)


def ring4(cu, cv, h):
    """the four walls of a square: north, east, south, west, each read left to right from outside; x 0 = middle"""
    return [Edge((cu, cv - h), (cu - 100, cv - h)), Edge((cu + h, cv), (cu + h, cv - 100)), Edge((cu, cv + h), (cu + 100, cv + h)), Edge((cu - h, cv), (cu - h, cv + 100))]


def stepped(k, e, x0, x1, y, d, back, n=2, w=.9, h=.75, col=W_):
    """the stepped upper corners of an opening (x0..x1, head y)"""
    for i in range(n):
        for a, b in ((x0, x0 + w * (n - i)), (x1 - w * (n - i), x1)): e.box(k, a, b, d - back, d, y - h * (i + 1), y - h * i, "fb" + ("e" if a == x0 else "s"), col)


def crown(e, h, y, col=GOLD):
    """one gold roof side: gable dip in the middle, horns at the corners; h = half width at the edge, y = edge height"""
    return e, h, y, col


def roofs(cu, cv):
    # eave of the top room: every side rises to a small gable in its middle and curls up at the corners
    h, y, hi = 11.7, 60.2, 6.9; X = [-h, -h * .62, -h * .36, 0, h * .36, h * .62, h]; Y = [y + 1.0, y, y + .3, y + 4.4, y + .3, y, y + 1.0]
    for e in ring4(cu, cv, h):
        for a, b, p, q in zip(X, X[1:], Y, Y[1:]):
            m = (a + b) / 2; t = lambda x: x * hi / h                                  # gold edge band, white board under it, soffit, roof up to the drum
            e.face("CUT", a, b, .06, 0, 0) if False else None
            quad("CUT", e.P(a, .10, p), e.P(b, .10, q), e.P(b, .10, q + 2.0), e.P(a, .10, p + 2.0), e.N, cell("CUT", "crest", *((a + h) / (2 * h) * .75, 0, (b + h) / (2 * h) * .75, 1)), GOLD)
            quad("ART", e.P(a, 0, p - .5), e.P(b, 0, q - .5), e.P(b, 0, q + .4), e.P(a, 0, p + .4), e.N, cell("ART", "gold"), DG)
            quad("WAL", e.P(a, 0, p - .5), e.P(b, 0, q - .5), e.P(b * .73, -3.4, 59.6), e.P(a * .73, -3.4, 59.6), (0, -1, 0), None, SHADE)
            quad("ART", e.P(a, 0, p + .4), e.P(b, 0, q + .4), e.P(t(b), -(h - hi), 65.6), e.P(t(a), -(h - hi), 65.6), (e.N[0] * .5, 1, e.N[2] * .5), cell("ART", "gold"), DG)
        for x in (-h, h): e.face("CUT", *sorted((x, x + (2.6 if x < 0 else -2.6))), .22, y + 1.0, y + 4.2, cell("CUT", "horn", *((1, 0, 0, 1) if x < 0 else (0, 0, 1, 1))), GOLD)
        e.face("CUT", -1.7, 1.7, .22, y + 5.4, y + 8.8, cell("CUT", "flame"), GOLD); e.face("CUT", -1.9, 1.9, -2.45, 55.6, 60.6, cell("CUT", "flame"), GOLD)
    # five tiers: neck, underside, edge with its spikes, slope
    T = [(6.6, 65.6, 4.7), (5.3, 69.0, 3.8), (4.2, 72.2, 3.0), (3.2, 75.2, 2.2), (2.4, 78.0, 1.6)]
    for i, (w, y0, n) in enumerate(T):
        y1 = T[i + 1][1] if i < 4 else 80.3; m = T[i + 1][2] if i < 4 else 1.3
        for e in ring4(cu, cv, w):
            c = .9 if i < 3 else .6; P = [(-w, y0 + .7), (-w * .4, y0), (w * .4, y0), (w, y0 + .7)]
            for (a, p), (b, q) in zip(P, P[1:]):
                quad("ART", e.P(a, 0, p), e.P(b, 0, q), e.P(b, 0, q + c), e.P(a, 0, p + c), e.N, cell("ART", "gold"), GOLD)
                quad("ART", e.P(a, 0, p + c), e.P(b, 0, q + c), e.P(b * m / w, m - w, y1 - .9), e.P(a * m / w, m - w, y1 - .9), (e.N[0] * .6, .8, e.N[2] * .6), cell("ART", "gold"), DG)
            e.face("CUT", -w, w, .06, y0 + c * .6, y0 + c + (1.9 if i < 3 else 1.4), cell("CUT", "crest", 0, 0, [1, .75, .62, .5, .375][i], 1), GOLD)
            quad("ART", e.P(-w, 0, y0), e.P(w, 0, y0), e.P(n, n - w, y0 + .2), e.P(-n, n - w, y0 + .2), (0, -1, 0), cell("ART", "gold"), (120, 104, 84))
            if i < 4: e2 = m; quad("ART", e.P(-m, m - w, y1 - .9), e.P(m, m - w, y1 - .9), e.P(m, m - w, y1 + .3), e.P(-m, m - w, y1 + .3), e.N, cell("ART", "gold"), (150, 126, 92))
            for s in (-1, 1): e.face("CUT", *sorted((s * w, s * (w - 1.5))), .14, y0 + c + .1, y0 + c + 2.4, cell("CUT", "horn", *((1, 0, 0, 1) if s < 0 else (0, 0, 1, 1))), GOLD)
    lathe("ART", (cu, cv), [(1.5, 79.2), (1.55, 80.4), (.95, 81.0), (1.15, 81.7), (.7, 82.4), (.8, 83.2), (.42, 84.4), (.5, 85.2), (.22, 86.6), (.34, 87.4), (.05, 91.2)], 6, [GOLD, DG] * 5)


def tower(cu, cv=-11.85, sides="nesw", door="n"):
    """sides = which walls stand free down to the ground (others start over the roofs next to them)"""
    hb, h, r = (12.9, 11.85), 9.7, 9.1; low = dict(n=0, e=0, s=0, w=0); top(26)
    for i, s in enumerate("nesw"):
        e = [Edge((cu, cv - hb[1]), (cu - 100, cv - hb[1])), Edge((cu + hb[0], cv), (cu + hb[0], cv - 100)), Edge((cu, cv + hb[1]), (cu + 100, cv + hb[1])), Edge((cu - hb[0], cv), (cu - hb[0], cv + 100))][i]; w = hb[i % 2]; e.w = w
        if s in sides:                                                      # base: pilasters, door or window bay with a gold flame
            e.wall("WAL", -w, w, 0, -1, 13.6, [(-2.4, 2.4, .4, 9.2, False)], .7); art(e, "door", -2.4, 2.4, -.7, .4, 9.2, .5)
            [e.box("WAL", a, b, 0, .45, 0, 13.2, "fse") for a, b in ((-w + 1.2, -w + 3.4), (-5.6, -3.7), (3.7, 5.6), (w - 3.4, w - 1.2))]; e.face("CUT", -1.6, 1.6, .12, 9.4, 12.8, cell("CUT", "flame"))
    rim("WAL", cu - 13.8, cu + 13.8, cv - 12.75, cv + 12.75, 13.6, 14.5, 1.0); q = 14.5
    for P in (((cu - 13.8, cv - 12.75), (cu + 13.8, cv - 12.75), (cu + h, cv - h), (cu - h, cv - h)), ((cu + 13.8, cv - 12.75), (cu + 13.8, cv + 12.75), (cu + h, cv + h), (cu + h, cv - h)), ((cu + 13.8, cv + 12.75), (cu - 13.8, cv + 12.75), (cu - h, cv + h), (cu + h, cv + h)), ((cu - 13.8, cv + 12.75), (cu - 13.8, cv - 12.75), (cu - h, cv - h), (cu - h, cv + h))):
        quad("WAL", *[(a, q, b) for a, b in P], (0, 1, 0), None, (206, 200, 190))
    top(57)
    for i, e in enumerate(ring4(cu, cv, h)):
        H = [(20.8, 26.0), (31.0, 35.9), (42.0, 47.0)]; e.wall("WAL", -h, -1.0, 0, 14.5, 53.2, uvf=None); e.wall("WAL", 1.0, h, 0, 14.5, 53.2)
        y = 14.5
        for a, b in H + [(53.2, 53.2)]:
            e.face("WAL", -1, 1, 0, y, a); y = b
            if a < 53: art(e, "slot", -1, 1, -.8, a, b, .35); [quad("WAL", e.P(x, 0, a), e.P(x, 0, b), e.P(x, -.8, b), e.P(x, -.8, a), e.U * -x, None, SHADE) for x in (-1, 1)]; quad("WAL", e.P(-1, 0, a), e.P(1, 0, a), e.P(1, -.8, a), e.P(-1, -.8, a), (0, 1, 0), None, SHADE); quad("WAL", e.P(-1, 0, b), e.P(1, 0, b), e.P(1, -.8, b), e.P(-1, -.8, b), (0, -1, 0), None, SHADE)
        for a, b in ((-4.5, -2.6), (2.6, 4.5), (-8.9, -7.4), (7.4, 8.9)): e.box("WAL", a, b, 0, .5, 14.5, 51.6 if abs(a + b) > 12 else 49.4, "fset", (255, 255, 255))
    flat("WAL", cu - h, cu + h, cv - h, cv + h, 53.2, (150, 146, 138)); top(70)
    for e in ring4(cu, cv, r):                                              # the open room: corner posts, louvres, a small arch in the middle
        e.wall("WAL", -r, r, 0, 53.2, 60.2, [(-7.6, -3.3, 53.6, 59.4, False), (-1.15, 1.15, 53.6, 57.0, True), (3.3, 7.6, 53.6, 59.4, False)], 1.1, 4)
        for a, b in ((-7.6, -3.3), (3.3, 7.6)): art(e, "louv", a, b, -1.1, 53.6, 59.4)
        art(e, "slot", -1.2, 1.2, -1.1, 53.6, 58.3); e.box("WAL", -2.4, -1.6, 0, .4, 53.2, 59.6, "fse"); e.box("WAL", 1.6, 2.4, 0, .4, 53.2, 59.6, "fse")
    roofs(cu, cv); solid("Tower", cu - 13.8, cu + 13.8, -2, 60, cv - 12.6, cv + 12.6)

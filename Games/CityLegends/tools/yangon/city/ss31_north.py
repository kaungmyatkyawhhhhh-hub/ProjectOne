"""ss31_north.py (31 Dec 2026): Shwedagon's NORTH gate: low broad hall with green roofs and three nested golden gables, two big lions right behind the street fence,
stone court down to the pavement, square green pond on the right. From a photo of 19 May 2015 and the satellite. Called by shwedagon_stairs31.py"""
from ss31_yard import *  # noqa: F403
from ss31_body import small_tower
LIONS = [(5.35, 7.4, -.95, .86), (-5.35, 7.4, -.95, .86)]
Y0 = (102.6 - 107.0) / 3; S1 = 3.0; W = 6.0; HW = 10.3; L, R = -11.0, 8.2; CD = -5.6
T3 = [(2.5, 8.9, .40, 1.8), (1.85, 10.5, .34, 1.35), (1.35, 11.8, .30, .95), (1.0, 12.9, .24, .68)]


def build(k, p):
    f = p.f; k.to("GAT"); hall(k, f); court(k, f); pond(k, f)


def col(k, f, e, d, y0, y1, r=.33):
    """red-brown pillar with a green foot and a golden head"""
    lathe(k, f, e, d, [(r, y0), (r, y0 + 1.2)], 6, "green"); lathe(k, f, e, d, [(r, y0 + 1.2), (r, y1)], 6, "rust"); lathe(k, f, e, d, [(r + .07, y1 - .75), (r + .07, y1 - .1)], 6, "bead", wrap=.5)


def hall(k, f):
    k.tint = (1.12, 1.08, 1.05)
    for sg in (1, -1):
        for d in (-1.0, -5.0, -9.0):
            for e, h in ((2.9, 5.6), (6.2, 4.4), (9.6, 4.4)): col(k, f, sg * e, d, 0, h)
        arm(k, f, sg, (0, 9.1), (3.3, 6.5), .75, .55, -3.6, side_eave=.45, end=1.25); arm(k, f, sg, (1.7, 6.9), (6.6, 4.6), .25, .52, -2.6, side_eave=.42, end=1.2, under="wood")
        gable(k, f.turned(1 if sg > 0 else 3, 0, -5.2), 2.2, 4.9, 2.1, 10.75, .42, 7.0); a, b = sorted((sg * 3.2, sg * 5.9)); front(k, f, a, b, -.95, 3.2, 4.5, cut("lace", .5, .5 if sg > 0 else 0), cutout=True); a, b = sorted((sg * 6.5, sg * 9.3)); front(k, f, a, b, -.95, 3.2, 4.35, cut("lace", .5, .5 if sg > 0 else 0), cutout=True)
        a, b = sorted((sg * 6.55, sg * 9.3)); front(k, f, a, b, -.8, -.02, .95, cut("fence", .4), cutout=True); side(k, f, sg * 9.6, -8.7, -1.3, -.02, .95, cut("fence", 1.2), sg > 0, True); side(k, f, sg * 9.6, -8.7, -1.3, 3.3, 4.45, cut("lace", 1), sg > 0, True)
        front(k, f, *sorted((sg * W, sg * HW)), -9.8, 0, 4.6, row("white", 4.3, 4)); small_tower(k, f.turned(0, sg * 7.4, -5.2), 6.9, .62, n=2)
    r = row("wood", 6, 1.2); k.face(f, [(-3.2, .45, 6.5), (3.2, .45, 6.5), (0, .45, 9.0)], (0, 1, 0), [r[0], r[1], (.5 * (r[0][0] + r[1][0]), r[2][1])]); box(k, f, -3.3, 3.3, .42, .56, 6.2, 6.62, "band", "fb"); front(k, f, -.7, .7, .62, 6.75, 8.3, cut("niche"), cutout=True); front(k, f, -.34, .34, .66, 6.7, 7.9, cut("anti"), cutout=True)
    front(k, f, -2.6, 2.6, -.95, 4.3, 6.2, cut("lace", 1), cutout=True); level(k, f, -HW, HW, -9.9, -.2, 4.55, row("plank", 20, 9), False); front(k, f, -6.2, 6.2, -.15, 4.5, 6.3, row("wood", 12, 1.2))
    eave(k, f, -10.9, 10.9, -10.4, -.3, 4.5, .46, (-6.4, 6.4, -8.4, -2.6), 6.7); eave(k, f, -6.6, 6.6, -9.2, -1.6, 6.9, .44, (-2.0, 2.0, -7.2, -4.0), 9.0); front(k, f, -6.4, 6.4, -2.6, 6.6, 7.0, row("wood", 12, 1)); [side(k, f, s * 6.4, -8.4, -2.6, 6.6, 7.0, row("wood", 6, 1), s > 0) for s in (1, -1)]
    t = f.turned(0, 0, CD); tower(k, t, T3, "wood", 1); spire(k, t, 13.6, .62, 5.4)
    for e, y in ((0, 9.7), (2.2, 8.0), (-2.2, 8.0), (4.4, 6.4), (-4.4, 6.4)): post(k, f, e, .6, y, 1.5, .13)


def floor_y(e, d):
    de, ye = edge("N", e); return Y0 + (ye - Y0) * max(0, min(1, (d - S1) / max(.1, de - S1)))


def court(k, f):
    ST = row("stone", 6, 3); level(k, f, -W, W, -10, -.8, 0, row("stone", 12, 3)); [level(k, f, *sorted((s * W, s * HW)), -10, .4, 0, row("stone", 4, 3)) for s in (1, -1)]; steps(k, f, W, W, -.8, S1, Y0, 9); pave(k, f, "N", L, R, lambda e: (S1, Y0))
    for sg in (1, -1):
        a, b = sorted((sg * W, sg * HW)); front(k, f, a, b, .4, Y0 - 1, .0, row("white", 4, 2.4)); box(k, f, a, b, .4, .5, -.3, -.05, "wcarve", "ftb"); side(k, f, sg * HW, -10, .4, Y0 - 1.5, .02, row("white", 10, 2.4), sg > 0)
        prism(k, f, tuple(sorted((sg * W, sg * (W + .45)))), (Y0 - 1, .4, Y0 + .45), .4, S1 + .1, "white"); stand(k, f, sg * (W + .22), S1 + .2, Y0 - 1, .34, Y0 + .95, True)
        box(k, f, sg * 5.35 - 2.75, sg * 5.35 + 2.75, 3.5, 10.7, Y0 - 1.6, -.97, "white", "flrkt", 2.5); box(k, f, sg * 5.35 - 2.8, sg * 5.35 + 2.8, 3.45, 10.75, -1.24, -1.03, "bead", "flrkb")
    # street fence: white posts with golden buds, gate open in the middle
    P = lambda e, g=.35: (e, edge("N", e)[0] - g, edge("N", e)[1]); fence(k, f, [P(L + .3), P(-8.6), P(-6.3), P(-4.0)], high=1.5, wall=.55); fence(k, f, [P(2.0), P(4.0), P(6.0), P(R - .3)], high=1.5, wall=.55)
    # retaining walls that hold the hill: left of the court, and behind both
    side(k, f, L, S1 - 2.6, 9.0, Y0 - 1.5, Y0 + 1.5, row("white", 9, 3), True); side(k, f, L - .3, S1 - 2.6, 9.0, Y0 - 1.5, Y0 + 1.5, row("white", 9, 3), False); level(k, f, L - .3, L, S1 - 2.6, 9.0, Y0 + 1.5, row("white", .3, .3)); front(k, f, L - .3, L, 9.0, Y0 - 1.5, Y0 + 1.5, row("white", .3, 3))
    for sg in (1, -1): e0, e1 = sorted((sg * HW, sg * 9.15)); front(k, f, e0, e1, -9.95, -1, 3.0, row("white", 1.2, 3)); side(k, f, sg * (HW + .03), -10, .42, 0, 1.0, row("white", 10, 1.5), sg > 0); side(k, f, sg * (HW - .22), -10, .42, 0, 1.0, row("white", 10, 1.5), sg < 0); level(k, f, *sorted((sg * (HW + .03), sg * (HW - .22))), -10, .42, 1.0, row("white", .3, .3)); front(k, f, *sorted((sg * (HW + .03), sg * (HW - .22))), .42, 0, 1.0, row("white", .3, 1))
    level(k, f, L, -HW, S1 - 2.6, S1, Y0, row("stone", .7, 1)); level(k, f, -HW, -W, .4, S1, Y0 + .01, row("stone", 4, 2)); level(k, f, W, R, .4, S1, Y0 + .01, row("stone", 2, 2))


def pond(k, f):
    """square pond with a white rim (satellite: 48 by 73 studs)"""
    e0, e1, d0, d1 = R + .3, 23.4, .8, 21.6; y1 = (103.4 - 107) / 3; b = y1 - 2.3; w = .55
    for q in ((e0, e1, d1 - w, d1), (e0, e1, d0, d0 + w), (e0, e0 + w, d0 + w, d1 - w), (e1 - w, e1, d0 + w, d1 - w)): box(k, f, *q, b, y1, "white", "flrkt", 2.5)
    k.tint = (.75, 1.0, .72); level(k, f, e0 + w, e1 - w, d0 + w, d1 - w, y1 - .35, sw("green")); k.tint = (1, 1, 1)
    for a, z in ((e0 + .28, d1 - .28), (e1 - .28, d1 - .28), (e1 - .28, d0 + .28), (e0 + .28, d0 + .28)): lathe(k, f, a, z, [(.36, y1 - .02), (.36, y1 + .5), (.45, y1 + .55), (0, y1 + 1.1)], 4, "white", .785)


def zones(p):
    y = p.y; o = [(-HW - .3, HW + .3, -10, .4, y - 1.6, "cut", 2.4), (R, 23.7, .5, 21.9, 101.0, "cut", 1.4), (L - .3, R, .4, S1, 102.6 - 1.2, "set", 2.6)]
    for e in range(-11, 9):
        de, ye = edge("N", e + .5); n = max(1, int((de - S1) / 1.5))
        for i in range(n): a, b = S1 + (de - S1) * i / n, S1 + (de - S1) * (i + 1) / n; o.append((max(e, L - .3), min(e + 1, R), a, b, y + min(floor_y(e, a), floor_y(e + 1, b), floor_y(e, b), floor_y(e + 1, a)) * 3 - 1.2, "set", 2.6))
    return o

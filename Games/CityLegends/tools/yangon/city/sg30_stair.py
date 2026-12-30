"""sg30_stair.py: the covered stair behind the gate, 200 m up the hill (the shape of the old one, so its ramps and walls still fit): stepped floor, halls at the side,
white outer walls, stepped roofs with gold edges, small towers on the ridge. Called by shwedagon30.py"""
import numpy as np
from holy_kit30 import *  # noqa: F403
IN, WALL = 6.4, 9.6                                 # half width of the walk, of the outer walls (metres)
CUTS_D = [-12, -34, -58, -82, -106, -124, -141, -158, -179, -200]      # where a roof ends and the next, higher one begins
SPIRES = [-25, -54, -70, -92, -110, -129, -149, -169, -190]


def build(k, f):
    from shwedagon30 import STEPS, floor_at
    k.to("COR"); y0 = 0.0
    for a, b, l in STEPS:                            # steps: a = nearer the road
        w = 4.55 if a < 5.6 else IN
        if l - y0 > .01: front(k, f, -w, w, -a, y0, l, row("stone", 2 * w, .5))
        level(k, f, -w, w, -b, -a, l, row("stone", 2 * w, 1.0)); y0 = l
        if a < 5.6 and l > .01: [side(k, f, sg * 4.55, max(-b, -5.6), -a, -.02, l, row("stone", b - a, .6), sg > 0) for sg in (1, -1)]
    for sg in (1, -1):                               # narrow part behind the lions
        side(k, f, sg * 6.45, -12, -5.6, 0, 5.2, row("white", 6.4, 5.2), sg > 0); side(k, f, sg * IN, -12, -5.6, 0, 5.2, row("wood", 6.4, 2), sg < 0)
        a, b = sorted((sg * 4.2, sg * 6.45)); front(k, f, a, b, -5.6, 0, 6.2, row("white", 2.2, 3)); a, b = sorted((sg * 6.4, sg * WALL)); front(k, f, a, b, -11.96, -1.5, 6.0, row("white", 3.2, 4))
    eave(k, f, -6.9, 6.9, -12.6, -5.3, 5.2, .36, (-2.6, 2.6, -12.4, -5.6), 7.4, "rl", 1, 1, finials=False)
    level(k, f, -6.45, 6.45, -12, -5.6, 5.18, row("plank", 12.9, 4), False)
    lantern(k, f.turned(0, 0, -11.9, 8.3))
    for i in range(len(CUTS_D) - 1): roof(k, f, CUTS_D[i], CUTS_D[i + 1], floor_at, first=i == 0)
    for d in SPIRES:
        i = next(j for j in range(9) if CUTS_D[j] >= d >= CUTS_D[j + 1]); y = floor_at(CUTS_D[i + 1] + .1) + 4.3 + 4.2; t = f.turned(0, 0, d, y - .3, 1.45); T = [(1.9, .0, .26, 1.25), (1.4, 1.35, .22, .95), (1.05, 2.5, .2, .7), (.78, 3.5, .17, .5)]
        for (w, h, th, nk), nx in zip(T, T[1:] + [(0, 4.2, 0, 0)]):
            eave(k, t, -w, w, -w, w, h, th, (-nk, nk, -nk, nk), h + th + .55 * (nx[1] - h - th), finials=False)
            for s in range(4): u = t.turned(s); front(k, u, -nk, nk, nk, h - .5 if h == 0 else h + th + .5 * (nx[1] - h - th), nx[1] + .02, row("wood", 2 * nk, 1)); g = w * .42; k.face(u, [(-g, w + .06, h + th * .4), (g, w + .06, h + th * .4), (g, w + .06, h + th * .4 + g * 1.7), (-g, w + .06, h + th * .4 + g * 1.7)], (0, 1, 0), cut("anti"), True)
        spire(k, t, 4.0, .46, 4.0, n=6)


def roof(k, f, d1, d0, floor_at, first):
    """one length of the stair, d1 nearer the road; the roof is level and sits on the height of its upper end"""
    if not first:                                   # wall between the roof below and this one
        yp = floor_at(d1 + .1) + 4.3; q = floor_at(d0 + .1) + 4.3; front(k, f, -6.3, 6.3, d1 - .02, yp + 1.9, q + .02, row("wood", 12.6, 1))
        for sg in (1, -1): a, b = sorted((sg * 6.3, sg * WALL)); front(k, f, a, b, d1 - .02, yp - .1, q + .02, row("wood", 3.3, 1))
    top = floor_at(d0 + .1); low = floor_at(d1 - .1); y = top + 4.3; n = max(2, round((d1 - d0) / 6)); dd = np.linspace(d1, d0, n + 1)
    for sg in (1, -1):
        s = f.turned(1 if sg > 0 else 3)               # looks out of the side: its e runs along the stair
        side(k, f, sg * WALL, d0, d1, low - 3.0, y + .1, row("white", d1 - d0, 6.0), sg > 0); side(k, f, sg * (WALL - .18), d0, d1, low, y + .1, row("wood", d1 - d0, 2.4), sg < 0)
        side(k, f, sg * (WALL + .05), d0, d1, y - .75, y - .2, row("wcarve", d1 - d0, .55), sg > 0)
        for a, b in zip(dd, dd[1:]):                   # shop floors, one height every six metres; pillars; windows
            h = floor_at(b + .1) + .12; lo = floor_at(a - .1) - .05; m = (a + b) / 2; e0, e1 = sorted((sg * IN, sg * (WALL - .18))); level(k, f, e0, e1, b, a, h, row("stone", 3, 1)); side(k, f, sg * IN, b, a, lo, h, row("stone", a - b, .5), sg < 0); front(k, f, e0, e1, a, lo - .8, h, row("stone", 3, .5))
            lathe(k, f, sg * IN, a - .6, [(.24, lo - .1), (.24, y)], 4, "pillar", .785, wrap=.2)
            w = 1.05; side(k, f, sg * (WALL + .04), m - w - .12, m + w + .12, h + .85, h + 2.95, sw("white"), sg > 0); side(k, f, sg * (WALL + .08), m - w, m - .05, h + .95, h + 2.85, sw("dark"), sg > 0); side(k, f, sg * (WALL + .08), m + .05, m + w, h + .95, h + 2.85, sw("dark"), sg > 0)
        prof = [(10.2, y, 6.3, y + 1.7), (6.6, y + 2.0, 0, y + 4.6)]      # two leaning roofs, the upper one over the walk
        for e, h, ei, hi in prof:
            L = d1 - d0; A = (sg * e, d1, h + .3); D = (sg * e, d0, h + .3); C = (sg * ei, d0, hi); Z = (sg * ei, d1, hi); slope(k, f, A, D, C, Z, (sg, 0, 1.5)); side(k, f, sg * e, d0, d1, h, h + .36, row("band", L, .36), sg > 0); m = max(1, round(L / 3.4 * 2)) / 2
            k.face(f, [(sg * (e - .04), d1, h + .33), (sg * (e - .04), d0, h + .33), (sg * (e - .04), d0, h + .88), (sg * (e - .04), d1, h + .88)], (sg, 0, 0), cut("crest", m, .25), True)
            k.face(f, [(sg * e, d1, h), (sg * e, d0, h), (sg * (ei if ei else .0), d0, h if ei else h), (sg * ei, d1, h)], (0, 0, -1), row("plank", L, 4.0))
        side(k, f, sg * 6.34, d0, d1, y + 1.4, y + 2.02, row("wood", d1 - d0, .7), sg > 0); side(k, f, sg * 6.28, d0, d1, y, y + 2.02, row("wood", d1 - d0, 2.0), sg < 0)
        # the end that looks down to the road
        arm(k, f, sg, (0, y + 4.55), (6.75, y + 2.0), d1 + .35, .42, d1 - .3, .9, 1.0, skin=False, end_post=False); arm(k, f, sg, (6.2, y + 1.9), (10.35, y + .05), d1 + .30, .40, d1 - .3, .9, 1.1, skin=False, end_post=False)
        a, b = sorted((sg * 6.3, sg * 10.1)); P = [(sg * 6.3, d1, y), (sg * 10.1, d1, y), (sg * 6.3, d1, y + 1.7)]; k.face(f, P, (0, 1, 0), [row("wood", 3.8, 1)[i] for i in (0, 1, 3)])
    P = [(-6.5, d1, y + 2.0), (6.5, d1, y + 2.0), (0, d1, y + 4.5)]; k.face(f, P, (0, 1, 0), [row("wood", 13, 1)[0], row("wood", 13, 1)[1], (.6, row("wood", 13, 1)[3][1])]); front(k, f, -6.3, 6.3, d1, y, y + 1.99, row("scroll", 12.6, 2.0))
    if not first: post(k, f, 0, d1 + .2, y + 4.9, 1.5, .14)


def lantern(k, f):
    """white open tower with columns that stands behind the gate, gold top (seen between tower and right lion)"""
    box(k, f, -1.7, 1.7, -1.7, 1.7, -2.9, 1.4, "white", "flrk", 3); box(k, f, -1.85, 1.85, -1.85, 1.85, 1.4, 1.65, "wcarve", "flrktb"); box(k, f, -.95, .95, -.95, .95, 1.65, 4.0, "dark", "flrk")
    for a in (-1.4, -.47, .47, 1.4):
        for s in range(4):
            if a < 1.3: lathe(k, f.turned(s), a, 1.4, [(.16, 1.65), (.16, 4.0)], 4, "white", .785, wrap=.1)
    box(k, f, -1.8, 1.8, -1.8, 1.8, 4.0, 4.3, "band", "flrkb"); eave(k, f, -2.0, 2.0, -2.0, 2.0, 4.3, .24, (-1.2, 1.2, -1.2, 1.2), 5.2, finials=False); box(k, f, -1.2, 1.2, -1.2, 1.2, 5.1, 5.8, "white", "flrk"); eave(k, f, -1.4, 1.4, -1.4, 1.4, 5.8, .22, (-.6, .6, -.6, .6), 6.6, finials=False); spire(k, f, 6.5, .7, 4.6, n=6)

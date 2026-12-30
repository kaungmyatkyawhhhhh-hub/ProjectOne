"""sg30_yard.py: forecourt of the south gate: white floor on walls, broad steps down to the pavement, white walls with leaf battlements, gold gate leaves, street fence,
brick garden steps on the right, the two white shrines beside the stair. Nothing passes the free line in front (work/roads_free.json). Called by shwedagon30.py"""
import numpy as np
from holy_kit30 import *  # noqa: F403
FE = [-60, -45, -30, -24, -15, -9, -6, 0, 3, 6, 9, 12, 15, 18, 21, 24, 27, 30]; FD = [5.4, 9.1, 12.1, 12.7, 13.1, 13.9, 13.8, 14.2, 14.6, 13.3, 11.8, 9.9, 8.2, 6.9, 5.4, 3.0, 1.6, .3]     # first pavement, metres
PAVE = -2.217                                       # the pavement's top
free = lambda e: float(np.interp(e, FE, FD))
W0, W1, D0, D1 = -6.0, 4.8, 7.4, 12.35                 # the steps: left, right, top, foot


def build(k, f):
    k.to("YAR"); n = 15; h = -PAVE / n; t = (D1 - D0) / n
    for e0, e1, d0, d1 in ((-10.7, W0 - .5, -12, 9.5), (W0 - .5, W1 + .5, -5.6, D0), (W1 + .5, 10.7, -12, 9.5)): level(k, f, e0, e1, d0, d1, -.02, row("stone", e1 - e0, 3))
    side(k, f, -10.7, -12, 9.5, -3.2, -.02, row("white", 21.5, 3.2), False); side(k, f, 10.7, -12, 9.5, -3.2, -.02, row("white", 21.5, 3.2), True)
    for i in range(n):
        y = -h * (i + 1); d = D0 + t * i; front(k, f, W0, W1, d, y, -.02 if i == 0 else y + h, row("stone", W1 - W0, .5))
        if i < n - 1: level(k, f, W0, W1, d, d + t, y, row("stone", W1 - W0, .5))
    for a, b in zip(range(-7, 6), range(-6, 7)):         # pavement level from the last step to the street
        a, b = max(a, W0 - .5), min(b, W1 + .5); d = D1 - t
        k.face(f, [(a, d, PAVE), (b, d, PAVE), (b, free(b) - .3, PAVE), (a, free(a) - .3, PAVE)], (0, 0, 1), row("stone", 1, 1.4))
    for sg, e in ((-1, W0), (1, W1)):                   # sloping cheeks beside the steps, posts at both ends
        a, b = sorted((e, e + sg * .5)); T = [(a, D0, .55), (b, D0, .55), (b, D1, PAVE + .55), (a, D1, PAVE + .55)]; k.face(f, T, (0, .5, 1), row("white", 5, .5))
        for x, r in ((a, False), (b, True)): k.face(f, [(x, D1, PAVE), (x, D0, PAVE), (x, D0, .55), (x, D1, PAVE + .55)], (1 if r else -1, 0, 0), row("white", 5, 3))
        m = (a + b) / 2; k.face(f, [(m, D1 - .4, PAVE + .66), (m, D0 + .4, .50), (m, D0 + .4, 1.25), (m, D1 - .4, PAVE + 1.4)], (sg, 0, 0), cut("merlon", .75), True)
        stand(k, f, m, D0 - .1, PAVE, .62, .55, True); stand(k, f, m, D1 + .25, PAVE, .42, 1.05, False)
        x0, x1 = sorted((e + sg * .5, sg * 10.7)); front(k, f, x0, x1, 9.5, -3.2, .35, row("white", x1 - x0, 3.4)); front(k, f, x0, x1, 9.2, -.02, .35, row("white", x1 - x0, .5), True); level(k, f, x0, x1, 9.2, 9.5, .35, row("white", x1 - x0, .4)); box(k, f, x0, x1, 9.5, 9.6, -1.0, -.6, "wcarve", "ftb")
        front(k, f, x0, x1, 9.35, .33, 1.2, cut("merlon", (x1 - x0) / .87 / 8), cutout=True); stand(k, f, sg * 10.35, 9.3, -3.2, .5, .75, False); stand(k, f, (x0 + x1) / 2, 9.32, -3.2, .42, .75, False)
        side(k, f, sg * 10.6, -4.5, 8.8, -.02, .85, cut("merlon", 13.3 / .87 / 8), sg > 0, True)
        shrine(k, f.turned(0, sg * 8.1, -8.6))
    fence(k, f); garden(k, f)


def stand(k, f, e, d, y, w, top, bud):
    """white square post with a cap: a lotus bud on it, or a small stepped roof"""
    box(k, f, e - w, e + w, d - w, d + w, y, top, "white", "flrk", 2.5); v = w * 1.18; box(k, f, e - v, e + v, d - v, d + v, top, top + .18, "wcarve", "flrktb")
    if bud: lathe(k, f, e, d, [(w * .7, top + .18), (w * .8, top + .3), (w * .4, top + .42), (w * .62, top + .75), (w * .5, top + 1.0), (.05, top + 1.55), (0, top + 1.7)], 8, "white")
    else: lathe(k, f, e, d, [(w * 1.35, top + .18), (w * .75, top + .42), (w * .75, top + .52), (0, top + .95)], 4, "white", .785)


def gatepost(k, f, e, d): lathe(k, f, e, d, [(.36, PAVE), (.36, PAVE + .3), (.27, PAVE + .4), (.27, .55), (.4, .8), (.4, .95), (.2, 1.0), (.2, 1.4), (.32, 1.5), (0, 1.9)], 8, "cream")


def fence(k, f):
    """cream foot wall and iron fence along the pavement; the gate opening stays free; gold leaves stand open"""
    L, R = W0 - 1.0, W1 + .9
    for ee in ([-42, -36, -30, -24, -18, -12, L], [R, 9, 12, 15, 18, 21, 24]):
        for a, b in zip(ee, ee[1:]):
            da, db = free(a) - .45, free(b) - .45; g = Frame((0, 0, 0)); g.o = f.P(a, da, 0); v = f.P(b, db, 0) - g.o; n = np.linalg.norm(v); g.E = v / n; g.D = np.array([-g.E[2], 0, g.E[0]]); g.D = g.D if g.D @ f.D > 0 else -g.D; q = n / 3
            box(k, g, 0, q, -.3, 0, PAVE - 1.0, PAVE + .8, "cream", "fkt"); box(k, g, 0, q, -.36, .06, PAVE + .8, PAVE + .95, "stone", "fktb"); front(k, g, 0, q, -.15, PAVE + .93, PAVE + 2.5, cut("fence", q / 6.2), cutout=True)
            if b == 24: side(k, g, q, -.3, 0, PAVE - 1, PAVE + .8, sw("cream"), True)
            if a == -42: side(k, g, 0, -.3, 0, PAVE - 1, PAVE + .8, sw("cream"), False)
            if a not in (L, R): box(k, g, -.22, .22, -.42, .12, PAVE - 1, PAVE + 2.7, "cream", "flrkt")
    for e, sg in ((L, 1), (R, -1)):
        d = free(e) - .5; gatepost(k, f, e, d); c = cut("gate"); a = [(e + sg * .3, d - .1), (e + sg * 1.1, d - 3.0)]; k.face(f, [(*a[0], PAVE + .08), (*a[1], PAVE + .08), (*a[1], PAVE + 3.1), (*a[0], PAVE + 3.1)], (sg, 0, 0), c, True)


def garden(k, f):
    """brick steps with a white strip, right of the forecourt"""
    for i in range(5):
        y0, y1 = PAVE - .6 + .42 * i, PAVE + .42 * (i + 1) - .1; ee = [11.2, 13.5, 16, 18.5, 21, 23.5]
        for j, (a, b) in enumerate(zip(ee, ee[1:])):
            if b == 23.5: q = free(b) - 1.6 - 1.15 * i; side(k, f, b, q - (1.2 if i < 4 else 3), q, y1 - .41, y1, row("brick", 1.2, .7), True)
            da, db = free(a) - 1.6 - 1.15 * i, free(b) - 1.6 - 1.15 * i; w = "white" if j == 2 else "brick"; k.face(f, [(a, da, y0), (b, db, y0), (b, db, y1), (a, da, y1)], (.4, 1, 0), row(w, 3, .7)); z = 1.2 if i < 4 else 3.0; k.face(f, [(a, da, y1), (b, db, y1), (b, db - z, y1), (a, da - z, y1)], (0, 0, 1), row(w, 3, 1.2))


def shrine(k, f):
    """white and gold pillar shrine with a small tower of tiers"""
    box(k, f, -1.35, 1.35, -1.35, 1.35, -.02, .9, "white", "flrkt", 3); box(k, f, -1.05, 1.05, -1.05, 1.05, .9, 5.2, "white", "flrk", 4)
    for y, w, n in ((.9, 1.2, "band"), (2.9, 1.16, "band"), (4.9, 1.2, "wcarve")): box(k, f, -w, w, -w, w, y, y + .3, n, "flrktb")
    for s in range(4): t = f.turned(s); front(k, t, -.5, .5, 1.09, 1.35, 2.75, cut("niche"), cutout=True); front(k, t, -.36, .36, 1.07, 1.35, 2.5, sw("dark")); front(k, t, -.7, .7, 1.10, 3.35, 4.75, cut("anti"), cutout=True)
    T = [(1.4, 5.2, .24, .9), (1.08, 6.4, .2, .7), (.82, 7.4, .17, .5)]
    for (w, h, th, nk), nx in zip(T, T[1:] + [(0, 8.1, 0, 0)]):
        eave(k, f, -w, w, -w, w, h, th, (-nk, nk, -nk, nk), h + th + .5 * (nx[1] - h - th), finials=False)
        for s in range(4): front(k, f.turned(s), -nk, nk, nk, h + th + .45 * (nx[1] - h - th), nx[1] + .02, row("wood", 2 * nk, 1))
    spire(k, f, 7.9, .45, 3.6, n=6)

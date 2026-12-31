"""jc31_mall.py: the shopping centre of Junction City: screen, glass front with stone fins, pale box with the name, canopy, columns, shop glass, back."""
import math
import numpy as np
from shapely.geometry import Polygon, LineString
import jc31_spec as S, mc31_kit as K
from jc31_spec import Wall, R, box, flat, coll, letters, P, G
from mc31_kit import g, quad
W1 = [(.01, .02), (.02, .02), (.02, .04), (.01, .04)]                     # a white spot of lit.png
ARC = lambda cu, cv, r, a0, a1, n: [(cu + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cv + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


def strip(k, pts, h0, h1, uvs, n_out=1, sh=1.):
    """an upright band along a line of points (own frame), left of the walk = outside when n_out = 1"""
    pts = [p for i, p in enumerate(pts) if i == 0 or math.dist(p, pts[i - 1]) > .02]
    for i in range(len(pts) - 1): a, b = np.array(pts[i]), np.array(pts[i + 1]); d = b - a; d = d / np.hypot(*d); w = Wall(pts[i], pts[i + 1], (d[1] * n_out, -d[0] * n_out)); w.face(k, 0, w.L, h0, h1, 0, uvq=uvs(i), sh=sh)


def screen():
    """the big curved screen: from the west side round the corner, own painting on it"""
    line = [(1.2, 16.)] + ARC(15.2, 13., 14., 180, 270, 12) + [(42.8, -1.)]; s = np.r_[0, np.cumsum([math.dist(a, b) for a, b in zip(line, line[1:])])]; s = s / s[-1]
    strip("LED", line, 34.2, 71.4, lambda i: [(s[i], .003), (s[i + 1], .003), (s[i + 1], .997), (s[i], .997)])
    fr = [(.8, 16.8)] + ARC(15.2, 13., 14.6, 180, 270, 12) + [(43.6, -1.6)]; row = lambda i: [(i / 9, .6), (i / 9 + .1, .6), (i / 9 + .1, .66), (i / 9, .66)]
    for a, b in ((71.4, 72.85), (32.4, 34.2)): strip("POD", fr, a, b, row, sh=1.2)
    w = Wall((42.6, -1.62), (44., -1.62), (0, -1)); w.face("POD", 0, 1.4, 32.4, 72.85, .07, "blk", 1.2); w = Wall((44., -1.6), (44., 2.), (1, 0)); w.face("POD", 0, w.L, 32.4, 72.85, 0, "blk", 1.); w = Wall((.8, 16.6), (2.8, 16.6), (0, 1)); w.face("POD", 0, w.L, 32.4, 72.85, 0, "blk", 1.)
    flat("POD", fr + [(43.6, 12), (2.8, 16.8)], 72.85, sh=.6); flat("POD", [(2.8, .8), (20, .8), (20, 18), (2.8, 18)], 73.2, False, "blk", .8)
    for i in range(7): box("POD", 17 + i * 3.4, 17.16 + i * 3.4, -1.2, -1.04, 72.85, 75.4, "blk", "nsew")                                   # the little railing over it
    K.beam("POD", (*P(17, -1.1)[:1], G + 75.4, P(17, -1.1)[1]), (P(43, -1.1)[0], G + 75.4, P(43, -1.1)[1]), .18, .18, "blk", 1., False)


def blinds(w, L, h0, h1):
    """the blinds glow at night; a few bays stay dark"""
    x = 0.
    while x < L - 1:
        m = min(L, x + 24.3)
        if int(x / 24.3) % 6 != 4: o = int(R.integers(8)) / 8; w.face("LIT", x + .2, m - .2, h0, h1, .1, uvq=[(o, .115), (o + (m - x) / 48, .115), (o + (m - x) / 48, .245), (o, .245)])
        x = m


def front():
    """glass with white blinds behind stone fins, an open gap with slanted louvres, dark band, pale parapet, pool deck"""
    a, b = 44., 166.; w = Wall((a, 1.5), (b, 1.5), (0, -1)); L = w.L
    w.glass("GLP", 0, L, 33, 65, (1,), per=4); w.bar("POD", 0, L, 64.6, 66, 0, 1.1, "blk", 1.1, False); w.bar("POD", 0, L, 32.4, 34, 0, 1.4, "blk", 1.1, False)
    blinds(w, L, 34, 64.4); x = 48.3 - a; j = 1
    while x < L:
        if x > 1: (w.pier("POD", x - .7, x + .7, 34, 79.6, -.3, 2.2, "cre", 1.02) if j % 2 == 0 else w.pier("POD", x - .36, x + .36, 34, 67., -.1, 1.4, "cre", 1.02, True))
        for q in (4.05, 8.1):
            if 0 < x + q < L: w.pier("POD", x + q - .09, x + q + .09, 34, 64.6, 0, .35, "cre", .8)
        x += 12.15; j += 1
    k = Wall((a, 13), (b, 13), (0, -1)); k.glass("GLP", 0, k.L, 66, 80, (2,), per=4); flat("POD", [(a, 1.5), (b, 1.5), (b, 13), (a, 13)], 66, sh=.7); flat("POD", [(a, 3), (b, 3), (b, 13), (a, 13)], 80, False, "blk", .6)
    for i in range(16):                                                                          # slanted white slats in the gap
        u = a + 3 + i * 7.7; p, q = P(u, 2.4), P(u + 5.2, 10.5); K.beam("POD", (p[0], G + 71, p[1]), (q[0], G + 79, q[1]), .9, .35, "whi", 1., False)
    w.bar("POD", 0, L, 79.4, 81.2, -1.5, 2.2, "blk", 1.2, False); d = Wall((34, 4), (b, 4), (0, -1)); d.glass("GLP", 0, d.L, 81.2, 88, (2,), per=4)
    c = Wall((37, -1.4), (b, -1.4), (0, -1)); c.bar("POD", 0, c.L, 87.4, 97.4, -1.2, 0, "whi", 1.); c.flat("POD", 0, c.L, -5.4, -1.2, 87.4, False, "whi", .5); i = Wall((37, -.2), (b, -.2), (0, 1)); i.face("POD", 0, i.L, 94, 97.4, 0, "whi", .8)
    flat("POD", [(37, -.2), (b, -.2), (b, 195), (67, 195), (67, 171), (37, 171)], 94, row="gra", sh=.85); e = Wall((67, 195), (b, 195), (0, 1)); e.face("POD", 0, e.L, 40, 97.4, 0, "whi", .95); e = Wall((67, 194), (b, 194), (0, -1)); e.face("POD", 0, e.L, 94, 97.4, 0, "whi", .8)
    # the hotel's pool
    f = [(112, 10), (163, 10), (163, 46), (112, 46)]; box("POD", 110.6, 164.4, 8.6, 47.4, 94, 95, "gra", "tnsew", 1.1); K.flat("WAT", [P(*q) for q in f], G + 95.06)
    for i in range(7): u = 76 + i * 5; box("POD", u, u + 2, 20, 26, 94, 95.2, "whi", "tnsew")
    box("POD", 100, 160, 60, 100, 94, 104, "whi", "tnsew", .95); box("POD", 104, 158, 112, 150, 94, 101, "rib", "tnsew", .9); K.beam("POD", (*P(37, -.8)[:1], G + 99, P(37, -.8)[1]), (P(b, -.8)[0], G + 99, P(b, -.8)[1]), .15, .15, "blk", 1.2, False)


def pale_box():
    """the big box without windows: name, sign panels, a row of fins and glass under it"""
    a, b, v, T, B = 166., 357., -5., 115.9, 53.; w = Wall((a, v), (b, v), (0, -1)); L = w.L
    for s0, s1 in ((0, 95.5), (95.5, L)): w.face("POD", s0, s1, B, B + 31, 0, "whi", 1., s0); w.face("POD", s0, s1, B + 31, T, 0, "whi", 1.02, s0 + 7)
    w.flat("POD", 0, L, -6.6, 0, B, False, "whi", .55)
    for u, n, h0, v1 in ((a, (-1, 0), 80, 195), (b, (1, 0), 30, 195)): e = Wall((u, v), (u, v1), n); e.face("POD", 0, e.L, h0, 97, 0, "whi", .97); e.face("POD", 0, 122, 97, T, 0, "whi", .97)
    e = Wall((b, v), (b, 1.6), (1, 0)); s = Wall((a, 117), (b, 117), (0, 1)); s.face("POD", 0, s.L, 94, T, 0, "whi", .95)
    e = Wall((a, v), (a, 1.6), (-1, 0)); e.face("POD", 0, e.L, B, 80, 0, "whi", .9)
    ro = [(a, v), (b, v), (b, 117), (a, 117)]; flat("POD", ro, T - 6, sh=.85)
    for q, z, n in (((a, v), (b, v), (0, 1)), ((a, 117), (b, 117), (0, -1)), ((a, v), (a, 117), (1, 0)), ((b, v), (b, 117), (-1, 0))): i = Wall(q, z, n); i.face("POD", 0, i.L, T - 6, T, -0.9, "pla", .85)
    for q, z, n in (((a, v), (b, v), (0, -1)), ((a, 117), (b, 117), (0, 1)), ((a, v), (a, 117), (-1, 0)), ((b, v), (b, 117), (1, 0))): i = Wall(q, z, n); i.flat("POD", 0, i.L, -.9, 0, T, True, "whi", 1.)
    box("POD", a + 90, b - 4, 10, 112, T - 6, T + 3, "pla", "tnsew", .95); flat("POD", [(a, 117), (b, 117), (b, 195), (a, 195)], 94, sh=.8); s = Wall((a, 195), (b, 195), (0, 1)); s.face("POD", 0, s.L, 40, 97.4, 0, "whi", .95); s = Wall((a, 194), (b, 194), (0, -1)); s.face("POD", 0, s.L, 94, 97.4, 0, "whi", .8)
    for i in range(9): u = a + 12 + i * 20; box("POD", u, u + 13, 128, 146, 94, 102, "rib", "tnsew", .95); K.flat("BLK", [P(*q) for q in ((u + 2, 131), (u + 11, 131), (u + 11, 143), (u + 2, 143))], G + 102.07)      # cooling machines
    for i in range(3): box("POD", a + 10 + i * 58, a + 56 + i * 58, 160, 184, 94, 103, "whi", "tnsew", .9)
    letters("JUNCTION CITY", w, 49, 88.4, 5., .8, "seguisb.ttf")
    # sign panels: two wide columns, three narrow ones; empty but for our bank
    n = 0
    for u0, pw, ph, c, r in ((28, 20.4, 11.4, 2, 2), (71.4, 11.6, 7.4, 3, 3)):
        for i in range(c):
            for j in range(r):
                x, y = u0 + i * (pw + 1.2), 61 + j * (ph + (1.0 if r == 3 else 1.6)); w.pier("POD", x, x + pw, y, y + ph, 0, .8, "blk", 1.1, True); n += 1
                if (r, i, j) == (2, 0, 0): w.face("SIG", x + .4, x + pw - .4, y + .4, y + ph - .4, .88, uvq=[(0, 0)] * 4); letters("CB BANK", w, x + pw / 2, y + 3.8, 3.4, .28, "seguisb.ttf", d=.9)
                else: w.face("LET", x + .4, x + pw - .4, y + .4, y + ph - .4, .88, uvq=W1)
    d = Wall((a, -3.2), (b, -3.2), (0, -1)); d.glass("GLP", 0, d.L, 33, B, (1,), per=4); d.pier("POD", -.6, 0, 32.4, B, -4.7, .1, "gra"); d.pier("POD", d.L, d.L + .6, 32.4, B, -4.7, .1, "gra"); blinds(d, d.L, 34, B - .4); d.bar("POD", 0, d.L, 32.4, 34, 0, 1.4, "blk", 1.1, False)
    for i in range(17): x = 5.2 + i * 11.6; d.pier("POD", x - .42, x + .42, 34, B, 0, 1.4, "cre", 1.02)
    for i in range(16): x = 10.8 + i * 11.6; d.pier("POD", x - .2, x + .2, 34, B, 0, .3, "cre", .8)
    # the recess between box and office tower
    c = Wall((b, 13), (398.3, 13), (0, -1)); c.glass("GLT", 0, c.L, 30, 92, (1, 3)); c.bar("POD", 0, c.L, 92, 97, 0, .8, "whi")
    for h in (46, 59, 72, 85): c.bar("POD", 0, c.L, h - .4, h + .4, 0, .5, "whi", .95, False)
    flat("POD", [(b, 13), (398.3, 13), (398.3, 195), (b, 195)], 94, sh=.8); s = Wall((b, 195), (398.3, 195), (0, 1)); s.face("POD", 0, s.L, 40, 97, 0, "whi", .92)


def build():
    screen(); front(); pale_box(); coll(16, 398, 15, 195, -2, 94); coll(166, 357, -5, 117, 53, 116); coll(44, 166, -1, 16, 33, 97)

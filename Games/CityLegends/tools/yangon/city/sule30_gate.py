"""sule30_gate.py: one gate hall: portal with red board and fan grille, plastered front, stepped green roofs with carved gables, the tower"""
import math
from sule30_kit import Frame, g, m, c, px, lathe

RT = 117.6                                          # the tower's middle


def eave(f, u, r0, r1, y, th, ui, ri0, ri1, yi, horn=1.0, flames=True, faces="fkrl"):
    """a hipped sheet roof: carved lace round the edge, dark underside, green slopes, flames and corner flames. (u, r0..r1) edge, (ui, ri0..ri1) top"""
    E = [(-u, r1), (u, r1), (u, r0), (-u, r0)]; I = [(-ui, ri1), (ui, ri1), (ui, ri0), (-ui, ri0)]; N = [(0, 1), (1, 0), (0, -1), (-1, 0)]
    for i, k in enumerate("frkl"):
        a, b, p, q = E[i], E[(i + 1) % 4], I[(i + 1) % 4], I[i]; L = math.hypot(b[0] - a[0], b[1] - a[1]); n = N[i]
        f.quad("GTR", [(*a, y + th), (*b, y + th), (*p, yi), (*q, yi)], (*n, 1.2), g("roof", 0, min(1, L / 22)))
        if k not in faces: continue
        cut = max(1, round(L / (th * 7.5))); hf = min(1.5, th * 1.15); X = lambda q: (a[0] + (b[0] - a[0]) * q, a[1] + (b[1] - a[1]) * q); In = lambda p: (p[0] - n[0] * .06, p[1] - n[1] * .06)
        for j in range(cut):                         # one length of lace and of flames after the other
            A, B = X(j / cut), X((j + 1) / cut); f.quad("GTG", [(*A, y), (*B, y), (*B, y + th), (*A, y + th)], (*n, 0), g("lace", 0, min(1, L / cut / (th * 7.5))))
            if flames: f.quad("CUT", [(*In(A), y + th - .1), (*In(B), y + th - .1), (*In(B), y + th + hf), (*In(A), y + th + hf)], (*n, 0), c("flame"))
    f.level("GTF", -u, u, r0, r1, y, m("dred"), False)
    if horn:
        for su in (1, -1):
            for r in (r0, r1):
                sr = 1 if r == r1 else -1; h = 3.0 * horn; w = 1.9 * horn; a = (su * u, r); b = (su * (u - w), r - sr * w * .9)
                P = [(a[0] + su * .12, a[1] + sr * .12, y + th * .6), (b[0], a[1] + sr * .12, y + th * .6), (b[0], a[1] + sr * .12, y + th + h), (a[0] + su * .12, a[1] + sr * .12, y + th + h)]
                f.quad("CUT", P, (0, sr, 0), [c("horn")[i] for i in (0, 1, 2, 3)][:: 1])
                P = [(a[0] + su * .12, a[1] + sr * .12, y + th * .6), (a[0] + su * .12, b[1], y + th * .6), (a[0] + su * .12, b[1], y + th + h), (a[0] + su * .12, a[1] + sr * .12, y + th + h)]
                f.quad("CUT", P, (su, 0, 0), c("horn"))


def gable(f, u, r, y, h, th, back, dark="dred", lean=True, panel=None):
    """a carved gable that looks along +r: foot half width u at height y, h high, arms th thick, green roof running back by `back`"""
    f.quad("GTF", [(-u, r - .5, y), (u, r - .5, y), (0, r - .5, y + h)], (0, 1, 0), m(dark))
    if panel: f.box("GTG", -u * .2, u * .2, r - .5, r - .3, y + h * .08, y + h * .58, g(panel), "frlt")
    for sg in (1, -1):
        a, b = (sg * (u + .25 * th), y - .55 * th), (0, y + h - .35 * th); q = g("arm", 0, min(1, math.hypot(u, h) / (th * 6)))
        A = [(*((a[0], r)), a[1]), (b[0], r, b[1]), (b[0], r, b[1] + th * 1.25), (a[0], r, a[1] + th)]
        f.quad("GTG", A, (0, 1, 0), q)
        f.quad("GTG", [A[3], A[2], (0, r - .5, A[2][2]), (a[0], r - .5, A[3][2])], (sg, 0, 1), g("plain", 0, 1, 0, .3))
        f.quad("GTG", [A[0], A[1], (0, r - .5, A[1][2]), (a[0], r - .5, A[0][2])], (-sg, 0, -1), g("plain", 0, 1, .3, .6))
        f.quad("GTG", [A[0], A[3], (a[0], r - .5, A[3][2]), (a[0], r - .5, A[0][2])], (sg, 0, 0), g("plain", 0, .2))
        f.quad("GTR", [(a[0], r - .5, A[3][2] - .12), (0, r - .5, A[2][2] - .12), (0, r - back, A[2][2] - .12), (a[0], r - back, A[3][2] - .12)], (sg, 0, 1), g("roof", 0, min(1, back / 20)))
        if lean:
            hf = th * 1.0; n = min(1, math.hypot(u, h) / (hf * 3.6))
            f.quad("CUT", [(a[0], r - .25, A[3][2] - .1), (0, r - .25, A[2][2] - .1), (0, r - .25, A[2][2] + hf), (a[0], r - .25, A[3][2] + hf)], (0, 1, 0), c("lean", 0, n))
        w = th * 1.5; f.quad("CUT", [(a[0] + sg * .1, r + .08, a[1] + .1), (a[0] - sg * w, r + .08, a[1] + .1), (a[0] - sg * w, r + .08, a[1] + th * 2.3), (a[0] + sg * .1, r + .08, a[1] + th * 2.3)], (0, 1, 0), c("horn"))
    f.quad("CUT", [(-th * .55, r + .1, y + h), (th * .55, r + .1, y + h), (th * .55, r + .1, y + h + th * 2.4), (-th * .55, r + .1, y + h + th * 2.4)], (0, 1, 0), c("horn"))


def turned(f, i, mid):
    """the same place seen from side i of the tower, its middle at r = mid; r there counts from the middle"""
    a = Frame(0); a.o = f.P(0, mid, 0); R, U = f.R, f.U
    a.R, a.U = [(R, U), (U, -R), (-R, -U), (-U, R)][i]; return a


TIERS = [(5.6, 23.5, 26.6, 8.2, 1.2, 4.6, 29.9), (4.2, 29.7, 32.5, 5.9, 1.05, 3.5, 35.2), (3.2, 35.0, 38.0, 4.6, .95, 2.7, 40.4), (2.5, 40.2, 43.1, 3.7, .85, 2.0, 45.3), (1.6, 45.1, 48.6, 2.4, .6, 1.0, 50.3)]   # heights measured in photo sul072


def tower(f):
    sides = [turned(f, i, RT) for i in range(4)]; t0 = sides[0]
    for k, (n, y0, y1, e, th, i, yi) in enumerate(TIERS):       # neck half, from, to; eave half; band; top half, top height
        for s in sides: s.front("GTG", -n, n, n, y0, y1 + .1, g("neck", 0, 1, 0, 1))
        eave(t0, e, -e, e, y1, th, i, -i, i, yi, .95 - .13 * k)
        if k < 4:
            for s in sides: gable(s, e * .52, e + .35, y1 + th * .8, e * .5, th * .95, e * .55, lean=k < 3)
    y = 50.1; q = g("plain")
    lathe("GTG", t0, 0, 0, y, [(1.2, 0), (1.9, .6), (1.2, .9), (1.0, 2.6), (1.3, 2.9), (.85, 3.6), (.7, 6.2), (1.05, 6.7), (.5, 7.6), (.3, 13)], 8, q, rot=math.pi / 8)
    lathe("GTF", t0, 0, 0, y + 12.6, [(1.25, 0), (.95, 1.0), (1.0, 1.1), (.65, 2.2), (.68, 2.3), (.3, 3.6), (.06, 4.8)], 8, m("rust"))
    lathe("GTG", t0, 0, 0, y + 17.2, [(.07, 0), (.05, 5.4), (0, 5.9)], 3, q)
    f.quad("GTG", [(0, RT, y + 20.6), (1.0, RT, y + 20.9), (1.0, RT, y + 21.5), (0, RT, y + 21.7)], (0, 1, 0), q); f.quad("GTG", [(0, RT, y + 20.6), (1.0, RT, y + 20.9), (1.0, RT, y + 21.5), (0, RT, y + 21.7)], (0, -1, 0), q)


def hall(f):
    n = 16; r0, r1, y1 = 128.4, 108.0, 9.4                     # steps from the pavement up to the yard
    for i in range(n):
        a = r0 - (r0 - r1) * i / n; b = r0 - (r0 - r1) * (i + 1) / n; z0, z1 = y1 * i / n, y1 * (i + 1) / n
        f.front("GTF", -7.9, 7.9, a, z0, z1, m("stone", 0, 1, .5, .8)); f.level("GTF", -7.9, 7.9, b, a, z1, m("marble", 0, 1, .2, .6))
    for sg in (1, -1): f.quad("GTF", [(sg * 7.9, 126, 0), (sg * 7.9, 107.6, 0), (sg * 7.9, 107.6, 15), (sg * 7.9, 126, 15)], (-sg, 0, 0), m("hall"))
    f.level("GTF", -7.9, 7.9, 107.6, 126, 15, m("hall", 0, 1, .3, .7), False)
    # the front wall over the hall and the white plaster beside it
    f.front("GTF", -8, 8, 126, 11, 17.2, m("cream", 0, 1, 0, .8))
    f.box("GTG", -7.6, 7.6, 128.9, 129.25, 17.05, 18.5, g("red"), "ftblr", g("plain"))
    for sg in (1, -1):
        X = lambda a, b: tuple(sorted((sg * a, sg * b)))
        f.front("GTF", *X(8, 18.9), 126, 9.2, 17.2, m("cream")); f.front("GTF", *X(8, 18.9), 126, 0, 5, m("black")); f.front("GTG", *X(8, 18.9), 126, 5, 9.2, g("scroll", 0, 1, 0, .5))
        f.box("GTG", *X(8.6, 16.6), 126.02, 126.35, 9.2, 10.0, g("lace", 0, .6, 0, .68), "ftb", g("plain")); f.box("GTG", *X(10.6, 15.2), 126.02, 126.4, 10.7, 15.3, g("rose"), "ftrl", g("plain"))
        f.box("GTG", *X(16.8, 18.6), 126.02, 127.5, 2.4, 14.9, g("pillar"), "frl"); f.box("GTG", *X(16.5, 18.9), 126.02, 127.9, 14.9, 16.6, g("rose", 0, 1, 0, .4), "frlb", g("plain"))
        f.side("GTF", sg * 18.95, 107.6, 126, 0, 17.2, m("cream"), sg > 0)
        f.front("GTF", *X(7.9, 18.95), 107.6, 9.2, 17.2, m("yel"), True)
        # portal: green and gold pillars, carved jambs
        f.box("GTG", *X(7.6, 9.0), 129.4, 130.7, 3.3, 8.5, g("pillar", 0, .5), "frlk"); f.box("GTF", *X(7.7, 8.9), 129.5, 130.6, 0, 3.3, m("green"), "frlk")
        f.box("GTG", *X(6.0, 7.5), 129.7, 130.2, 0, 8.4, g("scroll", 0, .5), "frlk", g("plain"))
        # low yellow wall, steel fence, the big carved scroll at its end
        f.box("GTF", *X(9.1, 23.3), 129.2, 129.9, 0, 2.7, m("yel", 0, 1, 0, .55), "fkt", m("yel", 0, 1, 0, .2))
        for a, b in ((9.2, 16.2), (16.2, 23.2)): f.quad("CUT", [(sg * a, 129.55, 2.7), (sg * b, 129.55, 2.7), (sg * b, 129.55, 8.1), (sg * a, 129.55, 8.1)], (0, 1, 0), c("fence", 0, .85))
        f.quad("CUT", [(sg * 23.3, 129.75, 2.7), (sg * 17.8, 129.75, 2.7), (sg * 17.8, 129.75, 9.3), (sg * 23.3, 129.75, 9.3)], (0, 1, 0), c("wing"))
    f.front("GTF", -7.9, 7.9, 107.6, 15, 17.2, m("yel"), True)
    f.box("GTG", -7.5, 7.5, 129.8, 130.3, 6.7, 8.45, g("scal"), "fk")
    f.box("GTF", -9.2, 9.2, 129.7, 130.75, 8.45, 11.1, m("board"), "ftrlb", m("maroon")); f.front("GTF", -9.2, 9.2, 129.7, 8.45, 11.1, m("maroon"), True)
    for a, b in ((8.35, 8.8), (10.75, 11.25)): f.box("GTG", -9.4, 9.4, 130.6, 131.0, a, b, g("bead"), "ftb", g("plain"))
    for a in (-9.4, 9.05): f.box("GTG", a, a + .35, 130.6, 130.95, 8.8, 10.75, g("plain"), "frl")
    f.front("CUT", -9.3, 9.3, 130.5, 11.15, 12.7, c("flame"))
    for u, w, h in ((0, 2.6, 2.2), (-5.4, 2.0, 1.7), (5.4, 2.0, 1.7)): f.quad("GTG", [(u - w, 130.7, 11.2), (u + w, 130.7, 11.2), (u, 130.7, 11.2 + h)], (0, 1, 0), [g("scroll")[0], g("scroll")[1], (.375, g("scroll")[2][1])])
    f.front("CUT", -5.8, 5.8, 130.1, 11.2, 17.0, c("fan"))
    A = [(7.1 * math.cos(math.pi * i / 10), 11.05 + 5.4 * math.sin(math.pi * i / 10)) for i in range(11)]      # the dark arch behind the fan, with a gold rim
    for (a, b), (p, q) in zip(A, A[1:]):
        f.quad("GTF", [(0, 126.06, 11.05), (a, 126.06, b), (p, 126.06, q)], (0, 1, 0), m("black"))
        f.quad("GTG", [(a, 126.2, b), (p, 126.2, q), (p * 1.08, 126.2, 11.05 + (q - 11.05) * 1.08), (a * 1.08, 126.2, 11.05 + (b - 11.05) * 1.08)], (0, 1, 0), g("plain", 0, .3, 0, .3))


def gate(deg):
    f = Frame(deg); hall(f); mid = RT
    eave(f, 19.6, 108.2, 128.8, 17.2, 1.2, 11.5, 112, 123.5, 21.2, 1.1)
    gable(f, 9.8, 130.6, 18.6, 7.2, 1.75, 9, panel="scroll")
    for a in (1, -1): f.front("GTG", *sorted((a * 7.4, a * 11.2)), 123.4, 19.0, 21.1, g("neck", 0, 1, .1, .9))
    f.front("GTG", -11.2, 11.2, 112.1, 19.0, 21.1, g("neck", 0, 1, .1, .9), True)
    for a in (1, -1): f.side("GTG", a * 11.3, 112.1, 123.4, 19.0, 21.1, g("neck", 0, 1, .1, .9), a > 0)
    eave(f, 13.7, 110.2, 125.4, 21.0, 1.1, 5.6, RT - 5.6, RT + 5.6, 25.2, 1.0)
    gable(f, 5.2, 127.4, 24.2, 5.6, 1.45, 6, panel="scroll")
    for i in (1, 3): gable(turned(f, i, RT), 5.0, 14.4, 22.2, 4.6, 1.25, 7)
    for i in (1, 3): gable(turned(f, i, RT), 6.4, 20.2, 18.4, 4.0, 1.35, 9)
    gable(turned(f, 2, RT), 7.4, 10.0, 18.4, 5.4, 1.5, 6)
    tower(f)

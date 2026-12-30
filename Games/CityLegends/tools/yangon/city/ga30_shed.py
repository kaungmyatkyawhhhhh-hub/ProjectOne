"""ga30_shed.py (31 Dec 2026): the open steel shed of Green Auto: posts, arched trusses, ribbed roof with clear strips, green net, brick back wall, lamps."""
from ga30_kit import *

EAVE, RIDGE, MID = 9.6, 13.0, WID / 2
DS = [1.6, 11.2, 20.8, 30.4, 40.0, 49.6]                    # the trusses, studs back from the front
STRIPS = [(5.2, 7.2), (23.6, 25.6), (42.0, 44.0)]             # clear sheets that let the light in
GREY, DK = (196, 200, 204), (150, 154, 160)
top = lambda a: EAVE + (RIDGE - EAVE) * (1 - abs(a - MID) / MID)
low = lambda a: EAVE - .55 + 2.0 * (1 - ((a - MID) / MID) ** 2)   # the arched lower bar


def shed_steel(k):
    for i, d in enumerate(DS):
        n = 14; A = [WID * j / n for j in range(n + 1)]
        for j in range(0, n):
            if j % 7 == 0: k.bar(shed(A[j], top(A[j]) - .15, d), shed(A[j + 7], top(A[j + 7]) - .15, d), .3, .3, col=GREY)
            k.bar(shed(A[j], low(A[j]), d), shed(A[j + 1], low(A[j + 1]), d), .22, .22, col=GREY)
            up = j % 2 == 0; k.bar(shed(A[j], low(A[j]) if up else top(A[j]) - .2, d), shed(A[j + 1], top(A[j + 1]) - .2 if up else low(A[j + 1]), d), .13, .13, col=DK)
        for a in ((.45, WID - .45) if i else (.45, 3.9 * P, 7.8 * P, WID - .3)):
            w = .42 if i else .36
            if i == 0 and a > WID - 1: w = .8                    # the strong blue-grey post by the gate
            k.bar(shed(a, -3, d), shed(a, low(a) if i else 8.8, d), w, w, col=GREY if i or a < WID - 1 else (172, 186, 202))
        if i in (2, 4):
            for a in (3.9 * P, 7.8 * P): k.bar(shed(a, -3, d), shed(a, low(a), d), .34, .34, col=GREY)
    for a in (1, 5.4, 9.8, 14.2, WID - 14.2, WID - 9.8, WID - 5.4, WID - 1): k.bar(shed(a, top(a) + .1, 1.4), shed(a, top(a) + .1, DEPTH), .16, .24, col=DK)
    for a in (.45, WID - .45):                                       # the lattice beam along both sides, under the roof's edge
        for y in (EAVE - .1, EAVE - 1.25): k.bar(shed(a, y, 1.6), shed(a, y, DEPTH), .2, .2, col=GREY)
        for j in range(24): k.bar(shed(a, EAVE - 1.25, 2.6 + j * 2), shed(a, EAVE - .1, 2.6 + j * 2), .12, .12, col=GREY)
    for d in (15.5, 26, 36.5): fan(k, d)


def fan(k, d):
    """a wall fan on the right side (photo 2)"""
    c = shed(WID - 1.7, 7.3, d); k.bar(shed(WID - .6, 7.6, d), c, .16, .16, col=(70, 72, 75)); n = 10; R = .8
    P0 = [(c[0] - .12 + .1 * math.sin(6.283 * j / n), c[1] + R * math.cos(6.283 * j / n), c[2] + R * math.sin(6.283 * j / n)) for j in range(n)]
    f, b = (c[0] - .34, c[1], c[2]), (c[0] + .22, c[1], c[2])
    for j in range(n):
        p, q = P0[j], P0[(j + 1) % n]
        for t in ((p, q, f), (q, p, b)): k.m.tri(*[W(x) for x in t], uv('steel', .2, .2), uv('steel', .5, .2), uv('steel', .3, .7), (92, 95, 100))


def roof(k, c, g):
    e = .9; cuts = [0.9]
    for a, b in STRIPS: cuts += [a, b]
    cuts.append(DEPTH + 1)
    sides = ((-e, MID), (MID, WID + e))
    y = lambda a: EAVE + .32 + (RIDGE - EAVE) * (1 - abs(a - MID) / MID)
    for i in range(len(cuts) - 1):
        d0, d1 = cuts[i], cuts[i + 1]; clear = i % 2 == 1
        for a0, a1 in sides:
            q = [shed(a0, y(a0), d0), shed(a1, y(a1), d0), shed(a1, y(a1), d1), shed(a0, y(a0), d1)]
            t = [(d0 / 8, a0 / 8), (d0 / 8, a1 / 8), (d1 / 8, a1 / 8), (d1 / 8, a0 / 8)]
            if clear: c.raw(*q, t); c.raw(*[(p[0], p[1] - .06, p[2]) for p in q[::-1]], t[::-1])
            else:
                k.raw(*q, t, (214, 222, 218)); lo = [(p[0], p[1] - .08, p[2]) for p in q]
                k.raw(*lo[::-1], t[::-1], (226, 236, 230))
                for m, n in ((0, 1), (2, 3)): k.raw(lo[m], lo[n], q[n], q[m], [t[m], t[n], t[n], t[m]], (150, 156, 154))
                for m, n in ((1, 2), (3, 0)):
                    if (m == 1) == (a0 != -e): k.raw(lo[m], lo[n], q[n], q[m], [t[m], t[n], t[n], t[m]], (150, 156, 154))
    for a in (-e - .3, WID + e + .3): g.bar(shed(a, y(a) - .3, .9), shed(a, y(a) - .3, DEPTH + 1), .5, .45, col=(150, 160, 158), caps=True)      # gutters


def net(k, b):
    a = WID - .1; N = 5; step = (DEPTH - 2) / N
    for j in range(1, N):                                             # right side (its first bay is open: pickets and trees show, photo 2): net from the ground to the lattice beam, a little slack
        d0, d1 = 2 + j * step, 2 + (j + 1) * step; m = (d0 + d1) / 2; s = .25
        for x0, e0, x1, e1 in ((0, d0, s, m), (s, m, 0, d1)):
            p, q = shed(a - x0, .1, e0), shed(a - x1, .1, e1); r, t = shed(a - x1, EAVE - .3, e1), shed(a - x0, EAVE - .3, e0); k.raw(q, p, t, r, [(e1 / 8, 1.2), (e0 / 8, 1.2), (e0 / 8, 0), (e1 / 8, 0)])
            o = [(z[0] + .06, z[1], z[2]) for z in (p, q, r, t)]; k.raw(*o, [(e0 / 8, 1.2), (e1 / 8, 1.2), (e1 / 8, 0), (e0 / 8, 0)])
    d = DEPTH - .1; n = 6                                                # the back: brick wall below, net above it up into the gable
    for j in range(n):
        a0, a1 = WID * j / n, WID * (j + 1) / n; f = lambda a, y, e=0: shed(a, y, d - e); z = [f(a0, 5.7), f(a1, 5.7), f(a1, top(a1) - .1), f(a0, top(a0) - .1)]; t = [(a0 / 8, 1), (a1 / 8, 1), (a1 / 8, 1 - (top(a1) - 5.7) / 8), (a0 / 8, 1 - (top(a0) - 5.7) / 8)]
        k.raw(*z, t); k.raw(*[(p[0], p[1], p[2] - .06) for p in (z[1], z[0], z[3], z[2])], [t[1], t[0], t[3], t[2]])
        g = lambda a, y, e: shed(a, y, DEPTH + e); b.quad(g(a0, -3, .3), g(a1, -3, .3), g(a1, 5.6, .3), g(a0, 5.6, .3), 'brick', (0, 0, .98, 1)); b.quad(g(a1, -3, 1.1), g(a0, -3, 1.1), g(a0, 5.6, 1.1), g(a1, 5.6, 1.1), 'brick', (0, 0, .98, 1))
    b.box((-.3, 5.6, .1), (WID + .3, 5.95, 1.3), 'coping', f=lambda x, y, e: shed(x, y, DEPTH + 1.4 - e))
    for x in (0, WID): b.box((x - .02, -3, .3), (x + .02, 5.6, 1.1), 'brick', skip='tbkf', f=lambda q, y, e: shed(q, y, DEPTH + 1.4 - e))
    c = WID + .75                                                       # white pickets outside the net, and the net fence behind the van
    for j in range(60): p = shed(c, 0, 3 + j * .78); b.raw((p[0], -1, p[2] + .17), (p[0], -1, p[2] - .17), (p[0], 5.0, p[2] - .17), (p[0], 5.0, p[2] + .17), [uv('white', .1, 1), uv('white', .2, 1), uv('white', .2, 0), uv('white', .1, 0)], (226, 232, 228))
    for y in (1.0, 4.4): b.bar(shed(c + .12, y, 2.6), shed(c + .12, y, DEPTH), .12, .25, 'white')
    x0, x1, v = -38.0, shed(-.6, 0, 19.3)[0], -19.3
    for j in range(5):
        p, q = x0 + (x1 - x0) * j / 5, x0 + (x1 - x0) * (j + 1) / 5; t = [(p / 8, 1), (q / 8, 1), (q / 8, .1), (p / 8, .1)]
        k.raw((p, ground(p), v), (q, ground(q), v), (q, 7.2, v), (p, 7.2, v), t); k.raw((q, ground(q), v - .06), (p, ground(p), v - .06), (p, 7.2, v - .06), (q, 7.2, v - .06), [t[1], t[0], t[3], t[2]])
    for j in range(6): p = x0 + (x1 - x0) * j / 5; b.bar((p, -3, v - .3), (p, 7.4, v - .3), .3, .3, col=GREY, caps=True)


def lamps(k, b):
    """tube lamps under the trusses: the bright half of the small picture (it glows at night)"""
    w = [(.75, .5)] * 4
    for d in (DS[1], DS[2], DS[3], DS[4]):
        for a in (9.5, WID - 9.5):
            y = low(a) - .35; f = lambda x, h, e: shed(x, h, d - e)
            b.box((a - 2, y + .12, -.16), (a + 2, y + .26, .16), 'white', f=f)
            q = lambda i, j, l: f((a - 1.9, a + 1.9)[i], (y - .06, y + .1)[j], (-.09, .09)[l])
            for z in (((0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)), ((1, 0, 0), (0, 0, 0), (0, 1, 0), (1, 1, 0)), ((0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1))): k.raw(*[q(*i) for i in z], w)

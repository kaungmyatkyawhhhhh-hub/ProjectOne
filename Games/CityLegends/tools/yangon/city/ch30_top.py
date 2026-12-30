"""ch30_top.py: towers, the tiered hall roof, spires, nagas and peacock of City Hall"""
from ch30_kit import *
RECT = lambda c, hu, hv: [(c[0] - hu, c[1] - hv), (c[0] - hu, c[1] + hv), (c[0] + hu, c[1] + hv), (c[0] + hu, c[1] - hv)]      # walk order: normals point out


def lathe(k, c, prof, n=8, rot=.39):
    a = [rot + 2 * math.pi * i / n for i in range(n + 1)]
    for (r0, y0), (r1, y1) in zip(prof, prof[1:]):
        for i in range(n):
            p, q = (math.cos(a[i]), math.sin(a[i])), (math.cos(a[i + 1]), math.sin(a[i + 1])); m = ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
            P = lambda e, r, y: (c[0] + e[0] * r, y, c[1] + e[1] * r)
            nn = (m[0] * (y1 - y0 + 1e-6), (r0 - r1), m[1] * (y1 - y0 + 1e-6))
            if r0 < .02: tri(k, P(p, 0, y0), P(q, r1, y1), P(p, r1, y1), nn)
            elif r1 < .02: tri(k, P(p, r0, y0), P(q, r0, y0), P(p, 0, y1), nn)
            else: quad(k, P(p, r0, y0), P(q, r0, y0), P(q, r1, y1), P(p, r1, y1), nn)


def spire(c, y, r, h):
    """stepped foot, bell, slim neck, crested bud, bare rod (the real vane is left out: from the street it reads as a flag)"""
    f = h / 16.0; R = r
    lathe("WAL", c, [(R, y), (R, y + .7 * f), (R * .8, y + .9 * f), (R * .8, y + 1.7 * f), (R * .62, y + 1.9 * f), (R * .62, y + 2.8 * f), (R * .5, y + 3.0 * f), (R * .42, y + 5.2 * f), (R * .24, y + 7.6 * f), (R * .20, y + 8.6 * f)])
    lathe("CRS", c, [(R * .20, y + 8.6 * f), (R * .52, y + 8.9 * f), (R * .36, y + 9.9 * f), (R * .40, y + 10.0 * f), (R * .20, y + 11.3 * f), (.10, y + 12.6 * f), (.10, y + 16 * f)], 6)


def eave(c, hu, hv, y, wall, rise, h, step, k0=None):
    """soffit out from a wall (wall = its half sizes), stained edge, flames that sweep up at the corners"""
    P = RECT(c, *wall); o = hu - wall[0]
    sweep(P, [(0, y - 1.5 - o * .55), ("WAL", None), (.45, y - 1.3 - o * .55), ("WAL", None), (o, y - .3), ("ORN", "slab"), (o, y + 1.25), ("CRS", None), (o - .6, y + 1.3), ("CRS", None), (-.6, y + 1.3 + o * .75)], True)
    Q = RECT(c, hu, hv)
    for i in range(4):
        a, b = Q[i], Q[(i + 1) % 4]; e = Edge(a, b); A, B = e.P(.2, -.2, y + 1.3), e.P(e.L - .2, -.2, y + 1.3); flames(A, B, h, step, e.N, rise)
        p = e.P(0, 0, y + 1.0); dg = (e.N - e.U) / 1.414; t = np.array([dg[2], 0, -dg[0]]); up = np.array([0, 1, 0.]); w = h * .42        # the corner horn
        for s in (1, -1): quad("CRS", *[z + t * s * .1 for z in (p - dg * w * 1.6, p + dg * .4, p + dg * (.5 + w * .5) + up * (rise + h * 1.75), p - dg * w * .9 + up * (rise + h * .7))], t * s)


def gablet(e, x, d, y, hw, h, leaf=1.1):
    """the flame-shaped gable in the middle of a tier, with its dark niche"""
    T = [(-hw, 0), (-hw * .62, h * .18), (-hw * .34, h * .46), (0, h)]; T += [(-a, b) for a, b in T[-2::-1]]
    for (a, b), (p, q) in zip(T, T[1:]):
        quad("CRS", e.P(x + a, d, y - .3), e.P(x + p, d, y - .3), e.P(x + p, d, y + q), e.P(x + a, d, y + b), e.N)
        quad("CRS", e.P(x + a, d, y + b), e.P(x + p, d, y + q), e.P(x + p, d - 3.2, y + q), e.P(x + a, d - 3.2, y + b), np.array([0, 1.0, 0]) * abs(p - a) - e.U * (q - b))
        flames(e.P(x + a, d - .2, y + b), e.P(x + p, d - .2, y + q), leaf * 1.25, leaf, e.N)
    g = win("lg0"); g = [(g[0][0], g[2][1] + .002)] * 3; tri("WIN", e.P(x - hw * .2, d + .12, y + .3), e.P(x + hw * .2, d + .12, y + .3), e.P(x, d + .12, y + h * .42), e.N, g)
    flames(e.P(x - .4, d, y + h * .9), e.P(x + .4, d, y + h * .9), leaf * 2, .8, e.N)


def tower(c, hw, y0, ys, tiers, sp, step=1.45, nich=(1.5, 3.2, 4.6)):
    """square block hw wide each way from y0 up to its soffit ys; tiers = [(eave half, y), ...]; sp = (y, r, h) of the spire"""
    P = RECT(c, hw, hw); w, up, hh = nich
    for i in range(4):
        e = Edge(P[i], P[(i + 1) % 4]); m = e.L / 2; h = (m - w, m + w, y0 + up, y0 + up + hh); e.column("WAL", 0, e.L, 0, y0, ys, [h]); e.reveal(h, 0, -.9); room(e, "lg0", h[0], h[1], -.9, h[2], h[3], 0)
        for a, b in ((.0, hw * .22), (e.L - hw * .22, e.L), (m - w - hw * .2, m - w - .25), (m + w + .25, m + w + hw * .2)): e.box("WAL", a, b, 0, .3, y0 + 1.2, ys, "fse")
        e.face("WAL", -.45, e.L + .45, .45, y0, y0 + 1.1); e.box("WAL", -.45, e.L, 0, .45, y0, y0 + 1.1, "t")
    wall = hw
    for j, (E, y) in enumerate(tiers):
        eave(c, E, E, y, (wall, wall), .17 * E * (.8 if j else .7), 1.55 * (.85 ** j), step * (.9 ** j))
        nw = (tiers[j + 1][0] - 1.5) if j + 1 < len(tiers) else sp[1] * 1.15; ny = tiers[j + 1][1] if j + 1 < len(tiers) else sp[0]
        sweep(RECT(c, wall - .6, wall - .6), [(0, y + 1.3 + (E - wall) * .75), ("CRS", None), (nw - wall + .6, y + 1.9 + (E - wall) * .75), ("WAL", None), (nw - wall + .6, ny + .1)], True)
        for i in range(4):
            Q = RECT(c, E, E); e = Edge(Q[i], Q[(i + 1) % 4])
            if E > 5: gablet(e, e.L / 2, -.35, y + 1.2, E * .22, E * .27, E * .075)
        wall = nw
    spire(c, sp[0], sp[1], sp[2])


def hall_roof(c=(0, -45)):
    """the three wide tiers over the middle hall: front and back gablets, side gables, saddle roof with horns"""
    T = [((29.8, 21.2), (31.2, 22.6), 84.0), ((23.0, 16.6), (24.4, 18.0), 91.6), ((14.4, 11.4), (15.8, 12.8), 99.6)]
    y = 60.0
    for j, (w, E, ye) in enumerate(T):
        P = RECT(c, *w); sweep(P, [(0, y), ("WAL", None), (0, ye - 2.4)], True); eave(c, E[0], E[1], ye, w, 4.6 - .5 * j, 2.5 - .25 * j, 1.45)
        Q = RECT(c, *E)
        for i in range(4): e = Edge(Q[i], Q[(i + 1) % 4]); gablet(e, e.L / 2, -.35, ye + 1.2, (6.6, 6.0, 4.4)[j], (9.2, 9.0, 7.0)[j], 1.25)
        if j < 2: n = T[j + 1][0]; A, B = RECT(c, w[0] - .6, w[1] - .6), RECT(c, *n); ya, yb = ye + 2.6, ye + 4.0
        else: break
        for i in range(4):
            k = (i + 1) % 4; e = Edge(A[i], A[k]); quad("CRS", (A[i][0], ya, A[i][1]), (A[k][0], ya, A[k][1]), (B[k][0], yb, B[k][1]), (B[i][0], yb, B[i][1]), np.array([0, 2.0, 0]) + e.N)
        y = yb - .4
    hu, hv, y0 = 13.8, 10.8, 102.0; n = 8; X = [-hu + 2 * hu * i / n for i in range(n + 1)]; Y = [108.6 + 4.4 * abs(x / hu) ** 2.2 for x in X]      # the saddle
    for i in range(n):
        for s in (-1, 1): quad("CRS", (X[i], y0, c[1] + s * hv), (X[i + 1], y0, c[1] + s * hv), (X[i + 1], Y[i + 1], c[1]), (X[i], Y[i], c[1]), (0, hv, s * 6))
        if abs(X[i] + X[i + 1]) > hu * .5: flames((X[i], Y[i] - .1, c[1]), (X[i + 1], Y[i + 1] - .1, c[1]), 2.0, 1.4, (0, 0, 1))
    for s in (-1, 1):
        tri("CRS", (s * hu, y0, c[1] - hv), (s * hu, y0, c[1] + hv), (s * hu, Y[0], c[1]), (s, 0, 0))
        for t in (-1, 1): flames((s * (hu + .3), y0, c[1] + t * hv), (s * (hu + .3), Y[0], c[1]), 2.2, 1.6, (s, 0, 0))
        for f in (1, -1): quad("CRS", *[(a_, b_, c[1] + f * .12) for a_, b_ in ((s * (hu - 1.8), Y[0] - .8), (s * (hu + .5), Y[0] - 1.2), (s * (hu + 1.5), Y[0] + 5.4), (s * (hu - .3), Y[0] + 1.6))], (0, 0, f))
    e = Edge((-20, c[1]), (20, c[1])); gablet(e, 20, 1.2, 108.2, 4.2, 5.4, 1.2)


def tube(k, P, R, n=7):
    P = [np.array(p, float) for p in P]; rings = []
    for i, p in enumerate(P):
        t = P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]; t /= np.linalg.norm(t); a = np.array([1.0, 0, 0]); b = np.cross(t, a); rings.append([p + R[i] * (a * math.cos(2 * math.pi * j / n) + b * math.sin(2 * math.pi * j / n)) for j in range(n)])
    s = 0
    for i in range(len(P) - 1):
        l = np.linalg.norm(P[i + 1] - P[i]); m = (P[i] + P[i + 1]) / 2
        for j in range(n):
            q = (j + 1) % n; f = [rings[i][j], rings[i][q], rings[i + 1][q], rings[i + 1][j]]; quad(k, *f, np.mean(f, axis=0) - m, [(j / 3.5, s / 5), ((j + 1) / 3.5, s / 5), ((j + 1) / 3.5, (s + l) / 5), (j / 3.5, (s + l) / 5)])
        s += l
    for r, p, o in ((rings[0], P[0], P[0] - P[1]), (rings[-1], P[-1], P[-1] - P[-2])):
        for j in range(n): tri(k, p + o * .15, r[j], r[(j + 1) % n], o)


def naga(u, v, y):
    D = [(4.2, 3.0), (3.4, 3.1), (2.5, 2.2), (1.5, 1.2), (.9, 2.4), (1.2, 4.4), (1.5, 7.5), (1.3, 10.5), (1.1, 13.2), (1.5, 15.2), (2.6, 15.8), (3.2, 14.9), (2.8, 14.1)]
    tube("BRZ", [(u, y + b, v + a) for a, b in D], [.35, .75, 1.05, 1.3, 1.4, 1.25, 1.0, .75, .55, .5, .45, .35, .15])
    tube("BRZ", [(u, y + 1.5, v + 2.6), (u, y + 1.6, v + 3.5), (u, y + 1.9, v + 4.1)], [.6, .45, .15], 5)                                    # lower jaw
    for a, b, h in ((3.0, 3.8, 2.2), (2.3, 3.2, 2.8), (2.4, 5.4, 1.6), (2.4, 7.6, 1.3)):
        for s in (1, -1): tri("BRZ", (u, y + b, v + a - .5), (u, y + b, v + a + .4), (u, y + b + h, v + a + .5), (s, 0, 0)); tri("BRZ", (u - .9 * s, y + b, v + a - .5), (u, y + b, v + a), (u - 1.5 * s, y + b + h * .7, v + a - .2), (0, 0, 1))


def peacock(u, v, y):
    n = 22; c = (u, y + 3.2, v)
    for i in range(n):
        a, b = -.75 + (math.pi + 1.5) * i / n, -.75 + (math.pi + 1.5) * (i + 1) / n; m = (a + b) / 2; Q = lambda t, r, d=0: (u + r * math.cos(t), c[1] + r * math.sin(t), v + d)
        for d, s in ((.12, 1), (-.12, -1)): tri("BRZ", (u, c[1], v + d * 2), Q(a, 2.35, d), Q(b, 2.35, d), (0, 0, s)); tri("BRZ", Q(a, 2.35, d), Q(b, 2.35, d), Q(m, 2.85, 0), (0, 0, s))
    tube("BRZ", [(u, y + 1.2, v + .3), (u, y + 2.2, v + .8), (u, y + 3.4, v + 1.0), (u, y + 4.4, v + .9), (u, y + 4.6, v + 1.6)], [.5, .8, .5, .3, .08], 6)
    for s in (-1, 1): flames((u + s * 1.2, y, v + .3), (u + s * 5.0, y, v + .3), .9, .7, (0, 0, 1), 0, "CRS")

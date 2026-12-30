# part of crystal30.py: the office tower (white panels that jump) and the podium
OU, OV, FO, OT, OH, NF = (12.0, 12 + 23 * M), (-7.0, -7 + 32 * M), 13.5, 253.0, 261.7, 17
# which of the 23 glasses are white panels, counted from the west corner; rows from the roof down, read from the 2020 photo
ROWS = [(4, 12, 15, 17, 19, 21), (3, 8, 16, 18, 20, 22), (7, 12, 16, 19, 21), (4, 10, 15, 17, 20, 22), (8, 14, 16, 19, 21), (3, 8, 16, 18, 20, 22), (7, 12, 16, 19, 21), (4, 10, 15, 17, 20, 22),
        (8, 14, 16, 19, 21), (4, 12, 15, 17, 19, 21), (1, 7, 12, 16, 18, 20, 22), (4, 10, 14, 17, 19, 21), (1, 6, 12, 14, 16, 18, 20, 22), (3, 7, 11, 13, 15, 17, 19, 21), (1, 3, 6, 9, 12, 14, 17, 20), (2, 5, 8, 11, 14, 16, 19, 21), (1, 4, 7, 10, 13, 16, 18, 21)]
yo = lambda k: OT - FO * (k + 1)
low = yo(NF - 1)
for i, e in enumerate(sides(*OU, *OV)):
    L, n, x = e.L, 23 if i < 2 else 32, .62 if i < 2 else 0
    for k in range(NF):
        y = G + yo(k); s = "OG%d" % K.rng.randrange(3)
        if n == 23: Q.panel(K, SPEC, e, 0, 0, y, FO, s, PX)
        else:
            for h in (0, 1): a = K.rng.randrange(8) * M; Q.panel(K, SPEC, e, h * 16 * M - a, 0, y, FO, "OG%d" % K.rng.randrange(3), PX, (a, a + 16 * M))
        r = list(ROWS[k]) if n == 23 else sorted(set([m for m in ROWS[(k + 2) % NF]] + [23 + m // 2 for m in ROWS[(k + 1) % NF] if m % 3 != 1 and m < 18]))
        for m in r: e.box("WHT", m * M, m * M + M, 0, .45, y + .5, y + FO - .5, "fse", WH)
        e.box("WHT", -x, L + x, 0, .62, y + FO - .55, y + FO + .55, "ftbse" if x else "ftb", WH)                    # the white line at every floor
    Q.panel(K, SPEC, e, 0, 0, G + OT + .55, OH - OT - .55, "CR", PX) if n == 23 else [Q.panel(K, SPEC, e, h * 16 * M, 0, G + OT + .55, OH - OT - .55, "CR", PX, (0, 16 * M)) for h in (0, 1)]
    e.box("WHT", -.3 if x else .6, L + .3 if x else L - .6, -.6, .3, G + OH, G + OH + .5, "fktbse" if x else "fktb", (150, 156, 162))
    e.box("WHT", -x, L + x, 0, .62, G + low - .55, G + low + .55, "ftbse" if x else "ftb", WH); pod(e, 0, L, 0, FOOT, low)
lid(rect(OU[0] + .6, OU[1] - .6, OV[0] + .6, OV[1] - .6), OT + 4, (150, 150, 146))
for e in sides(OU[0] + .6, OU[1] - .6, OV[0] + .6, OV[1] - .6): e.box("WHT", 0, e.L, 0, 0, G + OT + 4, G + OH - .06, "k", (170, 176, 180))
for a, b, c, d, h in ((40, 74, 34, 70, 7),):
    for e in sides(a, b, c, d): e.face("GRY", 0, e.L, 0, G + OT + 4, G + OT + 4 + h, None)
    lid(rect(a, b, c, d), OT + 4 + h, (150, 150, 146))
solid(*OU, *OV, FOOT, OH)

PH, LH, P1, P2 = 88.0, 30.0, (OU[1] + .7, 381.0, 4.0, 100.0), (8.0, 205.0, OV[1] + .7, 193.0)          # podium; the low part to the south is guessed
for (u0, u1, v0, v1), h in ((P1, PH), (P2, LH)):
    for i, e in enumerate(sides(u0, u1, v0, v1)):
        x = 1 if i < 2 else 0; n = 1 if h < 40 else 2
        for j in range(n): pod(e, 0, e.L, 0, FOOT if j == 0 else h * j / n, h * (j + 1) / n)
        e.box("WHT", -.5 if x else 1, e.L + .5 if x else e.L - 1, -1, .5, G + h - 1, G + h + 3, "fktbse" if x else "fktb", CH2)
        if n > 1: e.box("WHT", -.3 * x, e.L + .3 * x, 0, .3, G + h / 2 - .8, G + h / 2 + .8, "ftb", CH2)
    lid(rect(u0, u1, v0, v1), h, (120, 124, 112)); solid(u0, u1, v0, v1, FOOT, h)

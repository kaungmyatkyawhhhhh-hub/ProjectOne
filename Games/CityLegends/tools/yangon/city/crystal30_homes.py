# part of crystal30.py: the homes. North and south sides have the same columns; both ends step back and close with two charcoal walls
U0, U1, V0, V1, TOP, NH, HR, SOF = 172.5, 374.7, 8.0, 100.0, 254.5, 14, 266.6, 101.5
yh = lambda k: TOP - F * (k + 1)
FINS = (178.2, 203.8, 231.1, 258.2, 284.8, 339.9, 366.9)
BAL = [(179.2, 191.2, 1), (191.2, 202.8, 0), (232.1, 246.1, 0), (246.1, 257.2, 1), (259.2, 270.5, 1), (270.5, 283.8, 0), (340.9, 355.2, 0), (355.2, 365.9, 1)]      # 1 = white solid front
GRID = [(218.9, 11.2, "A"), (285.8, 11.2, "A"), (313.9, 25, "B")]
JUMP = {"A": (0, 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1), "B": (0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 1, 1), "E": (0, 0, 0, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 0)}
DEEP = ((204.8, 218.9), (297, 313.9))
yb = G + SOF
for side, v in ((0, V0), (1, V1)):
    e = edge((0, v), (400, v), (200, 54)); X = "ftb"
    for a in FINS: e.box("WHT", a - 1, a + 1, -5.6, .9, yb, G + HR - 1.4, "fse", CH2)
    for k in range(NH):
        y = G + yh(k)
        for a, b, solidf in BAL:
            Q.panel(K, SPEC, e, a - (0 if b - a > 13 else .8), -5.5, y, F, "D%d" % solidf, PX, None if b - a > 13.9 else ((0 if b - a > 13 else .8), min(14, b - a + (0 if b - a > 13 else .8))))
            e.box("WHT", a, b, -5.5, .2, y - .9, y + .2, "ftb", WH)
            m = a + (b - a) * (.2 if solidf else 0)
            if solidf: e.box("WHT", m, b - .4, -.5, .7, y - .95, y + 3.6, "fkset", WH)
            q = Q.uv(SPEC, "RL", 0, min(14, (m if solidf else b) - a), 0, F, PX, F); e.face("FAC", a, m if solidf else b, 0, y + .2, y + 3.6, q)
        for a, w, n in GRID:
            j = JUMP[n][k] if side == 0 or n == "B" else 1 - JUMP[n][k]; w0 = SPEC[n + "0"][2]
            Q.panel(K, SPEC, e, a, -.8, y, F, n + str(j), PX); e.box("WHT", a, a + w, -.8, -.3, y - .35, y + .45, "ftbse", WH)
            if w > w0 + .05: e.face("WHT", a + w0, a + w, -.8, y, y + F, None, WH)
        for a in (U0, 367.9):
            Q.panel(K, SPEC, e, a + (0 if a > U0 else .2), 0, y, F, "BY", PX); e.box("WHT", a, a + 6.6 if a > U0 else 177.2, 0, .4, y - .4, y + 3.2, "ftbse", WH)
    for a, w, n in GRID: e.flat("WHT", a, a + w, -.8, .3, y - .96, 1, WH)
    for a in (191.2, 246.1, 270.5, 355.2): e.box("WHT", a - .5, a + .5, -5.4, .35, yb + 1, G + TOP, "fse", WH)
    for a, b in DEEP:                                                                                  # the dark joints from foot to roof
        e.face("GRY", a, b, -9, yb, G + HR - 1.4, None, (150, 152, 160)); e.side("GRY", a, -9, -5.6 if a == 204.8 else -.4, yb, G + HR - 1.4, 1, (205, 206, 212)); e.side("GRY", b, -9, -.4, yb, G + HR - 1.4, -1, (205, 206, 212)); e.flat("WHT", a, b, -9, 0, yb, -1, CH2); e.flat("WHT", a, b, -9, 0, yb + .1, 1, CH2); e.face("WHT", a, b, 0, yb, yb + .1, None, CH2)
    for a, b in ((U0, 204.8), (218.9, 297), (313.9, U1)): e.box("WHT", a, b, -5.4, .3, G + TOP - .9, G + TOP + .4, "ftb", WH); e.flat("WHT", a, b, -9, 0, yb, -1, CH2); e.box("WHT", a, b, 0, .3, yb, y - .96, "f", WH)
    for a, b in ((U0, 204.8), (218.9, 297), (313.9, U1)): e.face("GRY", a, b, -12, G + TOP + .3, G + HR - 1.4, None, (200, 200, 206)); e.flat("WHT", a, b, -12, -5.4, G + TOP + .3, 1, (170, 170, 166)); e.side("GRY", a + .15, -12, -.3 if a != U0 else -6, G + TOP + .3, G + HR - 1.4, 1, (200, 200, 206)); e.side("GRY", b - .15, -12, -.3 if b != U1 else -6, G + TOP + .3, G + HR - 1.4, -1, (200, 200, 206))
    for a, b in ((U0 - .1, 177.2), (367.9, U1 + .1)): e.side("WHT", a if a < 200 else b, -12, -.1, G + TOP + .4, G + TOP + 3.4, -1 if a < 200 else 1, WH); e.side("WHT", a + .5 if a < 200 else b - .5, -12, -.1, G + TOP + .4, G + TOP + 3.4, 1 if a < 200 else -1, WH)
lid(rect(U0 - 2, U1 + 2, V0 - 2.4, V1 + 2.4), HR, CH2); lid(rect(U0 - 2, U1 + 2, V0 - 2.4, V1 + 2.4), HR - 1.4, CH, -1); lid(rect(U0, U1, V0 + 9, V1 - 9), SOF, CH2, -1)
for e in sides(U0 - 2, U1 + 2, V0 - 2.4, V1 + 2.4): e.face("WHT", 0, e.L, 0, G + HR - 1.4, G + HR, None, CH2)

for s, ua, ub in ((-1, U0, 151.0), (1, U1, 393.0)):                                                      # the two ends
    L = abs(ub - ua); top, f0, f1 = 264.9, (26.0, 47.8), (61.3, 84.0)
    for v, vi, o in ((V0, f0[0], 1), (V1, f1[1], -1)):
        e = edge((ua, v), (ua, vi), (270, 54)); L2 = e.L                                                # side of the front block: corner glass, then charcoal
        e.face("GRY", 6, L2 + .85, 0, yb, G + HR - 1.4, None);
        for k in range(NH): y = G + yh(k); Q.panel(K, SPEC, e, 0, 0, y, F, "BY", PX); e.box("WHT", 0, 6, 0, .4, y - .4, y + 3.2, "ftbe", WH)
        e = edge((ua, vi), (ub, vi), (270, 54))
        for k in range(NH):
            y = G + yh(k); n = "E%d" % (JUMP["E"][k] if o > 0 else 1 - JUMP["E"][k]); c = (0, min(21, L - 1)); Q.panel(K, SPEC, e, 0, -.8, y, F, n, PX, c); e.box("WHT", 0, L - 1, -.8, -.3, y - .35, y + .45, "ftbse", WH)
        e.face("WHT", 0, L - 1, -.35, yb, y - .3, None, WH); e.flat("WHT", 0, L - 1, -.8, -.35, y - .36, 1, WH)
        e.box("WHT", 0, L - 1, -1.6, -.4, G + TOP - .4, G + TOP + 3, "fkt", WH)
    e = edge((ua, 0), (ua, 100), (270, 54)); e.face("GRY", f0[0] + .85, f1[1] - .85, 0, G + TOP, G + HR - 1.4, None)
    e = edge((ub, 0), (ub, 100), (270, 54))
    for (a, b), slit in ((f0, 17.5), (f1, 5.0)):
        e.face("GRY", a, b, 0, yb, G + top, None); e.box("GRY", a, b, -1.2, 0, yb, G + top, "se"); e.box("GRY", a, b, -1.2, 0, G + PH, yb, "fkse"); e.box("WHT", a, b, -1.2, .05, G + top, G + top + .3, "fkt", CH2); K.quad("GRY", *[e.P(q, -1.2, h) for q, h in ((a, G + TOP), (b, G + TOP), (b, G + top), (a, G + top))], -e.N)
        for k in range(NH): e.face("WHT", a + slit - .7, a + slit + .7, .06, G + yh(k) + 2.5 + (k % 3), G + yh(k) + 8 + (k % 3), None, (40, 44, 52))
    e.face("GRY", f0[1], f1[0], -9, G + PH, G + TOP, None, (120, 122, 130)); e.side("GRY", f0[1], -9, -1.2, G + PH, G + TOP, 1, (150, 152, 160)); e.side("GRY", f1[0], -9, -1.2, G + PH, G + TOP, -1, (150, 152, 160))
    e.box("GRY", f0[1], f1[0], -9.1, -1.2, G + PH, yb, "kse", (120, 122, 130))
    for k in range(NH + 1): e.box("WHT", f0[1] + .1, f1[0] - .1, -9, -.5, G + yh(k) - 1.2, G + yh(k) + 2.4, "ftb", LAND)       # stairs, open to the air
    q = sorted((ua, ub)); lid(rect(*q, f0[0] + .8, f1[1] - .8), TOP, (150, 150, 146)); lid(rect(*q, f0[0], f0[1]), SOF, CH2, -1); lid(rect(*q, f1[0], f1[1]), SOF, CH2, -1)
    solid(*q, f0[0], f1[1], SOF, TOP)
for e in sides(U0 + 8, U1 - 8, V0 + 14, V1 - 14): e.face("GRY", 0, e.L, 0, G + PH, yb, None, (150, 152, 160))        # what carries the homes above the podium garden
solid(U0, U1, V0, V1, SOF, HR)

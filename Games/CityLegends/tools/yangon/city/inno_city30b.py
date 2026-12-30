# second half of inno_city30.py (run by it): the towers and the shopping block
RND = K.rng


def front_tower(u, v, no, frame):
    """104 and 105: 108.8 long, 83.2 deep, wider at the back; frame = floors of the charcoal frame on the crossing side"""
    L, c1, c2, c3, dv, e0 = 108.8, 35.6, 41.0, 58.8, 83.2, 9.5
    top, yl, n = G + 313, lambda k: G + 300.3 - F * k, 28
    mid_u = (u + L / 2, v + 30); sides = []
    for face in (0, 1):                                                        # the road side, then the back (same drawing: not seen in any photo)
        e = edge((u, v), (u + L, v), mid_u) if not face else edge((u, v + dv), (u + L, v + dv), mid_u); low = 28 if not face else 30
        for k in range(low):
            y = yl(k); Q.panel(K, SPEC, e, 0, 0, y, F, "FS%d" % RND.randrange(3), PX)
            balcony(e, 21.8, 8.6, y, (92, 97, 99)); balcony(e, 88.6, 8.6, y, (204, 208, 206), ac=k % 3 == 1)
            if k: ledge(e, 42, 82.4, 0, y + .5, PANEL, 1.0, .3)
        y0 = yl(low - 1); e.face("GRY", 0, L, 0, yl(0) + F, top, None); e.face("GRY", 0, L, 0, PTOP - 4 if not face else FOOT, y0, None)
    e = edge((u - e0, v + dv), (u, v + dv), mid_u); e.face("GRY", 0, e0, 0, FOOT, top, None)
    e = edge((u + L, v + dv), (u + L + e0, v + dv), mid_u); e.face("GRY", 0, e0, 0, FOOT, top, None)
    for s, x in ((1, u), (-1, u + L)):                                          # both short sides
        e = edge((x, v), (x, v + dv), (x + s * 9, v)); bot = PTOP - 4
        for k in range(28):
            y = yl(k); d = "FD" if s > 0 and k in frame else "FW"; Q.panel(K, SPEC, e, 0, 0, y, F, d + str(RND.randrange(2)), PX); Q.panel(K, SPEC, e, c2, 0, y, F, "FM%d" % RND.randrange(2), PX)
            balcony(e, 23.4, 6.6, y, (92, 97, 99) if d == "FD" else (214, 217, 214), ac=k % 2 == 0); shallow(e, c2 + 14.2, y)
        for a, b in ((0, c1), (c2, c3)): e.face("GRY", a, b, 0, yl(0) + F, top, None); e.face("GRY", a, b, 0, bot, yl(27), None)
        joint(x, s, v + c1, v + c2, 26, bot, top)
        e = edge((x, v + c3), (x - s * e0, v + c3), (x, dv + v)); e.face("GRY", 0, e0, 0, FOOT, top, None)          # the step, then the blank wall with the name
        e = edge((x - s * e0, v + c3), (x - s * e0, v + dv), (x + s * 9, v + dv)); e.face("GRY", 0, dv - c3, 0, FOOT, top, None)
        if s > 0:
            ink = (92, 96, 100); Q.letters(K, e, no, 11.5, G + 103, 4.6, .12, ink, right=-1, font="Arial")
            if no == "104": Q.letters(K, e, "INNO CITY", 11.6, G + 252, 12.6, .12, ink, down=True, right=-1)
    out = [(u, v), (u + L, v), (u + L, v + c1), (u + L - 26, v + c1), (u + L - 26, v + c2), (u + L, v + c2), (u + L, v + c3), (u + L + e0, v + c3), (u + L + e0, v + dv), (u - e0, v + dv), (u - e0, v + c3), (u, v + c3), (u, v + c2), (u + 26, v + c2), (u + 26, v + c1), (u, v + c1)]
    rim(out, top - 3.5, top); roof([(u, u + L, v, v + c1), (u + 26, u + L - 26, v + c1, v + c2), (u, u + L, v + c2, v + c3), (u - e0, u + L + e0, v + c3, v + dv)], top - 3.5, 0)
    core(u + 36, u + 80, v + 19, v + 54, top - 3.5, 15)
    box_of(u, u + L, v, v + c3, FOOT, top); box_of(u - e0, u + L + e0, v + c3, v + dv, FOOT, top)


def rear_tower(u, v, no):
    """101 to 103: 98 long, 63 deep; blank wall, joint, charcoal end block 6 further out, two white floors on top"""
    L, c1, c2, dv, e0 = 98.0, 30.5, 36.0, 63.0, 6.0
    top, yl, n = G + 296, lambda k: G + 282.9 - F * k, 28; mid_u = (u + L / 2, v + 30)
    for face in (0, 1):
        e = edge((u, v), (u + L, v), mid_u) if not face else edge((u, v + dv), (u + L, v + dv), mid_u)
        for k in range(n):
            y = yl(k); Q.panel(K, SPEC, e, 0, 0, y, F, "RT" if k < 2 else "RS%d" % RND.randrange(2), PX)
            if k < 2: continue
            ledge(e, 37.2, 60.8, 0, y + 1.3, PALE, 1.3, .6)
            for x in (33.2, 64.8): balcony(e, x, 6.4, y + 1.35, (92, 97, 99), 1.9, 3.2)
        e.face("GRY", 0, L, 0, yl(0) + F, top, None); e.face("GRY", 0, L, 0, FOOT, yl(n - 1), None)
    for s, x in ((1, u), (-1, u + L)):
        e = edge((x, v), (x, v + dv), (x + s * 9, v)); o = edge((x - s * e0, v + c2), (x - s * e0, v + dv), (x + s * 9, v + c2))
        for k in range(2): Q.panel(K, SPEC, e, 0, 0, yl(k), F, "RB", PX)
        e.face("GRY", 0, c1, 0, yl(0) + F, top, None); e.face("GRY", 0, c1, 0, FOOT, yl(1), None)
        for k in range(n):
            Q.panel(K, SPEC, o, 0, 0, yl(k), F, "RET" if k < 2 else "RE%d" % RND.randrange(2), PX)
            if k > 1: ledge(o, 13.6, 25.6, 0, yl(k) + 1.0, PALE, 1.0, .5)
        o.face("GRY", 0, dv - c2, 0, yl(0) + F, top, None); o.face("GRY", 0, dv - c2, 0, FOOT, yl(n - 1), None, TINT)
        joint(x, s, v + c1, v + c2, 24, FOOT, top)
        e2 = edge((x - s * e0, v + c2), (x, v + c2), (x, v + dv)); e2.face("GRY", 0, e0, 0, FOOT, yl(1), None, TINT); e2.face("GRY", 0, e0, 0, yl(1), top, None)
        e2 = edge((x - s * e0, v + dv), (x, v + dv), (x, v)); e2.face("GRY", 0, e0, 0, FOOT, yl(1), None, TINT); e2.face("GRY", 0, e0, 0, yl(1), top, None)
        if s > 0: Q.letters(K, e, "INNO", 15, G + 254, 5.6, .12, (176, 44, 62), right=-1, font="Arial", weight="bold"); Q.letters(K, e, no, 15, G + 236, 4.2, .12, (112, 116, 120), right=-1, font="Arial")
    out = [(u, v), (u + L, v), (u + L, v + c1), (u + L - 24, v + c1), (u + L - 24, v + c2), (u + L + e0, v + c2), (u + L + e0, v + dv), (u - e0, v + dv), (u - e0, v + c2), (u + 24, v + c2), (u + 24, v + c1), (u, v + c1)]
    rim(out, top - 3.5, top); roof([(u, u + L, v, v + c1), (u + 24, u + L - 24, v + c1, v + c2), (u - e0, u + L + e0, v + c2, v + dv)], top - 3.5, 0)
    core(u + 28, u + 70, v + 15, v + 47, top - 3.5, 14)
    box_of(u, u + L, v, v + dv, FOOT, top)


def pod(e, u0, u1, d, y0, y1, r0, r1):
    """a piece of the foot picture; 64 studs repeat, r0 = its lower edge in pixels, r1 = its upper edge"""
    e.face("POD", u0, u1, d, y0, y1, [(u0 / 64, r0 / 1024), (u1 / 64, r0 / 1024), (u1 / 64, r1 / 1024), (u0 / 64, r1 / 1024)])


def shopping():
    a, b, c, d = PU[0], PU[1], PV[0], PV[1]; m = ((a + b) / 2, (c + d) / 2); TILE = (233, 231, 224); y = lambda h: G + h
    for p, q, open_ in (((a, c), (b, c), 1), ((a, c), (a, d), 1), ((b, c), (b, d), 1), ((a, d), (b, d), 0)):
        e = edge(p, q, m); L = e.L; x0, x1 = (7, L - 7) if open_ else (0, 0)
        pod(e, 0, L, 0, y(26.6), PTOP, 142, 40)
        if not open_: pod(e, 0, L, 0, FOOT, y(26.6), 372, 0); continue
        for s0, s1 in ((0, x0), (x1, L)): pod(e, s0, s1, 0, y(12), y(26.6), 374, 142)
        e.flat("WHT", x0, x1, -1.4, 0, y(26.6), -1, TILE); pod(e, x0, x1, -1.4, y(19.9), y(26.6), 511, 385); pod(e, x0, x1, -1.4, y(13.8), y(18.3), 607, 513)
        e.box("WHT", x0, x1, -1.4, .7, y(18.3), y(19.9), "ftbse", TILE); e.flat("WHT", x0, x1, -1.4, 0, y(13.8), 1, TILE); pod(e, x0, x1, 0, y(12), y(13.8), 96, 67)
        for s, k in ((x0, 1), (x1, -1)):
            for h0, h1 in ((13.8, 18.3), (19.9, 26.6)): e.side("WHT", s, -1.4, 0, y(h0), y(h1), k, TILE)
        e.flat("WHT", 0 if q == (b, c) else 6, L, -6, 0, y(12), -1, (190, 188, 182)); z = L - 6 if q == (b, c) else L; pod(e, 6, z, -6, y(0), y(12), 799, 609); e.face("GRY", 6, z, -6, FOOT, y(0), None, (200, 198, 192))
        if q != (b, c): e.side("WHT", L - .1, -6, 0, FOOT, y(12), -1, TILE)
        n = max(2, round(L / 26))
        for i in range(n + 1 if p == (a, c) and q == (b, c) else n):                              # the round of columns; the corner ones belong to the long side
            x = 1.7 + (L - 3.4) * i / n
            if q != (b, c) and i == 0: continue
            e.box("WHT", x - 1.6, x + 1.6, -3.3, -.1, FOOT, y(12), "fkse", TILE)
    P = [(a, c), (b, c), (b, d), (a, d)]; rim(P, PTOP - 3.0, PTOP, 1.3)
    q = [w(*p) for p in P]; K.quad("POD", *[(p[0], PTOP - 3.0, p[1]) for p in q], (0, 1, 0), [(0, .985), ((b - a) / 64, .985), ((b - a) / 64, .795), (0, .795)])
    box_of(a, b, c, d, FOOT, PTOP - 3)


front_tower(0, 0, "104", (5, 6, 7)); front_tower(193.0, 1.3, "105", ())
rear_tower(-27.4, 164.2, "101"); rear_tower(140.7, 187.6, "102"); rear_tower(312.3, 217.0, "103")
shopping()

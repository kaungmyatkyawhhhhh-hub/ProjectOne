# second half of diamond_inya30.py (run by it): the walls, the foot and the roof
# ---------------------------------------------------------------- the face to Parami Road (C -> D), u read from the photo
bay(CD, 24, (63.1, 105.4), 1, (L1, L2), H0)
K.slot(CD, 105.4, 117.9, LOW, H0, F)
bay(CD, 117.9, (157.2, 196.5), 0, (M1, M2), yf(-1))
K.strip(CD, 128, 157.2, [-1], yf, F, M1); K.strip(CD, 157.2, 196.5, [-1], yf, F, M2)
K.slot(CD, 196.5, 210.1, LOW, yf(1), F); K.band(CD, 196.5, 210.1, -2.5, yf(1), T1, PLAIN, 30)
column(CD, 210.1, 235.6, {}, 1, 25, step=.55, open9=False); post(CD, 210.95, LOW, T1 - .3, 1.4)
CD.box("GRY", 235.6, 238.6, -4.6, .3, LOW, yf(0), "fse", G1)
column(CD, 238.6, 290, R1, 1, 25, ((.03, .40), (.55, .97)))
K.strip(CD, 210.1, 238.6, [-1, 0], yf, F, {-1: (.55, 1)}); K.strip(CD, 238.6, 290, [-1, 0], yf, F, R1)
CD.box("GRY", 290, 309.68, -4.6, 0, FOOT, H0 + 22, "fstke")
for f in range(0, 31): K.tiny(CD, 295.6, 0, yf(f) + 4.5, 2.4, 1.9)
for u in (24, 63): CD.box("GRY", u + .1, u + 1.2, -4.4, -.5, H0, H0 + .8, "f", G2)
CD.box("WHT", 23.4, 105.6, -4.6, .9, H0 - 1.05, H0 + .6, "ftbse", WHITE)
# the tall corner wall stands 17 studs back (dip1 against the aerial); the dark strip beside it is the flank of the first bay
CD.box("GRY", 8, 23.2, -28, -17, FOOT, H0 + 23, "fkset"); CD.box("GRY", 23.4, 24.1, -34, -.3, FOOT, H0 - 1.05, "sf", G2)
CD.box("GRY", 24, 48, -30, -3.5, H0 + .1, H0 + 14.5, "fes", G2); CD.box("WHT", 21, 50, -32, -1, H0 + 14.5, H0 + 15.8, "fsetb", SHADE)

# ---------------------------------------------------------------- the side to the south-east (B -> C), seen at a slant
BC.box("GRY", 0, 3, -4.6, .3, FOOT, T1 + 3, "fetsk")
bay(BC, 3, (54, 105), 0, (mir(R1), mir(M2, 3)), T1, out=2.6)
K.strip(BC, 3, 54, [-1], yf, F, R1); K.strip(BC, 54, 105, [-1], yf, F, M2)
K.slot(BC, 105, 117, LOW, T1, F); BC.box("GRY", 117.1, 129.4, -4.6, .3, LOW, T1 + 2, "fset")
bay(BC, 129.5, (173.5, 217.0), 0, (mir(L2, 2), mir(L1, 5)), T1, out=2.6)
K.strip(BC, 129.5, 173.5, [-1], yf, F, M1); K.strip(BC, 173.5, 217.0, [-1], yf, F, L2)
bay(BC, 217.0, (256.0,), 1, (mir(M1, 1),), H0)
BC.box("WHT", 216.6, 256.5, -4.6, .9, H0 - 1.05, H0 + .6, "ftbse", WHITE)
K.slot(BC, 256.3, 269.2, LOW, H0, F, 12); BC.box("WHT", 265.1, 266.0, -2.2, -1.2, LOW, yf(5), "fse", WHITE)
K.strip(BC, 269.2, 284.7, range(1, 26), yf, F, {}, slab=(176, 172, 162)); post(BC, 269.6, LOW, H0, 1)
BC.box("GRY", 284.7, 286.6, -34, -1.7, FOOT, H0, "fse", G2)

# ---------------------------------------------------------------- the inner sides over the pool (no ground photo: same parts, other mix)
for e, L in ((EF, EF.L), (FA, FA.L)):
    s = 14 if e is EF else 8; q = (L - s - 26) / 4
    e.box("GRY", 0, s, -4.6, 0, FOOT, T1 + 2, "fetks")
    bay(e, s, (s + q, s + 2 * q), 0, (mir(M1, 4), L1), T1); K.slot(e, s + 2 * q, s + 2 * q + 12, LOW, T1, F)
    bay(e, s + 2 * q + 12, (s + 3 * q + 12, s + 4 * q + 12), 0, (R1, mir(L2, 7)), T1)
    K.strip(e, s, s + 2 * q, [-1], yf, F, {}); K.strip(e, s + 2 * q + 12, s + 4 * q + 12, [-1], yf, F, {})
    e.box("GRY", s + 4 * q + 12, L, -4.6, 0, FOOT, T1 + 2, "fstke")

# ---------------------------------------------------------------- the two ends: upright grey walls with dark grooves
for u0, u1, dd, tint, top in ((4.65, 12, 0, G1, 22), (12, 17, -5, DARK, 21), (17, 31, 0, G1, 22), (31, 40, -7, DARK, 21), (40, 50, 0, G1, 22), (50, 86, -22, G2, 0), (86, DE.L - 4.7, 0, G1, 27)):
    DE.box("GRY", u0, u1, -24, dd, FOOT, H0 + top, "fsetk" if dd == 0 else "ftk", tint)
for k in range(5): DE.box("WHT", 50, 86, -22, -20.5, yf(5 * k + 1) - 1, yf(5 * k + 1), "ftb", SLAB)
DE.box("GRY", 50, 86, -24, -22.1, H0, T1, "f", G2); DE.box("WHT", 50, 86, -22, -.4, T1 - 1.3, T1 - .1, "ftb", SLAB)
for f in range(0, 27):
    if f % 2 == 0: K.tiny(DE, 45, 0, yf(f) + 4.5)
for u0, u1, dd, tint in ((4.65, 46, 0, G1), (46, 54, -6, DARK), (54, 82, 0, G1), (82, 88, -6, DARK), (88, AB.L - 4.7, 0, G1)):
    AB.box("GRY", u0, u1, -24, dd, FOOT, T1 + 2, "fsetk" if dd == 0 else "ftk", tint)
for f in range(-1, 26):
    K.tiny(AB, 40, 0, yf(f) + 4.5)
    if f < 6: K.rooms(AB, 58, 78, .06, yf(f) + 1.5, yf(f) + 8.5, n=2)

# ---------------------------------------------------------------- the foot: squares of white, louvre and glass, six floors
def squares(e, u0, u1, d=1.6, shift=0):
    e.box("WHT", u0, u1, -6, d, POD - .2, POD + 1.0, "ftbse", WHITE); e.side("WHT", u0, -6, d, FOOT, POD - .2, -1, WHITE); e.side("WHT", u1, -6, d, FOOT, POD - .2, 1, WHITE)
    e.face("POD", u0, u1, d, G, POD - .2, [((u0 + shift) / 160, .498), ((u1 + shift) / 160, .498), ((u1 + shift) / 160, .002), ((u0 + shift) / 160, .002)])
    e.face("GRY", u0, u1, d, FOOT, G, None, G2)
def part(e, u0, u1, x0, x1, d=2.0):
    e.box("WHT", u0, u1, -6, d, POD - .2, POD + 1.6, "ftbse", WHITE); e.side("WHT", u0, -6, d, FOOT, POD - .2, -1, WHITE); e.side("WHT", u1, -6, d, FOOT, POD - .2, 1, WHITE)
    e.face("POD", u0, u1, d, G, POD - .2, [(x0, .748), (x1, .748), (x1, .502), (x0, .502)]); e.face("GRY", u0, u1, d, FOOT, G, None, G2)
squares(CD, 22, 64); part(CD, 64, 124, .001, .499); squares(CD, 124, 262, shift=-20); part(CD, 262, 290, .501, .999)
squares(BC, 3, 150, shift=40); part(BC, 150, 210, .001, .499); squares(BC, 210, 285)
squares(EF, 14, EF.L - 6, .6); squares(FA, 8, FA.L - 18, .6, 70)
for e, u0, u1, op in ((CD, 24, 210, 0), (CD, 210, 290, 1), (BC, 3, 285, 0), (EF, 14, EF.L - 12, 0), (FA, 8, FA.L - 18, 0)):   # the dark gap between podium and flats
    K.band(e, u0, u1, -4.3, POD + .8, yf(26) + (0 if op else -.9), OPEN, 60); e.flat("WHT", u0, u1, -6, 0, POD + 1.1, 1, ROOF)
    if op: low_floor(e, u0, u1); e.box("WHT", u0, u1, -6, -.2, yf(25) - 1.4, yf(25) - 1.05, "fb", SLAB)
for u in (212, 225, 238, 262): CD.box("WHT", u - 1.6, u + 1.6, -5, -1.4, POD + 1, yf(25) - 1.4, "fse", (150, 84, 50))

# ---------------------------------------------------------------- the roof
def poly(pts, y, rgb=ROOF):
    p = [(q[0], y, q[1]) for q in pts]; K.quad("WHT", *p, (0, 1, 0), None, rgb)
i2 = lambda e, u, dd: np.array(e.P(u, dd, 0))[[0, 2]]
CDi, BCi = 131.0, 181.8
poly([i2(CD, 24, -4), i2(CD, 128, -4), i2(CD, 128, -107), F_], H0 + .1); poly([i2(CD, 24, -4), i2(BC, 217.0, -4), i2(BC, 217.0, -40), F_], H0 - .1)
poly([i2(BC, 217.0, -40), i2(BC, 217.0, -118), F_, F_ + (0, .1)], H0 - .2)
poly([i2(CD, 128, -4), i2(DE, 0, -7.3), i2(DE, DE.L, -7.3), i2(CD, 128, -104)], T1 + .07); poly([i2(BC, 1, -4), i2(BC, 217.0, -4), i2(BC, 217.0, -118), i2(FA, FA.L - 4, -4)], T1 + .16)
CD.flat("WHT", 117.9, 128, -104, -4, yf(-1), 1, ROOF); CD.side("WHT", 117.9, -104, -4, H0, yf(-1), -1, WHITE)
CD.box("WHT", 127, 128.1, -104, -3.2, yf(-1), T1 + 6.5, "fset", WHITE); BC.box("WHT", 216.9, 218.0, -100, -3.2, H0, T1 + 5, "fset", WHITE)
CD.box("WHT", 207, 208.2, -62, -5, T1, T1 + 8, "fset", WHITE)
for e, u0, u1 in ((CD, 128, 196.5), (CD, 210, 262), (BC, 3, 104.8), (BC, 129.7, 217.0), (EF, 14, EF.L - 10), (FA, 8, FA.L - 10)):
    e.box("WHT", u0, u1, -4.6, .5, T1 - 1.0, T1 + .5, "ftbse", SLAB); K.band(e, u0 + 1, u1 - 1, -.6, T1 + .5, T1 + 4.4, RAIL2)
    e.box("WHT", u0 + 1, u1 - 1, -.75, -.62, T1 + .5, T1 + 4.4, "k", (150, 176, 172))
for u in (262, 271, 280, 288): CD.box("GRY", u - 2.6, u + 2.6, -5, -.4, T1 - .9, T1 + (9 if u in (262, 288) else 7), "fkset", G2)
CD.box("GRY", 129, 143, -16, -3, T1, T1 + 7.5, "fkset", G2); K.house(CD, 150, 172, -34, -9, T1, 8.5); K.house(CD, 132, 158, -92, -66, T1, 11)
K.house(CD, 222, 254, -36, -9, T1, 8.5); K.house(CD, 226, 262, -92, -62, T1, 11); K.house(CD, 180, 198, -80, -56, T1, 8)
CD.box("GRY", 268, 300, -60, -34, T1, T1 + 6, "fkset", G2)
BC.box("GRY", 196, 222, -30, -5, T1, T1 + 11, "fkset", G2); K.house(BC, 150, 180, -44, -12, T1, 8.5); K.house(BC, 20, 52, -48, -14, T1, 8.5); K.house(BC, 66, 94, -90, -60, T1, 9.5); K.house(BC, 150, 176, -100, -72, T1, 8)
for u, dd in ((146, -6), (192, -5), (216, -30), (266, -22), (300, -12), (180, -20)): K.shrub(CD, u, dd, T1, K.rng.uniform(4, 6), K.rng.uniform(9, 13))
for u, dd in ((58, -8), (100, -10), (138, -7), (190, -26)): K.shrub(BC, u, dd, T1, K.rng.uniform(4, 6), K.rng.uniform(9, 13))
for e, u0, u1, d0, d1 in ((CD, 152, 176, -58, -40), (CD, 232, 262, -56, -42), (BC, 24, 50, -72, -54), (BC, 152, 178, -64, -48), (BC, 66, 92, -40, -22)):   # small roof pools
    e.box("WHT", u0 - 1.5, u1 + 1.5, d0 - 1.5, d1 + 1.5, T1, T1 + 1.6, "fkset", WHITE); e.flat("WHT", u0, u1, d0, d1, T1 + 1.7, 1, (84, 160, 164))
DE.face("WHT", 86.4, DE.L - 5, .06, FOOT, H0 + 26.5, None, (205, 209, 216))
for f in range(0, 27): K.tiny(DE, 90, .06, yf(f) + 4.5)
def frames(e, us, y0, y1, lo=0):          # the white upright frames of the top flats
    for u in us: e.box("WHT", u - .87, u + .87, -4.6, .75, y0, y1, "fse", WHITE)
frames(CD, (129, 142, 157.2, 174, 195.7), yf(-1), T1 - .9); frames(CD, (238.6, 262, 276), yf(-1), T1 - .9); frames(BC, (30, 54, 80, 140, 173.5, 200), yf(-1), T1 - .9)
CD.box("WHT", 157.2, 174, -4.6, -3.4, yf(-1), T1 - 1, "f", WHITE); CD.box("WHT", 262, 276, -4.6, -3.4, yf(-1), T1 - 1, "f", WHITE)
for u in (162, 171, 183, 194): CD.box("GRY", u - 1.6, u + 1.6, -4, -.5, T1 - .9, T1 + 5.6, "fkset", G2)
for u in (214, 224, 236, 249): CD.box("GRY", u - 1.6, u + 1.6, -4, -.5, T1 - .9, T1 + 5.6, "fkset", G2)
for u in (12, 34, 60, 88, 140, 166, 182): BC.box("GRY", u - 2, u + 2, -5, -.4, T1 - .9, T1 + 6.5, "fkset", G2)
for f in range(1, 27):                    # cooling boxes beside the slots
    for e, u in ((CD, 116.4), (CD, 198), (BC, 106.6)): e.face("WHT", u - 1.2, u + 1.2, -.9, yf(f) + .6, yf(f) + 3.0, None, (206, 207, 204)); e.face("WHT", u - .6, u + .6, -.8, yf(f) + 1.1, yf(f) + 2.4, None, (86, 90, 96))
CD.face("FAC", 212, 234.5, -3.4, yf(9) + .3, yf(9) + F - 1.1, [(.01, .82), (.12, .82), (.12, .776), (.01, .776)])        # the wide pane on the open floor
# the white screen block and the two boards on the low roof
CD.face("POD", 50, 105, -7, H0, H0 + 13.5, [(.502, .98), (.995, .98), (.995, .76), (.502, .76)]); CD.box("WHT", 50, 105, -34, -7.1, H0, H0 + 13.5, "kset", WHITE)
for e, u0, u1, y0, y1 in ((CD, 65, 102.2, H0 + 1.5, H0 + 31.8), (BC, 238, 280, H0 + 1.5, H0 + 30)):
    e.box("WHT", u0, u1, -5.6, -4.0, y0, y1, "kset", WHITE); e.face("POD", u0, u1, -3.95, y0, y1, [(.002, .998), (.498, .998), (.498, .752), (.002, .752)])
CD.box("GRY", 40, 90, -84, -50, H0, H0 + 12, "fkset", G2)

# simple invisible walls: middle, size, turn (degrees about y, x axis along the wall)
def cbox(e, u0, u1, d0, d1, y0, y1):
    p = e.P((u0 + u1) / 2, (d0 + d1) / 2, (y0 + y1) / 2)
    return dict(c=[round(v, 2) for v in p], s=[round(u1 - u0, 2), round(y1 - y0, 2), round(d1 - d0, 2)], x=[round(float(v), 5) for v in e.u])
BOXES = [cbox(CD, 22, 131, -90, 1.6, FOOT, H0), cbox(CD, 131, 309.7, -104, 1.6, FOOT, T1), cbox(BC, 0, 217.0, -118, 1.6, FOOT, T1), cbox(BC, 217.0, 286, -60, 1.6, FOOT, H0)]

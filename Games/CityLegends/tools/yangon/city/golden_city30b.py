# second half of golden_city30.py (run by it): the two kinds of towers


def front(u, top, sign=1, b0=0.0):
    """the narrow end: glass bay, window, two balconies round a double post, window, glass bay; crown one floor higher"""
    e = u.edge((-35, b0), (35, b0), (0, b0 + sign * 20)); wall(e, 70, "F", top, n=3, bands=False)
    for a in (22.6, 34.4, 47.4): e.box("GRY", a - 1.0 if a != 34.4 else 34.2, a + 1.0 if a != 34.4 else 35.8, 0, 1.5 if a != 34.4 else 2.7, LOW, top - 1.4, "fse")      # posts
    for a in (3.2, 14.2, 55.8, 66.8): e.box("GRY", a - .5, a + .5, 0, .7, LOW, top - 1.4, "fse")
    for k in range(N):
        y = yl(k); solid = k + 1 in BANDS
        for a, b in ((23.7, 34.1), (35.9, 46.3)): e.box("WHT", a, b, 0, 2.6, y - .6, y + (5.6 if solid else 2.9), "ftb", BAND if solid else RAILC if k % 3 else (164, 158, 152))
        for a, k2 in ((23.7, -1), (46.3, 1)): e.side("WHT", a, 1.5, 2.6, y - .6, y + 2.9, k2, RAILC)
    for k in BANDS:
        for a, b in ((0, 21.5), (48.5, 70)): e.box("WHT", a, b, 0, .8, yl(k - 1) - .6, yl(k - 1) + .5, "ftb", RIM)


def crown(u, top, b1=42.0):
    y = top + 13; e = u.edge((-13, 0), (13, 0), (0, 20)); Q.panel(K, SPEC, e, 0, .06, top + .6, F, "CR", PX); e.face("GRY", 0, 26, .06, top, top + .6, None); e.face("GRY", 0, 26, .06, top + .6 + F, y, None)
    e.box("GRY", 0, 26, -b1, .06, top - .5, y, "kse"); e.box("WHT", -.9, 26.9, -b1 - .9, 1.0, y + .02, y + 1.3, "fkseb", RIM); e.flat("WHT", -.9, 26.9, -b1 - .9, 1.0, y + 1.3, 1, (186, 176, 160))


def tower_s(name, wl, wr, open_l=True, open_r=True, drop=0):
    """south row and east pair; wl, wr = half lengths of the rear wing; open = nobody is built against that end"""
    u = Unit(name); top, wt = TOP, TOP - 1 - drop * F; front(u, top); crown(u, top); mid = (0, 40); R = lambda: str(K.rng.randrange(2))
    for s, W, free in ((-1, wl, open_l), (1, wr, open_r)):
        e = u.edge((s * 35, 0), (s * 35, 33), mid); wall(e, 33, "SS", top, n=3)
        for v in (14.0, 16.4): e.box("WHT", v, v + .5, 0, .25, LOW, top - 1.4, "fse", RIM)
        e = u.edge((s * 35, 33), (s * 23, 33), (s * 29, 20)); blank(e, 12, top)                       # the joint: back of the front block, balcony wall, slant
        e = u.edge((s * 23, 33), (s * 23, 41), (0, 37)); wall(e, 8, "RC", top, n=2, bands=False)
        for k in range(N): e.box("WHT", .1, 7.9, 0, 6.5, yl(k) - .6, yl(k) + 3.0, "ftb" + "e", RAILC)
        e = u.edge((s * 23, 41), (s * 36, 50), (0, 60)); wall(e, e.L, "SL", wt, n=2, first=drop, bands=False)
        e = u.edge((s * 36, 50), (s * W, 50), (s * 40, 60)); L = e.L; wall(e, L, "WF", wt, n=2, first=drop, u0=(L - 10) / 2, bands=False, cut=None if L >= 10 else (0, 10))
        if free:
            e = u.edge((s * W, 50), (s * W, 84), (0, 60)); wall(e, 34, "WE", wt, n=2, first=drop); ear(u, s * (W - 1.8), 67, wt)
        e = u.edge((0, 84), (s * W, 84), (0, 60)); wall(e, W, "BK", wt, n=2, first=drop, cut=(0, min(49, W)))
        e = u.edge((s * 23, 41), (s * 23, 84), (0, 60)); e.face("GRY", 0, 43, 0, wt - .3, top, None); z = nudge(); e.box("WHT", 0, 42.9, 0, .9, top - 1.3 - z, top - .02 - z, "ftbse", RIM)       # the middle part stands higher than the wings
        ear(u, s * 33.2, 21, top); u.lid([(s * 23, 41), (s * 36, 50), (s * 36, 84), (s * 23, 84)], wt); u.lid([(s * 36, 50), (s * W, 50), (s * W, 84), (s * 36, 84)], wt)
    e = u.edge((-23, 84), (23, 84), (0, 60)); e.face("GRY", 0, 46, 0, wt, top, None)
    u.lid([(-35, 0), (35, 0), (35, 33), (-35, 33)], top); u.lid([(-23, 33), (23, 33), (23, 84), (-23, 84)], top)
    u.box(-35, 35, 0, 33, top); u.box(-23, 23, 33, 84, top); u.box(-wl, wr, 50, 84, wt)


def tower_n(name, text):
    u = Unit(name); top, L = TOP, 93.0; front(u, top); crown(u, top); front(u, top, -1, L); mid = (0, 40)
    for s in (-1, 1):
        e = u.edge((s * 35, 0), (s * 35, 33), mid); blank(e, 33, top)
        for v in (17.0, 18.2, 20.6, 21.8): e.box("WHT", v, v + .3, 0, .2, LOW, top - 1.4, "fse", RIM)
        if text and s < 0:
            r = 1 if np.dot(np.cross(-e.N, [0, 1, 0]), e.U) > 0 else -1                             # does u run to the reader's right?
            for i, ch in enumerate("GOLDEN CITY"):
                if ch != " ": Q.letters(K, e, ch, 8.2, TOP - 19 - i * 9.4, 6.6, .28, (152, 136, 122), right=r, font="Arial")
        e = u.edge((s * 35, 33), (s * 35, 84), mid); wall(e, 51, "NW", top, n=2)
        for k in range(N): e.box("WHT", 1.2, 9.6, 0, 1.6, yl(k) - .6, yl(k) + 2.9, "fbste", RAILC)
        e = u.edge((s * 35, 84), (s * 35, L), mid); blank(e, L - 84, top); ear(u, s * 33.2, 14, top); ear(u, s * 33.2, 76, top)
    u.lid([(-35, 0), (35, 0), (35, L), (-35, L)], top); u.box(-35, 35, 0, L, top)
    return u


half = lambda p, q: abs(float(np.dot(UN[q]["o"] - UN[p]["o"], UN[p]["a"]))) / 2                       # neighbours meet in the middle
h1, h2, h3 = half("S1", "S2"), half("S2", "S3"), half("E1", "E2")
tower_s("S1", 49, h1, True, False); tower_s("S2", h1, h2, False, False); tower_s("S3", h2, 38, False, True)
tower_s("E1", 49, h3, True, False, 1); tower_s("E2", h3, 49, False, True, 1)
u1 = tower_n("N1", True); u2 = tower_n("N2", False)
for b, k in ((6, 1), (34, -1)):                                                                        # the lower part between the north towers
    e = u1.edge((35, b), (67, b), (50, 20)); wall(e, 32, "LK", TOP - 14, n=2, u0=.5, first=1, bands=False)
u1.lid([(35, 6), (67, 6), (67, 34), (35, 34)], TOP - 14); u1.box(35, 67, 6, 34, TOP - 14)

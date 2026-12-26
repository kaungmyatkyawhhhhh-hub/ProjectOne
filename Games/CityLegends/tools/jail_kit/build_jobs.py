"""The taxi rank and the parcel depot beside the station (sheet/jobs_sheet.jpg). Same frame as the station; y 0 = the yard's floor.
Taxi: x -216..-148. Depot: x -290..-222. The lane that is already there runs along their front (z about -8..-28)."""
from base import *
from build_shell import window, coping, ASPH, SLAB

YEL, YELD, GRN, GRNL, ROOFB, ROOFG, CARD, CARDD = (226, 176, 58), (52, 48, 40), (74, 122, 92), (92, 142, 110), (116, 144, 160), (150, 154, 154), (186, 142, 92), (150, 110, 68)
TB = ((3.6, YEL), (999, CREAM)); DB = ((.8, mul(CREAM, .86)), (999, CREAM))
BAY = (-236., -256., -276.); BW, FL = 5.6, 2.4


def front(x): return -5.6 - (-140 - x) * .071


def ribs(m, o, u, v, w, n, h, amp, col, dark=.86, h0=lambda s: 0.):
    """Corrugated sheet from o, w long along u, up along v by h(s); looks to u x v."""
    o, u, v = V(o), V(u), V(v).normalized(); f = u.cross(v).normalized(); step = w / (2 * n)
    for i in range(2 * n):
        a, b = i * step, (i + 1) * step; da, db = (0, amp) if i % 2 == 0 else (amp, 0); c = col if i % 2 == 0 else mul(col, dark)
        m.face([o + u * a + v * h0(a) + f * da, o + u * b + v * h0(b) + f * db, o + u * b + v * h(b) + f * db, o + u * a + v * h(a) + f * da], c)


def ground():
    xs = [-292, -290, -282, -270, -262, -250, -242, -230, -222, -218, -216, -202, -190, -178, -166, -158, -148, -144, -142]; G, C = ME('Ground', 'floor'), ME('Concrete', 'floor')
    for a, b in zip(xs, xs[1:]):
        back = 63. if b <= -218 else 37.
        zs = [None, 2, 10, 20, 30, 37] + ([46, 55, 63] if back > 60 else [])
        for i in range(len(zs) - 1):
            z0a, z0b = (front(a), front(b)) if zs[i] is None else (zs[i], zs[i])
            if b <= -222 and a >= -290 and zs[i] and zs[i] >= 30: continue
            pave = (a >= -166 and zs[i] and zs[i] >= 2) or (a >= -218 and zs[i] and zs[i] >= 30)
            quad(C if pave else G, [(a, 0, z0a), (a, 0, zs[i + 1]), (b, 0, zs[i + 1]), (b, 0, z0b)], UP, SLAB if pave else ASPH)
        m = ME('Concrete', 'plate'); quad(m, [(a, 0, back), (b, 0, back), (b, -3.6, back), (a, -3.6, back)], (0, 0, 1), CONC); quad(m, [(a, 0, front(a)), (b, 0, front(b)), (b, -.6, front(b)), (a, -.6, front(a))], (0, 0, -1), CONC)
    m = ME('Concrete', 'plate')
    for x, s, z1 in ((-292, -1, 63.), (-142, 1, 37.)): quad(m, [(x, 0, front(x)), (x, 0, z1), (x, -3.6, z1), (x, -3.6, front(x))], (s, 0, 0), CONC)
    quad(m, [(-218, 0, 37), (-218, 0, 63), (-218, -3.6, 63), (-218, -3.6, 37)], (1, 0, 0), CONC)
    # kerbs where the yard ends above the grass: no car rolls off
    K = ME('Concrete', 'kerb')
    for lo, hi, ax in (((-142.8, 0, 0), (-142, .8, 37), 2), ((-217.2, 0, 36.2), (-142.8, .8, 37), 0), ((-292, 0, -8), (-291.2, .8, 63), 2), ((-218.8, 0, 37), (-218, .8, 63), 2)):
        K.box(lo, hi, CONCL, '-y', spread(lo[ax], hi[ax], 9)[1:-1], ax); solid('Kerb', lo, (hi[0], 1.6, hi[2]))
    for x0, x1, z1 in ((-292, -218, 63), (-218, -142, 37)): solid('Yard', (x0, -4, -5.2 if x0 > -220 else -10.8), (x1, 0, z1), ground=True)
    L = ME('Lines', 'line')
    def line(x0, z0, x1, z1, c=(226, 224, 214), w=.4): quad(L, [(min(x0, x1) - (w / 2 if x0 == x1 else 0), .06, min(z0, z1) - (w / 2 if z0 == z1 else 0)), (max(x0, x1) + (w / 2 if x0 == x1 else 0), .06, min(z0, z1) - (w / 2 if z0 == z1 else 0)), (max(x0, x1) + (w / 2 if x0 == x1 else 0), .06, max(z0, z1) + (w / 2 if z0 == z1 else 0)), (min(x0, x1) - (w / 2 if x0 == x1 else 0), .06, max(z0, z1) + (w / 2 if z0 == z1 else 0))], UP, c)
    for x in (-202., -178.): line(x, 6, x, 27, YELL)
    for x in (-190.,): line(x, 8, x, 26, YELL)
    for x in (-226., -246., -266., -286.): line(x, -3, x, 17)


def taxi():
    # the open roof: six posts, light trusses, a gable of ribbed sheet
    x0, x1, z0, z1, E, R_ = -215., -165., 4., 30., 12.6, 15.8; S = ME('Steel', 'post'); mz = (z0 + z1) / 2; PO = (92, 104, 112)
    for x in (-214., -190., -166.):
        for z in (6., 28.):
            S.box((x - .3, .5, z - .3), (x + .3, E - .1, z + .3), PO, '-y+y', [2, 9], 1); C = ME('Concrete', 'foot'); C.box((x - .8, 0, z - .8), (x + .8, .5, z + .8), CONCL, '-y'); solid('Post', (x - .5, 0, z - .5), (x + .5, E, z + .5))
        y = lambda z: E - .1 + (R_ - E) * (1 - abs(z - mz) / (mz - z0))
        S.box((x - .18, E - .5, 6.3), (x + .18, E - .15, 27.7), PO, '-z+z')
        for za, zb in ((4.4, mz), (mz, 29.6)):
            n = V((0, -(y(zb) - y(za)), zb - za)).normalized() * .16; n = V((0, abs(n.y), n.z)) if False else n
            a, b = V((x, y(za) - .22, za)), V((x, y(zb) - .22, zb)); S.cyl(a, b, .16, 4, PO, phase=.78)
        for q in (11., 17., 23.): S.cyl((x, E - .2, q), (x, y(q) - .3, q), .1, 4, PO, phase=.78)
        for a, b in ((11., 6.6), (11., 16.4), (23., 17.6), (23., 27.4)): S.cyl((x, E - .2, a), (x, y(b) - .35, b), .08, 3, PO)
    T = ME('Steel', 'roof'); sl = math.hypot(R_ - E, mz - z0)
    ribs(T, (x1 + .6, E, z0), (-1, 0, 0), (0, R_ - E, mz - z0), x1 - x0 + 1.2, 34, lambda s: sl, .16, ROOFB); ribs(T, (x0 - .6, E, z1), (1, 0, 0), (0, R_ - E, mz - z1), x1 - x0 + 1.2, 34, lambda s: sl, .16, ROOFB)
    for za, zb in ((z0, mz), (z1, mz)): quad(T, [(x0 - .6, E - .1, za), (x1 + .6, E - .1, za), (x1 + .6, R_ - .1, zb), (x0 - .6, R_ - .1, zb)], (0, -1, 0), mul(ROOFB, .7))
    T.box((x0 - .7, R_ + .02, mz - .5), (x1 + .7, R_ + .26, mz + .5), mul(ROOFB, .9), '', [-190], 0)
    for x, s in ((x0 - .6, -1), (x1 + .6, 1)):
        for za in (z0, z1): quad(T, [(x, E - .1, za), (x, E + .16, za), (x, R_ + .16, mz), (x, R_ - .1, mz)], (s, 0, 0), mul(ROOFB, .8))
    # the long board on its front edge, with a grey back and three arms
    B = ME('Render', 'board'); B.box((-214., 12.3, 2.7), (-166., 15.5, 3.1), YEL, '', spread(-214, -166, 8)[1:-1], 0); ME('Steel', 'frame').box((-214.2, 12.1, 2.6), (-165.8, 12.3, 3.2), YELD, '', [-190], 0); ME('Steel', 'frame').box((-214.2, 15.5, 2.6), (-165.8, 15.7, 3.2), YELD, '', [-190], 0)
    for x in (-208., -190., -172.): S.box((x - .15, 13.1, 3.1), (x + .15, 13.4, 5.6), PO, '-z+z')
    mark('Taxi', (-190, 13.9, 2.62), (0, 0, -1)); mark('TaxiLight', (-190, 11.6, 16))
    # the office
    a, b, c, d, H = -163.6, -149.6, 12., 27., 11.6
    w = window(0, c, -1, -154.2, 4.4, 6.2, 4.2, slats=5, lit=True); door = (-162.4, .2, -158.6, 8.2); w2 = window(2, a, -1, 21., 4.6, 6., 4., slats=5); w3 = window(2, b, 1, 19.5, 4.6, 6., 4., slats=5)
    face('Render', 'ext', 0, c, -1, a, b, 0, H, [w, (door[0], 0, door[2], door[3])], TB); face('Render', 'ext', 2, a, -1, c, d, 0, H, [w2], TB); face('Render', 'ext', 2, b, 1, c, d, 0, H, [w3], TB); face('Render', 'ext', 0, d, 1, a, b, 0, H, (), TB)
    D = ME('Steel', 'door'); D.box((door[0], 0, c + .35), (door[2], 8.2, c + .6), FRAME, '-x+x-y+y+z')
    for y0, y1 in ((.7, 3.4), (4., 7.6)): D.box((door[0] + .5, y0, c + .28), (door[2] - .5, y1, c + .35), SLAT if y0 < 1 else GLASS, '+z')
    D.box((door[2] - .5, 3.5, c + .1), (door[2] - .3, 4., c + .35), STEEL, '+z'); reveal('Render', 0, c, c + .35, (door[0], 0, door[2], door[3]), mul(CREAM, .9), sill=False); ME('Concrete', 'step').box((door[0] - .5, 0, c - 1.6), (door[2] + .5, .35, c), CONCL, '-y+z')
    flat('Concrete', 'roof', a + 1, b - 1, c + 1, d - 1, H - .5, 1, CONC, step=9); coping(a, c, b, d, H)
    for ax, at, s, p, q in ((0, c + 1., 1, a + 1, b - 1), (0, d - 1., -1, a + 1, b - 1), (2, a + 1., 1, c + 1, d - 1), (2, b - 1., -1, c + 1, d - 1)): face('Render', 'ext', ax, at, s, p, q, H - .5, H, bands=((999, mul(CREAM, .92)),), step=12)
    C = ME('Concrete', 'belt'); C.box((a - .9, 9.3, c - 2.2), (b + .5, 9.7, c), CONCL, '+z', [-156], 0)
    solid('Office', (a + .15, 0, c + .15), (b - .15, H, d - .15))
    # the bench under the window, the stand with two clay water pots, the board of fares
    W, K = ME('Wood', 'bench'), ME('Things', 'pot'); W.box((-157.4, 1.7, c - 2.), (-151., 1.95, c - .5), WOOD, '', [-154], 0)
    for x in (-156.8, -151.9): W.box((x, 0, c - 1.9), (x + .3, 1.7, c - .6), WOODD, '-y+y')
    solid('Bench', (-157.4, 0, c - 2.), (-151, 1.95, c - .5))
    px, pz = -169.6, 27.8
    for x in (px - 1.7, px + 1.5): W.box((x, 0, pz - .8), (x + .2, 5.4, pz + .8), WOODD, '-y', [2, 4], 1)
    W.box((px - 1.9, 1.7, pz - .9), (px + 1.9, 1.9, pz + .9), WOOD, '')
    for s in (-1, 1): W.solid([[(px - 2.1, 6.1, pz), (px + 2.1, 6.1, pz), (px + 2.1, 5.3, pz + s * 1.3), (px - 2.1, 5.3, pz + s * 1.3)][::-s], [(px - 2.1, 5.98, pz), (px + 2.1, 5.98, pz), (px + 2.1, 5.18, pz + s * 1.3), (px - 2.1, 5.18, pz + s * 1.3)][::s]], V((px, 5.6, pz + s * .6)), [WOODL, WOODD]) if False else (quad(W, [(px - 2.1, 6.1, pz), (px + 2.1, 6.1, pz), (px + 2.1, 5.3, pz + s * 1.3), (px - 2.1, 5.3, pz + s * 1.3)], (0, 1, s * .5), WOODL), quad(W, [(px - 2.1, 5.98, pz), (px + 2.1, 5.98, pz), (px + 2.1, 5.18, pz + s * 1.3), (px - 2.1, 5.18, pz + s * 1.3)], (0, -1, -s * .5), WOODD))
    for x in (px - .85, px + .85): K.lathe((x, 1.9, pz), [(.4, 0), (.74, .5), (.78, .95), (.5, 1.35), (.38, 1.45), (.5, 1.65), (.36, 1.65), (.3, 1.4), (0, 1.4)], 10, [(176, 98, 66)] * 6 + [(120, 62, 44)] * 2)
    solid('Pots', (px - 1.8, 0, pz - .8), (px + 1.8, 5.4, pz + .8))
    A = ME('Things', 'ac'); put_at(A, (b + .4, 5.8 + 3.2, 24.5), -90); A.box((-1.5, 0, -1.), (1.5, 1.9, .3), (222, 222, 216), '+z'); A.lathe((-.4, .95, -1.03), [(.78, 0), (.78, .03), (.6, .03), (0, .03)], 10, [(120, 122, 122), (150, 152, 152), (86, 88, 90)], axis=(0, 0, -1)); home(A)


def carton(T, x, y, z, w, h, d, c=CARD):
    T.box((x - w / 2, y, z - d / 2), (x + w / 2, y + h, z + d / 2), c, '-y'); T.box((x - .16, y + h, z - d / 2), (x + .16, y + h + .055, z + d / 2), (214, 186, 140), '-y-z+z'); T.box((x - .16, y + h * .62, z - d / 2 - .055), (x + .16, y + h + .055, z - d / 2), (214, 186, 140), '+z-y')


def depot():
    x0, x1, z0, z1, E, RG, mz = -288., -224., 30., 60., 16., 21.6, 45.; Q = random.Random(8); hs = [(c - BW, FL, c + BW, 11.2) for c in BAY]
    face('Render', 'ext', 0, z0, -1, x0, x1, 0, 12.6, hs, DB); face('Render', 'ext', 0, z1, 1, x0, x1, 0, 7.5, (), DB); face('Render', 'ext', 2, x0, -1, z0, z1, 0, 7.5, (), DB); face('Render', 'ext', 2, x1, 1, z0, z1, 0, 7.5, (), DB)
    S = ME('Steel', 'sheet'); g = lambda s: E - 7.7 + (RG - E) * (1 - abs(s - 15.) / 15.)
    ribs(S, (x1, 12.6, z0 - .12), (-1, 0, 0), UP, 64., 40, lambda s: E - 12.6, -.14, GRN); ribs(S, (x0, 7.5, z1 + .12), (1, 0, 0), UP, 64., 40, lambda s: E - 7.5, -.14, GRN)
    for x, s in ((x0 - .12, -1), (x1 + .12, 1)): ribs(S, (x, 7.5, z0 if s < 0 else z1), (0, 0, -s), UP, 30., 20, lambda q: g(q) + .2, -.14, GRN)
    ME('Steel', 'trim').box((x0 - .2, 7.3, z1), (x1 + .2, 7.5, z1 + .3), mul(GRN, .7), '-z', [-256], 0)
    for x, s in ((x0, -1), (x1, 1)): ME('Steel', 'trim').box((min(x, x + s * .3), 7.3, z0), (max(x, x + s * .3), 7.5, z1), mul(GRN, .7), '-x' if s > 0 else '+x', [45], 2)
    ME('Steel', 'trim').box((x0 - .2, 12.4, z0 - .3), (x1 + .2, 12.6, z0), mul(GRN, .7), '+z', [-256], 0)
    T = ME('Steel', 'roof'); a, b, c, d = x0 - 1.2, x1 + 1.2, z0 - 1.6, z1 + 1.6; ey = E - (RG - E) * 1.6 / 15; sl = math.hypot(RG - ey, mz - c)
    ribs(T, (b, ey, c), (-1, 0, 0), (0, RG - ey, mz - c), b - a, 44, lambda s: sl, .17, ROOFG); ribs(T, (a, ey, d), (1, 0, 0), (0, RG - ey, mz - d), b - a, 44, lambda s: sl, .17, ROOFG)
    for p in (c, d): quad(T, [(a, ey - .12, p), (b, ey - .12, p), (b, RG - .12, mz), (a, RG - .12, mz)], (0, -1, 0), mul(ROOFG, .66)); quad(T, [(a, ey - .12, p), (b, ey - .12, p), (b, ey + .17, p), (a, ey + .17, p)], (0, 0, -1 if p == c else 1), mul(ROOFG, .8))
    for x, s in ((a, -1), (b, 1)):
        for p in (c, d): quad(T, [(x, ey - .12, p), (x, ey + .17, p), (x, RG + .17, mz), (x, RG - .12, mz)], (s, 0, 0), mul(ROOFG, .8))
    T.box((a - .05, RG + .03, mz - .6), (b + .05, RG + .3, mz + .6), mul(ROOFG, .9), '', [-256], 0)
    for x in (-271., -241.):                                              # turning roof vents
        T.cyl((x, RG + .3, mz), (x, RG + 1.3, mz), .7, 10, STEEL); T.lathe((x, RG + 1.3, mz), [(.75, 0), (1.15, .5), (1.05, 1.1), (.5, 1.5), (0, 1.55)], 10, [(176, 180, 180), (150, 154, 154), (176, 180, 180), (150, 154, 154)])
    # bays: rolled shutters, a shallow store behind with racks full of parcels
    G, W, K, C = ME('Steel', 'shutter'), ME('Render', 'store'), ME('Things', 'parcel'), ME('Concrete', 'store'); IN = (150, 146, 134)
    for i, (h, bx) in enumerate(zip(hs, BAY)):
        reveal('Render', 0, z0, z0 + 1.1, h, mul(CREAM, .88), sill=False); p, q = h[0], h[2]; zb = z0 + 9.
        G.box((p - .3, 10.3, z0 - .75), (q + .3, 12.1, z0), STEEL, '+z', [bx], 0)
        ys = [9.4 + .24 * k for k in range(5)]
        for k, (ya, yb) in enumerate(zip(ys, ys[1:])): za, zc = z0 + (.32, .5)[k % 2], z0 + (.5, .32)[k % 2]; G.face([(q, ya, za), (p, ya, za), (p, yb, zc), (q, yb, zc)], mul(STEEL, (1.04, .8)[k % 2]))
        G.box((p, 9.15, z0 + .25), (q, 9.4, z0 + .6), STEELD, '-x+x')
        quad(C, [(p, FL, z0), (q, FL, z0), (q, FL, zb), (p, FL, zb)], UP, CONC); quad(W, [(p, FL, zb), (q, FL, zb), (q, 11.2, zb), (p, 11.2, zb)], (0, 0, -1), IN); quad(W, [(p, 11.2, z0 + 1.1), (q, 11.2, z0 + 1.1), (q, 11.2, zb), (p, 11.2, zb)], -UP, mul(IN, .8))
        for x, s in ((p, 1), (q, -1)): quad(W, [(x, FL, z0 + 1.1), (x, FL, zb), (x, 11.2, zb), (x, 11.2, z0 + 1.1)], (s, 0, 0), mul(IN, .92))
        for x in (p + .3, bx, q - .3): G.box((x - .12, FL, zb - 2.75), (x + .12, 10.4, zb - 2.55), (70, 104, 140), '-y')
        for y in (FL + 1.6, FL + 4.2, FL + 6.8):
            G.box((p + .1, y, zb - 2.6), (q - .1, y + .2, zb), (200, 120, 60), '-x+x+z', [bx], 0); x = p + .5
            while x < q - 1.6:
                w = Q.uniform(1.1, 2.1); hh = Q.uniform(.9, 1.9)
                if Q.random() < .86: carton(K, x + w / 2, y + .2, zb - 1.3, w, hh, 1.8, mul(CARD, Q.uniform(.86, 1.08)))
                x += w + Q.uniform(.12, .5)
        solid('Rack', (p, 0, zb - 2.6), (q, 11.2, zb + .4))
    # the loading platform: bumpers, a yellow edge, steps on the viewer's left
    px0, px1, pz = -289., -223., 20.; P_ = ME('Concrete', 'dock')
    P_.panel((px0, FL, pz), (0, 0, 1), (1, 0, 0), (z0 - pz, px1 - px0), lambda a, b: YELL if a < .7 else CONCL, [[(.7, 0), (.7, px1 - px0)]], [(3.3, k * 6.6) for k in range(1, 10)] + [(8.6, k * 6.6) for k in range(1, 10)])
    f = ME('Concrete', 'dock'); f.panel((px1, 0, pz), (-1, 0, 0), UP, (px1 - px0, FL), lambda a, b: CONC, [], [(k * 6.6, 1.2) for k in range(1, 10)])
    for x, s in ((px0, -1), (px1, 1)): quad(f, [(x, 0, pz), (x, 0, z0), (x, FL, z0), (x, FL, pz)], (s, 0, 0), CONC)
    B = ME('Things', 'bumper')
    for c_ in BAY:
        for s in (-3.6, 3.6): B.box((c_ + s - 1.1, .9, pz - .5), (c_ + s + 1.1, 1.8, pz), BLACK, '+z')
    for k in range(3): P_.box((px1, 0, 24. ), (px1 + 1.2 * (3 - k), .8 * k + .6, 29.), CONCL, '-y-x') if k == 2 else P_.box((px1 + 1.2 * (2 - k), 0, 24.), (px1 + 1.2 * (3 - k), .6 + .6 * k, 29.), CONCL, '-y')
    P_ = None
    solid('Dock', (px0, 0, pz), (px1, FL, z0 + 6.4))
    for k in range(3): solid('Step', (px1 + 1.2 * (2 - k), 0, 24.), (px1 + 1.2 * (3 - k), .6 + .6 * k, 29.))
    # the flat roof over the platform, held by thin struts; the board stands on its edge
    N = ME('Steel', 'awning'); N.box((x0 - .6, 13., 18.6), (x1 + .6, 13.35, z0 - .3), ROOFG, '', spread(x0, x1, 9)[1:-1], 0)
    for x in (-287., -266., -246., -225.): N.box((x - .16, 12.6, 19.), (x + .16, 13., z0 - .3), STEELD, '+y'); N.cyl((x, 12.7, 20.), (x, 9.6, z0 - .2), .11, 4, STEELD, phase=.78)
    O = ME('Render', 'board'); O.box((-271., 13.9, 18.7), (-241., 17.1, 19.1), GRN, '', [-263, -256, -249], 0); F = ME('Steel', 'frame')
    for y in (13.7, 17.1): F.box((-271.2, y, 18.6), (-240.8, y + .2, 19.2), WHITE, '', [-256], 0)
    for x in (-266., -246.): F.box((x - .15, 13.35, 19.2), (x + .15, 16.4, 19.5), STEELD, '-y')
    mark('Depot', (-256, 15.5, 18.62), (0, 0, -1)); mark('DepotLight', (-256, 11.4, 25))
    # parcels on pallets, a hand trolley
    W2 = ME('Wood', 'pallet')
    for x, z, n in ((-246., 25.6, 5), (-266.4, 26., 4), (-283., 25.4, 3)):
        for k in range(3): W2.box((x - 2., FL, z - 1.6 + k * 1.4), (x + 2., FL + .3, z - 1.2 + k * 1.4), WOODD, '-y+y')
        for k in range(4): W2.box((x - 2., FL + .3, z - 1.7 + k * .92), (x + 2., FL + .45, z - 1.05 + k * .92), WOODL, '-y')
        for k, (a_, b_, y_) in enumerate(((-.95, -.8, 0), (.95, -.75, 0), (0, .85, 0), (-.7, -.4, 1.5), (1.02, .1, 1.56))[:n]): carton(K, x + a_, FL + .45 + y_ + (.05 if y_ else 0), z + b_, 1.7, 1.45, 1.5, mul(CARD, .9 + .05 * k))
        solid('Pallet', (x - 2., FL, z - 1.7), (x + 2., FL + (3.4 if n > 3 else 2.), z + 1.7))
    t = ME('Things', 'trolley'); tx, tz = -230.4, 27.4
    for s in (-.7, .7): t.cyl((tx + s, FL + .3, tz), (tx + s, FL + 4.4, tz + .9), .09, 5, (190, 60, 46)); t.cyl((tx + s - .12, FL + .4, tz + .4), (tx + s + .12, FL + .4, tz + .4), .4, 9, DARK, '-+')
    for y in (1.4, 2.6, 3.8): t.box((tx - .7, FL + y, tz + y * .22 - .1), (tx + .7, FL + y + .14, tz + y * .22 + .04), (190, 60, 46), '-x+x')
    t.box((tx - .9, FL + .08, tz - 1.2), (tx + .9, FL + .2, tz + .1), (120, 124, 126), '-y'); carton(K, tx, FL + .25, tz - .55, 1.5, 1.3, 1.1)
    wallbox('Depot', 0, z0, 1.1, x0, x1, 0, E, hs); solid('DepotBack', (x0 + .2, 0, z0 + 9.4), (x1 - .2, E, z1 - .2)); wallbox('Depot', 2, x0, 1.2, z0 + 1, z0 + 9.6, 0, E); wallbox('Depot', 2, x1 - 1.2, 1.2, z0 + 1, z0 + 9.6, 0, E)


def build(): ground(); taxi(); depot()

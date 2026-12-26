"""Bits: the pieces the game moves, each round its own origin (sheet/inside_sheet.jpg 3, 4, 5, 7; parts_sheet.jpg 6).
CellDoor / Gate / YardGate: middle of the foot at 0, seen from -Z. CamHead / LampHead: the turning point at 0, looks to -Z.
Truck: middle of the ground under the box at 0, drives to -Z, back doors at +Z."""
from base import *
GRID = {}


def bardoor(name, w, h, n, col, lock, rails=(.0, .36, .7), wheels=False):
    m = ME(name, 'frame'); x = w / 2; light = mul(col, 1.16)
    for s in (-1, 1): m.box((min(s * x, s * (x - .28)), 0, -.15), (max(s * x, s * (x - .28)), h, .15), light, cuts=[1.2], axis=1)
    for f in rails: m.box((-x + .28, f * h, -.13), (x - .28, f * h + .26, .13), light, '-x+x')
    m.box((-x + .28, h - .28, -.13), (x - .28, h, .13), light, '-x+x')
    for i in range(1, n): q = -x + w * i / n; m.cyl((q, .2, 0), (q, h - .2, 0), .1, 5, col, phase=.3)
    m.tag = 'lock'; a = x - 1.3 if lock > 0 else -x + .1
    m.box((a, h * .38, -.3), (a + 1.2, h * .38 + 1.3, .3), STEELD); m.box((a + .4, h * .38 + .35, -.36), (a + .8, h * .38 + .95, -.3), (196, 176, 110), '+z'); m.box((a + .4, h * .38 + .35, .3), (a + .8, h * .38 + .95, .36), (196, 176, 110), '-z')
    if wheels:
        for q in (-x + 1.6, x - 1.6): m.cyl((q, .34, -.22), (q, .34, .22), .34, 10, DARK, '-+')
    else: m.box((-x - .2, h, -.2), (x + .2, h + .2, .2), STEELD)
    return m


def camera():
    a = ME('CamArm', 'arm'); w, d = (222, 224, 222), (150, 154, 156)
    a.box((-.5, -.75, 1.35), (.5, .75, 1.5), w); a.prism([(-.35, 1.35), (.1, 1.35), (-.1, .1), (-.35, .1)], 0, -.16, .16, w); a.cyl((0, -.3, .1), (0, -.05, .1), .2, 8, d, '-+')
    m = ME('CamHead', 'head'); m.prism([(-.42, 0.), (.42, 0.), (.42, .72), (0, .92), (-.42, .72)], 2, -1.5, .8, w); m.prism([(-.52, .62), (0, .94), (.52, .62), (.52, .72), (0, 1.05), (-.52, .72)][::-1], 2, -1.95, .5, d) if False else None
    for s in (-1, 1): m.solid([[(0, .96, -1.95), (0, .96, .6), (s * .56, .7, .6), (s * .56, .7, -1.95)], [(0, 1.04, -1.95), (0, 1.04, .6), (s * .56, .78, .6), (s * .56, .78, -1.95)], [(s * .56, .7, -1.95), (s * .56, .7, .6), (s * .56, .78, .6), (s * .56, .78, -1.95)], [(0, .96, -1.95), (0, 1.04, -1.95), (s * .56, .78, -1.95), (s * .56, .7, -1.95)], [(0, .96, .6), (0, 1.04, .6), (s * .56, .78, .6), (s * .56, .7, .6)]], (s * .28, .87, -.7), d)
    m.lathe((0, .38, -1.5), [(.36, 0), (.36, .12), (.27, .14), (0, .06)], 10, [DARK, (70, 72, 76), (24, 30, 44)], axis=(0, 0, -1))
    e = ME('CamEye', 'eye'); e.box((.2, .62, -1.56), (.34, .74, -1.5), (255, 60, 50), '+z')


def lamp():
    m = ME('LampHead', 'lamp'); m.lathe((0, 0, .9), [(0, 0), (.7, .1), (1.05, .7), (1.15, 1.6), (1.22, 1.65), (1.22, 1.95), (1.05, 1.95), (1.0, 1.7), (0, 1.62)], 14, [DARK, DARK, DARK, (120, 124, 126), (120, 124, 126), (120, 124, 126), DARK, (60, 60, 60)], axis=(0, 0, -1))
    for s in (-1, 1): m.box((min(s * 1.3, s * 1.16), -1.2, -.2), (max(s * 1.3, s * 1.16), .2, .2), (96, 100, 104))
    m.box((-1.3, -1.35, -.25), (1.3, -1.2, .25), (96, 100, 104))
    g = ME('LampGlass', 'glow'); g.lathe((0, 0, -.8), [(1.0, 0), (0, .12)], 14, (255, 246, 214), axis=(0, 0, -1))


def truck():
    T = ME('Truck', 'body'); w = 3.6; W, B, D_, G = (236, 236, 230), (44, 104, 150), (52, 54, 58), (150, 156, 158)
    fl, top, z0, z1 = 2.1, 10.2, -6., 7.                                  # the box: inside you stand on fl
    for s in (-1, 1):                                                     # sides with the stripe, the skin inside is grey
        x = s * w; L = [[(0, 2.2), (z1 - z0, 2.2)], [(0, 3.1), (z1 - z0, 3.1)]]; pts = [(a, b) for a in spread(0, z1 - z0, 4) for b in spread(0, top - fl, 4, (.6,)) + [2.2, 3.1]]
        o, u = ((x, fl, z0), (0, 0, 1)) if s < 0 else ((x, fl, z1), (0, 0, -1)); T.panel(o, u, UP, (z1 - z0, top - fl), lambda a, b: B if 2.2 < b < 3.1 else W, L, pts)
        x = s * (w - .15); o, u = ((x, fl, z1), (0, 0, -1)) if s < 0 else ((x, fl, z0), (0, 0, 1)); T.panel(o, u, UP, (z1 - z0, top - fl - .15), lambda a, b: G, [], pts)
        quad(T, [(s * w, fl, z1), (s * (w - .15), fl, z1), (s * (w - .15), top, z1), (s * w, top, z1)], (0, 0, 1), G)
        for z in (z0, z1): T.box((min(s * w, s * (w + .06)), fl, z - (.2 if z > 0 else 0)), (max(s * w, s * (w + .06)), top, z + (.2 if z < 0 else 0)), G, '-x' if s > 0 else '+x')
    quad(T, [(-w, top, z0), (w, top, z0), (w, top, z1), (-w, top, z1)], UP, W); quad(T, [(-w + .15, top - .15, z0), (w - .15, top - .15, z0), (w - .15, top - .15, z1), (-w + .15, top - .15, z1)], -UP, G)
    quad(T, [(-w, fl, z0), (w, fl, z0), (w, top, z0), (-w, top, z0)], (0, 0, -1), W); quad(T, [(-w + .15, fl, z0 + .15), (w - .15, fl, z0 + .15), (w - .15, top, z0 + .15), (-w + .15, top, z0 + .15)], (0, 0, 1), G)
    quad(T, [(-w, fl, z0), (w, fl, z0), (w, fl, z1), (-w, fl, z1)], UP, (142, 112, 82)); T.box((-w, fl - .3, z0), (w, fl - .02, z1), D_, '+y'); quad(T, [(-w + .15, top - .15, z1), (w - .15, top - .15, z1), (w - .15, top, z1), (-w + .15, top, z1)], (0, 0, 1), G)
    # two boxes of vegetables at the front end leave room to stand
    for x, y in ((-2.4, fl), (.2, fl), (-1.2, fl + 1.88)):
        T.box((x, y, z0 + .3), (x + 2.1, y + 1.8, z0 + 2.3), (170, 122, 78), '-y', [x + 1.], 0); T.box((x - .06, y + .6, z0 + .24), (x + 2.16, y + 1., z0 + 2.36), (198, 150, 100), '-y+y')
    # cab: a side outline pushed across, windows as dark inlays
    cw = 3.35; c0, c1 = -12.2, -6.35; prof = [(1.5, c0 + .1), (1.5, c1), (8.1, c1), (8.1, c0 + 1.9), (4.9, c0 + .25), (4.4, c0)]
    T.tag = 'cab'; T.prism(prof, 0, -cw, cw, W, cuts=[0], cols=[D_, W, mul(W, .98), W, W, W])
    T.box((-cw - .03, 3.1, c0 - .02), (cw + .03, 3.7, c1), B, '-y+y+z') if False else None
    n = V((0, c0 + 1.9 - (c0 + .25), -(8.1 - 4.9))); n = V((0, 1.65, -3.2)).normalized(); a, b = V((0, 4.95, c0 + .28)), V((0, 8., c0 + 1.85)); e = n * .07
    quad(T, [a.lerp(b, .1) + V((-cw + .35, 0, 0)) + e, a.lerp(b, .1) + V((cw - .35, 0, 0)) + e, a.lerp(b, .92) + V((cw - .55, 0, 0)) + e, a.lerp(b, .92) + V((-cw + .55, 0, 0)) + e], n, (36, 48, 58))
    for s in (-1, 1):
        x = s * (cw + .06); quad(T, [(x, 5., c0 + 1.), (x, 5., c1 - 1.7), (x, 7.6, c1 - 1.7), (x, 7.6, c0 + 2.2)], (s, 0, 0), (36, 48, 58)); quad(T, [(x, 3.1, c0 + .25), (x, 3.1, c1), (x, 3.8, c1), (x, 3.8, c0 + .12)], (s, 0, 0), B)
        for q in ([(x, 1.7, c1 - 1.55), (x, 7.8, c1 - 1.55), (x, 7.8, c1 - 1.48), (x, 1.7, c1 - 1.48)], [(x, 4.4, c1 - 2.6), (x, 4.6, c1 - 2.6), (x, 4.6, c1 - 1.9), (x, 4.4, c1 - 1.9)]): quad(T, [(a + s * .07, b, c) for a, b, c in q], (s, 0, 0), D_)
        T.box((min(s * 3.4, s * 4.1), 5.6, c0 + .9), (max(s * 3.4, s * 4.1), 7., c0 + 1.15), D_)
        T.box((min(s * 1.5, s * 2.9), 2.9, c0 - .08), (max(s * 1.5, s * 2.9), 3.7, c0 + .06), (238, 236, 220), '+z'); T.box((min(s * 2.95, s * 3.3), 2.9, c0 - .06), (max(s * 2.95, s * 3.3), 3.7, c0 + .06), (226, 146, 50), '+z')
        T.box((min(s * 2.5, s * 3.5), 1.7, z1), (max(s * 2.5, s * 3.5), 2.05, z1 + .12), (190, 40, 36), '-z')
        for z in (-9.6, 3.6):                                             # wheels
            T.tag = 'wheel'; x0 = s * 2.5; x1 = s * 3.5; r = 1.5; T.cyl((min(x0, x1), r, z), (max(x0, x1), r, z), r, 14, (44, 44, 46), '-+'); T.lathe((x1 + s * .0, r, z), [(.85, .02), (.7, .06), (.3, .04), (0, .1)], 10, [(176, 180, 182), (130, 134, 136), (176, 180, 182)], axis=(s, 0, 0))
        T.tag = 'frame'; T.box((min(s * 1., s * 1.4), 1.3, c1), (max(s * 1., s * 1.4), fl - .3, z1), D_, '+y-z'); T.box((min(s * 2.2, s * 3.3), .9, -4.2), (max(s * 2.2, s * 3.3), 1.75, .6), G)
    T.box((-3.4, 1.2, c0 - .35), (3.4, 2.1, c0 + .15), G, '', [0], 0); T.box((-1.4, 3., c0 - .04), (1.4, 3.6, c0 + .05), D_, '+z'); T.box((-3.5, 1.2, z1 - .3), (3.5, 1.6, z1 + .3), D_, '', [0], 0)
    for name, s in (('TruckDoorL', 1), ('TruckDoorR', -1)):                # hinge at the origin, shut = the leaf runs to the middle
        m = ME(name, 'door'); x1 = -s * (w - .03); lo, hi = (min(0, x1), 0, 0), (max(0, x1), top - fl, .18); m.box(lo, hi, W, '', [x1 / 2], 0); L = (lo[0] + .1, 2.2, .18), (hi[0] - .1, 3.1, .24); m.box(L[0], L[1], B, '-z')
        for q in (.3, .8): m.cyl((x1 * q, .2, .3), (x1 * q, top - fl - .2, .3), .07, 5, STEELD, '+')
        m.box((min(x1 * .8 - .3, x1 * .8 + .3), 3.4, .3), (max(x1 * .8 - .3, x1 * .8 + .3), 3.6, .44), DARK)


OFF = dict(CellDoor=(-22, 0, 0), Gate=(-12, 0, 0), YardGate=(6, 0, 0), CamArm=(-26, 14, 0), CamHead=(-26, 14, 0), CamEye=(-26, 14, 0), LampHead=(-18, 15, 0), LampGlass=(-18, 15, 0), Truck=(34, 0, 2), TruckDoorL=(34 + 3.6, 2.1, 9.06), TruckDoorR=(34 - 3.6, 2.1, 9.06))


def build():
    bardoor('CellDoor', 5.3, 8.7, 6, (112, 114, 116), 1); bardoor('Gate', 9.3, 9.4, 10, (74, 122, 100), 1); bardoor('YardGate', 25.2, 12.6, 26, (112, 116, 120), -1, (.02, .33, .66), wheels=True)
    camera(); lamp(); truck()

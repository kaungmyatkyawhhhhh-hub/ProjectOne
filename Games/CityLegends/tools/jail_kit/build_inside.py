"""Inside: lobby, back hall, garage, cells, corridor, yard things (sheet/inside_sheet.jpg). Floor of the station and the cells: y .4; garage and yard: y 0."""
import math
from base import *
from build_shell import CELLZ, BAYS, BH

F0, CE = .4, 12.4
LB = ((4.0, BLUE), (4.16, (206, 190, 150)), (999, PLAST)); CB = ((4.0, GREEN), (999, PLAST)); GB = ((3.2, (150, 156, 156)), (999, (206, 204, 196)))
SK = (126, 122, 112)


def inner(ax, at, side, a, b, holes=(), bands=LB, y0=F0, y1=CE, step=8.): face('InWalls', 'in', ax, at, side, a, b, y0, y1, holes, bands, step=step)


def skirt(ax, at, side, a, b, c=SK):
    m = ME('InWalls', 'skirt'); t = at + side * .1; f = lambda s, y, q: (s, y, q) if ax == 0 else (q, y, s); n = (0, 0, side) if ax == 0 else (side, 0, 0)
    quad(m, [f(a, F0, t), f(b, F0, t), f(b, F0 + .45, t), f(a, F0 + .45, t)], n, c); e = .11 if ax else 0.; quad(m, [f(a + e, F0 + .45, t), f(b - e, F0 + .45, t), f(b - e, F0 + .45, at), f(a + e, F0 + .45, at)], UP, mul(c, 1.2))


def rooms():
    door = (-17., F0, -7., 10.); w1, w2 = (-41.5, 5.2, -30.5, 11.), (6.5, 5.2, 17.5, 11.)
    # front wall inside: locker room, lobby
    inner(0, 57.2, 1, -46.8, -34., [w1]); inner(0, 57.2, 1, -32.8, 22.8, [door, w2]); reveal('InWalls', 0, 57.1, 57.2, door, PLAST, sill=False)
    arch = (62., F0, 70., 9.4)                                          # locker room <-> lobby
    inner(2, -34., -1, 57.2, 98.8, [arch], step=9); inner(2, -32.8, 1, 57.2, 83.6, [arch]); reveal('InWalls', 2, -34., -32.8, arch, PLAST, sill=False)
    gd = (72., F0, 78., 9.)                                             # garage <-> locker room
    inner(2, -46.8, 1, 57.2, 98.8, [gd], step=9); reveal('InWalls', 2, -48., -46.8, gd, PLAST, sill=False)
    inner(0, 98.8, -1, -46.8, -34.)
    inner(2, 22.8, -1, 57.2, 83.6)
    g2 = (8., F0, 17., 10.)                                             # back hall <-> lobby (gate 2)
    inner(0, 83.6, -1, -32.8, 22.8, [g2]); inner(0, 84.8, 1, -32.8, 22.8, [g2]); reveal('InWalls', 0, 83.6, 84.8, g2, PLAST, sill=False)
    g1 = (-31., F0, -22., 10.)                                          # cells <-> back hall (gate 1)
    inner(0, 98.8, -1, -32.8, 22.8, [g1]); reveal('InWalls', 0, 98.8, 100., g1, PLAST, sill=False)
    inner(2, -32.8, 1, 84.8, 98.8); inner(2, 22.8, -1, 84.8, 98.8)
    for a in ((0, 57.2, 1, -32.8, -17.), (0, 57.2, 1, -7., 22.8), (2, -32.8, 1, 57.2, 62.), (2, -32.8, 1, 70., 83.6), (2, 22.8, -1, 57.2, 83.6), (0, 83.6, -1, -32.8, 8.), (0, 83.6, -1, 17., 22.8), (0, 84.8, 1, -32.8, 8.), (0, 84.8, 1, 17., 22.8), (0, 98.8, -1, -32.8, -31.), (0, 98.8, -1, -22., 22.8), (2, -32.8, 1, 84.8, 98.8), (2, 22.8, -1, 84.8, 98.8), (0, 57.2, 1, -46.8, -34.), (0, 98.8, -1, -46.8, -34.), (2, -34., -1, 57.2, 62.), (2, -34., -1, 70., 98.8), (2, -46.8, 1, 57.2, 72.), (2, -46.8, 1, 78., 98.8)): skirt(*a)
    for n, a in (('PartA', (2, -34., 1.2, 57.2, 98.8, 0, CE, [(62., 0, 70., 9.4)])), ('PartB', (0, 83.6, 1.2, -32.8, 22.8, 0, CE, [(8., 0, 17., 10.)]))): wallbox(n, *a, inset=.13)
    W = (232, 230, 222)
    flat('Lobby', 'floor', -32.8, 22.8, 57.2, 83.6, F0, 1, (226, 224, 214), step=6); flat('InFloor', 'floor', -32.8, 22.8, 84.8, 98.8, F0, 1, (186, 180, 168), step=7); flat('InFloor', 'floor', -46.8, -34., 57.2, 98.8, F0, 1, (186, 180, 168), step=7)
    m = ME('InFloor', 'floor')
    for x0, x1, z0, z1 in ((-34., -32.8, 62., 70.), (-48., -46.8, 72., 78.), (8., 17., 83.6, 84.8), (-31., -22., 98.8, 100.), (-17., -7., 56., 57.2), (-19.2, -18., 102.6, 109.2)): quad(m, [(x0, F0, z0), (x1, F0, z0), (x1, F0, z1), (x0, F0, z1)], UP, (150, 146, 136))
    for x0, x1, z0, z1 in ((-32.8, 22.8, 57.2, 83.6), (-32.8, 22.8, 84.8, 98.8), (-46.8, -34., 57.2, 98.8)): flat('Ceiling', 'ceil', x0, x1, z0, z1, CE, -1, W, step=9)
    solid('Floor', (-48, -1, 56), (24, F0, 100)); solid('Floor', (-48, -1, 100), (-18, F0, 152)); solid('Ceil', (-47, CE, 57), (23, 13.1, 99.5))
    # small step at the garage door and the yard door
    C = ME('Concrete', 'step'); C.box((-49.6, 0, 71.6), (-48., .4, 78.4), CONCL, '-y+x'); C.box((-18., 0, 102.2), (-16.4, .4, 109.6), CONCL, '-y-x'); solid('Step', (-49.6, -1, 71.6), (-48, .4, 78.4)); solid('Step', (-18, -1, 102.2), (-16.4, .4, 109.6))


def garage():
    x0, x1, z0, z1 = -94.8, -48., 61.2, 94.8; hs = [(c - BH, -.01, c + BH, 10.4) for c in BAYS]
    face('InWalls', 'in', 0, z0, 1, x0, x1, 0, 12.4, hs, GB); face('InWalls', 'in', 0, z1, -1, x0, x1, 0, 12.4, (), GB); face('InWalls', 'in', 2, x0, 1, z0, z1, 0, 12.4, [(66.5, 7.6, 73.5, 11.), (82.5, 7.6, 89.5, 11.)], GB)
    face('InWalls', 'in', 2, x1, -1, z0, z1, 0, 12.4, [(72., -.01, 78., 9.)], GB)
    for c in (70., 86.): reveal('InWalls', 2, x0 - .55, x0, (c - 3.5, 7.6, c + 3.5, 11.), PLAST); quad(ME('InGlassDark', 'glass'), [(x0 - .55, 7.6, c - 3.5), (x0 - .55, 7.6, c + 3.5), (x0 - .55, 11., c + 3.5), (x0 - .55, 11., c - 3.5)], (1, 0, 0), (96, 122, 134))
    flat('InFloor', 'floor', -96., x1, 60., z1, 0, 1, (164, 160, 152), step=7); flat('Ceiling', 'ceil', x0, x1, z0, z1, 12.4, -1, (214, 212, 204), step=9)
    m = ME('Lines', 'line')
    for c in BAYS:
        for s in (-1, 1): quad(m, [(c + s * 5.8 - .2, .06, 63), (c + s * 5.8 + .2, .06, 63), (c + s * 5.8 + .2, .06, 86), (c + s * 5.8 - .2, .06, 86)], UP, YELL)
        quad(m, [(c - 6., .06, 86), (c + 6., .06, 86), (c + 6., .06, 86.4), (c - 6., .06, 86.4)], UP, YELL)
    for c in (-80., -64.):                                              # beams
        ME('Ceiling', 'beam').box((c - .6, 11.5, z0), (c + .6, 12.4, z1), (196, 194, 186), '+y-z+z', [70, 78, 86], 2)
    T = ME('Things', 'garage'); W = ME('Wood', 'garage')
    for x, z, n in ((-92.6, 92.4, 4), (-89.2, 92.8, 2)):                  # tyres
        for i in range(n): T.lathe((x, .02 + i * 1.05, z), [(.95, .1), (1.45, 0), (1.7, .3), (1.7, .72), (1.45, 1.02), (.95, .92), (.95, .1)], 12, (48, 48, 50))
    T.box((-84.5, 0, 92.2), (-79., 5.2, 94.6), (164, 52, 44), '-y+z', [1, 4], 1)       # the red tool cupboard
    for y in (.6, 1.9, 3.2): T.box((-84.2, y, 92.05), (-79.3, y + 1.1, 92.2), (188, 62, 52), '+z'); T.box((-82.6, y + .7, 91.95), (-80.9, y + .85, 92.05), STEEL, '+z')
    solid('Tools', (-84.4, 0, 92.3), (-79.1, 5.1, 94.8)); solid('Tyres', (-94, 0, 91), (-87.6, 2.5, 94.8))
    W.box((-74., 3.0, 91.8), (-58., 3.4, 94.7), WOOD, cuts=[-70, -66, -62], axis=0)                              # workbench
    for x in (-73.6, -66.2, -58.8): W.box((x - .2, 0, 92.), (x + .2, 3., 92.4), WOODD, '-y+y'); W.box((x - .2, 0, 94.), (x + .2, 3., 94.4), WOODD, '-y+y')
    W.box((-73.5, .8, 92.1), (-58.9, 1., 94.33), WOODD); solid('Bench', (-73.9, 0, 91.9), (-58.1, 3.4, 94.7))
    W.box((-73., 5.2, 94.6), (-59., 8.6, 94.8), WOODL, '+z', [-68, -64], 0)                                     # tool board
    for i in range(9): x = -72.2 + i * 1.55; T.box((x, 5.7 + (i % 3) * .3, 94.42), (x + .22, 7.9, 94.6), (STEEL, RED, STEELD)[i % 3], '+z'); T.box((x - .22, 7.4, 94.34), (x + .44, 7.95, 94.6), STEELD, '+z')
    for x, c in ((-71.5, (52, 104, 76)), (-70.2, (52, 104, 76)), (-62., RED)): T.box((x, 3.4, 92.8), (x + 1., 4.8, 94.2), c, '-y'); T.box((x + .3, 4.8, 93.2), (x + .7, 5., 93.8), DARK, '-y')
    for z in (66., 69.):                                                # cones by the wall
        T.box((-94.4, 0, z - .7), (-93., .15, z + .7), (206, 92, 40), '-y'); T.cyl((-93.7, .15, z), (-93.7, 2.3, z), .5, 7, (222, 100, 42), '+', [.45, .7], .1)


def bars(ax, at, a, b, y0, y1, gap=.95, r=.11, holes=()):
    """Upright bars from a to b with rails. holes: (a0, a1, top) free below top."""
    B = ME('Bars', 'bar'); pt = (lambda s, y, t=0: (s, y, at + t)) if ax == 0 else (lambda s, y, t=0: (at + t, y, s)); n = round((b - a) / gap)
    def rail(p, q, y, h=.24, d=.14):
        lo, hi = pt(p, y, -d), pt(q, y + h, d); B.box([min(i, j) for i, j in zip(lo, hi)], [max(i, j) for i, j in zip(lo, hi)], (126, 128, 128))
    for i in range(1, n):
        s = a + (b - a) * i / n; h = next((h for h in holes if h[0] - .3 < s < h[1] + .3), None); y = h[2] + .2 if h else y0
        B.cyl(pt(s, y), pt(s, y1), r, 5, (112, 114, 116), phase=.3)
    st = a
    for p, q, top in sorted(holes):
        for y in (y0, 3.4, 6.4): rail(st, p, y)
        for s in (p, q):
            lo, hi = pt(s - .16, y0, -.2), pt(s + .16, y1, .2); B.box([min(i, j) for i, j in zip(lo, hi)], [max(i, j) for i, j in zip(lo, hi)], (126, 128, 128), '-y+y')
        rail(p + .16, q - .16, top); st = q
    for y in (y0, 3.4, 6.4): rail(st, b, y)
    rail(a, b, y1 - .26)


def digit(m, n, p, u, h, col):
    """1 to 4 painted with a brush: round where a number is round (27 Dec: the 2 of straight strokes read as a Z)."""
    def arc(cx, cy, rx, ry, a, b, k): return [(cx + rx * math.cos(math.radians(a + (b - a) * i / k)), cy + ry * math.sin(math.radians(a + (b - a) * i / k))) for i in range(k + 1)]
    S = {1: [[(.52, 0), (.52, 1)], [(.22, .74), (.52, .97)]], 2: [arc(.47, .69, .36, .3, 165, -38, 9) + [(.13, .06)], [(.08, .06), (.88, .06)]], 3: [arc(.44, .75, .33, .24, 150, -82, 8), arc(.44, .27, .4, .26, 85, -150, 9)], 4: [[(.68, 0), (.68, 1)], [(.68, .98), (.1, .32)], [(.04, .32), (.95, .32)]]}[n]
    p, u = V(p), V(u); f = u.cross(UP)
    for j, line in enumerate(S):
        q = [p + u * a * h * .7 + UP * b * h + f * .06 * j for a, b in line]; L, R = [], []
        for i, c in enumerate(q):
            d = [(q[k + 1] - q[k]).normalized() for k in (i - 1, i) if 0 <= k < len(q) - 1]; k = (d[0] + d[-1]).normalized(); w = f.cross(k).normalized() * h * .075 / max(.5, k.dot(d[0])); L.append(c + w); R.append(c - w)
        for i in range(len(q) - 1): quad(m, [L[i], L[i + 1], R[i + 1], R[i]], f, col)


def cells():
    xw, xb, xc, xe = -46.8, -32.6, -32.2, -19.2; zs = [100.] + [(a + b) / 2 for a, b in zip(CELLZ, CELLZ[1:])] + [150.8]; t = .4
    wins = [(c - 2.7, 4.9, c + 2.7, 8.9) for c in CELLZ]
    inner(2, xw, 1, 100., 150.8, wins, CB); inner(0, 150.8, -1, xw, xe, (), CB); yd = (102.6, F0, 109.2, 9.4); inner(2, xe, -1, 100., 150.8, [yd], CB)
    g1 = (-31., F0, -22., 10.); inner(0, 100., 1, xw, xe, [g1], CB)
    for z in zs[1:-1]:
        inner(0, z - t, -1, xw, xb, (), CB); inner(0, z + t, 1, xw, xb, (), CB); m = ME('InWalls', 'end'); quad(m, [(xb, F0, z - t), (xb, F0, z + t), (xb, CE, z + t), (xb, CE, z - t)], (1, 0, 0), mul(PLAST, .9)); solid('Part', (xw - .2, 0, z - t + .1), (xb - .05, CE + .3, z + t - .1))
    flat('InFloor', 'floor', xw, xe, 100., 150.8, F0, 1, (176, 172, 162), step=6); flat('Ceiling', 'ceil', xw, xe, 100., 150.8, CE, -1, (222, 220, 210), step=7)
    T, W, H = ME('Things', 'cell'), ME('Wood', 'cell'), ME('InWalls', 'bunk'); L = ME('Lines', 'line')
    for i, c in enumerate(CELLZ):
        z0, z1 = zs[i] + (t if i else 0), zs[i + 1] - (t if i < 3 else 0); dz = c + 1.   # the door: dz-2.6 .. dz+2.6
        bars(2, xb, z0, z1, F0, CE, holes=[(dz - 2.6, dz + 2.6, 9.2)])
        solid('Bars', (xb - .12, 0, z0), (xb + .12, CE, dz - 2.7), glass=True); solid('Bars', (xb - .12, 0, dz + 2.7), (xb + .12, CE, z1), glass=True); solid('Bars', (xb - .12, 9.2, dz - 2.7), (xb + .12, CE, dz + 2.7), glass=True)
        mark('CellDoor%d' % (i + 1), (xb + .42, F0, dz)); mark('Cell%d' % (i + 1), (-39., F0, c + .6), (1, 0, 0))
        # bunk along the wall between two cells, with a thin striped mattress
        b = z1; T.tag = 'bunk'; H.box((xw, 1.5, b - 3.1), (xw + 8.4, 2.1, b), CONC, '-x+z', [xw + 2, xw + 5], 0)
        for x in (xw + .3, xw + 7.2): H.box((x, F0, b - 2.9), (x + .8, 1.5, b), CONCD, '-y+y+z')
        for k in range(7): x = xw + .3 + k * 1.1; T.box((x, 2.1, b - 2.9), (x + 1.1, 2.4, b - .25), ((214, 208, 192), (104, 132, 158))[k % 2], '-y' + ('' if k == 0 else '-x') + ('' if k == 6 else '+x'))
        T.box((xw + .5, 2.4, b - 2.6), (xw + 1.9, 2.75, b - .5), (232, 228, 214), '-y'); solid('Bunk', (xw, 0, b - 3.), (xw + 8.3, 2.3, b))
        # clay water pot on its stand, a cup
        px, pz = xw + 1.4, z0 + 1.6
        for a in (-1, 1): W.box((px + a * .8 - .15, F0, pz - .8), (px + a * .8 + .15, 1.5, pz + .8), WOODD, '-y+y')
        W.box((px - 1.05, 1.5, pz - .9), (px + 1.05, 1.7, pz + .9), WOOD); T.lathe((px, 1.7, pz), [(.45, 0), (.85, .5), (.9, .95), (.55, 1.4), (.42, 1.5), (.55, 1.7), (.4, 1.7), (.32, 1.45), (0, 1.45)], 10, [(176, 98, 66)] * 6 + [(120, 62, 44)] * 2)
        T.lathe((px + 1.7, F0, pz - .2), [(.22, 0), (.26, .5), (.2, .5), (.18, .1), (0, .1)], 7, [(224, 226, 224), (70, 92, 130), (200, 204, 204), (200, 204, 204)])
        # days counted on the wall, the cell's number over its door
        s = xw + 9.4
        for g in range(2 + i % 2):
            for k in range(4): quad(L, [(s + k * .22, 4.6, b - .06), (s + k * .22 + .06, 4.6, b - .06), (s + k * .22 + .08, 5.3, b - .06), (s + k * .22 + .02, 5.3, b - .06)], (0, 0, -1), (92, 88, 82))
            quad(L, [(s - .1, 4.7, b - .12), (s - .08, 4.62, b - .12), (s + .85, 5.2, b - .12), (s + .83, 5.28, b - .12)], (0, 0, -1), (92, 88, 82)); s += 1.4
        q = ME('Bars', 'plate'); q.box((xb + .22, 10., c - .2), (xb + .34, 11.4, c + 1.2), (232, 226, 206), '-x'); digit(L, i + 1, (xb + .4, 10.2, c + .95), (0, 0, -1), 1., (36, 78, 104))
    skirt(2, xe, -1, 109.2, 150.8); skirt(2, xe, -1, 100., 102.6); skirt(0, 100., 1, -22., xe); skirt(0, 150.8, -1, xc, xe)
    for a, b in ((100.6, 150.2),): quad(L, [(-26., .46, a), (-25.6, .46, a), (-25.6, .46, b), (-26., .46, b)], UP, YELL)
    T.tag = 'bench'; B = ME('Wood', 'bench'); B.box((-20.8, 1.7, 124), (-19.3, 2., 136), WOOD, '+x', [128, 132], 2)
    for z in (125., 130., 135.): B.box((-20.6, F0, z - .2), (-19.4, 1.7, z + .2), WOODD, '-y+y')
    solid('Bench', (-20.7, 0, 124), (-19.2, 2., 136))


def lobby():
    W, T, S = ME('Wood', 'desk'), ME('Things', 'desk'), ME('Bars', 'desk'); a, b, z = -26., 2., 73.
    W.box((a, F0, z), (b, 3.5, z + 2.2), WOOD, '-y+y', [-22, -17, -12, -7, -2], 0); W.box((a - .3, 3.5, z - .3), (b + .3, 3.8, z + 2.7), WOODL, cuts=[-22, -12, -2], axis=0); W.box((a - .05, F0, z - .1), (b + .05, .95, z), WOODD, '-y+z', [-18, -6], 0)
    for i in range(6):                                                  # panels on its front
        x = a + .8 + i * 4.5; W.box((x, 1.25, z - .12), (x + 3.9, 3.15, z), mul(WOOD, 1.1), '+z'); W.box((x + .4, 1.6, z - .18), (x + 3.5, 2.8, z - .12), WOODD, '+z')
    solid('Desk', (a, 0, z), (b, 3.8, z + 2.4)); mark('Desk', (-12, 3.2, z - .6), (0, 0, -1))
    G = ME('InGlass', 'glass')
    for i in range(4):
        x0, x1 = a + 1 + i * 6.6, a + 1 + i * 6.6 + 5.6; S.box((x0 - .1, 3.8, z + .5), (x0 + .1, 7.2, z + .7), STEEL, '-y'); S.box((x1 - .1, 3.8, z + .5), (x1 + .1, 7.2, z + .7), STEEL, '-y')
        for k in (-1, 1): quad(G, [(x0 + .1, 4.4, z + .6 + k * .03), (x1 - .1, 4.4, z + .6 + k * .03), (x1 - .1, 7.1, z + .6 + k * .03), (x0 + .1, 7.1, z + .6 + k * .03)], (0, 0, k), (170, 206, 214))
    for x in (-21., -6.):                                               # screens, lamp, papers, telephone
        T.box((x - 1.1, 4.3, z + 1.7), (x + 1.1, 5.8, z + 1.85), DARK); T.box((x - .2, 3.8, z + 1.72), (x + .2, 4.3, z + 1.84), DARK, '-y+y'); T.box((x - .6, 3.8, z + 1.5), (x + .6, 3.88, z + 2.1), DARK, '-y')
        T.box((x + 1.7, 3.8, z + 1.), (x + 2.8, 3.86, z + 2.4), (240, 238, 228), '-y'); T.box((x - 3., 3.8, z + 1.2), (x - 2., 4.05, z + 2.2), (60, 92, 118), '-y')
    T.lathe((-13.4, 3.8, z + 1.8), [(.5, 0), (.5, .12), (.08, .14), (.08, 1.5), (0, 1.5)], 8, (52, 88, 78)); T.lathe((-13.4, 5.1, z + 1.55), [(.75, 0), (.3, .55), (0, .55)], 8, (52, 110, 92))
    for i in range(5):                                                  # blue plastic chairs on a rail
        for (x, zz, t) in ((21.4, 62.2 + i * 2.5, 90),):
            put_at(T, (x, F0, zz), t); T.box((-1., 1.5, -1.1), (1., 1.68, .8), (52, 116, 168), '', [0], 0); T.solid([[(-1, 1.68, .62), (1, 1.68, .62), (1, 3.7, 1.15), (-1, 3.7, 1.15)], [(-1, 1.68, .8), (1, 1.68, .8), (1, 3.7, 1.33), (-1, 3.7, 1.33)], [(-1, 3.7, 1.15), (1, 3.7, 1.15), (1, 3.7, 1.33), (-1, 3.7, 1.33)], [(-1, 1.68, .62), (-1, 1.68, .8), (-1, 3.7, 1.33), (-1, 3.7, 1.15)], [(1, 1.68, .62), (1, 1.68, .8), (1, 3.7, 1.33), (1, 3.7, 1.15)]], (0, 2.6, .98), (52, 116, 168)); home(T)
    S.box((21.2, 1.25, 61.), (21.5, 1.5, 73.4), STEEL)
    for zz in (62.4, 67.2, 72.): S.box((21.15, F0, zz), (21.55, 1.25, zz + .3), STEEL, '-y+y')
    solid('Chairs', (20.2, 0, 61), (22.8, 3., 73.4))
    # notice board, map, clock, water, plants
    W.tag = 'board'
    def board(x, y, zz, w, h, side, fill):
        s = side; W.box((x - w / 2, y, min(zz, zz + s * .15)), (x + w / 2, y + h, max(zz, zz + s * .15)), WOODD); quad(T, [(x - w / 2 + .25, y + .25, zz + s * .2), (x + w / 2 - .25, y + .25, zz + s * .2), (x + w / 2 - .25, y + h - .25, zz + s * .2), (x - w / 2 + .25, y + h - .25, zz + s * .2)], (0, 0, s), fill)
    board(-25., 4.8, 57.2, 9, 4.6, 1, (196, 152, 104)); cs = [(238, 236, 226), (240, 222, 150), (196, 222, 232), (238, 206, 200)]
    for i in range(9):
        x, y = -28.6 + (i % 5) * 1.7, 7.2 - (i // 5) * 1.9 + R.uniform(-.15, .15); quad(T, [(x, y, 57.46), (x + 1.2, y, 57.46), (x + 1.2, y + 1.55, 57.46), (x, y + 1.55, 57.46)], (0, 0, 1), cs[i % 4])
    board(-3., 5., 83.6, 9, 5.2, -1, (206, 218, 204))                    # the city map behind the desk: river, lakes, roads
    q = lambda pts, c, e=.26: quad(T, [(x, y, 83.6 - e) for x, y in pts], (0, 0, -1), c)
    q([(-7., 5.4), (-5.8, 5.4), (-5.4, 7.6), (-6.4, 7.6)], (126, 170, 196)); q([(-6.4, 7.6), (-5.4, 7.6), (-6.4, 9.8), (-7.1, 9.8)], (126, 170, 196)); q([(-3., 8.), (-1.8, 8.2), (-2., 9.2), (-3., 9.)], (126, 170, 196))
    for p in ([(-5.6, 6.2), (.8, 6.5), (.8, 6.62), (-5.6, 6.32)], [(-3.6, 5.4), (-3.45, 5.4), (-3.9, 9.8), (-4.05, 9.8)], [(-1.2, 5.4), (-1.05, 5.4), (-.4, 9.8), (-.55, 9.8)], [(-5.6, 7.9), (.9, 7.5), (.9, 7.62), (-5.6, 8.02)]): q(p, (214, 150, 74), .31 if p[1][0] < 0 else .36)
    T.tag = 'clock'; T.lathe((-12., 9.4, 83.55), [(1.05, 0), (1.05, .18), (.88, .2), (0, .16)], 14, [DARK, DARK, (240, 238, 230)], axis=(0, 0, -1)); quad(T, [(-12.06, 9.4, 83.3), (-11.94, 9.4, 83.3), (-11.94, 10.1, 83.3), (-12.06, 10.1, 83.3)], (0, 0, -1), DARK); quad(T, [(-12., 9.34, 83.24), (-12., 9.46, 83.24), (-12.5, 9.2, 83.24), (-12.5, 9.08, 83.24)], (0, 0, -1), DARK)
    T.box((-31.6, F0, 80.4), (-30., 3.4, 82.), (226, 228, 226), '-y'); T.lathe((-30.8, 3.4, 81.2), [(.5, 0), (.62, .25), (.62, 1.5), (.3, 1.8), (0, 1.8)], 10, (150, 196, 220)); solid('Water', (-31.6, 0, 80.4), (-30, 5, 82))
    for x, zz in ((19.8, 58.9), (-31., 59.)): plant(T, (x, F0, zz))
    for x, zz in ((-6., 66.), (15., 72.)):                               # ceiling fans
        T.cyl((x, 10.4, zz), (x, CE, zz), .12, 6, (226, 226, 220)); T.lathe((x, 9.9, zz), [(0, 0), (.55, .1), (.6, .4), (.2, .55)], 10, (226, 226, 220))
        for k in range(3):
            d = V((math.cos(k * 2.094 + .4), 0, math.sin(k * 2.094 + .4))); s = d.cross(UP) * .42; o = V((x, 10.15, zz))
            for y, f in ((0, 1), (-.08, -1)): quad(T, [o + d * .5 - s * .6 + UP * y, o + d * 3.4 - s + UP * y, o + d * 3.4 + s + UP * y, o + d * .5 + s * .6 + UP * y], UP * f, (214, 210, 198))
    # back hall: file cabinets to stand behind, lockers, boxes
    for i, x in enumerate((-14.6, -12.4, -10.2)): cabinet(T, x, 97.6, 180, 5.4)
    for i, x in enumerate((0.4, 2.6)): cabinet(T, x, 86., 0, 5.4, back=True)
    solid('Files', (-15.6, 0, 96.5), (-9.2, 5.8, 98.8)); solid('Files', (-.6, 0, 84.8), (3.6, 5.8, 87.1))
    for x, zz, y, s in ((19.6, 96.6, F0, 2.4), (21., 94., F0, 1.8), (19.8, 96.4, F0 + 2.4, 1.6)): W.box((x - s / 2, y, zz - s / 2), (x + s / 2, y + s * .9, zz + s / 2), (178, 140, 96), '-y'); T.box((x - s / 2 - .06, y + s * .4, zz - .2), (x + s / 2 + .06, y + s * .52, zz + s / 2 + .06), (206, 178, 132), '-y+y')
    solid('Boxes', (18.4, 0, 93.1), (22.8, 3.6, 98.8))
    # locker room
    for i in range(9): locker(T, -46.8, 80.4 + i * 2., 90 * -1)
    solid('Lockers', (-46.8, 0, 79.4), (-45., 7.4, 97.6)); W.tag = 'bench'; W.box((-41.6, 1.7, 82.), (-39.8, 2., 95.), WOOD, '', [86, 90], 2)
    for zz in (83., 94.): W.box((-41.4, F0, zz), (-40., 1.7, zz + .4), WOODD, '-y+y')
    solid('Bench', (-41.6, 0, 82), (-39.8, 2, 95)); W.box((-34.18, 4.6, 74.), (-34., 8.6, 80.), WOODL, '+x', [77], 2)            # key board
    for i in range(15): y, zz = 7.6 - (i // 5) * 1.15, 74.7 + (i % 5) * 1.1; T.box((-34.3, y, zz), (-34.18, y + .1, zz + .14), STEEL, '+x'); quad(T, [(-34.26, y, zz - .02), (-34.26, y, zz + .16), (-34.26, y - .55, zz + .16), (-34.26, y - .55, zz - .02)], (-1, 0, 0), ((214, 178, 84), (196, 198, 200))[i % 2])


def plant(T, p):
    T.lathe(p, [(.7, 0), (.95, 1.4), (.85, 1.4), (0, 1.3)], 8, [(172, 96, 66), (150, 82, 58), (74, 58, 44)]); q = V(p)
    for i in range(9):
        a = i * 2.4; d = V((math.cos(a), 0, math.sin(a))); s = d.cross(UP) * .42; h = 1.6 + (i % 3) * .7; c = ((74, 124, 66), (92, 142, 74), (60, 108, 60))[i % 3]
        b, m, e = q + UP * 1.3, q + UP * (1.3 + h) + d * .7, q + UP * (1.1 + h * .85) + d * 1.9
        for f in (1, -1):
            for t in ([b, m + s, m - s], [m + s, e, m - s]): T.face(t if f > 0 else t[::-1], c)


def cabinet(T, x, z, turn, h, back=False):
    put_at(T, (x, F0, z), turn if not back else 180); c = (122, 138, 134); T.box((-1.05, 0, -1.1), (1.05, h, 1.1), c, '-y')
    for i in range(4): y = .25 + i * (h - .3) / 4; T.box((-.95, y, -1.18), (.95, y + (h - .3) / 4 - .12, -1.1), mul(c, 1.1), '+z'); T.box((-.3, y + .55, -1.26), (.3, y + .68, -1.18), STEEL, '+z')
    home(T)


def locker(T, x, z, turn):
    put_at(T, (x + .9, F0, z), turn); c = (92, 128, 118); T.box((-.98, 0, -.9), (.98, 7., .9), c, '-y+z', [1.5, 5.5], 1); T.box((-.88, .3, -.97), (.88, 6.8, -.9), mul(c, 1.12), '+z')
    for y in (5.4, 5.75, 6.1): T.box((-.5, y, -1.04), (.5, y + .14, -.97), mul(c, .6), '+z')
    T.box((.62, 3.4, -1.1), (.78, 4., -.97), STEEL, '+z'); home(T)


def lamps():
    """Tube lamps; each gets a light in the game."""
    A = ME('Tubes', 'tube'); H = ME('Things', 'tubebox'); k = 0
    for x, z, ax in ((-20., 66., 0), (8., 66., 0), (-10., 79., 0), (-18., 91.8, 0), (10., 91.8, 0), (-40.4, 78., 2), (-26., 110., 2), (-26., 137., 2), (-80., 78., 0), (-60., 78., 0)) + tuple((-40., c, 0) for c in CELLZ):
        y = CE; l = 2.6; lo, hi = (x - l, y - .28, z - .35), (x + l, y - .02, z + .35); s = lambda p: p if ax == 0 else (p[0] - x + 0, p[1], p[2])
        if ax == 2: lo, hi = (x - .35, y - .28, z - l), (x + .35, y - .02, z + l)
        H.box(lo, hi, (232, 232, 226), '+y')
        if ax == 0: A.cyl((x - l + .2, y - .46, z), (x + l - .2, y - .46, z), .14, 6, (240, 246, 244), '-+')
        else: A.cyl((x, y - .46, z - l + .2), (x, y - .46, z + l - .2), .14, 6, (240, 246, 244), '-+')
        k += 1; mark('Tube%d' % k, (x, y - 1.2, z))


def yard():
    W, T, S = ME('YardWood', 'crate'), ME('YardThings', 'yard'), ME('YardThings', 'yard')
    def crate(x, y, z, s, t=0):
        put_at(W, (x, y, z), t); h = s / 2; W.box((-h, 0, -h), (h, s, h), WOOD, '-y', [0], 1)
        for sx in (-1, 1):
            for d in ((0, 0, -1), (0, 0, 1), (1, 0, 0), (-1, 0, 0)):          # corner boards and a slanted one on each side
                pass
        for q in (0, 90, 180, 270):
            put_at(W, (x, y, z), t + q); e = -h - .12
            for a, b, c, d in ((-h - .12, 0, -h + .5, s), (h - .5, 0, h, s), (-h + .5, 0, h - .5, .5), (-h + .5, s - .5, h - .5, s)): W.box((a, b, e), (c, d, -h), WOODL, '+z' + ('-y+y' if d - b > 1 else '-x+x' + ('+y' if b else '-y')))
            p = [(-h + .5, .5, e + .03), (-h + 1.1, .5, e + .03), (h - .5, s - .5, e + .03), (h - 1.1, s - .5, e + .03)]; quad(W, p, (Matrix.Rotation(0, 3, 'Y') @ V((0, 0, -1))), WOODD)
        put_at(W, (x, y, z), t); W.box((-h - .12, s, -h - .12), (h + .12, s + .1, h + .12), WOODL, '-y', [0], 0); home(W)
    s = 4.6                                                              # crates like steps, up to the cell roof
    for x, y, z in ((-15.4, 0, 137.2), (-15.4, 0, 142.2), (-15.4, s + .1, 142.2), (-15.4, 0, 147.2), (-15.4, s + .1, 147.2), (-10.3, 0, 142.4)): crate(x, y, z, s)
    solid('Crate', (-17.7, 0, 134.9), (-13.1, 4.7, 139.5)); solid('Crate', (-17.7, 0, 139.9), (-13.1, 9.4, 149.5)); solid('Crate', (-12.6, 0, 140.1), (-8., 4.7, 144.7))
    # the shade roof half way: the search lamp can't see under it
    x0, x1, z0, z1 = -17.9, -8., 114., 126.
    for z in (z0 + .4, z1 - .4): T.cyl((x1 + .3, 0, z), (x1 + .3, 8.6, z), .22, 6, (92, 118, 128), '')
    B = ME('YardRoof', 'roof'); n = 1
    for f, y in ((1, 0), (-1, -.12)): quad(B, [(x0, 10.4 + y, z0 - .6), (x0, 10.4 + y, z1 + .6), (x1 - .4 + 1, 8.6 + y, z1 + .6), (x1 - .4 + 1, 8.6 + y, z0 - .6)], (0, f, 0), (96, 132, 150) if f > 0 else (74, 98, 110))
    quad(B, [(x1 + .6, 8.6, z0 - .6), (x1 + .6, 8.6, z1 + .6), (x1 + .6, 8.48, z1 + .6), (x1 + .6, 8.48, z0 - .6)], (1, 0, 0), (74, 98, 110)); solid('Shade', (x0, 9.2, z0 - .5), (x1 + .4, 9.6, z1 + .5), roof=True); solid('ShadePost', (x1, 0, z0), (x1 + .6, 8.6, z0 + .8)); solid('ShadePost', (x1, 0, z1 - .8), (x1 + .6, 8.6, z1))
    T.box((-17.6, 1.5, 116.), (-15.9, 1.9, 124.), CONCL, '-x'); T.box((-17.4, 0, 117.), (-16.2, 1.5, 117.8), CONC, '-y+y'); T.box((-17.4, 0, 122.2), (-16.2, 1.5, 123.), CONC, '-y+y'); solid('Bench', (-17.7, 0, 116), (-15.9, 1.9, 124))
    # cane ball court with its net, the ball, the washing line
    nx0, nx1, nz = 22., 42., 128.; L = ME('Lines', 'line'); c = (222, 216, 196)
    for x0, z0, x1, z1 in ((20, 114, 44, 114.4), (20, 141.6, 44, 142), (20, 114.4, 20.4, 141.6), (43.6, 114.4, 44, 141.6)): quad(L, [(x0, .06, z0), (x1, .06, z0), (x1, .06, z1), (x0, .06, z1)], UP, c)
    for x in (nx0, nx1): T.cyl((x, 0, nz), (x, 6.2, nz), .18, 6, (104, 92, 72), '+'); solid('NetPost', (x - .3, 0, nz - .3), (x + .3, 6, nz + .3))
    for y in (4.3, 4.85, 5.4, 5.95):
        T.cyl((nx0, y, nz), (nx1, y, nz), .05 if y < 5.9 else .1, 4, (226, 222, 206))
    for i in range(1, 20): x = nx0 + (nx1 - nx0) * i / 20; T.cyl((x, 4.3, nz), (x, 5.95, nz), .035, 3, (226, 222, 206))
    solid('Net', (nx0, 3.6, nz - .15), (nx1, 6.1, nz + .15), glass=True)
    T.lathe((28.4, 0, 121.4), [(0, 0), (.36, .1), (.52, .5), (.36, .9), (0, 1.)], 8, [(204, 156, 86), (178, 128, 64), (204, 156, 86), (178, 128, 64)])
    for z in (72., 92.): T.cyl((30., 0, z), (30., 7., z), .16, 5, (104, 92, 72), '+'); T.box((29.9, 6.6, z - .1), (30.1, 6.8, z + .1), DARK); solid('LinePost', (29.7, 0, z - .3), (30.3, 7, z + .3))
    T.cyl((30., 6.7, 72.), (30., 6.7, 92.), .04, 3, (220, 216, 204))
    for i, col in enumerate(((236, 232, 220), (120, 160, 188), (228, 196, 128), (236, 232, 220), (164, 188, 160))):
        z = 74. + i * 3.4; w = 2.5; h = 3.2
        for f in (1, -1):
            for (ya, xa), (yb, xb) in zip(((6.72, 0), (5.2, .12), (6.72 - h, .02)), ((5.2, .12), (6.72 - h, .02))): quad(T, [(30. + f * .06 + xa, ya, z), (30. + f * .06 + xa, ya, z + w), (30. + f * .06 + xb, yb, z + w), (30. + f * .06 + xb, yb, z)], (f, 0, 0), col)
    # tap and trough by the station wall, two benches, painted lane for the truck
    T.box((8., 0, 100.), (14., 2.2, 102.2), CONCL, '-y-z', [11], 0); T.box((8.4, 1.6, 100.4), (13.6, 2.27, 101.8), (96, 120, 126), '-y'); T.cyl((11, 2.2, 100.2), (11, 4.2, 100.2), .1, 5, STEEL, '+'); T.box((10.9, 3.9, 100.2), (11.1, 4.1, 101.), STEEL); solid('Trough', (8, 0, 100), (14, 2.2, 102.2))
    for x in (50., 50.): pass
    T.box((52., 1.5, 118.), (54., 1.9, 126.), CONCL, '', [122], 2); T.box((52.4, 0, 119), (53.6, 1.5, 119.8), CONC, '-y+y'); T.box((52.4, 0, 124.2), (53.6, 1.5, 125.), CONC, '-y+y'); solid('Bench', (52, 0, 118), (54, 1.9, 126))
    for x in (68.6, 79.4): quad(L, [(x - .22, .06, 66.), (x + .22, .06, 66.), (x + .22, .06, 134.), (x - .22, .06, 134.)], UP, YELL)
    quad(L, [(68.4, .06, 134.), (79.6, .06, 134.), (79.6, .06, 134.45), (68.4, .06, 134.45)], UP, YELL)


def build(): rooms(); garage(); cells(); lobby(); lamps(); yard()

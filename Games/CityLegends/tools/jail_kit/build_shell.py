"""Shell: everything seen from the road (sheet/station_sheet.jpg, sheet/parts_sheet.jpg)."""
from base import *

BAYS = (-87.4, -72., -56.6); BH = 6.6                              # garage bays: middle, half width
CELLZ = (106.35, 119.05, 131.75, 144.45)                             # middle of each cell
YB = 4.2                                                             # top of the blue band
BANDS = ((YB, BLUE), (999, CREAM))
LIT = ((96, 70, 36), (150, 112, 60), (136, 100, 52))                    # glass, slats of a window with a lamp behind it (Neon in the game)


def window(ax, at, side, c, y0, w, h, inner=None, slats=7, lit=False):
    """Blue steel louvre window (parts sheet 1), its frame standing on the wall. at = the outside face. 27 Dec: it sat inside the
    wall, behind the solid box of `wallbox` (.13 behind the face), and in the game only that box showed. lit: a lamp is on behind
    it: a dull warm glow, brown glass by day."""
    turn = {(0, -1): 0, (0, 1): 180, (2, -1): 90, (2, 1): -90}[(ax, side)]
    p = (c, y0, at) if ax == 0 else (at, y0, c)
    S, G, C = ME('Steel', 'win'), ME('GlassLit' if lit else 'Glass', 'glass'), ME('Concrete', 'win'); L = G if lit else S
    q = list(p); q[2 if ax == 0 else 0] += side * .45
    for m in (S, G): put_at(m, q, turn)
    put_at(C, p, turn); x = w / 2; f = .34
    G.face([(x, 0, .5), (-x, 0, .5), (-x, h, .5), (x, h, .5)], LIT[0] if lit else GLASS)
    for a, b in ((-x, -x + f), (x - f, x)): S.box((a, 0, .04), (b, h, .5), FRAME, '-y+y+z')
    for a, b in ((0, f), (h - f, h)): S.box((-x + f, a, .04), (x - f, b, .5), FRAME, '-x+x+z')
    S.box((-x + f, h * .74, .16), (x - f, h * .74 + .24, .5), FRAME, '-x+x+z')
    for q in (-w / 6, w / 6): S.box((q - .13, f, .1), (q + .13, h - f, .5), FRAME, '-y+y+z')
    n = slats; y1 = h * .74; d = (y1 - f) / n
    for i in range(n): L.face([(x - f, f + d * i, .26), (-x + f, f + d * i, .26), (-x + f, f + d * (i + .8), .44), (x - f, f + d * (i + .8), .44)], LIT[1 + i % 2] if lit else SLAT)
    C.box((-x - .5, -.42, -.42), (x + .5, 0, 0), CONCL, '+z')
    q = [(h + .3, 0), (h + .1, -2.3), (h + .42, -2.45), (h + .95, 0)]
    C.prism(q, 0, -x - .8, x + .8, CONCL, cuts=[0])
    home(S, G, C)
    hole = (c - x, y0, c + x, y0 + h)
    s = .5 * -side; reveal('Render', ax, min(at, at + s), max(at, at + s), hole, mul(CREAM, .93))
    if inner:
        reveal('InWalls', ax, min(at + s * 1.3, at - side * 1.2), max(at + s * 1.3, at - side * 1.2), hole, mul(PLAST, .95)); z = at + s * 1.3
        m = ME('InGlassDark', 'glass'); q = [(c - x, y0, z), (c + x, y0, z), (c + x, y0 + h, z), (c - x, y0 + h, z)]
        quad(m, q if ax == 0 else [(b, y, a) for a, y, b in q], (0, 0, -side) if ax == 0 else (-side, 0, 0), (96, 122, 134))
    return hole


def coping(x0, z0, x1, z1, y, t=1.2, h=.42, over=.22, col=CONCL, skip=''):
    C = ME('Concrete', 'coping'); o = over
    if 'f' not in skip: C.box((x0 - o, y, z0 - o), (x1 + o, y + h, z0 + t + o), col, cuts=spread(x0, x1, 9)[1:-1], axis=0)
    if 'b' not in skip: C.box((x0 - o, y, z1 - t - o), (x1 + o, y + h, z1 + o), col, cuts=spread(x0, x1, 9)[1:-1], axis=0)
    if 'l' not in skip: C.box((x0 - o, y, z0 + t + o), (x0 + t + o, y + h, z1 - t - o), col, '-z+z')
    if 'r' not in skip: C.box((x1 - t - o, y, z0 + t + o), (x1 + o, y + h, z1 - t - o), col, '-z+z')


def main_block():
    x0, x1, z0, z1, H = -48., 24., 56., 100., 27.4
    door = (-17., .4, -7., 10.)
    F = [door] + [window(0, z0, -1, c, 5.2, 11, 5.8, inner=True, lit=c > 0) for c in (-36., 12.)] + [window(0, z0, -1, c, 15.8, 11, 5.8, lit=c < 0) for c in (-36., -12., 12.)]
    face('Render', 'ext', 0, z0, -1, x0, x1, 0, H, F, BANDS, posts=[(x, x + 1.4) for x in (x0, -24.7, -.7, x1 - 1.4)])
    reveal('Render', 0, z0, z0 + 1.2, door, mul(CREAM, .93), sill=False)
    E = [window(2, x1, 1, c, 15.8, 9, 5.8, lit=c < 80) for c in (68., 88.)]
    face('Render', 'ext', 2, x1, 1, z0, z1, 0, H, E, BANDS)
    W = [window(2, x0, -1, c, 16.4, 9, 5.4) for c in (66., 90.)]
    face('Render', 'ext', 2, x0, -1, z0, z1, 0, H, W + [(60., -1, 96., 13.)], BANDS)
    B = [window(0, z1, 1, c, 17., 9, 5.) for c in (-38., 6.)]
    face('Render', 'ext', 0, z1, 1, x0, x1, 0, H, B + [(-48., -1, -18., 13.9)], BANDS)
    # roof
    for ax, at, s, a, b in ((0, z0 + 1.2, 1, x0 + 1.2, x1 - 1.2), (0, z1 - 1.2, -1, x0 + 1.2, x1 - 1.2), (2, x0 + 1.2, 1, z0 + 1.2, z1 - 1.2), (2, x1 - 1.2, -1, z0 + 1.2, z1 - 1.2)):
        face('Render', 'ext', ax, at, s, a, b, 25.6, H, bands=((999, mul(CREAM, .92)),), step=12)
    flat('Concrete', 'roof', x0 + 1.2, x1 - 1.2, z0 + 1.2, z1 - 1.2, 25.6, 1, CONC, step=9); coping(x0, z0, x1, z1, H)
    # the belt between the floors, the ribs
    C, K = ME('Concrete', 'belt'), ME('Render', 'rib')
    C.box((x0 - .6, 12.9, z0 - .6), (x1 + .6, 13.9, z0), CONCL, '+z', spread(x0, x1, 9)[1:-1], 0); C.box((x1, 12.9, z0), (x1 + .6, 13.9, z1), CONCL, '-x-z', spread(z0, z1, 9)[1:-1], 2)
    for x in (x0, -24.7, -.7, x1 - 1.4):
        for a, b, c, s in ((0, YB, BLUE, '+z-y+y'), (YB, 12.9, CREAM, '+z-y+y'), (13.9, H, CREAM, '+z-y+y')): K.box((x, a, z0 - .4), (x + 1.4, b, z0), c, s)
    # solids
    wallbox('Main', 0, z0, 1.2, x0, x1, 0, H, [(-17, 0, -7, 10.)]); wallbox('Main', 2, x1 - 1.2, 1.2, z0, z1, 0, H)
    wallbox('Main', 2, x0, 1.2, z0, z1, 0, H, [(72., 0, 78., 9.)]); wallbox('Main', 0, z1 - 1.2, 1.2, x0, x1, 0, H, [(-31., 0, -22., 10.)])
    solid('MainRoof', (x0 + .2, 13.2, z0 + .2), (x1 - .2, 25.4, z1 - .2))       # the shut upper floor
    # sign board on the front, over the porch
    S = ME('Steel', 'sign'); S.box((-27.4, 22.6, z0 - .95), (3.4, 27.0, z0 - .4), STEELD, '+z', [-20, -12, -4], 0)
    S.box((-27, 23., z0 - 1.02), (3., 26.6, z0 - .95), (24, 58, 92), '+z', [-22, -12, -2], 0)
    for x in (-20., -4.): S.box((x - .15, 23.6, z0 - .4), (x + .15, 26, z0), STEELD, '+z-z')
    mark('Sign', (-12, 24.8, z0 - 1.1), (0, 0, -1))
    for x in (-24., -12., 0.):                                         # little lamps that light the sign
        S.box((x - .12, 27.5, z0 - 2.9), (x + .12, 27.72, z0 - .2), DARK); S.box((x - .5, 27.1, z0 - 3.2), (x + .5, 27.6, z0 - 2.6), DARK)


def porch():
    C, K = ME('Concrete', 'porch'), ME('Render', 'porch'); x0, x1, z0, z1 = -25., 1., 45., 56.
    C.box((x0, 10.9, z0), (x1, 12.3, z1 - .4), CONCL, '+z', [-18.5, -12, -5.5], 0)
    C.box((x0 + 1, 10.6, z0 + 1), (x1 - 1, 10.9, z1 - .4), CONC, '+z+y', [-12], 0)
    for x in (x0 + 1.2, x1 - 3.2):
        K.box((x, 3.4, z0 + 1), (x + 2, 10.6, z0 + 3), CREAM, '-y+y', [4, 9.6], 1); K.box((x - .15, .4, z0 + .85), (x + 2.15, 3.4, z0 + 3.15), BLUE, '-y', [1], 1)
        solid('Post', (x + .1, 0, z0 + 1.1), (x + 1.9, 10.8, z0 + 2.9))
    solid('PorchRoof', (x0 + .1, 11, z0 + .1), (x1 - .1, 12.2, z1))
    n = ME('Paving', 'step'); n.box((x0 + .4, 0, z0 + .4), (x1 - .4, .4, z1), CONCL, '-y+z', [-18, -12, -6], 0)
    solid('PorchFloor', (x0 + .4, -1, z0 + .4), (x1 - .4, .4, z1))
    # the open glass doors
    S, G = ME('Steel', 'door'), ME('Glass', 'glass')
    S.box((-17, 9.55, 56.5), (-7, 10., 56.9), FRAME, '-x+x+y')
    for s in (-1, 1):
        x = -12 + s * 4.8; S.box((x - .17, .4, 56.5), (x + .17, 9.55, 56.9), FRAME, '-y+y')
        a, b = 57.35, 61.4                                              # the leaf stands open into the lobby
        for y0, y1, z, zz in ((.55, 9.4, a, a + .35), (.55, 9.4, b - .35, b), (.55, 1.3, a + .35, b - .35), (4.6, 4.95, a + .35, b - .35), (9.05, 9.4, a + .35, b - .35)):
            S.box((x - .12, y0, z), (x + .12, y1, zz), FRAME, '-y')
        for k in (-1, 1): quad(G, [(x + k * .03, 1.3, a + .35), (x + k * .03, 1.3, b - .35), (x + k * .03, 9.05, b - .35), (x + k * .03, 9.05, a + .35)], (k, 0, 0), (70, 100, 112))
        solid('Leaf', (x - .12, .4, a), (x + .12, 9.4, b), glass=True)


def garage():
    x0, x1, z0, z1, H = -96., -48., 60., 96., 14.
    hs = [(c - BH, -.01, c + BH, 10.4) for c in BAYS]
    face('Render', 'ext', 0, z0, -1, x0, x1, 0, H, hs, BANDS)
    for h in hs: reveal('Render', 0, z0, z0 + 1.6, (h[0], 0, h[2], h[3]), mul(CREAM, .92), sill=False)
    ws = [window(2, x0, -1, c, 7.6, 7, 3.4, slats=4) for c in (70., 86.)]
    face('Render', 'ext', 2, x0, -1, z0, z1, 0, H, ws, BANDS); face('Render', 'ext', 0, z1, 1, x0, x1, 0, H, (), BANDS)
    for ax, at, s, a, b in ((0, z0 + 1.2, 1, x0 + 1.2, x1), (0, z1 - 1.2, -1, x0 + 1.2, x1), (2, x0 + 1.2, 1, z0 + 1.2, z1 - 1.2)):
        face('Render', 'ext', ax, at, s, a, b, 13., H, bands=((999, mul(CREAM, .92)),), step=12)
    flat('Concrete', 'roof', x0 + 1.2, x1, z0 + 1.2, z1 - 1.2, 13., 1, CONC, step=9); coping(x0, z0, x1, z1, H, skip='r')
    ME('Concrete', 'belt').box((x0 - .5, 11.9, z0 - .5), (x1 - .6, 12.6, z0), CONCL, '+z', spread(x0, x1, 9)[1:-1], 0)
    S = ME('Steel', 'shutter'); Y = ME('Steel', 'guard')
    for c in BAYS:
        S.box((c - BH - .3, 9.7, z0 - .75), (c + BH + .3, 11.5, z0), STEEL, '+z', [c], 0)
        ys = [8.3 + .24 * i for i in range(8)]                            # the rolled shutter's last slats
        for i, (a, b) in enumerate(zip(ys, ys[1:])):
            zz = z0 + (.32, .5)[i % 2]; ww = z0 + (.5, .32)[i % 2]
            S.face([(c + BH, a, zz), (c - BH, a, zz), (c - BH, b, ww), (c + BH, b, ww)], mul(STEEL, (1.04, .8)[i % 2]))
        S.box((c - BH, 8.05, z0 + .25), (c + BH, 8.3, z0 + .6), STEELD, '-x+x')
        for s in (-1, 1):                                                 # yellow and black bump guards on the pillars
            x = c + s * (BH + .55); L = [[(-.1, k * .7 - .3), (1.2, k * .7 + .5)] for k in range(-1, 5)]
            Y.panel((x + .5, 0, z0 - .22), (-1, 0, 0), UP, (1., 3.), lambda a, b: BLACK if int((b + .3 - a * .62) / .7 + 9) % 2 else YELL, L)
            for k in (-1, 1): quad(Y, [(x + k * .5, 0, z0 - .22), (x + k * .5, 0, z0), (x + k * .5, 3, z0), (x + k * .5, 3, z0 - .22)], (k, 0, 0), YELL)
            quad(Y, [(x - .5, 3, z0 - .22), (x + .5, 3, z0 - .22), (x + .5, 3, z0), (x - .5, 3, z0)], UP, YELL)
    wallbox('Garage', 0, z0, 1.2, x0, x1, 0, H, [(c - BH, 0, c + BH, 10.4) for c in BAYS]); wallbox('Garage', 2, x0, 1.2, z0, z1, 0, H); wallbox('Garage', 0, z1 - 1.2, 1.2, x0, x1, 0, H)
    solid('GarageRoof', (x0 + .2, 12.5, z0 + .2), (x1, 13., z1 - .2), roof=True)


def cellblock():
    x0, x1, z0, z1, H = -48., -18., 100., 152., 14.4
    hs = [(c - 2.7, 4.9, c + 2.7, 8.9) for c in CELLZ]; g = ((.5, mul(CONC, .84)), (999, CONC))
    face('Concrete', 'raw', 2, x0, -1, z0, z1, 0, H, hs, g, lines=(9.8,)); face('Concrete', 'raw', 0, z1, 1, x0, x1, 0, H, (), g, lines=(9.8,))
    dr = (102.6, .4, 109.2, 9.4); face('Concrete', 'raw', 2, x1, 1, z0, z1, 0, H, [dr], g, lines=(9.8,))
    for h in hs: reveal('Concrete', 2, x0, x0 + 1.2, h, mul(CONC, .95))
    reveal('Concrete', 2, x1 - 1.2, x1, dr, mul(CONC, .95), sill=False)
    S = ME('Steel', 'bar'); C = ME('Concrete', 'win')
    for a, b, c, d in hs:                                                 # barred windows with a real view out
        for i in range(1, 7): z = a + (c - a) * i / 7; S.cyl((x0 + .45, b, z), (x0 + .45, d, z), .1, 5, DARK, phase=.3)
        S.box((x0 + .33, (b + d) / 2 - .09, a), (x0 + .57, (b + d) / 2 + .09, c), DARK, '-z+z')
        C.box((x0 - .4, b - .4, a - .4), (x0, b, c + .4), CONCL, '+x'); C.prism([(x0, d + .3), (x0 - 1.6, d + .15), (x0 - 1.6, d + .5), (x0, d + .8)], 2, a - .6, c + .6, CONCL)
    for ax, at, s, a, b in ((0, z1 - 1.2, -1, x0 + 1.2, x1 - 1.2), (2, x0 + 1.2, 1, z0, z1 - 1.2), (2, x1 - 1.2, -1, z0, z1 - 1.2)): face('Concrete', 'raw', ax, at, s, a, b, 13.8, H, bands=g[1:], step=14)
    flat('Concrete', 'roof', x0 + 1.2, x1 - 1.2, z0, z1 - 1.2, 13.8, 1, CONC, step=8)
    K = ME('Concrete', 'coping')
    for lo, hi, a in (((x0, H, z0), (x0 + 1.2, H + .02, z1), 2), ((x1 - 1.2, H, z0), (x1, H + .02, z1), 2), ((x0 + 1.2, H, z1 - 1.2), (x1 - 1.2, H + .02, z1), 0)): K.box(lo, hi, CONCL, '-x+x-y-z+z', spread(lo[a], hi[a], 9)[1:-1], a)
    wallbox('Cells', 2, x0, 1.2, z0, z1, 0, H, hs); wallbox('Cells', 0, z1 - 1.2, 1.2, x0, x1, 0, H); wallbox('Cells', 2, x1 - 1.2, 1.2, z0, z1, 0, H, [(dr[0], 0, dr[2], dr[3])])
    for i, (a, b, c, d) in enumerate(hs): solid('CellWin%d' % (i + 1), (x0 + .3, b, a), (x0 + .7, d, c), glass=True)
    solid('CellRoof', (x0 + .2, 12.9, z0), (x1 - .2, 13.8, z1 - .2), roof=True)
    # wire round the roof: along the street side and the back, open only at the garage corner
    wire([(x0 + .6, H, 108.), (x0 + .6, H, z1 - .6), (x1 - .6, H, z1 - .6)], 5.6, 5, 11, lean=0)
    solid('RoofWire', (x0 + .35, H, 107.8), (x0 + .85, 27, z1 - .3), clear=True); solid('RoofWire', (x0 + .85, H, z1 - .85), (x1 - .3, 27, z1 - .35), clear=True)


def wire(pts, h, n, gap, lean=1.6, out=None):
    """Steel posts with barbed wires between them. lean: the top bends outwards."""
    S = ME('Wire', 'post'); W = ME('Wire', 'wire')
    for k, (a, b) in enumerate(zip(pts, pts[1:])):
        a, b = V(a), V(b); L = (b - a).length; d = (b - a) / L; o = V(out[k]) if out else V((0, 0, 0)); m = max(1, round(L / gap)); top = UP * h + o * lean
        for i in range(m + 1):
            if i == m and k + 2 < len(pts) + 0 and lean == 0: continue
            p = a + d * (L * i / m); p = p + d * (.2 if i == 0 else -.2 if i == m else 0)
            S.tag = 'post'; S.cyl(p, p + top, .13, 4, STEELD, '+', phase=.78)
        W.tag = 'wire'
        for i in range(1, n + 1):
            q = top * (i / (n + .15)); W.cyl(a + q, b + q, .045, 3, (120, 118, 114))
            s = 1.2
            while s < L - .6:                                            # the barbs
                p = a + q + d * s; e = .2; W.face([p + UP * e + d * .06, p - UP * e + d * .06, p - UP * e - d * .06, p + UP * e - d * .06], (134, 128, 120)); W.face([p + UP * e - d * .06, p - UP * e - d * .06, p - UP * e + d * .06, p + UP * e + d * .06], (134, 128, 120))
                s += 2.6 + (i % 3) * .3


GATE = (62., 86.)


def yard():
    H = 15.; g = ((.6, mul(CONC, .82)), (5.2, CONC), (5.36, mul(CONC, .7)), (10.1, mul(CONC, 1.03)), (10.26, mul(CONC, .72)), (999, CONC))
    C = ME('Concrete', 'post')
    runs = [(0, 62., 1.2, 24., GATE[0] - 1, -1), (0, 62., 1.2, GATE[1] + 1, 99.2, -1), (2, 98., 1.2, 63.2, 152., 1), (0, 152., 1.2, -18., 99.2, 1)]
    for ax, at, t, a, b, out in runs:
        n = max(1, round((b - a) / 11.)); st = [min(max(a + (b - a) * i / n, a + 1.), b - 1.) for i in range(n + 1)]; pp = [(s - .7, s + .7) for s in st]
        face('Concrete', 'raw', ax, at + (t if out > 0 else 0), out, a, b, 0, H, (), g, step=10, posts=pp); i0 = a; i1 = b
        if ax == 2: i1 = 152.
        if ax == 0 and b > 99: i1 = 98.
        if ax == 2: i1 = 152.
        face('Concrete', 'raw', ax, at + (0 if out > 0 else t), -out, i0, i1, 0, H, (), g, step=10, posts=[p for p in pp if p[1] < i1])
        k = ME('Concrete', 'coping')
        lo, hi = ([a, H, at - .2], [b + (.2 if b > 99 else 0), H + .4, at + t + .2]) if ax == 0 else ([at - .2, H, a + .2], [at + t + .2, H + .4, 151.8]); k.box(lo, hi, CONCL, cuts=spread(a, b, 10)[1:-1], axis=ax)
        for s in st:
            lo, hi = ([s - .7, 0, at - .3], [s + .7, H, at + t + .3]) if ax == 0 else ([at - .3, 0, s - .7], [at + t + .3, H, s + .7]); C.box(lo, hi, CONCL, '-y+y', [1.2, 13], 1)
        wallbox('Yard', ax, at, t, a, b, 0, H + .3)
        # nobody climbs over: a tall clear wall on top of it, where the wire is
        lo, hi = ([a, H, at + .4], [b, 34, at + .8]) if ax == 0 else ([at + .4, H, a], [at + .8, 34, b]); solid('YardTop', lo, hi, clear=True)
    y = H + .4
    wire([(24.4, y, 62.6), (GATE[0] - 1, y, 62.6)], 2.4, 3, 11, 1.5, [(0, 0, -1)]); wire([(GATE[1] + 1, y, 62.6), (98.6, y, 62.6), (98.6, y, 152.6), (-17.6, y, 152.6)], 2.4, 3, 11, 1.5, [(0, 0, -1), (1, 0, 0), (0, 0, 1)])
    # gate posts, the rail, the beam the clear wall sits on
    for x, k in ((GATE[0] - 1, 0), (GATE[1] + 1, 1)):
        C.box((x - 1.1, 0, 61.5), (x + 1.1, 15.8, 63.7), CONCL, '-y', [1.2, 14], 1); solid('GatePost', (x - 1, 0, 61.6), (x + 1, 34, 63.6))
    solid('GateTop', (GATE[0], 14., 62.4), (GATE[1], 34, 62.8), clear=True)
    # the jail's board: on the posts of the wall, beside the gate, read from the road (27 Dec: nothing out there said "jail")
    B = ME('Steel', 'sign'); B.box((27.2, 8.2, 61.24), (57.8, 13., 61.62), STEELD, '+z', [36, 48], 0); B.box((27.6, 8.6, 61.16), (57.4, 12.6, 61.24), (24, 58, 92), '+z', [30, 42, 54], 0)
    mark('JailSign', (42.5, 10.6, 61.1), (0, 0, -1))
    S = ME('Steel', 'rail'); S.box((37., 0, 63.95), (86., .12, 64.25), STEELD, '-y', [50, 62, 74], 0)
    L = ME('Steel', 'lamp'); L.cyl((GATE[0] - 1, 15.8, 62.6), (GATE[0] - 1, 16.1, 62.6), .5, 8, DARK, '+'); mark('GateLamp', (GATE[0] - 1, 16.6, 62.6))
    # the yard side of the station's own walls is in main_block / cellblock


def tower():
    cx, cz = 90.6, 144.6; C, S, G = ME('Concrete', 'tower'), ME('Steel', 'tower'), ME('Glass', 'glass'); w = 5.4
    q = [(-w - .5, 0), (w + .5, 0)]
    for (ax, s) in ((0, -1), (0, 1), (2, -1), (2, 1)):
        at = (cz if ax == 0 else cx) + s * w; c = cx if ax == 0 else cz
        hs = [(c - .6, 13.5, c + .6, 16.5)] + ([(c - 2., 0, c + 2., 7.6)] if (ax, s) == (2, -1) else [])
        face('Concrete', 'raw', ax, at, s, c - w, c + w, 0, 23., hs, ((.6, mul(CONC, .84)), (999, CONC)), lines=(11.4, 22.4), step=9)
        for h in hs: reveal('Concrete', ax, min(at, at - s * .5), max(at, at - s * .5), h, mul(CONC, .8), sill=h[1] > 0)
        n = (0, 0, s) if ax == 0 else (s, 0, 0); z = at - s * .5
        for i, h in enumerate(hs):
            p = [(h[0], h[1], z), (h[2], h[1], z), (h[2], h[3], z), (h[0], h[3], z)]; quad(G if i == 0 else S, p if ax == 0 else [(b, y, a) for a, y, b in p], n, GLASS if i == 0 else mul(FRAME, .9))
    b = 8.; C.tag = 'balcony'; C.box((cx - b, 22.6, cz - b), (cx + b, 23.4, cz + b), CONCL, cuts=[cx - w, cx, cx + w], axis=0)
    for s in (-1, 1):                                                     # brackets under the balcony
        for k in (-3, 3):
            C.prism([(cx + s * w, 19.6), (cx + s * w, 22.6), (cx + s * (b - .6), 22.6)], 2, cz + k - .3, cz + k + .3, CONC); C.prism([(19.6, cz + s * w), (22.6, cz + s * w), (22.6, cz + s * (b - .6))], 0, cx + k - .3, cx + k + .3, CONC)
    e = b - .35                                                           # railing
    for s in (-1, 1):
        for y in (24.6, 26.2): S.box((cx - e, y, cz + s * e - .09), (cx + e, y + .18, cz + s * e + .09), STEELD); S.box((cx + s * e - .09, y, cz - e + .1), (cx + s * e + .09, y + .18, cz + e - .1), STEELD, '-z+z')
        for k in (-1, -.33, .33, 1): S.cyl((cx + k * e, 23.4, cz + s * e), (cx + k * e, 26.2, cz + s * e), .11, 4, STEELD, phase=.78)
        for k in (-.33, .33): S.cyl((cx + s * e, 23.4, cz + k * e), (cx + s * e, 26.2, cz + k * e), .11, 4, STEELD, phase=.78)
    c = 4.6                                                               # cabin: low wall, glass band, posts, blue hipped roof
    for ax, s in ((0, -1), (0, 1), (2, -1), (2, 1)):
        at = (cz if ax == 0 else cx) + s * c; m = cx if ax == 0 else cz
        face('Render', 'ext', ax, at, s, m - c, m + c, 23.4, 26.6, (), ((999, CREAM),), step=9); face('Render', 'ext', ax, at, s, m - c, m + c, 30.6, 32., (), ((999, CREAM),), step=9)
        z = at - s * .25; p = [(m - c, 26.6, z), (m + c, 26.6, z), (m + c, 30.6, z), (m - c, 30.6, z)]; quad(G, p if ax == 0 else [(q3, y, a) for a, y, q3 in p], (0, 0, s) if ax == 0 else (s, 0, 0), (58, 84, 98))
        for k in ((-1, -.36, .36, 1) if ax == 0 else (-.36, .36)):
            x = m + k * (c - .22); lo, hi = (x - .22, 26.6, min(at, at - s * .4)), (x + .22, 30.6, max(at, at - s * .4))
            S.box(lo if ax == 0 else lo[::-1], hi if ax == 0 else hi[::-1], FRAME, '-y+y')
    B = ME('Roof', 'roof'); r = 7.; y0, y1 = 31.6, 37.
    apex = V((cx, y1, cz)); cs = [V((cx + a * r, y0, cz + d * r)) for a, d in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    for i in range(4):
        a, d = cs[i], cs[(i + 1) % 4]; n = (d - a).cross(apex - a); n = n if n.y > 0 else -n
        m0, m1 = a.lerp(apex, .5), d.lerp(apex, .5); quad(B, [a, d, m1, m0], n, (74, 138, 182)); quad(B, [m0, m1, apex], n, (82, 148, 192))
        quad(B, [a, d, d - UP * .35, a - UP * .35], (d + a) / 2 - V((cx, y0, cz)), (40, 84, 118))
        S.tag = 'ridge'; S.cyl(a + UP * .05, apex + UP * .05, .16, 4, (44, 92, 128), phase=.78)
    quad(ME('Concrete', 'soffit'), [c_ - UP * .35 for c_ in cs], -UP, CONC); S.cyl(apex, apex + UP * 1.6, .08, 4, DARK, '+')
    solid('Tower', (cx - w + .1, 0, cz - w + .1), (cx + w - .1, 23.2, cz + w - .1)); solid('TowerCabin', (cx - c + .3, 23.4, cz - c + .3), (cx + c - .3, 31.8, cz + c - .3))
    # bracket for the search lamp, at the corner over the yard
    S.tag = 'bracket'; x, z = cx - b, cz - b; S.box((x - 1.2, 26.4, z - .2), (x + .6, 26.7, z + .2), DARK); S.cyl((x - .9, 26.7, z), (x - .9, 27.2, z), .22, 6, DARK, '+'); mark('SearchLamp', (x - .9, 27.9, z))


def roof_things():
    S = ME('Steel', 'mast'); T = ME('Tanks', 'tank')
    for x, z in ((8., 88.), (15., 88.)):
        for a in (-1, 1):
            for b in (-1, 1): S.cyl((x + a * 1.9, 25.6, z + b * 1.9), (x + a * 1.6, 28.4, z + b * 1.6), .14, 4, STEELD, phase=.78)
        S.box((x - 2.2, 28.4, z - 2.2), (x + 2.2, 28.7, z + 2.2), STEELD); r = 2.35
        prof = [(r, 0), (r, 1.1), (r + .12, 1.2), (r + .12, 1.4), (r, 1.5), (r, 2.6), (r + .12, 2.7), (r + .12, 2.9), (r, 3.), (r, 4.2), (r * .55, 5.), (.7, 5.), (.7, 5.4), (0, 5.4)]
        T.lathe((x, 28.7, z), prof, 14, (46, 46, 48))
    x, z = -34., 80.; L = 15.
    legs = [V((math.cos(t) * 1.1, 0, math.sin(t) * 1.1)) for t in (0, 2.094, 4.189)]; b = V((x, 25.6, z))
    for i, l in enumerate(legs):
        S.cyl(b + l, b + UP * L + l * .12, .09, 4, RED if 0 else (176, 178, 180)); q = legs[(i + 1) % 3]
        for k in range(7):
            f0, f1 = k / 7, (k + 1) / 7; w0, w1 = 1 - .88 * f0, 1 - .88 * f1; S.cyl(b + UP * L * f0 + l * w0, b + UP * L * f1 + q * w1, .05, 3, (176, 178, 180))
    S.cyl(b + UP * L, b + UP * (L + 5), .07, 4, (176, 178, 180), '+')
    for h in (3.2, 4.2): S.box((x - 1.1, 25.6 + L + h, z - .1), (x + 1.1, 25.6 + L + h + .1, z + .1), (176, 178, 180))
    for t in (.5, 2.6, 4.7): S.cyl(b + UP * (L * .8), b + V((math.cos(t) * 6.5, 0, math.sin(t) * 6.5)), .035, 3, DARK)
    # air conditioners and rain pipes
    A = ME('Things', 'ac')
    for p, t in (((-21., 14.6, 55.6), 0), ((24.4, 15., 78.), -90), ((-48.4, 15.2, 79.), 90), ((-30., 2.4, 152.3), 180)):
        put_at(A, p, t); A.box((-1.7, 0, -1.2), (1.7, 2.3, .3), (222, 222, 216), '+z'); A.lathe((-.45, 1.15, -1.23), [(.92, 0), (.92, .03), (.75, .03), (0, .03)], 12, [(120, 122, 122), (150, 152, 152), (86, 88, 90)], axis=(0, 0, -1)); A.box((.75, .3, -1.26), (1.5, 2., -1.2), (170, 172, 170), '+z'); home(A)
    C = ME('Steel', 'pipe')
    for x, z, y1 in ((-47., 55.3, 27.), (23., 55.3, 27.), (24.45, 99., 27.), (-95., 59.4, 13.6), (-18 + .4, 118., 13.8), (-47.4, 152.35, 13.8)):
        C.cyl((x, .2, z), (x, y1, z), .26, 6, (168, 164, 154))
        for y in (3., y1 * .5, y1 - 1.5): C.cyl((x, y, z), (x, y + .3, z), .34, 6, STEELD, '-+')


def front_wall():
    K, S, C = ME('Render', 'wall'), ME('Steel', 'rail'), ME('Concrete', 'coping')
    for a, b in ((-100., -89.), (-55., 60.), (88., 100.)):
        n = max(1, round((b - a) / 11.5))
        K.box((a + .1, 0, .35), (b - .1, 1.2, 1.05), BLUE, '-y+y-x+x', spread(a, b, 9)[1:-1], 0); K.box((a + .1, 1.2, .35), (b - .1, 2.8, 1.05), CREAM, '-y+y-x+x', spread(a, b, 9)[1:-1], 0)
        C.box((a + .1, 2.8, .2), (b - .1, 3.05, 1.2), CONCL, cuts=spread(a, b, 9)[1:-1], axis=0)
        for i in range(n + 1):
            x = a + (b - a) * i / n; x = min(max(x, a + .8), b - .8)
            K.box((x - .8, 0, -.1), (x + .8, 1.2, 1.5), BLUE, '-y+y'); K.box((x - .8, 1.2, -.1), (x + .8, 5.6, 1.5), CREAM, '-y+y'); C.prism([(x - 1., 5.6), (x + 1., 5.6), (x, 6.3)], 2, -.3, 1.7, CONCL)
            if i < n:
                x2 = min(max(a + (b - a) * (i + 1) / n, a + .8), b - .8) - .8; x1 = x + .8
                for y in (3.5, 4.9): S.box((x1, y, .62), (x2, y + .16, .78), DARK, '-x+x')
                m = round((x2 - x1) / .95)
                for k in range(1, m): q = x1 + (x2 - x1) * k / m; S.cyl((q, 3.05, .7), (q, 5.35, .7), .07, 4, DARK, '+', phase=.78)
        solid('Front', (a, 0, .3), (b, 5.4, 1.1))
    # the low name stone by the drive, seen by everyone who comes along the road
    x0, x1, z = -50., -32., -29.; C.tag = 'stone'
    C.box((x0 - .8, 0, z - 1.2), (x1 + .8, .7, z + 1.8), CONC, '-y', [-44, -38], 0); C.box((x0, .7, z - .6), (x1, 6.2, z + 1.1), CONCL, '-y', [-44, -38], 0); C.box((x0 - .3, 6.2, z - .9), (x1 + .3, 6.7, z + 1.4), CONC, cuts=[-41], axis=0)
    S.box((x0 + 1, 1.7, z - .75), (x1 - 1, 5.6, z - .6), (24, 58, 92), '+z', [-41], 0); mark('Stone', ((x0 + x1) / 2, 3.65, z - .82), (0, 0, -1)); solid('Stone', (x0 - .5, 0, z - 1), (x1 + .5, 6.5, z + 1.5))


def edge(x): return -.0036 * (x + 0) - .11 if x > 0 else -.0033 * x - .11 if x > -60 else .09 + (-60 - x) * .0026


def level(x, z):
    """0 inside; the strip by the road slopes to the pavement's own height."""
    if z > -22: return 0.
    return (edge(x) + .07) * min(1, (-22 - z) / 16.)


ASPH, SLAB, DIRT, LAWN = (150, 150, 152), (196, 192, 184), (188, 176, 158), (168, 178, 140)
DRIVES = ((-88., -56.), (61., 87.)); LAY = (-56., 61., -23., -7.)      # the two ways in, the visitors' lay-by


def kind(x, z):
    if z > 153.2 or abs(x) > 101: return None if abs(x) > 101 or z > 156 else 'Lawn'
    if (-96 < x < -48 and 60 < z < 96) or (-48 < x < 24 and 56 < z < 100) or (-48 < x < -18 and 100 < z < 152): return None
    if z > 62 and x > 24 or z > 100 and x > -18: return 'Yard'
    if z < 1:
        if any(a < x < b for a, b in DRIVES): return 'Asphalt'
        if LAY[0] <= x <= LAY[1] and LAY[2] < z < LAY[3]: return 'Asphalt'
        return 'Lawn'
    if x < -48 and z > 96: return 'Lawn'
    if x < -98 or x > 98: return 'Lawn'
    if -28 < x < 4 and z > 40 or 24 > x > 4 and z > 50 or -48 < x < -28 and z > 50: return 'Paving'
    if x > 24 and z > 46 and x < 58: return 'Lawn'
    return 'Asphalt'


def ground():
    xs = sorted(set([-101, -98, -96, -89, -88, -72, -56, -48, -28, 4, 24, 58, 61, 74, 87, 98, 101, -18] + list(range(-100, 101, 10)))); zs = sorted(set([-39.6, -34, -30, -26, -23, -22, -14, -7, 1, 14, 28, 40, 46, 50, 56, 60, 62, 78, 96, 100, 112, 126, 140, 152, 153.2, 156]))
    look = dict(Asphalt=('Ground', ASPH), Paving=('Paving', SLAB), Yard=('YardGround', DIRT), Lawn=('Lawn', LAWN)); n = {}
    for x0, x1 in zip(xs, xs[1:]):
        for z0, z1 in zip(zs, zs[1:]):
            k = kind((x0 + x1) / 2, (z0 + z1) / 2)
            if not k: continue
            name, c = look[k]; m = ME(name, 'floor'); p = [V((x, level(x, z), z)) for x, z in ((x0, z0), (x0, z1), (x1, z1), (x1, z0))]; quad(m, p, UP, c)
    # the sides of the plate
    m = ME('Concrete', 'plate')
    for a, b in zip(xs, xs[1:]):
        quad(m, [(a, level(a, 156), 156), (b, level(b, 156), 156), (b, -3.4, 156), (a, -3.4, 156)], (0, 0, 1), CONC); quad(m, [(a, level(a, -39.6), -39.6), (b, level(b, -39.6), -39.6), (b, -3, -39.6), (a, -3, -39.6)], (0, 0, -1), CONC)
    for a, b in zip(zs, zs[1:]):
        for s in (-1, 1): quad(m, [(s * 101, level(s * 101, a), a), (s * 101, level(s * 101, b), b), (s * 101, -3.4, b), (s * 101, -3.4, a)], (s, 0, 0), CONC)
    solid('Ground', (-101, -4, -22), (101, 0, 156), ground=True)
    # dropped kerbs: a flat ramp from the road up to the pavement in front of each drive
    for a, b in DRIVES:
        st = [a + (b - a) * i / 4 for i in range(5)]
        for x, y in zip(st, st[1:]):
            k = [V((q, edge(q) + e, z)) for q, e, z in ((x, -.42, -50.6), (x, .06, -46.7), (y, .06, -46.7), (y, -.42, -50.6))]; quad(ME('Paving', 'ramp'), k, UP, mul(SLAB, .92))
    # painted lines: the three garage lanes, the officers' bays, the lay-by
    L = ME('Lines', 'line'); W = (226, 224, 214)
    def line(x0, z0, x1, z1, w=.45, c=W):
        a, b = V((x0, 0, z0)), V((x1, 0, z1)); d = (b - a).normalized(); s = V((-d.z, 0, d.x)) * w / 2; q = [a + s, b + s, b - s, a - s]
        for p in q: p.y = level(p.x, p.z) + .06
        quad(L, q, UP, c)
    for c in BAYS:
        for s in (-1, 1): line(c + s * 5.6, 40, c + s * 5.6, 58)
    for z in (6., 17., 28., 39.): line(24, z, 45.9, z)
    line(46.2, 5.8, 46.2, 39.2)
    for x in (-48., -22., 4., 30., 56.): line(x, -21.4, x, -9)
    for z in (4., 58.):
        for i in range(8): line(GATE[0] + 1.5 + i * 3, z - 1.5, GATE[0] + 3 + i * 3, z + 1.5, .5, YELL)


def build():
    main_block(); porch(); garage(); cellblock(); yard(); tower(); roof_things(); front_wall(); ground()

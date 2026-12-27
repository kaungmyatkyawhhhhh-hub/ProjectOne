"""Canteen, kitchen, power room, laundry: outside and inside (sheet/outside_sheet.jpg, sheet/rooms_sheet.jpg). All places from plan.py.
What is out of doors is in Render, Brick, Concrete, Steel, Glass, GlassLit, Roof (seen from far); what is in the rooms is in the other
meshes (the game shows them only near). Windows and vent blocks are real openings: one frame, seen from both sides."""
from base import *
import plan as PL

GROUP = 'PrisonRooms'; GLOW = ('Tubes', 'GlassLit'); THIN = ('Wire', 'Lines')
LOOKS = dict(Glass=(.12, 0), SteelTop=(.35, .35), Steel=(.5, .1), Tiles=(.25, 0), InFloor=(.4, 0), Roof=(.6, .2))
F0, CE = PL.FLOOR, 13.4
OUT, WARM, RED_, STRIPE, CEIL = (232, 216, 184), (240, 222, 184), (184, 66, 52), (246, 240, 226), (232, 222, 200)   # (the cell house's own)
TEAL, TEALD, TEALL = (46, 112, 112), (40, 74, 78), (70, 138, 134)
TOP, POT, POTD, IRON = (196, 192, 182), (176, 178, 178), (128, 130, 132), (58, 58, 60)
FLOOR, BRICK, SLAB = (186, 174, 154), (176, 84, 62), (188, 180, 164)
IN = ((4.2, RED_), (4.5, STRIPE), (999, WARM)); EXT = ((2.6, RED_), (999, OUT))
T = 1.2                                                             # every wall
X0, XK, XE = PL.CANTEEN['box'][0] + .1, PL.KITCHEN['box'][0], PL.KITCHEN['box'][1]   # the cell house's face, canteen | kitchen, the east wall (its middle, so the sliding gate runs inside it)
Z0, Z1 = PL.CANTEEN['box'][2:]
LX0, LX1, LZ0, LZ1 = PL.LAUNDRY['box']; APART = 1.15; PX0, PX1, PZ0, PZ1 = PL.POWER['box']; H, PH = PL.CANTEEN['h'], PL.POWER['h']


# ---- walls -------------------------------------------------------------------------------------------------------------------
def skin(name, tag, ax, at, side, a, b, y0, y1, holes=(), bands=IN, step=15.):
    """face() of the jail kit with few points: for walls on cheap phones."""
    m = ME(name)
    if ax == 0: o, u, f = ((b, y0, at), (-1, 0, 0), lambda s: b - s) if side < 0 else ((a, y0, at), (1, 0, 0), lambda s: s - a)
    else: o, u, f = ((at, y0, a), (0, 0, 1), lambda s: s - a) if side < 0 else ((at, y0, b), (0, 0, -1), lambda s: b - s)
    w, h = b - a, y1 - y0; L, Q = [], []
    hs = [(min(f(p), f(r)), max(q - y0, 0), max(f(p), f(r)), min(s - y0, h)) for p, q, r, s in holes if s > y0 and q < y1]
    inh = lambda x, y, g=0.: any(p - g < x < r + g and q - g < y < s + g for p, q, r, s in hs)
    for p, q, r, s in hs: L.append([(p, q), (r, q), (r, s), (p, s), (p, q)])
    cut = [y - y0 for y, _ in bands if y0 < y < y1]
    for y in cut: L.append([(0, y), (w, y)])
    out = bands is EXT; g, up = (1.3, 1.7) if out else (.8, .7); big = [q for q in hs if q[3] - q[1] > 2]     # (an awning ends .7 beside and .85 over its window)
    en = 2.1 if out else 1.1; xs = [0, en] + sorted(x for p, q, r, s in big for x in (p - g, r + g) if en + .9 < x < w - en - .9) + [w - en, w]; xs = [x for i, x in enumerate(xs) if i in (0, 1) or i > len(xs) - 3 or x - xs[i - 1] > 1.3]
    xs = sorted(set(xs + [p + (q - p) * k / m_ for p, q in zip(xs, xs[1:]) for m_ in [math.ceil((q - p) / step)] for k in range(1, m_)]))
    ys = ([.9] if h > 6 and not any(y < 1.4 for y in cut) else []) + ([h - 1.1] if h > 3 else [])
    Q = [(x, y) for x in xs for y in ys if not inh(x, y, .5)] + [(x, y) for x in xs[1:-1] for y in cut if not inh(x, y, .3)]
    for p, q, r, s in big:
        Q += [(x, y) for x in (p - g, r + g) for y in (s, s + up) if .2 < x < w - .2 and y < h - .6 and not inh(x, y, .2)] + ([((p + r) / 2, s + up)] if s + up < h - .6 and not inh((p + r) / 2, s + up, .2) else [])
    def col(x, y):
        if inh(x, y): return None
        for t, c in bands:
            if y + y0 < t: return c
    m.panel(o, u, UP, (w, h), col, L, Q, tag)


def plane(name, tag, x0, x1, z0, z1, y, side, col, holes=(), step=14., pts=(), lines=(), more=()):
    m = ME(name); inh = lambda x, z, g=0.: any(a - g < x < c + g and b - g < z < d + g for a, b, c, d in holes)
    q = (lambda x, z: (z - z0, x - x0)) if side > 0 else (lambda x, z: (x - x0, z - z0))
    L = [[q(a, b), q(c, b), q(c, d), q(a, d), q(a, b)] for a, b, c, d in holes] + [[q(*p) for p in l] for l in lines]
    Q = [q(x, z) for x in spread(x0, x1, step, (1.4,)) for z in spread(z0, z1, step, (1.4,)) if not inh(x, z, .5) and not any(a - .6 < x < c + .6 and b - .6 < z < d + .6 for a, b, c, d in pts)]
    for a, b, c, d in pts:                                           # something stands here: dark under it, light beside it
        for g in (-.9, .5): Q += [q(x, z) for x in (a - g, c + g) for z in (b - g, d + g) if x0 < x < x1 and z0 < z < z1]
    Q += [q(*p) for p in more]
    if side > 0: m.panel((x0, y, z0), (0, 0, 1), (1, 0, 0), (z1 - z0, x1 - x0), lambda s, t: None if inh(x0 + t, z0 + s) else col, L, Q, tag)
    else: m.panel((x0, y, z0), (1, 0, 0), (0, 0, 1), (x1 - x0, z1 - z0), lambda s, t: None if inh(x0 + s, z0 + t) else col, L, Q, tag)


def blocks(name, ax, at, t, a, b, y0, y1, holes=(), i=.13):
    """wallbox() for walls with a vent over a window: the solid boxes inside a wall, all inside the painted faces."""
    def put(p, q, r, s):
        lo, hi = [p, q, at + i], [r, s, at + t - i]
        if ax == 2: lo, hi = lo[::-1], hi[::-1]
        solid(name, lo, hi)
    G = []; c = a + i
    for h in sorted(holes):
        if G and h[0] < max(x[2] for x in G[-1]) - .01: G[-1].append(h)
        else: G.append([h])
    for g in G:
        p, r = min(h[0] for h in g), max(h[2] for h in g); y = y0
        if p - i - c > .05: put(c, y0, p - i, y1 - i)
        for h in sorted(g, key=lambda h: h[1]):
            if h[1] - i - y > .05: put(p - i, y, r + i, h[1] - i)
            y = h[3] + i
        if y1 - i - y > .05: put(p - i, y, r + i, y1 - i)
        c = r + i
    if b - i - c > .05: put(c, y0, b - i, y1 - i)


def window(ax, at, side, c, y0, w, h, slats=5, awn=True, mull=1):
    """Teal louvre window in the wall's opening: you look out between its blades. at = the outside face."""
    turn = {(0, -1): 0, (0, 1): 180, (2, -1): 90, (2, 1): -90}[(ax, side)]; p = (c, y0, at) if ax == 0 else (at, y0, c); S, C = ME('Steel', 'win'), ME('Concrete', 'win')
    put_at(S, p, turn); put_at(C, p, turn); x, f = w / 2, .3
    for a, b, k in ((-x, -x + f, '-x'), (x - f, x, '+x')): S.box((a, 0, .3), (b, h, .8), TEAL, '-y+y' + k)
    for a, b, k in ((0, f, '-y'), (h - f, h, '+y')): S.box((-x + f, a, .3), (x - f, b, .8), TEAL, '-x+x' + k)
    for i in range(1, mull + 1): q = -x + w * i / (mull + 1); S.box((q - .13, f, .24), (q + .13, h - f, .86), TEAL, '-y+y')
    d = (h - 2 * f) / slats
    for i in range(slats):
        y = f + d * i + .06; q = [(-x + f, y, .36), (x - f, y, .36), (x - f, y + d * .55, .74), (-x + f, y + d * .55, .74)]
        S.face(q[::-1], TEALL); S.face(q, TEALD)
    C.box((-x - .4, -.48, -.35), (x + .4, -.08, 0), CONCL, '+z')          # (not touching the opening: the wall's corner points must stay in the light)
    if awn: C.prism([(h + .3, 0), (h + .1, -1.9), (h + .4, -2.), (h + .85, 0)], 0, -x - .7, x + .7, CONCL, drop=(3,))
    home(S, C); g = (c - x, y0, c + x, y0 + h); a, b = (at, at + T) if side < 0 else (at - T, at)
    reveal('Render', ax, a, b, g, mul(OUT, .94)); lo, hi = (c - x, y0, (a + b) / 2 - .15), (c + x, y0 + h, (a + b) / 2 + .15)
    solid('Window', lo if ax == 0 else lo[::-1], hi if ax == 0 else hi[::-1], glass=True)
    return g


def vent(ax, at, side, c, y0, w, h, n):
    """A row of pierced vent blocks high in a wall, open to the sky, the same from both sides."""
    a, b = (at, at + T) if side < 0 else (at - T, at); M = ME('Render', 'vent'); d = w / n; g = (c - w / 2, y0, c + w / 2, y0 + h)
    for z, s in ((a + .35, -1), (b - .35, 1)):
        f = (lambda q, y: (q, y, z)) if ax == 0 else (lambda q, y: (z, y, q)); N = (0, 0, s) if ax == 0 else (s, 0, 0); k = mul(OUT, .97)
        for i in range(n):
            x0, x1 = g[0] + d * i, g[0] + d * (i + 1); u, v = d * .52, h * .52; xm, ym = (x0 + x1) / 2, y0 + h / 2
            for q in ([(x0, y0), (xm, y0), (x0, ym)], [(xm, y0), (x1, y0), (x1, ym)], [(x1, ym), (x1, y0 + h), (xm, y0 + h)], [(xm, y0 + h), (x0, y0 + h), (x0, ym)]): quad(M, [f(*p) for p in q], N, k)
    reveal('Render', ax, a, b, g, mul(OUT, .9)); return g


def frame(ax, a0, a1, p, r, top, col=TEAL, w=.32, o=.12):
    """A steel door frame in an opening, a little proud of the wall on both sides."""
    S = ME('Steel', 'frame')
    for lo, hi, k in (([p, F0, a0 - o], [p + w, top, a1 + o], '-y+y'), ([r - w, F0, a0 - o], [r, top, a1 + o], '-y+y'), ([p + w, top - w, a0 - o], [r - w, top, a1 + o], '-x+x' if ax == 0 else '-z+z')): S.box(lo if ax == 0 else lo[::-1], hi if ax == 0 else hi[::-1], col, k)


def rib(ax, at, side, c, y1, w=1.3, d=.35, bands=EXT, name='Render', y0=0.):
    m = ME(name, 'rib'); y = y0
    for t, k in bands:
        t = min(t, y1); lo, hi = [c - w / 2, y, min(at, at + side * d)], [c + w / 2, t, max(at, at + side * d)]; s = '-y' + ('+y' if t < y1 else '') + ('+' if side < 0 else '-') + 'xz'[ax == 0]
        m.box(lo if ax == 0 else lo[::-1], hi if ax == 0 else hi[::-1], k, s); y = t
        if y >= y1: break


def corr(o, run, fall, waves, amp=.16, seed=0):
    """Corrugated iron: o = a corner at the eave, run = along the eave, fall = up to the ridge."""
    m = ME('Roof', 'sheet'); o, run, fall = V(o), V(run), V(fall); n = waves * 2; r = random.Random(seed)
    tone = [mix((150, 152, 150), (156, 116, 92), r.choice((.1, .2, .3, .55, .8))) for _ in range(waves // 3 + 1)]
    for i in range(n):
        p, q = [o + run * (k / n) + UP * (amp if k % 2 else -amp) for k in (i, i + 1)]; c = mul(tone[i // 6], (1.05, .84)[i % 2]); e = mix(c, (140, 88, 62), .4)
        quad(m, [p, q, q + fall, p + fall], UP, c, cols=[e, e, c, c])


def lamp(p, d):
    """An old caged lamp on a bent arm. d = away from the wall."""
    S, G = ME('Steel', 'lamp'), ME('Tubes', 'bulb'); p, d = V(p), V(d); e = p + d * 1.5
    S.cyl(p + d * .1, p, .32, 5, IRON, '-'); S.cyl(p + d * .05 + UP * .02, e + UP * .5, .09, 4, IRON); S.lathe(e, [(.72, 0), (.5, .42), (.16, .62), (0, .62)], 6, [TEAL, TEALD, IRON])
    G.lathe(e - UP * .5, [(0, 0), (.36, .14), (.4, .5)], 6, (255, 232, 180))


def tube(x, y, z, ax=0, l=2.6):
    A, B = ME('Tubes', 'tube'), ME('Things', 'tubebox'); lo, hi = [-l, 0, -.34], [l, .26, .34]; f = lambda q: (x + q[0], y + q[1], z + q[2]) if ax == 0 else (x + q[2], y + q[1], z + q[0])
    B.box(f(lo), f(hi), (232, 232, 226), '+y'); A.cyl(f((-l + .2, -.18, 0)), f((l - .2, -.18, 0)), .14, 4, (246, 244, 232), '-+'); N = len([k for k in MARK if k.startswith('Tube')]); mark('Tube%d' % (N + 1), (x, y - .8, z))


def sill(ax, at, side, a, b):
    m = ME('Concrete', 'sill'); f = (lambda s, y: (s, y, at)) if ax == 0 else (lambda s, y: (at, y, s)); quad(m, [f(a, 0), f(b, 0), f(b, F0), f(a, F0)], (0, 0, side) if ax == 0 else (side, 0, 0), CONC)


def step(lo, hi): ME('Concrete', 'step').box(lo, hi, CONCL, '-y'); solid('Step', (lo[0], -1, lo[2]), hi)


# ---- the three houses ----------------------------------------------------------------------------------------------------------
def canteen_kitchen():
    c, k, o = PL.CELLS['canteen_door'], PL.CANTEEN['kitchen_door'], PL.KITCHEN['out_door']; ha = PL.CANTEEN['hatch']; y = PL.CANTEEN['yard_door']
    bays = (-275.5, -251.2, -227.); kx0, kx1 = XK + T / 2, XE - T / 2; ex = XE + T / 2; cx1 = XK - T / 2
    # front wall
    f = [window(0, Z0, -1, x, 4.9, 10, 5.4, mull=2) for x in bays] + [vent(0, Z0, -1, x, 11.3, 8.4, 1.3, 5) for x in bays[::2]]
    fk = [window(0, Z0, -1, x, 5., 6, 5.) for x in (-206., -190.4)] + [vent(0, Z0, -1, -198.2, 10.9, 5.6, 1.3, 4)][:0]
    skin('Render', 'ext', 0, Z0, -1, X0, ex, 0, H, f + fk, EXT); skin('InWalls', 'in', 0, Z0 + T, 1, X0, cx1, F0, CE, f)
    skin('Tiles', 'in', 0, Z0 + T, 1, kx0, kx1, F0, 9., fk, TILE); skin('InWalls', 'in', 0, Z0 + T, 1, kx0, kx1, 9., CE, fk, ((999, WARM),))
    blocks('Canteen', 0, Z0, T, X0, ex, 0, H, f + fk)
    # back wall: canteen's door to the yard, kitchen, power room behind it
    yd = (y['x'][0], F0, y['x'][1], y['h']); b = [window(0, Z1, 1, x, 4.9, 10, 5.2, awn=False, mull=2) for x in bays[::2]] + [yd]
    skin('Render', 'ext', 0, Z1, 1, X0, XK, 0, H, [(yd[0], -1, yd[2], yd[3])] + b[:2], EXT); skin('InWalls', 'in', 0, Z1 - T, -1, X0, cx1, F0, CE, b)
    skin('Render', 'ext', 0, Z1, 1, PX1, ex, 0, H, (), EXT); skin('Render', 'ext', 0, Z1, 1, XK, PX1, PH + .7, H, (), EXT)
    skin('Tiles', 'in', 0, Z1 - T, -1, kx0, kx1, F0, 9., (), TILE); skin('InWalls', 'in', 0, Z1 - T, -1, kx0, kx1, 9., CE, (), ((999, WARM),))
    blocks('Canteen', 0, Z1 - T, T, X0, ex, 0, H, [(yd[0], 0, yd[2], yd[3])] + b[:2]); frame(0, Z1 - T, Z1, yd[0], yd[2], yd[3])
    # the lining on the cell house's wall, the shared wall with hatch and door
    cd = (c['z'][0], F0, c['z'][1], c['h']); skin('InWalls', 'in', 2, X0, 1, Z0 + T, Z1 - T, F0, CE, [cd])
    S = ME('Things', 'trim')
    for lo, hi, q in (((X0 - .05, F0, cd[0] - .4), (X0 + .25, cd[3] + .4, cd[0]), '-x-y'), ((X0 - .05, F0, cd[2]), (X0 + .25, cd[3] + .4, cd[2] + .4), '-x-y'), ((X0 - .05, cd[3], cd[0]), (X0 + .25, cd[3] + .4, cd[2]), '-x-z+z')): S.box(lo, hi, TEAL, q)
    kd = (k['z'][0], F0, k['z'][1], k['h']); hh = (ha['z'][0], ha['y'][0], ha['z'][1], ha['y'][1])
    skin('InWalls', 'in', 2, cx1, -1, Z0 + T, Z1 - T, F0, CE, [kd, hh]); skin('Tiles', 'in', 2, kx0, 1, Z0 + T, Z1 - T, F0, 9., [kd, hh], TILE); skin('InWalls', 'in', 2, kx0, 1, Z0 + T, Z1 - T, 9., CE, [kd], ((999, WARM),))
    reveal('InWalls', 2, cx1, kx0, hh, WARM, sill=False); blocks('Middle', 2, cx1, T, Z0 + T, Z1 - T, 0, H, [(kd[0], 0, kd[2], kd[3]), hh]); frame(2, cx1, kx0, kd[0], kd[2], kd[3])
    mark('PrisonGate3', (XK, F0, sum(k['z']) / 2), (1, 0, 0)); mark('PrisonGate4', (XE, F0, sum(o['z']) / 2), (1, 0, 0))
    # east wall of the kitchen
    od = (o['z'][0], F0, o['z'][1], o['h']); w = [window(2, ex, 1, 169., 5., 8, 5.), vent(2, ex, 1, 138.2, 11.7, 9., 1.2, 5)]
    skin('Render', 'ext', 2, ex, 1, Z0, Z1, 0, H, [(od[0], -1, od[2], od[3])] + w, EXT); skin('Tiles', 'in', 2, kx1, -1, Z0 + T, Z1 - T, F0, 9., [od] + w, TILE); skin('InWalls', 'in', 2, kx1, -1, Z0 + T, Z1 - T, 9., CE, [od] + w, ((999, WARM),))
    blocks('Kitchen', 2, kx1, T, Z0, Z1, 0, H, [(od[0], 0, od[2], od[3])] + w); frame(2, kx1, ex, od[0], od[2], od[3])
    # floors, ceilings
    m = ME('InFloor', 'floor')
    plane('InFloor', 'floor', X0, cx1, Z0 + T, Z1 - T, F0, 1, FLOOR, pts=TABLES + [(-216.4, 137.4, cx1, 162.6)], more=[(x, 140.2) for x in (-279., -260.5, -247.5, -229.)] + [(-242.5, 171.7), (-232.7, 171.7)]); plane('InFloor', 'floor', kx0, kx1, Z0 + T, Z1 - T, F0, 1, (190, 182, 166), pts=[(-188.6, 130, kx1, 146.4), (-203.4, 134, -198.4, 148)])
    for a, b_, p, q in ((X0 - .1, X0, cd[0], cd[2]), (cx1, kx0, kd[0], kd[2]), (kx1, ex, od[0], od[2])): quad(m, [(a, F0, p), (b_, F0, p), (b_, F0, q), (a, F0, q)], UP, mul(FLOOR, .9))
    quad(m, [(yd[0], F0, Z1 - T), (yd[2], F0, Z1 - T), (yd[2], F0, Z1), (yd[0], F0, Z1)], UP, mul(FLOOR, .9)); plane('Ceiling', 'ceil', X0, cx1, Z0 + T, Z1 - T, CE, -1, CEIL, step=13); plane('Ceiling', 'ceil', kx0, kx1, Z0 + T, Z1 - T, CE, -1, CEIL, step=13)
    solid('Floor', (X0, -1, Z0), (ex, F0, Z1)); B = ME('Ceiling', 'beam')
    for x in (-263.35, -239.1):
        B.box((x - .5, 12.4, Z0 + T), (x + .5, CE, Z1 - T), mul(CEIL, .95), '+y-z+z', [140, 156, 172], 2)
        for z, s in ((Z0 + T, 1), (Z1 - T, -1)): rib(0, z, s, x, 12.4, 1.2, .2, IN, 'InWalls', F0)
    for z in (149., 166.): B.box((kx0, 12.4, z - .5), (kx1, CE, z + .5), mul(CEIL, .95), '+y-x+x', [-198], 0)
    # the canteen's gable roof
    ZM, zf, zb = 156., Z0 - 1.6, Z1 + .5; r0, s = 15.3, .12; ye = lambda z: r0 + s * (30 - abs(z - ZM)); x0, x1 = X0, -213.; top = ye(ZM)
    corr((x0, ye(zf), zf), (x1 - x0, 0, 0), (0, top - ye(zf), ZM - zf), 30, seed=3); corr((x0, ye(zb), zb), (x1 - x0, 0, 0), (0, top - ye(zb), ZM - zb), 30, seed=5)
    S, W, R_ = ME('Steel', 'fascia'), ME('Render', 'ext'), ME('Roof', 'ridge')
    R_.prism([(top - .1, ZM - 1.), (top - .1, ZM + 1.), (top + .4, ZM)], 0, x0, x1 + .1, (132, 122, 114), cuts=[-250.], drop=(0,))
    for z, a in ((zf, -1), (zb, 1)):
        y_ = ye(z); S.box((x0, y_ - .62, min(z, z + a * .2)), (x1, y_ + .22, max(z, z + a * .2)), TEAL, '-x', [-262, -238], 0); zz = Z0 if a < 0 else Z1
        quad(ME('Concrete', 'soffit'), [(x0, y_ - .4, z), (x1, y_ - .4, z), (x1, 14.95, zz), (x0, 14.95, zz)], (0, -1, 0), (150, 142, 124))
    for z0, z1 in ((zf, ZM), (zb, ZM)): quad(S, [(x1, ye(z0) - .75, z0), (x1, ye(z0) + .15, z0), (x1, ye(z1) + .15, z1), (x1, ye(z1) - .75, z1)], (1, 0, 0), TEAL)
    zs = [Z0, 140, ZM, 172, Z1]; g = kx0 + .1; quad(W, [(g, 15., Z0), (g, 15., Z1), (g, ye(ZM) - .4, ZM)], (1, 0, 0), OUT)
    solid('CanteenRoof', (X0 + .2, CE + .1, Z0 + .2), (cx1, 14.8, Z1 - .2), roof=True); solid('CanteenRoof', (X0 + .3, 14.8, ZM - 14), (cx1, 17., ZM + 14), roof=True)
    # the kitchen's roof falls to the loading yard; the smoke house on it, its two chimneys
    ya, yb, xa, xb = 16.6, 15.2, kx0, ex + 1.; yk = lambda x: yb + (ya - yb) * (xb - x) / (xb - xa)
    corr((xb, yb, Z0 - .5), (0, 0, Z1 - Z0 + 1.), (xa - xb, ya - yb, 0), 24, seed=9); S.box((xb, yb - .62, Z0 - .5), (xb + .2, yb + .22, Z1 + .5), TEAL, '', [146, 166], 2); S.box((xb - 1., yb - .55, Z0 - .5), (xb, yb - .45, Z1 + .5), (150, 142, 124), '+y-x+x-z+z')
    for z, n in ((Z0, -1), (Z1, 1)):
        quad(W, [(kx0 + .4, 15., z), (ex, 15., z), (ex, yk(ex) - .1, z), (kx0 + .4, yk(kx0) - .1, z)], (0, 0, n), OUT); e = z + n * .5; quad(S, [(xa, ya - .62, e), (xb, yb - .62, e), (xb, yb + .2, e), (xa, ya + .2, e)], (0, 0, n), TEAL); quad(S, [(xa, ya - .62, e), (xb, yb - .62, e), (xb, yb - .62, z), (xa, ya - .62, z)], (0, -1, 0), TEALD)
    solid('KitchenRoof', (kx0, CE + .1, Z0 + .2), (kx1, 14.8, Z1 - .2), roof=True)
    a, b_, p, q, u, v = -209., -191., 133., 157., 15.6, 20.2
    for ax, at, sd, c0, c1 in ((0, p, -1, a, b_), (0, q, 1, a, b_), (2, a, -1, p, q), (2, b_, 1, p, q)):
        n = 4 if ax == 0 else 5; w_ = 1.9 * n; cm = (c0 + c1) / 2; hole = (cm - w_ / 2, 17.9, cm + w_ / 2, 19.3); skin('Render', 'ext', ax, at, sd, c0, c1, u, v, [hole], ((999, OUT),), 12)
        M = ME('Render', 'vent'); z = at - sd * .3; f_ = (lambda q_, y_: (q_, y_, z)) if ax == 0 else (lambda q_, y_: (z, y_, q_)); N = (0, 0, sd) if ax == 0 else (sd, 0, 0)
        quad(ME('GlassLit', 'glow'), [((x_, y_, at - sd * .5) if ax == 0 else (at - sd * .5, y_, x_)) for x_, y_ in ((hole[0], hole[1]), (hole[2], hole[1]), (hole[2], hole[3]), (hole[0], hole[3]))], N, (96, 70, 38)); reveal('Render', ax, min(at, at - sd * .5), max(at, at - sd * .5), hole, mul(OUT, .9))
        for i in range(n):
            x0_, x1_ = hole[0] + 1.9 * i, hole[0] + 1.9 * (i + 1); xm = (x0_ + x1_) / 2; ym = 18.6
            for t in ([(x0_, 17.9), (xm, 17.9), (x0_, ym)], [(xm, 17.9), (x1_, 17.9), (x1_, ym)], [(x1_, ym), (x1_, 19.3), (xm, 19.3)], [(xm, 19.3), (x0_, 19.3), (x0_, ym)]): quad(M, [f_(*k_) for k_ in t], N, OUT)
    xm = (a + b_) / 2; t_, l_ = 21.9, 20.1
    for sd in (-1, 1):
        e = xm + sd * 10.; corr((e, l_, p - 1.), (0, 0, q - p + 2.), (xm - e, t_ - l_, 0), 10, seed=20 + sd); S.box((min(e, e + sd * .2), l_ - .62, p - 1.), (max(e, e + sd * .2), l_ + .22, q + 1.), TEAL)
    for z, n in ((p, -1), (q, 1)):
        quad(W, [(a, v, z), (b_, v, z), (b_, v + .02, z), (xm, t_ - .25, z), (a, v + .02, z)], (0, 0, n), OUT); z += n * 1.
        for sd in (-1, 1): quad(S, [(xm, t_ + .15, z), (xm, t_ - .6, z), (xm + sd * 10., l_ - .75, z), (xm + sd * 10., l_ + .15, z)], (0, 0, n), TEAL)
        quad(ME('Concrete', 'soffit'), [(a - 1., l_ - .3, z), (b_ + 1., l_ - .3, z), (b_ + 1., l_ - .3, z - n), (a - 1., l_ - .3, z - n)], (0, -1, 0), (150, 142, 124))
    R_.prism([(xm - .8, t_ - .1), (xm + .8, t_ - .1), (xm, t_ + .35)], 2, p - 1.05, q + 1.05, (132, 122, 114), drop=(0,)); solid('SmokeHouse', (a + .2, 15.7, p + .2), (b_ - .2, 20., q - .2), roof=True)
    K, C = ME('Brick', 'raw'), ME('Concrete', 'chimney')
    for z in FLUES:
        x0, x1 = kx1 - 2.9, kx1 - .1; K.box((x0, 15.1, z - 1.35), (x1, 24.4, z + 1.35), BRICK, '-y+y', [17., 20.], 1); K.box((x0 - .3, 24.4, z - 1.65), (x1 + .3, 25.2, z + 1.65), mul(BRICK, .85), '+y'); C.box((x0 - .5, 25.2, z - 1.85), (x1 + .5, 25.6, z + 1.85), CONCL, ''); C.box((x0 + .3, 25.6, z - 1.), (x1 - .3, 26.3, z + 1.), (70, 62, 56), '-y'); solid('Chimney', (x0 + .1, 14.8, z - 1.2), (x1 - .1, 25., z + 1.2))
    # ribs, rain pipes, the pipe ladder
    for x in (X0 + .7, -263.35, -239.1, XK, ex - .65): rib(0, Z0, -1, x, 14.95)
    for x, y_ in ((X0 + .7, 14.95), (-263.35, 14.95), (-239.1, 12.2)): rib(0, Z1, 1, x, y_)
    for z in (Z0 + .65, 148., 162.): rib(2, ex, 1, z, 14.95)
    for x, z, y1 in ((-215.6, Z0 - .4, 14.6), (ex + .4, 183.6, 14.8)): pipe([(x, .1, z), (x, y1, z)], .24, (160, 158, 150))
    S.tag = 'pipe'
    for z in (175.6, 180.2): pipe([(ex + .5, .1, z), (ex + .5, 14., z)], .2, (150, 146, 138))
    for i in range(5): pipe([(ex + .5, 1.8 + i * 2.6, 175.6), (ex + .5, 1.8 + i * 2.6, 180.2)], .13, (150, 146, 138), 4)
    # the shade along the yard: posts, beam, corrugated iron
    x0, x1, z0, z1, ya, yb = -262., -219., Z1, Z1 + 6.4, 13., 10.9     # (west of it: the yard's water pots, the workout corner)
    corr((x0, yb, z1), (x1 - x0, 0, 0), (0, ya - yb, z0 - z1), 17, seed=14); quad(ME('Concrete', 'soffit'), [(x0, yb - .3, z1), (x1, yb - .3, z1), (x1, ya - .3, z0), (x0, ya - .3, z0)], (0, -1, 0), (170, 160, 138))
    S.tag = 'shade'; S.box((x0, yb - .62, z1), (x1, yb + .22, z1 + .2), TEAL, '', [-240], 0)
    for x in (x0, x1): quad(S, [(x, yb - .6, z1), (x, yb + .2, z1), (x, ya + .2, z0), (x, ya - .6, z0)], (-1 if x == x0 else 1, 0, 0), TEAL)
    for x in (-261.2, -244.6, -232., -219.8): S.box((x - .24, .2, z1 - 1.), (x + .24, yb - .1, z1 - .52), TEAL, '-y+y'); ME('Concrete', 'foot').box((x - .5, .2, z1 - 1.26), (x + .5, 1., z1 - .26), CONCL, '-y'); solid('Post', (x - .2, 0, z1 - .96), (x + .2, 10.5, z1 - .56))
    C.tag = 'floor'; C.box((x0 - .3, 0, z0), (x1 + .3, .2, z1 + .3), CONC, '-y-z', [-240], 0); solid('Shade', (x0 - .3, -1, z0), (x1 + .3, .2, z1 + .3)); solid('ShadeRoof', (x0, yb - .3, z0 + .1), (x1, yb - .1, z1 - .3), roof=True)
    sill(0, Z1, 1, yd[0], yd[2]); sill(2, ex, 1, od[0], od[2]); step((ex, 0, 148.6), (ex + 1.8, .2, 159.4)); lamp((-251., 11.9, Z1), (0, 0, 1)); lamp((ex, 11.6, 154.), (1, 0, 0)); mark('Lamp1', (-251., 11., Z1 + 1.6)); mark('Lamp2', (ex + 1.6, 11., 154.))


TILE = ((.95, (120, 160, 150)), (8.6, (232, 230, 216)), (999, (86, 146, 136)))
FLUES = (128.7, 147.7)


def pipe(P_, r, col, n=6, name='Steel', caps='', twist=0.):
    m = ME(name)                                                     # (twist: four-sided pieces turned against each other, no two faces in one plane at a bend)
    for i, (a, b) in enumerate(zip(P_, P_[1:])): m.cyl(a, b, r, n, col, caps, phase=.3 + twist * i if twist else 0.)


def power():
    x0, x1, z0, z1 = PX0, PX1, PZ0, PZ1; d = PL.POWER['door']; dr = (d['x'][0], F0, d['x'][1], d['h']); C = ME('Concrete', 'roof')
    skin('Render', 'ext', 0, z1, 1, x0, x1, 0, PH, [(dr[0], -1, dr[2], dr[3])], EXT); w = [window(2, x0, -1, 195.5, 5.4, 7, 4., slats=5)]
    skin('Render', 'ext', 2, x0, -1, z0, z1, 0, PH, w, EXT); v = [vent(2, x1, 1, 190.4, 9.2, 4.2, 1.3, 3)]; skin('Render', 'ext', 2, x1, 1, z0, z1, 0, PH, v, EXT)
    c = 11.; skin('InWalls', 'in', 0, z0, 1, x0 + T, x1 - T, F0, c, (), IN); skin('InWalls', 'in', 0, z1 - T, -1, x0 + T, x1 - T, F0, c, [dr], IN); skin('InWalls', 'in', 2, x0 + T, 1, z0, z1 - T, F0, c, w, IN); skin('InWalls', 'in', 2, x1 - T, -1, z0, z1 - T, F0, c, v, IN)
    blocks('Power', 0, z1 - T, T, x0, x1, 0, PH, [(dr[0], 0, dr[2], dr[3])]); blocks('Power', 2, x0, T, z0, z1, 0, PH, w); blocks('Power', 2, x1 - T, T, z0, z1, 0, PH, v); frame(0, z1 - T, z1, dr[0], dr[2], dr[3])
    plane('InFloor', 'floor', x0 + T, x1 - T, z0, z1 - T, F0, 1, (176, 170, 156)); quad(ME('InFloor', 'floor'), [(dr[0], F0, z1 - T), (dr[2], F0, z1 - T), (dr[2], F0, z1), (dr[0], F0, z1)], UP, mul(FLOOR, .9)); plane('Ceiling', 'ceil', x0 + T, x1 - T, z0, z1 - T, c, -1, CEIL)
    C.box((x0 - .8, PH, z0), (x1 + .8, PH + .7, z1 + .8), CONCL, '-z', [-202], 0); solid('PowerRoof', (x0, c + .1, z0), (x1, PH + .6, z1), roof=True); solid('Floor', (x0, -1, z0), (x1, F0, z1)); sill(0, z1, 1, dr[0], dr[2]); step((dr[0] - .6, 0, z1), (dr[2] + .6, .2, z1 + 1.8))
    lamp(((dr[0] + dr[2]) / 2, 10.9, z1), (0, 0, 1)); mark('Lamp3', (-202.5, 10., z1 + 1.6))
    for x in (x0 + .6, x1 - .6): rib(0, z1, 1, x, PH)
    S = ME('Steel', 'mast')                                          # where the cables leave the roof: a bracket with white insulators
    S.box((-196.2, PH + .7, 189.8), (-195.8, 20., 190.2), IRON, '-y'); S.box((-199., 18.6, 189.85), (-193., 18.9, 190.15), IRON)
    for x in (-198.6, -196., -193.4): C.lathe((x, 18.9 if x != -196. else 20., 190.), [(.2, 0), (.26, .3), (0, .6)], 6, (236, 232, 222)); pipe([(x, 19.2 if x != -196. else 20.3, 190.), (x - .6, 16.4, 188.), (x * .5 - 98., PH + .7, 187.4)], .1, IRON, 3)
    # inside: the fuse box, open; the game hangs its three red handles at x -191.4
    fx, fy, fz = PL.POWER['fuse']; X = x1 - T; G = (132, 138, 140); GD = (96, 102, 104); M = ME('Things', 'fuse'); y0, y1, a, b = 1.9, 7.5, fz - 2.9, fz + 2.9; o = X - 1.55
    quad(M, [(X - .06, y0, a), (X - .06, y0, b), (X - .06, y1, b), (X - .06, y1, a)], (-1, 0, 0), (204, 208, 202))
    for lo, hi, k in (((o, y0 - .25, a - .25), (X, y0, b + .25), '+x'), ((o, y1, a - .25), (X, y1 + .25, b + .25), '+x'), ((o, y0, a - .25), (X, y1, a), '+x-y+y'), ((o, y0, b), (X, y1, b + .25), '+x-y+y')): M.box(lo, hi, G, k)
    for i in range(3):                                               # slots, APART like PrisonData.Fuse; round the handle's axle (its blades go up 1.3)
        z = fz + (i - 1) * APART; e = X - .12; M.box((e, fy - 1.9, z - .5), (X - .06, fy + 1.75, z + .5), (48, 46, 46), '+x'); mark('Fuse%d' % (i + 1), (fx, fy, z), (-1, 0, 0))
        for y, k0, k1, d in ((fy - .16, .36, .47, .5), (fy + .95, .27, .37, .55)):
            for k in (-1, 1): p, q = sorted((z + k * k0, z + k * k1)); M.box((X - d, y, p), (e, y + .32, q), (206, 142, 76), '+x')
        M.cyl((X - .1, y1 - .45, z), (X - .4, y1 - .45, z), .2, 6, ((226, 70, 54), (240, 190, 70), (90, 190, 110))[i], '+')
    solid('FuseBox', (o + .1, y0, a), (X, y1, b), thing=True)
    ha = a - .25; t = math.radians(24); u = V((-math.sin(t), 0, -math.cos(t))); n = V((-math.cos(t), 0, math.sin(t))); p0 = V((X - .3, y0 - .15, ha - .15)); L = 4.9; q = lambda s, y, e: p0 + u * s + UP * y + n * e    # its cover, swung open beside it
    M.solid([[q(0, 0, 0), q(L, 0, 0), q(L, 5.9, 0), q(0, 5.9, 0)], [q(0, 0, .22), q(L, 0, .22), q(L, 5.9, .22), q(0, 5.9, .22)], [q(0, 0, 0), q(0, 0, .22), q(0, 5.9, .22), q(0, 5.9, 0)], [q(L, 0, 0), q(L, 0, .22), q(L, 5.9, .22), q(L, 5.9, 0)], [q(0, 5.9, 0), q(L, 5.9, 0), q(L, 5.9, .22), q(0, 5.9, .22)], [q(0, 0, 0), q(L, 0, 0), q(L, 0, .22), q(0, 0, .22)]], q(L / 2, 3, .11), G)
    quad(M, [q(.4, .4, .28), q(L - .4, .4, .28), q(L - .4, 5.5, .28), q(.4, 5.5, .28)], n, GD); yb = [(1.9, 4.6), (3.0, 4.6), (2.5, 3.4), (3.2, 3.4), (1.8, 1.4), (2.2, 2.8), (1.5, 2.8)]
    quad(M, [q(1.2, 1.1, .34), q(3.9, 1.1, .34), q(2.55, 5.1, .34)], n, YELL); quad(M, [q(2.75, 3.9, .46), q(2.2, 2.6, .46), q(2.6, 2.6, .46)], n, BLACK); quad(M, [q(2.5, 2.8, .4), q(2.9, 2.8, .4), q(2.35, 1.5, .4)], n, BLACK)
    Cc = (52, 52, 56)                                                # cables: down and round to the corner, up over the ceiling to the transformer
    for i in range(3):
        z = fz + (i - 1) * 1.2; yy = .64 + (2 - i) * .34
        pipe([(X - .55, y0 - .25, z), (X - .5, yy + .15, z + .3), (X - .45, yy, z + .9), (X - .45, yy, z1 - T - .6 - i * .5), (X - .45, c, z1 - T - .6 - i * .5)], .19, Cc, 4, 'Things', twist=.42)
        zz = fz + (i - 1) * .9; pipe([(X - .5, y1 + .2, zz), (X - .5, c - .5, zz), (-210. + i * 1.3, c - .5, zz), (-210. + i * 1.3, 7.4, 189.6)], .19, Cc, 4, 'Things', twist=.42)
    for y in (3.6, 8.4): M.box((X - .72, y, z1 - T - 1.95), (X, y + .3, z1 - T - .25), GD, '+x')
    for x in (-196., -204.): M.box((x - .15, c - .78, fz - 1.4), (x + .15, c, fz + 1.4), GD, '+y')
    tx0, tx1, tz0, tz1 = -212.2, -205.4, 187., 192.; TG = (104, 128, 118)
    M.box((tx0, F0 + .4, tz0), (tx1, 6., tz1), TG, '-y-z', [3.], 1); M.box((tx0 - .15, F0, tz0 - .1), (tx1 + .15, F0 + .4, tz1 + .15), IRON, '-y'); solid('Transformer', (tx0, 0, tz0), (tx1, 6.6, tz1 + .5), thing=True)
    for i in range(6): x = tx0 + .7 + i * 1.08; M.box((x - .12, 1.4, tz1), (x + .12, 5.4, tz1 + .6), mul(TG, .86), '-z')
    for i in range(3): M.lathe((-210. + i * 1.3, 6., 189.6), [(.46, 0), (.36, .7), (.2, 1.4)], 5, [(180, 90, 60), (228, 222, 210)])
    Ln = ME('Lines', 'line')
    for p, q_ in (((-196.6, 191.2), (-196.2, 198.8)), ((-196.6, 190.8), (X - .2, 191.2)), ((-196.6, 198.8), (X - .2, 199.2))): quad(Ln, [(p[0], F0 + .06, p[1]), (q_[0], F0 + .06, p[1]), (q_[0], F0 + .06, q_[1]), (p[0], F0 + .06, q_[1])], UP, YELL)
    M.box((-196., F0, 191.4), (X - .4, F0 + .12, 198.6), (62, 66, 68), '-y')
    for x in (-210.6, -208.6): bucket(M, (x, F0, 201.4))
    tube(-203., c - .28, 197.5)


def bucket(m, p): m.lathe(p, [(.5, 0), (.72, 1.3), (.6, 1.3), (0, 1.15)], 6, [(196, 58, 44), (226, 92, 74), (206, 182, 136)])


# ---- things ---------------------------------------------------------------------------------------------------------------------
def pot(m, p, r, h, n=10, col=POT, ears=True, turn=0.):
    m.lathe(p, [(r, 0), (r, h)], n, mul(col, .92))
    if not ears: m.lathe(p, [(r * 1.1, h - .06), (r * .2, h + r * .32), (0, h + r * .5)], n, [mul(col, 1.1), IRON]); return
    m.lathe(p, [(r * 1.07, h), (r * 1.05, h + r * .1), (r * .2, h + r * .32), (0, h + r * .36)], n, [col, mul(col, 1.1), POTD]); p = V(p)
    if ears:
        for s in (-1, 1): d = V((math.cos(turn), 0, math.sin(turn))) * s * r; q = p + d * 1.12 + UP * h * .74; m.box(q - V((.16, .09, .16)) * (1 + r * .4), q + V((.16, .09, .16)) * (1 + r * .4), POTD)


def kettle(m, p, k=1., col=POT):
    p = V(p); m.lathe(p, [(.9 * k, 0), (1.05 * k, .6 * k), (.55 * k, 1.4 * k), (0, 1.62 * k)], 8, [mul(col, .92), mul(col, 1.06), POTD])
    m.cyl(p + V((-.85, .55, 0)) * k, p + V((-1.6, 1.35, 0)) * k, .2 * k, 5, col, '+', r1=.11 * k); H_ = [V((.75, 1.15, 0)), V((.7, 2.05, 0)), V((-.7, 2.05, 0)), V((-.75, 1.15, 0))]
    for a, b in zip(H_[::2], H_[1::2]): m.cyl(p + a * k, p + b * k, .07 * k, 3, IRON)
    m.box(p + V((-.84, 2., -.15)) * k, p + V((.84, 2.2, .15)) * k, IRON)


TW = 3.4                                                             # a table: deep; bench and gap beside it
ROWS = [(-269.8, 133.7, 23.6), (-238.2, 133.7, 23.6), (-269.8, 146.7, 23.6), (-238.2, 146.7, 23.6), (-269.8, 165.2, 23.6), (-237.6, 165.2, 12.8), (-237.6, 178.2, 12.8)]   # middle, length
TABLES = [(x - l / 2, z - 3.5, x + l / 2, z + 3.5) for x, z, l in ROWS]


def table(i, x, z, length):
    S, M = ME('SteelTop', 'table'), ME('Things', 'table'); l, w = length / 2, TW / 2; legs = (-1, 0, 1) if length > 15 else (-1, 1)
    S.box((x - l, 2.95, z - w), (x + l, 3.2, z + w), TOP, '-y'); M.box((x - l + .3, 2.55, z - w + .4), (x + l - .3, 2.95, z + w - .4), TEAL, '-y+y')
    for a in legs:
        for b in (-1, 1) if a else (0,): u, v = x + a * (l - .55), z + b * (w - .5); M.box((u - .17, F0, v - .17), (u + .17, 2.6, v + .17), TEAL, '-y+y')
    for a in (-1, 1):
        v = z + a * (w + 1.05); j = R.uniform(-.25, .25); S.box((x - l + .2 + j, 1.8, v - .7), (x + l - .2 + j, 2.05, v + .7), mul(TOP, .94), '-y')
        for b in legs: u = x + j + b * (l - 1.2); M.box((u - .15, F0, v - .5), (u + .15, 1.8, v + .5), TEAL, '-y+y')
        solid('Bench', (x - l + .3, F0, v - .6), (x + l - .3, 2.03, v + .6), thing=True)
    solid('Table', (x - l + .1, F0, z - w + .1), (x + l - .1, 3.18, z + w - .1), thing=True)
    if i in (1, 4, 5): return
    u = x + (3.6, -4., 1.2)[i % 3]; M.cyl((u, 3.2, z), (u, 4., z), .32, 6, POT, '+')          # chopsticks, a tin of sugar
    for k in range(3): a = k * 2.1; q = V((u + math.cos(a) * .22, 4.75, z + math.sin(a) * .22)); M.cyl((u, 3.9, z), q, .05, 3, (206, 158, 96))
    M.cyl((u + 1.1, 3.2, z + .2), (u + 1.1, 3.85, z + .2), .38, 6, ((196, 74, 56), (90, 142, 170), (222, 178, 80))[i % 3], '+')
    if i % 2: S.lathe((x - 2.6, 3.2, z - .8), [(.45, 0), (.76, .18), (.4, .12), (0, .42)], 7, [POT, mul(POT, 1.15), (244, 240, 226)])   # a plate of rice left on it


def canteen():
    S, M, W, Ln = ME('SteelTop', 'hatch'), ME('Things', 'hatch'), ME('Wood', 'tea'), ME('Lines', 'line'); cx = XK - T / 2; kx = XK + T / 2; z0, z1 = PL.CANTEEN['hatch']['z']
    for i, q in enumerate(ROWS): table(i, *q)
    # the serving hatch: counter through the wall, uprights with a gap for the plates, teal hood, big rice pots
    S.box((cx - 1.8, 3.25, z0 - .6), (kx + 2., 3.6, z1 + .6), TOP, '', [146, 154], 2)
    for z in range(5): q = z0 + .4 + z * 5.8; M.box((cx - 1.4, 2.2, q - .12), (cx, 3.25, q + .12), TEAL, '+x+y')
    solid('Hatch', (cx - 1.7, F0, z0 - .5), (kx + 1.9, 3.55, z1 + .5), thing=True); solid('HatchBars', (XK - .2, 3.6, z0), (XK + .2, 8.6, z1), glass=True)
    M.box((XK - .16, 5.1, z0), (XK + .16, 5.34, z1), TEAL, '-z+z')
    for i in range(1, 15): z = z0 + 24 * i / 15; M.box((XK - .09, 5.34 if i % 5 else 3.6, z - .09), (XK + .09, 8.6, z + .09), TEAL, '-y+y')
    M.box((XK - .3, 3.6, z1 - .35), (XK + .3, 8.6, z1), TEAL, '-y+y')     # (the open kitchen gate runs as far as this post)
    p = [(cx, 10.4), (cx - 3., 9.1), (cx - 3., 8.75), (cx - 2.8, 8.75), (cx, 9.95)]; M.prism(p, 2, z0 - .8, z1 + .8, TEAL, cols=[TEALL, TEAL, TEALD, TEALD, TEAL], cuts=[150.], drop=(4,))
    for z, r, h in ((141.2, 1.35, 1.9), (145., 1.35, 1.9), (148.6, 1.2, 1.5)): pot(M, (kx + .6, 3.6, z), r, h, 8, turn=1.57)
    for z, k in ((152.6, 5), (154.8, 3), (157., 4)): M.lathe((XK + 1.1, 3.6, z), [(.62, 0), (.84, k * .22), (.6, k * .22 - .07), (0, k * .22 - .07)], 8, [(214, 216, 212), (246, 244, 236), (228, 228, 220)])
    M.box((cx - 1.5, 3.6, 158.4), (cx + .2, 4.1, 161.4), (214, 150, 66), '-y')        # trays
    M.tag = 'clock'; M.lathe((cx - .02, 11.6, 150.), [(1.15, 0), (1.15, .22), (.95, .24), (0, .2)], 12, [TEALD, TEAL, (244, 240, 228)], axis=(-1, 0, 0)); u = cx - .3
    quad(M, [(u, 11.6, 149.94), (u, 11.6, 150.06), (u, 12.35, 150.06), (u, 12.35, 149.94)], (-1, 0, 0), IRON); quad(M, [(u - .06, 11.54, 150.), (u - .06, 11.66, 150.), (u - .06, 11.4, 150.55), (u - .06, 11.28, 150.55)], (-1, 0, 0), IRON)
    for z in (151.4, 160.6): quad(Ln, [(X0 + .4, F0 + .06, z - .17), (cx - 3.4, F0 + .06, z - .17), (cx - 3.4, F0 + .06, z + .17), (X0 + .4, F0 + .06, z + .17)], UP, (232, 214, 170))
    quad(Ln, [(cx - 3.4, F0 + .06, 139.), (cx - 3., F0 + .06, 139.), (cx - 3., F0 + .06, 161.), (cx - 3.4, F0 + .06, 161.)], UP, YELL)
    # tea corner under the yard window: urn, kettles, flasks, glasses; low table with little plastic stools
    a, b, z = -285.4, -271., Z1 - T; S.box((a, 3.4, z - 2.4), (b, 3.65, z - .1), TOP, '-y', [-278], 0); M.box((a + .2, 1.5, z - 2.2), (b - .2, 1.7, z - .28), TEAL, '', [-278], 0)
    for x in (a + .3, -278.2, b - .3):
        for v in (z - 2.15, z - .35): M.box((x - .15, F0, v - .15), (x + .15, 3.4, v + .15), TEAL, '-y+y')
    solid('TeaTable', (a, 0, z - 2.3), (b, 3.6, z), thing=True); S.lathe((-283.6, 3.65, z - 1.2), [(.95, 0), (.95, 2.6), (.5, 3.05), (0, 3.3)], 10, [POT, mul(POT, 1.12), POTD]); S.box((-283.7, 4.1, z - 2.45), (-283.5, 4.3, z - 2.1), (206, 142, 76), '+z')
    kettle(M, (-280.4, 3.65, z - 1.2), 1.); kettle(M, (-277., 3.65, z - 1.1), .85, (196, 170, 110))
    for x, c in ((-274.9, (196, 60, 60)), (-273.7, (60, 120, 150))): M.lathe((x, 3.65, z - .9), [(.42, 0), (.42, 1.4), (.22, 2.1), (0, 2.15)], 7, [c, (236, 232, 222), (236, 232, 222)])
    for i in range(5): x = a + 1.4 + i * .95; M.cyl((x, 1.7, z - 1.3), (x, 2.3, z - 1.3), .26, 4, (214, 226, 222), '+')
    for i in range(4): M.cyl((-275.6 + i * .7, 3.65, z - 2.), (-275.6 + i * .7, 4.2, z - 2.), .22, 5, (206, 142, 84), '+')
    x, z = -274.4, 176.6; W.box((x - 1.9, 1.7, z - 1.4), (x + 1.9, 1.95, z + 1.4), WOODL); solid('TeaSeat', (x - 1.8, 0, z - 1.3), (x + 1.8, 1.9, z + 1.3), thing=True)
    for a in (-1, 1):
        for b in (-1, 1): W.box((x + a * 1.5 - .13, F0, z + b * 1. - .13), (x + a * 1.5 + .13, 1.7, z + b * 1. + .13), WOODD, '-y+y')
    kettle(M, (x + .2, 1.95, z), .6); stools = ((x - 3.1, z + .3, (196, 60, 52)), (x + 3.2, z - .4, (52, 116, 168)), (x + .3, z - 2.8, (52, 140, 110)))
    for u, v, c in stools: q = [V((u + a * .62, 1.5, v + b * .62)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; g = [V((u + a * .82, F0, v + b * .82)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; M.solid([q] + [[g[i], g[(i + 1) % 4], q[(i + 1) % 4], q[i]] for i in range(4)], (u, .8, v), [mul(c, 1.12)] + [c, mul(c, .9)] * 2)
    # a painted wall (river, hills, a boat) and a board with papers, on the cell house's side
    X = X0; quad(W, [(X + .1, 5.6, 131.), (X + .1, 5.6, 146.), (X + .1, 11., 146.), (X + .1, 11., 131.)], (1, 0, 0), WOODD); q = lambda pts, c, e: quad(M, [(X + .16 + e * .06, y, z_) for z_, y in pts], (1, 0, 0), c)
    q([(131.3, 8.2), (145.7, 8.2), (145.7, 10.7), (131.3, 10.7)], (246, 206, 138), 0); q([(131.3, 5.9), (145.7, 5.9), (145.7, 8.2), (131.3, 8.2)], (92, 156, 168), 0); q([(140., 8.6), (141.5, 8.6), (142., 9.4), (141.4, 10.2), (140.2, 10.2), (139.5, 9.4)], (232, 108, 62), 1)
    q([(131.3, 8.2), (138., 8.2), (134.4, 9.9), (131.3, 9.2)], (70, 128, 104), 2); q([(136., 8.2), (145.7, 8.2), (145.7, 9.1), (142.2, 9.3)], (96, 150, 110), 3); q([(135.6, 7.), (140.4, 7.), (141.2, 7.6), (134.6, 7.6)], (120, 74, 46), 1); q([(137.8, 7.6), (138.1, 7.6), (138.1, 9.), (137.8, 9.)], (120, 74, 46), 4); q([(138.2, 7.8), (140., 7.9), (138.2, 9.)], (246, 238, 220), 5)
    W.box((X, 5.2, 165.), (X + .16, 9.8, 176.), WOODD, '-x'); quad(M, [(X + .22, 5.5, 165.3), (X + .22, 5.5, 175.7), (X + .22, 9.5, 175.7), (X + .22, 9.5, 165.3)], (1, 0, 0), (196, 152, 104))
    for i in range(8): u, v = 165.9 + (i % 4) * 2.45, 7.7 - (i // 4) * 1.9 + R.uniform(-.12, .12); quad(M, [(X + .28, v, u), (X + .28, v, u + 1.7), (X + .28, v + 1.5, u + 1.7), (X + .28, v + 1.5, u)], (1, 0, 0), ((240, 238, 228), (240, 222, 150), (196, 222, 232), (238, 206, 200))[i % 4])
    # fans: motor and rod here, the blades of each are a mesh of their own, middle = its hub
    for i, (x, z) in enumerate(((-275.5, 141.5), (-227., 141.5), (-275.5, 170.), (-227., 170.))):
        y = 10.9; M.tag = 'fan'; M.cyl((x, y + .4, z), (x, CE, z), .12, 4, TEALD); M.lathe((x, y - .35, z), [(0, 0), (.5, .1), (.62, .45), (.18, .8)], 6, [TEALD, TEAL, TEALD]); B = ME('Fan%d' % (i + 1), 'blade'); mark('Fan%d' % (i + 1), (x, y, z))
        for k in range(4):
            t = k * math.pi / 2; d = V((math.cos(t), 0, math.sin(t))); s = d.cross(UP); o = V((x, y, z))
            q4 = [o + d * .62 - s * .22 + UP * .05, o + d * 4. - s * .5 + UP * .1, o + d * 4. + s * .5 - UP * .1, o + d * .62 + s * .22 - UP * .05]; quad(B, q4, UP, TEALL); quad(B, q4, -UP, TEAL)
    for x, z in ((-268., 156.), (-234., 156.), (-251.2, 141.5), (-251.2, 170.)): tube(x, CE - .28, z)


def kitchen():
    S, M, W, K = ME('SteelTop', 'kitchen'), ME('Things', 'kitchen'), ME('Wood', 'kitchen'), ME('Brick', 'stove'); x1 = XE - T / 2; a, b, xf = 130., 146.4, x1 - 5.4; ws = (133.2, 138.2, 143.2)
    # the brick stove: three fire holes, slab, three huge woks; its two flues go up to the chimneys
    hs = [(z - 1.2, F0 + .5, z + 1.2, F0 + 2.1) for z in ws]; skin('Brick', 'ext', 2, xf, -1, a, b, F0, 3., hs, ((999, BRICK),), 20); G = ME('GlassLit', 'fire')
    for h in hs: reveal('Brick', 2, xf, xf + 1.4, h, mul(BRICK, .5)); quad(G, [(xf + 1.4, h[1], h[0]), (xf + 1.4, h[1], h[2]), (xf + 1.4, h[3], h[2]), (xf + 1.4, h[3], h[0])], (-1, 0, 0), (206, 96, 40)); M.box((xf - .95, h[1], h[2] - .1), (xf - .02, h[3], h[2] + .06), IRON)
    for z, n in ((a, -1), (b, 1)): quad(K, [(xf, F0, z), (x1 - 2.8, F0, z), (x1 - 2.8, 3., z), (xf, 3., z)], (0, 0, n), BRICK)
    M.tag = 'slab'; ME('Concrete', 'slab').box((xf - .3, 3., a - .1), (x1, 3.4, b + .1), SLAB, '+x', [138.2], 2); solid('Stove', (xf, 0, a), (x1, 3.4, b), thing=True)
    for z in FLUES: K.box((x1 - 2.9, F0, z - 1.35), (x1, CE, z + 1.35), BRICK, '+x-y+y', [3., 9.], 1); solid('Flue', (x1 - 2.8, 0, z - 1.25), (x1, CE, z + 1.25))
    food = ((246, 242, 228), (196, 120, 56), (104, 146, 74))
    for z, c in zip(ws, food):
        p = (x1 - 2.75, 3.4, z); M.lathe(p, [(1.3, 0), (2.3, .95), (2.15, .95), (1.55, .42), (0, .5)], 12, [IRON, mul(IRON, 1.5), mul(IRON, .8), c])
        M.ring((p[0] - 2.4, 4.35, z), (0, 1, 0), .42, .09, 6, 3, IRON)
    # shelves over it, pots, ladles on a rail
    for y, l, d in ((8., 15.2, 1.7), (10.2, 13., 1.5)):
        c = (a + b) / 2; W.box((x1 - d, y, c - l / 2), (x1, y + .2, c + l / 2), TEAL, '+x', [c], 2)
        for z in (c - l / 2 + 1, c, c + l / 2 - 1): M.prism([(x1 - d + .2, y), (x1, y), (x1, y - 1.1)], 2, z - .1, z + .1, TEAL, drop=(0, 1))
    for y, L_ in ((8.2, ((132.8, .8, 1.), (135.6, .72, .8), (142.6, .84, 1.1))), (10.4, ((134.2, .8, .9), (141.4, .86, 1.1)))):
        for i, (z, r, h) in enumerate(L_): pot(M, (x1 - .9, y, z), r, h, 8, ((202, 86, 66), POT, (234, 226, 204), (84, 138, 146))[(i + int(y)) % 4], ears=False)
    M.cyl((x1 - .5, 6.5, 131.5), (x1 - .5, 6.5, 145.), .08, 4, IRON)
    for i in range(4):
        z = 133. + i * 3.2; y = 6.4; L_ = 1.5 + (i % 3) * .2; quad(M, [(x1 - .52, y, z - .07), (x1 - .52, y, z + .07), (x1 - .52, y - L_, z + .07), (x1 - .52, y - L_, z - .07)], (-1, 0, 0), POTD)
        M.lathe((x1 - .6, y - L_ - .1, z), [(.4, 0), (.3, .22), (0, .32)], 7, [mul(POT, .8), mul(POT, 1.15)], axis=(-1, 0, 0))
    # the work table with its board, bowls and vegetables
    x, z = -200.9, 141.; S.box((x - 2.4, 3.15, z - 7), (x + 2.4, 3.4, z + 7), TOP, '-y', [z], 2); W.box((x - 2.1, 1.1, z - 6.6), (x + 2.1, 1.3, z + 6.6), TEAL, '-y')
    for s in (-1, 1):
        for t in (-1, 1): M.box((x + s * 2. - .17, F0, z + t * 6.5 - .17), (x + s * 2. + .17, 3.15, z + t * 6.5 + .17), TEAL, '-y+y')
    solid('WorkTable', (x - 2.3, 0, z - 6.9), (x + 2.3, 3.38, z + 6.9), thing=True); W.box((x - 1.5, 3.4, z - 4.6), (x + 1.3, 3.65, z - .8), WOODL, '-y')
    for u, v, c, r in ((x - .6, z - 3.6, (126, 172, 88), .62), (x + .5, z - 2., (142, 186, 100), .56), (x - .5, z - 1.6, (226, 92, 60), .34)): M.lathe((u, 3.65, v), [(r * .5, 0), (r, r * .7), (r * .6, r * 1.4), (0, r * 1.55)], 6, [mul(c, .85), c, mul(c, 1.12)])
    S.lathe((x + .2, 3.4, z + 1.6), [(.7, 0), (1.3, .9), (1.15, .9), (0, .6)], 10, [POT, mul(POT, 1.1), (246, 242, 228)]); pot(M, (x - .6, 3.4, z + 4.9), .95, 1.1, 8); pot(M, (x, 1.3, z - 2.6), 1., 1.1, 8, (84, 138, 146), ears=False)
    for u, v, c in ((x + .3, z + 3.6, (170, 118, 66)),): W.lathe((u, 1.3, v), [(.9, 0), (1.3, .8), (1.1, .8), (0, 1.1)], 9, [c, mul(c, .8), (206, 116, 62)])
    # rice sacks, a sink, clay water jars, baskets of vegetables
    r = random.Random(4)
    for y, n in ((0, 4), (1, 3), (2, 1)):
        for i in range(n): z = 183.1 - (i + y * .5) * 2.05; sack(W, (x1 - 1.9 + ((i * 2 + y * 3) % 5) * .08 - .16, F0 + y * 1.12, z), 3.3, 2., 1.18, ((222, 206, 172), (232, 218, 186), (212, 194, 156))[(i + y) % 3])
    for i in range(2): sack(W, (x1 - 5.6 + i * .11, F0 + i * 1.12, 182.9 + i * .2 - .1), 3.2, 2., 1.18, (226, 210, 176))
    solid('Sacks', (x1 - 3.5, 0, 174.8), (x1, 3.3, 184.8), thing=True); solid('Sacks', (x1 - 7.2, 0, 181.8), (x1 - 3.5, 3.3, 184.8), thing=True)
    z = Z1 - T; a, b = -209.6, -199.; S.box((a, 2.4, z - 2.8), (b, 2.65, z), TOP, '+y+z', [-204], 0)
    for u, v in ((a, a + .25), ((a + b) / 2 - .12, (a + b) / 2 + .12), (b - .25, b)): S.box((u, 2.65, z - 2.72), (v, 3.52, z), TOP, '-y-z+z')
    S.box((a, 2.65, z - 2.8), (b, 3.6, z - 2.55), TOP, '-x+x-y'); quad(S, [(a, 2.75, z - 2.6), (b, 2.75, z - 2.6), (b, 2.75, z), (a, 2.75, z)], UP, (120, 150, 156))
    for u in (a + .4, b - .4): M.box((u - .15, F0, z - 2.6), (u + .15, 2.4, z - 2.3), TEAL, '-y+y')
    for u in (-207., -201.6): M.cyl((u, 5.2, z), (u, 5.2, z - 1.1), .11, 5, (206, 142, 76)); M.cyl((u, 5.2, z - 1.05), (u, 4.6, z - 1.05), .1, 5, (206, 142, 76), '+')
    M.cyl((-209., 5.2, z - .12), (-199.6, 5.2, z - .12), .12, 5, POTD)
    for u, v, k in ((-208.2, 7.1, 1.15), (-205.2, 6.9, .9), (-202.2, 7.15, 1.2)): W.lathe((u, v, z - .02), [(k, 0), (k * .92, .2), (0, .08)], 8, [(176, 128, 76), (226, 192, 136)], axis=(0, 0, -1))
    solid('Sink', (a, 0, z - 2.7), (b, 3.5, z), thing=True)
    for u, v, k in ((-211., 130.2, 1.), (-208., 129.6, .85)): M.lathe((u, F0, v), [(.8 * k, 0), (1.5 * k, 1.3 * k), (.85 * k, 2.6 * k), (1. * k, 2.9 * k), (0, 2.95 * k)], 8, [(170, 92, 62), (184, 104, 70), (150, 80, 56), (128, 84, 56)])
    solid('Jars', (-212.4, 0, 128.6), (-206.7, 2.9, 131.6), thing=True)
    for u, v, c in ((-195.6, 129.4, (120, 164, 84)), (-192.4, 129.2, (222, 122, 56))): W.lathe((u, F0, v), [(1., 0), (1.4, 1.2), (1.2, 1.2), (.7, 1.7), (0, 1.9)], 8, [(178, 128, 72), (150, 104, 58), c, mul(c, 1.12)])
    tube(-198., CE - .28, 157.5, 2); tube(-198., CE - .28, 140.5, 2)


def sack(m, p, l, w, h, c):
    """A full sack lying down, along X: round sides, tied ends."""
    x, y, z = p; q = [(y, z - w * .42), (y + h * .45, z - w * .54), (y + h, z - w * .34), (y + h, z + w * .34), (y + h * .45, z + w * .54), (y, z + w * .42)]
    m.prism(q, 0, x - l / 2, x + l / 2, c, '-+', [mul(c, .92), c, mul(c, 1.08), c, mul(c, .92), c], drop=(5,))


# ---- laundry --------------------------------------------------------------------------------------------------------------------
TOOTH = [(LZ0 + 16 * i, LZ0 + 16 * i + 16) for i in range(4)]; TY = 19.2     # a saw roof: four glass fronts that look at the road
CHECK = [((34, 84, 70), (226, 196, 96)), ((44, 66, 124), (228, 228, 222)), ((150, 40, 48), (240, 226, 206)), ((92, 50, 118), (232, 214, 236)), ((206, 110, 44), (250, 226, 170)), ((36, 104, 132), (244, 240, 226)), ((122, 40, 62), (226, 178, 90)), ((74, 100, 52), (236, 232, 206))]


def longyi(p, d, w, h, k, r):
    """A longyi on the line: a cloth of 5 x 5 checks that hangs a little crooked, both sides."""
    m = ME('Cloth', 'cloth'); dark, light = CHECK[k % 8]; d = V(d); n = d.cross(UP); th = k % 3 == 1; ws = [1.3, .4, 1.3, .4, 1.3] if th else [1, 1, 1, 1, 1]; hs = [1.5, .4, 1.6, .4] if th else [1, 1, 1, 1.1]; nv = len(hs)
    us = [sum(ws[:i]) / sum(ws) for i in range(6)]; vs = [sum(hs[:i]) / sum(hs) for i in range(nv + 1)]; a, b, f = r.uniform(.12, .3), r.uniform(0, 6), r.uniform(-.25, .25)
    P_ = [[V(p) + d * ((u - .5) * w * (1 - .05 * v)) - UP * (v * h + .12 * math.sin(u * 3.1)) + n * (a * math.sin(u * 6. + b) * (.25 + v) + f * v) for u in us] for v in vs]
    for i in range(nv):
        for j in range(5):
            o = (i % 2) + (j % 2); c = (light if o == 2 else mix(dark, light, .55) if o else dark) if th else (dark if o == 2 else mix(dark, light, .45) if o else light); c = mul(c, .96 + .04 * ((i * 3 + j) % 3)); q = [P_[i][j], P_[i + 1][j], P_[i + 1][j + 1], P_[i][j + 1]]; m.face(q, c); m.face(q[::-1], mul(c, .92))


def laundry():
    x0, x1, z0, z1 = LX0, LX1, LZ0, LZ1; d = PL.LAUNDRY['door']; dr = (d['z'][0], F0, d['z'][1], d['h']); S, W, C, G = ME('Steel', 'fascia'), ME('Render', 'ext'), ME('Concrete', 'curb'), ME('GlassLit', 'glass'); I = 14.3
    w = [window(2, x0, -1, c, 5., 8, 5.2) for c in (244., 281.)] + [vent(2, x0, -1, 262., 11.6, 8.4, 1.4, 5)]
    skin('Render', 'ext', 2, x0, -1, z0, z1, 0, H, [(dr[0], -1, dr[2], dr[3])] + w, EXT); skin('Tiles', 'in', 2, x0 + T, 1, z0 + T, z1 - T, F0, 6., [dr] + w, LTILE); skin('InWalls', 'in', 2, x0 + T, 1, z0 + T, z1 - T, 6., I, [dr] + w, ((999, WARM),))
    f = [window(0, z0, -1, -134., 5., 9, 5., mull=2)] + [vent(0, z0, -1, c, 10., 8.5, 1.4, 5) for c in (-175.7, -162.2, -149.6)]
    skin('Render', 'ext', 0, z0, -1, x0, x1, 0, H, f, EXT); skin('Tiles', 'in', 0, z0 + T, 1, x0 + T, x1 - T, F0, 6., f, LTILE); skin('InWalls', 'in', 0, z0 + T, 1, x0 + T, x1 - T, 6., I, f, ((999, WARM),))
    e = [window(2, x1, 1, c, 5., 8, 5.) for c in (246., 270.)]; skin('Render', 'ext', 2, x1, 1, z0, z1, 0, H, e, EXT); skin('Tiles', 'in', 2, x1 - T, -1, z0 + T, z1 - T, F0, 6., e, LTILE); skin('InWalls', 'in', 2, x1 - T, -1, z0 + T, z1 - T, 6., I, e, ((999, WARM),))
    b = [window(0, z1, 1, c, 5., 8, 5.) for c in (-170., -150.)]; skin('Render', 'ext', 0, z1, 1, x0, x1, 0, H, b, EXT); skin('Tiles', 'in', 0, z1 - T, -1, x0 + T, x1 - T, F0, 6., b, LTILE); skin('InWalls', 'in', 0, z1 - T, -1, x0 + T, x1 - T, 6., I, b, ((999, WARM),))
    for a in ((2, x0, T, z0, z1, 0, H, [(dr[0], 0, dr[2], dr[3])] + w), (2, x1 - T, T, z0, z1, 0, H, e), (0, z0, T, x0, x1, 0, H, f), (0, z1 - T, T, x0, x1, 0, H, b)): blocks('Laundry', *a)
    frame(2, x0, x0 + T, dr[0], dr[2], dr[3]); sill(2, x0, -1, dr[0], dr[2]); step((x0 - 1.8, 0, dr[0] - .6), (x0, .2, dr[2] + .6)); lamp((x0, 11., 257.), (-1, 0, 0)); mark('Lamp4', (x0 - 1.6, 10.2, 257.))
    for x in (x0 + .65, -168.2, -143.4, x1 - .65): rib(0, z0, -1, x, H - .1)
    for z in (z0 + .65, 252.4, 272., z1 - .65): rib(2, x0, -1, z, H - .1)
    for x in (x0 + .65, -160., x1 - .65): rib(0, z1, 1, x, H - .1)
    pipe([(x0 - .4, .1, 254.4), (x0 - .4, 14.6, 254.4)], .24, (160, 158, 150))
    # the saw roof
    B, cl = ME('Ceiling', 'ceil'), 14.3; xs = spread(x0 + T, x1 - T, 16, ())
    for i, (a, c) in enumerate(TOOTH):
        corr((x0 - .5, 15.2, c + (.5 if i == 3 else -.02)), (x1 - x0 + 1, 0, 0), (0, TY - 15.2, a - .7 - c - (.5 if i == 3 else -.02)), 24, seed=30 + i)
        S.box((x0 - .5, TY - .62, a - .9), (x1 + .5, TY + .22, a - .7), TEAL); C.box((x0, 14.95, a - .12), (x1, 15.75, a + .3), CONCL, '-x+x-y+z')
        for p, q in zip([x0 + .3 + i_ * 13.48 for i_ in range(5)], [x0 + .3 + i_ * 13.48 for i_ in range(1, 6)]): quad(G, [(p, 15.75, a + .3), (q, 15.75, a + .3), (q, TY - .4, a + .3), (p, TY - .4, a + .3)], (0, 0, -1), ((128, 96, 54), (112, 84, 48))[round((p - x0) / 13.48) % 2])
        for k in range(6): x = x0 + .3 + k * 13.48; S.box((x - .17, 15.75, a - .02), (x + .17, TY - .5, a + .3), TEAL, '-y+y+z')
        quad(C, [(x0 - .5, TY - .5, a - .7), (x1 + .5, TY - .5, a - .7), (x1 + .5, TY - .5, a + .3), (x0 - .5, TY - .5, a + .3)], (0, -1, 0), (150, 142, 124))
        for x, n in ((x0, -1), (x1, 1)):
            quad(W, [(x, H, a), (x, H, c), (x, TY - .35, a)], (n, 0, 0), OUT); u = x + n * .5; e_ = c + (.5 if i == 3 else 0)
            quad(S, [(u, TY + .12, a - .7), (u, TY - .6, a - .7), (u, 14.6, e_), (u, 15.32, e_)], (n, 0, 0), TEAL); quad(C, [(u, TY - .6, a - .7), (x, TY - .6, a - .7), (x, 14.6, e_), (u, 14.6, e_)], (0, -1, 0), (150, 142, 124))
        # from inside: the slope, the glass, a beam in each valley
        lo, hi = a + (T if i == 0 else .5), c - (T if i == 3 else .5)
        for p, q in zip(xs, xs[1:]): quad(B, [(p, 18.4, lo), (q, 18.4, lo), (q, cl, hi), (p, cl, hi)], (0, -1, 0), CEIL); quad(ME('Glass', 'glass'), [(p, 15.4, lo), (q, 15.4, lo), (q, 18.4, lo), (p, 18.4, lo)], (0, 0, 1), (168, 196, 200))
        M = ME('InWalls', 'in'); quad(M, [(x0 + T, cl, lo), (x1 - T, cl, lo), (x1 - T, 15.4, lo), (x0 + T, 15.4, lo)], (0, 0, 1), WARM)
        for x, n in ((x0 + T, 1), (x1 - T, -1)): quad(M, [(x, cl, lo), (x, cl, hi), (x, 18.4, lo)], (n, 0, 0), WARM)
        if i: B.box((x0 + T, 13., a - .5), (x1 - T, cl, a + .5), mul(CEIL, .95), '+y-x+x', [-163, -141], 0)
    S.box((x0 - .5, 14.58, z1 + .5), (x1 + .5, 15.42, z1 + .7), TEAL, '', [-163, -141], 0); quad(C, [(x0 - .5, 14.8, z1), (x1 + .5, 14.8, z1), (x1 + .5, 14.8, z1 + .5), (x0 - .5, 14.8, z1 + .5)], (0, -1, 0), (150, 142, 124)); solid('LaundryRoof', (x0 + .2, 14.5, z0 + .2), (x1 - .2, 14.9, z1 - .2), roof=True)
    # floor with the drain's hole and its iron frame
    gx, _, gz = PL.GRATE; g = (gx - 3, gz - 3, gx + 3, gz + 3); plane('InFloor', 'floor', x0 + T, x1 - T, z0 + T, z1 - T, F0, 1, (184, 176, 160), [g], pts=[(-181.4, z0 + T, -149.6, 239.8)]); quad(ME('InFloor', 'floor'), [(x0, F0, dr[0]), (x0 + T, F0, dr[0]), (x0 + T, F0, dr[2]), (x0, F0, dr[2])], UP, mul(FLOOR, .9))
    S.tag = 'grate'
    for lo, hi, k in (((g[0] - .6, F0, g[1] - .6), (g[2] + .6, F0 + .12, g[1]), '-y'), ((g[0] - .6, F0, g[3]), (g[2] + .6, F0 + .12, g[3] + .6), '-y'), ((g[0] - .6, F0, g[1]), (g[0], F0 + .12, g[3]), '-y-z+z'), ((g[2], F0, g[1]), (g[2] + .6, F0 + .12, g[3]), '-y-z+z')): S.box(lo, hi, (92, 84, 78), k)
    for lo, hi in (((x0, z0), (x1, g[1])), ((x0, g[3]), (x1, z1)), ((x0, g[1]), (g[0], g[3])), ((g[2], g[1]), (x1, g[3]))): solid('Floor', (lo[0], -1, lo[1]), (hi[0], F0, hi[1]))
    mark('Grate', PL.GRATE)                                          # (the shaft under it is the drain's: build_walls.py)
    Ln = ME('Lines', 'line'); o = 1.5
    for a, b_, c, d_ in ((g[0] - o, g[1] - o, g[2] + o, g[1] - o + .3), (g[0] - o, g[3] + o - .3, g[2] + o, g[3] + o), (g[0] - o, g[1] - o + .3, g[0] - o + .3, g[3] + o - .3), (g[2] + o - .3, g[1] - o + .3, g[2] + o, g[3] + o - .3)): quad(Ln, [(a, F0 + .06, b_), (c, F0 + .06, b_), (c, F0 + .06, d_), (a, F0 + .06, d_)], UP, YELL)
    machines(); hanging(); rest()


LTILE = ((.95, (96, 132, 140)), (5.6, (226, 230, 222)), (999, (70, 124, 136)))


def machines():
    """Four big round front washing machines."""
    S, M = ME('SteelTop', 'machine'), ME('Things', 'machine'); z = LZ0 + T + 6.4; c0 = (226, 220, 204); z0 = LZ0 + T + .3
    for i, x in enumerate((-177.4, -169.4, -161.4, -153.4)):
        S.box((x - 3.7, F0 + .9, z0), (x + 3.7, 8.4, z), c0, '-y-z', [3., 7.], 1); M.box((x - 3.8, F0, z0), (x + 3.8, F0 + .9, z + .2), TEAL, '-y-z'); S.box((x - 3.5, 7.1, z), (x + 3.5, 8.2, z + .14), (196, 194, 184), '-z'); y = 4.1
        S.lathe((x, y, z), [(2.35, 0), (2.3, .4), (1.75, .5), (1.65, .2)], 12, [POTD, mul(POT, 1.12), POTD], axis=(0, 0, 1)); ME('Glass', 'glass').lathe((x, y, z), [(1.65, .2), (0, .45)], 12, (74, 104, 116), axis=(0, 0, 1))
        M.box((x + 1.75, y - .5, z + .45), (x + 2.3, y + .5, z + .8), IRON, '-z')
        for k in (0, 1): M.cyl((x + 1.4 + k * 1.1, 7.65, z + .14), (x + 1.4 + k * 1.1, 7.65, z + .42), .36, 6, IRON, '+')
        M.box((x - 2.9, 7.4, z + .14), (x - .6, 7.9, z + .22), ((96, 184, 120), (232, 178, 60))[i % 2], '-z')
        M.cyl((x, 8.4, z0 + 1.), (x, 11.9, z0 + 1.), .22, 5, (168, 164, 154)); solid('Machine', (x - 3.6, 0, z0), (x + 3.6, 8.3, z - .1))
    M.cyl((-181., 11.9, z0 + 1.), (-150.8, 11.9, z0 + 1.), .3, 6, (168, 164, 154), '-+', [.5]); M.cyl((-181., 11.9, z0 + 1.), (-181., 9., z0 + 1.), .3, 6, (168, 164, 154))


def hanging():
    """Three lines from wall to wall with checked longyis; the way from the door to the lid stays free under them."""
    L = ME('Wire', 'line'); M = ME('Things', 'hook'); r = random.Random(11); k = 0; z0, z1 = LZ0 + T, LZ1 - T
    for x in (-172.6, -159.8, -147.):
        mid = 257.; y = lambda z: 9.9 - (.5 * math.sin(math.pi * (z - 242.) / 15.) if z < mid else .7 * math.sin(math.pi * (z - mid) / (z1 - mid)))
        st = [242., 249.5, mid, 266., 276., 285., z1]
        for i, (a, b) in enumerate(zip(st, st[1:])): L.cyl((x, y(a), a), (x, y(b), b), .06, 3, (226, 216, 192), phase=1.05 * (i % 2))
        for z in (242., mid): M.box((x - .14, F0, z - .14), (x + .14, 10.3, z + .14), TEAL, '-y'); solid('LinePost', (x - .3, 0, z - .3), (x + .3, 9.9, z + .3), thing=True)
        M.box((x - .3, y(z1) - .3, z1 - .2), (x + .3, y(z1) + .3, z1), IRON, '+z')
        for z in ((245.4, 251.4, 270.6, 276.6, 283.4) if x != -159.8 else (246., 252., 271.6, 278., 285.)): w = r.uniform(4.2, 4.8); longyi((x, y(z) + .02, z), (0, 0, 1), w, r.uniform(5., 5.8), k, r); k += r.choice((1, 2, 3, 5))


def cart(x, z, turn, c):
    """A canvas basket on wheels, full of washing."""
    M, K = ME('Things', 'cart'), ME('Cloth', 'heap'); put_at(M, (x, F0, z), turn); put_at(K, (x, F0, z), turn); a, b, y0, y1 = 2.1, 1.4, .8, 3.1
    lo = [(-a + .25, y0, -b + .2), (a - .25, y0, -b + .2), (a - .25, y0, b - .2), (-a + .25, y0, b - .2)]; hi = [(-a, y1, -b), (a, y1, -b), (a, y1, b), (-a, y1, b)]
    M.solid([[lo[i], lo[(i + 1) % 4], hi[(i + 1) % 4], hi[i]] for i in range(4)], (0, 1.5, 0), (228, 216, 188))
    for u, v in ((-1, 0), (1, 0)): M.box((u * a - .13, y1 - .12, -b - .13), (u * a + .13, y1 + .14, b + .13), TEAL)
    for v in (-1, 1): M.box((-a + .13, y1 - .12, v * b - .13), (a - .13, y1 + .14, v * b + .13), TEAL, '-x+x'); M.box((-a + .3, .62, v * (b - .3) - .1), (a - .3, .8, v * (b - .3) + .1), TEAL, '-x+x+y')
    for u in (-1, 1):
        for v in (-1, 1): M.cyl((u * 1.6, .32, v * .95 - .13), (u * 1.6, .32, v * .95 + .13), .32, 5, IRON, '-' if v < 0 else '+')
    n = 8; P_ = [V((math.cos(6.283 * i / n) * (a - .1), y1 - .15, math.sin(6.283 * i / n) * (b - .1))) for i in range(n)]; Q = [V((p.x * .5 + .1, y1 + .5 + .22 * (i % 2), p.z * .5)) for i, p in enumerate(P_)]
    for i in range(n): j = (i + 1) % n; quad(K, [P_[i], P_[j], Q[j], Q[i]], UP, mul(CHECK[(c + i // 3) % 8][i % 2], 1.05)); quad(K, [Q[i], Q[j], V((.1, y1 + .95, 0))], UP, mul(CHECK[(c + i // 3) % 8][(i + 1) % 2], 1.05))
    home(M, K); s = 2.3 if turn % 180 == 0 else 1.6; t = 1.6 if turn % 180 == 0 else 2.3; solid('Cart', (x - s, 0, z - t), (x + s, 3.3, z + t), thing=True)


def rest():
    S, M, W, K = ME('SteelTop', 'iron'), ME('Things', 'iron'), ME('Wood', 'iron'), ME('Cloth', 'pile'); r = random.Random(5)
    cart(-176., 246., 90, 0); cart(-153.6, 247.4, 0, 2); cart(-139.6, 268., 90, 4)
    # ironing table with its iron, a pile that waits
    x, z = -133.4, 249.4; W.box((x - 5., 3., z - 1.8), (x + 5., 3.2, z + 1.8), WOOD, '', [x], 0); K.box((x - 4.9, 3.2, z - 1.7), (x + 4.9, 3.45, z + 1.7), (232, 222, 198), '-y', [x], 0)
    for a in (-1, 1):
        for b in (-1, 1): W.box((x + a * 4.4 - .17, F0, z + b * 1.4 - .17), (x + a * 4.4 + .17, 3., z + b * 1.4 + .17), WOODD, '-y+y')
    M.prism([(x - .3, z - .45), (x + .8, z - .45), (x + 1.5, z), (x + .8, z + .45), (x - .3, z + .45)], 1, 3.45, 3.95, POT); M.box((x - .15, 4.2, z - .12), (x + .95, 4.4, z + .12), IRON); M.box((x - .1, 3.95, z - .1), (x + .1, 4.2, z + .1), IRON, '-y+y'); M.box((x + .7, 3.95, z - .1), (x + .9, 4.2, z + .1), IRON, '-y+y')
    solid('IronTable', (x - 4.9, 0, z - 1.7), (x + 4.9, 3.4, z + 1.7), thing=True)
    def pile(x, y, z, n):
        for i in range(n): c = CHECK[r.randrange(8)][0 if i % 2 else 1]; o = r.uniform(-.08, .08); K.box((x - .95 + o, y + i * .34, z - .75), (x + .95 + o, y + i * .34 + .34, z + .75), c, '-y' + ('+y' if i < n - 1 else ''))
    pile(x - 3.4, 3.45, z, 3); pile(x + 3.6, 3.45, z, 2)
    x, z = -122., 249.; a, b = 1.3, 5.2                                 # the rack with folded longyis, on the east wall
    x = LX1 - T - 1.5
    for u in (-1, 1):
        for v in (-1, 1): M.box((x + u * a - .13, F0, z + v * b - .13), (x + u * a + .13, 8.4, z + v * b + .13), TEAL, '-y')
    for y in (1.4, 3.8, 6.2): M.box((x - a, y, z - b), (x + a, y + .18, z + b), TEAL, '', [z], 2)
    for y, L_ in ((1.58, (-3.6, 1.2, 3.7)), (3.98, (-3.8, 2.6)), (6.38, (.4,))):
        for v in L_: pile(x, y, z + v, 3)
    solid('Rack', (x - a, 0, z - b), (x + a, 8.2, z + b), thing=True)
    for x, z in ((-168., 262.), (-136., 262.), (-168., 248.8), (-140., 284.)): tube(x, 12.7, z)
    for x, z in ((-168., 262.), (-136., 262.), (-168., 248.8), (-140., 284.)): M.box((x - .06, 12.96, z - .06), (x + .06, 14.6, z + .06), IRON, '-y+y')


def build():
    import sys, os; sys.modules['__main__'].D = os.path.dirname(os.path.abspath(__file__))   # (run.py: `from base import *` turns its D into jail_kit)
    canteen_kitchen(); power(); canteen(); kitchen(); laundry()


NOROOF = ('Ceiling', 'Roof', 'GlassLit')
VIEWS = [('front', (-203, 58, -6), (-203, 4, 200), 54, None, (), (1600, 760)), ('back', (-203, 84, 440), (-203, 2, 200), 46, None, (), (1600, 760)), ('side', (-60, 46, 210), (-200, 4, 210), 52, None, (), (1600, 760)), ('threequarter', (-42, 92, 4), (-200, 0, 208), 56, None, (), (1600, 950)),
         ('yard', (-300, 26, 262), (-226, 6, 196), 60, None, (), (1600, 900)), ('yardeye', (-262, 6, 216), (-236, 6.5, 190), 74, None, (), (1500, 900)), ('loading', (-140, 9, 190), (-190, 9, 150), 74, None, (), (1500, 900)), ('laundryout', (-232, 14, 232), (-184, 8, 264), 66, None, (), (1500, 900)), ('road', (-120, 9, 172), (-154, 10, 234), 70, None, (), (1500, 900)),
         ('plan', (-203, 262, 211), (-203, 0, 212), 52, None, NOROOF, (1700, 1250)), ('canteen', (-284, 7.4, 158), (-232, 4, 150), 76, None, (), (1500, 900)), ('canteen2', (-222, 7.4, 181), (-270, 4, 146), 78, None, (), (1500, 900)), ('hatch', (-232, 6.6, 156), (-214, 5.4, 150), 66, None, (), (1400, 900)), ('tea', (-265, 6.6, 172), (-279, 3.6, 182), 66, None, (), (1300, 900)),
         ('kitchen', (-211, 7.6, 170), (-188, 4, 140), 78, None, (), (1500, 900)), ('stove', (-197, 6.4, 151), (-183, 5, 138), 70, None, (), (1400, 900)), ('kitchen2', (-187, 7.4, 131), (-203, 3, 172), 78, None, (), (1500, 900)), ('power', (-206, 6.4, 200.6), (-192, 4.8, 194), 76, None, (), (1400, 900)), ('power2', (-193.5, 7, 201), (-210, 4, 189), 78, None, (), (1400, 900)),
         ('laundry', (-183, 7.4, 258), (-140, 5.4, 264), 78, None, (), (1500, 900)), ('machines', (-164, 6.4, 257), (-166, 5.4, 236), 74, None, (), (1500, 900)), ('laundry2', (-123, 8.4, 262), (-160, 5, 254), 78, None, (), (1500, 900)), ('grate', (-139, 7.4, 276), (-124, .6, 288), 70, None, (), (1400, 900))]
LIGHTS = [((-268, 11.6, 156), 520), ((-234, 11.6, 156), 520), ((-251, 11.6, 141), 420), ((-251, 11.6, 171), 420), ((-198, 11.6, 157), 480), ((-198, 11.6, 138), 420), ((-202, 9, 196), 260), ((-168, 11.6, 262), 520), ((-136, 11.6, 262), 480), ((-165, 11.4, 247), 420), ((-140, 11.4, 284), 380)]

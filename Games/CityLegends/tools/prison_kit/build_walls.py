"""The prison's outside: long wall, three towers, gatehouse, loading yard, fence, storm drain and its outlet, the cable's pole.
Look: sheet/outside_sheet.jpg and sheet/rooms_sheet.jpg (drain). Numbers: plan.py. Runner: run.py -- walls."""
from base import *
from plan import *

GROUP = 'PrisonWalls'
GLOW = ('Tubes', 'GlassLit')
THIN = ('Wire', 'Lines', 'Fence', 'Water')
LOOKS = dict(Glass=(.12, 0), GlassLit=(.3, 0), Steel=(.5, .1), Water=(.08, 0), Roof=(.75, 0))
NAMES = ('ConcreteWall', 'ConcreteWallIn', 'Concrete', 'Render', 'Brick', 'Steel', 'Glass', 'GlassLit', 'Ground', 'YardGround', 'Lawn', 'Lines', 'Roof', 'Wire', 'Fence',
         'DrainBrick', 'DrainConcrete', 'Water', 'Tubes', 'Things', 'Wood')
X0, X1, Z0, Z1 = PLOT
WALLC, POSTC, CAPC, FOOT, MOSS, STAIN = (236, 223, 194), (242, 231, 206), (228, 220, 200), (182, 172, 148), (142, 146, 110), (176, 160, 130)
TEAL, TEALD, PATCH, PATCHD = (138, 182, 172), (44, 92, 92), (190, 128, 102), (164, 108, 86)
BRICK, DADO, CREAM2 = (196, 116, 94), (176, 78, 62), (240, 226, 196)
BLUER, BLUER2, NAVY = (74, 124, 172), (58, 102, 148), (26, 46, 88)
WARM = ((104, 74, 38), (156, 116, 62), (138, 100, 52))
DB, DBD, DC, DCD, SLIME = (178, 100, 76), (128, 74, 56), (206, 196, 174), (158, 149, 130), (116, 122, 84)
WOODC, WATER = (212, 168, 114), (88, 120, 108)
ASPH, DIRT, GRASS, YEL = (150, 150, 152), (204, 184, 150), (154, 172, 108), (226, 180, 66)


# ---- tools ------------------------------------------------------------------------------------------------------------------
def sheet(name, tag, P, n, box, base, polys=(), pts=()):
    """A flat sheet cut along outlines. P(s, y) = the place, n = where it looks, box = (s0, s1, y0, y1). polys: (outline, colour), the
    last one that covers a spot wins. A colour is None (a hole), (r, g, b), a function (s, y) -> colour, or (mesh name, colour)."""
    s0, s1, y0, y1 = box; V2 = []; E = []; seen = {}; n = V(n)
    def add(p):
        p = (min(max(p[0], s0), s1), min(max(p[1], y0), y1)); k = (round(p[0], 3), round(p[1], 3))
        if k not in seen: seen[k] = len(V2); V2.append(V(p))
        return seen[k]
    for L in [[(s0, y0), (s1, y0), (s1, y1), (s0, y1)]] + [q for q, _ in polys]:
        I = [add(p) for p in L]; E += [(a, b) for a, b in zip(I, I[1:] + I[:1]) if a != b]
    for p in pts: add(p)
    Q, _, F, *_ = delaunay_2d_cdt(V2, E, [], 0, 1e-4)
    for f in F:
        q = [Q[i] for i in f]
        if abs((q[1] - q[0]).cross(q[2] - q[0])) < 1e-5: continue
        m = sum(q, V((0, 0))) / len(q); c = base
        for o, k in polys:
            if inside(list(o), m.x, m.y): c = k
        if c is None: continue
        t = name
        if isinstance(c[0] if isinstance(c, tuple) else 0, str): t, c = c
        p = [P(a.x, a.y) for a in q]; cols = [c(a.x, a.y) for a in q] if callable(c) else [c] * len(q)
        if (p[1] - p[0]).cross(p[2] - p[0]).dot(n) < 0: p = p[::-1]; cols = cols[::-1]
        ME(t, tag).face(p, cols[0], cols=cols)


def rect(a, b, c, d): return [(a, c), (b, c), (b, d), (a, d)]
def plane(ax, at): return (lambda s, y: V((s, y, at))) if ax == 0 else (lambda s, y: V((at, y, s)))
def axn(ax, side): return (0, 0, side) if ax == 0 else (side, 0, 0)
def W(name, ax, at, side, a, b, y0, y1, base, polys=(), pts=(), tag='ext'): sheet(name, tag, plane(ax, at), axn(ax, side), (a, b, y0, y1), base, polys, pts)
def put(p=(0, 0, 0), turn=0):
    for n in NAMES: put_at(ME(n), p, turn)
def grad(c0, c1, y0, y1): return lambda s, y: mix(c0, c1, min(1, max(0, (y - y0) / (y1 - y0))))


def streaks(s0, s1, top, n, base, dark=STAIN, long=(3., 9.5), wide=(1.1, 2.6)):
    """Rain runs: dark under a ledge, soft at both sides, gone at the end."""
    out = []
    for i in range(n):
        w = R.uniform(*wide); x = s0 + (s1 - s0) * (i + .1 + .8 * R.random()) / n; x = min(max(x, s0 + w / 2), s1 - w / 2); h = R.uniform(*long); k = R.uniform(.6, 1.); q = x + w * R.uniform(-.2, .2)
        f = lambda s, y, x=x, k=k: mix(base, dark, k) if abs(s - x) < .02 and y > top - .02 else base
        out += [([(x - w / 2, top), (x, top), (q, top - h)], f), ([(x, top), (x + w / 2, top), (q, top - h)], f)]
    return out


def patch(x, y, r):
    """Plaster that fell off: a broken edge of grey undercoat, in it three courses of bricks with stepped ends."""
    h = .56; w = [r * R.uniform(*q) for q in ((.8, 1.2), (1.3, 1.7), (.7, 1.2))]; f = R.uniform(0, .5)
    out = [([(x + math.cos(f + i * .898) * r * 2.5 * R.uniform(.85, 1.15), y + 1.5 * h + math.sin(f + i * .898) * 1.5 * R.uniform(.85, 1.15)) for i in range(7)], mul(mix(WALLC, FOOT, .55), .96))]
    for i, k in enumerate(w):
        d = R.uniform(-.35, .35); q = rect(x + d - k, x + d + k * R.uniform(.7, 1.1), y + i * h, y + (i + 1) * h); c = mul((PATCH, PATCHD)[i % 2], R.uniform(.94, 1.08)); out.append((q, c))
    return out


def lit(p, turn, w, h, dark=False, hood=True):
    """A window that stands on the wall, seen from its own -Z: teal steel frame, louvre slats, a lamp on behind it."""
    put(p, turn); x = w / 2; f = .28; G, S, C = ME('Glass' if dark else 'GlassLit', 'glass'), ME('Steel', 'win'), ME('Concrete', 'win')
    a, b, c = ((34, 48, 60), TEALD, mul(TEALD, 1.3)) if dark else WARM
    G.face([(x, 0, -.08), (-x, 0, -.08), (-x, h, -.08), (x, h, -.08)], a); m = 4; d = (h * .72 - f) / m; L = S if dark else G
    for i in range(m): L.face([(x - f, f + d * i, -.34), (-x + f, f + d * i, -.34), (-x + f, f + d * (i + .8), -.16), (x - f, f + d * (i + .8), -.16)], (b, c)[i % 2])
    for q, r in ((-x, -x + f), (x - f, x)): S.box((q, 0, -.45), (r, h, 0), TEALD, '-y+y+z')
    for q, r in ((0, f), (h * .74, h * .74 + .2), (h - f, h)): S.box((-x + f, q, -.45), (x - f, r, 0), TEALD, '-x+x+z')
    for q in ([-w / 6, w / 6] if w > 3.4 else [0]): S.face([(q + .1, f, -.39), (q - .1, f, -.39), (q - .1, h - f, -.39), (q + .1, h - f, -.39)], TEALD)
    C.box((-x - .4, -.36, -.7), (x + .4, 0, 0), CAPC, '+z')
    if hood: C.solid([[(-x - .5, h + .55, 0), (x + .5, h + .55, 0), (x + .5, h + .3, -1.4), (-x - .5, h + .3, -1.4)], [(-x - .5, h + .1, 0), (x + .5, h + .1, 0), (x + .5, h + .05, -1.4), (-x - .5, h + .05, -1.4)],
                     [(-x - .5, h + .3, -1.4), (x + .5, h + .3, -1.4), (x + .5, h + .05, -1.4), (-x - .5, h + .05, -1.4)], [(-x - .5, h + .1, 0), (-x - .5, h + .55, 0), (-x - .5, h + .3, -1.4), (-x - .5, h + .05, -1.4)],
                     [(x + .5, h + .1, 0), (x + .5, h + .55, 0), (x + .5, h + .3, -1.4), (x + .5, h + .05, -1.4)]], (0, h + .25, -.6), CAPC)
    put()


def hip(c, r, y0, y1, n=8, brk=.5, rise=.36, rib=.13):
    """Blue tin roof: four sides of folded sheet, a kink half way up, ridge caps, a small knob."""
    T, S, K = ME('Roof', 'tin'), ME('Roof', 'ridge'), ME('Concrete', 'soffit'); cx, cz = c; ym = y0 + (y1 - y0) * rise; top = V((cx, y1, cz))
    for t in range(4):
        M = Matrix.Rotation(math.pi / 2 * t, 3, 'Y'); at = lambda x, y, z: V((cx, 0, cz)) + M @ V((x, y, z)); nn = M @ V((0, 1, -1)); st = [-1 + 2 * i / n for i in range(n + 1)]
        for i in range(n):
            a, b = st[i], st[i + 1]; h0, h1 = (0, rib) if i % 2 else (rib, 0); col = mul(BLUER, 1.06 if i % 2 else .94)
            h0 *= abs(a) < .99; h1 *= abs(b) < .99
            quad(T, [at(a * r, y0 + h0, -r), at(b * r, y0 + h1, -r), at(b * r * brk, ym + h1, -r * brk), at(a * r * brk, ym + h0, -r * brk)], nn, col); quad(T, [at(a * r * brk, ym + h0, -r * brk), at(b * r * brk, ym + h1, -r * brk), top], nn, col)
        quad(T, [at(-r, y0 - .4, -r), at(r, y0 - .4, -r), at(r, y0 + rib + .02, -r), at(-r, y0 + rib + .02, -r)], M @ V((0, 0, -1)), BLUER2)
        p, q = at(-r, y0 + .06, -r), at(-r * brk, ym + .06, -r * brk); S.cyl(p, q, .17, 3, BLUER2); S.cyl(q, top + UP * .06, .17, 3, BLUER2)
    quad(K, [(cx - r, y0 - .4, cz - r), (cx + r, y0 - .4, cz - r), (cx + r, y0 - .4, cz + r), (cx - r, y0 - .4, cz + r)], -UP, CREAM2)
    S.lathe((cx, y1 - .1, cz), [(.3, 0), (.42, .35), (.12, .7), (0, 1.5)], 6, BLUER2)


# ---- the long wall ----------------------------------------------------------------------------------------------------------
D = .55                                                              # how far a post stands out
def post(ax, at, out, s, w=.95, deep=(D, -WALL_T - .4)):
    """One cast post, seen from both sides, with a cap."""
    P = lambda q, y, d: V((q, y, at + out * d)) if ax == 0 else V((at + out * d, y, q)); no = V(axn(ax, out)); ns = V((1, 0, 0)) if ax == 0 else V((0, 0, 1))
    for d, n, name, y0 in ((deep[0], no, 'ConcreteWall', -4.), (deep[1], -no, 'ConcreteWallIn', 0.)):
        m = ME(name, 'raw'); wl = 0 if d > 0 else -WALL_T; ys = [y0, 2.1, 20.3, 22.4, 24.6]; k = R.uniform(.95, 1.03)
        for a, b, c, e in zip(ys, ys[1:], (FOOT, POSTC, TEAL, POSTC), (mix(FOOT, POSTC, .75), POSTC, TEAL, mix(POSTC, STAIN, .45))):
            q = [P(s - w, a, d), P(s + w, a, d), P(s + w, b, d), P(s - w, b, d)]; quad(m, q, n, c, [mul(x, k) for x in (c, c, e, e)])
        for z in (-1, 1): quad(m, [P(s + z * w, y0, d), P(s + z * w, y0, wl), P(s + z * w, 24.6, wl), P(s + z * w, 24.6, d)], ns * z, POSTC, [mul(x, k) for x in (FOOT, FOOT, POSTC, POSTC)])
    C = ME('Concrete', 'cap'); o = .22; q = [P(s - w - o, 24.6, deep[0] + o), P(s + w + o, 24.6, deep[0] + o), P(s + w + o, 24.6, deep[1] - o), P(s - w - o, 24.6, deep[1] - o)]; mid = sum(q, V((0, 0, 0))) / 4
    for a, b in zip(q, q[1:] + q[:1]): quad(C, [a, b, b + UP * .4, a + UP * .4], (a + b) / 2 - mid, CAPC); quad(C, [a + UP * .4, b + UP * .4, mid + UP * 1.05], (a + b) / 2 - mid + UP * 3, CAPC)
    quad(C, q, -UP, CAPC)


def run(ax, at, out, a, b, n, rich, dirt=1, low=None):
    """One side of the plot from a to b in n panels: posts between them. rich(s) = the yard sees this panel from inside. low: (from, to) where the
    drain runs under the wall: the foot ends above it."""
    P = lambda d: plane(ax, at + out * d); no = V(axn(ax, out)); st = [a + (b - a) * i / n for i in range(n + 1)]
    for i in range(1, n): post(ax, at, out, st[i])
    for i in range(n):
        s0, s1 = st[i] + (.95 if i else 0), st[i + 1] - (.95 if i < n - 1 else 0); g = mul(WALLC, R.uniform(.965, 1.025)); L = s1 - s0; fo = -4.
        if low and s0 < low[1] and s1 > low[0]: fo = -2.6
        # outside: a foot, a sunk field with rain runs, the faded band
        m = ME('ConcreteWall', 'raw'); q = P(.3)
        quad(m, [q(s0, fo), q(s1, fo), q(s1, 1.9), q(s0, 1.9)], no, FOOT, [MOSS, MOSS, mix(FOOT, g, .35), mix(FOOT, g, .35)]); w = P(0); quad(m, [q(s0, 1.9), q(s1, 1.9), w(s1, 2.3), w(s0, 2.3)], no + UP, mix(FOOT, g, .5))
        f = (s0 + .8, s1 - .8, 3.3, 19.4); sheet('ConcreteWall', 'raw', w, no, (s0, s1, 2.3, 23.5), g, [(rect(*f), None), (rect(s0, s1, 20.3, 22.4), mix(TEAL, g, R.uniform(.0, .22)))])
        e = .26; h = (f[0] + e, f[1] - e, f[2] + e, f[3] - e); j = P(-.24); o = [(f[0], f[2]), (f[1], f[2]), (f[1], f[3]), (f[0], f[3])]; p = [(h[0], h[2]), (h[1], h[2]), (h[1], h[3]), (h[0], h[3])]; mid = j((s0 + s1) / 2, 11.)
        for k in range(4): z = (k + 1) % 4; u = [w(*o[k]), w(*o[z]), j(*p[z]), j(*p[k])]; quad(m, u, mid + no * 2 - sum(u, V((0, 0, 0))) / 4, mul(g, (1.05, .97, .84, .97)[k]))
        c0 = mix(g, MOSS, .28); X = streaks(h[0] + .6, h[1] - .9, h[3] - .12, 2, g) + [(rect(h[0], h[1], 11.3, 11.5), mul(g, .74))]
        if R.random() < .16 * dirt: X += patch(R.choice((h[0] + 3., h[1] - 3.)) + R.uniform(-.3, .3), h[2] + R.uniform(.9, 1.9), R.uniform(.85, 1.1))
        sheet('ConcreteWall', 'raw', j, no, h, grad(c0, g, h[2], 9.), X)
        # inside
        y = P(-WALL_T); g = mul(WALLC, R.uniform(.96, 1.02)); B = [(rect(s0, s1, 20.3, 22.4), mix(TEAL, g, R.uniform(.05, .25)))]
        if rich((s0 + s1) / 2):
            t = P(-WALL_T + .2); f = (s0 + .8, s1 - .8, 2.6, 19.4); e = .24; h = (f[0] + e, f[1] - e, f[2] + e, f[3] - e); o = rect(*f); p = rect(*h); m = ME('ConcreteWallIn', 'raw')
            sheet('ConcreteWallIn', 'raw', y, -no, (s0, s1, 0, 23.5), grad(mix(FOOT, MOSS, .4), g, 0, 2.6), [(rect(s0, s1, 2.6, 23.5), g), (o, None)] + B)
            for k in range(4): z = (k + 1) % 4; u = [y(*o[k]), y(*o[z]), t(*p[z]), t(*p[k])]; quad(m, u, t((s0 + s1) / 2, 11.) - no * 2 - sum(u, V((0, 0, 0))) / 4, mul(g, (1.05, .97, .84, .97)[k]))
            sheet('ConcreteWallIn', 'raw', t, -no, h, grad(mix(g, MOSS, .22), g, h[2], 8.), streaks(h[0] + .6, h[1] - .9, h[3] - .12, 1, g) + [(rect(h[0], h[1], 11.3, 11.5), mul(g, .76))])
        else: sheet('ConcreteWallIn', 'raw', y, -no, (s0, s1, 0, 23.5), g, [(rect(s0, s1, 0, 1.6), grad(mix(FOOT, MOSS, .5), FOOT, 0, 1.6)), (rect(s0, s1, 11.3, 11.5), mul(g, .76))] + B)
    C = ME('Concrete', 'coping'); prof = [(.35, 23.5), (.35, 23.95), (-WALL_T / 2, 24.35), (-WALL_T - .35, 23.95), (-WALL_T - .35, 23.5)]
    prof = [(at + out * d, y) for d, y in prof]; prof = prof if ax == 0 else prof
    k = max(1, round((b - a) / 34)); cuts = [a + (b - a) * i / k for i in range(1, k)]
    if ax == 2: C.prism(prof, 2, a, b, CAPC, '', cuts=cuts)
    else: C.prism([(y, z) for z, y in prof], 0, a, b, CAPC, '', cuts=cuts)


LV = ((25.15, .0), (25.75, .5), (26.35, 1.), (26.95, 1.5))           # the wires: height, how far they lean outwards
def wires(ax, at, out, a, b, posts, ca, cb):
    """Four wires on leaning arms, thin spikes across. ca, cb: the wires run on round this corner."""
    M = ME('Wire', 'wire'); P = lambda s, y, d: V((s, y, at + out * d)) if ax == 0 else V((at + out * d, y, s)); m = -WALL_T / 2; c, k = (124, 120, 114), (142, 136, 126)
    ends = lambda d: (a - d if ca else a, b + d if cb else b)
    for y, d in LV: s, t = ends(d); M.cyl(P(s, y, m + d), P(t, y, m + d), .05, 3, c)
    for s in posts: M.cyl(P(s, 25.3, m - .1), P(s, 27., m + 1.56), .11, 3, STEELD)
    n = round((b - a) / 10.); no = V(axn(ax, out))
    for i in range(n):
        s = a + (b - a) * (i + .5) / n
        for z in (-1, 1):
            p, q = P(s - z * 1.7, 25.1, m - .05), P(s + z * 1.7, 27., m + 1.55); e = P(s - z * 1.7 + .13, 25.05, m - .05); t = [p, e, q]
            M.face(t, k); M.face(t[::-1], k)


def longwall():
    f, w = X0 + 2.2, GATE['house'][0] - 9.2                              # corner post, the gatehouse's low wing
    E = [(0, Z0, -1, f, w, 16, lambda s: False, 1, None, True, False, GATE['house'][0]), (2, X0, -1, Z0 + 2.2, Z1 - 2.2, 13, lambda s: s > 186, 1, None, True, True, None),
         (0, Z1, 1, f, X1 - 2.2, 19, lambda s: s < -190, .7, None, True, True, None), (2, X1, 1, GATE['house'][3], Z1 - 2.2, 12, lambda s: False, .7, (TUNNEL['z'][0] - 1.5, TUNNEL['z'][1] + 1.5), False, True, None)]
    for ax, at, out, a, b, n, rich, dirt, low, ca, cb, far in E:
        run(ax, at, out, a, b, n, rich, dirt, low); st = [a + (b - a) * i / n for i in range(1, n)]
        wires(ax, at, out, a - (1.4 if ca else 0), far or b + (1.4 if cb else 0), st, ca, cb)
        lo, hi = a - 2.2 if ca else a, far or (b + 2.2 if cb else b); i = .36
        def put_solid(name, s0, s1, y0, y1, k=i, **q):
            p, r = sorted((at - out * k, at - out * (WALL_T - k))); solid(name, (s0, y0, p) if ax == 0 else (p, y0, s0), (s1, y1, r) if ax == 0 else (r, y1, s1), **q)
        if low: put_solid('LongWall', lo, low[0], -4, 23.9); put_solid('LongWall', low[0], low[1], -2.5, 23.9); put_solid('LongWall', low[1], hi, -4, 23.9)
        else: put_solid('LongWall', lo + (.5 if ca else 0), hi, -4, 23.9)
        # nobody climbs over it; the piece over the cable has its own name: who hangs on the cable goes through it
        z = CABLE['frm'][2]
        for s0, s1, name in ([(lo, z - 7, 'WallTop'), (z - 7, z + 7, 'WallTopCable'), (z + 7, hi, 'WallTop')] if (ax, at) == (2, X0) else [(lo, hi, 'WallTop')]): put_solid(name, s0, s1, 23.9, 60, clear=True)
    # over the low wing the wall goes on, up to the house
    a, b = w, GATE['house'][0]
    for at, s, name in ((Z0, -1, 'ConcreteWall'), (Z0 + WALL_T, 1, 'ConcreteWallIn')): W(name, 0, at, s, a, b, 14., 23.5, WALLC, [(rect(a, b, 20.3, 22.4), TEAL)] + streaks(a + 1, b - 1, 20.1, 2, WALLC), tag='raw')
    ME('Concrete', 'coping').prism([(23.5, Z0 - .35), (23.95, Z0 - .35), (24.35, Z0 + .8), (23.95, Z0 + 1.95), (23.5, Z0 + 1.95)], 0, a, b, CAPC, '')
    # corner posts
    for x, z in ((X0, Z0), (X0, Z1), (X1, Z1)):
        sx, sz = (1 if x == X0 else -1), (1 if z == Z0 else -1); lo = [min(x - sx * .7, x + sx * 2.2), min(z - sz * .7, z + sz * 2.2)]; hi = [max(x - sx * .7, x + sx * 2.2), max(z - sz * .7, z + sz * 2.2)]
        for y0, y1, c in ((-4, 2.3, FOOT), (2.3, 20.3, POSTC), (20.3, 22.4, TEAL), (22.4, 25., POSTC)): ME('ConcreteWall', 'raw').box((lo[0], y0, lo[1]), (hi[0], y1, hi[1]), c, '-y+y')
        C = ME('Concrete', 'cap'); mx, mz = (lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2; q = [(lo[0] - .25, lo[1] - .25), (hi[0] + .25, lo[1] - .25), (hi[0] + .25, hi[1] + .25), (lo[0] - .25, hi[1] + .25)]
        C.box((q[0][0], 25., q[0][1]), (q[2][0], 25.5, q[2][1]), CAPC, '+y')
        for (a, b), (c, d) in zip(q, q[1:] + q[:1]): quad(C, [(a, 25.5, b), (c, 25.5, d), (mx, 26.3, mz)], V(((a + c) / 2 - mx, 3, (b + d) / 2 - mz)), CAPC)
        solid('WallCorner', (lo[0] + .2, -4, lo[1] + .2), (hi[0] - .2, 25, hi[1] - .2)); solid('WallTop', (lo[0] + .8, 25, lo[1] + .8), (hi[0] - .8, 60, hi[1] - .8), clear=True)


# ---- the towers -------------------------------------------------------------------------------------------------------------
def tower(cx, cz, lx, lz, k, door):
    """11 x 11, cabin floor Y 34, blue tin roof up to 46. (lx, lz): the corner that carries the search lamp. door: which side (turn)."""
    w = 5.5; C, K, S = ME('Concrete'), ME('Render'), ME('Steel'); g = mul(WALLC, R.uniform(.98, 1.03))
    for t in (0, 90, 180, 270):
        put((cx, 0, cz), t); m = ME('Concrete', 'raw')
        for s in (-1, 1):                                               # corner posts
            a, b = sorted((s * w, s * (w - 1.7)))
            for y0, y1, c, e in ((0, 2., FOOT, mix(FOOT, POSTC, .7)), (2., 27.6, POSTC, POSTC), (27.6, 29.8, TEAL, TEAL), (29.8, 31., POSTC, POSTC)): quad(m, [(a, y0, -w), (b, y0, -w), (b, y1, -w), (a, y1, -w)], (0, 0, -1), c, [c, c, e, e])
            x = s * (w - 1.7); quad(m, [(x, 0, -w), (x, 0, -w + .4), (x, 31, -w + .4), (x, 31, -w)], (-s, 0, 0), mul(POSTC, .95))
        z = -w + .4; x = w - 1.7; hs = [(-.6, .6, 13.4, 17.), (-.6, .6, 23., 26.)]; dr = [rect(-1.9, 1.9, 0, 7.6)] if t == door else []; fr = lambda s, y: V((s, y, z)); no = (0, 0, -1)
        inset = lambda y0, y1: [(s * (x - .9), y) for s in (-1, 1) for y in (y0 + .9, y1 - .9)]
        sheet('Concrete', 'raw', fr, no, (-x, x, 0, 10.2), g, [(rect(-x, x, 0, 2.), grad(FOOT, mix(FOOT, g, .6), 0, 2.))] + [(q, None) for q in dr] + (streaks(-x + .4, x - .4, 10.1, 1, g) if t != door else []), inset(1.6, 10.2))
        sheet('Concrete', 'raw', fr, no, (-x, x, 10.95, 20.2), g, [(rect(*hs[0]), None)], inset(10.95, 20.2)); sheet('Concrete', 'raw', fr, no, (-x, x, 20.95, 31.), g, [(rect(-x, x, 27.6, 29.8), TEAL), (rect(*hs[1]), None)], inset(20.95, 27.6))
        for a, b, y0, y1 in hs:                                         # deep narrow windows
            r = z + .5; C.tag = 'rev'; quad(C, [(a, y0, z), (a, y0, r), (a, y1, r), (a, y1, z)], (1, 0, 0), mul(g, .8)); quad(C, [(b, y0, z), (b, y0, r), (b, y1, r), (b, y1, z)], (-1, 0, 0), mul(g, .8)); quad(C, [(a, y0, z), (b, y0, z), (b, y0, r), (a, y0, r)], UP, mul(g, .9))
            quad(ME('Glass', 'glass'), [(a, y0, r), (b, y0, r), (b, y1, r), (a, y1, r)], (0, 0, -1), GLASS); C.box((a - .3, y1, z - .45), (b + .3, y1 + .35, z), CAPC, '+z')
        if dr:
            S.tag = 'door'; S.box((-1.9, 0, z + .1), (1.9, 7.6, z + .5), TEALD, '-x+x-y+y+z'); quad(ME('Glass', 'glass'), [(-.7, 5.2, z + .04), (.7, 5.2, z + .04), (.7, 6.2, z + .04), (-.7, 6.2, z + .04)], (0, 0, -1), GLASS)
            for y in (1.4, 3.6): S.box((-1.4, y, z), (1.4, y + 1.2, z + .1), mul(TEALD, 1.2), '+z')
            C.tag = 'step'; C.box((-2.6, 0, -w - 1.6), (2.6, .5, z + .1), CAPC, '-y+z'); C.box((-2.5, 7.9, -w - 1.4), (2.5, 8.3, z), CAPC, '+z')
            for s in (-1, 1): C.box((min(s * 1.9, s * 2.3), 0, z - .2), (max(s * 1.9, s * 2.3), 7.9, z), CAPC, '+z-y+y')
        # the flare under the balcony, its low wall and rail
        b = 7.95; quad(m, [(-w, 31, -w), (w, 31, -w), (b - .3, 33.2, -b + .3), (-b + .3, 33.2, -b + .3)], (0, -1, -1), mul(g, .97))
        C.tag = 'balcony'; e = b - .3; C.box((-b, 34., -b), (b - .5, 35.1, -b + .5), POSTC, '-y+x'); S.tag = 'rail'
        q = e + .08 if t % 180 == 0 else e - .18; S.box((-q, 35.68, -e - .08), (q, 35.92, -e + .18), TEALD, '' if t % 180 == 0 else '-x+x')
        for x in (-e + .06, -e / 3, e / 3): S.cyl((x, 35.1, -e + .06), (x, 35.7, -e + .06), .13, 3, TEALD)
        # cabin: low wall, a band of windows all round, posts
        c = 4.9; K.tag = 'ext'; quad(K, [(-c, 34, -c), (c, 34, -c), (c, 37.3, -c), (-c, 37.3, -c)], (0, 0, -1), CREAM2, [DADO, DADO, DADO, DADO] if 0 else None); quad(K, [(-c, 41., -c), (c, 41., -c), (c, 41.9, -c), (-c, 41.9, -c)], (0, 0, -1), CREAM2)
        C.tag = 'sill'; C.box((-c - .3, 37.1, -c - .3), (c, 37.4, -c), CAPC, '+z'); G = ME('GlassLit', 'glass')
        quad(G, [(-c + .5, 37.4, -c + .3), (c - .5, 37.4, -c + .3), (c - .5, 41., -c + .3), (-c + .5, 41., -c + .3)], (0, 0, -1), WARM[0]); S.tag = 'win'
        quad(G, [(-c + .5, 39.6, -c + .24), (c - .5, 39.6, -c + .24), (c - .5, 41., -c + .24), (-c + .5, 41., -c + .24)], (0, 0, -1), WARM[1])
        for s in (-1, 1): a, b_ = sorted((s * c, s * (c - .7))); K.box((a, 37.4, -c), (b_, 41., -c + .5), CREAM2, '-y+y+z' + ('-x' if s < 0 else '+x'))
        for x in (-1.45, 1.45): S.box((x - .14, 37.4, -c + .02), (x + .14, 41., -c + .3), TEALD, '-y+y+z')
        S.box((-c + .7, 39.45, -c + .1), (c - .7, 39.65, -c + .3), TEALD, '-x+x+z')
    put(); C.tag = 'belt'
    for y in (10.2, 20.2): C.box((cx - w - .28, y, cz - w - .28), (cx + w + .28, y + .75, cz + w + .28), CAPC)
    C.tag = 'balcony'; C.box((cx - 7.95, 33.2, cz - 7.95), (cx + 7.95, 34., cz + 7.95), CAPC, cuts=[cx - 5, cx + 5], axis=0)
    hip((cx, cz), 7.6, 41.9, 46.2)
    # the search lamp's foot: post, plate, a cable box. The lamp turns 2.5 above the plate (PrisonBits LampHead)
    x, z = cx + lx * 7.5, cz + lz * 7.5; S.tag = 'socket'; S.lathe((x, 35.05, z), [(.36, 0), (.36, .74), (.66, .84), (.66, .94), (0, .94)], 7, [STEELD, STEELD, DARK, DARK])
    a, b = sorted((x - lx * .3, x - lx * .9)); S.box((a, 34.5, z - .35), (b, 35.5, z + .35), (170, 176, 176))
    mark('Lamp%d' % k, (x, 38.5, z), (0, 0, 0)); MARK['Lamp%d' % k]['look'] = None
    solid('Tower', (cx - w + 1., 0, cz - w + 1.), (cx + w - 1., 33.1, cz + w - 1.)); solid('TowerDeck', (cx - 7.9, 31.4, cz - 7.9), (cx + 7.9, 34, cz + 7.9), thing=True); solid('TowerCabin', (cx - 4.4, 34, cz - 4.4), (cx + 4.4, 41.8, cz + 4.4)); solid('TowerRoof', (cx - 8, 41.6, cz - 8), (cx + 8, 43, cz + 8), thing=True)


# ---- the gatehouse ----------------------------------------------------------------------------------------------------------
def gatehouse():
    hx0, hx1, hz0, hz1 = GATE['house']; gx0, gx1 = GATE['x']; F0, IN0, IN1 = 90.6, 92.4, 111.6; T1, T2 = (gx1, hx1), (gx0 - 11, gx0)
    B, K, C, S = ME('Brick', 'ext'), ME('Render', 'ext'), ME('Concrete'), ME('Steel'); op = [(gx0, -1), (gx0, 11), (gx0 + 2, 13), (gx1 - 2, 13), (gx1, 11), (gx1, -1)]; H1, H2 = 13.9, 22.
    def column(x0, x1, z0, z1, y0, y1, skip=''):
        for a, b, m, c in ((-4, 1.7, C, FOOT), (1.7, H1, K, CREAM2), (H1 + 1, H2, K, CREAM2), (H2 + .8, 27.2, K, CREAM2)):
            a, b = max(a, y0), min(b, y1)
            if b > a: o = .0; m.tag = 'ext'; m.box((x0, a, z0), (x1, b, z1), c, '-y+y' + skip)
    # the two towers on the road side
    for a, b in (T1, T2):
        inn, outn = (a, b) if (a, b) == T1 else (b, a); s = 1 if (a, b) == T1 else -1                  # inn = the gate's edge
        x = sorted((inn, inn + s * 1.5)); column(x[0], x[1], F0 - .4, IN0, -4, 27.2, '+z'); x = sorted((outn + s * .4, outn - s * 1.5)); column(x[0], x[1], F0 - .4, F0 + 1.5, -4, 27.2)
        p, q = a + 1.5, b - 1.5; W('Brick', 0, F0, -1, p, q, 1.7, H1, grad(mul(BRICK, .86), BRICK, 1.7, 6), pts=[((p + q) / 2, 4.)]); W('Concrete', 0, F0, -1, p, q, -4, 1.7, FOOT); W('Render', 0, F0, -1, p, q, H1 + 1, H2, CREAM2)
        W('Render', 0, F0, -1, p, q, H2 + .8, 27.2, CREAM2); lit(((p + q) / 2, 5.4, F0), 0, 4.4, 5.); lit(((p + q) / 2, 23.7, F0), 0, 5.2, 2.7, hood=False)
        # the upper room: the other three sides
        z1 = F0 + 11; W('Render', 0, z1, 1, a, b, H2 + .8, 27.2, CREAM2); W('Render', 2, inn, -s, IN0, z1, H2 + .8, 27.2, CREAM2)
        lit((inn, 23.7, 97.4), 90 if s > 0 else -90, 4.4, 2.7, hood=False); lit(((a + b) / 2, 23.7, z1), 180, 5.2, 2.7, hood=False)
        C.tag = 'cornice'; C.box((a - .75, 27.2, F0 - 1.05), (b + .75, 27.9, z1 + .75), CAPC); hip(((a + b) / 2, F0 + 5.5), 6.7, 28.3, 32., n=7)
        solid('GateTower', (a + .3, 0, F0 + .35), (b - .3, 13.8, IN0 - .2)); solid('GateTower', (a + .3, 14.4, F0 + .35), (b - .3, 28.2, z1 - .3))
    # its outer side: the towers' and the house's wall in one piece
    def outer(x, s, zz, y0):
        for z0, z1 in zz: W('Brick', 2, x, s, z0, z1, 1.7, H1, grad(mul(BRICK, .86), BRICK, 1.7, 6)); W('Concrete', 2, x, s, z0, z1, -4 if z1 < 101 else 0, 1.7, FOOT)
    outer(hx1, 1, ((F0 + 1.5, 100.6), (102.1, 110.5)), 0); W('Render', 2, hx1, 1, F0 + 1.5, 110.5, H1 + 1, H2, CREAM2, streaks(94, 110, H2 - .1, 3, CREAM2, (196, 178, 146), (2, 5))); W('Render', 2, hx1, 1, F0 + 1.5, F0 + 11, H2 + .8, 27.2, CREAM2); W('Render', 2, hx1, 1, F0 + 11, hz1, H2 + .8, 24.2, CREAM2)
    column(hx1 - 1.5, hx1 + .4, IN1 + .06, hz1 + .4, 0, H2); column(hx1 - .4, hx1 + .4, 110.5, IN1 + .06, 0, H2, '+z'); column(hx1 - .3, hx1 + .4, 100.6, 102.1, -4, H2); lit((hx1, 5.4, 96.4), -90, 4.4, 5.); lit((hx1, 16.4, 96.4), -90, 4.4, 3.6); lit((hx1, 16.4, 106.4), -90, 4.4, 3.6); lit((hx1, 23.7, 96.2), -90, 4.4, 2.7, hood=False)
    W('Render', 2, hx0 + 3, -1, F0 + 1.5, hz0, -4, 27.2, CREAM2); W('Render', 2, hx0 + 3, -1, hz0, F0 + 11, H2 + .8, 27.2, CREAM2); W('Render', 0, hz0, -1, hx0, hx0 + 3, 14.6, H2, CREAM2); W('Render', 2, hx0, -1, hz0, 110.5, 14.6, H2, CREAM2, streaks(94, 109, H2 - .1, 3, CREAM2, (196, 178, 146), (2, 5)))
    W('Render', 2, hx0, -1, hz0, hz1, H2 + .8, 24.2, CREAM2); W('Render', 0, hz0, -1, hx0, hx0 + 3, H2 + .8, 24.2, CREAM2); lit((hx0, 16.6, 106.6), 90, 4.4, 3.6)
    # the middle over the gate
    W('Render', 0, hz0, -1, gx0, gx1, 10., H1, CREAM2, [(op, None)]); W('Render', 0, hz0, -1, gx0, gx1, H1 + 1, H2, CREAM2); W('Render', 0, hz0, -1, gx0, gx1, H2 + .8, 24.6, CREAM2)
    C.tag = 'coping'; C.box((gx0 + .1, 24.6, hz0 - .3), (gx1 - .1, 25.05, hz0 + 1.3), CAPC); m = (gx0 + gx1) / 2; K.tag = 'ext'
    for d, y0, y1 in ((7.5, 25.05, 25.9), (4.5, 26.3, 27.)): K.box((m - d, y0, hz0), (m + d, y1, hz0 + 1), CREAM2, '-y+y'); C.box((m - d - .3, y1, hz0 - .3), (m + d + .3, y1 + .4, hz0 + 1.3), CAPC)
    W('Render', 0, hz0 + 1, 1, gx0, gx1, H2 + .8, 24.6, CREAM2)
    # belts round the whole house
    C.tag = 'belt'
    for y0, y1, o in ((H1, H1 + 1, .7), (H2, H2 + .8, .9)):
        C.box((T2[0] - o, y0, F0 - .4 - o), (hx1 + .4 + o, y1, IN0 - .3), CAPC, cuts=[gx0, m, gx1], axis=0); C.box((hx1 - .4, y0, IN0 - .3), (hx1 + .4 + o, y1, hz1 + .4 + o), CAPC, '-z'); C.box((hx0 - (o if y0 > 20 else 0), y0, hz1 - .3), (hx1 - .4, y1, hz1 + .4 + o), CAPC, '+x', cuts=[gx0, gx1], axis=0)
    C.box((hx0 - .9, H2, hz0 - .6), (T2[0] - .9, H2 + .8, hz0 + .4), CAPC, '+x'); C.box((hx0 - .9, H2, hz0 + .4), (hx0 + .4, H2 + .8, hz1 - .3), CAPC, '-z+z')
    # the back, seen from the loading yard
    opb = op
    for a, b in ((hx0, gx0), (gx1, hx1)):
        i = 1.5; column(*((gx0 - i, gx0) if b == gx0 else (gx1, gx1 + i)), IN1, hz1 + .4, 0, H2, '-z')
        if b == gx0: column(hx0 - .4, hx0 + i, IN1 + .06, hz1 + .4, 0, H2)
        p, q = a + i, b - i; W('Brick', 0, hz1, 1, p, q, 1.7, H1, grad(mul(BRICK, .86), BRICK, 1.7, 6), pts=[((p + q) / 2, 4.)]); W('Concrete', 0, hz1, 1, p, q, 0, 1.7, FOOT); W('Render', 0, hz1, 1, p, q, H1 + 1, H2, CREAM2)
        lit(((p + q) / 2, 5.4, hz1), 180, 4.4, 5.); lit(((p + q) / 2, 16.4, hz1), 180, 5., 3.6)
    W('Render', 0, hz1, 1, gx0, gx1, 10., H1, CREAM2, [(op, None)]); W('Render', 0, hz1, 1, gx0, gx1, H1 + 1, H2, CREAM2, pts=[(x, y) for x in (gx0 + 1., gx1 - 1.) for y in (H1 + 2., H2 - 1.)]); lit((m, 16.4, hz1), 180, 8., 3.6); W('Render', 0, hz1, 1, hx0, hx1, H2 + .8, 24.2, CREAM2)
    # roof and its low wall
    C.tag = 'coping'; y = 24.2; C.box((hx0 - .3, y, hz1 - 1), (hx1 + .3, y + .45, hz1 + .3), CAPC); C.box((hx1 - 1, y, F0 + 11.75), (hx1 + .3, y + .45, hz1 - 1), CAPC, '-z+z'); C.box((hx0 - .3, y, hz0 - .3), (hx0 + 1, y + .45, hz1 - 1), CAPC, '+z'); C.box((hx0 + 1, y, hz0 - .3), (hx0 + 2.9, y + .45, hz0 + 1), CAPC, '-x')
    for ax, at, s, a, b in ((0, hz1 - 1, -1, hx0 + 1, hx1 - 1), (2, hx0 + 1, 1, hz0 + 1, hz1 - 1), (2, hx1 - 1, -1, F0 + 11, hz1 - 1)): W('Render', ax, at, s, a, b, 22.8, y, mul(CREAM2, .92))
    sheet('Concrete', 'roof', lambda x, z: V((x, 22.8, z)), UP, (hx0 + 1, hx1 - 1, hz0 + 1, hz1 - 1), CONC, [(rect(a, b, 80, F0 + 11), None) for a, b in (T1, T2)], [(m, 106), (-140, 106)])
    # inside the drive: cream walls with a red foot, beams, two lamps, kerbed walks, the slots the gates slide into
    Y = 14.2; RED = 4.2; two = lambda a, b: [(rect(a, b, 0, RED), DADO), (rect(a, b, RED, RED + .35), (232, 226, 210))]; a, b = hx0 + .6, hx1 - .6; I = mul(CREAM2, .97)
    for at, s in ((IN0, 1), (IN1, -1)): W('Render', 0, at, s, a, b, 0, Y, I, two(a, b) + [(op, None)], tag='in')
    W('Render', 2, b, -1, IN0, IN1, 0, Y, I, two(IN0, IN1), tag='in'); W('Render', 2, a, 1, IN0, IN1, 0, Y, I, two(IN0, IN1) + [(rect(IN0, IN0 + 1.2, 0, 13.9), DARK), (rect(IN1 - 1.2, IN1, 0, 13.9), DARK)], tag='in')
    sheet('Render', 'in', lambda x, z: V((x, Y, z)), -UP, (a, b, IN0, IN1), mul(CREAM2, .9), pts=[(x, 102) for x in (-135, -122, -109)])
    for x in (-134.6, -122., -109.4): C.tag = 'beam'; C.box((x - .7, 13.3, 94.), (x + .7, Y, 110.), CAPC, '+y')
    for z0, z1 in ((hz0, IN0), (IN1, hz1)):                                       # the thickness of the wall over the gate
        for (x0, y0), (x1, y1) in zip(op[1:], op[2:5]): quad(ME('Render', 'rev'), [(x0, y0, z0), (x1, y1, z0), (x1, y1, z1), (x0, y0, z1)], (-(y1 - y0) if x0 < m else (y0 - y1) * -1, -1, 0), mul(CREAM2, .86))
    for x0, x1 in ((a, gx0 - 1.2), (gx1 + 1.2, b)):
        C.tag = 'walk'; C.box((x0, 0, 94.2), (x1, .35, 109.8), CAPC, '-y'); solid('GateWalk', (x0, -1, 94.2), (x1, .35, 109.8))
    lit((b, 4.8, 102.), 90, 6.4, 3.8, hood=False)
    S.tag = 'rail'
    for z in (GATE['outer_z'], GATE['inner_z']): S.box((a, 0, z - .1), (gx1, .09, z + .1), STEELD, '-y');
    G = ME('GlassLit', 'lamp')
    for z in (97.4, 106.6): S.box((m - 7.6, 13.75, z - .5), (m - 3.4, Y, z + .5), STEELD, '+y'); G.box((m - 7.4, 13.6, z - .35), (m - 3.6, 13.75, z + .35), (255, 240, 206), '+y')
    # yellow and black guards at the four corners a truck can hit
    for x, s in ((gx0, 1), (gx1, -1)):
        for z0, z1 in ((F0 - .4, IN0), (IN1, hz1 + .4)):
            for i in range(4): quad(ME('Steel', 'guard'), [(x + s * .07, .1 + i * .8, z0), (x + s * .07, .1 + i * .8, z1), (x + s * .07, .9 + i * .8, z1), (x + s * .07, .9 + i * .8, z0)], (s, 0, 0), (YELL, BLACK)[i % 2])
            z = z0 if z0 < 100 else z1; k = -1 if z0 < 100 else 1
            for i in range(4): a_, b_ = sorted((x + s * .07, x - s * 1.)); quad(ME('Steel', 'guard'), [(a_, .1 + i * .8, z + k * .07), (b_, .1 + i * .8, z + k * .07), (b_, .9 + i * .8, z + k * .07), (a_, .9 + i * .8, z + k * .07)], (0, 0, k), (YELL, BLACK)[i % 2])
    # the board over the gate, lamps above it
    x0, x1 = m - 16.2, m + 16.2; S.tag = 'sign'; S.box((x0, 15.3, 89.3), (x1, 21.5, 90.14), STEELD, cuts=[m - 8, m, m + 8], axis=0); W('Steel', 0, 89.23, -1, x0 + .35, x1 - .35, 15.65, 21.15, NAVY, pts=[(m, 18.4)], tag='sign'); mark('Sign', (m, 18.4, 89.12), (0, 0, -1))
    for x in (m - 10.5, m, m + 10.5): S.box((x - .11, 22.8, 87.4), (x + .11, 23.02, 90.4), DARK, '+z'); S.solid([[(x - .8, 22.9, 87.), (x + .8, 22.9, 87.), (x + .8, 22.9, 87.9), (x - .8, 22.9, 87.9)], [(x - .8, 22.9, 87.), (x + .8, 22.9, 87.), (x + .8, 22.3, 86.8), (x - .8, 22.3, 86.8)], [(x - .8, 22.9, 87.9), (x + .8, 22.9, 87.9), (x + .8, 22.3, 86.8), (x - .8, 22.3, 86.8)],
                   [(x - .8, 22.9, 87.), (x - .8, 22.9, 87.9), (x - .8, 22.3, 86.8)], [(x + .8, 22.9, 87.), (x + .8, 22.9, 87.9), (x + .8, 22.3, 86.8)]], (x, 22.7, 87.2), DARK)
    # lanterns beside the gate
    for i, x in enumerate((gx1 + .75, gx0 - .75)):
        z = F0 - 1.9; S.tag = 'lantern'; S.box((x - .1, 12.1, z - .1), (x + .1, 12.3, F0 - .4), DARK, '+z'); S.lathe((x, 10.3, z), [(.0, 0), (.42, 0), (.42, .2)], 6, DARK); S.lathe((x, 11.5, z), [(.62, 0), (.5, .3), (.12, .62), (0, .8)], 6, DARK)
        ME('GlassLit', 'lamp').lathe((x, 10.5, z), [(.34, 0), (.46, 1.)], 6, (255, 236, 190)); mark('GateLamp%d' % (i + 1), (x, 11., z - .1), (0, 0, -1))
        for k in range(3): t = k * 2.094 + .5; S.cyl((x + math.cos(t) * .42, 10.5, z + math.sin(t) * .42), (x + math.cos(t) * .54, 11.5, z + math.sin(t) * .54), .05, 3, DARK)
    # the low wing: the open gates slide into it
    x0, x1, H = hx0 - 9.2, hx0, 14.6
    for at, s, y0 in ((hz0, -1, -4), (hz1, 1, 0)):
        W('Render', 0, at, s, x0, hx0 + (3 if s < 0 else 0), 4.2, H1 if s < 0 else H, CREAM2, streaks(x0 + 1, x1 - 1, H1 - .3, 2, CREAM2, (196, 178, 146), (2, 5))); W('Brick', 0, at, s, x0, hx0 + (3 if s < 0 else 0), 1.5, 4.2, BRICK); W('Concrete', 0, at, s, x0, hx0 + (3 if s < 0 else 0), y0, 1.5, FOOT)
        lit((x0 + 4.6, 6.4, at), 0 if s < 0 else 180, 4.4, 4., dark=True)
    W('Render', 0, hz0, -1, hx0, hx0 + 3, H1, H, CREAM2)
    for z0, z1, y0 in ((hz0, Z0, -4), (Z0 + WALL_T, hz1, 0)): W('Render', 2, x0, -1, z0, z1, 4.2, H, CREAM2, streaks(z0 + .5, z1 - 1, H - .3, 2, CREAM2, (196, 178, 146), (2, 5))); W('Brick', 2, x0, -1, z0, z1, 1.5, 4.2, BRICK); W('Concrete', 2, x0, -1, z0, z1, y0, 1.5, FOOT)
    C.tag = 'coping'
    for z0, z1 in ((hz0 - .35, Z0), (Z0 + WALL_T, hz1 + .35)): C.box((x0 - .35, H, z0), (x1, H + .5, z1), CAPC, '+x' + ('+z' if z1 == Z0 else '-z'))
    # solids
    solid('GateWing', (x0 + .2, -1, hz0 + .3), (x1 - .1, H - .1, hz1 - .3)); solid('GateSide', (hx0, 0, hz0 + .7), (hx0 + .6, 13.8, IN1), thing=True); solid('GateSide', (hx1 - .6, 0, hz0), (hx1, 13.8, hz1), thing=True); solid('GateSide', (T2[0] - 3, 0, hz0 + .1), (T2[0] + .3, 13.8, IN0), thing=True)
    solid('GateBack', (hx0 + .3, 0, IN1 + .1), (gx0 - .1, 13.8, hz1 - .1), thing=True); solid('GateBack', (gx1 + .1, 0, IN1 + .1), (hx1 - .3, 13.8, hz1 - .1), thing=True)
    solid('GateUpper', (hx0 + .3, 14.3, hz0 + .3), (hx1 - .3, 22.6, hz1 - .3)); solid('WallTop', (hx0, 22.6, Z0 + .4), (hx1, 60, Z0 + 1.2), clear=True); solid('WallTop', (hx1 - 1.2, 22.6, Z0 + .4), (hx1 - .4, 60, hz1), clear=True)


# ---- the ground, the loading yard, the lane ----------------------------------------------------------------------------------
def line(x0, z0, x1, z1, w=.5, c=YEL, y=.06):
    a, b = V((x0, y, z0)), V((x1, y, z1)); d = (b - a).normalized(); s = V((-d.z, 0, d.x)) * w / 2; quad(ME('Lines', 'line'), [a + s, b + s, b - s, a - s], UP, c)


def wavy(a, b, fixed, away, step=15., lo=3.5, hi=10.):
    """The worn edge of the grass along a wall: points from a to b, each its own distance away from it."""
    n = max(2, round(abs(b - a) / step)); return [(a + (b - a) * (i + R.uniform(-.25, .25) * (0 < i < n)) / n, fixed + away * R.uniform(lo, hi)) for i in range(n + 1)]


def blob(x, z, rx, rz, k=9): f = R.random() * 6; return [(x + math.cos(f + i * 6.283 / k) * rx * R.uniform(.65, 1.2), z + math.sin(f + i * 6.283 / k) * rz * R.uniform(.65, 1.2)) for i in range(k)]


def ground():
    x0, x1, z0, z1 = X0 + WALL_T, X1 - WALL_T, Z0 + WALL_T, Z1 - WALL_T; L = LOADING; e = .3
    P = lambda x, z: V((x, 0, z)); sand = lambda x, z: mul(DIRT, 1 + .09 * noise.noise(V((x * .05, 0, z * .05))) - .06 * max(0, noise.noise(V((x * .13, 5, z * .13))))); grass = lambda x, z: mul(GRASS, 1 + .10 * noise.noise(V((x * .07, 9, z * .07))))
    S = ('YardGround', sand); G = ('Lawn', grass)
    west = [(x, z) for z, x in wavy(z0 + 4, z1 - 5, x0, 1)]; back = wavy(x0 + 6, x1 - 5, z1, -1); front = wavy(x1 - 60, x0 + 6, z0, 1, hi=6.); east = [(x, z) for z, x in wavy(z1 - 6, L[3] + 2, x1, -1, 13, 2., 4.5)]
    ring = west + back + east + [(x1 - 3, z0 + 6)] + front                                                 # the sand is what is left inside the grass
    boxes = [CELLS['box'], CANTEEN['box'], KITCHEN['box'], POWER['box'], LAUNDRY['box']]; hole = [(rect(a + e, b - e, c + e, d - e), None) for a, b, c, d in boxes]
    tufts = [(blob(x, z, a, b), G) for x, z, a, b in ((-398, 200, 11, 4.5), (-318, 296, 15, 7), (-226, 214, 11, 4), (-206, 306, 13, 5), (-344, 194, 14, 3.6), (-262, 281, 13, 10), (-420, 268, 6, 13))]
    pts = [(x, z) for x in range(-405, -195, 26) for z in (206, 226, 246, 266, 286, 306)] + [(x, 114) for x in range(-410, -190, 24)]
    house = (GATE['house'][0] - 9.2, x1 + 1, z0 - 1, GATE['house'][3]); load = (L[0], x1 + 1, house[3], L[3])
    sheet('Lawn', 'floor', P, UP, (x0, x1, z0, z1), G, [(ring, S)] + tufts + hole + [(rect(*load), None), (rect(*house), None)], [p for p in pts if not any(a - 2 < p[0] < b + 2 and c - 2 < p[1] < d + 2 for a, b, c, d in boxes)])
    A = lambda x, z: mul(ASPH, 1 + .07 * noise.noise(V((x * .08, 2, z * .08))) - (.13 if abs(x + 122) < 4.6 and 150 < z < 186 else 0))
    oil = ((-122.6, 163, 2.1, 2.8, .5), (-120.8, 173, 1.6, 1.9, .55), (-150, 144, 4.6, 2.4, .72), (-124, 134, 1.8, 4.6, .74)); mend = lambda k: lambda x, z: mul(A(x, z), k); spots = [(rect(-170, -158, 176, 189), mend(.86)), (rect(-149, -139.5, 126, 133), mend(1.1)), (rect(-158, -151, 205, 218), mend(1.09)), *[(blob(q, w, a, b, 8), lambda x, z, q=q, w=w, k=k: mul(A(x, z), k if abs(x - q) + abs(z - w) < .05 else 1)) for q, w, a, b, k in oil]]
    sheet('Ground', 'floor', P, UP, (L[0], x1, L[2], L[3]), A, spots, pts=[q[:2] for q in oil] + [(x, z) for x in (-168, -152, -138, -127, -117, -108) for z in (118, 130, 146, 157, 170, 182, 196, 214, 226)])
    gx0, gx1 = GATE['x']; g0, g1 = GATE['house'][0] + .6, X1 - .6
    sheet('Ground', 'floor', P, UP, (gx0, gx1, LANE0, 92.4), A, pts=[(x, z) for x in (-128, -122, -116) for z in range(-12, 92, 13)]); sheet('Ground', 'floor', P, UP, (g0, g1, 92.4, 111.6), A, [(rect(a, b, 94.6, 109.4), None) for a, b in ((g0 + .4, gx0 - 1.6), (gx1 + 1.6, g1 - .4))], [(-122, 102)]); sheet('Ground', 'floor', P, UP, (gx0, gx1, 111.6, L[2]), A)
    # kerbs: the land beside the lane lies lower, so they go down
    C = ME('Concrete', 'kerb'); zs = [LANE0, 8, 36, 64, F0G]
    for x, s in ((gx0, -1), (gx1, 1)):
        o = x + s * .8; prof = [(x, -.05), (x, .32), (x + s * .12, .4), (o, .4), (o, -4)]
        for a, b in zip(zs, zs[1:]):
            for (p, y), (q, w) in zip(prof, prof[1:]): quad(C, [(p, y, a), (q, w, a), (q, w, b), (p, y, b)], V((-(w - y) * -s if p != q or abs(p - x) < .01 else s, 0, 0)) + V((0, 1 if p != q else 0, 0)) if False else (V((-s, 0, 0)) if abs(p - q) < .01 and abs(p - x) < .01 else V((s, 0, 0)) if abs(p - q) < .01 else UP), CAPC, [CAPC, CAPC, CAPC, CAPC] if y > -1 and w > -1 else [mix(FOOT, CAPC, .5), FOOT, FOOT, mix(FOOT, CAPC, .5)])
    quad(C, [(gx0 - .8, 0, LANE0), (gx1 + .8, 0, LANE0), (gx1 + .8, -4, LANE0), (gx0 - .8, -4, LANE0)], (0, 0, -1), FOOT)
    for x, s in ((gx0, -1), (gx1, 1)): quad(C, [(x, 0, LANE0), (x + s * .8, 0, LANE0), (x + s * .8, .4, LANE0), (x + s * .12, .4, LANE0), (x, .32, LANE0)], (0, 0, -1), CAPC)
    # paint: the middle of the lane, the stop line, the truck's place, a walk to the kitchen, bays
    c = (gx0 + gx1) / 2
    for i in range(9): line(c, -16 + i * 11.4, c, -10.5 + i * 11.4, .4)
    line(gx0 + 1, 86.4, gx1 - 1, 86.4, 1.); T = TRUCK['yard']
    for s in (-1, 1): line(c + s * 5.4, T - 15.45, c + s * 5.4, T + 10.3)
    line(c - 5.1, T - 15.2, c + 5.1, T - 15.2)
    for i in range(6): z = T + 11.4 + i * 1.5; line(c - 5.2, z, c + 5.2, z + 1.4, .5)
    line(c - 5.6, T + 10.6, c + 5.6, T + 10.6); line(c - 5.6, T + 21.6, c + 5.6, T + 21.6)
    for i in range(14): line(-179 + i * 3.6, 150.6, -179 + i * 3.6, 157.4, 1.1)
    for i in range(5): line(-180.6, 114.6 + i * 6.4, -166, 114.6 + i * 6.4, .45, (222, 218, 206))
    for i in range(6): line(-104.8, 120 + i * 15, -104.8, 129 + i * 15, .4)
    # solids: one plate with the shaft of the drain left open
    a, b, c_, d = GRATE[0] - 3, GRATE[0] + 3, GRATE[2] - 3, GRATE[2] + 3
    for lo, hi in (((X0, Z0), (a, Z1)), ((a, Z0), (b, c_)), ((a, d), (b, Z1)), ((b, Z0), (X1, Z1))): solid('PrisonGround', (lo[0], -1.6, lo[1]), (hi[0], 0, hi[1]), ground=True)
    solid('Lane', (gx0 - .8, -4, LANE0), (gx1 + .8, 0, Z0), ground=True); solid('GateFloor', (GATE['house'][0], -1.6, 90.2), (X1, 0, Z0), ground=True)


LANE0, F0G = -20., 90.2


def crate(x, z, w, h, d, turn=0, y=0., full=None):
    """A slatted wooden crate: dark inside, boards on it with gaps, corner posts. full: the colour of what lies in it."""
    put((x, y, z), turn); M = ME('Wood', 'crate'); a, b = w / 2, d / 2; dk = (96, 66, 44); n = 3; g = .16
    M.box((-a, .1, -b), (a, h - (.5 if full else .04), b), dk, '-y' + ('+y' if full else ''))
    for i in range(n):
        y0, y1 = h * i / n + g / 2, h * (i + 1) / n - g / 2; c = mul(WOODC, R.uniform(.86, 1.08))
        for s in (-1, 1): quad(M, [(-a, y0, s * (b + .1)), (a, y0, s * (b + .1)), (a, y1, s * (b + .1)), (-a, y1, s * (b + .1))], (0, 0, s), c); quad(M, [(s * (a + .1), y0, -b), (s * (a + .1), y0, b), (s * (a + .1), y1, b), (s * (a + .1), y1, -b)], (s, 0, 0), mul(c, .96))
        if not full: q = -b + d * i / n; quad(M, [(-a - .1, h + .08, q + g / 2), (a + .1, h + .08, q + g / 2), (a + .1, h + .08, q + d / n - g / 2), (-a - .1, h + .08, q + d / n - g / 2)], UP, c)
    for s in (-1, 1):
        for t in (-1, 1): p, q = sorted((s * (a - .22), s * (a + .2))); r, u = sorted((t * (b - .22), t * (b + .2))); M.box((p, 0, r), (q, h + .02, u), mul(WOODC, .84), '-y' + ('+x' if s < 0 else '-x') + ('+z' if t < 0 else '-z'))
    if full:
        T = ME('Things', 'food'); k = 2
        for i in range(k):
            for j in range(2): T.lathe((-a + w * (i + .5) / k, h - .62, -b + d * (j + .5) / 2), [(w / k * .46, .1), (w / k * .34, .55), (0, .8)], 5, mul(full, R.uniform(.88, 1.1)))
    put()


def sack(x, y, z, turn, c=(222, 206, 168)):
    put((x, y, z), turn); T = ME('Things', 'sack'); a, b, h = 1.3, .95, .85; k = R.uniform(.92, 1.04); c = mul(c, k)
    top, mid, low = [[(sx * p, yy, sz * q) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for p, q, yy in ((a * .66, b * .5, h), (a, b, h * .5), (a * .8, b * .75, 0))]
    quad(T, top, UP, c)
    for i in range(4): j = (i + 1) % 4; m = V(mid[i]) + V(mid[j]); quad(T, [mid[i], mid[j], top[j], top[i]], V((m.x, 1.5, m.z)), c); quad(T, [low[i], low[j], mid[j], mid[i]], V((m.x, -.5, m.z)), mul(c, .86))
    put()


def bottle(x, z, c, big=True):
    T = ME('Things', 'gas'); r, h = (.72, 3.1) if big else (.62, 1.7)
    T.lathe((x, .5, z), [(r, 0), (r, h * .82), (r * .72, h * .95), (.26, h)], 7, [c, c, mul(c, 1.08)], sharp=70); T.lathe((x, .5 + h, z), [(.4, -.02), (.4, .42)], 6, STEELD); T.lathe((x, .5 + h, z), [(.16, -.02), (.16, .34)], 4, (188, 160, 84))


def loading():
    C, S = ME('Concrete', 'pad'), ME('Steel', 'rack')
    # gas bottles on a pad with a rail, against the kitchen's wall
    C.box((-181.8, 0, 161.4), (-179.2, .5, 173.4), CAPC, '-y-x'); solid('GasPad', (-181.8, 0, 161.4), (-179.2, 3.9, 173.4), thing=True)
    for i, c in enumerate(((52, 104, 156), (52, 104, 156), (206, 112, 52), (52, 104, 156), (206, 112, 52), (176, 60, 48))): bottle(-180.7, 162.6 + i * 1.85, c, i != 4)
    for z in (161.7, 173.1): S.cyl((-179.45, .5, z), (-179.45, 3.72, z), .12, 4, YELL, '+', phase=.785)
    for y in (2.2, 3.4): S.box((-179.53, y, 161.8), (-179.37, y + .16, 173.), YELL, '-z+z')
    # crates: what the truck brought, along the east wall and by the laundry
    G, O = (128, 168, 84), (222, 132, 58)
    for a in ((-106.4, 178, 4.2, 3.4, 3.6, 4), (-106.8, 183, 4.2, 3.4, 3.6, -5), (-106.5, 180.4, 4., 3., 3.4, 9, 3.5), (-106.2, 188.6, 4., 2.4, 3.2, 90, 0, G), (-107.2, 193, 4., 2.4, 3.2, 82, 0, O), (-173, 226.2, 4.4, 3.6, 3.6, 0), (-168, 226, 4.4, 3.6, 3.6, 6), (-170.6, 226.2, 4., 3., 3.2, -7, 3.7), (-162.6, 226.4, 4., 2.4, 3.2, 3, 0, G)): crate(*a)
    solid('Crates', (-108.8, 0, 176), (-104.2, 6.6, 185), thing=True); solid('Crates', (-108.8, 0, 186.6), (-104.4, 2.6, 195), thing=True); solid('Crates', (-175.3, 0, 224.3), (-165.7, 6.8, 228.1), thing=True); solid('Crates', (-164.7, 0, 224.7), (-160.5, 2.6, 228.1), thing=True)
    # sacks of rice on a pallet
    M = ME('Wood', 'pallet'); x, z = -145.5, 226.
    for i in range(3): M.box((x - 2.6, .3, z - 2 + i * 1.5), (x + 2.6, .5, z - 1 + i * 1.5), mul(WOODC, .9), '-y')
    for s in (-2.2, 2.2): M.box((x + s - .3, 0, z - 1.9), (x + s + .3, .3, z + 1.9), WOODD, '-y+y')
    for i, (dx, dy, dz, t) in enumerate(((-1.15, .5, -1.25, 90), (1.1, .5, -1.2, 86), (-1.1, .5, 1.3, 95), (1.15, .5, 1.25, 90), (-.1, 1.3, -.95, 4), (.15, 1.33, 1.05, -5), (0, 2.12, 0, 82))): sack(x + dx, dy, z + dz, t)
    solid('Sacks', (x - 2.6, 0, z - 2.2), (x + 2.6, 2.6, z + 2.2), thing=True)


def fence():
    x = FENCE['x']; F, S, C, WI = ME('Fence', 'net'), ME('Steel', 'fence'), ME('Concrete', 'kerb'), ME('Wire', 'wire'); g0, g1 = FENCE['gate']; za, zb = LAUNDRY['box'][2:]; runs = [(FENCE['z'][0], g0), (g1, za), (zb, FENCE['z'][1])]; T = (104, 124, 122)
    def net(a, b, y0, y1):
        for s in (-1, 1): quad(F, [(x + s * .03, y0, a), (x + s * .03, y0, b), (x + s * .03, y1, b), (x + s * .03, y1, a)], (s, 0, 0), (168, 172, 172))
    for a, b in runs:
        n = max(1, round((b - a) / 7.7)); C.box((x - .4, 0, a), (x + .4, .4, b), CAPC, '-y'); net(a, b, .4, 13.6); st = [a + (b - a) * i / n for i in range(n + 1)]
        for i, z in enumerate(st):
            z = min(max(z, a + .22), b - .22); r = .22 if z in (g0 - .22, g1 + .22) else .16
            S.cyl((x, .4, z), (x, 13.8, z), r, 4, T, '+', phase=.785); WI.cyl((x, 13.7, z), (x - 1.1, 14.9, z), .08, 3, T, '+')
        for y in (.75, 7., 13.5): S.box((x - .09, y, a + .3), (x + .09, y + .18, b - .3), T, '-z+z')
        for k in (.35, .7, 1.): WI.cyl((x - 1.1 * k, 13.7 + 1.2 * k, a), (x - 1.1 * k, 13.7 + 1.2 * k, b), .045, 3, (124, 120, 114))
        solid('Fence', (x - .15, 0, a), (x + .15, 14, b), glass=True); solid('FenceTop', (x - .15, 14, a), (x + .15, 30, b), clear=True)
    net(g0, g1, 9., 13.6); S.box((x - .16, 8.95, g0 - .1), (x + .16, 9.25, g1 + .1), T, '-z+z'); S.box((x - .09, 13.5, g0 - .1), (x + .09, 13.68, g1 + .1), T, '-z+z')
    solid('Fence', (x - .15, 9, g0), (x + .15, 14, g1), glass=True); solid('FenceTop', (x - .15, 14, g0), (x + .15, 30, g1), clear=True); mark('FenceGate', (x, 0, (g0 + g1) / 2), (1, 0, 0))
    # two piers shut the gap between the fence and the laundry's corners
    for z in (za - .95, zb + .15): C.tag = 'pier'; C.box((x - .7, 0, z), (LAUNDRY['box'][0] + .8, 14.3, z + .8), CAPC, '-y', [1.4], 1); solid('Pier', (x - .5, 0, z + .13), (LAUNDRY['box'][0] + .6, 14, z + .67), thing=True)


# ---- the drain --------------------------------------------------------------------------------------------------------------
CZ = sum(TUNNEL['z']) / 2; HW = (TUNNEL['z'][1] - TUNNEL['z'][0]) / 2; FL, TOP = TUNNEL['floor'], TUNNEL['top']; SPR, LEDGE = -6.6, 1.; LY = FL + .85
ANG = [0, 25, 48.19, 69, 90, 111, 131.81, 155, 180]
ARCH = [(CZ - HW * math.cos(math.radians(a)), SPR + (TOP - SPR) * math.sin(math.radians(a))) for a in ANG]
SIDE = [(CZ - HW, LY)] + ARCH + [(CZ + HW, LY)]
def brickc(z, y): return mix(mix(SLIME, DBD, .45), DB, min(1, max(0, (y - LY) / 2.6))) if y < SPR else mix(DB, DBD, .45 * (y - SPR) / (TOP - SPR))


def drain():
    B, C, S, L, Q = ME('DrainBrick', 'drain'), ME('DrainConcrete', 'drain'), ME('Steel', 'drain'), ME('Tubes', 'lamp'), ME('Water', 'water'); x0 = GRATE[0] - 3; x1 = TUNNEL['x'][1]; xs = GRATE[0] + 3; g1, g2 = TUNNEL['gates']; s_ = .45; t_ = 1.5
    mid = V((0, SPR, CZ))
    def tube(a, b, m, prof, colf, skip=lambda z0, z1: False):
        for (z0, y0), (z1, y1) in zip(prof, prof[1:]):
            if skip(z0, z1): continue
            n = V((0, SPR - (y0 + y1) / 2, CZ - (z0 + z1) / 2)) if y0 != y1 or True else 0; n = V((0, -(z1 - z0), y1 - y0)); n = n if n.dot(V((0, -8 - (y0 + y1) / 2, CZ - (z0 + z1) / 2))) > 0 else -n
            quad(m, [(a, y0, z0), (b, y0, z0), (b, y1, z1), (a, y1, z1)], n, 0, [colf(z0, y0), colf(z0, y0), colf(z1, y1), colf(z1, y1)])
    parts = [(x0, xs), (xs, -114.), (-114., g1 - t_), (g1 + t_, -88.), (-88., g2 - t_), (g2 + t_, -56.), (-56., x1)]
    for i, (a, b) in enumerate(parts):
        tube(a, b, B, SIDE, brickc, (lambda z0, z1: abs((z0 + z1) / 2 - CZ) < 3) if i == 0 else (lambda z0, z1: False))
        for s in (-1, 1):
            z, w = CZ + s * HW, CZ + s * (HW - LEDGE); quad(C, [(a, LY, z), (b, LY, z), (b, LY, w), (a, LY, w)], UP, DC, [mix(DC, SLIME, .5)] * 2 + [DC] * 2); quad(C, [(a, FL - .1, w), (b, FL - .1, w), (b, LY, w), (a, LY, w)], (0, 0, -s), 0, [SLIME, SLIME, DCD, DCD])
        quad(C, [(a, FL - .1, CZ - HW + LEDGE), (b, FL - .1, CZ - HW + LEDGE), (b, FL - .1, CZ + HW - LEDGE), (a, FL - .1, CZ + HW - LEDGE)], UP, mix(DCD, SLIME, .5)); quad(Q, [(a, FL + .22, CZ - HW + LEDGE), (b, FL + .22, CZ - HW + LEDGE), (b, FL + .22, CZ + HW - LEDGE), (a, FL + .22, CZ + HW - LEDGE)], UP, WATER)
        for x, n in ((a, -1), (b, 1)):                                  # the ledge's ends at a water gate and at the way out
            if x in (g1 - t_, g1 + t_, g2 - t_, g2 + t_, x1):
                for s in (-1, 1): z, w = CZ + s * HW, CZ + s * (HW - LEDGE); quad(C, [(x, FL - .1, z), (x, FL - .1, w), (x, LY, w), (x, LY, z)], (n, 0, 0), DCD)
    # brick ribs that carry the arch
    inner = [(CZ + (z - CZ) * .945, SPR + (y - SPR) * .93 if y > SPR else y) for z, y in SIDE]
    for x in (-118.4, -95.5, -80.5, -63.6, -48.):
        a, b = x - .55, x + .55; tube(a, b, B, inner, lambda z, y: mul(brickc(z, y), 1.1))
        for q, n in ((a, -1), (b, 1)):
            for (p0, p1, i0, i1) in zip(SIDE, SIDE[1:], inner, inner[1:]): quad(B, [(q, p0[1], p0[0]), (q, p1[1], p1[0]), (q, i1[1], i1[0]), (q, i0[1], i0[0])], (n, 0, 0), mul(DB, .8))
    # water gates: a concrete frame before and behind the slot, steel guides, the house of the gate up on the land
    op = [(CZ - 3.9, FL - .1), (CZ - 3.9, -5.9), (CZ - 2.7, -4.7), (CZ + 2.7, -4.7), (CZ + 3.9, -5.9), (CZ + 3.9, FL - .1)]
    for i, g in enumerate((g1, g2)):
        mark('WaterGate%d' % (i + 1), (g, FL, CZ), (-1, 0, 0)); out = [(CZ - HW, FL - .1)] + ARCH + [(CZ + HW, FL - .1)]
        for s in (-1, 1):
            for x, n in ((g + s * t_, s), (g + s * s_, -s)):
                P = lambda z, y, x=x: V((x, y, z)); full = (CZ - HW, CZ + HW, FL - .1, TOP) if n == s else (CZ - HW - .1, CZ + HW + .1, FL - .1, TOP + .2)
                corner = [([(CZ - HW, SPR), (CZ - HW, TOP)] + ARCH[4:0:-1], None), ([(CZ + HW, SPR), (CZ + HW, TOP)] + ARCH[4:-1], None)] if n == s else []
                sheet('DrainConcrete', 'drain', P, (n, 0, 0), full, lambda z, y: mix(mix(DCD, SLIME, .6), DC, min(1, (y - FL) / 3.)), corner + [(op, None)])
            a, b = sorted((g + s * t_, g + s * s_))
            for (z0, y0), (z1, y1) in zip(op, op[1:]): n = V((0, -(z1 - z0), y1 - y0)); n = n if n.dot(V((0, -8 - (y0 + y1) / 2, CZ - (z0 + z1) / 2))) > 0 else -n; quad(C, [(a, y0, z0), (b, y0, z0), (b, y1, z1), (a, y1, z1)], n, mul(DC, .84))
            for z in (-1, 1):                                               # guides with bolts
                p, q = sorted((CZ + z * 3.95, CZ + z * 4.35)); r, u = sorted((g + s * t_, g + s * (t_ + .3))); S.box((r, LY if 0 else FL + .1, p), (u, -5.2, q), (92, 78, 68), '-y' + ('-x' if s > 0 else '+x'))
            quad(C, [(a, FL - .1, op[0][0]), (b, FL - .1, op[0][0]), (b, FL - .1, op[-1][0]), (a, FL - .1, op[-1][0])], UP, mix(DCD, SLIME, .5)); 
        quad(Q, [(g - t_, FL + .22, op[0][0]), (g + t_, FL + .22, op[0][0]), (g + t_, FL + .22, op[-1][0]), (g - t_, FL + .22, op[-1][0])], UP, WATER); a, b = g - s_, g + s_
        for s in (-1, 1): z = CZ + s * (HW + .1); quad(C, [(a, FL - .1, z), (b, FL - .1, z), (b, TOP + .2, z), (a, TOP + .2, z)], (0, 0, -s), mul(DCD, .7))
        quad(C, [(a, FL - .1, CZ - HW), (b, FL - .1, CZ - HW), (b, FL - .1, CZ + HW), (a, FL - .1, CZ + HW)], UP, SLIME)
        for s in (-1, 1): solid('SluiceSide', (g - t_, FL, CZ + s * 3.9), (g + t_, TOP, CZ + s * HW), thing=True)
        K = ME('Concrete', 'sluice'); h = 5.6; K.box((g - 1.1, -4. if g > X1 else 0, CZ - 5.4), (g + 1.1, h, CZ + 5.4), POSTC, '-y+y', [1.2], 1)
        for z in (-4.8, 0, 4.8): K.box((g - 1.4, -4. if g > X1 else 0, CZ + z - .7), (g + 1.4, h, CZ + z + .7), CAPC, '-y+y')
        K.box((g - 1.65, h, CZ - 5.8), (g + 1.65, h + .5, CZ + 5.8), CAPC); solid('Sluice', (g - .9, -2.4, CZ - 5.2), (g + .9, h + .3, CZ + 5.2))
        S.tag = 'wheel'; S.cyl((g, h + .5, CZ), (g, h + 2.1, CZ), .16, 5, STEELD, '+'); S.ring((g, h + 1.8, CZ), (0, 1, 0), .95, .1, 8, 3, (150, 60, 46))
        for t in (0, 1.571): d = V((math.cos(t), 0, math.sin(t))) * .95; S.cyl(V((g, h + 1.8, CZ)) - d, V((g, h + 1.8, CZ)) + d, .07, 3, (150, 60, 46))
    # the end under the laundry: a shaft of 6 x 6 up to its floor, iron rungs
    Y = GRATE[1]; z0, z1 = CZ - 3, CZ + 3; B.tag = 'drain'; dark = lambda z, y: mix(brickc(z, y), DBD, .3)
    sheet('DrainBrick', 'drain', lambda z, y: V((x0, y, z)), (1, 0, 0), (CZ - HW, CZ + HW, LY, -.9), dark, [([(CZ - HW, SPR), (CZ - HW, -.9), (z0, -.9)] + ARCH[2:0:-1], None), ([(CZ + HW, SPR), (CZ + HW, -.9), (z1, -.9)] + ARCH[6:8], None)])
    quad(C, [(x0, FL - .1, CZ - HW + LEDGE), (x0, FL - .1, CZ + HW - LEDGE), (x0, LY, CZ + HW - LEDGE), (x0, LY, CZ - HW + LEDGE)], (1, 0, 0), DCD)
    sheet('DrainBrick', 'drain', lambda z, y: V((xs, y, z)), (-1, 0, 0), (z0, z1, ARCH[2][1], -.9), dark, [([ARCH[2], ARCH[3], ARCH[4], ARCH[5], ARCH[6]], None)])
    for z, n in ((z0, 1), (z1, -1)): quad(B, [(x0, ARCH[2][1], z), (xs, ARCH[2][1], z), (xs, -.9, z), (x0, -.9, z)], (0, 0, n), mul(DB, .8))
    for a, b, c, d, n in ((x0, z0, xs, z0, (0, 0, 1)), (x0, z1, xs, z1, (0, 0, -1)), (x0, z0, x0, z1, (1, 0, 0)), (xs, z0, xs, z1, (-1, 0, 0))): quad(C, [(a, -.9, b), (c, -.9, d), (c, Y, d), (a, Y, b)], n, DC)
    S.tag = 'rung'; RU = (112, 84, 66)
    for i in range(9):
        y = FL + 1.3 + i * 1.15; x = x0 + .5
        S.box((x - .08, y, CZ - .85), (x + .08, y + .16, CZ + .85), RU)
        for s in (-1, 1): S.box((x0, y, CZ + s * .85 - .08), (x - .08, y + .16, CZ + s * .85 + .08), RU, '-x+x')
    mark('DrainFoot', (GRATE[0], FL, CZ), (1, 0, 0))
    # caged lamps under the crown
    for i, x in enumerate((-116., -88., -60.)):
        S.tag = 'lamp'; y = TOP - .02; S.lathe((x, y - .55, CZ), [(.62, 0), (.5, .3), (.2, .56)], 7, DARK); L.lathe((x, y - 1.35, CZ), [(0, 0), (.3, .12), (.42, .5), (.4, .8)], 7, (255, 232, 186))
        S.ring((x, y - 1.05, CZ), (0, 1, 0), .54, .05, 7, 3, DARK)
        for k in range(4): t = k * 1.571 + .4; d = V((math.cos(t), 0, math.sin(t))); S.cyl(V((x, y - .55, CZ)) + d * .58, V((x, y - 1.5, CZ)) + d * .3, .045, 3, DARK)
        mark('DrainLamp%d' % (i + 1), (x, y - 1.6, CZ))
    # small pipes that drip into it
    for x, s in ((-110., 1), (-84., -1), (-52., 1)):
        z = CZ + s * HW; S.tag = 'pipe'; C.lathe((x, -8.1, z), [(.75, -.05), (.75, .5), (.5, .5), (.5, .1)], 8, [DC, DC, DCD], axis=(0, 0, -s)); quad(C, [(x + math.cos(t * .785) * .5, -8.1 + math.sin(t * .785) * .5, z - s * .1) for t in range(8)], (0, 0, -s), (34, 34, 32))
    # solids
    solid('DrainFloor', (TUNNEL['x'][0], -12.4, CZ - 5.6), (OUTLET['x'][0] + 7, FL, CZ + 5.6), ground=True); w = HW + .13
    for s in (-1, 1): a, b = sorted((CZ + s * w, CZ + s * (w + 1.))); solid('DrainWall', (TUNNEL['x'][0], -12, a), (x1 - .2, -3.2, b), thing=True); a, b = sorted((CZ + s * HW, CZ + s * (HW - LEDGE))); solid('DrainLedge', (x0, FL, a), (x1, LY, b), thing=True)
    solid('DrainEnd', (x0 - 1.4, -12, CZ - 5.5), (x0 - .13, .3, CZ + 5.5), thing=True); solid('DrainTop', (xs, -2.95, CZ - 5.4), (x1, -2.2, CZ + 5.4), thing=True)
    for a, b in ((CZ - 5.4, z0), (z1, CZ + 5.4)): solid('DrainTop', (x0 - .5, -3.8, a), (xs, -1.6, b), thing=True)
    solid('DrainTop', (xs, -2.3, CZ - 5.4), (xs + 1, -1.6, CZ + 5.4), thing=True)
    # its concrete back, where the land outside lies low
    K = ME('DrainConcrete', 'back'); a, b = X1, x1 - .9; K.prism([(-4.2, CZ - 6.2), (-2.5, CZ - 5.), (-2.5, CZ + 5.), (-4.2, CZ + 6.2)], 0, a, b, DC, '', cuts=[-86, -72, -56], drop=(3,))


def outlet():
    ox0, ox1 = OUTLET['x']; z0, z1 = OUTLET['z']; C, S, B, Q = ME('DrainConcrete', 'raw'), ME('Steel', 'rail'), ME('DrainBrick', 'raw'), ME('Water', 'water'); r0 = ox0 + 8; ey = -1.5; ty = lambda x: 1.2 - 2.1 * (x - ox0) / (ox1 - ox0); fy = lambda x: FL if x < r0 else FL + (ey - FL) * (x - r0) / (ox1 - r0)
    mouth = [(CZ - HW, FL)] + ARCH + [(CZ + HW, FL)]; o = 1.12; ringo = [(CZ + (z - CZ) * 1.19, SPR + (y - SPR) * 1.24 if y > SPR else y) for z, y in mouth]
    wallc = lambda z, y: mix(mix(DCD, SLIME, .7), DC, min(1, max(0, (y - FL) / 5.)))
    sheet('DrainConcrete', 'raw', lambda z, y: V((ox0, y, z)), (1, 0, 0), (z0, z1, FL, 1.6), wallc, [(mouth, None)] + streaks(z0 + .6, z0 + 2.6, 1.2, 1, DC, DCD, (4, 6)) + streaks(z1 - 2.6, z1 - .8, 1.2, 1, DC, DCD, (4, 6)) + streaks(CZ - 2, CZ + 2, 1.2, 2, DC, DCD, (1.6, 2.6)), [(z0 + 1.2, -7), (z1 - 1.2, -7)])
    for (a, b), (c, d), (e, f), (g, h) in zip(mouth, mouth[1:], ringo[1:], ringo): quad(B, [(ox0 + .3, b, a), (ox0 + .3, d, c), (ox0 + .3, f, e), (ox0 + .3, h, g)], (1, 0, 0), mix(DB, DBD, .1 * R.random())); quad(B, [(ox0, h, g), (ox0, f, e), (ox0 + .3, f, e), (ox0 + .3, h, g)], V((0, (h + f) / 2 - SPR, (g + e) / 2 - CZ)), DBD); quad(B, [(ox0, b, a), (ox0, d, c), (ox0 + .3, d, c), (ox0 + .3, b, a)], V((0, SPR - (b + d) / 2, CZ - (a + c) / 2)), DBD)
    K = ME('DrainConcrete', 'cap'); K.box((ox0 - .9, 1.6, z0 - 1.2), (ox0 + .35, 2.1, z1 + 1.2), CAPC); quad(K, [(ox0 - .9, -4, z0 - 1), (ox0 - .9, -4, z1 + 1), (ox0 - .9, 1.6, z1 + 1), (ox0 - .9, 1.6, z0 - 1)], (-1, 0, 0), DC)
    st = [ox0, r0, r0 + 8.5, r0 + 17, ox1]
    for z, s in ((z0, 1), (z1, -1)):                                            # side walls: cast pieces, a top, their outer face
        for i, (a, b) in enumerate(zip(st, st[1:])):
            sheet('DrainConcrete', 'raw', lambda x, u, a=a, b=b: V((x, fy(x) - .1 + (ty(x) - fy(x) + .1) * u, z)), (0, 0, s), (a, b, 0, 1), lambda x, u: mix(mix(DCD, SLIME, .7), DC, min(1, u * (ty(x) - fy(x)) / 4.)), [(rect(b - .22, b, 0, 1), mul(DCD, .8))] if i < 3 else [], [((a + b) / 2, .4)])
            K.tag = 'cap'; e, f = z, z - s * .95; quad(K, [(a, ty(a), e), (b, ty(b), e), (b, ty(b), f), (a, ty(a), f)], UP, CAPC); quad(K, [(a, ty(a), f), (b, ty(b), f), (b, -4, f), (a, -4, f)], (0, 0, -s), DC)
        quad(K, [(ox1, ty(ox1), z), (ox1, ty(ox1), z - s * .95), (ox1, -4, z - s * .95), (ox1, -4, z)], (1, 0, 0), DC)
        solid('OutletWall', (ox0 - .8, -12, min(z - s * .13, z - s * .85)), (ox0 + 15, .2, max(z - s * .13, z - s * .85)), thing=True); solid('OutletWall', (ox0 + 15, -12, min(z - s * .13, z - s * .85)), (ox1, -.8, max(z - s * .13, z - s * .85)), thing=True)
        # hand rail on top, down to the end
        zz = z - s * .5; e = ox1 - 6; n = 4; S.tag = 'rail'
        for i in range(n + 1): x = ox0 + 1 + (e - ox0 - 1) * i / n; S.cyl((x, ty(x) - .05, zz), (x, ty(x) + 3.2, zz), .13, 4, TEALD, phase=.785)
        for h in (1.7, 3.2): S.cyl((ox0 + 1, ty(ox0 + 1) + h, zz), (e, ty(e) + h, zz), .11, 4, TEALD, '+', phase=.785)
        solid('OutletRail', (ox0, .2, zz - .1), (e, 4.2, zz + .1), glass=True)
    for h in (3.8, 5.3): S.cyl((ox0 - .3, h, z0 - .5), (ox0 - .3, h, z1 + .5), .11, 4, TEALD, '-+', phase=.785)
    for i in range(5): z = z0 - .5 + (z1 - z0 + 1) * i / 4; S.cyl((ox0 - .3, 2.1, z), (ox0 - .3, 5.3, z), .13, 4, TEALD, phase=.785)
    solid('OutletHead', (ox0 - .8, -2.9, z0 - 1), (ox0 - .13, 2, z1 + 1), thing=True); solid('OutletRail', (ox0 - .4, 2, z0 - .5), (ox0 - .2, 5.4, z1 + .5), glass=True)
    for a, b in ((z0, CZ - HW - .15), (CZ + HW + .15, z1)): solid('OutletHead', (ox0 - .8, -12, a), (ox0 - .13, -2.9, b), thing=True)
    # floor: a flat piece with the water that ends at an iron grid, then the ramp with grip grooves
    w0, w1 = CZ - HW + LEDGE, CZ + HW - LEDGE; gr = r0 - 2.6
    for a, b in ((z0, w0), (w1, z1)): quad(ME('DrainConcrete', 'floor'), [(ox0, FL, a), (r0, FL, a), (r0, FL, b), (ox0, FL, b)], UP, mix(DC, SLIME, .3))
    F = ME('DrainConcrete', 'floor'); quad(F, [(gr + 1.8, FL, w0), (r0, FL, w0), (r0, FL, w1), (gr + 1.8, FL, w1)], UP, DC); quad(F, [(ox0, FL - .45, w0), (gr + 1.8, FL - .45, w0), (gr + 1.8, FL - .45, w1), (ox0, FL - .45, w1)], UP, mix(DCD, SLIME, .5))
    for a, b, c, d, n in ((ox0, w0, gr + 1.8, w0, (0, 0, 1)), (ox0, w1, gr + 1.8, w1, (0, 0, -1)), (gr + 1.8, w0, gr + 1.8, w1, (-1, 0, 0))): quad(F, [(a, FL - .45, b), (c, FL - .45, d), (c, FL, d), (a, FL, b)], n, SLIME)
    quad(Q, [(ox0, FL - .1, w0), (gr, FL - .1, w0), (gr, FL - .1, w1), (ox0, FL - .1, w1)], UP, WATER); S.tag = 'grid'
    for i in range(6): x = gr + .15 + i * .3; S.box((x - .07, FL - .2, w0), (x + .07, FL + .02, w1), (92, 78, 68), '-y-z+z')
    n = 9
    for i in range(n):
        a, b = r0 + (ox1 - r0) * i / n, r0 + (ox1 - r0) * (i + 1) / n; g = b - .45; k = mix(mix(DC, SLIME, .35), CAPC, i / n)
        quad(F, [(a, fy(a), z0), (g, fy(g), z0), (g, fy(g), z1), (a, fy(a), z1)], UP, k); quad(F, [(g, fy(g), z0), (b, fy(b), z0), (b, fy(b), z1), (g, fy(g), z1)], UP, mul(k, .72))
    quad(F, [(ox1, ey, z0), (ox1, ey, z1), (ox1, -4, z1), (ox1, -4, z0)], (1, 0, 0), DC)
    solid('OutletRamp', (r0, FL, z0), (ox1, ey, z1), ramp=True, rise='+x'); solid('OutletFloor', (ox0 + 7, -12.4, z0), (r0, FL, z1), ground=True); solid('OutletFloor', (ox0, -12.4, z0), (ox0 + 7, FL, CZ - 5.6), ground=True); solid('OutletFloor', (ox0, -12.4, CZ + 5.6), (ox0 + 7, FL, z1), ground=True)
    mark('Outlet', (ox1, ey, CZ), (1, 0, 0))


def cable():
    x, y, z = CABLE['to']; M, S, C, L = ME('Wood', 'pole'), ME('Steel', 'pole'), ME('Concrete', 'pole'), ME('Wire', 'cable'); p = x - .75; f = V(CABLE['frm']); t = V((x, y, z))
    M.cyl((p - .5, -4, z), (p, y + 1.9, z), .75, 8, (128, 92, 64), '+', cuts=[.3, .6], r1=.56); M.box((p - .3, y + .3, z - 3.), (p + .3, y + .85, z + 3.), (142, 104, 72))
    for s in (-1, 1):
        S.cyl((p + .32, y - 1.4, z + s * .3), (p + .32, y + .3, z + s * 1.7), .09, 4, STEELD); S.lathe((p, y + .85, z + s * 2.5), [(.12, 0), (.36, .3), (.3, .6), (.2, .9), (0, .95)], 6, (222, 226, 222))
    S.box((p + .3, y - .3, z - .45), (x + .05, y + .3, z + .45), STEELD); C.lathe((p - .4, -4, z), [(1.7, 0), (1.6, 4.6), (1.2, 5.1), (0, 5.1)], 8, CAPC)
    for i in range(6): S.box((p - .95, 2.4 + i * 1.7, z + (.0 if i % 2 else -1.25)), (p - .75, 2.55 + i * 1.7, z + (1.25 if i % 2 else 0)), STEELD, '-y')
    L.cyl((p - .3, y + .6, z), (p - 8.5, -3.6, z), .07, 3, (96, 96, 98)); n = 8; sag = 1.5; pts = [f.lerp(t, i / n) - UP * sag * 4 * (i / n) * (1 - i / n) for i in range(n + 1)]
    for a, b in zip(pts, pts[1:]): L.cyl(a, b, .13, 3, (70, 70, 74))
    solid('CablePole', (p - 1., -4, z - .65), (p + .55, y + 1.8, z + .65), thing=True)


def build():
    import sys, os; sys.modules['__main__'].D = os.path.dirname(os.path.abspath(__file__))   # (run.py: `from base import *` turns its D into jail_kit)
    R.seed(27); [ME(n) for n in NAMES]; put()
    def towers():
        for i, (lx, lz, door) in enumerate(((1, -1, 0), (-1, -1, 90), (1, 1, -90))):          # the order of J.Lamps: back left, back right, front left
            x, z = (TOWERS[1], TOWERS[2], TOWERS[0])[i]; tower(x, z, lx, lz, i + 1, door % 360)
    n = 0
    for f in (longwall, towers, gatehouse, ground, loading, fence, drain, outlet, cable): f(); k = sum(len(m.T) for m in P.values()); print('STEP %-10s %5d' % (f.__name__, k - n)); n = k
    for i, z in enumerate((GATE['outer_z'], GATE['inner_z'])): mark('MainGate%d' % (i + 1), (sum(GATE['x']) / 2, 0, z), (0, 0, -1))
    mark('DrainLid', GRATE)


LIGHTS = [((-116, -5.4, 286), 500), ((-88, -5.4, 286), 500), ((-60, -5.4, 286), 500), ((-122, 11, 102), 900)]
VIEWS = [('front', (-190, 6, -44), (-205, 16, 100), 78, None, (), (1700, 760)), ('back', (-330, 60, 470), (-250, 8, 240), 58, None, (), (1600, 800)), ('side', (-560, 46, 150), (-400, 12, 215), 62, None, (), (1600, 760)), ('threequarter', (-30, 120, -30), (-235, 0, 215), 58, None, (), (1700, 1000)),
         ('gate', (-104, 6, 38), (-124, 13.5, 92), 66, None, (), (1400, 950)), ('gatefar', (-122, 6, -40), (-124, 14, 92), 34, None, (), (1300, 850)), ('drive', (-122, 6, 84), (-118, 7, 112), 74, None, (), (1300, 850)), ('gateback', (-140, 8, 160), (-122, 11, 112), 66, None, (), (1300, 850)),
         ('loading', (-112, 13, 122), (-160, 2, 196), 70, None, (), (1400, 850)), ('yardwall', (-330, 6, 250), (-428, 14, 300), 74, None, (), (1400, 850)), ('tower', (-392, 6, 282), (-418, 30, 312), 66, None, (), (1000, 1100)), ('towertop', (-392, 45, 280), (-419, 39, 311), 46, None, (), (1200, 950)),
         ('tunnel', (-120, -5.4, 287), (-60, -7.4, 286), 74, None, (), (1300, 850)), ('shaft', (-113, -7, 284.6), (-129, -5.4, 286), 74, None, (), (1100, 850)), ('outlet', (8, 6, 300), (-34, -5, 285), 62, None, (), (1400, 850)), ('outletin', (-9, 3, 286), (-40, -6, 286), 70, None, (), (1200, 850)),
         ('fence', (-206, 6, 200), (-186, 6, 226), 74, None, (), (1300, 850)), ('pole', (-512, 7, 134), (-452, 20, 158), 70, None, (), (1300, 900)), ('wallclose', (-300, 6, 74), (-316, 12, 100), 70, None, (), (1300, 850))]

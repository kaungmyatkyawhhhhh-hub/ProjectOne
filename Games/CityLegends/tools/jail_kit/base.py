"""Shared tools for the station kit: walls with holes (outside face, inside face, reveals) and the solid boxes that go with them.
J frame, studs: X along the road (+X = the viewer's left from the road), Y up (0 = forecourt), Z away from the road (front = -Z)."""
import os, sys, json, math, random
D = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [D, os.path.join(D, '..', 'crime_kit')]
from kitlib import *
import kitlib
R = random.Random(26)
P, COL, MARK = {}, [], {}
UP = V((0, 1, 0))

CREAM, BLUE, CONC, CONCD, CONCL = (238, 226, 200), (40, 96, 124), (186, 182, 172), (150, 146, 138), (210, 206, 196)
FRAME, SLAT, GLASS, STEEL, STEELD, DARK = (34, 78, 104), (92, 138, 156), (30, 44, 56), (142, 146, 148), (96, 100, 104), (44, 46, 50)
WOOD, WOODD, WOODL = (150, 100, 64), (112, 74, 46), (190, 142, 92)
PLAST, GREEN = (222, 214, 196), (120, 156, 136)
YELL, BLACK, WHITE, RED = (232, 178, 44), (40, 40, 42), (236, 236, 232), (190, 52, 42)


def ME(n, tag=None):
    m = P.get(n)
    if not m: m = P[n] = Mesh(n)
    if tag is not None: m.tag = tag
    return m


def solid(name, lo, hi, **f):
    lo, hi = [min(a, b) for a, b in zip(lo, hi)], [max(a, b) for a, b in zip(lo, hi)]
    COL.append(dict(n=name, lo=[round(x, 3) for x in lo], hi=[round(x, 3) for x in hi], **f))


def mark(name, p, look=None): MARK[name] = dict(p=list(p), look=look)


def quad(m, pts, n, col, cols=None):
    q = [V(p) for p in pts]
    if (q[1] - q[0]).cross(q[2] - q[0]).dot(V(n)) < 0: q = q[::-1]; cols = cols and cols[::-1]
    m.face(q, col, cols=cols)


def spread(a, b, d=8., ends=(.7, 2.4)):
    """Points from a to b: close together at both ends (the corner shadow), then wide."""
    L = b - a; e = [x for x in ends if x < L * .3]; i, j = a + (e[-1] if e else 0), b - (e[-1] if e else 0)
    n = max(1, round((j - i) / d)); mid = [i + (j - i) * k / n for k in range(n + 1)]
    return sorted(set([a] + [a + x for x in e] + mid + [b - x for x in e] + [b]))


def posts_grid(a, b, posts, step):
    out = {a, b}; c = a
    for p, q in sorted(posts) + [(b, b)]:
        if p - c > 1.: out |= set(spread(c + .08 if c > a else c, p - .08 if p < b else p, step, (1.6,)))
        c = max(c, q)
    return sorted(out)


def face(name, tag, ax, at, side, a, b, y0, y1, holes=(), bands=((999, CREAM),), step=8., lines=(), pts=(), posts=()):
    """One side of a wall. ax 0: runs along X at z=at; ax 2: along Z at x=at. side -1/+1 = where it looks. holes (a0, y0, a1, y1)."""
    m = ME(name)
    if ax == 0: o, u, f = ((b, y0, at), (-1, 0, 0), lambda s: b - s) if side < 0 else ((a, y0, at), (1, 0, 0), lambda s: s - a)
    else: o, u, f = ((at, y0, a), (0, 0, 1), lambda s: s - a) if side < 0 else ((at, y0, b), (0, 0, -1), lambda s: b - s)
    w, h = b - a, y1 - y0; L = []; Q = []
    # posts (from, to) stand in front of the wall: no shading point under one, or its dark runs over the whole panel
    gx = sorted(f(x) for x in posts_grid(a, b, posts, step)) if posts else spread(0, w, step)
    hs = [(min(f(p), f(r)), max(q - y0, 0), max(f(p), f(r)), min(s - y0, h)) for p, q, r, s in holes if s > y0 and q < y1]
    inh = lambda x, y, g=0: any(p - g < x < r + g and q - g < y < s + g for p, q, r, s in hs)
    for p, q, r, s in hs: L.append([(p, q), (r, q), (r, s), (p, s), (p, q)])
    for y, _ in bands:
        if y0 < y < y1: L.append([(0, y - y0), (w, y - y0)])
    for y in lines: L.append([(0, y - y0), (w, y - y0)])
    ys = spread(0, h, 7., (.6, 2.2))
    for y in ys:
        for x in gx:
            if not inh(x, y, .55): Q.append((x, y))
    for y in [b for b, _ in bands] + list(lines):                         # points on the painted lines too, or a corner's shadow runs along them
        if y0 < y < y1: Q += [(x, y - y0) for x in gx[1:-1] if not inh(x, y - y0, .3)]
    for p, q, r, s in hs:
        for g in (.45, 1.3, 2.8):
            nx = max(2, round((r - p) / 3)); ny = max(2, round((s - q) / 2.5))
            ring = [(p - g + (r - p + 2 * g) * i / nx, y) for i in range(nx + 1) for y in (q - g, s + g)] + [(x, q - g + (s - q + 2 * g) * i / ny) for i in range(1, ny) for x in (p - g, r + g)]
            Q += [(x, y) for x, y in ring if not any(min(f(p_), f(q_)) - .1 < x < max(f(p_), f(q_)) + .1 for p_, q_ in posts) and .2 < x < w - .2 and .2 < y < h - .2 and not inh(x, y, min(g, .45) - .02)]
    Q += [(f(x), y - y0) for x, y in pts]
    def col(x, y):
        if inh(x, y): return None
        for t, c in bands:
            if y + y0 < t: return c
    m.panel(o, u, (0, 1, 0), (w, h), col, L, Q, tag)


def flat(name, tag, x0, x1, z0, z1, y, side, col, holes=(), step=8., lines=(), pts=(), yfn=None):
    """A floor (side +1) or ceiling (-1). holes (x0, z0, x1, z1). col: a colour or f(x, z)."""
    m = ME(name); n0 = len(m.T); hs = holes; inh = lambda x, z, g=0: any(a - g < x < c + g and b - g < z < d + g for a, b, c, d in hs)
    c = col if callable(col) else (lambda x, z: col)
    q = (lambda x, z: (z - z0, x - x0)) if side > 0 else (lambda x, z: (x - x0, z - z0))
    L = [[q(a, b), q(c_, b), q(c_, d), q(a, d), q(a, b)] for a, b, c_, d in hs] + [[q(*p) for p in l] for l in lines]
    Q = [q(x, z) for x in spread(x0, x1, step) for z in spread(z0, z1, step) if not inh(x, z, .5)] + [q(*p) for p in pts]
    if side > 0: m.panel((x0, y, z0), (0, 0, 1), (1, 0, 0), (z1 - z0, x1 - x0), lambda s, t: None if inh(x0 + t, z0 + s) else c(x0 + t, z0 + s), L, Q, tag)
    else: m.panel((x0, y, z0), (1, 0, 0), (0, 0, 1), (x1 - x0, z1 - z0), lambda s, t: None if inh(x0 + s, z0 + t) else c(x0 + s, z0 + t), L, Q, tag)
    if yfn:
        for t in m.T[n0:]:
            for p in t[0]: p.y = y + yfn(p.x, p.z)


def reveal(name, ax, at0, at1, hole, col, sill=True, tag='rev'):
    a, y0, b, y1 = hole; m = ME(name, tag)
    pt = (lambda s, y, t: (s, y, t)) if ax == 0 else (lambda s, y, t: (t, y, s))
    d = V((1, 0, 0)) if ax == 0 else V((0, 0, 1))
    quad(m, [pt(a, y0, at0), pt(a, y0, at1), pt(a, y1, at1), pt(a, y1, at0)], d, col); quad(m, [pt(b, y0, at0), pt(b, y0, at1), pt(b, y1, at1), pt(b, y1, at0)], -d, col)
    quad(m, [pt(a, y1, at0), pt(a, y1, at1), pt(b, y1, at1), pt(b, y1, at0)], -UP, col)
    if sill: quad(m, [pt(a, y0, at0), pt(a, y0, at1), pt(b, y0, at1), pt(b, y0, at0)], UP, col)


def wallbox(name, ax, at, t, a, b, y0, y1, holes=(), inset=.13, **f):
    """The solid boxes inside a wall: they stop you, stop the camera and throw the shadow. Each stays inside the painted faces."""
    def put(p, q, r, s, k):
        i = inset; lo = [p, q, at + i]; hi = [r, s, at + t - i]
        if ax == 2: lo, hi = [lo[2], lo[1], lo[0]], [hi[2], hi[1], hi[0]]
        solid(name + k, lo, hi, **f)
    c = a + inset; y0i, y1i = y0, y1 - inset
    for i, (p, q, r, s) in enumerate(sorted(holes)):
        if p - inset - c > .05: put(c, y0i, p - inset, y1i, 'a%d' % i)
        if q > y0 + .3: put(p - inset, y0i, r + inset, q - inset, 'b%d' % i)
        if s < y1 - .3: put(p - inset, s + inset, r + inset, y1i, 't%d' % i)
        c = r + inset
    if b - inset - c > .05: put(c, y0i, b - inset, y1i, 'z')


def put_at(m, p, turn=0):
    """Next shapes are drawn at p, turned: 0 = looks to -Z, 90 = -X, 180 = +Z, -90 = +X."""
    m.M = Matrix.Translation(V(p)) @ Matrix.Rotation(math.radians(turn), 4, 'Y')


def home(*ms):
    for m in ms: m.M = Matrix.Identity(4)

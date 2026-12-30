"""hc30_kit.py: drawing tools for highcourt30.py (method of ch30_kit.py, City Hall). Building frame: u east, y up, v south, studs;
world() turns it 2.2167 degrees onto the OpenStreetMap outline o2409553. A picture's v 0 is its top."""
import math, random, numpy as np
from glb import Mesh
from hc30_maps import orn, pic
A0 = math.radians(2.21671); O = (36696.0, 45564.0); Y0 = 20.2
M = {}; rng = random.Random(30); TILE = dict(BRK=11.25, CRM=18.0, ROF=16.0, ORN=20.8)
W_ = (255, 255, 255)
SOOT, DOME, GREY, IRON, SHADE = (124, 114, 106), (190, 76, 74), (170, 166, 162), (70, 74, 72), (190, 184, 180)     # tints on the cream picture


def world(p):
    u, y, v = p; return (O[0] + u * math.cos(A0) - v * math.sin(A0), Y0 + y, O[1] + u * math.sin(A0) + v * math.cos(A0))


def auto(k, P, n):
    n = n / (np.linalg.norm(n) + 1e-9); T = TILE.get(k, 18.0); t = np.array([n[2], 0, -n[0]]); l = np.linalg.norm(t); t = t / l if l > .2 else np.array([1.0, 0, 0])
    b = np.cross(n, t); b = b / np.linalg.norm(b); b = b if b[1] >= 0 and l > .2 else (-b if l > .2 else np.array([0, 0, -1.0]))
    return [(float(p @ t) / T, float(-(p @ b)) / T) for p in P]


def tri(k, a, b, c, n, uv=None, col=W_):
    P = [np.array(p, float) for p in (a, b, c)]; n = np.array(n, float); uv = list(uv) if uv else auto(k, P, n); x = np.cross(P[1] - P[0], P[2] - P[0])
    if x @ x < 1e-9: return
    if x @ n < 0: P, uv = P[::-1], uv[::-1]
    M.setdefault(k, Mesh()).tri(*[world(p) for p in P], *[tuple(map(float, q)) for q in uv], col)


def quad(k, a, b, c, d, n, uv=None, col=W_):
    P = [np.array(p, float) for p in (a, b, c, d)]; uv = list(uv) if uv else auto(k, P, np.array(n, float))
    tri(k, P[0], P[1], P[2], n, uv[:3], col); tri(k, P[0], P[2], P[3], n, [uv[0], uv[2], uv[3]], col)


def prism(k, poly, y0, y1, col=W_, top=True, tk=None, tcol=None):
    """a flat outline (u, v) pulled up from y0 to y1; poly may shrink: give (poly0, poly1)"""
    a, b = poly if isinstance(poly, tuple) else (poly, poly); n = len(a); c = np.mean(a, 0)
    for i in range(n):
        j = (i + 1) % n; m = (np.add(a[i], a[j]) / 2 - c); quad(k, (a[i][0], y0, a[i][1]), (a[j][0], y0, a[j][1]), (b[j][0], y1, b[j][1]), (b[i][0], y1, b[i][1]), (m[0], .01, m[1]), None, col)
    if top: [tri(tk or k, (b[0][0], y1, b[0][1]), (b[i][0], y1, b[i][1]), (b[i + 1][0], y1, b[i + 1][1]), (0, 1, 0), None, tcol or col) for i in range(1, n - 1)]


def ngon(c, r, n, rot=0.0): return [(c[0] + r * math.cos(2 * math.pi * (i + rot) / n), c[1] + r * math.sin(2 * math.pi * (i + rot) / n)) for i in range(n)]


def lathe(k, c, prof, n, col=W_, rot=0.0, uvf=None):
    """prof = [(radius, y)...] from the foot up; col may be a list, one a step"""
    for q, ((r0, y0), (r1, y1)) in enumerate(zip(prof, prof[1:])):
        a, b, K = ngon(c, r0, n, rot), ngon(c, r1, n, rot), col[q] if isinstance(col, list) else col
        for i in range(n):
            j = (i + 1) % n; an = 2 * math.pi * (i + rot + .5) / n; nn = (math.cos(an) * (y1 - y0), r0 - r1, math.sin(an) * (y1 - y0)); uv = uvf(q, i) if uvf else None
            if abs(y1 - y0) < 1e-6: nn = (0, r0 - r1, 0)
            P = [(a[i][0], y0, a[i][1]), (a[j][0], y0, a[j][1]), (b[j][0], y1, b[j][1]), (b[i][0], y1, b[i][1])]
            quad(k if not uvf or uv is None else "ORN", *P, nn, uv, K)


class Edge:
    """a wall line p -> q in the plan; walk west side south, south side east, east side north, north side west: n points out"""
    def __init__(s, p, q):
        s.p, s.q = np.array(p, float), np.array(q, float); s.L = float(np.linalg.norm(s.q - s.p)); s.u = (s.q - s.p) / s.L
        s.n = np.array([-s.u[1], s.u[0]]); s.N = np.array([s.n[0], 0, s.n[1]]); s.U = np.array([s.u[0], 0, s.u[1]])

    def P(s, x, d, y): r = s.p + s.u * x + s.n * d; return np.array([r[0], y, r[1]])

    def face(s, k, a, b, d, y0, y1, uv=None, col=W_):
        if b - a > .02 and y1 - y0 > .02: quad(k, s.P(a, d, y0), s.P(b, d, y0), s.P(b, d, y1), s.P(a, d, y1), s.N, uv, col)

    def orn(s, name, a, b, d, y0, y1, col=W_): s.face("ORN", a, b, d, y0, y1, orn(name, a, b), col)

    def pic(s, name, a, b, d, y0, y1, lit=0.0):
        s.face("WIN", a, b, d, y0, y1, pic(name))
        if rng.random() < lit: s.face("LIT", a, b, d + .1, y0, y1, pic(name))

    def box(s, k, a, b, d0, d1, y0, y1, f="ftse", col=W_, uv=None, tcol=None):
        kk = "CRM" if k == "ORN" else k; tc = tcol or col
        if "f" in f: s.face(k, a, b, d1, y0, y1, uv, col)
        if "t" in f: quad(kk, s.P(a, d0, y1), s.P(b, d0, y1), s.P(b, d1, y1), s.P(a, d1, y1), (0, 1, 0), None, tc)
        if "b" in f: quad(kk, s.P(a, d0, y0), s.P(b, d0, y0), s.P(b, d1, y0), s.P(a, d1, y0), (0, -1, 0), None, col)
        if "s" in f: quad(kk, s.P(a, d0, y0), s.P(a, d1, y0), s.P(a, d1, y1), s.P(a, d0, y1), -s.U, None, col)
        if "e" in f: quad(kk, s.P(b, d0, y0), s.P(b, d1, y0), s.P(b, d1, y1), s.P(b, d0, y1), s.U, None, col)

    def wall(s, k, a, b, d, y0, y1, holes=(), back=.8, seg=8, uvf=None, rk=None, f="tbse", col=W_):
        """a wall with openings side by side. hole = (x0, x1, foot, spring or top, arched)"""
        T = lambda x, y: s.P(x, d, y)
        def q(*xy):
            if uvf: quad(k, *[T(*p) for p in xy], s.N, [uvf(*p) for p in xy], col)
            else: quad(k, *[T(*p) for p in xy], s.N, None, col)
        x = a; rk = rk or k
        for h0, h1, f0, t0, ar in sorted(holes):
            if h0 - x > .02: q((x, y0), (h0, y0), (h0, y1), (x, y1))
            if f0 - y0 > .02: q((h0, y0), (h1, y0), (h1, f0), (h0, f0))
            c, r = (h0 + h1) / 2, (h1 - h0) / 2; J = lambda x_, sg: quad(rk, s.P(x_, d, f0), s.P(x_, d, t0), s.P(x_, d - back, t0), s.P(x_, d - back, f0), s.U * sg, None, SHADE)
            if "s" in f: J(h0, 1); J(h1, -1)
            if "b" in f: quad("CRM", s.P(h0, d, f0), s.P(h1, d, f0), s.P(h1, d - back, f0), s.P(h0, d - back, f0), (0, 1, 0), None, SHADE)
            if ar:
                A = [(c - r * math.cos(math.pi * i / seg), t0 + r * math.sin(math.pi * i / seg)) for i in range(seg + 1)]
                for i, (p, p1) in enumerate(zip(A, A[1:])):
                    q(p, p1, (p1[0], y1), (p[0], y1)); m = math.pi * (i + .5) / seg; nn = s.U * math.cos(m) - np.array([0, math.sin(m), 0]); quad(rk, s.P(p[0], d, p[1]), s.P(p1[0], d, p1[1]), s.P(p1[0], d - back, p1[1]), s.P(p[0], d - back, p[1]), nn, None, SHADE)
            else:
                if y1 - t0 > .02: q((h0, t0), (h1, t0), (h1, y1), (h0, y1))
                if "t" in f: quad(rk, s.P(h0, d, t0), s.P(h1, d, t0), s.P(h1, d - back, t0), s.P(h0, d - back, t0), (0, -1, 0), None, SHADE)
            x = h1
        if b - x > .02: q((x, y0), (b, y0), (b, y1), (x, y1))

    def ring(s, k, c, y, r0, r1, d0, d1, seg=12, a0=0.0, a1=360.0, col=W_, f="oi"):
        """a raised round (or part of one): r0 inside, r1 outside, from depth d0 to d1"""
        n = seg; g = [math.radians(a0 + (a1 - a0) * i / n) for i in range(n + 1)]; Q = lambda r, d, t: s.P(c + r * math.cos(t), d, y + r * math.sin(t))
        for t, w in zip(g, g[1:]):
            m = (t + w) / 2; nn = s.U * math.cos(m) + np.array([0, math.sin(m), 0])
            quad(k, Q(r0, d1, t), Q(r1, d1, t), Q(r1, d1, w), Q(r0, d1, w), s.N, None, col)
            if "o" in f: quad(k, Q(r1, d0, t), Q(r1, d1, t), Q(r1, d1, w), Q(r1, d0, w), nn, None, col)
            if "i" in f and r0 > .1: quad(k, Q(r0, d0, t), Q(r0, d1, t), Q(r0, d1, w), Q(r0, d0, w), -nn, None, SHADE)

    def disc(s, k, c, y, r, d, seg=12, uvf=None):
        g = [2 * math.pi * i / seg for i in range(seg + 1)]
        for t, w in zip(g, g[1:]):
            q = [(0, 0), (math.cos(t), math.sin(t)), (math.cos(w), math.sin(w))]; tri(k, *[s.P(c + r * x, d, y + r * z) for x, z in q], s.N, [uvf(x, z) for x, z in q] if uvf else None)

    def poly(s, k, pts, d, col=W_):
        for i in range(1, len(pts) - 1): tri(k, *[s.P(x, d, y) for x, y in (pts[0], pts[i], pts[i + 1])], s.N, None, col)

    def slab(s, k, pts, d0, d1, col=W_, ecol=None, flat=False):
        """a convex flat shape (x, y) with thickness"""
        s.poly(k, pts, d1, col); c = np.mean(pts, 0)
        for p, q in zip(pts, pts[1:] + pts[:1]):
            if flat and abs(p[1] - q[1]) < .01: continue
            m = np.array([q[1] - p[1], p[0] - q[0]]); m = m if m @ (np.add(p, q) / 2 - c) > 0 else -m; quad(k, s.P(p[0], d0, p[1]), s.P(p[0], d1, p[1]), s.P(q[0], d1, q[1]), s.P(q[0], d0, q[1]), s.U * m[0] + np.array([0, m[1], 0]), None, ecol or col)

    def col(s, x, d, y0, y1, r=.62, cap=1.9, k="BRK", n=3):
        """a half round column with a leafy capital"""
        g = [math.pi * i / n for i in range(n + 1)]; yc = y1 - cap
        for t, w in zip(g, g[1:]):
            m = (t + w) / 2; quad(k, s.P(x + r * math.cos(t), d + r * math.sin(t), y0), s.P(x + r * math.cos(w), d + r * math.sin(w), y0), s.P(x + r * math.cos(w), d + r * math.sin(w), yc), s.P(x + r * math.cos(t), d + r * math.sin(t), yc), s.U * math.cos(m) + s.N * math.sin(m))
        s.capital(x, d, yc, y1, r + .1, r + .3)

    def capital(s, x, d, y0, y1, r0, r1, depth=None):
        e0, e1 = (depth or r0) + .1, (depth or r0) + .45; T = [orn("cap", 0, 2.0)[i] for i in range(4)]; B = [(x - r0, 0), (x - r0, e0), (x + r0, e0), (x + r0, 0)]; C = [(x - r1, 0), (x - r1, e1), (x + r1, e1), (x + r1, 0)]
        for i, nn in ((0, -s.U), (1, s.N), (2, s.U)): quad("ORN", s.P(B[i][0], d + B[i][1], y0), s.P(B[i + 1][0], d + B[i + 1][1], y0), s.P(C[i + 1][0], d + C[i + 1][1], y1), s.P(C[i][0], d + C[i][1], y1), nn, T)

"""ch30_kit.py: drawing tools for cityhall30.py. Building frame (u east, y up, v south, studs), origin = middle of the front wall at
ground level; world() turns it onto the OSM outline o5677100. A picture's v 0 is its top."""
import math, random
import numpy as np
from glb import Mesh
from ch30_maps import orn, pan, win
A0 = math.atan2(10.3, 356.2); O = (36306.1, 45037.8); Y0 = 18.5
M = {}; rng = random.Random(30)
TILE = dict(WAL=26.0, CRS=9.0, ROF=12.0, BRZ=5.0)


def world(p):
    u, y, v = p; return (O[0] + u * math.cos(A0) - v * math.sin(A0), Y0 + y, O[1] + u * math.sin(A0) + v * math.cos(A0))


def auto(k, P, n):
    """tiles laid along the wall and down it, in studs"""
    n = n / (np.linalg.norm(n) + 1e-9); T = TILE.get(k, 20.0)
    t = np.array([n[2], 0, -n[0]]); l = np.linalg.norm(t); t = t / l if l > .2 else np.array([1.0, 0, 0])
    b = np.cross(n, t); b = b / np.linalg.norm(b); b = b if b[1] >= 0 and l > .2 else (-b if l > .2 else np.array([0, 0, -1.0]))
    return [(float(p @ t) / T, float(-(p @ b)) / T) for p in P]


def quad(k, a, b, c, d, n, uv=None, sh=1.0):
    """a b c d round the face, n = the side that shows, sh = shade 0..1 (one, or one a corner)"""
    P = [np.array(p, float) for p in (a, b, c, d)]; n = np.array(n, float)
    uv = list(uv) if uv else auto(k, P, n); S = list(sh) if hasattr(sh, "__len__") else [sh] * 4
    if np.dot(np.cross(P[1] - P[0], P[2] - P[0]) + np.cross(P[2] - P[0], P[3] - P[0]), n) < 0: P, uv, S = P[::-1], uv[::-1], S[::-1]
    tri(k, P[0], P[1], P[2], n, uv[:3], S[:3]); tri(k, P[0], P[2], P[3], n, [uv[0], uv[2], uv[3]], [S[0], S[2], S[3]])


def tri(k, a, b, c, n, uv=None, sh=1.0):
    P = [np.array(p, float) for p in (a, b, c)]; n = np.array(n, float)
    uv = list(uv) if uv else auto(k, P, n); S = list(sh) if hasattr(sh, "__len__") else [sh] * 3
    x = np.cross(P[1] - P[0], P[2] - P[0])
    if x @ x < 1e-10: return
    if x @ n < 0: P, uv, S = P[::-1], uv[::-1], S[::-1]
    m = M.setdefault(k, Mesh()); i = len(m.C)
    m.tri(*[world(p) for p in P], *[tuple(map(float, q)) for q in uv], (255, 255, 255))
    for j, s in enumerate(S[:len(m.C) - i]): m.C[i + j] = (int(255 * s),) * 3


class Edge:
    """a wall line p -> q in the plan (u, v). Walk west side south, front east, east side north: n points out of the building"""
    def __init__(s, p, q):
        s.p, s.q = np.array(p, float), np.array(q, float); s.L = float(np.linalg.norm(s.q - s.p)); s.u = (s.q - s.p) / s.L
        s.n = np.array([-s.u[1], s.u[0]]); s.N = np.array([s.n[0], 0, s.n[1]]); s.U = np.array([s.u[0], 0, s.u[1]])

    def P(s, x, d, y): r = s.p + s.u * x + s.n * d; return np.array([r[0], y, r[1]])

    def face(s, k, a, b, d, y0, y1, uv=None, sh=1.0):
        if b - a > .02 and y1 - y0 > .02: quad(k, s.P(a, d, y0), s.P(b, d, y0), s.P(b, d, y1), s.P(a, d, y1), s.N, uv, sh)

    def box(s, k, a, b, d0, d1, y0, y1, f="ftbse", uv=None, sh=1.0):
        if "f" in f: s.face(k, a, b, d1, y0, y1, uv, sh)
        kk = "WAL" if k in ("ORN", "PAN") else k
        if "t" in f: quad(kk, s.P(a, d0, y1), s.P(b, d0, y1), s.P(b, d1, y1), s.P(a, d1, y1), (0, 1, 0))
        if "b" in f: quad(kk, s.P(a, d0, y0), s.P(b, d0, y0), s.P(b, d1, y0), s.P(a, d1, y0), (0, -1, 0), None, .8)
        if "s" in f: quad(kk, s.P(a, d0, y0), s.P(a, d1, y0), s.P(a, d1, y1), s.P(a, d0, y1), -s.U)
        if "e" in f: quad(kk, s.P(b, d0, y0), s.P(b, d1, y0), s.P(b, d1, y1), s.P(b, d0, y1), s.U)

    def column(s, k, a, b, d, y0, y1, holes, sh=1.0):
        """a wall strip a..b with openings one over the other: holes = [(x0, x1, y0, y1), ...] from the ground up"""
        y = y0
        for h in holes:
            s.face(k, a, b, d, y, h[2], None, sh); s.face(k, a, h[0], d, h[2], h[3], None, sh); s.face(k, h[1], b, d, h[2], h[3], None, sh); y = h[3]
        s.face(k, a, b, d, y, y1, None, sh)

    def reveal(s, h, d0, d1, f="tbse", k="WAL", sh=.8):
        """the inside faces of an opening from the wall (d0) back to d1"""
        a, b, y0, y1 = h; g = [sh, sh, sh * .72, sh * .72]
        if "t" in f: quad(k, s.P(a, d0, y1), s.P(b, d0, y1), s.P(b, d1, y1), s.P(a, d1, y1), (0, -1, 0), None, [sh * .8, sh * .8, sh * .55, sh * .55])
        if "b" in f: quad(k, s.P(a, d0, y0), s.P(b, d0, y0), s.P(b, d1, y0), s.P(a, d1, y0), (0, 1, 0), None, g)
        if "s" in f: quad(k, s.P(a, d0, y0), s.P(a, d0, y1), s.P(a, d1, y1), s.P(a, d1, y0), s.U, None, g)
        if "e" in f: quad(k, s.P(b, d0, y0), s.P(b, d0, y1), s.P(b, d1, y1), s.P(b, d1, y0), -s.U, None, g)


def room(e, name, a, b, d, y0, y1, lit=.15):
    """a picture behind an opening; some of them are the night-lit twin (mesh LIT)"""
    e.face("WIN", a, b, d, y0, y1, win(name))
    if rng.random() < lit: e.face("LIT", a, b, d + .1, y0, y1, win(name))          # shown at night only (tag FacadeNight)


def mitre(path, d, closed=False):
    p = [np.array(q, float) for q in path]; out = []; n = len(p)
    for i in range(n):
        E = []
        if closed or i > 0: E.append(p[i] - p[i - 1])
        if closed or i < n - 1: E.append(p[(i + 1) % n] - p[i])
        N = [np.array([-q[1], q[0]]) / np.linalg.norm(q) for q in E]
        m = N[0] if len(N) == 1 else (N[0] + N[1]) / (1 + N[0] @ N[1]); out.append(p[i] + m * d)
    return out


def sweep(path, prof, closed=False, caps=(True, True), sh=1.0):
    """run a profile along the plan path. prof = [(d, y), (key, row) , (d, y), ...]: what covers each step sits between its two points"""
    pts, kind = prof[0::2], prof[1::2]; L = [mitre(path, d, closed) for d, _ in pts]; n = len(path)
    s = [0.0]
    for i in range(1, n + 1): s.append(s[-1] + float(np.linalg.norm(np.subtract(path[i % n], path[i - 1]))))
    for i in range(n if closed else n - 1):
        j = (i + 1) % n; e = Edge(path[i], path[j])
        for q, (k, row) in enumerate(kind):
            (d0, y0), (d1, y1) = pts[q], pts[q + 1]; a, b, c, d = L[q][i], L[q][j], L[q + 1][j], L[q + 1][i]
            nn = e.N * (y1 - y0) + np.array([0, -(d1 - d0), 0])                     # outside of a profile that is walked upwards
            quad(k, (a[0], y0, a[1]), (b[0], y0, b[1]), (c[0], y1, c[1]), (d[0], y1, d[1]), nn, orn(row, s[i], s[i + 1]) if row else None, sh * (.72 if d1 - d0 > .3 and abs(y1 - y0) < 1.2 else 1))
    if not closed:
        for on, i, j in ((caps[0], 0, 1), (caps[1], n - 1, n - 2)):
            if not on: continue
            t = np.subtract(path[i], path[j]); c = [(L[q][i][0], pts[q][1], L[q][i][1]) for q in range(len(pts))]
            m = np.mean(c, axis=0)
            for q in range(len(c)): tri("WAL", m, c[q], c[(q + 1) % len(c)], (t[0], 0, t[1]))


def flames(a, b, h, step, out, rise=0.0, k="CRS", y_of=None, hx=None):
    """a row of flame leaves from a to b (3d points): each has a ridge, so it catches light; higher towards the ends when rise > 0"""
    a, b = np.array(a, float), np.array(b, float); L = np.linalg.norm(b - a); n = max(2, int(round(L / step))); t = (b - a) / L; o = np.array(out, float); up = np.array([0, 1.0, 0])
    if rise > .8:                                  # the board under a sweep
        g = lambda f: rise * abs(2 * f - 1) ** 2.4
        for i in range(8):
            p, q = i / 8, (i + 1) / 8
            if max(g(p), g(q)) > .15: [quad(k, *[z + o * s * .09 for z in (a + (b - a) * p - up * .2, a + (b - a) * q - up * .2, a + (b - a) * q + up * g(q), a + (b - a) * p + up * g(p))], o * s) for s in (1, -1)]
    for i in range(n):
        f = (i + .5) / n; lift = rise * abs(2 * f - 1) ** 2.4; hh = h * (1 + .35 * abs(2 * f - 1) ** 2 + .12 * ((i * 7) % 3 - 1)); w = L / n * .6
        c = a + t * L * f + up * lift; tip = c + up * hh + t * (w * .35 * (1 if f > .5 else -1)); l, r = c - t * w - up * .25, c + t * w - up * .25; mid = c - up * .25
        for s in (1, -1):
            q = mid + o * .34 * s
            if h > 1.7:                            # the big leaves are full in the waist
                L_, R_, Q_ = l - t * w * .12 + up * hh * .42, r + t * w * .12 + up * hh * .42, q + up * hh * .42 + o * .1 * s
                quad(k, l, q, Q_, L_, o * s - t * .5); quad(k, r, q, Q_, R_, o * s + t * .5); tri(k, L_, Q_, tip, o * s - t); tri(k, R_, Q_, tip, o * s + t); continue
            tri(k, l, q, tip, o * s - t); tri(k, r, q, tip, o * s + t)

"""ss31_yard.py (31 Dec 2026): what the three new gates of Shwedagon share: steps, pointed arches, fences along the pavement, floors that meet the pavement, naga rails.
Floors and fences read build/swarm31/shwedagon/work/edge.json: where the game's pavement begins and how high it is. Called by ss31_east / north / west.py"""
import json, math, os
import numpy as np
from holy_kit30 import *  # noqa: F403
from sg30_yard import stand  # noqa: F401
from ss31_geo import SIDE
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
EDGE = json.load(open(ROOT + "/build/swarm31/shwedagon/work/edge.json"))


def edge(side_, e):
    """(d, y in metres) of the first pavement or road at e"""
    r = EDGE[side_]; x = [q[0] for q in r]; return float(np.interp(e, x, [q[1] for q in r])), (float(np.interp(e, x, [q[3] for q in r])) - SIDE[side_]["y"]) / 3


def steps(k, f, w0, w1, d0, d1, y1, n, sides=True):
    """n steps from the floor (y 0, d0) down to y1 at d1; half width w0 at the top, w1 at the foot"""
    h, t = -y1 / n, (d1 - d0) / n
    for i in range(n):
        y, d, w = -h * (i + 1), d0 + t * i, w0 + (w1 - w0) * i / max(1, n - 1); front(k, f, -w, w, d, y, y + h, row("stone", 2 * w, .5))
        if i < n - 1: v = w0 + (w1 - w0) * (i + 1) / (n - 1); k.face(f, [(-w, d, y), (w, d, y), (v, d + t, y), (-v, d + t, y)], (0, 0, 1), row("stone", 2 * w, .5))


def prism(k, f, A, B, d0, d1, uvn, tops=True):
    """a sloping cheek: a wall between d0 and d1, from e = A to B, top height given at both ends: A = (e0, e1), B = (y bottom, y top at d0, y top at d1)"""
    (e0, e1), (b, t0, t1) = A, B
    for e, r in ((e0, False), (e1, True)): k.face(f, [(e, d1, b), (e, d0, b), (e, d0, t0), (e, d1, t1)], (1 if r else -1, 0, 0), row(uvn, abs(d1 - d0), 2.5))
    front(k, f, e0, e1, d1, b, t1, row(uvn, e1 - e0, 2.5)); front(k, f, e0, e1, d0, b, t0, row(uvn, e1 - e0, 2.5), True)
    if tops: k.face(f, [(e0, d1, t1), (e1, d1, t1), (e1, d0, t0), (e0, d0, t0)], (0, .3, 1), row(uvn, e1 - e0, 1))


def arch(hw, spring, apex, n=5):
    """points of a pointed arch, left foot of the curve to right"""
    P = []
    for i in range(n + 1): a = i / n; x = -hw * math.cos(a * math.pi / 2) ** .9; P.append((x, spring + (apex - spring) * math.sin(a * math.pi / 2) ** 1.15 * (1 - .12 * math.sin(a * math.pi))))
    return P + [(-x, y) for x, y in P[-2::-1]]


def archwall(k, f, e0, e1, d, y0, top, c, hw, spring, apex, name="white", H=6.0, deep=.7, n=5):
    """a wall with a pointed opening in its middle c; top = height, or a function of e"""
    T = top if callable(top) else (lambda e: top); A = [(c + x, y) for x, y in arch(hw, spring, apex, n)]; r = ROWS[name]; uv = lambda e, y: (e / (H * N / r[1]), (r[0] + r[1] - 2 - (r[1] - 4) * min(1, max(0, (y - y0) / max(H, T(c) - y0)))) / N)
    P = lambda Q: k.face(f, [(e, d, y) for e, y in Q], (0, 1, 0), [uv(*q) for q in Q])
    P([(e0, y0), (c - hw, y0), (c - hw, T(c - hw)), (e0, T(e0))]); P([(c + hw, y0), (e1, y0), (e1, T(e1)), (c + hw, T(c + hw))])
    for a, b in zip(A, A[1:]): P([a, b, (b[0], T(b[0])), (a[0], T(a[0]))])
    if deep:
        for a, b in zip([(c - hw, y0)] + A, A + [(c + hw, y0)]): m = np.array([c, (spring + apex) / 2 - .5]) - (np.array(a) + b) / 2; k.face(f, [(a[0], d, a[1]), (b[0], d, b[1]), (b[0], d - deep, b[1]), (a[0], d - deep, a[1])], (m[0], 0, m[1]), row(name, math.dist(a, b), deep * 4))
    return A


def trim(k, f, A, d, w, name="band"):
    """a carved gold band that follows the points A (a line of (e, y)), w wide outwards"""
    A = [np.array(a, float) for a in A]; c = np.mean(A, 0); L = 0; O = []
    for i, a in enumerate(A): t = A[min(i + 1, len(A) - 1)] - A[max(i - 1, 0)]; t /= np.linalg.norm(t); O.append(a + np.array([-t[1], t[0]]) * w * (1 if np.array([-t[1], t[0]]) @ (a - c) > 0 else -1))
    for i in range(len(A) - 1):
        q = math.dist(A[i], A[i + 1]); u = row(name, q, w, u0=L); L = u[1][0]; k.face(f, [(*[A[i][0], d], A[i][1]), (A[i + 1][0], d, A[i + 1][1]), (O[i + 1][0], d, O[i + 1][1]), (O[i][0], d, O[i][1])], (0, 1, 0), u)


def line(f, a, b):
    """frame that runs from a to b (e, d), its e = metres along the line, its front away from the pagoda"""
    g = Frame((0, 0, 0)); g.o = f.P(a[0], a[1], 0); v = f.P(b[0], b[1], 0) - g.o; n = np.linalg.norm(v); g.E = v / n; g.D = np.array([-g.E[2], 0, g.E[0]]); g.D = g.D if g.D @ f.D > 0 else -g.D; return g, n / 3


def fence(k, f, pts, wall=.7, high=1.7, down=1.4, posts=True, bud="plain"):
    """low wall with an iron fence through pts [(e, d, floor height)], white posts with golden buds"""
    for (a, b) in zip(pts, pts[1:]):
        g, q = line(f, a[:2], b[:2]); y0, y1 = a[2], b[2]
        for d, back in ((0, False), (-.3, True)): k.face(g, [(0, d, y0 - down), (q, d, y1 - down), (q, d, y1 + wall), (0, d, y0 + wall)], (0, -1 if back else 1, 0), row("white", q, 1.5))
        k.face(g, [(0, 0, y0 + wall), (q, 0, y1 + wall), (q, -.3, y1 + wall), (0, -.3, y0 + wall)], (0, 0, 1), row("white", q, 1.0)); k.face(g, [(0, -.15, y0 + wall - .02), (q, -.15, y1 + wall - .02), (q, -.15, y1 + wall + high), (0, -.15, y0 + wall + high)], (0, 1, 0), cut("fence", q / 6.2), True)
    if posts:
        for e, d, y in pts: box(k, f, e - .24, e + .24, d - .24, d + .24, y - down, y + wall + high + .25, "white", "flrkt", 2.5); lathe(k, f, e, d, [(.2, y + wall + high + .24), (.3, y + wall + high + .45), (0, y + wall + high + .95)], 4, bud, .785)


def pave(k, f, side_, e0, e1, inner, name="stone", dy=.0, gap=.0):
    """floor from the line inner(e) -> (d, y) to the first pavement; its outer rim has the pavement's height"""
    ee = [e0] + [e for e in range(math.ceil(e0 + .01), math.floor(e1 - .01) + 1)] + [e1]
    for a, b in zip(ee, ee[1:]):
        (da, ya), (db, yb) = edge(side_, a), edge(side_, b); (ia, ha), (ib, hb) = inner(a), inner(b)
        if da - ia < .05 and db - ib < .05: continue
        k.face(f, [(a, da + gap, ya + dy), (b, db + gap, yb + dy), (b, ib, hb), (a, ia, ha)], (0, 0, 1), [(q / 16, (ROWS[name][0] + 2 + 60 * z) / N) for q, z in ((da, 1), (db, 0), (ib, 0), (ia, 1))])


def tube(k, f, P, R, name, n=6):
    """a body along the points P with radii R"""
    P = [np.array(p, float) for p in P]; Q = []
    for i, p in enumerate(P):
        t = P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]; t /= np.linalg.norm(t); a = np.cross(t, [0, 0, 1.0]); a /= np.linalg.norm(a); b = np.cross(t, a); Q.append([p + (a * math.cos(2 * math.pi * j / n) + b * math.sin(2 * math.pi * j / n)) * max(R[i], .01) for j in range(n)])
    for i in range(len(P) - 1):
        for j in range(n): h = (j + 1) % n; m = (Q[i][j] + Q[i][h] + Q[i + 1][j] + Q[i + 1][h]) / 4 - (P[i] + P[i + 1]) / 2; k.face(f, [Q[i][j], Q[i][h], Q[i + 1][h], Q[i + 1][j]], m, sw(name) if name in SW else row(name, .5))

"""bg30_kit.py: the drawing tools of the High Court (hc30_kit.py) set up for Bogyoke Aung San Market (bogyoke30.py).
Frame: u east from the tower axis, y up from the floor, v south; the front wall stands on v = 0. Floor = y 0: Bogyoke30.luau adds the measured ground."""
import math, numpy as np
import hc30_kit as K
from bg30_maps import pic
K.A0 = math.radians(2.334); K.O = (34982.5, 43388.4); K.Y0 = 0.0; K.pic = pic; K.orn = lambda *a: None
K.TILE.clear(); K.TILE.update(WAL=24.0, ROF=16.0)
from hc30_kit import M, Edge, quad, tri, prism, ngon, lathe, world, Mesh, W_
import hc30_sweep; from hc30_sweep import sweep
RED, SOOT, SHADE, GREY, FLOOR, BLUE, GOLD, DARK = (152, 62, 56), (196, 188, 180), (206, 200, 194), (176, 174, 170), (150, 146, 140), (104, 142, 166), (206, 160, 62), (58, 52, 50)   # tints on the white plaster picture
F = Edge((0, 0), (100, 0))                                   # the front: x = u


def art(e, name, a, b, d, y0, y1, lit=0.0, col=W_, k="ART"):
    e.face(k, a, b, d, y0, y1, pic(name), col)
    if lit and K.rng.random() < lit: e.face("LIT", a, b, d + .08, y0, y1, pic(name))


def smooth(k, c, prof, n, col=W_):
    """a round shape with soft shading (the dome)"""
    P = [np.array(p, float) for p in prof]; N = []
    for i in range(len(P)): t = P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]; q = np.array([t[1], -t[0]]); N.append(q / np.linalg.norm(q))
    N[-1] = np.array([0, 1.0]); ca, sa = math.cos(K.A0), math.sin(K.A0)
    pt = lambda i, a: world((c[0] + P[i][0] * math.cos(a), P[i][1], c[1] + P[i][0] * math.sin(a)))
    nr = lambda i, a: (N[i][0] * (math.cos(a) * ca - math.sin(a) * sa), N[i][1], N[i][0] * (math.cos(a) * sa + math.sin(a) * ca))
    T = K.TILE[k]
    for i in range(len(P) - 1):
        for j in range(n):
            a, b = 2 * math.pi * j / n, 2 * math.pi * (j + 1) / n; uv = lambda i_, a_: (a_ * 18 / T, -P[i_][1] / T)
            for t in (((i, a), (i + 1, a), (i + 1, b)), ((i, a), (i + 1, b), (i, b))):
                q = [np.array(pt(*x)) for x in t]; x = np.cross(q[1] - q[0], q[2] - q[0]); w = [np.array(nr(*z)) for z in t]
                if x @ x < 1e-9: continue
                if x @ sum(w) < 0: t = t[::-1]
                M.setdefault(k, Mesh()).tri(*[pt(*z) for z in t], *[uv(*z) for z in t], col, [nr(*z) for z in t])


def earch(e, a, b, d, y0, y1, c, rx, foot, sp, ry, back, seg=10, col=W_):
    """a wall with one tall oval arch in it, its sides going `back` deep"""
    e.face("WAL", a, c - rx, d, y0, y1, None, col); e.face("WAL", c + rx, b, d, y0, y1, None, col); e.face("WAL", c - rx, c + rx, d, y0, foot, None, col)
    A = arc(c, sp, rx, ry, seg); [quad("WAL", e.P(p[0], d, p[1]), e.P(q[0], d, q[1]), e.P(q[0], d, y1), e.P(p[0], d, y1), e.N, None, col) for p, q in zip(A, A[1:])]
    A = [(c - rx, foot)] + A + [(c + rx, foot)]; m = np.array([c, sp])
    for p, q in zip(A, A[1:]): o = m - (np.add(p, q) / 2); quad("WAL", e.P(p[0], d, p[1]), e.P(q[0], d, q[1]), e.P(q[0], d - back, q[1]), e.P(p[0], d - back, p[1]), e.U * o[0] + np.array([0, min(o[1], 0), 0]), None, SHADE)


def arc(c, sp, rx, ry, seg): return [(c - rx * math.cos(math.pi * i / seg), sp + ry * math.sin(math.pi * i / seg)) for i in range(seg + 1)]


def hoop(e, c, sp, r0, r1, d0, d1, seg=10, col=RED):
    """a raised oval arch band: r0 = (x, y) inside, r1 outside"""
    A, B = arc(c, sp, *r0, seg), arc(c, sp, *r1, seg)
    for i in range(seg):
        m = np.array([np.mean([B[i][0], B[i + 1][0]]) - c, np.mean([B[i][1], B[i + 1][1]]) - sp]); n = e.U * m[0] + np.array([0, m[1], 0])
        quad("WAL", e.P(A[i][0], d1, A[i][1]), e.P(B[i][0], d1, B[i][1]), e.P(B[i + 1][0], d1, B[i + 1][1]), e.P(A[i + 1][0], d1, A[i + 1][1]), e.N, None, col)
        for R, s in ((B, 1), (A, -1)): quad("WAL", e.P(R[i][0], d0, R[i][1]), e.P(R[i][0], d1, R[i][1]), e.P(R[i + 1][0], d1, R[i + 1][1]), e.P(R[i + 1][0], d0, R[i + 1][1]), n * s, None, col)


def fan(e, name, c, sp, rx, ry, d, seg=10, col=W_, k="ART"):
    """the filling of an arch; name = picture stretched over it, or None for plaster"""
    A = arc(c, sp, rx, ry, seg); q = pic(name) if name else None; uv = lambda x, y: (q[0][0] + (q[1][0] - q[0][0]) * ((x - c) / rx * .5 + .5), q[0][1] + (q[2][1] - q[0][1]) * (y - sp) / ry)
    for p, r in zip(A[0:], A[1:]): t = ((c, sp), p, r); tri(k if name else "WAL", *[e.P(x, d, y) for x, y in t], e.N, [uv(*z) for z in t] if name else None, col)

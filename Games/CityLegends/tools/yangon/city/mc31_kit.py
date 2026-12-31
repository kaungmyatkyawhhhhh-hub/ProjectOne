"""mc31_kit.py: drawing tools for myanmar_centre31.py. World studs, 3 a metre, +x east, +z south. M[key] = one mesh.
A ring is a list of (x, z); every ring is turned so that outward() points out."""
import math
import numpy as np
from shapely.geometry import Polygon
from shapely.geometry.polygon import orient
import shapely
from glb import Mesh
M = {}
WH = (255, 255, 255)
# rows of clad.png (v0 = top) : grey granite, cream sheet, white metal, black granite, plaster
ROW = dict(gra=(2, 254), cre=(258, 510), whi=(514, 766), blk=(770, 894), pla=(898, 1022))
UW = dict(gra=48., cre=64., whi=64., blk=40., pla=64.)                 # studs a picture is wide


def mesh(k): return M.setdefault(k, Mesh())
def g(s): s = int(round(255 * s)); return (s, s, s)


def quad(k, a, b, c, d, n, uv, col=WH):
    """a b c d round the face, n = the side that shows; col = one colour or four"""
    a, b, c, d = [tuple(map(float, p)) for p in (a, b, c, d)]; cc = list(col) if isinstance(col[0], (tuple, list)) else [col] * 4; uv = list(uv)
    x = np.cross(np.subtract(b, a), np.subtract(d, a)) + np.cross(np.subtract(c, b), np.subtract(d, b))
    P = [a, b, c, d]
    if np.dot(x, n) < 0: P, uv, cc = P[::-1], uv[::-1], cc[::-1]
    m = mesh(k)
    for i, j, l in ((0, 1, 2), (0, 2, 3)):
        t = len(m.T); m.tri(P[i], P[j], P[l], uv[i], uv[j], uv[l], WH)
        if len(m.T) > t: m.C[-3:] = [cc[i], cc[j], cc[l]]


def tri(k, a, b, c, n, uv=((0, 0), (1, 0), (0, 1)), col=WH):
    P = [tuple(map(float, p)) for p in (a, b, c)]; uv = list(uv)
    if np.dot(np.cross(np.subtract(P[1], P[0]), np.subtract(P[2], P[0])), n) < 0: P, uv = P[::-1], uv[::-1]
    mesh(k).tri(*P, *uv, col)


def ring(p):
    """clockwise on the map (x right, z down) so that the outside is on the left of p -> q: see out()"""
    q = [tuple(map(float, c)) for c in p]; P = orient(Polygon(q), 1.0); return [tuple(c) for c in P.exterior.coords[:-1]]


def out(p, q):
    d = np.subtract(q, p); L = np.hypot(*d); return np.array((d[1], -d[0])) / L         # outward for ring()'s turn


def off(p, d, join=2):
    P = Polygon(p).buffer(d, join_style=join, mitre_limit=4); P = P if P.geom_type == "Polygon" else max(P.geoms, key=lambda s: s.area); return ring(P.exterior.coords[:-1])


def move(p, d):
    """offset that keeps the number of corners (mitred), so two rings can be joined corner by corner"""
    n = len(p); o = []
    for i in range(n):
        a, b = out(p[i - 1], p[i]), out(p[i], p[(i + 1) % n]); s = a + b; s = s / max(np.dot(s, a), .35); o.append(tuple(np.array(p[i]) + s * d))
    return o


def edges(p): return [(p[i], p[(i + 1) % len(p)], i) for i in range(len(p))]


def wall(k, p, q, y0, y1, row="gra", u0=0., n=None, col=None, flip=False, y0b=None, y1b=None):
    """one upright face from p to q, picture row by studs along it; y0b / y1b = heights at q when it slopes"""
    n = out(p, q) if n is None else np.array(n); L = math.dist(p, q); v0, v1 = [v / 1024 for v in ROW[row]]; u = [u0, u0 + L / UW[row]]; col = col or [g(1), g(1), g(.93), g(.93)]
    a, b = (y0 if y0b is None else y0b), (y1 if y1b is None else y1b)
    quad(k, (p[0], y1, p[1]), (q[0], b, q[1]), (q[0], a, q[1]), (p[0], y0, p[1]), (n[0], 0, n[1]), [(u[0], v0), (u[1], v0), (u[1], v1), (u[0], v1)], col)


def band(k, p, y0, y1, row="gra", d=0., inside=False, skip=(), col=None):
    """a face all round a ring, d studs out"""
    r = move(p, d) if d else p; s = 0.
    for a, b, i in edges(r):
        if i not in skip: wall(k, a, b, y0, y1, row, s, -out(a, b) if inside else None, col)
        s += math.dist(a, b) / UW[row]


def lid(k, p, d0, d1, y, up=True, row="gra", shade=1., skip=(), v=.5):
    """the flat strip between two offsets of a ring"""
    a, b = move(p, d0), move(p, d1); s = 0.; r0, r1 = [t / 1024 for t in ROW[row]]; w = min(r1 - r0, abs(d1 - d0) / 26 * (r1 - r0)); m = (r0 + r1) / 2 - w / 2
    for i in range(len(p)):
        j = (i + 1) % len(p); L = math.dist(a[i], a[j]) / UW[row]
        if i not in skip: quad(k, (a[i][0], y, a[i][1]), (a[j][0], y, a[j][1]), (b[j][0], y, b[j][1]), (b[i][0], y, b[i][1]), (0, 1 if up else -1, 0), [(s, m), (s + L, m), (s + L, m + w), (s, m + w)], g(shade))
        s += L


def flat(k, poly, y, up=True, uv=None, col=WH, y_of=None):
    """a flat area (shapely or ring, holes allowed)"""
    P = poly if hasattr(poly, "geom_type") else Polygon(poly); uv = uv or (lambda x, z: (x / 24, z / 24)); fy = y_of or (lambda x, z: y)
    for part in getattr(P, "geoms", [P]):
        if part.is_empty or part.geom_type != "Polygon": continue
        for t in shapely.constrained_delaunay_triangles(part).geoms:
            c = t.exterior.coords[:3]; tri(k, *[(x, fy(x, z), z) for x, z in c], (0, 1 if up else -1, 0), [uv(x, z) for x, z in c], col)


def strips(k, poly, y, period, v0, v1, uw=48., col=WH, y_of=None, turn=0.):
    """a flat area whose picture row repeats: cut into bands as deep as the row (turn = radians)"""
    from shapely.geometry import box as sb
    c, s = math.cos(turn), math.sin(turn); P = poly if hasattr(poly, "geom_type") else Polygon(poly)
    if P.is_empty: return
    Q = shapely.transform(P, lambda a: np.stack([a[:, 0] * c + a[:, 1] * s, -a[:, 0] * s + a[:, 1] * c], 1)); x0, z0, x1, z1 = Q.bounds; fy = y_of or (lambda x, z: y); j = math.floor(z0 / period)
    while j * period < z1:
        b = j * period; T = Q.intersection(sb(x0 - 1, b, x1 + 1, b + period)); j += 1
        for t in getattr(T, "geoms", [T]):
            if t.geom_type == "Polygon" and t.area > .05: flat(k, shapely.transform(t, lambda a: np.stack([a[:, 0] * c - a[:, 1] * s, a[:, 0] * s + a[:, 1] * c], 1)), 0, True, lambda x, z, b=b: ((x * c + z * s) / uw, v0 + (v1 - v0) * min(1, max(0, ((-x * s + z * c) - b) / period))), col, fy)


def box(k, c, sx, sy, sz, yaw=0., row="whi", faces="tnsew", col=1.):
    """c = middle of the foot; yaw in radians about y (from +x towards +z)"""
    ca, sa = math.cos(yaw), math.sin(yaw); X, Z = np.array((ca, sa)), np.array((-sa, ca)); C = np.array((c[0], c[2])); h = (c[1], c[1] + sy); f = lambda a, b: tuple(C + X * a * sx / 2 + Z * b * sz / 2)
    for t, p, q, n in (("e", (1, -1), (1, 1), X), ("w", (-1, 1), (-1, -1), -X), ("s", (1, 1), (-1, 1), Z), ("n", (-1, -1), (1, -1), -Z)):
        if t in faces: wall(k, f(*p), f(*q), h[0], h[1], row, 0., n, [g(col), g(col), g(col * .9), g(col * .9)])
    A = [f(-1, -1), f(1, -1), f(1, 1), f(-1, 1)]; v0, v1 = [v / 1024 for v in ROW[row]]; q = [(0, v0), (sx / UW[row], v0), (sx / UW[row], v0 + (v1 - v0) * min(1, sz / 12)), (0, v0 + (v1 - v0) * min(1, sz / 12))]
    if "t" in faces: quad(k, *[(a[0], h[1], a[1]) for a in A], (0, 1, 0), q, g(col))
    if "b" in faces: quad(k, *[(a[0], h[0], a[1]) for a in A], (0, -1, 0), q, g(col * .7))


def beam(k, a, b, w, h, row="whi", col=1., ends=True):
    """a square bar from a to b (any direction); w across, h the other way"""
    a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); d /= L; s = np.cross(d, (0, 1, 0)); s = s / np.linalg.norm(s) if np.linalg.norm(s) > 1e-6 else np.array((1., 0, 0)); t = np.cross(s, d); s, t = s * w / 2, t * h / 2
    v0, v1 = [v / 1024 for v in ROW[row]]; v1 = v0 + (v1 - v0) * .12; R = [s + t, s - t, -s - t, -s + t]
    for i in range(4):
        p, q = R[i], R[(i + 1) % 4]; quad(k, a + p, b + p, b + q, a + q, p + q, [(0, v0), (L / 48, v0), (L / 48, v1), (0, v1)], g(col))
    if ends:
        for e, n in ((a, -d), (b, d)): quad(k, *[e + r for r in R], n, [(0, v0), (.01, v0), (.01, v1), (0, v1)], g(col))

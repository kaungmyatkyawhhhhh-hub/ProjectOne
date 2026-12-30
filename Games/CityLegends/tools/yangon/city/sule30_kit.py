"""sule30_kit.py: frames, faces and picture places for Sule's ring and gates (sule30.py). World studs, 3 a metre.
The ring is a circle round C (our island); a Frame stands on it at a bearing: u = to the right for somebody looking at the
pagoda, r = distance from C, y = height over the pavement G."""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from glb import Mesh  # noqa: E402

C, G = (35996.0, 45118.0), 19.7
M = {}


def px(x, y, w, h, n=1024, e=1.2):
    """a place in a 1024 picture -> uv: bottom left, bottom right, top right, top left"""
    return [((x + e) / n, (y + h - e) / n), ((x + w - e) / n, (y + h - e) / n), ((x + w - e) / n, (y + e) / n), ((x + e) / n, (y + e) / n)]


GOLD = dict(bead=(0, 256, 1024, 64), lace=(0, 320, 1024, 128), arm=(0, 448, 1024, 128), rose=(0, 576, 256, 256), scroll=(256, 576, 256, 256),
            neck=(512, 576, 256, 256), pillar=(768, 576, 256, 256), plain=(0, 832, 256, 192), roof=(256, 832, 384, 192), scal=(640, 832, 384, 96), red=(640, 928, 384, 96))
MISC = dict(win=(0, 0, 512, 360), frieze=(512, 0, 512, 100), yel=(512, 100, 512, 260), hall=(0, 704, 512, 320), roof=(512, 704, 512, 320))
for i, k in enumerate("maroon rust blue teal steel concL concD black board cream foot dred stone marble green wood".split()): MISC[k] = (i % 8 * 128, 384 + i // 8 * 128, 128, 128)
for i in range(8): MISC["sign%d" % i] = (i * 128, 640, 128, 64)
CUT = dict(rail=(0, 0, 512, 176), fence=(512, 0, 512, 176), fan=(0, 192, 512, 256), flame=(512, 192, 512, 128), lean=(512, 320, 512, 128), leaf=(0, 512, 512, 512), wing=(512, 512, 256, 256), horn=(768, 512, 256, 256))


def part(name, table, x0=0., x1=1., y0=0., y1=1.):
    """a piece of a named place, as shares of it (y from the top)"""
    x, y, w, h = table[name]; return px(x + w * x0, y + h * y0, w * (x1 - x0), h * (y1 - y0))


def g(name, *a): return part(name, GOLD, *a)
def m(name, *a): return part(name, MISC, *a)
def c(name, *a): return part(name, CUT, *a)


def mesh(k): return M.setdefault(k, Mesh())


def face(k, P, n, uv):
    """3 or 4 corners round a face (bottom left, bottom right, top right, top left seen from the front), n = where it looks"""
    P = [np.array(p, float) for p in P]; uv = list(uv)
    v = np.cross(P[1] - P[0], P[2] - P[0]) + (np.cross(P[2] - P[0], P[3] - P[0]) if len(P) > 3 else 0)
    if np.dot(v, n) < 0: P.reverse(); uv = uv[:len(P)][::-1]
    P = [tuple(p) for p in P]; w = (255, 255, 255)
    if len(P) == 4: mesh(k).quad(*P, *uv, w)
    else: mesh(k).tri(*P, *uv[:3], w)


class Frame:
    def __init__(s, deg, r0=0.0, turn=0.0, at=None):
        """deg = bearing from north, clockwise; r0 is added to r. turn: look sideways (90 = looks along +u of the plain frame)"""
        a = math.radians(deg); s.o = np.array([C[0], G, C[1]]) if at is None else np.array(at, float)
        s.R = np.array([math.sin(a), 0, -math.cos(a)]); s.U = np.array([-math.cos(a), 0, -math.sin(a)])
        s.o = s.o + s.R * r0
        if turn: t = math.radians(turn); s.R, s.U = s.R * math.cos(t) + s.U * math.sin(t), s.U * math.cos(t) - s.R * math.sin(t)

    def P(s, u, r, y): return s.o + s.U * u + s.R * r + np.array([0, y, 0])
    def N(s, u, r, y): return s.U * u + s.R * r + np.array([0, y, 0.])
    def quad(s, k, pts, n, uv): face(k, [s.P(*p) for p in pts], s.N(*n), uv)

    def front(s, k, u0, u1, r, y0, y1, uv, back=False):
        s.quad(k, [(u0, r, y0), (u1, r, y0), (u1, r, y1), (u0, r, y1)], (0, -1 if back else 1, 0), uv)

    def side(s, k, u, r0, r1, y0, y1, uv, right=True):
        """a face that looks along +u (right) or -u"""
        s.quad(k, [(u, r1, y0), (u, r0, y0), (u, r0, y1), (u, r1, y1)], (1 if right else -1, 0, 0), uv)

    def level(s, k, u0, u1, r0, r1, y, uv, up=True):
        s.quad(k, [(u0, r1, y), (u1, r1, y), (u1, r0, y), (u0, r0, y)], (0, 0, 1 if up else -1), uv)

    def box(s, k, u0, u1, r0, r1, y0, y1, uv, faces="flrtb", uv2=None):
        w = uv2 or uv
        if "f" in faces: s.front(k, u0, u1, r1, y0, y1, uv)
        if "k" in faces: s.front(k, u0, u1, r0, y0, y1, w, True)
        if "r" in faces: s.side(k, u1, r0, r1, y0, y1, w, True)
        if "l" in faces: s.side(k, u0, r0, r1, y0, y1, w, False)
        if "t" in faces: s.level(k, u0, u1, r0, r1, y1, w, True)
        if "b" in faces: s.level(k, u0, u1, r0, r1, y0, w, False)


T = 9.92                                            # studs of wall in one height of the tile picture


def wall_uv(w, h, x=0.0, top=0.0): return [(x, top + h / T), (x + w / T, top + h / T), (x + w / T, top), (x, top)]


def lathe(k, f, u, r, y, prof, n, uv, bend=None, rot=0.0):
    """prof: [(radius, height)]; bend(h) -> (du, dr) moves a ring sideways (the bird's neck)"""
    rings = []
    for q, h in prof:
        d = bend(h) if bend else (0, 0)
        rings.append([(u + d[0] + q * math.sin(rot + 2 * math.pi * i / n), r + d[1] + q * math.cos(rot + 2 * math.pi * i / n), y + h) for i in range(n)])
    (x0, v1), (x1, _), (_, v0), _ = uv; H = max(1e-6, prof[-1][1] - prof[0][1])
    for a in range(len(rings) - 1):
        for i in range(n):
            j = (i + 1) % n; A, B, Cc, D = rings[a][i], rings[a][j], rings[a + 1][j], rings[a + 1][i]
            t = 2 * math.pi * (i + .5) / n + rot; w = [(x0 + (x1 - x0) * q, v1 + (v0 - v1) * (prof[b][1] - prof[0][1]) / H) for q, b in ((i / n, a), ((i + 1) / n, a), ((i + 1) / n, a + 1), (i / n, a + 1))]
            nn = (math.sin(t), math.cos(t), (prof[a][0] - prof[a + 1][0]) / max(.05, abs(prof[a + 1][1] - prof[a][1])) * (1 if prof[a + 1][1] >= prof[a][1] else -1))
            if prof[a + 1][0] < .02: f.quad(k, [A, B, Cc], nn, w[:3])
            elif prof[a][0] < .02: f.quad(k, [A, Cc, D], nn, [w[0], w[2], w[3]])
            else: f.quad(k, [A, B, Cc, D], nn, w)

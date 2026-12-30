"""holy_kit30_base.py: the measures of the two pictures (main.png, cut.png), the frame in metres and the plain pieces. Use it through holy_kit30.py"""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from glb import Mesh  # noqa: E402

S = 3.0                                             # studs a metre
ROWS = {}                                           # main.png: name -> (top, height); each row repeats sideways
for _k, _h in (("band", 96), ("bead", 32), ("plain", 64), ("scroll", 80), ("roof", 128), ("pillar", 96), ("wood", 64), ("plank", 64), ("white", 128), ("wcarve", 48), ("brick", 64), ("stone", 64), ("sw", 64)):
    ROWS[_k] = (sum(v[1] for v in ROWS.values()), _h)
SW = dict(white=(214, 216, 217), black=(24, 24, 26), pink=(206, 120, 122), red=(126, 26, 22), tooth=(232, 230, 222), dark=(26, 18, 15), maroon=(98, 30, 30), cream=(225, 212, 195), rust=(112, 52, 34), green=(52, 92, 72))
GOLD = ("band", "bead", "plain", "scroll", "pillar")
BOARD = (640, 384)
CUTS = dict(crest=(0, 0, 1024, 160), picket=(0, 160, 1024, 112), lace=(0, 272, 1024, 128), merlon=(0, 400, 1024, 128), fence=(0, 528, 1024, 160),
            gate=(0, 688, 512, 160), horn=(0, 848, 256, 176), end=(256, 848, 256, 176), anti=(512, 848, 256, 176), niche=(768, 848, 256, 176))
N = 1024.0


def row(name, L, H=None, u0=0.0, v0=0.0, v1=1.0, flip=False):
    """corners bottom left, bottom right, top right, top left of a row laid along L metres; H = height the row stands for (keeps its shape)"""
    y, h = ROWS[name]; a, b = (y + 1.3 + (h - 2.6) * v0) / N, (y + 1.3 + (h - 2.6) * v1) / N
    w = L / (H * N / h) if H else L; w = max(w, .002); p = [(u0, b), (u0 + w, b), (u0 + w, a), (u0, a)]
    return p[3:] + p[:3] if flip else p


def sw(name): i = list(SW).index(name); y, h = ROWS["sw"]; a, b = (i * 64 + 6) / N, (i * 64 + 58) / N; return [(a, (y + 58) / N), (b, (y + 58) / N), (b, (y + 6) / N), (a, (y + 6) / N)]
def board(): y, h = ROWS["sw"]; a, b = (BOARD[0] + 1) / N, (BOARD[0] + BOARD[1] - 1) / N; return [(a, (y + h - 1) / N), (b, (y + h - 1) / N), (b, (y + 1) / N), (a, (y + 1) / N)]


def cut(name, n=1.0, u0=0.0, back=False):
    """a place of cut.png; rows (1024 wide) may run over n lengths"""
    x, y, w, h = CUTS[name]; e = 1.2 if w < 1024 else 0; a, b = (x + e) / N + u0, (x + e + (w - 2 * e) * n) / N + u0; p = [(a, (y + h - 1.2) / N), (b, (y + h - 1.2) / N), (b, (y + 1.2) / N), (a, (y + 1.2) / N)]
    return [p[1], p[0], p[3], p[2]] if back else p


def golden(uv):
    u, v = sum(p[0] for p in uv) / len(uv), sum(p[1] for p in uv) / len(uv) * N; r = next(k for k, (y, h) in ROWS.items() if y <= v <= y + h); return r in GOLD or (r == "sw" and u * N > BOARD[0])


class Kit:
    def __init__(s): s.M = {}; s.name = "GAT"; s.G = {}
    def to(s, name): s.name = name

    def tri(s, P, n, uv, cutout=False):
        P = [np.array(p, float) for p in P]; uv = list(uv); x = np.cross(P[1] - P[0], P[2] - P[0])
        if x @ x < 1e-9: return
        if x @ n < 0: P.reverse(); uv.reverse()
        s.M.setdefault(s.name + ("C" if cutout else "G" if golden(uv) else ""), Mesh()).tri(*[tuple(map(float, p)) for p in P], *[tuple(map(float, q)) for q in uv], (255, 255, 255))

    def face(s, f, P, n, uv, cutout=False):
        """3 or 4 corners in the frame, n = the side that shows"""
        W = [f.P(*p) for p in P]; nn = f.V(*n); s.tri(W[:3], nn, uv[:3], cutout)
        if len(W) == 4: s.tri([W[0], W[2], W[3]], nn, [uv[0], uv[2], uv[3]], cutout)


class Frame:
    def __init__(s, o, out=(0, 1), scale=S):
        D = np.array([out[0], 0, out[1]], float); s.D = D / np.linalg.norm(D); s.E = np.array([s.D[2], 0, -s.D[0]]); s.o = np.array(o, float); s.s = scale
    def P(s, e, d, y): return s.o + (s.E * e + s.D * d + np.array([0, y, 0])) * s.s
    def V(s, e, d, y): return s.E * e + s.D * d + np.array([0, y, 0.])
    def turned(s, i, e=0., d=0., y=0., scale=1.0):
        """the same place, zero moved to (e, d, y), front turned to side i: 0 front, 1 right, 2 back, 3 left"""
        a = Frame((0, 0, 0)); a.o = s.P(e, d, y); a.D, a.E = [(s.D, s.E), (s.E, -s.D), (-s.D, -s.E), (-s.E, s.D)][i % 4]; a.s = s.s * scale; return a


def front(k, f, e0, e1, d, y0, y1, uv, back=False, cutout=False): k.face(f, [(e0, d, y0), (e1, d, y0), (e1, d, y1), (e0, d, y1)], (0, -1 if back else 1, 0), uv, cutout)
def side(k, f, e, d0, d1, y0, y1, uv, right=True, cutout=False): k.face(f, [(e, d1, y0), (e, d0, y0), (e, d0, y1), (e, d1, y1)], (1 if right else -1, 0, 0), uv, cutout)
def level(k, f, e0, e1, d0, d1, y, uv, up=True): k.face(f, [(e0, d1, y), (e1, d1, y), (e1, d0, y), (e0, d0, y)], (0, 0, 1 if up else -1), uv)


def box(k, f, e0, e1, d0, d1, y0, y1, name, faces="flrt", H=None, top=None):
    """a block; name = a row or a plain colour"""
    uv = (lambda L: sw(name)) if name in SW else (lambda L: row(name, L, H or (y1 - y0)))
    if "f" in faces: front(k, f, e0, e1, d1, y0, y1, uv(e1 - e0))
    if "k" in faces: front(k, f, e0, e1, d0, y0, y1, uv(e1 - e0), True)
    if "r" in faces: side(k, f, e1, d0, d1, y0, y1, uv(d1 - d0), True)
    if "l" in faces: side(k, f, e0, d0, d1, y0, y1, uv(d1 - d0), False)
    t = top or name; tv = sw(t) if t in SW else row(t, e1 - e0, max(.4, d1 - d0))
    if "t" in faces: level(k, f, e0, e1, d0, d1, y1, tv)
    if "b" in faces: level(k, f, e0, e1, d0, d1, y0, tv, False)


def lathe(k, f, e, d, prof, n, name, rot=0.0, sq=None, wrap=1.0):
    """prof [(radius, height), ...]; name = row or colour; sq = list of (se, sd) stretch per ring"""
    H = max(1e-6, prof[-1][1] - prof[0][1]); uv = sw(name) if name in SW else row(name, wrap); (a, v1), (b, _), (_, v0), _ = uv; R = []
    for i, (r, h) in enumerate(prof): se, sd = sq[i] if sq else (1, 1); R.append([(e + r * se * math.sin(rot + 2 * math.pi * j / n), d + r * sd * math.cos(rot + 2 * math.pi * j / n), h) for j in range(n)])
    for i in range(len(R) - 1):
        (r0, h0), (r1, h1) = prof[i], prof[i + 1]
        for j in range(n):
            q = (j + 1) % n; t = rot + 2 * math.pi * (j + .5) / n; nn = (math.sin(t) * (h1 - h0), math.cos(t) * (h1 - h0), r0 - r1)
            U = lambda jj, h: (a + (b - a) * jj / n, v1 + (v0 - v1) * (h - prof[0][1]) / H)
            if r1 < .004: k.face(f, [R[i][j], R[i][q], R[i + 1][j]], nn, [U(j, h0), U(j + 1, h0), U(j + .5, h1)])
            elif r0 < .004: k.face(f, [R[i][j], R[i + 1][q], R[i + 1][j]], nn, [U(j + .5, h0), U(j + 1, h1), U(j, h1)])
            else: k.face(f, [R[i][j], R[i][q], R[i + 1][q], R[i + 1][j]], nn, [U(j, h0), U(j + 1, h0), U(j + 1, h1), U(j, h1)])


def post(k, f, e, d, y, h, w=.13):
    """the bird-necked finial that stands on every corner and gable: a bulb, a bent neck, a thin flame"""
    R = [(w * .9, 0), (w * 1.3, .22), (w * .8, .36), (w * 1.25, .54), (w * .4, .76), (0, 1.0)]; lathe(k, f, e, d, [(r, y - .06 + q * h) for r, q in R], 4, "plain")


def slope(k, f, A, B, C, D, n, name="roof"):
    """a roof skin: A B along the eave, C D along the top (C above B)"""
    L = math.dist(A, B); H = math.dist(B, C); t = L / 4.4; o = t / 2; q = math.dist(C, D) / L if L else 1; y, h = ROWS[name]; a, b = (y + 2) / N, (y + h - 2) / N
    k.face(f, [A, B, C, D], n, [(0, b), (t, b), (o + o * q, a), (o - o * q, a)])

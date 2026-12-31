"""strand30_kit.py: measures and small pieces of the Strand. Heights read off the Dusit front picture (7.77 px a stud on the front, 9.94 on the porch)"""
from ot30_kit import *
from strand30_maps import ART, CUT
B = R + "build/famous30/strand"; FLOOR = 29.2; setup(1.295, (37218.3, 46806.6), dict(WAL=56.0, ROF=16.0), dict(ART=ART, CUT=CUT), dict(ART=(1024, 1024), CUT=(1024, 512)))
C, HALF, VF, VB, VP = -1.2, 51.0, -34.5, -177.6, -13.6; U0, U1 = C - HALF, C + HALF; TOPW = 53.6; TRIS = []
SOFT, STONE = (206, 200, 188), (208, 202, 190)
G_ = np.load(B + "/work/ground.npy").reshape(-1, 3)


def near(u, v): return float(G_[np.argmin(np.hypot(G_[:, 0] - u, G_[:, 2] - v)), 1]) - FLOOR


def trim(e, a, b, y0, y1, d, f="ftb", d0=0, col=W_): e.box("ART", a, b, d0, d, y0, y1, f, col)


def dents(e, a, b, d, y0, y1):
    n = max(1, round((b - a) / 14)); s = (b - a) / n
    for i in range(n): art(e, "dent", a + s * i, a + s * i + s, d, y0, y1)


def ring4(u0, u1, v0, v1, y0, y1, d, col=W_, k="ART"):
    """mitred moulding round the house"""
    for (a, b, n) in (((u0, v0), (u1, v0), (0, -1)), ((u1, v0), (u1, v1), (1, 0)), ((u1, v1), (u0, v1), (0, 1)), ((u0, v1), (u0, v0), (-1, 0))):
        o = lambda p: (p[0] + (d if p[0] == u1 else -d), p[1] + (d if p[1] == v1 else -d)); p, q = o(a), o(b); quad(k, (p[0], y0, p[1]), (q[0], y0, q[1]), (q[0], y1, q[1]), (p[0], y1, p[1]), (n[0], 0, n[1]), None, col)
        quad(k, (a[0], y1, a[1]), (b[0], y1, b[1]), (q[0], y1, q[1]), (p[0], y1, p[1]), (0, 1, 0), None, col); quad(k, (a[0], y0, a[1]), (b[0], y0, b[1]), (q[0], y0, q[1]), (p[0], y0, p[1]), (0, -1, 0), None, SOFT)


def pot(u, v, y):
    """tall dark tapered tub with a clipped ball"""
    P = [(u - .85, v - .85), (u + .85, v - .85), (u + .85, v + .85), (u - .85, v + .85)]; Q = [(u - 1.1, v - 1.1), (u + 1.1, v - 1.1), (u + 1.1, v + 1.1), (u - 1.1, v + 1.1)]
    for i in range(4): j = (i + 1) % 4; m = np.add(Q[i], Q[j]) / 2 - (u, v); quad("ART", (P[i][0], y, P[i][1]), (P[j][0], y, P[j][1]), (Q[j][0], y + 3.6, Q[j][1]), (Q[i][0], y + 3.6, Q[i][1]), (m[0], -.1, m[1]), cell("ART", "pot"))
    flat("ART", u - 1.1, u + 1.1, v - 1.1, v + 1.1, y + 3.55, (90, 70, 50))
    for i in range(9): h = 1 - (i + .5) * 1.8 / 9; a = i * 2.4; s = math.sqrt(1 - h * h); d = np.array([s * math.cos(a), h, s * math.sin(a)]); m = np.array([u, y + 4.6, v]) + d * .75; t = np.cross(d, (0, 1, .01)); t /= np.linalg.norm(t); b = np.cross(t, d); quad("CUT", *[m + t * p * .8 + b * q * .8 for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))], d, cell("CUT", "leaf"), tuple(int(255 * (.72 + .28 * (h * .5 + .5))) for _ in "rgb"))


def lantern(u, y, v, s=1.0):
    for n, a, b in (((0, 0, 1), (u - .85 * s, v), (u + .85 * s, v)), ((1, 0, 0), (u, v - .85 * s), (u, v + .85 * s))): quad("CUT", (a[0], y - 3.4 * s, a[1]), (b[0], y - 3.4 * s, b[1]), (b[0], y, b[1]), (a[0], y, a[1]), n, cell("CUT", "lamp"))
    r = .34 * s
    for f in (front(v + r, "s"), front(v - r)): x = u if f.n[1] > 0 else -u; f.face("LIT", x - r, x + r, 0, y - 2.75 * s, y - 1.2 * s, cell("ART", "glow"))
    for f in (front(u + r, "e"), front(u - r, "w")): x = -v if f.n[0] > 0 else v; f.face("LIT", x - r, x + r, 0, y - 2.75 * s, y - 1.2 * s, cell("ART", "glow"))

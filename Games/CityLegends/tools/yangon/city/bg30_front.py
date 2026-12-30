"""bg30_front.py: one bay of the long front (arch or shop door below, open upper walk above), roofs, gables. Heights and widths in studs from
the cameras of three photos (build/famous30/bogyoke/work/cams.py): walk floor 18, arch foot 9.9, lower eave 26.9, upper wall 33.6, main eave 38.8, ridge 47.2"""
from bg30_kit import *
V0, SP, VE, VT, ME, RD, BOT = 18.0, 9.9, 26.9, 33.6, 38.8, 47.2, -6.0
VER, SHOP = ("verA", "verB", "verC"), ("shopA", "shopC", "shopB", "shopA", "shopC")
rnd = K.rng; rnd.seed(11)


def foot(e, a, b):
    """what stands between two openings: red foot and the red band at the arch springing"""
    e.box("WAL", a, b, 0, .18, BOT, 1.1, "ftse", RED); e.box("WAL", a, b, 0, .45, 9.25, 10.15, "ftbse", RED)


def hollow(e, a, b, y1, name, dp=3.4, d0=-.9, lit=.55):
    """the room behind an opening: sides, ceiling, step, shop picture"""
    for x, s in ((a, 1), (b, -1)): quad("WAL", e.P(x, d0, BOT), e.P(x, d0, y1), e.P(x, -dp, y1), e.P(x, -dp, BOT), e.U * s, None, GREY)
    quad("WAL", e.P(a, d0, y1), e.P(b, d0, y1), e.P(b, -dp, y1), e.P(a, -dp, y1), (0, -1, 0), None, SHADE); quad("WAL", e.P(a, .1, .5), e.P(b, .1, .5), e.P(b, -dp, .5), e.P(a, -dp, .5), (0, 1, 0), None, FLOOR)
    e.face("WAL", a, b, .1, BOT, .5, None, FLOOR); art(e, name, a, b, -dp, .5, y1, lit)


def low(e, a, b, kind):
    """ground floor of one bay: A arch, G bigger arch under the gable, D narrow shop door with a pierced panel over it"""
    c = (a + b) / 2
    if kind == "D":
        h = 1.95; e.wall("WAL", a, b, 0, BOT, 10.6, [(c - h, c + h, BOT, SP - .2, 0)], .9, f="ts"); hollow(e, c - h, c + h, SP - .2, "door"); foot(e, a, c - h); foot(e, c + h, b)
        e.wall("WAL", a, b, 0, 10.6, V0, [(c - 2.5, c + 2.5, 11.8, 15.5, 0)], .55, f="ts"); art(e, "vent", c - 2.5, c + 2.5, -.55, 11.8, 15.5); quad("WAL", *[e.P(x, d, 11.8) for x, d in ((c - 2.5, 0), (c + 2.5, 0), (c + 2.5, -.55), (c - 2.5, -.55))], (0, 1, 0), None, SHADE); return
    r = 4.5 if kind == "A" else 4.8; e.wall("WAL", a, b, 0, BOT, V0, [(c - r, c + r, BOT, SP, 1)], .9, 12, f="ts"); fan(e, None, c, SP, r, r, -.9, 12, (236, 234, 230)); hollow(e, c - r, c + r, SP, rnd.choice(SHOP))
    foot(e, a, c - r); foot(e, c + r, b); hoop(e, c, SP + .25, (r, r), (r + 1.15, r + 1.15), 0, .35, 12); e.box("WAL", c - .75, c + .75, 0, .6, SP + r - .1, SP + r + 1.75, "ftbse", RED)
    if kind == "G":
        for s in (-1, 1): e.ring("WAL", c + s * 5.9, 15.4, .02, .85, 0, .14, 10, col=RED, f="o")
        e.box("WAL", c - 7.2, c + 7.2, 0, .16, 17.05, 17.3, "fbse", SHADE)


def post(e, x, w=.9, d=-1.9):
    e.box("WAL", x - w, x + w, d, -.08, V0 + .9, 25.3, "fse"); e.box("WAL", x - w - .14, x + w + .14, d, .06, V0, V0 + .9, "ftse", RED)
    e.box("WAL", x - w - .06, x + w + .06, d, .08, 25.3, 25.9, "fbse", RED); e.box("WAL", x - w - .3, x + w + .3, d, .2, 25.9, 26.7, "fbse", RED)


def up(e, a, b, kind, name=None, l=0, r=0):
    """the open upper walk: floor, back wall, rail; l, r = how much the walk round the corner already covers"""
    a, b = a + l, b - r; quad("WAL", e.P(a, 0, V0), e.P(b, 0, V0), e.P(b, -8, V0), e.P(a, -8, V0), (0, 1, 0), None, FLOOR); art(e, name or rnd.choice(VER), a, b, -8, V0, 28.3, .45); quad("WAL", *[e.P(x, d, 28.3) for x, d in ((a, -.1), (b, -.1), (b, -8), (a, -8))], (0, -1, 0), None, SHADE); a, b = a - l, b + r
    n = "railD" if kind == "D" else "railA"; e.face("RAL", a + .85, b - .85, -.6, V0 + .25, V0 + 3.7, pic(n))
    if kind != "G": e.box("WAL", a, b, -1.5, -.1, 26.7, 28.62, "f")


def roofs(path):
    """lower roof with its white underside and red gutter, along a plan path"""
    sweep(path, [(-.1, 28.3), ("WAL", None, SHADE), (3, 26.55), ("WAL", None, RED), (3.12, 26.5), ("WAL", None, RED), (3.12, 27.05), ("ROF", None, W_), (-8, VT + .1)], caps=(1, 1))


def gable(e, a, b):
    """the little gable over the big arch"""
    c, h = (a + b) / 2, (b - a) / 2 + .9; Y, T = 26.7, 34.0; y = lambda x: T - (T - Y) * abs(x - c) / h
    e.box("WAL", a - .3, b + .3, -1.4, .3, 25.0, Y, "fbse"); e.poly("WAL", [(c - h, Y), (c + h, Y), (c, T)], .35, RED); q = pic("louT"); k = .60; p = [(c - h * k, Y + 1.0), (c + h * k, Y + 1.0), (c, Y + 1.0 + (T - Y) * k)]
    tri("ART", *[e.P(x, .42, z) for x, z in p], e.N, [q[0], q[1], ((q[2][0] + q[3][0]) / 2, q[2][1])])
    for s in (-1, 1):
        A, B = (c + s * h, Y), (c, T); n = np.array([s * (T - Y), h]) / math.hypot(T - Y, h); pt = [A, B, tuple(np.subtract(B, (0, 1.05))), tuple(np.subtract(A, (s * .9, 0)))]
        e.slab("WAL", pt, .35, 1.3, (240, 238, 234)); quad("ROF", e.P(A[0] + s * .35, 1.7, A[1] - .1), e.P(c, 1.7, T + .18), e.P(c, -8, T + .18), e.P(A[0] + s * .35, -8, A[1] - .1), np.array([n[0], n[1], 0]))
        quad("WAL", e.P(A[0] + s * .35, 1.68, A[1] - .2), e.P(c, 1.68, T + .08), e.P(c, .4, T + .08), e.P(A[0] + s * .35, .4, A[1] - .2), (-n[0], -n[1], 0), None, SHADE)
    roof = lambda v: 27.05 + (3.12 - v) * (VT + .1 - 27.05) / 11.12
    quad("ROF", e.P(a, .3, roof(.3)), e.P(b, .3, roof(.3)), e.P(b, -8, VT + .1), e.P(a, -8, VT + .1), (0, 1, .6))


def upper(e, a, b, n):
    """the wall between the two roofs with its small louvred windows, and the white rain pipes"""
    e.face("WAL", a, b, -8, 28.36, ME); w = (b - a) / n
    for i in range(n):
        c = a + (i + .5) * w; art(e, "win" if rnd.random() < .25 else "louv", c - 2.25, c + 2.25, -7.92, 34.6, 37.2, .2)
    e.box("WAL", a, b, -8, -7.75, 33.7, 34.15, "ft", W_)
    for i in range(1, n, 3): c = a + i * w; quad("WAL", *[e.P(c + x, d, y) for x, d, y in ((-.16, -4.9, 38.2), (.16, -4.9, 38.2), (.16, -7.7, 35.4), (-.16, -7.7, 35.4))], e.N, None, W_)


def run(e, x, bays):
    """bays = [(kind, width)...] from x on; gives the end"""
    post(e, x)
    for i, (k, w) in enumerate(bays): low(e, x, x + w, k); up(e, x, x + w, k); (gable(e, x, x + w) if k == "G" else None); x += w; post(e, x)
    return x


def main_roof(u0, u1, hip):
    """main roof from the tower to the end; hip = +1 / -1 where it slopes down, eaves with white underside"""
    F_, B_, R_ = -5.0, -42.2, -16.0; e0, e1 = (u0, u1) if hip > 0 else (u1, u0); r1 = e1 - hip * 18.6; P = lambda u, y, v: (u, y, v)
    quad("ROF", P(e0, ME, F_), P(e1, ME, F_), P(r1, RD, R_), P(e0, RD, R_), (0, 1, .5)); quad("ROF", P(e0, ME, B_), P(e1, ME, B_), P(r1, RD, R_), P(e0, RD, R_), (0, 1, -.5)); tri("ROF", P(e1, ME, F_), P(e1, ME, B_), P(r1, RD, R_), (hip * .5, 1, 0))
    path = [(e0, F_), (e1, F_), (e1, B_), (e0, B_)]; path = path if hip > 0 else path[::-1]
    sweep(path, [(-3.1, ME - .25), ("WAL", None, SHADE), (0, ME - .45), ("WAL", None, RED), (.08, ME + .06)], caps=(0, 0))


def back(p, q, n):
    """the plain side to the lane: pictures only"""
    e = Edge(p, q); w = e.L / n; e.face("WAL", 0, e.L, 0, BOT, ME)
    for i in range(n): c = (i + .5) * w; art(e, SHOP[i % 5], c - 3.6, c + 3.6, .06, .3, 9.6, .2); art(e, "louv", c - 2.2, c + 2.2, .06, 21, 25.4); e.box("WAL", c - 4.4, c + 4.4, 0, 1.6, 10.2, 10.6, "ftbse", RED)

"""ch30_mid.py: the middle of City Hall (great arches, bracketed balcony, flanks, porch with terrace), the ring's roofs, the courtyard"""
from ch30_kit import *
from ch30_walls import *
from ch30_top import *
import __main__ as C
CROWNP = [(5.1, 20.8), (5.1, 34.2), (4.9, 34.5), (4.9, 37.2), (4.6, 37.5), (4.5, 39.3), (4.3, 41.5), (3.95, 43.4), (3.4, 44.8), (2.45, 46.2), (1.4, 47.1), (0, 47.8)]
INNER = [(4.6, 20.8), (4.6, 33), (4.5, 35), (4.1, 35.5), (4.0, 37.6), (3.6, 38.0), (3.5, 38.9), (3.35, 40.2), (2.9, 41.6), (2.1, 42.8), (1.2, 43.3), (0, 43.7)]
F = Edge((-30, 0), (30, 0)); AX = [14.4, 30.0, 45.6]


def great_arch(e, c):
    h = (c - 5.7, c + 5.7, 20.8, 51.2); e.reveal(h, 0, -.5, "tse"); d = -.5; q = -3.6
    for s in (-1, 1):
        for i, ((x0, y0), (x1, y1)) in enumerate(zip(CROWNP, CROWNP[1:])):
            if y1 - y0 > .05: quad("WAL", e.P(c + s * x0, d, y0), e.P(c + s * 5.7, d, y0), e.P(c + s * 5.7, d, y1), e.P(c + s * x1, d, y1), e.N, None, .97)
            a, b = INNER[i], INNER[i + 1]; nn = -e.U * s * (y1 - y0 + .01) - np.array([0, abs(x0 - x1), 0]) + e.N * .2
            V = (e.P(c + s * x0, d, y0), e.P(c + s * x1, d, y1), e.P(c + s * b[0], q, b[1]), e.P(c + s * a[0], q, a[1]))
            quad("PAN" if i in (4, 5, 6, 7, 8, 9) else "WAL", *V, nn, [pan("cof")[z] for z in (0, 1, 2, 3)] if i in (4, 5, 6, 7, 8, 9) else None, .84)
            if b[1] - a[1] > .05: quad("WAL", e.P(c + s * a[0], q, a[1]), e.P(c + s * 5.7, q, a[1]), e.P(c + s * 5.7, q, b[1]), e.P(c + s * b[0], q, b[1]), -e.N, None, .5)
    quad("WAL", e.P(c - 5.7, d, 47.8), e.P(c + 5.7, d, 47.8), e.P(c + 5.7, d, 51.2), e.P(c - 5.7, d, 51.2), e.N, None, [1, 1, .85, .85])
    e.face("WIN", c - 7.2, c + 7.2, -9.5, 20.8, 45.5, win("hall"))                # the hall behind; LTH = the same, lit, at night only
    e.face("LTH", c - 7.2, c + 7.2, -9.4, 20.8, 45.5, win("hall"))
    e.box("ORN", c - 6.0, c + 6.0, 0, .7, 51.4, 52.8, "ftbse", orn("hood", c - 6, c + 6))
    for s in (-1, 1): x0, x1 = sorted((c + s * 5.75, c + s * 6.0)); e.box("WAL", x0, x1, 0, .3, 23.5, 51.4, "fse")


x = 0                                              # the front face with its three openings
for c in AX: F.face("WAL", x, c - 5.7, 0, 3.0, 56.0); F.face("WAL", c - 5.7, c + 5.7, 0, 51.2, 56.0); great_arch(F, c); x = c + 5.7
F.face("WAL", x, 60, 0, 3.0, 56.0)
for x0 in (6.2, 53.8): quad("WAL", F.P(x0, -9.5, 20.8), F.P(x0, -.6, 20.8), F.P(x0, -.6, 45.5), F.P(x0, -9.5, 45.5), F.U * (1 if x0 < 30 else -1), None, .5)
quad("WAL", F.P(6.2, -.6, 45.4), F.P(53.8, -.6, 45.4), F.P(53.8, -9.5, 45.4), F.P(6.2, -9.5, 45.4), (0, -1, 0), None, .4); quad("WAL", F.P(6.2, 0, 20.8), F.P(53.8, 0, 20.8), F.P(53.8, -9.5, 20.8), F.P(6.2, -9.5, 20.8), (0, 1, 0), None, [.9, .9, .5, .5])
F.face("WAL", 0, 60, 0, 56.0, 57.2); F.face("WAL", 0, 60, 0, 62.6, 75.0)                       # the balcony: panels between brackets, tiled lid, carved band
F.box("ORN", 8.0, 52.0, 0, .9, 56.0, 57.2, "ftbse", orn("mould", 0, 44)); F.face("WAL", 0, 8.2, 0, 57.2, 62.6); F.face("WAL", 51.8, 60, 0, 57.2, 62.6); F.reveal((8.2, 51.8, 57.2, 62.6), 0, -.8, "tse")
BR = [8.2, 18.9, 24.7, 35.3, 41.1, 51.8]
for a, b in zip(BR, BR[1:]): F.face("PAN", a, b, -.8, 57.2, 62.6, pan("bpa" if b - a > 7 else "bpb"), .8)
for a in BR: bracket(F, a, 63.2, .5, 4.2, 6.0)
sweep([(-28.4, 0), (28.4, 0)], [(0, 63.3), ("WAL", None), (5.2, 63.5), ("ORN", "slab"), (5.2, 64.9), ("CRS", None), (0, 67.0)]); flames(F.P(1.8, 4.9, 64.9), F.P(58.2, 4.9, 64.9), .75, 1.0, F.N, .7)
F.box("ORN", 8.2, 51.8, 0, .3, 67.4, 71.4, "ftbse", orn("frieze", 0, 43.6))
TOPR = [(-30, -20), (-30, 0), (30, 0), (30, -20)]
sweep(TOPR, [(0, 75.0), ("WAL", None), (.7, 75.2), ("WAL", None), (.7, 76.0), ("CRS", None), (-1.2, 76.1), ("WAL", None), (-1.2, 73.0)], caps=(0, 0)); quad("ROF", (-29, 73.2, -20), (29, 73.2, -20), (29, 73.2, -1), (-29, 73.2, -1), (0, 1, 0))
for a, b in ((TOPR[0], TOPR[1]), (TOPR[2], TOPR[3])): Edge(a, b).face("WAL", 0, 20, 0, 55, 75.0)

mir = lambda P: [(-u, v) for u, v in P][::-1]      # flanks: a small step and a tall chamfered pier each side
S1, S2 = [(-49.5, -20), (-49.5, -14.5), (-47.2, -12.2), (-44.0, -12.2)], [(-45.9, -20), (-45.9, -11.4), (-42.5, -8), (-30, -8)]
for m in (False, True):
    p1, p2 = (mir(S1), mir(S2)) if m else (S1, S2)
    for prof in (C.FOOT, C.PETAL, C.FRIEZE): sweep(p1, prof)
    for prof in (C.FOOT, C.PETAL, C.CROWN): sweep(p2, prof)
    for p, q in list(zip(p1, p1[1:])): blank(Edge(p, q))
    for p, q in zip(p2, p2[1:]):
        e = Edge(p, q); c = e.L / 2
        if e.L > 12:
            c += -1.0 if m else 1.0; ground(e, 0, e.L, (c - 2.4, c + 2.4, 4.4, 11.0)); H = [(c - 1.7, c + 1.7, 23.0, 44.4)]; e.column("WAL", 0, e.L, 0, 17.6, 55.8, H + [(c - 1.7, c + 1.7, 52.0, 55.3)])
            e.reveal(H[0], 0, -.35); e.face("PAN", c - 1.7, c + 1.7, -.35, 23.0, 44.4, pan("scr")); g = (c - 1.7, c + 1.7, 52.0, 55.3); e.reveal(g, 0, -.35); e.face("PAN", g[0], g[1], -.35, g[2], g[3], pan("grl"))
        else:
            blank(e)
            if 4 < e.L < 6: e.box("PAN", c - .95, c + .95, 0, .12, 23.0, 44.4, "f", pan("scr"))
    for s in ((1, -1) if m else (-1, 1))[:1]: naga(s * 25.6, .6, 22.0)

# behind the front: the hall's mass, its flat roofs, four small towers, the wide tiers
for (hu, v0, v1, y0, y1) in ((45.5, -18.5, -72, 60, 75.2), (49.4, -20, -92, 0, 60.6)):
    P = [(-hu, v1), (-hu, v0), (hu, v0), (hu, v1)]; sweep(P, [(0, y0), ("WAL", None), (0, y1 - 1), ("WAL", None), (.4, y1 - .9), ("ORN", "slab"), (.4, y1 + .6), ("CRS", None), (-.8, y1 + .65), ("WAL", None), (-.8, y1 - .4)], True); quad("CRS", (-hu + .5, y1 - .2, v1 + .5), (hu - .5, y1 - .2, v1 + .5), (hu - .5, y1 - .2, v0 - .5), (-hu + .5, y1 - .2, v0 - .5), (0, 1, 0), None, .8)
for u in (-39.2, 39.2):
    for v in (-26.5, -64): tower((u, v), 6.0, 75.9, 80.0, [(7.6, 81.2), (5.4, 85.6), (3.6, 89.2)], (91.4, 2.0, 15.6), 1.05, (.75, 1.6, 2.6))
hall_roof(); lathe("CRS", (0, -21), [(.22, 73), (.22, 112), (0, 112.4)], 6)                      # the bare pole
T3 = [(9.5, 72.2), (7.0, 76.8), (4.9, 80.8)]
for c in ((-190.2, -225), (-190.2, -78.2), (-132.5, -26.5), (128.0, -26.5), (150.2, -47.4), (150.2, -207.5)): tower(c, 7.9, 60.2, 70.6, T3, (83.9, 2.8, 17.4), 1.15, (1.2, 2.2, 4.4))

# the porch: a drive under a terrace, three openings to the road, one at each side
for s in (-1, 1): SB = [(s * 53.4 - 4, -40), (s * 53.4 - 4, -25), (s * 53.4 + 4, -25), (s * 53.4 + 4, -40)]; sweep(SB, [(0, 60), ("WAL", None), (0, 65.6), ("CRS", None), (.2, 65.7), ("WAL", None), (.2, 66.1), ("CRS", None), (-3.9, 66.2)], True)
TP = [(-27.2, .02), (-27.2, 19), (27.2, 19), (27.2, .02)]
sweep(TP, [(0, 13.9), ("WAL", None), (0, 16.2), ("WAL", None), (.4, 16.3), ("ORN", "petal"), (.4, 19.3), ("WAL", None), (.9, 19.45), ("WAL", None), (.9, 19.9), ("WAL", None), (0, 20.1), ("WAL", None), (0, 23.2), ("CRS", None), (-1.3, 23.25), ("WAL", None), (-1.3, 20.7)], caps=(0, 0))
quad("CRS", (-25.9, 20.72, .05), (25.9, 20.72, .05), (25.9, 20.72, 17.7), (-25.9, 20.72, 17.7), (0, 1, 0)); quad("WAL", (-27.2, 13.9, .05), (27.2, 13.9, .05), (27.2, 13.9, 19), (-27.2, 13.9, 19), (0, -1, 0), None, .5)
def post(a, b, c, d):
    P = [(a, c), (a, d), (b, d), (b, c)]; sweep(P, [(.3, -6), ("ORN", "plinth"), (.3, 2.8), ("WAL", None), (0, 3.2), ("WAL", None), (0, 13.9)], True)
for a, b in ((-27.2, -22.8), (-11.6, -7.2), (7.2, 11.6), (22.8, 27.2)): post(a, b, 15.2, 19); SOL = None
for s in (-1, 1): a, b = sorted((s * 27.2, s * 24.2)); post(a, b, .3, 3.6)
TF = Edge((-28.6, 19), (28.6, 19))
for a, b in ((5.8, 17.0), (21.4, 35.8), (40.2, 51.4)): TF.box("ORN", a - .8, b + .8, 0, .5, 13.95, 15.2, "ftbse", orn("hood", a, b))
for a, b in ((-23, -11.6), (-7.2, 7.2), (11.6, 23)): e = Edge((a, 0), (b, 0)); room(e, "door", .3, e.L - .3, .3, -.4, 12.2, 1.0); e.box("WAL", 0, e.L, 0, .5, 12.2, 13.2, "ftbse")
peacock(0, 18.3, 23.3)

# ---------------------------------------------------------------- roofs of the ring and the courtyard
yo, yr = 60.6, 71.0; OU = [(-49.0, -21), (-138.7, -21), (-194.5, -71.9), (-194.5, -248.5), (155, -248.5), (155, -39), (136.5, -21), (49.0, -21)]
RI = [(-63, -45.5), (-133, -45.5), (-172, -80), (-172, -230), (132.5, -230), (132.5, -45.5), (132.5, -45.5), (63, -45.5)]
IN = [(-49.0, -71.5), (-144.5, -71.5), (-144.5, -71.5), (-144.5, -209.5), (105.5, -209.5), (105.5, -71.5), (105.5, -71.5), (49.0, -71.5)]
def pane(a, b, r, q, up):
    A_, B_ = np.array(a, float), np.array(b, float); l = np.linalg.norm(B_ - A_)
    if l < 1: tri("ROF", (a[0], yo, a[1]), (r[0], yr, r[1]), (q[0], yr, q[1]), (0, 1, 0)); return
    u = (B_ - A_) / l; n = np.array([-u[1], u[0]]); X = lambda p: ((np.array(p) - A_) @ u / 12, -abs((np.array(p) - A_) @ n) * 1.09 / 12)
    quad("ROF", (a[0], yo, a[1]), (b[0], yo, b[1]), (q[0], yr, q[1]), (r[0], yr, r[1]), (0, 1, 0), [X(a), X(b), X(q), X(r)])
for i in range(7): pane(OU[i], OU[i + 1], RI[i], RI[i + 1], 1); pane(IN[i], IN[i + 1], RI[i], RI[i + 1], 1)
for i in (0, 7): tri("ROF", (OU[i][0], yo, OU[i][1]), (IN[i][0], yo, IN[i][1]), (RI[i][0], yr, RI[i][1]), (-1 if i else 1, 1, 0))
ATT = [(153.5, -217), (153.5, -247), (-193.5, -247), (-193.5, -237)]
sweep(ATT, [(0, 47.2), ("WAL", None), (0, 60.2), ("CRS", None), (1.6, 60.3), ("ORN", "slab"), (1.6, 61.1), ("CRS", None), (-3, 61.9)], caps=(0, 0)); e = Edge(ATT[1], ATT[2])
for i in range(20): x = (i + .5) * e.L / 20; room(e, "lg0", x - 2.4, x + 2.4, .1, 50, 55.2, .1); e.box("WAL", x - 3.2, x + 3.2, 0, .5, 55.3, 56.1, "ftb")
for q in (((158, 47.35, -254), (-198, 47.35, -254), (-198, 47.35, -247), (158, 47.35, -247)), ((158, 47.35, -254), (158, 47.35, -218), (153.5, 47.35, -218), (153.5, 47.35, -254)), ((-198, 47.35, -254), (-198, 47.35, -236), (-193.5, 47.35, -236), (-193.5, 47.35, -254))): quad("CRS", *q, (0, 1, 0), None, .8) if q[2][0] != 153.5 and q[2][0] != -193.5 else quad("CRS", *[(p[0], 47.45, p[2]) for p in q], (0, 1, 0), None, .8)
Edge((158.5, -218.1), (148, -218.1)).face("WAL", 0, 10.5, 0, 47.4, 62.0); Edge((-188, -236.1), (-198.5, -236.1)).face("WAL", 0, 10.5, 0, 47.4, 62.0)
YARD = [(-49.4, -73), (-146, -73), (-146, -208), (107, -208), (107, -73), (49.4, -73)]
for (a, b), n in zip(zip(YARD, YARD[1:]), (5, 7, 13, 7, 3)): court(Edge(a, b), n)
# [u0, u1, y0, y1, v0, v1] what stops a car: the porch posts, its lid, the middle block in front of the old box
SOLID = [(-27.2, -22.8, -6, 14, 15.2, 19), (-11.6, -7.2, -6, 14, 15.2, 19), (7.2, 11.6, -6, 14, 15.2, 19), (22.8, 27.2, -6, 14, 15.2, 19), (-27.2, 27.2, 14, 23, 0, 19), (-30, 30, -6, 76, -19, 0), (-49.5, 49.5, -6, 76, -72, -12),
         (-201, -146, -6, 62, -255, -68), (-146, 107, -6, 62, -255, -208), (107, 161, -6, 62, -255, -38), (-144, -49.5, -6, 62, -73, -18), (49.5, 141, -6, 62, -73, -18)]

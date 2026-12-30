"""inno_city30.py (31 Dec 2026): Inno City, Parami Road corner Waizayandar Road: five towers on one shopping block.

    python tools/yangon/city/inno_city30.py   -> imports/sync/landmarks/inno30/new.glb + build/famous30/towers/inno_city/place.json
Everything stands in one frame (u along Parami Road to the north-east, v inwards), origin = road corner of tower 104.
OpenStreetMap's tower outlines are traced from a leaning roof picture; three photos put the feet 100 studs south-west of them."""
import os, sys
os.environ["YANGON_SCALE"] = "1to1"
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import numpy as np
import geo
from tower_kit30 import *
import tower_panel30 as Q
from inno_spec30 import S as SPEC, F, PX, CHAR, GREY, PALE
from inno_spec30 import WHITE as PANEL

OUT = os.path.join(geo.ROOT, "build", "famous30", "towers", "inno_city")
O, U, V = np.array([38642.5, 18766.9]), np.array([.870, -.493]), np.array([-.493, -.870])
w = lambda u, v: O + U * u + V * v
t = np.load(os.path.join(geo.BUILD, "city_1to1", "terrain_P9_state.npz")); HT, OG = t["H"], t["origin"]
ground = lambda p: float(HT[int((p[0] - OG[0]) / 4), int((p[1] - OG[1]) / 4)])
G = 15.3                                   # ground y the cameras were solved with
PU, PV = (-27.5, 324.4), (-34.0, 62.7)     # the shopping block (OpenStreetMap way 1523975148, right place)
PTOP = G + 33.0
pts = [w(u, v) for u in np.linspace(PU[0], PU[1], 7) for v in PV] + [w(u, v) for u, v in ((-33, 227), (70, 164), (135, 250), (240, 188), (306, 280), (410, 217))]
FOOT = min(ground(p) for p in pts) - 3
K = Kit(41); K.lit_share, K.cool_share = .13, .32
BOXES = []
TINT = (112, 118, 120)                     # charcoal on the white wall picture


def edge(a, b, inside): return Edge(K, w(*a), w(*b), w(*inside))


def box_of(u0, u1, v0, v1, y0, y1):
    c = w((u0 + u1) / 2, (v0 + v1) / 2); BOXES.append(dict(c=[round(float(c[0]), 2), round((y0 + y1) / 2, 2), round(float(c[1]), 2)], s=[round(u1 - u0, 1), round(y1 - y0, 2), round(v1 - v0, 1)], x=[float(U[0]), float(U[1])]))


def ledge(e, u0, u1, d, y, rgb=PALE, h=.9, out=.55): e.box("WHT", u0, u1, d, d + out, y - h, y, "ftb", rgb)


def balcony(e, u, wd, y, rgb, out=2.5, rail=3.7, ac=False):
    """slab and a closed low front, as in the photos; ac = the air-con box beside it"""
    a, b = u - wd / 2, u + wd / 2
    e.box("WHT", a, b, 0, out, y - .7, y, "fbse", PALE if rgb[0] > 150 else (112, 117, 118))
    e.box("WHT", a, b, 0, out, y + .02, y + rail, "ftse", rgb)
    if ac: e.box("WHT", b - 2.3, b - .4, out + .02, out + .5, y + .9, y + 2.7, "ftbse", (196, 200, 198))


def shallow(e, u, y):
    """the thin balconies of the short side: a slab, a low rail, a grey air-con box"""
    e.box("WHT", u - 3, u + 3, 0, 2.0, y - .5, y + .1, "ftbse", PALE); e.box("WHT", u - 2.7, u - .6, .1, 1.3, y + .12, y + 1.9, "ftse", (186, 191, 190))


def roof(cells, y, par, rgb=(203, 192, 170)):
    """cells = rectangles (u0, u1, v0, v1) in local studs that make the roof"""
    for a, b, c, d in cells: K.quad("WHT", *[(p[0], y, p[1]) for p in (w(a, c), w(b, c), w(b, d), w(a, d))], (0, 1, 0), None, rgb)


def rim(poly, y0, y1, th=1.1):
    """parapet: inner faces and the cap along a closed outline (local studs, any turn direction)"""
    from shapely.geometry import Polygon
    a = Polygon(poly).buffer(0).exterior.coords[:-1]; P = Polygon(a); n = len(a); inn = []
    for i in range(n):                                     # rectilinear outline: every corner moves th inwards on both axes
        p, q, r = np.array(a[i - 1]), np.array(a[i]), np.array(a[(i + 1) % n]); d1, d2 = np.sign(q - p), np.sign(r - q)
        ccw = P.exterior.is_ccw; s = 1 if ccw else -1
        inn.append(q + th * s * (np.array([-d1[1], d1[0]]) + np.array([-d2[1], d2[0]])))
    for i in range(n):
        j = (i + 1) % n; A, B, C, D = w(*a[i]), w(*a[j]), w(*inn[j]), w(*inn[i])
        K.quad("WHT", (A[0], y1, A[1]), (B[0], y1, B[1]), (C[0], y1, C[1]), (D[0], y1, D[1]), (0, 1, 0), None, PALE)
        m = (A + B - C - D) / 2; K.quad("GRY", (D[0], y0, D[1]), (C[0], y0, C[1]), (C[0], y1, C[1]), (D[0], y1, D[1]), (-m[0], 0, -m[1]), [(0, 0), (.5, 0), (.5, .05), (0, .05)], PANEL)


def core(u0, u1, v0, v1, y, h):
    e = edge((u0, v0), (u1, v0), (u0, v1)); e.box("GRY", 0, u1 - u0, v0 - v1, 0, y, y + h, "fkse", (236, 236, 232)); e.flat("WHT", 0, u1 - u0, v0 - v1, 0, y + h, 1, (196, 186, 166))


def joint(u, s, v0, v1, dep, y0, y1):
    """the deep charcoal joint from foot to roof: back wall and two cheeks"""
    e = edge((u + s * dep, v0), (u + s * dep, v1), (u + s * (dep + 5), v0)); e.face("GRY", 0, v1 - v0, 0, y0, y1, None, (118, 124, 127))
    for v, k in ((v0, -1), (v1, 1)):
        e = edge((u, v), (u + s * dep, v), (u, v + 5 * k)); e.face("GRY", 0, dep, 0, y0, y1, None, TINT)


exec(open(os.path.join(HERE, "inno_city30b.py"), encoding="utf-8").read())
Q.lights(K, SPEC)
extra = dict(origin=[38770, G, 18600], foot=round(FOOT, 2), ground_points=[[round(float(p[0]), 1), round(float(p[1]), 1), round(ground(p), 2)] for p in pts], boxes=BOXES)
K.write("INNO30", os.path.join(geo.ROOT, "imports", "sync", "landmarks", "inno30", "new.glb"), os.path.join(OUT, "place.json"), extra)

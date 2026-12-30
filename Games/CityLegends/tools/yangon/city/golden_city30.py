"""golden_city30.py (31 Dec 2026): Golden City, seven towers east of Yankin Road, at the place the satellite and two road photos give.

    python tools/yangon/city/golden_city30.py  -> imports/sync/landmarks/gold30/new.glb + build/famous30/towers/golden_city/place.json
Unit frame: a along its front (0 = middle), b from the front backwards. Types: "S" (south row, east pair): front block, dark joint
with balconies, slanted return, rear wing 14 studs wider; "N" (north pair): straight sides, one of them carries the name."""
import json, os, sys
os.environ["YANGON_SCALE"] = "1to1"
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import numpy as np
import geo
from tower_kit30 import *
import tower_panel30 as Q
from golden_spec30 import S as SPEC, F, PX, WALL, BAND

OUT = os.path.join(geo.ROOT, "build", "famous30", "towers", "golden_city"); sys.path.insert(0, os.path.join(OUT, "work"))
from plan import UN
D = np.array(json.load(open(os.path.join(OUT, "work", "place_shift.json"))))      # a few studs, so that every road round it stays free (work/clear.py)
d = UN["E2"]["o"] - UN["E1"]["o"]; UN["E2"]["o"] = UN["E2"]["o"] - UN["E1"]["b"] * np.dot(d, UN["E1"]["b"])      # the east pair in one line
t = np.load(os.path.join(geo.BUILD, "city_1to1", "terrain_P11_state.npz")); HT, OG = t["H"], t["origin"]
ground = lambda p: float(HT[int((p[0] - OG[0]) / 4), int((p[1] - OG[1]) / 4)])
G, TOP, N = 27.0, 359.0, 33                # ground at the middle; top of the shoulders (110.7 m up); floors
yl = lambda k: TOP - 3 - F * (k + 1)
LOW = yl(N - 1); BANDS = (5, 12, 19, 26)   # the solid band after every 7th floor
K = Kit(77); K.lit_share, K.cool_share = .13, .3
BOXES, PTS = [], []
RIM, RAILC, PAINT = (196, 180, 166), (172, 168, 164), (224, 206, 195)      # corner colours: the game multiplies them by (206, 203, 196)
STEP = [0]


def nudge(): STEP[0] = (STEP[0] + 1) % 5; return STEP[0] * .07              # no two lips in one plane


class Unit:
    def __init__(s, name): q = UN[name]; s.o, s.A, s.B, s.n = q["o"] + D, q["a"], q["b"], name
    def w(s, a, b): return s.o + s.A * a + s.B * b
    def edge(s, p, q, inside): return Edge(K, s.w(*p), s.w(*q), s.w(*inside))
    def lid(s, pts, y, rgb=(186, 176, 160)): K.quad("WHT", *[(p[0], y, p[1]) for p in (s.w(*q) for q in pts)], (0, 1, 0), None, rgb)
    def box(s, a0, a1, b0, b1, y1):
        c = s.w((a0 + a1) / 2, (b0 + b1) / 2); BOXES.append(dict(c=[round(float(c[0]), 2), round((FOOT + y1) / 2, 2), round(float(c[1]), 2)], s=[round(a1 - a0, 1), round(y1 - FOOT, 2), round(b1 - b0, 1)], x=[float(s.A[0]), float(s.A[1])]))


corners = [Unit(n).w(a, b) for n in UN for a in (-35, 35) for b in (0, 84)]
PTS = [[round(float(p[0]), 1), round(float(p[1]), 1), round(ground(p), 2)] for p in corners]
FOOT = min(p[2] for p in PTS) - 3


def wall(e, L, name, top, lip=(1, 1), n=1, cut=None, u0=0.0, lobby=True, bands=True, first=0):
    """one wall from the foot to `top`: strips on every floor, plain parapet, lobby floor, the four thin bands, the lip on top"""
    for k in range(first, N): Q.panel(K, SPEC, e, u0, 0, yl(k), F, name + (str(K.rng.randrange(n)) if n > 1 else ""), PX, cut)
    a, b = (u0 + cut[0], u0 + cut[1]) if cut else (u0, u0 + SPEC[name + ("0" if n > 1 else "")][2])
    for p, q in ((0, a), (b, L)):
        if q - p > .05: e.face("GRY", p, q, 0, LOW, yl(first) + F, None)
    finish(e, L, yl(first) + F, top, lobby, bands)


def finish(e, L, y, top, lobby=True, bands=True):
    if top - y > .05: e.face("GRY", 0, L, 0, y, top, None)
    if lobby: e.face("POD", 0, L, 0, FOOT, LOW, [(0, 1), (L / 64, 1), (L / 64, 0), (0, 0)])
    z = nudge(); e.box("WHT", 0, L, 0, .9 + z / 3, top - 1.3 - z, top - .02 - z, "ftbse", RIM)
    if bands:
        for k in BANDS: e.box("WHT", 0, L, 0, .3 + z / 3, yl(k - 1) - .5 + z, yl(k - 1) + .4 + z, "fbse", RIM)


def blank(e, L, top, y0=None): e.face("GRY", 0, L, 0, LOW if y0 is None else y0, top, None); finish(e, L, top, top)


def ear(u, a, b, y):                       # the small upturned posts on the roof edge
    e = u.edge((a - 1.6, b - 3), (a + 1.6, b - 3), (a, b)); e.box("WHT", 0, 3.2, -6, 0, y, y + 7, "fkse", PAINT); e.box("WHT", -.7, 3.9, -6.7, .7, y + 7, y + 8, "fkseb", RIM); e.flat("WHT", -.7, 3.9, -6.7, .7, y + 8, 1, RIM)


exec(open(os.path.join(HERE, "golden_city30b.py"), encoding="utf-8").read())
Q.lights(K, SPEC)
K.write("GOLD30", os.path.join(geo.ROOT, "imports", "sync", "landmarks", "gold30", "new.glb"), os.path.join(OUT, "place.json"), dict(origin=[38247, G, 27612], foot=round(FOOT, 2), ground_points=PTS, boxes=BOXES))

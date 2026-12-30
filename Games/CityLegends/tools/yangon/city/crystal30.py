"""crystal30.py (31 Dec 2026): Crystal Tower (offices) and Crystal Residences (homes) on their podium beside Junction Square.

    python tools/yangon/city/crystal30.py  -> imports/sync/landmarks/crys30/new.glb + build/famous30/towers/crystal/place.json
Frame: u from the lot's north-west corner along its north side to the east, v to the south (OpenStreetMap outline 471327872);
heights over the middle ground. Everything measured in build/famous30/towers/crystal/work/solve.py and read.py."""
import os, sys
os.environ["YANGON_SCALE"] = "1to1"
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import numpy as np
import geo
from tower_kit30 import *
import tower_panel30 as Q
from crystal_spec30 import S as SPEC, F, PX, M

OUT = os.path.join(geo.ROOT, "build", "famous30", "towers", "crystal")
A = np.array([26675.7, 30755.9]); E1 = np.array([27034.7, 30628.3]) - A; E1 /= np.linalg.norm(E1); E2 = np.array([-E1[1], E1[0]])
W = lambda u, v: A + E1 * u + E2 * v
t = np.load(os.path.join(geo.BUILD, "city_1to1", "terrain_P4_state.npz")); HT, OG = t["H"], t["origin"]
ground = lambda p: float(HT[int((p[0] - OG[0]) / 4), int((p[1] - OG[1]) / 4)])
G = 57.7
PTS = [[round(float(p[0]), 1), round(float(p[1]), 1), round(ground(p), 2)] for p in (W(u, v) for u, v in ((8, 0), (8, 60), (8, 118), (8, 190), (100, 4), (100, 190), (200, 4), (200, 190), (300, 4), (300, 98), (380, 4), (380, 98)))]
FOOT = min(p[2] for p in PTS) - 3 - G
K = Kit(30); K.lit_share, K.cool_share, K.paint_F = .15, .35, F
WH, CH, CH2, LAND = (255, 255, 252), (84, 87, 94), (62, 65, 72), (214, 208, 198)
BOXES = []


def edge(p, q, inside): return Edge(K, W(*p), W(*q), W(*inside))
def lid(pts, y, rgb, up=1): K.quad("WHT", *[(p[0], G + y, p[1]) for p in (W(*q) for q in pts)], (0, up, 0), None, rgb)
def rect(u0, u1, v0, v1): return [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
def solid(u0, u1, v0, v1, y0, y1):
    c = W((u0 + u1) / 2, (v0 + v1) / 2); BOXES.append(dict(c=[round(float(c[0]), 2), round(G + (y0 + y1) / 2, 2), round(float(c[1]), 2)], s=[round(u1 - u0, 1), round(y1 - y0, 2), round(v1 - v0, 1)], x=[float(E1[0]), float(E1[1])]))
def pod(e, u0, u1, d, y0, y1): e.face("POD", u0, u1, d, G + y0, G + y1, [(u0 / 64, 1), (u1 / 64, 1), (u1 / 64, 0), (u0 / 64, 0)])
def sides(u0, u1, v0, v1):
    m = ((u0 + u1) / 2, (v0 + v1) / 2); return [edge((u0, v0), (u1, v0), m), edge((u0, v1), (u1, v1), m), edge((u0, v0), (u0, v1), m), edge((u1, v0), (u1, v1), m)]


for f in ("crystal30_office.py", "crystal30_homes.py"): exec(open(os.path.join(HERE, f), encoding="utf-8").read())
Q.lights(K, SPEC)
o = W(200, 80)
K.write("CRYS30", os.path.join(geo.ROOT, "imports", "sync", "landmarks", "crys30", "new.glb"), os.path.join(OUT, "place.json"), dict(origin=[round(float(o[0])), G, round(float(o[1]))], foot=round(FOOT + G, 2), ground_points=PTS, boxes=BOXES))

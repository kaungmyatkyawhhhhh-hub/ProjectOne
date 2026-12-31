"""station30.py [quick]: Yangon Central Railway Station -> imports/sync/landmarks/st30/new.glb and build/famous30/station/place.json
Measured from w098, w034, c03, w022 with build/famous30/station/work/cams.py; plan: OpenStreetMap. Order: station30_cut.py (pictures), this, station30_luau.py"""
import sys
from ot30_kit import *
from station30_maps import ART, CUT
B = R + "build/famous30/station"; setup(3.1828, (36888.8, 42708.0), dict(WAL=48.0, ROF=16.0, YRD=60.0), dict(ART=ART, CUT=CUT), dict(ART=(1024, 1024), CUT=(1024, 512)))
from station30_front import *
from station30_back import *
import station30_yard as Y
for cu, s in ((-205.4, "nw"), (-63.2, "new"), (62.8, "new"), (197.4, "nes")): tower(cu, sides=s)
for q in ((-192.5, -76.0), (75.6, 184.5)): block(*q); porch(q[0], q[1] - (.5 if q[0] > 0 else 0)); flat("LIT", q[0] + 4, q[1] - 4, -46, -14, 11.86, W_, -1) if False else None
middle(); wing(-218.3, -184.6, 0, 74.6, "wse"); wing(-92.5, -50.5, 0, 40.0, "wse"); wing(50.0, 90.0, 0, 39.6, "wse"); wing(184.6, 210.4, 0, 24.2, "es")
for a, b in ((-184.6, -92.5), (90, 184.6)): top(43); bays(front(23.2, "s"), a, b, [(18, 25.5), (31, 38.5)])
top(37.2); bays(front(23.6, "s"), -50.5, 50, [(20, 25), (28, 34.5)], y1=37.2)
west(); platforms(); train(); F, low, U, yh = Y.ground(B); Y.garden(); Y.things()
M["WAL"].extend(M.pop("CRM", Mesh())); print({k: m.tris for k, m in M.items()}); M["WAL"] = split(M["WAL"], 26); M["ART"] = split(M["ART"], 60)
M["ROF"] = split(M["ROF"], 60)
if "quick" not in sys.argv: bake(B + "/work", soft=("CUT", "YRD"))
halves("WAL", ("WALA", "WALB"), lambda u, y, v: u > 0); halves("ART", ("ARTA", "ARTB"), lambda u, y, v: u > 0)
from shapely.geometry import box as bx, Point
from ot30_ground import cuts
def surf(u, v):
    d = low.distance(Point(u, v)); p = (yh((u, v)) if d > 30 else None) if F.contains(Point(u, v)) else None
    if v > 98: return -2.2
    return 0.0 if d < .1 or v > -60 else min(0.0 if p is None else p, 3.0) if d > 30 else (lambda q: q * d / 34)(max(0.0, min(yh_near(u, v), 4)))
import numpy as np
G_ = np.load(B + "/work/ground.npy").reshape(-1, 3)
def yh_near(u, v): return float(G_[np.argmin(np.hypot(G_[:, 0] - u, G_[:, 2] - v)), 1]) - Y.FLOOR
dig = cuts(F.buffer(-1), surf, Y.FLOOR) + cuts(bx(-380, -2, 211, 98), lambda u, v: 0.0, Y.FLOOR) + cuts(bx(-380, 98, 211, 114), lambda u, v: -2.2, Y.FLOOR)
n0 = lambda a, b: round(max(g.bounds[1] for g in [low.intersection(bx(k, -250, k + 10, -55)) for k in range(a, b, 10)] if not g.is_empty), 1)
clear = [[a, b, n0(a, b), 0, 60] for a, b in ((-390, -300), (-300, -200), (-200, -100), (-100, 0), (0, 80), (80, 130))] + [[-380, 211, 0, 113, 95]]
cars = [(u, v, t) for u, v, t in [(-186 + 9.5 * i, -58.5, 90) for i in range(11)] + [(78 + 9.5 * i, -58.5, 90) for i in range(3)] + [(-214 - 9 * i, -30, 90) for i in range(4)] + [(-296 - 9 * i, -34, 90) for i in range(7)] + [(-150 + 26 * i, -36, 0) for i in range(3)] + [(8 + 9.5 * i, -40, 90) for i in range(3)]]
write("ST30", R + "imports/sync/landmarks/st30", B, Y.FLOOR, tris=Y.TRIS, clear=clear, cut=dig, keep=[[-392, 211.5, -88, 116], [-392, 100, -142, -88]])
import ot30_cars; ot30_cars.write(B, cars, Y.FLOOR)

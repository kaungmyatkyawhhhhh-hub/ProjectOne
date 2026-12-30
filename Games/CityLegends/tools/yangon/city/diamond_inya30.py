"""diamond_inya30.py (31 Dec 2026): Diamond Inya Palace, Parami Road, on its OpenStreetMap outline (way 522822395).

    python tools/yangon/city/diamond_inya30.py   -> imports/sync/landmarks/dip30/new.glb + build/famous30/towers/diamond_inya/place.json
Widths, floors and the places of the white pieces are read off two road photos through solved cameras (work/cams.py).
Floor 1 = under the low roof (left bay), 9 = the open floor, 25 or 26 = lowest flat, then the podium."""
import json, math, os, sys
os.environ["YANGON_SCALE"] = "1to1"
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import numpy as np
import geo
from tower_kit30 import *

OUT = os.path.join(geo.ROOT, "build", "famous30", "towers", "diamond_inya")
way = [b for b in geo.load("buildings") if b["id"] == 522822395][0]
A, B, C, D, E_, F_ = [np.array(p) for p in geo.proj(way["p"])[:6]]
t = np.load(os.path.join(geo.BUILD, "city_1to1", "terrain_P2_state.npz")); HT, OG = t["H"], t["origin"]
ground = lambda p: float(HT[int((p[0] - OG[0]) / 4), int((p[1] - OG[1]) / 4)])
ring = [a + (b - a) * k / 8 for a, b in zip((A, B, C, D, E_, F_), (B, C, D, E_, F_, A)) for k in range(8)]
G = 53.5                                  # ground y at the middle: the cameras were solved with it
FOOT = min(ground(p) for p in ring) - 3
F, H0 = 10.33, G + 331.0                  # one floor 3.44 m; the low roof 110 m up
yf = lambda f: H0 - f * F                 # floor level of floor f
T1, POD = yf(-2), 52.0 + G                # the high roof; top of the podium
LOW = POD + .5                            # where the slots and party walls end
K = Kit(30)
CD, BC = Edge(K, C, D, (E_ + F_) / 2), Edge(K, B, C, (A + F_) / 2)
DE, AB = Edge(K, D, E_, (C + F_) / 2), Edge(K, B, A, (C + F_) / 2)
EF, FA = Edge(K, E_, F_, (C + D) / 2), Edge(K, F_, A, (B + C) / 2)

# where the white piece sits, floor by floor (dip1 for floors -1 to 12, the 2020 photo for 13 to 25)
a, b, c, d = (0, .32), (.26, .73), (.67, 1), (.03, .70)
L1 = {1: c, 2: a, 4: b, 6: a, 7: c, 10: a, 12: b, 13: c, 14: a, 18: a, 19: c, 21: b, 22: c, 23: a, 25: c}
L2 = {1: (.32, .70), 2: d, 3: (.72, 1), 5: (.72, 1), 6: d, 7: (.32, .70), 8: (.72, 1), 10: d, 11: (.72, 1), 13: (.33, .72), 14: d, 15: (.72, 1), 17: (.72, 1), 18: d, 19: (.32, .72), 20: (.72, 1), 22: (.33, .72), 23: (.72, 1), 25: d}
m, n = (.45, .74), (.45, 1)
M1 = {-1: (.70, 1), 0: (0, .28), 1: (0, .28), 2: m, 3: n, 5: n, 6: m, 7: (0, .28), 8: n, 10: m, 11: n, 13: (0, .3), 14: m, 15: n, 17: n, 18: m, 19: (0, .3), 20: n, 22: (0, .3), 23: n, 24: m}
M2 = {-1: (.3, 1), 0: (.31, .62), 1: (.33, .64), 2: (0, .62), 4: (.74, 1), 7: (.35, .65), 10: (0, .62), 12: (.74, 1), 13: (.35, .65), 14: (0, .62), 18: (0, .62), 19: (.35, .65), 21: (.74, 1), 22: (.35, .65), 25: (0, .62)}
r = (.5, .82)
R1 = {-1: (.73, 1), 0: (.5, .97), 1: (.5, .97), 2: (0, .28), 3: r, 4: (.26, .82), 5: r, 6: (0, .28), 7: (.5, .97), 8: r, 10: (0, .28), 11: r, 12: (.26, .82), 13: (.5, .97), 14: (0, .28), 15: r, 17: r, 18: (0, .28), 19: (.5, .97), 20: (.5, .97), 21: (.26, .82), 23: r, 24: (0, .28)}
mir = lambda p, k=0: {f: (1 - p[g][1], 1 - p[g][0]) for f in range(-1, 26) for g in [(f + k) if f + k < 26 else f + k - 24] if g in p}


def column(e, u0, u1, pat, top=1, last=25, holes=((.05, .6),), step=None, row=RAIL, open9=True, **kw):
    """one balcony column; floor 9 is the open floor"""
    fl = [f for f in range(top, last + 1) if f != 9 or not open9]
    K.strip(e, u0, u1, [f for f in fl if f % 3], yf, F, pat, step=step, row=row, **kw)
    K.strip(e, u0, u1, [f for f in fl if f % 3 == 0], yf, F, pat, step=.62 if step is None else None, row=RAIL2, **kw)
    if open9: K.opening(e, u0, u1, yf(9), F, holes)


def post(e, u, y0, y1, w=1.3, d0=-4.6, d1=-.45, tint=G2): e.box("GRY", u - w / 2, u + w / 2, d0, d1, y0, y1, "fse", tint)


def bay(e, u0, us, top, pats, y1, last=26, **kw):
    """columns side by side with party walls; us = right edges"""
    x = u0
    for i, (u, p) in enumerate(zip(us, pats)):
        column(e, x, u, p, top, last, holes=(((.065, .6),), ((.42, .97),))[i % 2], **kw); post(e, x if i else x + .9, LOW, y1); x = u
    post(e, x - .9, LOW, y1)


def low_floor(e, u0, u1):          # floor 26 where it is open: dark, with thick columns
    K.band(e, u0, u1, -6, yf(26) - .4, yf(25) - 1, OPEN, 60)


exec(open(os.path.join(HERE, "diamond_inya30b.py"), encoding="utf-8").read())
K.plan_lights()
extra = dict(origin=[33549, G, 20079], foot=round(FOOT, 2), roof=round(H0, 2), high=round(T1, 2),
             ground_points=[[round(p[0], 1), round(p[1], 1), round(ground(p), 2)] for p in ring[::3]], boxes=BOXES)
K.write("DIP30", os.path.join(geo.ROOT, "imports", "sync", "landmarks", "dip30", "new.glb"), os.path.join(OUT, "place.json"), extra)

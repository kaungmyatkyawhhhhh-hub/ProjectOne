"""mc31_spec.py: where everything stands (world studs). Outlines: OpenStreetMap ways 421632377, 463189671, 1529330260 as in the old build (the insides
stay, so the outlines must too). Hotel slab, stepped wing and pool deck: solved from the drone frame 30 (work/cam30b.py, 1 to 3 pixels off) and the satellite."""
import json, math, os
import numpy as np
from shapely.geometry import Polygon, LineString
from mc31_kit import ring, out
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.join(HERE, "..", "..", "..")
_m = json.load(open(os.path.join(ROOT, "build/landmarks/p1_refit/mc1_meta.json")))["footprints"]
F_ = [p[0] if isinstance(p[0][0], list) else p for p in _m]
POD, HOT, TA, TB = [ring(p) for p in F_]
Y0 = 43.36                                            # the floor of mall and lobby
L = [Y0, Y0 + 16.5, Y0 + 31.5, Y0 + 46.5, Y0 + 61.5, Y0 + 76.5]            # floor levels 0..4, roof
PLANE = lambda x, z: 40.40851827 - .010750666 * (x - 34875) - .01052687 * (z - 27468.75)      # the paving
H0, H1, H2 = (34781.25, 27681.6), (34687.5, 27725.4), (34650., 27952.)
near = lambda R, p: min(R, key=lambda q: math.dist(p, q))
H0, H1, H2 = near(HOT, H0), near(HOT, H1), near(HOT, H2)
west = lambda z: H1[0] + (H2[0] - H1[0]) * (z - H1[1]) / (H2[1] - H1[1])                        # hotel front line
_t = Polygon(HOT)
_cut2 = Polygon([(west(27897) - 9, 27897 - 1.5), (34688, 27940), (34709, 27935), (34818, 27891), (34850, 27880), (34850, 28000), (34600, 28000), (34600, 27897)])
HOT2 = _t.difference(_cut2.buffer(.01))                # second floor: the planted corner in the south is cut off
A0, A1, A2, A3 = (34719., 27733.), (34687., 27757.), (34675.5, 27827.), (34697., 27873.)
H1b = (34726., H1[1] + (34726. - H1[0]) * (H0[1] - H1[1]) / (H0[0] - H1[0]))
_e = [p for p in HOT if p[0] > 34818 or (p[0] > 34790 and p[1] < 27700)]
HOT3 = Polygon([H1b, A0, A1, A2, A3, (34716, 27930), (34817, 27889), (34845, 27884), (34845, 27834), (34880, 27832), (34924, 27626), (34795, 27607), H0]).intersection(_t)
_p = Polygon(POD)
E1 = (34912.1, 27682.)                                # mall height ends here on the east side, at H0 on the west side
_n = [(34695, 27501), (34671, 27495.5), W_ := near(POD, (34705, 27228)), near(POD, (34734, 27231)), near(POD, (34742, 27230)), near(POD, (34766, 27218)), near(POD, (34805, 27206)), near(POD, (34838, 27181)), near(POD, (34985, 27314)),
      near(POD, (35156, 27458)), near(POD, (35051, 27590)), near(POD, (34991, 27583)), near(POD, (34960, 27601)), near(POD, (34929, 27597)), E1, near(HOT, (34882, 27833)), near(HOT, (34852, 27831)), near(HOT, (34852, 27850)), near(HOT, (34841, 27850))]
_n[0], _n[1] = near(POD, _n[0]), near(POD, _n[1]); _z = [H0, near(POD, (34808, 27539)), near(POD, (34694, 27521))]
B1, B2 = (34844.1, 27882.), (west(27905), 27905.)
# (the game's back lane runs under the real corner (34846, 27901): cut off, roads win)
C1, C2 = (34840., 27886.5), (34806., 27916.5)
S1 = ring(_n + [B1, C1, C2, near(HOT, (34698, 27961)), H2, B2, H1, H1b] + _z)
S2 = ring(_n + [B1, (34818, 27891), (34716, 27932.2), (34709, 27935), (34688, 27940), B2, H1, H1b] + _z)
S3 = ring(_n + [B1, (34818, 27891), (34716, 27932.2), A3, A2, A1, A0, H1b] + _z)
def low(p, q):
    """does this edge of the outline belong to the hotel (lower than the mall)?"""
    return (p[1] + q[1]) / 2 > 27682 or (min(p[1], q[1]) > 27681 and max(p[1], q[1]) > 27700)
TC = ring([(34795.5, 27689.7), (34853, 27688.7), (34829, 27857), (34800, 27852.5), (34801.5, 27841.6), (34772.5, 27841.6)])   # hotel slab
K1, K2 = np.array((34684., 27875.)), np.array((34705., 27935.)); WU = np.array((.949, -.316))
WEND = [(34774.5, 27843.), (34799., 27853.), (34817., 27888.)]
WING = ring([tuple(K1)] + WEND + [tuple(K2)])
_way = json.load(open(os.path.join(ROOT, "build/plan/mplaza_osm.json")))["1529330260"]["xz"]
_w = Polygon([(34875 + 1.875 * (x - 32600), 27468.75 + 1.875 * (z + 1350)) for x, z in _way]).buffer(0)
_l = _w.difference(Polygon(TA).buffer(-.5)).difference(Polygon(TB).buffer(-.5)).intersection(_p.buffer(-1)); _l = _l if _l.geom_type == "Polygon" else max(_l.geoms, key=lambda s: s.area)
_l = _l.buffer(-6, join_style=2).buffer(6, join_style=2).simplify(3); _l = max(getattr(_l, 'geoms', [_l]), key=lambda s: s.area)
LINK = ring(_l.exterior.coords[:-1])
TB = [p for p in TB if not (p[1] < 27460 and 34725 < p[0] < 34935)]            # OSM bows the north side out; photo 01 shows it straight
HALL = ring([(34875 + 1.875 * x, 27468.75 - 1.875 * y) for x, y in json.load(open(os.path.join(ROOT, "build/landmarks/myanmar_centre/layout_fit_1to1.json")))["whiteroof"]])
# the corner front: the podium's edges between its two street corners
CW, CE = near(POD, (34705, 27228)), near(POD, (34838, 27181))
_i, _j = POD.index(CW), POD.index(CE); CH = POD[_i:_j + 1] if _i < _j else (POD[_i:] + POD[:_j + 1])
CHL = LineString(CH); MID = CHL.length / 2
def corner(s, d=0.):
    """point s studs from the middle of the corner front (+ = east), d studs out of it, on its smooth line"""
    a, b = [np.array(CHL.interpolate(min(max(MID + s + t, 0), CHL.length)).coords[0]) for t in (-9, 9)]; p = np.array(CHL.interpolate(MID + s).coords[0]); n = out(a, b); return p + n * d, n
W0, W1 = near(POD, (34705, 27228)), near(POD, (34671, 27496))                  # the west front on Kabar Aye Pagoda Road
WM = (np.array(W0) + W1) / 2; WN = out(W1, W0); WT = (np.array(W1) - W0) / math.dist(W0, W1)       # middle, outward, southward
PC = np.array((34735., 27139.)); PF = np.array((-.392, -.92))                                     # round platform, facing the junction
if __name__ == "__main__":
    for n in ("POD", "HOT", "S1", "S2", "S3", "TA", "TB", "TC", "WING", "LINK", "HALL", "CH"): print(n, len(globals()[n]), [tuple(round(c) for c in p) for p in globals()[n]])
    print("corner", CHL.length, corner(0), corner(-60), corner(60), "west", WM, WN, WT)

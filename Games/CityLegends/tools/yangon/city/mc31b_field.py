"""mc31b_field.py (round 2, 31 Dec 2026): one stone floor from the road to the hotel. Reads the game's ground (work/hm.npz), closes its open slots,
lies just over the old drive, lane and loose kerbs. F(x, z) = its height, REGION = where it lies, ISL = the kerbed islands, boxes() = what carries a wheel."""
import math, os
import numpy as np, cv2, shapely
from shapely.geometry import Polygon, Point, LineString
import mc31_spec as S
import pickle
CACHE = os.path.join(S.ROOT, "build/swarm31/plaza_melia/work/field.pkl")
d = np.load(os.path.join(S.ROOT, "build/swarm31/plaza_melia/work/hm.npz")); H, K = d["H"].astype(float), d["K"].copy()
X0, Z0, Q = 34560, 27020, 2                                              # two cells a stud
NZ, NX = H.shape; zz, xx = np.mgrid[0:NZ, 0:NX]; xx = X0 + (xx + .5) / Q; zz = Z0 + (zz + .5) / Q
PL = S.PLANE(xx, zz); line = lambda *p: np.interp(zz, [q[1] for q in p], [q[0] for q in p])
ZA, ZB = 27538., 27946.                                                  # from the mall's drive to the hotel's south end
split = line((34602.5, 27770), (34602, 27816), (34605, 27830), (34601, 27870), (34598, 27946))
inner = (K == 1) & (xx < 34655) & (xx > split) & (zz > 27770) & (zz < 27990)            # the asphalt lane in front of the hotel: gets the stone floor too
main = (K == 1) & ~inner & ((xx < 34655) | (zz < 27400) | (zz > 27700))
def comp(m, *pts):
    n, L = cv2.connectedComponents(m.astype(np.uint8), connectivity=8); ids = {L[int((z - Z0) * Q), int((x - X0) * Q)] for x, z in pts} - {0}; return np.isin(L, list(ids))
pav = (K == 2) & ((zz < 27640) | (xx < line((34624, 27640), (34616, 27690), (34611, 27742), (34606, 27774), (34602, 27779), (34590, 27800), (34570, 27946))))      # free pavement
built = shapely.contains_xy(Polygon(S.S1).buffer(.3), xx, zz)
down = (K == 4) & (H < PL - .14)                                         # the three ramps into the basement
land = ~main & ~pav & ~built & ~down & (zz > ZA) & (zz < ZB) & (xx < 34800)
land = comp(land & ((xx > split - 8) | (zz < 27800)), (34650, 27650))
# west edge of the site: nothing beyond the last road or pavement cell
first = np.where((main | pav).any(1), NX - 1 - np.argmax((main | pav)[:, ::-1] & (xx[:, ::-1] < line((34632, 27538), (34616, 27700), (34606, 27778), (34603, 27810), (34600, 27946))[:, ::-1]), 1), 0)
land &= np.arange(NX)[None] > first[:, None]
hole = land & (K == 0)                                                   # open slots


def fill(h, known, m, n=900):
    """soap skin over m between the known heights round it"""
    r = np.where(m.any(1))[0]; c = np.where(m.any(0))[0]; a, b, e, f = max(r[0] - 2, 0), r[-1] + 3, max(c[0] - 2, 0), c[-1] + 3; k, q, v = known[a:b, e:f], m[a:b, e:f], h[a:b, e:f].copy(); v[~k] = v[k].mean(); w = (k | q).astype(float)
    ker = np.array([[0, 1, 0], [1, 0, 1], [0, 1, 0]], float); den = np.maximum(cv2.filter2D(w, -1, ker, borderType=0), 1)
    for _ in range(n): v = np.where(q, cv2.filter2D(v * w, -1, ker, borderType=0) / den, v)
    o = h.copy(); o[a:b, e:f][q] = v[q]; return o


B = fill(H, (K > 0) & (H > 0) & ~built, hole)
def rows(z0, z1, west, east):
    z = np.arange(z0, z1 + .1, 3.); return Polygon([(west(t), t) for t in z] + [(east(t), t) for t in z[::-1]])
def cell(m, z): return m[int((z - Z0) * Q)]
def lane(z): c = np.where(cell(inner, min(z, 27940)))[0]; g = np.where(np.diff(c) > 3)[0]; c = c[g[-1] + 1:] if len(g) else c; return X0 + c[0] / Q, X0 + (c[-1] + 1) / Q
def slip(z): c = np.where(cell(main & (xx < split), z))[0]; return X0 + (c[-1] + 1) / Q
big = lambda p: max(getattr(p, "geoms", [p]), key=lambda s: s.area)
soft = lambda p, r=2.5: big(p.buffer(-r).buffer(r).simplify(.25))
STEP = (27773.5, 27808.5)                                                # the lobby's steps stay free
ISL = {
    "garden": soft(rows(27819, 27950, lambda z: lane(z)[1] - .1, lambda z: S.west(z) - .9), 5),
    "strip": soft(rows(27803, 27950, lambda z: max(slip(z) + .1, S.west(z) - 90), lambda z: min(lane(z)[0] + .1, np.interp(z, [27803, 27830, 27832], [34613.2, 34612.6, 34700]))), 1.2),
    "pond": soft(Polygon([(34655.8, 27712), (34660, 27700), (34668, 27695.5), (34676, 27698), (34684.6, 27722), (34685, 27728), (S.west(27766) - 1, 27766), (34650.4, 27766), (34653, 27740)]), 4)}
INS = np.zeros(K.shape, bool)
for p in ISL.values(): INS |= shapely.contains_xy(p.buffer(-.4), xx, zz)
E = B + np.where(hole, .03, .13); src = land & ~hole & ~INS & (zz > 27640)
F_ = np.where(land, E, -1e9); G = np.where(src, E, -1e9)                 # a lump goes, a slope stays: no steeper than 7 in 100 over the old kerbs
for _ in range(60):
    p = np.pad(G, 1, constant_values=-1e9); s = .035
    G = np.maximum.reduce([G, p[1:-1, 2:] - s, p[1:-1, :-2] - s, p[2:, 1:-1] - s, p[:-2, 1:-1] - s])
F_ = np.where(land & (~hole | (zz > 27640)), np.maximum(E, G), F_); near = land & (zz > 27640)
LIP = 3.                                                                 # the hotel's mouth: the stone runs this far into the gutter, no step
lip = main & (xx < split) & (zz > 27780) & (zz < 27798.5) & (xx > np.array([X0 + (first[j] + 1) / Q - LIP for j in range(NZ)])[:, None]) & (np.arange(NX)[None] <= first[:, None])
F_ = np.where(lip, H + .05, F_); smooth = lip | (near & (xx < 34612) & (zz > 27780) & (zz < 27798.5) & ~INS)
t = np.clip((xx - np.array([X0 + (first[j] + 1) / Q - LIP for j in range(NZ)])[:, None]) / 5.5, 0, 1); edge = np.where((main & (np.arange(NX)[None] == (first - int(LIP * Q))[:, None])), H, 0).max(1)[:, None] + .05
rise = np.where(land, F_, -1e9); inx = np.clip(first + 1 + 5, 0, NX - 1); inside = rise[np.arange(NZ), inx][:, None]
F_ = np.where(smooth & (t < 1), np.maximum(edge + (inside - edge) * t, np.where(land, E, H + .05)), F_); land = land | lip
_v = np.where(land, F_, 0.); _w = land.astype(float)
for _ in range(14): _v, _w = [np.where(land, a, b) for a, b in ((_v, cv2.blur(_v, (5, 5))), (_w, cv2.blur(_w, (5, 5))))]     # heights go on past the edge
FF = np.where(land, F_, np.where(_w > 1e-6, _v / np.maximum(_w, 1e-6), PL + .07))

land = land | ((K == 0) & ~built & (cv2.dilate(land.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0))       # no hair-wide slot at the road's edge


def F(x, z):
    """height of the floor (site paving + .07 where it does not lie)"""
    u, v = np.clip((np.asarray(x, float) - X0) * Q - .5, 0, NX - 2), np.clip((np.asarray(z, float) - Z0) * Q - .5, 0, NZ - 2); i, j = u.astype(int), v.astype(int); a, b = u - i, v - j
    return FF[j, i] * (1 - a) * (1 - b) + FF[j, i + 1] * a * (1 - b) + FF[j + 1, i] * (1 - a) * b + FF[j + 1, i + 1] * a * b


def poly(m):
    c, h = cv2.findContours(cv2.resize(m.astype(np.uint8), None, fx=2, fy=2, interpolation=0), cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE); f = lambda q: Polygon([(X0 + (p[0][0] + .5) / 4, Z0 + (p[0][1] + .5) / 4) for p in q]).buffer(0)
    o = shapely.union_all([f(q) for q, k in zip(c, h[0]) if k[3] < 0 and len(q) > 8]); return o.difference(shapely.union_all([f(q) for q, k in zip(c, h[0]) if k[3] >= 0 and len(q) > 8]))
REGION = big(poly(land).buffer(.15, join_style=2).simplify(.3))
FLOOR = REGION.difference(shapely.union_all([p.buffer(-.45) for p in ISL.values()]))
if __name__ == "__main__":
    print("land", land.sum() / 4, "hole", hole.sum() / 4, "lip", lip.sum() / 4, "above old:", np.percentile((F_ - H)[land & ~hole & ~INS], [1, 50, 90, 99, 100]).round(2)); print({k: (round(p.area), [round(v) for v in p.bounds]) for k, p in ISL.items()}, REGION.area, len(REGION.interiors))
    C = np.array([(30, 60, 30), (110, 110, 118), (205, 120, 110), (225, 215, 190), (150, 150, 210)], np.uint8)[K]; C[land] = (C[land] * .5 + np.stack([np.clip((F_ - PL)[land] * 100, 0, 255)] * 3, 1) * .5).astype(np.uint8); C[hole] = (255, 0, 255); C[lip] = (0, 255, 255); C[INS] = C[INS] // 2 + np.array((0, 110, 0), np.uint8)
    im = C[int((ZA - Z0 - 10) * Q):int((ZB - Z0 + 40) * Q), 0:460]; cv2.imwrite(os.path.join(S.ROOT, "build/swarm31/plaza_melia/work/field.png"), cv2.resize(im, None, fx=2, fy=2, interpolation=0)[:, :, ::-1])
    pickle.dump(dict(FF=FF, REGION=REGION, FLOOR=FLOOR, ISL=ISL, land=land, F_=F_, INS=INS, hole=hole, base=np.where(K > 0, H, -1e9)), open(CACHE, "wb"))

# claws v3 prep (system Python): from sheet/regions_v3.json -> sheet/claw_loops.json
#   loops: prisms (px outline + per-vertex thickness): plate, spikes (everything of the spine outside the tube), mount, blade, core, rim
#   tube: the bar's centreline (px) + radius per point (distance transform) -> faceted hex tube in Blender; rings = hex collars
import json, numpy as np, cv2
from shapely.geometry import Polygon, LineString, Point, box
from shapely.ops import unary_union
R = json.load(open("sheet/regions_v3.json"))
inner, outer, tip = LineString(R["inner"]), LineString(R["outer"]), Point(R["tip"])
def bladeT(p, add=0.0):
    q = Point(p); di, do = q.distance(inner), q.distance(outer)
    back = di / (di + do + 1e-6)
    taper = min(1.0, q.distance(tip) / 320.0) ** 0.75
    return 22 * taper * (0.3 + 0.7 * back) + add
spine = Polygon(R["spine"]).buffer(0)
mount = Polygon(R["mount"]).buffer(0)
# centreline: per column the max of the distance transform (the bar runs left -> right, rising)
m = np.zeros((832, 1248), np.uint8); cv2.fillPoly(m, [np.array(R["spine"], np.int32)], 255)
for r in R["rings"]: cv2.fillPoly(m, [np.array(r, np.int32)], 255)
dt = cv2.distanceTransform(m, cv2.DIST_L2, 5)
cl = []
for x in range(250, 752, 6):
    col = dt[:, x]; y = int(np.argmax(col)); cl.append((x, y, float(col[y])))
cl = np.array(cl, float)
k = 7; ker = np.ones(k) / k
ys = np.convolve(np.pad(cl[:, 1], k // 2, mode="edge"), ker, "valid")
rs = np.minimum(np.convolve(np.pad(cl[:, 2], k // 2, mode="edge"), ker, "valid"), 26)
pts = np.c_[cl[:, 0], ys]
keep = LineString(pts).simplify(4.0).coords
idx = [int(np.argmin(np.hypot(*(pts - np.array(c)).T))) for c in keep]
tube = [[float(pts[i][0]), float(pts[i][1]), float(max(14.0, rs[i] * 1.05))] for i in idx]
tube[0][0] -= 30  # start inside the root plate
tube2d = unary_union([LineString([tube[i][:2], tube[i + 1][:2]]).buffer((tube[i][2] + tube[i + 1][2]) / 2, cap_style=2) for i in range(len(tube) - 1)])
plate = spine.intersection(box(0, 0, 252, 832)).buffer(0)
if plate.geom_type == "MultiPolygon": plate = max(plate.geoms, key=lambda g: g.area)
rest = spine.difference(plate.buffer(1.5)).difference(tube2d.buffer(3.5)).difference(mount.buffer(1.0))
spikes = [g for g in (rest.geoms if hasattr(rest, "geoms") else [rest]) if g.area > 90 and g.buffer(-3).area > 30]
CLs = LineString([t[:2] for t in tube])
def sticks_out(g):
    # how far the piece reaches past the tube surface (centreline distance minus the local radius)
    best = 0
    for x, y in g.exterior.coords:
        q = Point(x, y); s_ = CLs.project(q)
        rr = float(np.interp(s_, [CLs.project(Point(t[:2])) for t in tube], [t[2] for t in tube]))
        best = max(best, q.distance(CLs) - rr)
    return best
spikes = [g.buffer(2.5, join_style=2) for g in spikes if sticks_out(g) > 12]  # real thorns only, rooted into the tube
rings = []
CL = LineString([t[:2] for t in tube])
for r in R["rings"]:
    c = Polygon(r).centroid; s = CL.project(c)
    q = CL.interpolate(s); q2 = CL.interpolate(min(CL.length, s + 2))
    rr = float(np.interp(s, [CL.project(Point(t[:2])) for t in tube], [t[2] for t in tube]))
    w = min(Polygon(r).minimum_rotated_rectangle.exterior.length / 2 - 2 * rr, 18)
    rings.append({"at": [q.x, q.y], "dir": [q2.x - q.x, q2.y - q.y], "r": rr + 4.5, "len": max(10.0, w)})
L = {}
def put(name, poly, tf, tol):
    poly = poly.simplify(tol)
    L[name] = [[p[0], p[1], tf(p)] for p in list(poly.exterior.coords)[:-1]]
put("NSC_Plate_crimson", plate, lambda p: 22, 2.5)
for i, s in enumerate(spikes): put(f"NSC_Spike{i}_crimson", s, lambda p: 10, 2.0)
L["NSC_Mount_dkgold"] = [[p[0], p[1], 34] for p in R["mount"]]
L["NSC_Blade_gold"] = [[p[0], p[1], bladeT(p)] for p in R["blade"]]
L["NSC_Core_white"] = [[p[0], p[1], bladeT(p, 5)] for p in R["core"]]
L["NSC_Rim_rim"] = [[p[0], p[1], bladeT(p, 5)] for p in R["rim"]]
json.dump({"loops": L, "tube": tube, "rings": rings}, open("sheet/claw_loops.json", "w"))
print("tube pts", len(tube), [round(t[2], 1) for t in tube], "spikes", len(spikes), {k: len(v) for k, v in L.items()})

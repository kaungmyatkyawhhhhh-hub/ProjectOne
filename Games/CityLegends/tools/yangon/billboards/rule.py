"""rule.py: the ONE placement rule for roadside billboards, offline (the same numbers as BOARD_RULE in
src/client/YangonRoadside.lua, which asks the real map with rays).
A board of size k at (x, z), facing `f` (unit, flat; the printed face looks along f) may stand when
  1. its whole shadow on the ground (panel, catwalk and lamps) with SPARE studs more all round lies on no carriageway,
     roundabout, driveway, flyover deck or ramp (under, over or on: heights don't matter, a hit is a hit);
  2. no lane's middle line is nearer than HALF_LANE + LANE_GAP studs to that shadow;
  3. it is outside every signalled junction (radius + 18) so it never stands before a signal;
  4. no building shell within WALL studs of the shadow or DOOR studs of the post;
  5. no tree crown over the shadow, or over more than a tenth of the VIEW studs in front of the printed face;
  6. (P1, whose street layer has its own poles and wires) none of those pieces within 3 studs, no wire across it."""
import glob, json, math, os
import numpy as np
from shapely.geometry import Polygon, LineString, Point
from shapely.strtree import STRtree

SPARE, HALF_LANE, LANE_GAP, WALL, DOOR, VIEW = 3.0, 6.0, 6.0, 2.0, 9.0, 60.0
SIZES = {"L": (36.8, 5.2, 5.2), "S": (24.8, 5.2, 2.6)}  # panel width, reach in front of the post, reach behind it
OLD = (18.0, 1.2, 1.2)


def rect(x, z, fx, fz, size, spare=0.0):
    w, a, b = size
    rx, rz = -fz, fx
    hw = w / 2 + spare
    return Polygon([(x + rx * s * hw + fx * d, z + rz * s * hw + fz * d) for s, d in ((-1, a + spare), (1, a + spare), (1, -b - spare), (-1, -b - spare))])


class Rule:
    def __init__(self, G, roads, lanes_txt, signals_txt):
        self.R = roads
        self.lanes, self.lane_info, segs, self.seg_lane = [], [], [], []
        for l in open(lanes_txt, encoding="utf-8"):
            road, way, lane, kind, pts = l.rstrip("\n").split("|")
            p = np.array(pts.split(), float).reshape(-1, 3)
            self.lanes.append(p); self.lane_info.append((road, int(way), int(lane), kind))
            for i in range(0, len(p) - 1, 6):
                q = p[i:i + 7]
                if len(q) >= 2:
                    segs.append(LineString(q[:, [0, 2]])); self.seg_lane.append(len(self.lanes) - 1)
        self.segs, self.stree = segs, STRtree(segs)
        self.sig = np.array([[float(v) for v in l.split()[1:]] for l in open(signals_txt)])
        polys = []
        for f in glob.glob(os.path.join(G, "build/city_1to1/buildings_P*/Shell_*.txt")):
            if "OLDX" in f or "before" in f:
                continue
            for l in open(f):
                t = l.split()
                if t and t[0] == "S":
                    x, y, z, sx, sy, sz, yaw = map(float, t[2:9])
                    c, s = math.cos(yaw), math.sin(yaw)
                    polys.append(Polygon([(x + a * sx / 2 * c + b * sz / 2 * s, z - a * sx / 2 * s + b * sz / 2 * c) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]))
        self.b, self.btree = polys, STRtree(polys)
        B = os.path.join(G, "build/city_1to1")
        self.t = [Point(t[2], t[3]).buffer(t[4] / 2, 6) for f in glob.glob(os.path.join(B, "green_P*/trees.json")) for t in json.load(open(f))]
        self.ttree = STRtree(self.t)
        d = json.load(open(os.path.join(B, "street_P1/items.json")))
        self.k = [Point(i["x"], i["z"]).buffer(3 + (7 if i["pid"] in ("busd", "lamp1", "lamp2") else 0), 4) for i in d["items"] if i["pid"] != "litter"]
        self.k += [LineString([(w["a"][0], w["a"][2]), (w["b"][0], w["b"][2])]).buffer(3) for k in ("wires", "drops") for w in d[k]]
        self.ktree = STRtree(self.k)

    def lane_dist(self, poly, r=40.0):
        d = r
        for i in self.stree.query(poly.buffer(r)):
            d = min(d, self.segs[i].distance(poly))
        return d

    def why(self, x, z, fx, fz, size, buildings=True):
        out = []
        shadow = rect(x, z, fx, fz, size)
        wide = rect(x, z, fx, fz, size, SPARE)
        h = self.R.hits(wide)
        if any(k[0] == "D" for k in h):
            out.append("deck")
        if any(k[0] == "R" for k in h):
            out.append("road")
        if self.lane_dist(shadow) < HALF_LANE + LANE_GAP:
            out.append("lane")
        if len(self.sig) and np.any(np.hypot(self.sig[:, 0] - x, self.sig[:, 2] - z) < self.sig[:, 3] + 18):
            out.append("junction")
        if buildings:
            if any(self.b[i].distance(shadow) < WALL for i in self.btree.query(shadow.buffer(WALL))) or any(self.b[i].distance(Point(x, z)) < DOOR for i in self.btree.query(Point(x, z).buffer(DOOR))):
                out.append("building")
            if len(self.ttree.query(shadow, predicate="intersects")):
                out.append("tree")
            else:
                front = rect(x, z, fx, fz, (size[0], VIEW, -size[1]))
                if sum(self.t[i].intersection(front).area for i in self.ttree.query(front, predicate="intersects")) > 0.1 * front.area:
                    out.append("tree-in-front")
            if len(self.ktree.query(shadow, predicate="intersects")):
                out.append("street-piece")
        return out

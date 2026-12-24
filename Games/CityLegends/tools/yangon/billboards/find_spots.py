"""find_spots.py <work folder with lanes.txt, signals.txt, roads.pkl>: every place beside a main road where a billboard may
stand under rule.py, plus: no tree crown in it or between it and the drivers coming up to it, no bus stop / gate at its
foot, no flyover within DECK studs. Writes all.json: [size, x, z, fx, fz, setback, score, lane road, junction distance]."""
import json, math, os, re, sys, glob, collections
import numpy as np
from shapely.geometry import Point, LineString
from shapely.strtree import STRtree
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
G = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
from roadmodel import Roads
import rule
W = sys.argv[1]
R = Roads(G, os.path.join(W, "roads.pkl"))
U = rule.Rule(G, R, os.path.join(W, "lanes.txt"), os.path.join(W, "signals.txt"))
DECK = 10.0
trees = []
for f in glob.glob(os.path.join(G, "build/city_1to1/green_P*/trees.json")):
    trees += [(t[2], t[3], t[4]) for t in json.load(open(f))]
T = np.array(trees); tg = collections.defaultdict(list)
for i, (x, z, d) in enumerate(trees):
    tg[int(x // 64), int(z // 64)].append(i)
def near_trees(x0, z0, x1, z1, pad=40):
    o = []
    for a in range(int((min(x0, x1) - pad) // 64), int((max(x0, x1) + pad) // 64) + 1):
        for b in range(int((min(z0, z1) - pad) // 64), int((max(z0, z1) + pad) // 64) + 1):
            o += tg.get((a, b), [])
    return o
data = open(os.path.join(G, "src/shared/YangonRoadsideData.lua")).read()
def pts(key):
    m = re.search(key + r' = "([^"]*)"', data)
    return [tuple(map(float, re.match(r"(-?[\d.]+),(-?[\d.]+)", p).groups())) for p in m.group(1).split()] if m else []
keep = STRtree([Point(p) for p in pts("Gates") + pts("Stops")])
decks = STRtree([p for p, i in zip(R.polys, R.info) if i[0] == "D"]); dl = [p for p, i in zip(R.polys, R.info) if i[0] == "D"]
hw = {r["name"]: (r["hw"], r["half"]) for r in json.load(open(os.path.join(G, "build/city_1to1/roads05_LP1to12/roads.json")))["roads"]}
outer = {}
for i, (road, way, lane, kind) in enumerate(U.lane_info):
    k = (road, way)
    if k not in outer or U.lane_info[outer[k]][2] < lane:
        outer[k] = i
length, out, tried = 0.0, [], 0
for (road, way), li in outer.items():
    p = U.lanes[li]; seg = np.hypot(np.diff(p[:, 0]), np.diff(p[:, 2])); L = seg.sum(); length += L
    cum = np.r_[0, np.cumsum(seg)]
    at = lambda s: (np.interp(s, cum, p[:, 0]), np.interp(s, cum, p[:, 2]), np.interp(s, cum, p[:, 1]))
    for s in np.arange(70, L - 30, 14):
        x, z, y = at(s); a = at(max(0, s - 6)); b = at(min(L, s + 6))
        d = math.hypot(b[0] - a[0], b[1] - a[1])
        if d < 1: continue
        dx, dz = (b[0] - a[0]) / d, (b[1] - a[1]) / d; rx, rz = -dz, dx
        if any(dl[i].covers(Point(x, z)) for i in decks.query(Point(x, z).buffer(1))): continue
        for size, lo in (("L", 31), ("S", 25)):
            w = rule.SIZES[size][0]
            for off in range(lo, lo + 34, 3):
                tried += 1
                px, pz = x + rx * off, z + rz * off
                sh = rule.rect(px, pz, -dx, -dz, rule.SIZES[size])
                if U.why(px, pz, -dx, -dz, rule.SIZES[size]): continue
                if any(dl[i].distance(sh) < DECK for i in decks.query(sh.buffer(DECK))): continue
                if any(True for _ in keep.query(sh.buffer(14), predicate="intersects")): continue
                nt = near_trees(px, pz, px, pz, 60)
                if any(sh.distance(Point(T[i, 0], T[i, 1])) < 0.56 * T[i, 2] + 1 for i in nt): continue
                clear = []
                for back in (50, 80, 110, 150, 200, 260):
                    if s - back < 0: break
                    ex, ez, _ = at(s - back); ln = LineString([(ex, ez), (px, pz)])
                    clear.append(all(ln.distance(Point(T[i, 0], T[i, 1])) > 0.45 * T[i, 2] for i in near_trees(ex, ez, px, pz)))
                if len(clear) < 3 or not (clear[1] and clear[2]): continue
                jd = float(np.min(np.hypot(U.sig[:, 0] - px, U.sig[:, 2] - pz)))
                sc = sum(clear) + (2 if jd < 420 else 0) - 0.04 * (off - lo) + (0.8 if size == "L" else 0)
                out.append((size, round(px, 1), round(pz, 1), round(-dx, 4), round(-dz, 4), off, round(sc, 2), road, round(jd), round(y, 1)))
                break
json.dump(out, open(os.path.join(W, "all.json"), "w"))
print("outer-lane length km", round(length / 3000, 1), "tried", tried, "allowed", len(out), collections.Counter(o[0] for o in out))

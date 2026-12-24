"""pick_spots.py <work folder> [ban.txt]: takes all.json (find_spots.py) and picks the boards the game stands: the best place
first, then the next best that is far enough from every board already picked (big roads GAP_BIG, others GAP_OTHER studs), L on
trunk / primary roads, S on the rest. Drops places near a pole, a wire, a gantry or a big landmark. ban.txt: "x z radius"
lines (places the ray check in Studio refused). Writes picked.json and picked.txt (size x z fx fz laneY road)."""
import json, math, os, sys, collections, re
import numpy as np
from shapely.geometry import LineString, Point
from shapely.strtree import STRtree
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
G = os.path.abspath(os.path.join(HERE, "..", "..", "..")); import rule
from roadmodel import Roads
W = sys.argv[1]
GAP_BIG, GAP_OTHER = 1250.0, 2000.0
KEEP = [(33107, 37198, 900), (35999, 45119, 220)]           # Shwedagon, Sule: nothing in front of them
MOVE = [("B3", 34586, 27220), ("B7", 34446, 28260), ("B10", 36117, 44100), ("B14", 36093, 44900)]  # old saved boards: the nearest allowed place first (B6 and B13 stand too close to these: they go)
BAN = [tuple(map(float, l.split()[:3])) for l in open(sys.argv[2])] if len(sys.argv) > 2 else []
hw = {}
for r in json.load(open(os.path.join(G, "build/city_1to1/roads05_LP1to12/roads.json")))["roads"]:
    hw[r["name"]] = r["hw"]
poles = {}
for l in open(os.path.join(W, "poles.txt")):
    t = l.split(); poles[int(t[0])] = (float(t[1]), float(t[3]), int(t[4]), int(t[5]))
things = []
for i, (x, z, p, c) in poles.items():
    things.append(Point(x, z).buffer(1.2))
    for q in (p, c):
        if q: things.append(LineString([(x, z), poles[q][:2]]).buffer(2.2))
for l in open(os.path.join(W, "gantries.txt")):
    x, y, z, dx, dz, reach = map(float, l.split())
    things.append(LineString([(x, z), (x + dz * reach, z - dx * reach)]).buffer(6))
T = STRtree(things)
rows = json.load(open(os.path.join(W, "all.json")))
def base(n): return re.sub(r"\s*#\d+$", "", n)
cand = []
for r in rows:
    size, x, z, fx, fz, off, sc, road, jd, y = r
    big = hw.get(road, hw.get(base(road), "")) in ("trunk", "primary")
    if size == "L" and not big: continue
    if any(math.hypot(x - a, z - b) < c for a, b, c in KEEP + BAN): continue
    sh = rule.rect(x, z, fx, fz, rule.SIZES[size], 1.5)
    if len(T.query(sh, predicate="intersects")): continue
    cand.append((sc - (2.5 if big and size == "S" else 0) + (1.5 if 120 < jd < 420 else 0) - 0.03 * max(0, off - 40), size, x, z, fx, fz, y, road, big, jd, off))
U = rule.Rule(G, Roads(G, os.path.join(W, 'roads.pkl')), os.path.join(W, 'lanes.txt'), os.path.join(W, 'signals.txt'))
cand.sort(key=lambda c: -c[0])
got = []
for n, a, b in MOVE:
    for c in sorted((c for c in cand if math.hypot(c[2] - a, c[3] - b) < 260 and c[4] ** 2 + c[5] ** 2 > 0), key=lambda c: math.hypot(c[2] - a, c[3] - b)):
        if not U.why(c[2], c[3], c[4], c[5], rule.SIZES[c[1]]): got.append(c); print("moved", n, "->", c[1:4], c[7], "%.0f studs" % math.hypot(c[2] - a, c[3] - b)); break
    else: print("no allowed place within 260 studs for", n)
for c in cand:
    gap = GAP_BIG if c[8] else GAP_OTHER
    if any(math.hypot(c[2] - g[2], c[3] - g[3]) < gap for g in got): continue
    if U.why(c[2], c[3], c[4], c[5], rule.SIZES[c[1]]): continue   # once more on the rounded numbers
    got.append(c)
json.dump(got, open(os.path.join(W, "picked.json"), "w"))
with open(os.path.join(W, "picked.txt"), "w", encoding="utf-8") as f:
    for c in got: f.write("%s %.1f %.1f %.4f %.4f %.1f %s\n" % (c[1], c[2], c[3], c[4], c[5], c[6], c[7]))
print("candidates", len(cand), "picked", len(got), collections.Counter(c[1] for c in got), "near a junction", sum(c[9] < 420 for c in got))
print("setback", collections.Counter(int(c[10]) // 6 * 6 for c in got))
print(collections.Counter(base(c[7]) for c in got).most_common(30))

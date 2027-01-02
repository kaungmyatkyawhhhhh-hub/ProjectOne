"""bake_streets.py (2 Jan 2027): the second road graph of the maps' route line (shared/RoadStreets1..n.lua): the traffic's roads of shared/RoadGraph
PLUS every small street that is built (roads.json), each piece with its class (how fast), and for fire crews what may be driven against the traffic.
  python tools/map/dump_lanes.py && python tools/map/bake_roads.py && python build/swarm37/routes/bake_streets.py
Reads: src/shared/RoadGraph.lua, build/swarm34/map/lanes.json, build/city_1to1/roads05_P1.._P12/roads.json, the last dump of the place's road boxes
(surf.py), the lots of what we built ourselves (build/swarm31/keepout.csv), houses (buildings_P*/plots.json), Dala's town plan (dala_town33.py).
Writes next to itself: RoadStreets1.lua .., graph.json (for the tests), bake.txt (what was left out and why)."""
import collections, csv, json, math, os, pickle, re, sys
import numpy as np, shapely
from shapely.geometry import LineString, Point, Polygon
from shapely.strtree import STRtree
from scipy.spatial import cKDTree
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import surf
ROOT = surf.ROOT; CITY = ROOT + "/build/city_1to1/"
LOG = open(HERE + "/bake.txt", "w", encoding="utf-8")
def say(*a): print(*a); print(*a, file=LOG)
# class: studs a second, what it is. 1 m = 3 studs, so 75 = 90 km/h
SPEED = {1: 75, 2: 65, 3: 55, 4: 45, 5: 45, 6: 36, 7: 45, 8: 24, 9: 30}
CLASS = dict(trunk=1, primary=1, secondary=2, tertiary=3, unclassified=5, residential=6, living_street=8, service=8,
             trunk_link=7, primary_link=7, secondary_link=7, tertiary_link=7)  # 4 = a turn or a ring, 9 = across a junction (fire crews only)
TOL = 4

# ---------------------------------------------------------------- the traffic's graph, as the game reads it
t = open(ROOT + "/src/shared/RoadGraph.lua", encoding="utf-8").read()
X0, Z0, B, NC, NE = [int(re.search(k + r" = (\d+)", t)[1]) for k in ("X0", "Z0", "BASE", "crossings", "roads")]
AB = "".join(chr(c) for c in range(35, 127) if chr(c) != "\\"); IDX = {c: i for i, c in enumerate(AB)}
T1, T2 = ["".join(re.findall(r'"(.*)"', x)) for x in t.split("nodes = {")[1].split("edges = {")]
def rd(s, i, w):
    v = 0
    for c in s[i:i + w]: v = v * B + IDX[c]
    return v
def rpt(s, i): return (rd(s, i, 3) + X0, rd(s, i + 6, 1) * 2 - 10, rd(s, i + 3, 3) + Z0)
N = [rpt(T1, 7 * i) for i in range(NC)]
E = []; i = 0
while i < len(T2):
    a, b, n = rd(T2, i, 2), rd(T2, i + 2, 2), rd(T2, i + 7, 2); i += 9
    E.append((a, b, np.array([N[a]] + [rpt(T2, i + 7 * k) for k in range(n)] + [N[b]], float))); i += 7 * n
assert len(E) == NE
def arc(p): return np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p[:, [0, 2]], axis=0), axis=1))])
def at(p, s, x): return np.array([np.interp(x, s, p[:, c]) for c in range(3)])
def proj(p, s, q):  # nearest place of q on p: (arc, distance, height there)
    a, v = p[:-1], np.diff(p, axis=0); n = np.maximum((v[:, [0, 2]] ** 2).sum(1), 1e-9)
    w = np.clip(((q - a)[:, [0, 2]] * v[:, [0, 2]]).sum(1) / n, 0, 1); c = a + v * w[:, None]
    d = np.hypot(c[:, 0] - q[0], c[:, 2] - q[2]); k = d.argmin()
    return s[k] + w[k] * math.sqrt(n[k]), d[k], c[k, 1]

# ---------------------------------------------------------------- what each of its pieces is
R = json.load(open(CITY + "roads05_P1_P2_P3_P4_P5_P6_P7_P8_P9_P10_P11_P12/roads.json", encoding="utf-8"))
D = json.load(open(ROOT + "/build/swarm34/map/lanes.json", encoding="utf-8"))
road = {r["name"]: r for r in R["roads"]}
deck = collections.defaultdict(list)
for d in R["decks"]: deck[d["of"]].append(d)
for r in R["roads"]:
    s = np.array([q[:12] for q in r["s"]], float); r["p"], r["half2"], r["med"] = s[:, :3].copy(), s[:, 6:8].max(1), s[:, 8]
    r["up"] = np.zeros(len(s), bool)
    for d in deck[r["name"]]:  # where a road is lifted, its own line lies under the deck
        q = np.array([x[:3] for x in d["s"]]); T = cKDTree(q[:, [0, 2]]); k0, k1 = int(d["from"]), int(d["to"]) + 1
        dist, k = T.query(s[k0:k1][:, [0, 2]]); ok = dist < 12
        r["p"][k0:k1][ok, 1] = q[k[ok], 1]; r["up"][k0:k1][ok] = True
lane_roads = {l["road"] for l in D["lanes"] if l["y"]}
M = [r for r in R["roads"] if r["name"] in lane_roads]
mp = np.concatenate([r["p"] for r in M]); mk = np.concatenate([np.full(len(r["p"]), k) for k, r in enumerate(M)]); mi = np.concatenate([np.arange(len(r["p"])) for r in M])
MT = cKDTree(mp[:, [0, 2]])
dk = np.concatenate([np.array([[*x[:3], max(x[6], x[7])] for x in d["s"]]) for d in R["decks"]]); DT = cKDTree(dk[:, [0, 2]])
def on_deck(p):
    return any(abs(dk[k, 1] - p[1]) < 4 and math.hypot(dk[k, 0] - p[0], dk[k, 2] - p[2]) < dk[k, 3] + 8 for k in DT.query_ball_point([p[0], p[2]], 60))
LP, LN = [], []  # the lanes live traffic uses: middle, heading, road
for a, k in D["live"]:
    l = D["lanes"][a - 1]
    if l["y"] and not l["skip"]:
        p = l["pts"][3 * (k - 1):3 * k + 3]
        if len(p) == 6:
            h = np.array([p[3] - p[0], p[5] - p[2]]); m = math.hypot(*h)
            if m > .5: LP.append([(p[0] + p[3]) / 2, (p[1] + p[4]) / 2, (p[2] + p[5]) / 2, *h / m]); LN.append(l["road"])
LP = np.array(LP); LT = cKDTree(LP[:, [0, 2]])
E_cls, E_wide, E_back, E_name = [], [], [], []  # E_back = [(s, may be driven against there)] every 24 studs
for a, b, p in E:
    s = arc(p); long = s[-1]; names, wide, hits, back_ = collections.Counter(), [], 0, []
    xs = np.append(np.arange(min(6, long / 2), long, 24), max(long - 6, long / 2))
    for x in xs:
        q = at(p, s, x); g = at(p, s, min(x + 2, long)) - at(p, s, max(x - 2, 0)); g = g[[0, 2]] / max(np.hypot(g[0], g[2]), 1e-6)
        ball = [k for k in LT.query_ball_point([q[0], q[2]], 60) if abs(LP[k, 1] - q[1]) < 5]
        w = LP[ball][:, [0, 2]] - q[[0, 2]]; al, sd, hd = abs(w @ g), abs(w[:, 0] * g[1] - w[:, 1] * g[0]), LP[ball][:, 3:] @ g
        near = [m for m in range(len(ball)) if hd[m] > .8 and sd[m] < 10 and al[m] < 16]
        back_.append((x, False))
        if not near: continue
        m = min(near, key=lambda m: sd[m] + al[m] / 4); n = LN[ball[m]]; names[n] += 1; hits += 1
        wide.append(max(sd[o] for o in range(len(ball)) if hd[o] > .8 and LN[ball[o]] == n and al[o] < 16) + 7)
        r = road.get(n)
        if r:  # one way = nobody comes towards you on this road here, or a middle strip stands between
            dd = np.hypot(r["p"][:, 0] - q[0], r["p"][:, 2] - q[2]); j = dd.argmin()
            single = r["oneway"] or r["med"][j] >= 2 or not any(hd[o] < -.8 and al[o] < 30 and LN[ball[o]] == n for o in range(len(ball)))
            back_[-1] = (x, bool(single and r["half2"][j] >= 9 and not on_deck(q) and not re.search("Bridge|Flyover|Over|Ramp", n)))
    if hits >= .6 * len(xs) and not (long < 90 and hits < len(xs)):
        n = names.most_common(1)[0][0]; r = road.get(n)
        E_cls.append(CLASS[r["hw"]] if r else 4); E_name.append(n); E_wide.append(float(np.median(wide))); E_back.append(back_)
    else:
        E_cls.append(4); E_name.append(None); E_wide.append(8.0); E_back.append([])
def may_back(e, s0, s1):
    f = [ok for x, ok in E_back[e] if s0 - 12 <= x <= s1 + 12]; return bool(f) and all(f)
say("traffic's pieces", NE, "by class", dict(collections.Counter(E_cls)), "| may be driven against: studs", 24 * sum(ok for b in E_back for _, ok in b), "| no road found:", sum(n is None and arc(e[2])[-1] > 150 for e, n in zip(E, E_name)), "longer than 150")

# ---------------------------------------------------------------- the small streets, cut where nothing is built or something stands
small = []
for r in R["roads"]:
    if r["name"] not in lane_roads and len(r["p"]) > 1:
        small.append(dict(name=r["name"], p=r["p"], half=r["half2"], cls={1: 5, 2: 5}.get(CLASS[r["hw"]], CLASS[r["hw"]]), one=bool(r["oneway"]), dala=False))
say("small streets in roads.json", len(small), "studs", int(sum(arc(l["p"])[-1] for l in small)))
def dense(p, step=8.):
    p = np.array(p, float); s = arc(p); n = max(1, round(s[-1] / step)); return np.array([at(p, s, s[-1] * k / n) for k in range(n + 1)])
GY = 14.2
sys.path[:0] = [ROOT + "/tools/yangon/city"] + [ROOT + "/build/swarm31/" + k for k in ("dalatown", "dala")] + [ROOT + "/build/dala29"]
try:
    plan = pickle.load(open(ROOT + "/build/swarm31/dalatown/work/plan.pkl", "rb"))
except Exception as e:
    plan = None; say("no Dala town plan:", e)
if plan:
    old = shapely.union_all([LineString(l["p"][:, [0, 2]]).buffer(25) for l in small + M if l["p"][:, 2].max() > 47500])
    for k, (n, c, h0, h1) in enumerate(plan["MAIN"]):
        p = dense([(x, 14.6, z) for x, z in c]); small.append(dict(name="Dala " + n, p=p, half=np.full(len(p), h0), cls=3, one=False, dala=True))
    for k, (c, h, kind) in enumerate(plan["LANES"]):
        if kind in ("path", "footway"): continue
        g = LineString(c).difference(old)
        for q in getattr(g, "geoms", [g]):
            if q.length > 40 and min(z for _, z in q.coords) > 48300:
                p = dense([(x, GY, z) for x, z in q.coords]); small.append(dict(name=f"Dala lane {k}", p=p, half=np.full(len(p), h), cls=dict(tertiary=3, unclassified=5, residential=6, service=8)[kind], one=False, dala=True))
# what stands on them
SKIP = re.compile("^(pad_|park_|mp_island|central_look|kabaraye_lake|optima_area|dropoff|green_tree|ch_tree|viewpoint|.*_drive$|F27|Shwedagon.*_foot|gems_museum$)")
solid, sname = [], []
for row in csv.reader(open(ROOT + "/build/swarm31/keepout.csv")):
    if SKIP.match(row[0]): continue
    x, z, a, b, c, d = map(float, row[1:]); u, v, o = np.array([c, d]), np.array([-d, c]), np.array([x, z])
    solid.append(Polygon([o + u * a * i + v * b * j for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))])); sname.append("lot " + row[0])
for k in range(1, 13):
    for p in json.load(open(CITY + f"buildings_P{k}/plots.json")):
        g = Polygon(p["poly"]); solid.append(g if g.is_valid else g.buffer(0)); sname.append("house")
ST = STRtree(solid)
allp = np.concatenate([l["p"] for l in small]); own = np.concatenate([np.full(len(l["p"]), k) for k, l in enumerate(small)])
ok = surf.road(allp) | np.array([small[k]["dala"] for k in own])
blocked = np.zeros(len(allp), bool); why = collections.Counter(); where = {}
i, j = ST.query(shapely.points(allp[:, [0, 2]]), predicate="intersects")
for a, b in zip(i, j):
    if solid[b].boundary.distance(Point(allp[a, [0, 2]])) > 2.5:
        blocked[a] = True; why[sname[b]] += 8; where.setdefault(sname[b], (small[own[a]]["name"], *allp[a, [0, 2]].round().tolist()))
# the middle strip of a main road stops a small street, unless the traffic itself turns across there
turn_mid = np.array([e[2][[0, -1]].mean(0) for e, n in zip(E, E_name) if n is None]); TT = cKDTree(turn_mid[:, [0, 2]])
med = np.zeros(len(allp), bool)
for a, near in enumerate(MT.query_ball_point(allp[:, [0, 2]], 9)):
    for k in near:
        r = M[mk[k]]
        if r["med"][mi[k]] >= 2 and abs(mp[k, 1] - allp[a, 1]) < 4:
            d = math.hypot(*(mp[k] - allp[a])[[0, 2]])
            if d < 6 + r["med"][mi[k]] / 2 and not TT.query_ball_point(allp[a, [0, 2]], 30): med[a] = True
say("sample points without a built carriageway", int((~ok).sum()), "something stands there", int(blocked.sum()), "on a closed middle strip", int(med.sum()), "of", len(allp))
say("studs under:", dict(why.most_common(40))); say("for example:", where)
lines = []
off = 0; lost = collections.Counter()
for l in small:
    n = len(l["p"]); o, b, m = ok[off:off + n].copy(), blocked[off:off + n], med[off:off + n]; off += n
    hole = ~o; k = 0
    while k < n:  # one point alone without ground is a seam of the dump, not a hole
        e = k
        while e < n and hole[e] == hole[k]: e += 1
        if hole[k] and e - k < 2: hole[k:e] = False
        k = e
    good = ~(hole | b | m); lost["no ground"] += 8 * int(hole.sum()); lost["something stands there"] += 8 * int(b.sum()); lost["middle strip"] += 8 * int(m.sum())
    k = 0
    while k < n:
        e = k
        while e < n and good[e]: e += 1
        if e - k > 1: lines.append({**l, "p": l["p"][k:e], "half": l["half"][k:e], "ends": (k == 0, e == n)})
        k = max(e, k + 1)
for l in lines: l["s"] = arc(l["p"]); l["g"] = LineString(l["p"][:, [0, 2]])
say("lines left", len(lines), "studs", int(sum(l["s"][-1] for l in lines)), "lost", dict(lost))

# ---------------------------------------------------------------- where they meet
par = {}
def find(a):
    par.setdefault(a, a)
    while par[a] != a: par[a] = par[par[a]]; a = par[a]
    return a
def join(a, b): par[find(a)] = find(b)
stops = collections.defaultdict(list)  # line -> [(s, key)]
def stop(k, s):
    for x, key in stops[k]:
        if abs(x - s) < 6: return key
    key = ("s", k, len(stops[k])); stops[k].append((s, key)); find(key); return key
mstop = collections.defaultdict(list)  # traffic's piece -> [(s, key)]
def main_stop(e, s):
    L = arc(E[e][2])[-1]
    if s < 8: return ("m", E[e][0])
    if s > L - 8: return ("m", E[e][1])
    for x, key in mstop[e]:
        if abs(x - s) < 6: return key
    key = ("e", e, len(mstop[e])); mstop[e].append((s, key)); find(key); return key
def clear(a, b, lo=3.):  # a car can roll straight from a to b
    n = max(2, int(np.hypot(*(b - a)[[0, 2]]) / 3)); q = np.array([a + (b - a) * k / n for k in range(n + 1)]); r = surf.road(q, lo, lo)
    return (~r).sum() <= (1 if n > 3 else 0)
def strip(a, b):  # ... and crosses no closed middle strip on the way
    n = max(2, int(np.hypot(*(b - a)[[0, 2]]) / 3))
    for q in (a + (b - a) * k / n for k in range(n + 1)):
        for k in MT.query_ball_point(q[[0, 2]], 8):
            r = M[mk[k]]
            if r["med"][mi[k]] >= 1 and abs(mp[k, 1] - q[1]) < 4:
                f = r["p"][min(mi[k] + 1, len(r["p"]) - 1)] - r["p"][max(mi[k] - 1, 0)]; f = f[[0, 2]] / max(np.hypot(f[0], f[2]), 1e-6); w = (q - mp[k])[[0, 2]]
                if abs(w @ f) < 5 and abs(w[0] * f[1] - w[1] * f[0]) < r["med"][mi[k]] / 2 + 1.5 and not TT.query_ball_point(q[[0, 2]], 30): return True
    return False
G = [l["g"] for l in lines]; GT = STRtree(G)
eg = [LineString(e[2][:, [0, 2]]) for e in E]; ET = STRtree(eg); es = [arc(e[2]) for e in E]
count = collections.Counter(); links = []  # links = (key, key, class, one, points): short ways from a street's mouth to the lane line
# 1. lines that cross
i, j = GT.query(G, predicate="intersects")
for a, b in zip(i, j):
    if a < b:
        x = G[a].intersection(G[b])
        for q in getattr(x, "geoms", [x]):
            if q.is_empty: continue
            c = q.centroid; q = np.array([c.x, 0, c.y]); sa, _, ya = proj(lines[a]["p"], lines[a]["s"], q); sb, _, yb = proj(lines[b]["p"], lines[b]["s"], q)
            if abs(ya - yb) < 3: join(stop(a, sa), stop(b, sb)); count["small streets crossing"] += 1
i, j = ET.query(G, predicate="intersects")
for a, e in zip(i, j):
    if E_name[e] is None: continue
    x = G[a].intersection(eg[e])
    for q in getattr(x, "geoms", [x]):
        c = q.centroid; q = np.array([c.x, 0, c.y]); sa, _, ya = proj(lines[a]["p"], lines[a]["s"], q); sb, _, yb = proj(E[e][2], es[e], q)
        if abs(ya - yb) < 4: join(stop(a, sa), main_stop(e, sb)); count["small over a traffic line"] += 1
# 2. ends
for k, l in enumerate(lines):
    for end in (0, 1):
        q = l["p"][-end]; me = l["s"][-1] * end; near = GT.query(Point(q[[0, 2]]).buffer(40))
        for o in near:
            b = lines[o]
            if o == k: continue
            s, d, y = proj(b["p"], b["s"], q); h = np.interp(s, b["s"], b["half"])
            if d < h + 7 and abs(y - q[1]) < 3.2:
                p = at(b["p"], b["s"], s)
                if d < 4 or l["dala"] or clear(q, p): join(stop(k, me), stop(o, s)); count["ends on a small street"] += 1
                else: count["ends near a small street, kerb or hole between"] += 1
        # the traffic's roads: the mouth lies on the carriageway's edge; to the lane line(s) this side of the middle strip
        best = {}
        for e in ET.query(Point(q[[0, 2]]).buffer(85)):
            if E_name[e] is None: continue
            s, d, y = proj(E[e][2], es[e], q)
            if d > 85 or abs(y - q[1]) > 4.5: continue
            f = at(E[e][2], es[e], min(s + 2, es[e][-1])) - at(E[e][2], es[e], max(s - 2, 0)); f = f[[0, 2]] / max(np.hypot(f[0], f[2]), 1e-6)
            key = next((g for g in best if best[g][3] == E_name[e] and best[g][2] @ f > .5), len(best))
            if key not in best or d < best[key][0]: best[key] = (d, (e, s), f, E_name[e])
        if best:
            edge = [x for x in MT.query_ball_point(q[[0, 2]], 60) if abs(mp[x, 1] - q[1]) < 4 and math.hypot(*(mp[x] - q)[[0, 2]]) < M[mk[x]]["half2"][mi[x]] + 12]
            ring = [b for b in best.values() if b[3] not in road and b[0] < 45]
            names = {M[mk[x]]["name"] for x in edge} | {b[3] for b in ring}
            for d, (e, s), f, n in best.values():
                if n not in names and not l["dala"]: continue
                p = at(E[e][2], es[e], s)
                if d < 3: join(stop(k, me), main_stop(e, s)); count["ends on a traffic line"] += 1
                elif not (clear(q, p, 3.5) or (l["dala"] and d < 80)): count["mouth: kerb or hole before the lane"] += 1
                elif strip(q, p): count["mouth: far side behind the middle strip"] += 1
                else: links.append((stop(k, me), main_stop(e, s), 5 if l["cls"] in (3, 5, 7) else l["cls"], False)); count["mouths on the traffic's roads"] += 1
# 3. a road whose end lies on another road, but the traffic only turns round there (no lane leads over): the turns between the two, over open
# carriageway only, never across a middle strip
for e0, (a0, b0, p0) in enumerate(E):
    if E_name[e0] not in road: continue
    s0, L0 = es[e0], es[e0][-1]
    for x in np.arange(80, L0 - 80, 10):
        h0, h1 = [(at(p0, s0, y + 15) - at(p0, s0, y))[[0, 2]] / 15 for y in (x - 45, x + 30)]
        q0, q1 = at(p0, s0, x - 15), at(p0, s0, x + 15)
        if h0 @ h1 > -.85 or np.hypot(*(q1 - q0)[[0, 2]]) > 45: continue  # (the foot of a bridge may be such an end: `clear` and the level decide)
        for q, sq, h, out_ in ((q0, x - 15, h0, False), (q1, x + 15, h1, True)):  # q0 = where you arrive at the end, q1 = where you leave it
            best = {}
            for e in ET.query(Point(q[[0, 2]]).buffer(80)):
                if E_name[e] not in road or E_name[e] == E_name[e0]: continue
                s, d, y = proj(E[e][2], es[e], q)
                if abs(y - q[1]) > 3 or d > 80: continue
                f = at(E[e][2], es[e], min(s + 2, es[e][-1])) - at(E[e][2], es[e], max(s - 2, 0)); f = f[[0, 2]] / max(np.hypot(f[0], f[2]), 1e-6)
                key = next((g for g in best if best[g][2] @ f > .5), len(best))
                if key not in best or d < best[key][0]: best[key] = (d, (e, s), f)
            for d, (e, s), f in best.values():
                s = min(max(s + (-12 if out_ else 12), 0), es[e][-1]); p = at(E[e][2], es[e], s)
                if f @ h < -.8 or not clear(q, p) or strip(q, p): continue
                u, v = main_stop(e, s), main_stop(e0, sq); links.append((u, v, 7, True) if out_ else (v, u, 7, True)); count["turns onto a road that only touches"] += 1
        break
say("joins", dict(count))

# ---------------------------------------------------------------- nodes and pieces
xyz = {}
for i, n in enumerate(N): find(("m", i)); 
group = collections.defaultdict(list)
for key in list(par): group[find(key)].append(key)
place = {}
for k, ss in stops.items():
    for s, key in ss: place[key] = (at(lines[k]["p"], lines[k]["s"], s), 2 if 1 < s < lines[k]["s"][-1] - 1 else 3)
for e, ss in mstop.items():
    for s, key in ss: place[key] = (at(E[e][2], es[e], s), 1)
for i, n in enumerate(N): place[("m", i)] = (np.array(n, float), 0)
node = {}; clash = 0
def nid(key):  # two places of the traffic's lines stay two nodes, joined by a short way
    r = find(key)
    if key[0] in "me": r = key
    return node.setdefault(r, len(node))
for i in range(NC): assert nid(("m", i)) == i
pos = {}
for i in range(NC): pos[i] = np.array(N[i], float)
pieces = []  # a, b, class, one, points, kind, e, s0
for e, (a, b, p) in enumerate(E):
    cuts = [(0., ("m", a))] + sorted(mstop[e], key=lambda x: x[0]) + [(es[e][-1], ("m", b))]
    for (s, u), (t_, v) in zip(cuts, cuts[1:]):
        inside = p[(es[e] > s + 1e-6) & (es[e] < t_ - 1e-6)]; A, Bb = nid(u), nid(v); pos[A], pos[Bb] = place[u][0], place[v][0]
        pieces.append([A, Bb, E_cls[e], True, np.vstack([place[u][0], inside, place[v][0]]), "main", e, s])
for r, keys in group.items():
    mains = [k for k in keys if k[0] in "me"]; rest = [k for k in keys if k[0] == "s"]
    if not rest: continue
    if not mains:
        i = nid(rest[0]); pos[i] = min((place[k] for k in rest), key=lambda x: x[1])[0]
    else:
        home = mains[0]; node[r if r[0] == "s" else ("s*", r)] = nid(home)
        for k in rest: node[k] = nid(home)
        for a_, b_ in zip(mains, mains[1:]):
            links.append((a_, b_, 6, False))
def sid(key):
    if key in node: return node[key]
    if key[0] in "me": return nid(key)
    r = find(key); return node[r] if r in node else node[("s*", r)]
for k, l in enumerate(lines):
    c = sorted(stops[k], key=lambda x: x[0]); L = l["s"][-1]
    c = ([(0., None)] if not c or c[0][0] > 3 else []) + c + ([(L, None)] if not c or c[-1][0] < L - 3 else [])
    ids = []
    for s, key in c:
        if key is None: i = node.setdefault(("end", k, s), len(node)); pos[i] = at(l["p"], l["s"], s)
        else: i = sid(key)
        ids.append((s, i))
    for (s, a), (t_, b) in zip(ids, ids[1:]):
        if a == b and t_ - s < 60: continue
        inside = l["p"][(l["s"] > s + 4) & (l["s"] < t_ - 4)]; pieces.append([a, b, l["cls"], l["one"], np.vstack([pos[a], inside, pos[b]]), "small", k, s])
for u, v, c, one in links:
    a, b = sid(u), sid(v)
    if a != b: pieces.append([a, b, c, one, np.vstack([pos[a], pos[b]]), "mouth", -1, 0])
say("nodes", len(node), "pieces", len(pieces))

# ---------------------------------------------------------------- only what can be reached and left
import networkx as nx
def keep_strong():
    global pieces
    g = nx.DiGraph()
    for a, b, c, one, *_ in pieces: g.add_edge(a, b); one or g.add_edge(b, a)
    big = max(nx.strongly_connected_components(g), key=len); before = len(pieces)
    gone = collections.Counter(); 
    for p in pieces:
        if not (p[0] in big and p[1] in big): gone[p[5]] += int(arc(p[4])[-1])
    pieces = [p for p in pieces if p[0] in big and p[1] in big]; return before - len(pieces), dict(gone)
say("not joined to the rest (pieces, studs):", *keep_strong())
# short dead ends go (a goal in there is at most DEAD studs off a street that stays), and points that are no crossing
DEAD = 130
def degrees():
    deg = collections.defaultdict(list)
    for k, p in enumerate(pieces): deg[p[0]].append(k); deg[p[1]].append(k)
    return deg
deep = collections.defaultdict(float)
while True:
    deg = degrees(); drop = set()
    for v, ks in deg.items():
        if len(ks) == 1 and pieces[ks[0]][5] != "main" and ks[0] not in drop:
            p = pieces[ks[0]]; long = deep[v] + arc(p[4])[-1]
            if long < DEAD or p[5] == "mouth": drop.add(ks[0]); o = p[1] if p[0] == v else p[0]; deep[o] = max(deep[o], long)
    if not drop: break
    pieces = [p for k, p in enumerate(pieces) if k not in drop]
say("after the short dead ends:", len(pieces))
def melt():
    global pieces
    while True:
        deg = degrees(); done, new = set(), []
        for v, ks in deg.items():
            if len(ks) != 2 or ks[0] == ks[1] or done & set(ks): continue
            p, q = pieces[ks[0]], pieces[ks[1]]
            if p[5] == "main" and q[5] == "main":
                if v < NC or p[6] != q[6]: continue
                if p[7] > q[7]: p, q = q, p
                done |= set(ks); new.append([p[0], q[1], p[2], True, np.vstack([p[4], q[4][1:]]), "main", p[6], p[7]]); continue
            if "main" in (p[5], q[5]) or (p[2] != q[2] and "mouth" not in (p[5], q[5])) or p[3] != q[3]: continue
            if p[3] and p[1] != v: p, q = q, p
            if p[1] != v: p = [p[1], p[0], *p[2:4], p[4][::-1], *p[5:]]
            if q[0] != v and not q[3]: q = [q[1], q[0], *q[2:4], q[4][::-1], *q[5:]]
            if p[1] != v or q[0] != v or p[0] == q[1]: continue
            done |= set(ks); f = p if p[5] == "small" else q
            new.append([p[0], q[1], f[2], p[3], np.vstack([p[4], q[4][1:]]), f[5], f[6], 0])
        if not new: return
        pieces = [p for k, p in enumerate(pieces) if k not in done] + new
melt()
# two lanes of the same mouth side by side: the shorter
seen = {}
for p in pieces:
    if p[5] != "main":
        k = (min(p[0], p[1]), max(p[0], p[1]), p[3] and p[0] > p[1])
        if k in seen and arc(seen[k][4])[-1] <= arc(p[4])[-1] * 1.02 and arc(p[4])[-1] < 60: p[5] = "twin"; continue
        seen.setdefault(k, p)
pieces = [p for p in pieces if p[5] != "twin"]; melt()

# ---------------------------------------------------------------- fire crews: across a junction onto the wrong side and back
back = {k for k, p in enumerate(pieces) if p[5] == "main" and may_back(p[6], p[7], p[7] + arc(p[4])[-1])}
W = nx.Graph()
for e, (a, b, p) in enumerate(E):
    if E_name[e] is None and es[e][-1] < 170: W.add_edge(a, b)
comp = {v: k for k, c in enumerate(nx.connected_components(W)) for v in c}
ins, outs, bi, bo = set(), set(), set(), set()
for k, p in enumerate(pieces):
    if p[5] == "main":
        outs.add(p[0]); ins.add(p[1])
        if k in back: bo.add(p[1]); bi.add(p[0])
have = {(p[0], p[1]) for p in pieces}; cross = []
members = collections.defaultdict(list)
for v, c in comp.items(): members[c].append(v)
real_in = {p[1] for p in pieces if p[5] == "main" and E_name[p[6]] is not None}; real_out = {p[0] for p in pieces if p[5] == "main" and E_name[p[6]] is not None}
for c, vs in members.items():
    for u in vs:
        for v in vs:
            if u == v or (u, v) in have: continue
            if not ((u in real_in and v in bo) or (u in bi and (v in real_out or v in bo))): continue
            d = np.hypot(*(pos[v] - pos[u])[[0, 2]])
            if 8 < d < 190 and abs(pos[v][1] - pos[u][1]) < 5 and not on_deck(pos[u]) and not on_deck(pos[v]) and clear(pos[u], pos[v], 3) : cross.append((d, u, v))
cross.sort(key=lambda x: x[0]); per = collections.Counter(); kept = []
for d, u, v in cross:
    if per[("o", u)] < 4 and per[("i", v)] < 4: per[("o", u)] += 1; per[("i", v)] += 1; kept.append((u, v)); pieces.append([u, v, 9, True, np.vstack([pos[u], pos[v]]), "cross", -1, 0])
say("ways across junctions for fire crews", len(kept), "of", len(cross))

# ---------------------------------------------------------------- pockets: parts that hang on the city by one point (nobody drives through them)
g = nx.Graph((p[0], p[1]) for p in pieces if p[0] != p[1])
core = max(nx.biconnected_components(g), key=len); g.remove_nodes_from(core); pocket = {}
comps = sorted(nx.connected_components(g), key=min)
for k, c in enumerate(comps):
    for v in c: pocket[v] = k + 1
say("crossings in the city's net", len(core), "| pockets", len(comps), "with", len(pocket), "crossings, biggest", max(map(len, comps)), "| traffic's crossings in pockets", sum(v < NC for v in pocket))

# ---------------------------------------------------------------- write: short, every player loads this (format: head of RoadStreets1.lua)
def num(v, w):
    v = int(v); assert 0 <= v < B ** w, (v, w); o = ""
    for _ in range(w): o = AB[v % B] + o; v //= B
    return o
def high(y): return min(max(round(y) + 10, 0), B * 2 - 1) // 2
def thin(p):
    keep = np.zeros(len(p), bool); keep[[0, -1]] = True; st = [(0, len(p) - 1)]; f = p[:, [0, 2]]
    while st:
        a, b = st.pop()
        if b - a < 2: continue
        v = f[b] - f[a]; w = f[a + 1:b] - f[a]; t = np.clip(w @ v / max(v @ v, 1e-6), 0, 1); d = np.linalg.norm(w - t[:, None] * v, axis=1); k = d.argmax()
        if d[k] > TOL: st += [(a, a + 1 + k), (a + 1 + k, b)]; keep[a + 1 + k] = True
    return p[keep]
def curve(x, y, n=16):  # the place on a Hilbert curve: neighbours in the list are neighbours in the city
    d = 0; s = 1 << (n - 1)
    while s:
        rx, ry = int(bool(x & s)), int(bool(y & s)); d += s * s * ((3 * rx) ^ ry)
        if not ry:
            if rx: x, y = s - 1 - (x & (s - 1)), s - 1 - (y & (s - 1))
            x, y = y, x
        s >>= 1
    return d
def way(p, s, x0, x1):  # the heading between two places, 0 .. 89 all round
    a, b = at(p, s, max(x0, 0)), at(p, s, min(x1, s[-1])); return round(math.atan2(b[2] - a[2], b[0] - a[0]) / math.tau * 90) % 90
byedge = collections.defaultdict(list)
for p in pieces:
    if p[5] == "main": byedge[p[6]].append(p)
# a bend between two places of the traffic's roads, or a hump (a small bridge), gets a crossing of its own: the short format has no points / heights there
more = []; humps = 0
def halve(p, k):
    v = ("mid", len(node)); node[v] = i = len(node); pos[i] = p[4][k]
    if p[0] in pocket or p[1] in pocket: pocket[i] = pocket.get(p[0]) or pocket.get(p[1])
    return [p[0], i, *p[2:4], p[4][:k + 1], *p[5:]], [i, p[1], *p[2:4], p[4][k:], *p[5:]]
todo = [p for p in pieces if p[5] in ("small", "mouth")]; pieces = [p for p in pieces if p[5] not in ("small", "mouth")]
of_main = {v for p in pieces if p[5] == "main" for v in p[:2]}
while todo:
    p = todo.pop(); q = p[4]; s = arc(q); n = len(q)
    if n > 2:
        h = np.abs(q[:, 1] - np.interp(s, [0, s[-1]], [q[0, 1], q[-1, 1]])); k = int(h.argmax())
        if h[k] > 3 and 0 < k < n - 1: todo += halve(p, k); humps += 1; continue
        if p[0] in of_main and p[1] in of_main and len(thin(q)) > 2: todo += halve(p, int(np.abs(s - s[-1] / 2)[1:-1].argmin()) + 1); continue
    pieces.append(p)
# (a process of its own: it uses four cores)
import subprocess, tempfile, through as TH
arcs, outs_ = {}, collections.defaultdict(list)
for k, p in enumerate(pieces):
    if p[2] == 9 or p[0] in pocket or p[1] in pocket: continue
    s = arc(p[4]); h0, h1, sm = way(p[4], s, 0, 14), way(p[4], s, s[-1] - 14, s[-1]), p[5] != "main"; sec = s[-1] / SPEED[p[2]] * (TH.SLOW if sm else 1)
    arcs[2 * k] = (p[1], h0, h1, sec, sm); outs_[p[0]].append(2 * k)
    if not p[3]: arcs[2 * k + 1] = (p[0], (h1 + 45) % 90, (h0 + 45) % 90, sec, sm); outs_[p[1]].append(2 * k + 1)
with tempfile.TemporaryDirectory() as tmp:
    pickle.dump((arcs, dict(outs_)), open(tmp + "/in", "wb")); subprocess.run([sys.executable, HERE + "/through.py", tmp + "/in", tmp + "/out"], check=True)
    keep, n_, pops = pickle.load(open(tmp + "/out", "rb"))
say("worth driving through:", len(keep), "of", sum(p[5] != "main" for p in pieces) * 2, "small directions (", n_, "places to turn in,", pops, "steps )")
pieces = [[*p, (2 * k in keep) + 2 * (2 * k + 1 in keep)] for k, p in enumerate(pieces)]  # 1 = from a to b, 2 = from b to a
ids = {k: k for k in range(NC)}; mainrows = []; backs = 0
for e in range(NE):  # the traffic's pieces: only where they are divided (4 studs a step)
    ps = sorted(byedge[e], key=lambda p: p[7]); assert ps, e
    o = ""; last = 0; total = es[e][-1]
    flags = [may_back(e, p[7], p[7] + arc(p[4])[-1]) for p in ps]; backs += sum(flags)
    for p, f in zip(ps[:-1], flags):
        s = p[7] + arc(p[4])[-1]; k = max(1, round((s - last) / 4)); o += num(k * 2 + f, 2); last += 4 * k; assert last < total
        ids[p[1]] = len(ids)
    mainrows.append(num(E_cls[e] * 2 + flags[-1], 1) + num(round(min(max(E_wide[e], 6), 60)), 1) + num(len(ps) - 1, 1) + o)
NM = len(ids)
rest = {v for p in pieces if p[5] != "main" for v in p[:2] if v not in ids}
order = sorted(rest, key=lambda v: (v in pocket, curve(int(pos[v][0]) - X0, int(pos[v][2]) - Z0)))
for v in order: ids[v] = len(ids)
inner = sum(v not in pocket for v in order)
nt = ""; px_, pz_ = 0, 0; H2 = B * B // 2
for k, v in enumerate(order):
    x, y, z_ = round(pos[v][0]) - X0, pos[v][1], round(pos[v][2]) - Z0
    if max(abs(x - px_), abs(z_ - pz_)) > H2 - 5: nt += num(B * B - 1, 2) + num(x, 3) + num(z_, 3)
    else: nt += num(x - px_ + H2, 2) + num(z_ - pz_ + H2, 2)
    nt += num(high(y), 1); px_, pz_ = x, z_
KIND = [5, 6, 7, 8, 3]; out = collections.defaultdict(list); bits = collections.defaultdict(list); loose = []; rows = []; npts = far = 0; tall = []
xyz2 = {v: (round(pos[v][0]) - X0, round(pos[v][2]) - Z0) for v in order}
for e, ps in byedge.items():
    for p in ps: rows.append(dict(a=ids[p[0]], b=ids[p[1]], len=float(arc(p[4])[-1]), cls=p[2], one=True, kind="main", e=e, name=E_name[e], p=np.round(p[4], 1).tolist()))
for p in pieces:
    if p[5] == "main": continue
    a, b, c, one, q, kind, e, s0, thru = p
    rows.append(dict(thru=thru, a=ids[a], b=ids[b], len=float(arc(q)[-1]), cls=c, one=one, kind=kind, e=e, name=lines[e]["name"] if kind == "small" else None, p=np.round(thin(q), 1).tolist()))
    if c == 9 or (ids[a] < NM and ids[b] < NM):
        if kind == "small" and len(thin(q)) > 2: far += 1
        loose.append(num(((KIND + [9]).index(c) + 6 * thru) * 2 + one, 1) + num(ids[a], 3) + num(ids[b], 3)); continue
    way_ = 1 if one else 0
    if ids[a] < NM or (ids[b] >= NM and ids[b] < ids[a]):
        a, b, q, way_ = b, a, q[::-1], 2 * way_; thru = thru // 2 + thru % 2 * 2
    f = thin(q); s = arc(q); sf = arc(f); tall.append(np.abs(q[:, 1] - np.interp(s, [0, s[-1]], [q[0, 1], q[-1, 1]])).max())
    cx, cz = xyz2[a]; pts = []; todo = [(x[0] - X0, x[2] - Z0) for x in f[1:-1]]; end = (pos[b][0] - X0, pos[b][2] - Z0); prev = (cx, cz)
    for x, z_ in todo:
        while True:
            dx, dz = round((x - cx) / 4), round((z_ - cz) / 4); m = max(abs(dx), abs(dz))
            if m > 45: dx, dz = round(dx * 45 / m), round(dz * 45 / m)
            pts.append(num(dx + 45, 1) + num(dz + 45, 1)); cx += dx * 4; cz += dz * 4
            if m <= 45: break
    npts += len(pts); d = ids[b] - ids[a]; short = ids[b] >= NM and 0 <= d < B * B
    many = min(len(pts), 2)
    bits[a].append(thru); out[a].append(num(((KIND.index(c) * 3 + way_) * 2 + (0 if short else 1)) * 3 + many, 1) + (num(d, 2) if short else num(ids[b], 3)) + (num(len(pts), 1) if many == 2 else "") + "".join(pts))
st = "".join(num(len(out[v]), 1) + "".join(out[v]) for v in order)
flat = [x for v in order for x in bits[v]]; flat += [0] * (-len(flat) % 3)
bt = "".join(num(flat[i] + 4 * flat[i + 1] + 16 * flat[i + 2], 1) for i in range(0, len(flat), 3))
texts = dict(through=bt, nodes=nt, main="".join(mainrows), loose="".join(loose), streets=st)
say("characters", {k: len(v) for k, v in texts.items()}, "| bent ways between two lanes, drawn straight:", far, "| height off the straight slope: 99% under", round(float(np.percentile(tall, 99)), 1), "most", round(max(tall), 1))
cut = lambda s: "{\n" + "".join('"' + s[i:i + 8000] + '",\n' for i in range(0, len(s), 8000)) + "}"
head = f"""-- made by tools/map/bake_streets.py from the traffic's lanes and the built streets (OpenStreetMap contributors, ODbL): do not edit.
-- Read by client/RouteFinder together with RoadGraph, in its {B} signs. {len(ids)} crossings, {len(pieces)} pieces, {npts} points between.
"""
half = len(st) // 2 // 8000 * 8000
one_ = head + f"""-- main: for each road of RoadGraph: class * 2 + may be driven against (1), half width (1), cuts (1), each cut: studs / 4 since the last * 2 + against (2)
-- nodes: x, z since the last one + {H2} (2, 2; a jump: {B * B - 1}, then 3, 3 from X0, Z0), (height + 10) / 2 (1)
-- through: 3 pieces of streets a sign, 2 bits each: worth driving through from here (1), to here (2); loose: (kind + 6 * those) * 2 + one way (1), from, to (3, 3)
-- streets: for each of our crossings: pieces (1), each: ((kind * 3 + way) * 2 + far) * 3 + points (1), to (2: since this one; far: 3), points if 2 (1), each
-- point: dx / 4 + 45, dz / 4 + 45. way: 0 both, 1 from here, 2 to here. kind: {KIND + [9]}
return {{
	crossings = {len(ids)}, pieces = {len(pieces)}, mains = {NM}, inner = {inner},
	main = {cut(texts['main'])},
	nodes = {cut(nt)},
	loose = {cut(texts['loose'])},
	through = {cut(bt)},
}}
"""
two_ = head + "return " + cut(st) + "\n"
for k, t in enumerate((one_, two_)):
    assert len(t) < 199000; open(f"{HERE}/RoadStreets{k + 1}.lua", "w", encoding="utf-8", newline="\n").write(t); say(f"RoadStreets{k + 1}.lua", len(t))
json.dump(dict(pieces=rows), open(HERE + "/graph.json", "w"))
say("crossings", len(ids), "of the traffic", NM, "pieces", len(pieces), dict(collections.Counter(p[5] for p in pieces)), "against", backs, "points", npts, "| small studs", int(sum(r["len"] for r in rows if r["kind"] == "small")), "| together", len(one_) + len(two_))

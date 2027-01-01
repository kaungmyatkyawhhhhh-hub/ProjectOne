"""bake_roads.py (1 Jan 2027): the small road graph the maps' route line searches (shared/RoadGraph.lua), made from the traffic's own lanes
(dump_lanes.py, so one-way roads, closed pieces and allowed turns are the game's). All lanes of a road that run the same way become one line;
a crossing = where a turn leaves or joins it; only what can be reached from everywhere stays.
  python tools/map/dump_lanes.py && python tools/map/bake_roads.py"""
import collections, json, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
D = json.load(open(ROOT + "/build/swarm34/map/lanes.json", encoding="utf-8"))
L = [None] + D["lanes"]
SIDE, TALL = 62, 9  # studs: a lane this near (and this level) is the same road
X0, Z0 = 16000, 14000
TOL = 5  # studs the drawn line may leave the lane

live = collections.defaultdict(set)
for a, k in D["live"]:
    live[a].add(k)
P = {i: np.array(l["pts"]).reshape(-1, 3) for i, l in enumerate(L) if l and l["y"] and not l["skip"]}
groups = collections.defaultdict(list)
for i in P:
    groups[(L[i]["road"], L[i]["way"])].append(i)


class Ref:
    def __init__(s, pts, closed=False):
        s.p, s.closed = pts, closed
        d = np.linalg.norm(np.diff(pts[:, [0, 2]], axis=0), axis=1)
        s.s = np.concatenate([[0], np.cumsum(d)])
        s.on = np.zeros(int(s.s[-1] // 10) + 2, bool)  # where live traffic runs, a cell per 10 studs

    def near(s, q, way):  # where q lies along it: (s, distance) or None
        a, b = s.p[:-1], s.p[1:]
        v = (b - a)[:, [0, 2]]; n = np.maximum((v ** 2).sum(1), 1e-6)
        w = (q - a)[:, [0, 2]]
        t = np.clip((w * v).sum(1) / n, 0, 1)
        e = w - v * t[:, None]; dist = np.sqrt((e ** 2).sum(1))
        y = a[:, 1] + (b - a)[:, 1] * t
        ok = (dist < SIDE) & (abs(y - q[1]) < TALL)
        if way is not None:
            ok &= (v @ way) / np.sqrt(n) > 0.6
        if not ok.any():
            return None
        k = np.where(ok, dist, 1e9).argmin()
        return float(s.s[k] + t[k] * (s.s[k + 1] - s.s[k])), float(dist[k])

    def at(s, x):
        return np.array([np.interp(x, s.s, s.p[:, c]) for c in range(3)])


refs, where, links = [], {}, []  # where[lane] = [(ref, s) per point]; links = (ref, s, ref, s)
for g in groups.values():
    mine = []
    g.sort(key=lambda i: -np.linalg.norm(np.diff(P[i], axis=0), axis=1).sum())
    for i in g:
        p = P[i]; n = len(p)
        h = np.zeros((n, 2)); h[:-1] = np.diff(p[:, [0, 2]], axis=0); h[-1] = h[-2]
        h /= np.maximum(np.linalg.norm(h, axis=1), 1e-6)[:, None]
        loc = [None] * n
        for k in range(n):
            best = None
            for r in mine:
                x = refs[r].near(p[k], h[k])
                if x and (best is None or x[1] < best[2]):
                    best = (r, x[0], x[1])
            loc[k] = best and best[:2]
        k = 0
        while k < n:  # the runs nobody covers are roads of their own, joined to the rest at both ends
            if loc[k]:
                k += 1; continue
            e = k
            while e + 1 < n and not loc[e + 1]:
                e += 1
            a, b = max(k - 1, 0), min(e + 1, n - 1)
            if b > a and np.linalg.norm(np.diff(p[a:b + 1], axis=0), axis=1).sum() > 1:
                r = len(refs); refs.append(Ref(p[a:b + 1], L[i]["closed"] and a == 0 and b == n - 1)); mine.append(r)
                if a < k and loc[a]:
                    links.append((*loc[a], r, 0.0))
                if b > e and loc[b]:
                    links.append((r, float(refs[r].s[-1]), *loc[b]))
                for j in range(k, e + 1):
                    loc[j] = (r, float(refs[r].s[j - a]))
            k = e + 1
        where[i] = loc
        for k in live[i]:
            u, v = loc[k - 1], loc[k]
            if u and v and u[0] == v[0]:
                lo, hi = sorted((u[1], v[1]))
                refs[u[0]].on[int(lo // 10):int(hi // 10) + 1] = True
            else:
                for q in (u, v):
                    if q: refs[q[0]].on[int(q[1] // 10)] = True
print("lanes", len(P), "-> roads", len(refs), "studs", int(sum(r.s[-1] for r in refs)))

for a, k, b, m in D["links"]:
    if a in where and b in where:
        u, v = where[a][min(k, len(where[a]) - 1)], where[b][m - 1]
        if u and v and not (u[0] == v[0] and -40 < v[1] - u[1] < 160):
            links.append((*u, *v))
# the same turn from several lanes = one: from the last place it can be left, to the first place it joins
pairs = collections.defaultdict(list)
for a, s, b, t in links:
    pairs[(a, b)].append([s, s, t, t])
turns = []
for (a, b), list_ in pairs.items():
    list_.sort(); out = []
    for s, _, t, _ in list_:
        for o in out:
            if s - o[1] < 70 and abs(t - o[2]) < 90 and s - o[0] < 140:
                o[1] = max(o[1], s); o[2] = min(o[2], t); break
        else:
            out.append([s, s, t])
    turns += [(a, o[1], b, o[2]) for o in out]
print("turns", len(links), "->", len(turns))

# crossings along each road (5 studs apart or one), the road between two of them where traffic runs, the turns
stops = collections.defaultdict(list)
for a, s, b, t in turns:
    stops[a].append(s); stops[b].append(t)
node, edges = {}, []  # edges = (from, to, points)
def stop(r, s):
    for x, n in near[r]:
        if abs(x - s) <= 5: return n
near, xyz = collections.defaultdict(list), []
for r, ss in stops.items():
    for s in sorted(ss):
        if not near[r] or s - near[r][-1][0] > 5:
            near[r].append((s, len(xyz))); xyz.append(refs[r].at(s))
    for (s, a), (t, b) in zip(near[r], near[r][1:]):
        c = refs[r].on[int(s // 10):int(t // 10) + 1]
        gap = max((len(x) for x in "".join("1" if v else "0" for v in c).split("1")), default=0)
        if gap <= 4:
            R = refs[r]; inside = R.p[(R.s > s + 1) & (R.s < t - 1)]
            edges.append((a, b, np.vstack([xyz[a], inside, xyz[b]])))
for a, s, b, t in turns:
    edges.append((stop(a, s), stop(b, t), None))
turn_edges = len(turns)

# only the part where everything reaches everything
import scipy.sparse as sp
from scipy.sparse.csgraph import connected_components
n = len(xyz)
m = sp.csr_matrix((np.ones(len(edges)), ([e[0] for e in edges], [e[1] for e in edges])), (n, n))
c, lab = connected_components(m, connection="strong")
big = np.bincount(lab).argmax()
full = lambda es: sum(np.linalg.norm(np.diff(e[2], axis=0), axis=1).sum() for e in es if e[2] is not None)
kept = [e for e in edges if lab[e[0]] == big and lab[e[1]] == big and e[0] != e[1]]
print("crossings", n, "in the whole", int((lab == big).sum()), "| road studs kept", int(full(kept)), "of", int(full(edges)), "| edges", len(kept))
# a crossing with one way in and one way out is only a point of the line
while True:
    outs, ins = collections.defaultdict(list), collections.defaultdict(list)
    for k, e in enumerate(kept): outs[e[0]].append(k); ins[e[1]].append(k)
    gone, new = set(), []
    for v in list(outs):
        if len(outs[v]) == 1 and len(ins[v]) == 1:
            i, o = ins[v][0], outs[v][0]
            if i == o or i in gone or o in gone or kept[i][0] == kept[o][1]: continue
            pa = kept[i][2] if kept[i][2] is not None else np.vstack([xyz[kept[i][0]], xyz[v]])
            pb = kept[o][2] if kept[o][2] is not None else np.vstack([xyz[v], xyz[kept[o][1]]])
            gone |= {i, o}; new.append((kept[i][0], kept[o][1], np.vstack([pa, pb[1:]])))
    if not gone: break
    kept = [e for k, e in enumerate(kept) if k not in gone] + new


def thin(p):  # Douglas-Peucker, height counted so that a bridge keeps its shape
    keep = np.zeros(len(p), bool); keep[[0, -1]] = True; st = [(0, len(p) - 1)]
    while st:
        a, b = st.pop()
        if b - a < 2: continue
        v = p[b] - p[a]; w = p[a + 1:b] - p[a]; t = np.clip(w @ v / max(v @ v, 1e-6), 0, 1)
        d = np.linalg.norm(w - t[:, None] * v, axis=1); k = d.argmax()
        if d[k] > TOL: st += [(a, a + 1 + k), (a + 1 + k, b)]; keep[a + 1 + k] = True
    return p[keep]


ids = {v: k for k, v in enumerate(sorted({e[0] for e in kept} | {e[1] for e in kept}))}
AB = "".join(chr(c) for c in range(35, 127) if chr(c) != "\\")  # 91 signs that need no escape in a "..." text
B = len(AB)
def num(v, w):
    v = int(v); assert 0 <= v < B ** w, (v, w); o = ""
    for _ in range(w): o = AB[v % B] + o; v //= B
    return o
def at(p): return num(round(p[0] - X0), 3) + num(round(p[2] - Z0), 3) + num(min(max(round(p[1]) + 10, 0), B * B - 1) // 2, 1)
nodes = "".join(at(xyz[v]) for v in ids)
E = []
pts = 0
for a, b, p in sorted(kept, key=lambda e: (ids[e[0]], ids[e[1]])):
    q = thin(p)[1:-1] if p is not None else []
    long = np.linalg.norm(np.diff((p if p is not None else np.vstack([xyz[a], xyz[b]]))[:, [0, 2]], axis=0), axis=1).sum()
    pts += len(q)
    E.append(num(ids[a], 2) + num(ids[b], 2) + num(min(round(long), B ** 2 * 9), 3) + num(len(q), 2) + "".join(at(x) for x in q))
text = "".join(E)
lines = lambda s: ",\n".join('"' + s[i:i + 4000] + '"' for i in range(0, len(s), 4000))
out = f"""-- made by tools/map/bake_roads.py from the traffic's lanes (OpenStreetMap contributors, ODbL): do not edit. Read by client/RouteFinder
-- {len(ids)} crossings, {len(E)} one-way roads and turns, {pts} points between. Numbers are written in {B} signs (from "#", without the backslash):
-- a point = x - X0 (3), z - Z0 (3), (height + 10) / 2 (1); a road = from (2), to (2), studs (3), points (2), then its points
return {{
	X0 = {X0}, Z0 = {Z0}, BASE = {B}, crossings = {len(ids)}, roads = {len(E)},
	nodes = {{
{lines(nodes)},
	}},
	edges = {{
{lines(text)},
	}},
}}
"""
open(ROOT + "/src/shared/RoadGraph.lua", "w", encoding="utf-8", newline="\n").write(out)
print("crossings", len(ids), "edges", len(E), "points", pts, "file", len(out))

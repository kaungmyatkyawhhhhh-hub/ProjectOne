"""python ot30_check.py <place> <short>: (1) faces in one plane that would flicker, (2) pieces that stand over a road or pavement (work/ground.npy)"""
import sys, os, json, math, numpy as np
from collections import Counter
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H + "/../../..") + "/"; sys.path[:0] = [R + "tools", H]
from gltf_io import read_glb, accessor
from flicker_check import check
pl, sh = sys.argv[1:3]; j, b = read_glb(f"{R}imports/sync/landmarks/{sh}/new.glb"); d = json.load(open(f"{R}build/famous30/{pl}/place.json")); C = {p["n"]: p for p in d["new"]}; O = d["origin"]; A = math.radians(d["yaw_deg"]); it = []
for m in j["meshes"]:
    k = C[m["name"]]["k"]; c = C[m["name"]]["c"]; pr = m["primitives"][0]; P = np.array(accessor(j, b, pr["attributes"]["POSITION"])); T = np.array(accessor(j, b, pr["indices"])).reshape(-1, 3)
    if k == "LIT": continue
    P = P * (-1, 1, -1) + c; x, z = P[:, 0] - O[0], P[:, 2] - O[-1]; Q = np.c_[x * math.cos(A) + z * math.sin(A), P[:, 1], -x * math.sin(A) + z * math.cos(A)]; it += [(tuple(map(tuple, Q[t])), (k, i if "own" in sys.argv else 0)) for i, t in enumerate(T)]
bad = check([(t, (k, n)) for n, (t, (k, _)) in enumerate(it)] if "own" in sys.argv else it); bad = bad[0] if isinstance(bad, tuple) else bad; print("faces", len(it), "pairs in one plane", len(bad), Counter(tuple(sorted((it[a][1][0], it[c][1][0]))) for a, c, g, s in bad).most_common(9)); seen = set()
for a, c, g, s in sorted(bad, key=lambda q: -q[3]):
    m = np.mean(it[a][0], 0).round(1); key = (it[a][1][0], it[c][1][0], round(m[1] / 2), round(m[0] / 25))
    if key not in seen and len(seen) < 28: seen.add(key); print(it[a][1][0], it[c][1][0], "gap", round(g, 3), "area", round(s, 2), m.tolist(), np.mean(it[c][0], 0).round(1).tolist())
f = f"{R}build/famous30/{pl}/work/ground.npy"
if os.path.exists(f):
    from shapely.geometry import Polygon
    from shapely.ops import unary_union
    from shapely import STRtree
    G = np.load(f); U = unary_union([p for p in (Polygon(t[:, [0, 2]]).buffer(-.02) for t in G) if p.is_valid and not p.is_empty]); W = []; from scipy.spatial import cKDTree; VY = G.reshape(-1, 3)[:, 1]; KD = cKDTree(G.reshape(-1, 3)[:, [0, 2]])
    for t, (k, _) in it:
        if k == "YRD": continue
        q = Polygon([(p[0], p[2]) for p in t]); q = q if q.is_valid and q.area > 1e-6 else None; g = (q or __import__("shapely").LineString([(p[0], p[2]) for p in t]))
        if U.intersects(g) and min(p[1] for p in t) - VY[KD.query(np.mean(t, 0)[[0, 2]])[1]] + d["floor"] < 12: W.append((k, np.mean(t, 0).round(1).tolist(), round(g.intersection(U).area, 2)))
    print("over road or pavement:", len(W), sorted(W, key=lambda w: -w[2])[:12]); B = [q for q in d["boxes"]]; n = 0
    for q in B:
        x, z = q[1] - O[0], q[3] - O[-1]; u, v = x * math.cos(A) + z * math.sin(A), -x * math.sin(A) + z * math.cos(A); g = __import__("shapely").box(u - q[4] / 2, v - q[6] / 2, u + q[4] / 2, v + q[6] / 2); a = g.intersection(U).area
        if a > .05 and q[2] - q[5] / 2 + d["floor"] - G[..., 1].max() < 9: n += 1; print("  solid over it:", q[0], round(u, 1), round(v, 1), "top", round(q[2] + q[5] / 2, 1), "area", round(a, 1))

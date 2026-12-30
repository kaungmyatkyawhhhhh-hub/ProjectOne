"""python tower_check30.py <new.glb> : faces that lie in one plane (nearer than 0.045 studs), look the same way and overlap = flicker"""
import sys, collections
import numpy as np, trimesh
from shapely.geometry import Polygon
from shapely.strtree import STRtree
g = trimesh.load(sys.argv[1], process=False); T, K = [], []
for n in g.graph.nodes_geometry:
    M, k = g.graph[n]; m = g.geometry[k]; v = trimesh.transform_points(m.vertices, M)
    import json, struct
    T.append(v[m.faces]); K += [k.split("_")[1][:3]] * len(m.faces)
if len(sys.argv) > 2:                                  # the boxes' middles are in place.json (the file keeps every mesh round its own middle)
    C = {p["n"]: p["c"] for p in json.load(open(sys.argv[2]))["new"]}
    for i, n in enumerate(g.graph.nodes_geometry): T[i] = T[i] * [-1, 1, -1] + np.array(C[g.graph[n][1].split(".")[0]])
T = np.concatenate(T); N = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); L = np.linalg.norm(N, axis=1); N /= L[:, None]
O = np.array([T[:, 0].mean(), 0, T[0, 0, 2]]).round(); D = np.einsum("ij,ij->i", N, T[:, 0] - O); G = collections.defaultdict(list)
for i in range(len(T)): G[tuple(np.round(N[i], 2) + 0.)].append(i)
bad = collections.Counter(); eg = {}
for n, ids in G.items():
    n = N[ids[0]]; a = np.cross(n, [0, 1, 0] if abs(n[1]) < .9 else [1, 0, 0]); a /= np.linalg.norm(a); b = np.cross(n, a)
    P = [Polygon(np.c_[(T[i] - O) @ a, (T[i] - O) @ b]).buffer(-.03) for i in ids]; tr = STRtree(P)
    for x, i in enumerate(ids):
        if P[x].is_empty: continue
        for y in tr.query(P[x]):
            j = ids[y]
            if y > x and abs(N[i if L[i] > L[j] else j] @ (T[i].mean(0) - T[j].mean(0))) < .045 and P[x].intersection(P[y]).area > .15: q = tuple(sorted((K[i], K[j]))) + (('up' if n[1] > .9 else 'down' if n[1] < -.9 else 'side'),) + tuple(sorted(round(float(np.ptp(T[z][:, 1])), 1) for z in (i, j))); bad[q] += 1; eg.setdefault(q, []).append(T[i].mean(0).round(1).tolist())
print("overlapping faces:", sum(bad.values()), dict(bad)); [print(q, len(e), e[:: max(1, len(e) // 3)][:4]) for q, e in sorted(eg.items(), key=lambda t: -len(t[1]))[:25]]

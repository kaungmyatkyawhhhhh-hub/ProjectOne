"""mc31b_cut.py (round 2): the blade plants inside the lobby's glass front and the loose white steps out.
-> imports/sync/landmarks/mc31b/cut.glb, build/swarm31/plaza_melia/cutb.json (old mesh by size and middle -> new mesh, or gone)"""
import json, os
import numpy as np, shapely
from shapely.geometry import Polygon
import glb, mc31_spec as S, mc31_cut as X
IN = Polygon(S.HOT); parts, info = [], []


def loose(P):
    """number of the connected piece each triangle belongs to"""
    key = np.unique(P.reshape(-1, 3).round(2), axis=0, return_inverse=True)[1].reshape(-1, 3); r = np.arange(key.max() + 1)
    while True:
        m = r[key].min(1); q = r.copy(); np.minimum.at(q, key.ravel(), np.repeat(m, 3)); q = q[q]
        if (q == r).all(): return np.unique(r[key[:, 0]], return_inverse=True)[1]
        r = q


for n, m in sorted(X.now().items()):
    k = n.split("_")[0]; P = m["P"]
    if k == "MWH" and n.split("_")[1] == "mc1s39": out = np.ones(len(P), bool)
    elif k == "MIX" and n.split("_")[1] in ("i26h0", "i26h1", "i26h2"):
        c = P.mean(1); i = loose(P); w = np.maximum(np.bincount(i), 1); cx, cz = [np.bincount(i, c[:, a]) / w for a in (0, 2)]; d = np.array([IN.exterior.distance(shapely.Point(a, b)) for a, b in zip(cx, cz)]); ins = shapely.contains_xy(IN, cx, cz); top = np.full(len(w), -1e9); np.maximum.at(top, i, P[:, :, 1].max(1)); wx = np.zeros(len(w)); np.maximum.at(wx, i, np.ptp(P[:, :, 0], 1))
        out = ((np.where(ins, -d, d) > -7.5) & (cx < 34760))[i]
    elif k == "DRV" and n.split("_")[1] == "mc1gs89": c = P.mean(1); out = (c[:, 0] < 34652) & (c[:, 2] > 27690)      # the lane in front of the hotel (now under the stone floor); the ramps stay
    elif n.split("_")[1] in ("mc1s14", "mc1s70") and k in ("FAS", "SOF"):          # a leftover sheet of the old canopy hung over the door; these two were cut in round 1 already
        X.NAME[0] = n; a = ~X.go(k, P); m = {q: m[q][a] if q in "PUNC" else m[q] for q in m}; P = m["P"]; q = P.reshape(-1, 3); lo, hi = q.min(0), q.max(0); m["centre"], m["size"] = ((lo + hi) / 2).round(3).tolist(), (hi - lo).round(3).tolist()
        c = P.mean(1); out = (P[:, :, 0].min(1) < 34665) & (np.abs(c[:, 1] - 57.5) < 2)
    else: continue
    e = dict(k=k, was=n, s=m["size"], c=m["centre"], out=int(out.sum()), left=int((~out).sum()))
    if (~out).any():
        g = glb.Mesh(); A, U, N, C = [m[q][~out].reshape(-1, m[q].shape[2]) for q in "PUNC"]; g.P = [tuple(p) for p in A.tolist()]; g.U = [tuple(p) for p in U.tolist()]; g.N = [tuple(p) for p in N.tolist()]; g.C = [tuple(int(t) for t in p[:3]) for p in C.tolist()]; g.T = list(range(len(A)))
        lo, hi = A.min(0), A.max(0); e.update(n="CTB_%s_%d" % (k, len(parts)), nc=((lo + hi) / 2).round(3).tolist(), ns=(hi - lo).round(3).tolist()); parts.append((e["n"], g))
    q = P[out].reshape(-1, 3); info.append(e); print(n[:12], "out", e["out"], "left", e["left"], q.min(0).round(), q.max(0).round())
os.makedirs(os.path.join(X.MC, "mc31b"), exist_ok=True); glb.write_glb(os.path.join(X.MC, "mc31b", "cut.glb"), parts); json.dump(info, open(os.path.join(X.MY, "cutb.json"), "w"), indent=0)
r = dict(np.load(os.path.join(X.MY, "work", "rest.npz")))
B = X.now()
for e in info:
    n = e["was"]; k = "_".join(n.split("_")[:2]); r.pop(k, None)
for n, g in parts: r[n.split("_")[1] + "_" + n] = np.array(g.P, np.float32).reshape(-1, 3, 3)
np.savez_compressed(os.path.join(X.MY, "work", "restb.npz"), **r)

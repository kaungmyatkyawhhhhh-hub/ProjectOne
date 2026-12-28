"""The brief's checks on the finished car:  python check.py <car.npz from tools/cabins/dump_car.py>
sizes, part names, faces lit wrong, faces turned round, one-sided skin (the rules of tools/cars/shading.py, turned.py, sides.py) and flicker: two faces that
look the same way less than 3.5 mm apart."""
import sys, re, numpy as np
from scipy.spatial import cKDTree
Z = np.load(sys.argv[1]); G = {k[5:-2]: (Z[k].astype(float), Z[k[:-1] + "n"].astype(float)) for k in Z.files if k.startswith("game/") and k.endswith("/p")}
geo = lambda p: (lambda f, a: (f / np.maximum(a, 1e-12)[:, None], a / 2))(*(lambda f: (f, np.linalg.norm(f, axis=1)))(np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])))
print("parts", len(G), "tris", sum(len(p) for p, n in G.values()), "largest", max((len(p), k) for k, (p, n) in G.items())); A = np.concatenate([p.reshape(-1, 3) for p, n in G.values()]); print("box", A.min(0).round(3), A.max(0).round(3), "size", np.ptp(A, axis=0).round(3))
bad = [k for k in G if re.search("badge|logo|emblem|star", k, re.I)]; print("bad names:", bad or "none")
for k, (p, n) in G.items():
    f, a = geo(p); s = n.mean(1); s /= np.maximum(np.linalg.norm(s, axis=1, keepdims=True), 1e-9); e = np.linalg.norm(p - np.roll(p, 1, 1), axis=2).max(1); d = (n * f[:, None]).sum(2)
    w = (d.min(1) < .5) & (2 * a / np.maximum(e, 1e-9) / np.maximum(e, 1e-9) > .02) & (a > 2e-6); t = ((f * s).sum(1) < -.7) & (a > 1e-6)
    if a[w].sum() > 2e-4 or t.any(): print("LIT WRONG %-24s %4d faces %.4f m2 | TURNED %d %.5f m2" % (k, w.sum(), a[w].sum(), t.sum(), a[t].sum()), "at", p[w | t].mean((1))[np.argsort(-a[w | t])[:3]].round(2).tolist())
rng = np.random.default_rng(1)
def pts(p, step):
    a = geo(p)[1]; k = np.clip(np.ceil(a / step), 1, 400).astype(int); i = np.repeat(np.arange(len(p)), k); r = rng.random((len(i), 2)); m = r.sum(1) > 1; r[m] = 1 - r[m]; return p[i, 0] + (p[i, 1] - p[i, 0]) * r[:, :1] + (p[i, 2] - p[i, 0]) * r[:, 1:], i, (a / k)[i]
by = {}
for k, (p, n) in G.items(): by.setdefault(re.sub(r"(_p\d+|\.\d+)+$", "", k), []).append(p)
for k, v in by.items():
    P, _, a = pts(np.concatenate(v), .0004); q = P * [-1, 1, 1]; g = cKDTree(P).query(q, distance_upper_bound=.1)[0] > .05
    if a[g].sum() > .01: print("ONE-SIDED %-20s %.3f m2 near" % (k, a[g].sum()), P[g].min(0).round(2), P[g].max(0).round(2))
# flicker
T = np.concatenate([p for p, n in G.values()]); own = np.concatenate([np.full(len(p), i) for i, (p, n) in enumerate(G.values())]); names = list(G); f, a = geo(T); P, i, w = pts(T, .00006); t = cKDTree(P); hits = {}
for x, j in ((x, j) for x, j in enumerate(t.query_ball_point(P[::3], .0045))):
    x *= 3; j = np.array(j); d = P[j] - P[x]; n = f[i[x]]; h = np.abs(d @ n); side = np.linalg.norm(d - np.outer(d @ n, n), axis=1); k = (h > 1e-5) & (h < .0033) & (side < .0022) & (f[i[j]] @ n > .97) & (i[j] != i[x])
    if k.any():
        # neighbours on one bent skin share corners: not a double
        for y in j[k]:
            A1, B1 = T[i[x]], T[i[y]]
            if np.linalg.norm(A1[:, None] - B1[None], axis=2).min() < 1e-4: continue
            key = tuple(sorted((names[own[i[x]]], names[own[i[y]]]))); hits.setdefault(key, []).append((P[x], w[x] * 3)); break
print("FLICKER pairs:" if hits else "FLICKER: none")
for k, v in sorted(hits.items(), key=lambda q: -sum(b for a, b in q[1]))[:25]: q = np.array([a for a, b in v]); print("  %-50s %6.1f cm2" % (" + ".join(k), sum(b for a, b in v) * 1e4), "middle", np.median(np.abs(q) * [1, 0, 1] + q * [0, 1, 0], axis=0).round(2), q.min(0).round(2), q.max(0).round(2))

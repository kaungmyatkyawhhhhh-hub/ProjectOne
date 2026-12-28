"""LX 570: faces that lie on or closely under another face looking the same way (they flicker in the game). Needs Blender (its ray tree).
    blender -b --factory-startup -P lx570_flat.py          reads w/sorted.npz, writes w/covered.npz: cov (n) = share of the face with another
    same-looking face less than 3.5 mm over it, gap (n) = how far, by (n) = which triangle lies over it, twin (n) = a second copy of the same face"""
import os, sys
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
W = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")) + "/build/new4/lexis_lx570/w/"
src = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "sorted"
Z = np.load(W + src + ".npz"); P, part = Z["P"], Z["part"]; n = len(P); use = np.array([not (p.startswith("-") or p.startswith("LampFx")) for p in part])
f = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); A = np.linalg.norm(f, axis=1) / 2; F = f / np.maximum(2 * A, 1e-12)[:, None]
cen = np.round(np.sort(P.reshape(n, 9), axis=1) / 1e-3).astype(int); _, first, inv = np.unique(np.c_[cen, np.round(F).astype(int)], axis=0, return_index=True, return_inverse=True); inv = inv.ravel()
twin = (first[inv] != np.arange(n)) & use & use[first[inv]] & ((F * F[first[inv]]).sum(1) > .9)
idx = np.flatnonzero(use & ~twin & (A > 1e-9)); q = P[idx].astype(float)
tree = BVHTree.FromPolygons(q.reshape(-1, 3).tolist(), np.arange(len(idx) * 3).reshape(-1, 3).tolist(), all_triangles=True)
S = np.array([[1, 1, 1], [4, 1, 1], [1, 4, 1], [1, 1, 4], [2.4, 2.4, .3], [.3, 2.4, 2.4], [2.4, .3, 2.4]]); S /= S.sum(1, keepdims=True); H = .0035
cov, gap, by = np.zeros(n), np.full(n, 9.), np.full(n, -1)
for k, i in enumerate(idx):
    d = Vector(F[i]); c = 0
    for s in S:
        o = Vector(s @ P[i]) + d * H; left = H - 1e-5
        for _ in range(4):
            h = tree.ray_cast(o, -d, left)
            if h[0] is None: break
            if h[2] != k and F[idx[h[2]]] @ F[i] > .8: c += 1; g = left - h[3] + 1e-5; gap[i] = min(gap[i], g); by[i] = idx[h[2]]; break
            left -= h[3] + 1e-6; o = o - d * (h[3] + 1e-6)
            if left <= 0: break
    cov[i] = c / len(S)
np.savez(W + "covered.npz", cov=cov, gap=gap, by=by, twin=twin)
print("twins", twin.sum(), "covered whole", (cov > .99).sum(), "partly", ((cov > 0) & (cov < .99)).sum(), "area cm2 whole / partly", round(A[cov > .99].sum() * 1e4), round((A * cov)[cov < .99].sum() * 1e4))
import collections; c = collections.Counter()
for i in np.flatnonzero(cov > 0): c[(str(part[i]), str(part[by[i]]))] += A[i] * cov[i] * 1e4
for k, v in c.most_common(45): print(f"{k[0]:26} under {k[1]:26} {v:8.1f} cm2")

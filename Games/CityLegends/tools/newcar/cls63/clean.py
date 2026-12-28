"""Last pass over all parts: faces turned the wrong way, corners lit wrong, and skin that lies hidden less than 3.5 mm under other skin (it would flicker)."""
import numpy as np
from mathutils.bvhtree import BVHTree
from mathutils import Vector
from .lib import *

def door_zone(m): return (np.abs(m[:, 0]) > .60) & (m[:, 1] > -.87) & (m[:, 1] < 1.45) & (m[:, 2] > .285) & (m[:, 2] < 1.34)

def clean(G, gap=.0036):
    solid = [k for k in G if k.startswith(("Body_", "LampFx_")) and len(G[k][0])]; nt = nl = 0
    for k in solid:
        P, N, U = [x.copy() for x in G[k]]; f = facen(P); d = (f[:, None] * N).sum(2); t = d.max(1) < -.5
        for x in (P, N, U): x[t] = x[t][:, ::-1]
        nt += t.sum(); d[t] *= -1; w = d.min(1) < .5
        if w.any(): S = smooth(P, 40)[1] if len(smooth(P, 40)[1]) == len(P) else None; N[w] = S[w] if S is not None else np.repeat(facen(P)[w][:, None], 3, 1); nl += w.sum()
        G[k] = [P, N, U]
    T = np.concatenate([G[k][0] for k in solid]); own = np.concatenate([np.full(len(G[k][0]), i) for i, k in enumerate(solid)]); f = facen(T); bv = BVHTree.FromPolygons(T.reshape(-1, 3).tolist(), np.arange(len(T) * 3).reshape(-1, 3).tolist(), all_triangles=True)
    B = np.array([[.9, .05, .05], [.05, .9, .05], [.05, .05, .9], [.48, .48, .04], [.04, .48, .48], [.48, .04, .48], [1 / 3] * 3]); body = np.array([k.startswith("Body_") for k in solid])[own]; z = door_zone(T.mean(1)); gone = np.zeros(len(T), bool)
    lamp = np.array([k.startswith("LampFx") for k in solid])[own]
    for i in np.flatnonzero(body):
        n = Vector(f[i]); ok = True
        for p in B @ T[i]:
            o = Vector(p) + n * 1e-5; left = gap; hit = False
            for _ in range(4):
                h = bv.ray_cast(o, n, left)
                if h[0] is None: break
                j = h[2]
                if j != i and f[j] @ f[i] > .9 and (lamp[j] or not (z[i] or z[j])): hit = True; break
                left -= h[3] + 1e-5; o = h[0] + n * 1e-5
                if left <= 0: break
            if not hit: ok = False; break
        gone[i] = ok
    for i, k in enumerate(solid): q = ~gone[own == i]; G[k] = [x[q] for x in G[k]]
    print("CLEAN: turned", nt, "lit wrong", nl, "hidden under other skin", {k: int((gone & (own == i)).sum()) for i, k in enumerate(solid) if (gone & (own == i)).any()})

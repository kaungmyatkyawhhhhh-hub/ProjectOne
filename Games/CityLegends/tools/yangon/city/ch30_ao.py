"""ch30_ao.py: soft shadow for the corner colours, in Blender (blender -b -P ch30_ao.py -- in.npz out.npy). Each triangle corner looks
out in 40 directions; what is blocked within 22 studs makes it darker. cityhall30.py calls it."""
import sys, math, numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
a, b = sys.argv[sys.argv.index("--") + 1:][:2]
T = np.load(a)["T"].astype(float); n = len(T)                       # (n, 3, 3), y up
ground = np.array([[[-900, 0, -900], [900, 0, 900], [900, 0, -900]], [[-900, 0, -900], [-900, 0, 900], [900, 0, 900]]], float)
A = np.concatenate([T, ground]); V = [tuple(p) for p in A.reshape(-1, 3)]
bvh = BVHTree.FromPolygons(V, [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(len(A))])
K = 40; g = math.pi * (3 - 5 ** .5); D = [(math.sqrt(1 - z * z) * math.cos(i * g), math.sqrt(1 - z * z) * math.sin(i * g), z) for i in range(K) for z in [math.sqrt((i + .5) / K)]]   # cosine-weighted
N = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); N /= np.linalg.norm(N, axis=1)[:, None] + 1e-12
out = np.ones((n, 3)); seen = {}
for i in range(n):
    nn = Vector(N[i]); t = nn.orthogonal().normalized(); bt = nn.cross(t); c = T[i].mean(0)
    for j in range(3):
        p = T[i, j]; q = c - p; l = np.linalg.norm(q); q = p + q * min(.3, .5 / (l + 1e-9)); key = (*np.round(q, 1), *np.round(N[i], 1))
        if key not in seen:
            o = Vector(q) + nn * .04; h = 0.0
            for d in D:
                r = bvh.ray_cast(o, t * d[0] + bt * d[1] + nn * d[2], 22.0)
                if r[0] is not None: h += 1 - r[3] / 22.0 * .8
            seen[key] = 1 - h / K
        out[i, j] = seen[key]
np.save(b, out); print("ao", n, "mean", out.mean().round(3))

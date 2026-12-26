"""Medians (26 Dec 2026): real Yangon has grass only on wide ones; a thin strip is concrete, and so is a barrier (the old meshes had
grass on the barrier walls too).
    python median_split.py <work dir>      OT.npy OK.npy (kind 2) -> <work dir>/mg/<cell>.npz: MG = grass, MC = concrete
A triangle is grass when it lies where the median is at least WIDE studs across."""
import os, sys, time
from collections import defaultdict
import numpy as np
import shapely
CELL, WIDE = 1536.0, 7.0

t0, w = time.time(), sys.argv[1]
K = np.load(os.path.join(w, 'OK.npy'))
T = np.asarray(np.load(os.path.join(w, 'OT.npy'), mmap_mode='r')[np.flatnonzero(K == 2)])
n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
L = np.linalg.norm(n, axis=1)
T, n, L = T[L > 1e-5], n[L > 1e-5], L[L > 1e-5]
up = np.flatnonzero(n[:, 1] > 0.5 * L)
G = shapely.make_valid(shapely.polygons(T[up][:, :, [0, 2]]))
i, j = shapely.STRtree(G).query(G, predicate='dwithin', distance=0.05)
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
y = T[up][:, :, 1].mean(1)
m = np.abs(y[i] - y[j]) < 1.0
lab = connected_components(coo_matrix((np.ones(m.sum()), (i[m], j[m])), shape=(len(G), len(G))), directed=False)[1]
wide = []
for c in np.split(np.argsort(lab, kind='stable'), np.cumsum(np.bincount(lab))[:-1]):
    g = shapely.union_all(G[c]).buffer(0.1)
    o = g.buffer(-WIDE / 2)
    if not o.is_empty:
        o = o.buffer(WIDE / 2 + 0.8).intersection(g.buffer(0.3))        # with its rounded ends
        wide += [p for p in shapely.get_parts(o) if p.area > 60]
c = T.mean(1)
q = np.zeros(len(T), bool)
q[np.unique(shapely.STRtree(wide).query(shapely.points(c[:, [0, 2]]), predicate='intersects')[0])] = True
cell = np.floor(c[:, [0, 2]] / CELL).astype(int)
D = defaultdict(list)
for k, x in enumerate(map(tuple, cell)):
    D[x].append(k)
os.makedirs(os.path.join(w, 'mg'), exist_ok=True)
for x, k in D.items():
    k = np.array(k)
    np.savez(os.path.join(w, 'mg', '%dx%d.npz' % x), **{a: T[k[b]] for a, b in (('MG', q[k]), ('MC', ~q[k])) if b.any()})
a = np.bincount(q[up], L[up] / 2)
print('triangles grass', q.sum(), 'concrete', (~q).sum(), '| top, sq studs: concrete', a[0].round(), 'grass', a[1].round(), '| cells', len(D), round(time.time() - t0), 's')

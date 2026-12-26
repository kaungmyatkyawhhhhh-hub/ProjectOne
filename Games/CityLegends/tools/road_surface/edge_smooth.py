"""Straight edges for road that was filled in (26 Dec 2026): hole_fill.py follows the driving boxes, so its edge is a saw and
strips of grass stay between two boxes. On the finished npz/: teeth off, strips under 14 studs closed, the edge drawn straight.
    python edge_smooth.py <work dir> [--dry] [--pic out.png x,z ...]        once, after one_surface.py, before road_drape.py"""
import glob, os, sys, time
import numpy as np
import shapely
from scipy.spatial import cKDTree
from road_clean import polys
W, dry, t0 = sys.argv[1], '--dry' in sys.argv, time.time()
KN, RAD, CELL = ['R', 'RA', 'RC', 'RU'], 7.0, 1536
files = {tuple(map(int, os.path.basename(f)[:-4].replace('Cell_', '').split('x'))): f for f in glob.glob(os.path.join(W, 'npz', '*.npz'))}
T, K, F = [], [], []
for c, f in files.items():
    z = np.load(f)
    for k in z.files:
        T.append(z[k]); K.append(np.full(len(z[k]), KN.index(k))); F += [c] * len(z[k])
T, K, F = np.concatenate(T), np.concatenate(K), np.array(F)
G = shapely.polygons(T[:, :, [0, 2]])
tree, y = shapely.STRtree(G), T[:, :, 1].mean(1)
OK, ot, ob = (np.load(os.path.join(W, n + '.npy'), mmap_mode='r') for n in ('OK', 'OT', 'ob'))
n0 = len(np.load(os.path.join(W, 'T_v2.npy'), mmap_mode='r'))
N = np.array(np.load(os.path.join(W, 'T.npy'), mmap_mode='r')[n0:])
P = shapely.get_parts(shapely.union_all(shapely.buffer(shapely.polygons(N[:, :, [0, 2]]), 0.05)).buffer(4)).tolist()
ny = cKDTree(N.reshape(-1, 3)[:, [0, 2]])
hy = N.reshape(-1, 3)[:, 1]
mk = np.flatnonzero((np.asarray(OK) <= 3))
mb = np.asarray(ob)[mk]
drop, new, nk, stats, U1 = set(), [], [], [0, 0.0, 0, 0.0], {}
for p in P:
    core = p.buffer(-4)
    if core.area < 60:
        continue
    Z = p.buffer(12)
    lev = lambda q: hy[ny.query(q)[1]]
    i = tree.query(Z, predicate='intersects')
    i = i[np.abs(y[i] - lev(T[i][:, :, [0, 2]].mean(1))) < 3]
    if not len(i):
        continue
    U = shapely.union_all(shapely.buffer(G[i], 0.02))
    b = Z.bounds
    m = mk[(mb[:, 0] <= b[2]) & (mb[:, 2] >= b[0]) & (mb[:, 1] <= b[3]) & (mb[:, 3] >= b[1])]
    g = np.asarray(ot[m]) if len(m) else np.zeros((0, 3, 3))
    if len(g):
        n = np.cross(g[:, 1] - g[:, 0], g[:, 2] - g[:, 0])
        g = g[(n[:, 1] > 0.5 * np.linalg.norm(n, axis=1)) & (np.abs(g[:, :, 1].mean(1) - lev(g[:, :, [0, 2]].mean(1))) < 4)]
    M = shapely.union_all(shapely.make_valid(shapely.buffer(shapely.polygons(g[:, :, [0, 2]]), 0.05))) if len(g) else shapely.Polygon()
    V = U.union(M)
    S = V.buffer(RAD).buffer(-2 * RAD).buffer(RAD).simplify(1.0)
    near = core.buffer(1.5)
    add = [q for q in polys(S.difference(V).intersection(core.buffer(9)))
           if q.area > 0.3 and q.buffer(0.2).intersection(near).area > 0.15 * q.area and q.boundary.intersection(U.buffer(0.1)).length > 0.35 * q.length]
    cut = [q for q in polys(U.difference(S.buffer(0.02)).intersection(near)) if q.area > 0.3 and q.distance(M) > 0.3]
    U1[p] = (U, add, cut)
    if cut:
        C = shapely.union_all(cut)
        for j in i[shapely.intersects(G[i], C)]:
            if j in drop:
                continue
            drop.add(j)
            t = T[j]
            A = np.linalg.lstsq(np.column_stack([t[:, [0, 2]] - t[0, [0, 2]], np.ones(3)]), t[:, 1], rcond=None)[0]
            for q in polys(G[j].difference(C)):
                for d in shapely.get_parts(shapely.constrained_delaunay_triangles(q)):
                    x = shapely.get_coordinates(d)[:3]
                    if d.area > 0.005:
                        new.append(np.stack([x[:, 0], (x - t[0, [0, 2]]) @ A[:2] + A[2], x[:, 1]], 1)); nk.append(K[j])
        stats[0] += len(cut); stats[1] += C.area
    if add:
        tv = cKDTree(T[i].reshape(-1, 3)[:, [0, 2]]); tyy = T[i].reshape(-1, 3)[:, 1]
        for q in add:
            j = i[shapely.intersects(G[i], q.buffer(0.3))]
            k = int(np.argmax(np.bincount(K[j], shapely.area(G[j]), 4))) if len(j) else 0
            for d in shapely.get_parts(shapely.constrained_delaunay_triangles(q.segmentize(16))):
                x = shapely.get_coordinates(d)[:3]
                if d.area > 0.005:
                    new.append(np.stack([x[:, 0], tyy[tv.query(x)[1]], x[:, 1]], 1)); nk.append(k)
        stats[2] += len(add); stats[3] += sum(q.area for q in add)
new, nk = np.array(new), np.array(nk)
n = np.cross(new[:, 1] - new[:, 0], new[:, 2] - new[:, 0])[:, 1]
new[n < 0] = new[n < 0][:, [0, 2, 1]]
print('teeth off %d (%.0f sq studs), strips closed %d (%.0f sq studs), triangles out %d in %d, %.0f s' % (*stats, len(drop), len(new), time.time() - t0))
if '--pic' in sys.argv:
    import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
    a = sys.argv[sys.argv.index('--pic') + 1:]
    fig, ax = plt.subplots(1, len(a) - 1, figsize=(7 * (len(a) - 1), 7))
    for X, s in zip(np.atleast_1d(ax), a[1:]):
        x, z = map(float, s.split(','))
        for U, add, cut in (v for q, v in U1.items() if q.distance(shapely.Point(x, z)) < 90):
            for l, c in (([U], '#777'), (add, '#2a2'), (cut, '#e22')):
                for q in l:
                    for r in polys(q):
                        X.fill(*r.exterior.xy, color=c, lw=0)
                        for h in r.interiors: X.fill(*h.xy, color='w', lw=0)
        X.set_xlim(x - 90, x + 90); X.set_ylim(z + 90, z - 90); X.set_aspect('equal'); X.set_title(s)
    plt.tight_layout(); plt.savefig(a[0], dpi=60)
if not dry:
    keep = np.ones(len(T), bool); keep[list(drop)] = False
    nc = np.floor(new.mean(1)[:, [0, 2]] / CELL).astype(int)
    ch = {tuple(F[j]) for j in drop} | {tuple(c) for c in nc}
    for c in ch:
        f = files.get(c) or os.path.join(W, 'npz', os.path.basename(next(iter(files.values()))).replace('%dx%d' % next(iter(files)), '%dx%d' % c))
        o, w = (F == c).all(1) & keep, (nc == c).all(1)
        np.savez(f, **{KN[k]: np.concatenate([T[o & (K == k)], new[w & (nk == k)]]).astype(T.dtype) for k in range(4) if (o & (K == k)).any() or (w & (nk == k)).any()})
    print('cells changed', len(ch))

"""One surface per street (26 Dec 2026): on the finished roads (npz/, road_rebuild.py) a patch of asphalt in a concrete street, or a scrap
of concrete in asphalt, takes the street's surface. Lane paint keeps a patch asphalt.
    python one_surface.py <work dir> [--dry]        changes npz/*.npz (once a rebuild)"""
import collections, glob, os, sys, time
import numpy as np
import shapely
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
W, dry, t0 = sys.argv[1], '--dry' in sys.argv, time.time()
KN = ['R', 'RA', 'RC', 'RU']
files = sorted(glob.glob(os.path.join(W, 'npz', '*.npz')))
T, K, F = [], [], []
for i, f in enumerate(files):
    z = np.load(f)
    for k in z.files:
        T.append(z[k])
        K.append(np.full(len(z[k]), KN.index(k)))
        F.append(np.full(len(z[k]), i))
T, K, F = np.concatenate(T), np.concatenate(K), np.concatenate(F)
A = np.abs(np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])[:, 1]) / 2
y = T[:, :, 1].mean(1)
G = shapely.polygons(T[:, :, [0, 2]])
tree = shapely.STRtree(G)
# neighbours = a common edge (or part of one)
E = np.stack([T, np.roll(T, -1, 1)], 2).reshape(-1, 2, 3)
L = np.linalg.norm(E[:, 1] - E[:, 0], axis=1)
q = np.round(E * 50).astype(np.int64)
s = (q[:, 0, 0] > q[:, 1, 0]) | ((q[:, 0, 0] == q[:, 1, 0]) & (q[:, 0, 2] > q[:, 1, 2]))
q[s] = q[s][:, ::-1]
u, inv = np.unique(q.reshape(-1, 6), axis=0, return_inverse=True)
inv = inv.ravel()
o = np.argsort(inv, kind='stable')
m = inv[o][1:] == inv[o][:-1]
I, J, EL = o[:-1][m] // 3, o[1:][m] // 3, L[o[:-1][m]]
print(len(files), 'cells', len(T), 'triangles', len(I), 'shared edges', round(time.time() - t0), 's', flush=True)
OK = np.load(os.path.join(W, 'OK.npy'), mmap_mode='r')
OT = np.load(os.path.join(W, 'OT.npy'), mmap_mode='r')[np.asarray(OK) >= 4].mean(1)
ii, jj = tree.query(shapely.points(OT[:, [0, 2]]), predicate='within')
hit = jj[np.abs(OT[ii, 1] - y[jj]) < 1.5]
paint = np.bincount(hit, minlength=len(T))
K0, log, LT = K.copy(), [], L.reshape(-1, 3).sum(1)
for turn in range(4):
    same = K[I] == K[J]
    lab = connected_components(coo_matrix((np.ones(int(same.sum()), np.int8), (I[same], J[same])), shape=(len(T), len(T))), directed=False)[1]
    n = lab.max() + 1
    ca, pp = np.bincount(lab, A, n), np.bincount(lab, paint, n)
    a, b, w = I[~same], J[~same], EL[~same]
    v, best = np.zeros((n, 4)), np.zeros((n, 4))
    for p, r in ((a, b), (b, a)):
        np.add.at(v, (lab[p], K[r]), w)
        np.maximum.at(best, (lab[p], K[r]), ca[lab[r]])
    kk = np.zeros(n, int)
    kk[lab] = K
    to = v.argmax(1)
    rim = np.maximum(np.bincount(lab, LT, n) - 2 * np.bincount(lab[I[same]], EL[same], n), 1)      # length of its edge
    part = v.max(1) / rim                    # how much of the edge touches the other surface
    # asphalt in a concrete street: up to 5,000 sq studs; concrete is also a real side street (one end or both on the asphalt): only scraps
    small = np.where(kk == 2, (ca < 900) & (part > 0.2) | (ca < 3000) & (part > 0.4), np.where(to == 2, ca < 5000, ca < 3000))
    go = small & (v.max(1) > 6) & (best[np.arange(n), to] > ca) & (to != 3) & (kk != 3) & ~((kk != 2) & (pp > 0.004 * ca))
    print('turn', turn, 'patches', int(go.sum()), 'sq studs', round(ca[go].sum()), dict(collections.Counter('%s->%s' % (KN[p], KN[r]) for p, r in zip(kk[go], to[go]))), flush=True)
    if not go.any():
        break
    for c in np.argsort(-ca * go)[:6]:
        if go[c]:
            t = np.flatnonzero(lab == c)
            log.append((round(ca[c]), round(float(part[c]), 2), KN[kk[c]], KN[to[c]], [round(float(x)) for x in np.average(T[t].mean(1), 0, A[t] + 1e-9)]))
    K = np.where(go[lab], to[lab], K)
print('biggest', log[:12])
ch = np.unique(F[K != K0])
print('cells changed', len(ch), 'sq studs', round(A[K != K0].sum()), round(time.time() - t0), 's')
if not dry:
    for i in ch:
        np.savez(files[i], **{KN[k]: T[(F == i) & (K == k)] for k in range(4) if ((F == i) & (K == k)).any()})

"""Is every piece of the old road still there? (26 Dec 2026)
    python road_cover_check.py <work dir> [cells]     points every 2 studs on the old road (T.npy, flat pieces only): is there new
road within 1.3 studs up or down? Prints missing studs and the biggest missing patches; also new road where the old had none."""
import json, os, sys, time
from multiprocessing import Pool
import numpy as np
import shapely
import road_gap_check as rg
from road_clean import lift
CELL = 1536.0


def init(w):
    global W, T, tb
    W, T, tb = w, np.load(os.path.join(w, 'T.npy'), mmap_mode='r'), np.load(os.path.join(w, 'tb.npy'))
    rg.init(w, 'new')


def flat(t):
    n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
    return t[(np.hypot(n[:, 0], n[:, 2]) < 0.6 * np.abs(n[:, 1])) & (np.abs(n[:, 1]) > 1e-3)]


def lacks(A, B, box):
    """grid points on A with nothing of B within 1.3 studs -> (n, 3)"""
    x, z = np.meshgrid(np.arange(box[0] + 0.37, box[2], 2.0), np.arange(box[1] + 0.61, box[3], 2.0))
    p = shapely.points(x.ravel(), z.ravel())
    q = shapely.get_coordinates(p)
    i, j = shapely.STRtree(p).query(shapely.polygons(A[:, :, [0, 2]]), predicate='intersects')
    y = lift(A[i], q[j])
    k = np.unique(np.stack([j, np.round(y / 1.5)], 1).astype(int), axis=0, return_index=True)[1]
    j, y = j[k], y[k]
    if not len(j):
        return np.zeros((0, 3)), 0
    P = np.stack([q[j, 0], y, q[j, 1]], 1)
    ok = np.zeros(len(P), bool)
    if len(B):
        a, b = shapely.STRtree(shapely.polygons(B[:, :, [0, 2]])).query(shapely.points(P[:, [0, 2]]), predicate='dwithin', distance=0.3)
        d = np.abs(lift(B[b], P[a][:, [0, 2]]) - P[a, 1])
        ok[a[d < 1.3]] = True
    return P[~ok], len(P)


def one(cell):
    cx, cz = map(int, cell.split('x'))
    b = (cx * CELL, cz * CELL, (cx + 1) * CELL, (cz + 1) * CELL)
    i = np.flatnonzero((tb[:, 0] <= b[2]) & (tb[:, 2] >= b[0]) & (tb[:, 1] <= b[3]) & (tb[:, 3] >= b[1]))
    O, N = flat(np.asarray(T[i])), rg.road(cell)
    N = N if len(N) else np.zeros((0, 3, 3))
    gone, n = lacks(O, N, b)
    more, _ = lacks(flat(N), O, b) if len(N) else (np.zeros((0, 3)), 0)
    return cell, n, gone, more


def patches(P, gap=3.1):
    if not len(P):
        return []
    from scipy.spatial import cKDTree
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    e = cKDTree(P).query_pairs(gap, output_type='ndarray')
    l = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(len(P), len(P))), directed=False)[1]
    return sorted(((int((l == k).sum()) * 4, *P[l == k].mean(0).round(0).astype(int).tolist()) for k in np.flatnonzero(np.bincount(l) >= 5)), reverse=True)


if __name__ == '__main__':
    t0, w = time.time(), sys.argv[1]
    cells = sys.argv[2].split(',') if len(sys.argv) > 2 else sorted(f[:-4] for f in os.listdir(os.path.join(w, 'npz')) if f.endswith('.npz'))
    with Pool(int(os.environ.get("PROCS", 8)), init, (w,)) as p:
        R = list(p.imap_unordered(one, cells))
    n = sum(r[1] for r in R) * 4
    for k, name in ((2, 'old road gone'), (3, 'new road where none was')):
        a = sum(len(r[k]) for r in R) * 4
        L = sorted((q + (r[0],) for r in R for q in patches(r[k])), reverse=True)
        print(name, a, 'sq studs of', n, f'({100 * a / max(n, 1):.3f}%) patches of 20+:', len(L), L[:14])
        json.dump(L, open(os.path.join(w, 'cover_%s.json' % ('gone' if k == 2 else 'more')), 'w'))
    print(round(time.time() - t0), 's')

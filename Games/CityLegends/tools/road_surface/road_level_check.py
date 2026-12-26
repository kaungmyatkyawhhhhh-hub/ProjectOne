"""Does the road you see lie where cars drive? (26 Dec 2026)
    python road_level_check.py <work dir> old|new [cells]     a point every 4 studs on every box cars drive on (boxes_nov.npy):
distance from the box to the road you see at that level; prints how many points are off by more than 0.35, 0.7 and 1.2 studs after
taking out the place's usual distance (median within 16 studs), and the worst cells. Independent of road_rebuild's own numbers."""
import collections, json, os, sys, time
from multiprocessing import Pool
import numpy as np
import shapely
from scipy.spatial import cKDTree
import road_gap_check as rg
from road_clean import lift
CELL = 1536.0


def one(cell):
    T = rg.road(cell)
    if not len(T):
        return cell, 0, [0, 0, 0], []
    cx, cz = map(int, cell.split('x'))
    b = np.load(os.path.join(rg.W, 'boxes_nov.npy'))
    r = np.hypot(b[:, 3], b[:, 5]) / 2 + b[:, 6]
    b = b[(b[:, 0] > cx * CELL - r) & (b[:, 0] < (cx + 1) * CELL + r) & (b[:, 2] > cz * CELL - r) & (b[:, 2] < (cz + 1) * CELL + r)]
    P = []
    for q in b:
        L = np.hypot(q[3], q[5])
        a, w = np.meshgrid(np.arange(-L / 2 + 1, L / 2, 4), np.arange(-q[6] / 2 + 1.5, q[6] / 2 - 1, 4))
        a, w = a.ravel(), w.ravel()
        P.append(np.stack([q[0] + (a * q[3] - w * q[5]) / L, q[1] + a / L * q[4], q[2] + (a * q[5] + w * q[3]) / L], 1))
    if not P:
        return cell, 0, [0, 0, 0], []
    P = np.concatenate(P)
    P = P[(P[:, 0] >= cx * CELL) & (P[:, 0] < (cx + 1) * CELL) & (P[:, 2] >= cz * CELL) & (P[:, 2] < (cz + 1) * CELL)]
    i, j = shapely.STRtree(shapely.polygons(T[:, :, [0, 2]])).query(shapely.points(P[:, [0, 2]]), predicate='intersects')
    d = lift(T[j], P[i][:, [0, 2]]) - P[i, 1]
    m = np.abs(d) < 3
    i, d = i[m], d[m]
    if len(i) < 8:
        return cell, 0, [0, 0, 0], []
    X = P[i]
    dd, n = cKDTree(X).query(X, k=min(90, len(X)), distance_upper_bound=16)
    e = np.abs(d - np.nanmedian(np.where(np.isfinite(dd), np.append(d, np.nan)[n], np.nan), axis=1))
    k = np.argsort(-e)[:5]
    return cell, len(e), [int((e > t).sum()) for t in (0.35, 0.7, 1.2)], [[round(float(e[q]), 2)] + X[q].round(0).tolist() for q in k]


if __name__ == '__main__':
    w, m = sys.argv[1:3]
    t0 = time.time()
    cells = sorted(f[:-4] for f in os.listdir(os.path.join(w, 'npz')) if f.endswith('.npz'))
    if len(sys.argv) > 3:
        cells = sys.argv[3].split(',')
    with Pool(int(os.environ.get("PROCS", 8)), rg.init, (w, m)) as p:
        R = list(p.imap_unordered(one, cells))
    n = sum(r[1] for r in R)
    s = np.sum([r[2] for r in R], 0)
    print(m, 'points', n, '| off by more than 0.35:', s[0], '0.7:', s[1], '1.2:', s[2], '| share', round(100 * s[0] / max(n, 1), 2), '% |', round(time.time() - t0), 's')
    for r in sorted(R, key=lambda r: -r[2][1])[:6]:
        print('  ', r[0], r[1], r[2], r[3][:3])

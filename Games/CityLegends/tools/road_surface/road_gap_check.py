"""Independent check of a road surface: walks over the finished triangles and finds every open edge inside the road (26 Dec 2026).
    python road_gap_check.py <work dir> old|new      old = T.npy, new = npz/*.npz
For each cell it drops a fine net of points (1 stud) along every open edge, 0.05 to either side: a point with no road, kerb,
pavement, median or barrier at its level, but with road 0.4 further on = a slit or hole a player can see. Counts places (4-stud squares)."""
import collections, json, os, sys, time
from multiprocessing import Pool
import numpy as np
import shapely
CELL = 1536.0


def init(w, m):
    global W, M, A
    W, M = w, m
    A = {k: np.load(os.path.join(W, k + '.npy'), mmap_mode='r') for k in ('OT', 'OK', 'ob')}
    if m == 'old':
        A['T'], A['tb'] = np.load(os.path.join(W, 'T.npy'), mmap_mode='r'), np.load(os.path.join(W, 'tb.npy'))


def road(cell):
    cx, cz = map(int, cell.split('x'))
    if M == 'old':
        b = A['tb']
        i = np.flatnonzero((b[:, 0] <= (cx + 1) * CELL + 2) & (b[:, 2] >= cx * CELL - 2) & (b[:, 1] <= (cz + 1) * CELL + 2) & (b[:, 3] >= cz * CELL - 2))
        return np.asarray(A['T'][i])
    out = []
    for i in (-1, 0, 1):
        for k in (-1, 0, 1):
            f = os.path.join(W, 'npz', f'{cx + i}x{cz + k}.npz')
            if os.path.exists(f):
                z = np.load(f)
                for q in z.files:
                    t = z[q]
                    if i or k:
                        lo, hi = t[:, :, [0, 2]].min(1), t[:, :, [0, 2]].max(1)
                        t = t[(lo[:, 0] <= (cx + 1) * CELL + 2) & (hi[:, 0] >= cx * CELL - 2) & (lo[:, 1] <= (cz + 1) * CELL + 2) & (hi[:, 1] >= cz * CELL - 2)]
                    out.append(t)
    return np.concatenate(out) if out else np.zeros((0, 3, 3))


def one(cell):
    T = road(cell)
    if not len(T):
        return cell, 0, []
    cx, cz = map(int, cell.split('x'))
    k = np.unique(np.round(T.reshape(-1, 3) * 100).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1, 3)
    e = np.concatenate([k[:, [0, 1]], k[:, [1, 2]], k[:, [2, 0]]])
    P = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]])
    s = np.sort(e, 1)
    _, inv, cnt = np.unique(s, axis=0, return_inverse=True, return_counts=True)
    P = P[cnt[inv.reshape(-1)] == 1]
    d = P[:, 1] - P[:, 0]
    L = np.hypot(d[:, 0], d[:, 2])
    m = L > 0.05
    P, d, L = P[m], d[m], L[m]
    n = np.maximum(1, np.ceil(L / 1.5).astype(int))
    r = np.repeat(np.arange(len(P)), n)
    t = (np.arange(len(r)) - np.repeat(np.cumsum(n) - n, n) + 0.5) / n[r]
    q = P[r, 0] + d[r] * t[:, None]
    o = np.stack([-d[:, 2], d[:, 0]], 1)[r] / L[r][:, None]
    G = shapely.polygons(T[:, :, [0, 2]])
    y0, y1 = T[:, :, 1].min(1) - 0.6, T[:, :, 1].max(1) + 0.6
    tree = shapely.STRtree(G)
    i = np.flatnonzero((A['ob'][:, 0] <= (cx + 1) * CELL + 2) & (A['ob'][:, 2] >= cx * CELL - 2) & (A['ob'][:, 1] <= (cz + 1) * CELL + 2) & (A['ob'][:, 3] >= cz * CELL - 2) & (A['OK'] <= 3))
    O = np.asarray(A['OT'][i])
    otree = shapely.STRtree(shapely.polygons(O[:, :, [0, 2]]))
    oy = O[:, :, 1].max(1)

    def on(tr, a, b, xz, y):
        i, j = tr.query(shapely.points(xz), predicate='intersects')
        ok = (a[j] <= y[i]) & (b[j] >= y[i])
        out = np.zeros(len(xz), bool)
        out[i[ok]] = True
        return out
    bad = []
    inside = (q[:, 0] >= cx * CELL) & (q[:, 0] < (cx + 1) * CELL) & (q[:, 2] >= cz * CELL) & (q[:, 2] < (cz + 1) * CELL)
    q, o = q[inside], o[inside]
    for sgn in (-1, 1):
        a = q[:, [0, 2]] + sgn * o * 0.03
        free = ~on(tree, y0, y1, a, q[:, 1])
        f = np.flatnonzero(free)
        f = f[~on(otree, oy - 8, oy + 1.5, a[f], q[f, 1])]
        for far in (0.25, 0.8, 2.0):
            if len(f):
                hit = on(tree, y0, y1, q[f][:, [0, 2]] + sgn * o[f] * far, q[f, 1])
                bad.append(q[f[hit]])
                f = f[~hit]
    b = np.concatenate(bad) if bad else np.zeros((0, 3))
    u, i = np.unique(np.floor(b[:, [0, 2]] / 4), axis=0, return_index=True)
    return cell, len(b), np.round(b[i], 1).tolist()


if __name__ == '__main__':
    w, m = sys.argv[1:3]
    t0 = time.time()
    b = np.load(os.path.join(w, 'tb.npy'))
    cells = collections.Counter(map(tuple, np.floor(b[:, :2] / CELL).astype(int).tolist()))
    cells = [f'{x}x{z}' for (x, z), _ in cells.most_common()]
    only = sys.argv[3].split(',') if len(sys.argv) > 3 else None
    cells = [c for c in cells if not only or c in only]
    R = {}
    with Pool(int(os.environ.get("PROCS", 8)), init, (w, m)) as p:
        for c, n, l in p.imap_unordered(one, cells):
            R[c] = l
    json.dump(R, open(os.path.join(w, 'gaps_%s.json' % m), 'w'))
    print(m, 'cells', len(R), 'places with a gap in the road', sum(map(len, R.values())), 'worst', sorted(((len(v), k) for k, v in R.items()), reverse=True)[:5], round(time.time() - t0), 's')

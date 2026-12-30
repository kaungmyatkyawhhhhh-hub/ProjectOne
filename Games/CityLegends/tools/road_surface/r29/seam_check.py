"""python seam_check.py <before> <after> [fix]   same ground, same heights, no overlap, no open T-joints after seam_cut.py (31 Dec 2026)
fix: a triangle with a new corner in the middle of its edge is split there, so no hairline can open"""
import collections, glob, os, sys
import numpy as np
import shapely
from scipy.spatial import cKDTree
KINDS = ('R', 'RA', 'RC', 'RU')


def cell(f):
    d = np.load(f)
    return {k: d[k] for k in d.files}


def mid(T, V):
    """(triangle, edge, point) with a point of V inside an edge of T"""
    A, B = T.reshape(-1, 3), np.roll(T, -1, 1).reshape(-1, 3)
    tr = shapely.STRtree(shapely.points(V[:, [0, 2]]))
    L = shapely.linestrings(np.stack([A[:, [0, 2]], B[:, [0, 2]]], 1))
    e, p = tr.query(L, predicate='dwithin', distance=.004)
    d = B[e] - A[e]
    s = ((V[p] - A[e]) * d).sum(1) / np.maximum((d * d).sum(1), 1e-9)
    n = np.linalg.norm(d, axis=1)
    ok = (s * n > .01) & ((1 - s) * n > .01) & (np.linalg.norm(A[e] + d * s[:, None] - V[p], axis=1) < .02)
    return e[ok] // 3, e[ok] % 3, p[ok]


def whole(X, Y):
    """a triangle whose pieces all ended up on the same surface is put back in one piece"""
    n = 0
    a, b = np.concatenate(list(X.values())), [k for k in Y if len(Y[k])]
    T, K = np.concatenate([Y[k] for k in b]), np.repeat(b, [len(Y[k]) for k in b])
    have = {t.tobytes() for t in T}
    old = {t.tobytes() for t in a}
    lost = np.array([t for t in a if t.tobytes() not in have])
    piece = np.flatnonzero([t.tobytes() not in old for t in T])
    if not len(lost) or not len(piece):
        return Y, 0
    m = T[piece].mean(1)
    i, j = shapely.STRtree(shapely.polygons(lost[:, :, [0, 2]])).query(shapely.points(m[:, [0, 2]]), predicate='intersects')
    nn = np.cross(lost[:, 1] - lost[:, 0], lost[:, 2] - lost[:, 0])
    ok = np.abs(((m[i] - lost[j, 0]) * nn[j]).sum(1)) < .02 * np.linalg.norm(nn[j], axis=1)
    i, j = i[ok], j[ok]
    ar = lambda t: np.abs(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])[:, 1])
    gone, back = set(), collections.defaultdict(list)
    for u in np.unique(j):
        p = piece[i[j == u]]
        if len(set(K[p])) == 1 and len(p) > 1 and abs(ar(T[p]).sum() - ar(lost[u:u + 1])[0]) < .02 and not gone & set(p.tolist()):
            gone |= set(p.tolist())
            back[K[p[0]]].append(lost[u])
            n += len(p) - 1
    keep = np.ones(len(T), bool)
    keep[list(gone)] = False
    return {k: np.concatenate([T[keep & (K == k)]] + ([np.array(back[k])] if k in back else [])) for k in Y}, n


def main(old, new, fix=''):
    F = [os.path.basename(f)[:-4] for f in glob.glob(os.path.join(new, 'npz', '*.npz'))]
    X, Y = ({c: cell(os.path.join(w, 'npz', c + '.npz')) for c in F} for w in (old, new))
    diff = [c for c in F if any(not np.array_equal(X[c].get(k), Y[c].get(k)) for k in {*X[c], *Y[c]})]
    if fix:
        n = 0
        for c in diff:
            Y[c], m = whole(X[c], Y[c])
            n += m
        print('triangles saved by putting whole ones back', n)
    vo = np.concatenate([v.reshape(-1, 3) for c in F for v in X[c].values()])
    vn = np.unique(np.concatenate([v.reshape(-1, 3) for c in diff for v in Y[c].values()]), axis=0)
    vn = vn[cKDTree(vo).query(vn)[0] > 1e-3]
    for rnd in range(6 if fix else 1):
        n = 0
        for c in F:
            for k, T in Y[c].items():
                if not len(T):
                    continue
                t, e, p = mid(T, vn)
                n += len(t)
                if not fix or not len(t):
                    continue
                t, i = np.unique(t, return_index=True)             # one split per triangle and round
                a, b, d = (T[t, (e[i] + j) % 3] for j in range(3))
                m = vn[p[i]]
                Y[c][k] = np.concatenate([np.delete(T, t, 0), np.stack([a, m, d], 1), np.stack([m, b, d], 1)])
        print('new corners', len(vn), 'inside an edge of a neighbour', n)
        if not n:
            break
    if fix:
        for c in F:
            if any(not np.array_equal(X[c].get(k), Y[c].get(k)) for k in {*X[c], *Y[c]}):
                np.savez(os.path.join(new, 'npz', c + '.npz'), **Y[c])
    worst = [0, 0, 0]
    more = []
    for c in diff:
        a, b = (np.concatenate(list(v[c].values())) for v in (X, Y))
        ar = lambda T: np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
        worst[0] = max(worst[0], abs(ar(a)[:, 1].sum() - ar(b)[:, 1].sum()) / 2)
        worst[1] += int((ar(b)[:, 1] * np.sign(np.median(ar(b)[:, 1])) < 0).sum()) - int((ar(a)[:, 1] * np.sign(np.median(ar(a)[:, 1])) < 0).sum())
        # every new corner lies on the old ground; the middle of every triangle has as many layers as before
        m = b.mean(1)
        q = shapely.points(m[:, [0, 2]])
        la, lb = (np.bincount(shapely.STRtree(shapely.polygons(T[:, :, [0, 2]])).query(q, predicate='intersects')[0], minlength=len(q)) for T in (a, b))
        worst[2] += int((la != lb).sum())
        more.append((len(b) - len(a), round(100 * (len(b) / len(a) - 1), 1), c))
    print('cells changed', len(diff), 'most ground lost or won in a cell', round(worst[0], 4), 'flipped triangles', worst[1], 'spots with more or fewer layers', worst[2], 'road triangles more', sum(m[0] for m in more), max(more))


if __name__ == '__main__':
    main(*sys.argv[1:])

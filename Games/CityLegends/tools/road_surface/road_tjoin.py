"""Shared corners for road surface meshes (24 Dec 2026, "no flicker"): a corner of one triangle that lies ON another
triangle's edge leaves pinholes there (dotted dark lines that sparkle on phones, where there is no smoothing).

    fix(parts, near) -> parts, near     parts = [(kind, triangles (n,3,3), colours or None, uvs or None)] of one cell, all kinds;
                                  near = corners (m, 3) of the cells around it
1. corners within SNAP of each other (over all kinds) become one place, on a GRID-stud grid (a MeshPart's middle is then
   exact to 0.01, which is how the names carry it);
2. every corner that lies on an edge (within TOL) is put into that edge: the triangle is cut there, UVs and colours follow.
"""
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree
import shapely

SNAP, GRID, TOL, TOLY = 0.05, 0.02, 0.05, 0.12


def snap(P):
    """(n, 3) corners -> their shared places (three rounds: two groups' middles can end up close to each other)"""
    for _ in range(3):
        P = _snap(P)
    return P


def _snap(P):
    Q, inv = np.unique(np.round(P * 1000).astype(np.int64), axis=0, return_inverse=True)
    inv = inv.reshape(-1)
    pr = cKDTree(Q / 1000.0 * (1, 0.5, 1))   # (a height step counts half)
    pr = pr.query_pairs(SNAP, output_type='ndarray')
    lab = connected_components(coo_matrix((np.ones(len(pr)), (pr[:, 0], pr[:, 1])), shape=(len(Q), len(Q))), directed=False)[1][inv]
    cnt = np.bincount(lab)
    M = np.stack([np.bincount(lab, P[:, k]) / cnt for k in range(3)], 1)[lab]
    far = np.abs(M - P).max(1) > 2 * SNAP
    M[far] = P[far]
    return np.round(M / GRID) * GRID


def on_edges(E, V):
    """edges (n, 2, 3), corners (m, 3) -> {edge: [corner index, in order along it]}"""
    lines = shapely.linestrings(E[:, :, [0, 2]])
    tree = shapely.STRtree(shapely.points(V[:, 0], V[:, 2]))
    i, j = tree.query(lines, predicate='dwithin', distance=TOL)
    a, d = E[i, 0], E[i, 1] - E[i, 0]
    L = np.hypot(d[:, 0], d[:, 2])
    w = V[j] - a
    t = (w[:, 0] * d[:, 0] + w[:, 2] * d[:, 2]) / np.maximum(L * L, 1e-9)
    end = 0.05 / np.maximum(L, 1e-9)
    ok = (t > end) & (t < 1 - end) & (np.abs(a[:, 1] + d[:, 1] * t - V[j, 1]) < TOLY)
    i, j, t = i[ok], j[ok], t[ok]
    o = np.lexsort((t, i))
    out = {}
    for e, v in zip(i[o].tolist(), j[o].tolist()):
        out.setdefault(e, []).append(v)
    return out


def split(tri, ins):
    """tri = 3 corner ids, ins = [corner ids on edge 0-1, 1-2, 2-0] -> triangles (ids)"""
    todo, out = [(tri, ins)], []
    while todo:
        (a, b, c), (ab, bc, ca) = todo.pop()
        if ab:
            k = len(ab) // 2
            p = ab[k]
            todo.append(((a, p, c), (ab[:k], [], ca)))
            todo.append(((p, b, c), (ab[k + 1:], bc, [])))
        elif bc:
            todo.append(((b, c, a), (bc, ca, ab)))
        elif ca:
            todo.append(((c, a, b), (ca, ab, bc)))
        else:
            out.append((a, b, c))
    return out


def fix(parts, near=None):
    N = [len(p[1]) for p in parts]
    T = np.concatenate([p[1] for p in parts])
    P = T.reshape(-1, 3)
    m = len(P)
    S = snap(P if near is None or not len(near) else np.concatenate([P, near]))
    key, first, inv = np.unique(np.round(S / GRID).astype(np.int64), axis=0, return_index=True, return_inverse=True)
    inv = inv.reshape(-1)
    V = key * GRID
    I = inv[:m].reshape(-1, 3)
    good = (I[:, 0] != I[:, 1]) & (I[:, 1] != I[:, 2]) & (I[:, 0] != I[:, 2])
    e = np.sort(np.concatenate([I[good][:, [0, 1]], I[good][:, [1, 2]], I[good][:, [2, 0]]]), 1)
    U = np.unique(e, axis=0)
    hit = on_edges(V[U], V)
    edge = {(int(U[k, 0]), int(U[k, 1])): v for k, v in hit.items()}
    out, at = [], 0
    for (kind, t, c, u), n in zip(parts, N):
        ids, g = I[at:at + n], good[at:at + n]
        at += n
        nt, src, bary = [], [], []
        for k in np.flatnonzero(g):
            q = ids[k].tolist()
            ins = []
            for x, y in ((q[0], q[1]), (q[1], q[2]), (q[2], q[0])):
                v = edge.get((min(x, y), max(x, y)))
                v = [z for z in v if z not in q] if v else []
                ins.append(v if x < y else v[::-1])
            if not any(ins):
                nt.append(q)
                src.append(k)
                continue
            seen = set()   # (a corner of a needle can lie on two edges: once is enough)
            for w in ins:
                w[:] = [z for z in w if not (z in seen or seen.add(z))]
            for r in split(tuple(q), tuple(ins)):
                nt.append(r)
                src.append(k)
        nt, src = np.array(nt, int).reshape(-1, 3), np.array(src, int)
        X = V[nt]
        nc = nu = None
        if c is not None or u is not None:   # carry colours / UVs by place in the old triangle
            A = t[src]
            a, b, d = A[:, None, 0], A[:, None, 1], A[:, None, 2]
            den = (b[..., 2] - d[..., 2]) * (a[..., 0] - d[..., 0]) + (d[..., 0] - b[..., 0]) * (a[..., 2] - d[..., 2])
            den = np.where(np.abs(den) < 1e-9, 1e-9, den)
            l0 = ((b[..., 2] - d[..., 2]) * (X[..., 0] - d[..., 0]) + (d[..., 0] - b[..., 0]) * (X[..., 2] - d[..., 2])) / den
            l1 = ((d[..., 2] - a[..., 2]) * (X[..., 0] - d[..., 0]) + (a[..., 0] - d[..., 0]) * (X[..., 2] - d[..., 2])) / den
            W = np.clip(np.stack([l0, l1, 1 - l0 - l1], -1), 0, 1)
            W /= W.sum(-1, keepdims=True)
            nc = None if c is None else np.einsum('nij,njk->nik', W, np.asarray(c, float)[src])
            nu = None if u is None else np.einsum('nij,njk->nik', W, np.asarray(u, float)[src])
        a = np.cross(X[:, 1] - X[:, 0], X[:, 2] - X[:, 0])
        ok = np.linalg.norm(a, axis=1) > 1e-6
        out.append((kind, X[ok], None if nc is None else nc[ok], None if nu is None else nu[ok]))
    return out, None if near is None else S[m:]


def open_edges(parts, lim=0.5):
    """check: edges used by one triangle only that still have another corner on them (pinholes left)"""
    T = np.concatenate([p[1] for p in parts])
    key, inv = np.unique(np.round(T.reshape(-1, 3) / GRID).astype(np.int64), axis=0, return_inverse=True)
    I = inv.reshape(-1, 3)
    e = np.sort(np.concatenate([I[:, [0, 1]], I[:, [1, 2]], I[:, [2, 0]]]), 1)
    U, n = np.unique(e, axis=0, return_counts=True)
    U = U[n == 1]
    return len(on_edges((key * GRID)[U], key * GRID)), len(U)

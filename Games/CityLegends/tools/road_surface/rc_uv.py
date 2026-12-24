"""Smeared concrete on side streets: finds and repairs stretched pictures (24 Dec 2026, owner's street corner).

road_surface_split.street_uv lays the concrete along each street (U = along the centre line). Where a street bends or two
streets meet, whole fans of triangles project onto ONE point of the centre line, so the picture is pulled into long
streaks. A triangle whose picture is stretched more than MAX_STRETCH gets a flat, unstretched picture instead, turned
the way its own street's good triangles run (the concrete map is irregular, so the change of picture can't be seen).

    python rc_uv.py <in dir with rsurf_*.glb> <out dir>          (only the RC meshes are written)
    python rc_uv.py --check <in dir>
"""
import collections, json, os, sys
from multiprocessing import Pool
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import glb_join, road_pack
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

MAX_STRETCH = 1.35
SU, SV = 64.0, 32.0


def meshes(path):
    j, b = glb_join.read(path)
    for m in j['meshes']:
        if not m['name'].startswith('RC_'):
            continue
        p = m['primitives'][0]
        def acc(i, n):
            a = j['accessors'][i]
            v = j['bufferViews'][a['bufferView']]
            ty = {5126: '<f4', 5123: '<u2', 5125: '<u4', 5121: 'u1'}[a['componentType']]
            return np.frombuffer(b, ty, a['count'] * n, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, n) if n > 1 else \
                np.frombuffer(b, ty, a['count'], v.get('byteOffset', 0) + a.get('byteOffset', 0))
        at = p['attributes']
        yield m['name'], acc(at['POSITION'], 3).astype(float), acc(at['NORMAL'], 3).astype(float), acc(at['TEXCOORD_0'], 2).astype(float), acc(p['indices'], 1).astype(int).reshape(-1, 3)


def stretch(P, UV, I):
    """per triangle: the largest and smallest studs-per-stud scale of the picture, plus its along direction"""
    a, b, c = P[I[:, 0]][:, [0, 2]], P[I[:, 1]][:, [0, 2]], P[I[:, 2]][:, [0, 2]]
    q = UV * [SU, SV]
    ua, ub, uc = q[I[:, 0]], q[I[:, 1]], q[I[:, 2]]
    E = np.stack([b - a, c - a], 2)             # columns = edges in the world
    F = np.stack([ub - ua, uc - ua], 2)
    det = E[:, 0, 0] * E[:, 1, 1] - E[:, 0, 1] * E[:, 1, 0]
    ok = np.abs(det) > 1e-3
    inv = np.zeros_like(E)
    inv[ok] = np.linalg.inv(E[ok])
    J = F @ inv                                  # world -> picture
    s = np.linalg.svd(J, compute_uv=False)
    return np.abs(det) / 2, s[:, 0], s[:, 1], J, ok


def one(path):
    out, tot, bad = [], 0.0, 0.0
    hist = np.zeros(6)
    for name, P, N, UV, I in meshes(path):
        A, s1, s2, J, ok = stretch(P, UV, I)
        worst = np.maximum(s1, 1 / np.maximum(s2, 1e-6))
        b = ok & (worst > MAX_STRETCH)
        tot += A.sum()
        bad += A[b].sum()
        for k, lim in enumerate((1.1, 1.35, 1.6, 2, 4, 1e9)):
            hist[k] += A[ok & (worst <= lim)].sum()
        out.append((name, P, N, UV, I, b, J, worst))
    return path, tot, bad, hist, out


def fix(path):
    _, tot, bad, _, ms = one(path)
    res = []
    for name, P, N, UV, I, b, J, worst in ms:
        if not b.any():
            res.append((name, np.zeros(3), (P * [-1, 1, -1], N * [-1, 1, -1], UV, np.full((len(P), 3), 255, np.uint8), I)))
            continue
        # along direction of the good triangles (first row of the world -> picture map), by place
        good = np.where(~b & (worst < 1.1))[0]
        cen = P[I].mean(1)[:, [0, 2]]
        bi = np.where(b)[0]
        # bad triangles that touch share one direction, so the picture runs on across them
        key = np.unique(np.round(P * 200).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1)
        K = key[I[bi]]
        r = np.repeat(np.arange(len(bi)), 3)
        m = coo_matrix((np.ones(len(r)), (r, K.reshape(-1))), shape=(len(bi), key.max() + 1)).tocsr()
        lab = connected_components(m @ m.T, directed=False)[1]
        A = np.abs(np.cross(P[I[bi, 1]] - P[I[bi, 0]], P[I[bi, 2]] - P[I[bi, 0]])[:, 1])
        PP, NN, UU, II = [P], [N], [UV], I.copy()
        n0 = len(P)
        for l in range(lab.max() + 1):
            tri = bi[lab == l]
            c = np.average(cen[tri], axis=0, weights=np.maximum(A[lab == l], 1e-6))
            if len(good):
                g = good[np.argmin(((cen[good] - c) ** 2).sum(1))]
                d = J[g, 0]
                d = d / max(np.linalg.norm(d), 1e-9)
                off = UV[I[g, 0]] * [SU, SV] - np.array([P[I[g, 0]][[0, 2]] @ d, P[I[g, 0]][[0, 2]] @ np.array([-d[1], d[0]]) * np.sign(np.linalg.det(J[g]) or 1)])
                sg = np.sign(np.linalg.det(J[g]) or 1)
            else:
                d, off, sg = np.array([1.0, 0.0]), np.zeros(2), 1.0
            e = np.array([-d[1], d[0]]) * sg
            vi, inv = np.unique(I[tri], return_inverse=True)
            xz = P[vi][:, [0, 2]]
            PP.append(P[vi]); NN.append(N[vi])
            UU.append((np.stack([xz @ d, xz @ e], 1) + off) / [SU, SV])
            II[tri] = inv.reshape(-1, 3) + n0
            n0 += len(vi)
        P, N, UV = np.concatenate(PP), np.concatenate(NN), np.concatenate(UU)
        used, inv = np.unique(II, return_inverse=True)
        P, N, UV, I = P[used], N[used], UV[used], inv.reshape(-1, 3)
        res.append((name, np.zeros(3), (P * [-1, 1, -1], N * [-1, 1, -1], UV, np.full((len(P), 3), 255, np.uint8), I)))
    return path, res, tot, bad


if __name__ == '__main__':
    check = sys.argv[1] == '--check'
    d = sys.argv[2] if check else sys.argv[1]
    fs = sorted(os.path.join(d, f) for f in os.listdir(d) if f.endswith('.glb'))
    with Pool(8) as pool:
        if check:
            t = b = 0; h = np.zeros(6)
            for p, a, c, hh, _ in pool.imap_unordered(one, fs):
                t += a; b += c; h += hh
            print('concrete area %.0f, stretched over %.2f: %.0f (%.2f%%)' % (t, MAX_STRETCH, b, 100 * b / t))
            print('share within 1.1 / 1.35 / 1.6 / 2 / 4:', np.round(100 * h / t, 2))
        else:
            os.makedirs(sys.argv[2], exist_ok=True)
            allm = []
            for p, res, a, c in pool.imap(fix, fs):
                allm += res
            files, cur, size = [], [], 0
            for m in allm:
                n = len(m[2][0]) * 36 + m[2][4].size * 2
                if cur and size + n > 17e6:
                    files.append(cur); cur, size = [], 0
                cur.append(m); size += n
            files.append(cur)
            for i, f in enumerate(files):
                road_pack.write_glb(os.path.join(sys.argv[2], 'rcuv_%d.glb' % (i + 1)), f)
                print('rcuv_%d' % (i + 1), len(f), 'meshes', os.path.getsize(os.path.join(sys.argv[2], 'rcuv_%d.glb' % (i + 1))))

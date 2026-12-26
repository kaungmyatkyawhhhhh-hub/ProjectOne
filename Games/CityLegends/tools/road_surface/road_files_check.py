"""Last look at the finished files, the way Studio gets them (26 Dec 2026).
    python road_files_check.py <work dir>     reads glb/road26_*.glb only. Per area: do lines and lane wear lie just over the road
(random points: under 0.02 or over 0.30 is wrong), do faces look up, is any mesh over 20,000 triangles or 2,048 studs, broken numbers,
does each centre in the name fit. Prints totals and the worst places."""
import collections, glob, os, sys, time
from multiprocessing import Pool
import numpy as np
import shapely
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import glb_join
from road_clean import lift
CT = {5126: '<f4', 5123: '<u2', 5125: '<u4', 5121: 'u1'}
num = lambda s: -int(s[1:]) / 100 if s[0] == 'n' else int(s) / 100


def read(f):
    j, b = glb_join.read(f)

    def acc(i, n):
        a = j['accessors'][i]
        v = j['bufferViews'][a['bufferView']]
        return np.frombuffer(b, CT[a['componentType']], a['count'] * n, v.get('byteOffset', 0)).reshape(-1, n)
    for m in j['meshes']:
        p = m['primitives'][0]
        q = m['name'].split('_')
        yield q[0], q[1].rsplit('s', 1)[0], np.array([num(v) for v in q[2:5]]), acc(p['attributes']['POSITION'], 3).astype(float), acc(p['attributes']['TEXCOORD_0'], 2), acc(p['indices'], 1).reshape(-1, 3)


def cell(a):
    c, L, own = a
    road = np.concatenate([t for k, t in L if k in ('R', 'RA', 'RC', 'RU')] or [np.zeros((0, 3, 3))])
    st, bad = collections.Counter(), []
    if not len(road):
        return st, bad
    tree = shapely.STRtree(shapely.polygons(road[:, :, [0, 2]]))
    r = np.random.default_rng(1)
    for k, t in L:
        if k not in ('L', 'LY', 'LZ', 'W') or not own:
            continue
        n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
        t = t[np.abs(n[:, 1]) > 1e-4]
        w = r.dirichlet((1, 1, 1), (len(t), 3))
        p = (w @ t).reshape(-1, 3)
        i, j = tree.query(shapely.points(p[:, [0, 2]]), predicate='intersects')
        d = p[i, 1] - lift(road[j], p[i][:, [0, 2]])
        o = np.argsort(np.abs(d - 0.1), kind='stable')
        i, d = i[o], d[o]
        u, f = np.unique(i, return_index=True)
        d, q = d[f], p[u]
        kk = 'wear' if k == 'W' else 'line'
        near = np.abs(d) < 1.5
        st[kk] += len(p)
        st[kk + ' nothing under it'] += len(p) - int(near.sum())
        st[kk + ' under or in the road'] += int((near & (d < 0.02)).sum())
        st[kk + ' floating over 0.3'] += int((near & (d > 0.3)).sum())
        bad += [(round(float(x), 2), kk, *map(int, y)) for x, y in zip(d[near & ((d < 0.02) | (d > 0.3))], q[near & ((d < 0.02) | (d > 0.3))])]
    return st, bad


if __name__ == '__main__':
    t0, C, tot = time.time(), collections.defaultdict(list), collections.Counter()
    for f in sorted(glob.glob(os.path.join(sys.argv[1], 'glb', '*.glb')), key=lambda f: int(f.rsplit('_', 1)[1][:-4])):
        for k, c, at, P, U, I in read(f):
            tot['meshes'] += 1
            tot['triangles ' + k] += len(I)
            tot['BROKEN NUMBERS'] += int(not (np.isfinite(P).all() and np.isfinite(U).all()))
            tot['OVER 20,000'] += int(len(I) > 20000)
            tot['OVER 2048 STUDS'] += int((np.ptp(P, axis=0) > 2048).any())
            tot['BAD CENTRE'] += int((np.abs(P.min(0) + P.max(0)) > 0.03).any())
            T = (P * [-1, 1, -1] + at)[I]
            n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])[:, 1]
            if k in ('R', 'RA', 'RC', 'RU', 'L', 'LY', 'LZ', 'W'):
                tot['FACES DOWN'] += int((n < -1e-3).sum())
            C[c].append((k, T))
    print({k: v for k, v in tot.items() if v or k.isupper()})
    st, bad = collections.Counter(), []
    jobs = []
    for c, L in C.items():
        jobs.append((c, L, True))
    with Pool(int(os.environ.get('PROCS', 8))) as p:
        for s, b in p.imap_unordered(cell, jobs):
            st.update(s)
            bad += b
    print(dict(st))
    P = collections.Counter((k, x // 60 * 60, z // 60 * 60) for d, k, x, y, z in bad)
    print('worst', P.most_common(8), '|', round(time.time() - t0), 's')

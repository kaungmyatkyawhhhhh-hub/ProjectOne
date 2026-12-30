"""python paint_check.py <a> <b>   two sets of lines (folders with <cell>.npz: L, LY, LZ) on the live roads: triangles per cell, points with no road under
them, in or over the road, on a kerb or median, and places where two full-width traffic lanes have no line between them"""
import collections, os, sys
from multiprocessing import Pool
import numpy as np
import shapely
from scipy.spatial import cKDTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import OLD
import paint_map as pm
from road_files_check import cell as points


def one(a):
    c, dirs, D = a
    pm.ROAD = pm.rd.W = OLD
    R = pm.rd.new_road(*map(int, c.split('x')))
    E = np.concatenate([pm.near(c, 'kp', ('K', 'P')), pm.near(c, 'mg', ('MG', 'MC'))])
    te = shapely.STRtree(shapely.polygons(E[:, :, [0, 2]]))
    out, miss = [], []
    for d in dirs:
        f = os.path.join(d, c + '.npz')
        z = dict(np.load(f)) if os.path.exists(f) else {}
        st, bad = points((c, [('R', R)] + list(z.items()), True))
        st = collections.Counter(st)
        for k, t in z.items():
            st['triangles'] += len(t)
            m = t.mean(1)
            i, j = te.query(shapely.points(m[:, [0, 2]]), predicate='within')
            on = np.unique(i[np.abs(pm.rd.lift(E[j], m[i][:, [0, 2]]) - m[i, 1] - .4) < .35])
            st['triangles hidden under a kerb'] += len(on)
        if len(D):                                               # no line within 4.5 to the side and 14.5 along
            w = [z[k] for k in ('L', 'LY') if k in z]
            q = np.concatenate([np.concatenate([t.mean(1), t.reshape(-1, 3)]) for t in w])[:, [0, 2]] if w else np.zeros((1, 2))
            nb = cKDTree(q).query_ball_point(D[:, :2], 15.0)
            for v, n in zip(D, nb):
                e = q[n] - v[:2]
                if not len(e) or not (np.abs(e @ [-v[3], v[2]]) < 4.5).any():
                    st['lane pairs with no line, studs'] += 4
                    miss.append((d, *v[:2]))
        out.append((dict(st), bad))
    return c, out, miss


if __name__ == '__main__':
    import json, pickle
    from lane_lines import Traffic
    from shapely import contains_xy
    dirs, cells = sys.argv[1:3], json.load(open(sys.argv[3]))
    P = []
    for e in Traffic().dividers():
        h = np.gradient(e['p'][:, [0, 2]], axis=0)
        P.append(np.column_stack([e['p'][:, [0, 2]], h / np.hypot(*h.T)[:, None]])[e['w'] > 9])
    P = np.concatenate(P)
    Z = pickle.load(open(sys.argv[4], 'rb'))['zones']
    no = Z['no'].union(Z['zebra'])
    shapely.prepare(no)
    P = P[~contains_xy(no, P[:, 0], P[:, 1])]
    by = collections.defaultdict(list)
    for q in P:
        by['%dx%d' % (q[0] // 1536, q[1] // 1536)].append(q)
    gone = []
    tot, worst = [collections.Counter(), collections.Counter()], []
    with Pool(4) as p:
        for c, o, m in p.imap_unordered(one, [(c, dirs, np.array(by.get(c, []))) for c in cells]):
            gone += [v for v in m if v[0] == dirs[1]]
            for t, (s, b) in zip(tot, o):
                t.update(s)
            a, b = (sum(v for k, v in s.items() if k.startswith('line ')) for s, _ in o)
            if b > a:
                worst.append((b - a, c, {k: v for k, v in o[1][0].items() if k.startswith('line ')}, o[0][0], sorted(o[1][1])[-3:]))
    for k in sorted(tot[0] | tot[1]):
        print('%-40s %9d %9d' % (k, tot[0][k], tot[1][k]))
    print('cells with more bad line points than before:', len(worst))
    for w in sorted(worst, key=lambda w: -w[0])[:12]:
        print(w)
    print('no line, most places:', collections.Counter((int(x // 200 * 200), int(z // 200 * 200)) for _, x, z in gone).most_common(14))

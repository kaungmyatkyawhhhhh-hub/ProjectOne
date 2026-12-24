"""Clean, light road meshes: kerbs (KR + KW -> K), pavements (P) and paint (L, LY, LZ) (24 Dec 2026).

Why (owner, 24 Dec, picture of a street corner): the baked meshes are made of tens of thousands of loose little pieces
(a kerb = one box every 4 studs), 26 million triangles in all. Roblox's automatic level of detail then throws pieces
away, which leaves star-shaped holes in pavement corners. Here every touching piece of one surface becomes ONE polygon,
its outline is simplified in 3D (it keeps following the road's slope), and it is triangulated again. Few triangles =
RenderFidelity Precise is cheap and nothing is thrown away. KR and KW wear the same grey kerb, so they become one mesh.

    python road_clean.py <work dir> [cells, comma separated]
work dir holds match.json (roadbugs_index.py, RB_OUT = work dir). Writes <work dir>/npz/<cell>.npz (kind -> triangles)
and stats per cell; road_pack.py turns them into .glb files.

Rules: kerb top 0.1 over the pavement (unchanged heights); the pavement runs EXT studs under the kerb, so no slit can
show between them; walls only where they can be seen (kerb: not against pavement / grass; pavement: not against a kerb);
kerb scraps under MIN_AREA are dropped (loose bits lying on a carriageway).
"""
import collections, json, math, os, sys, time
from multiprocessing import Pool
import numpy as np
import shapely
from shapely.geometry import Polygon
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'yangon', 'city'))
from roadbugs_index import read_glb

P8 = os.path.join(ROOT, 'build', 'city_1to1', 'roadbugs_25nov', 'match.json')
GROUP = {'KR': 'K', 'KW': 'K', 'P': 'P', 'L': 'L', 'LY': 'LY', 'LZ': 'LZ'}
#        close (slit filled), tolerance xz, tolerance y, smallest piece kept
SET = {'K': (0.12, 0.07, 0.03, 1.4), 'P': (0.10, 0.07, 0.03, 0.6), 'L': (0.02, 0.02, 0.015, 0.05),
       'LY': (0.02, 0.02, 0.015, 0.05), 'LZ': (0.02, 0.02, 0.015, 0.05)}
EXT = 0.6      # pavement under the kerb (the kerb is 0.9 wide)
DEPTH = 6.0    # walls go this far down (as the old pieces)
SCRAP = 4.0    # kerb pieces inside a carriageway smaller than this are loose bits
LEVEL = 0.5    # pieces touching in plan join only within this height


def normals(T):
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    return n, np.linalg.norm(n, axis=1)


def lift(tri, xz):
    """heights of points xz (n, 2) on the planes of triangles tri (n, 3, 3)"""
    n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    ny = np.where(np.abs(n[:, 1]) < 1e-9, 1e-9, n[:, 1])
    return tri[:, 0, 1] - (n[:, 0] * (xz[:, 0] - tri[:, 0, 0]) + n[:, 2] * (xz[:, 1] - tri[:, 0, 2])) / ny


def layers(T, G, gap):
    """connected pieces: touching in plan and at one level -> label per triangle"""
    tree = shapely.STRtree(G)
    i, j = tree.query(G, predicate='dwithin', distance=gap)
    m = i < j
    i, j = i[m], j[m]
    lo, hi = T[:, :, 1].min(1), T[:, :, 1].max(1)
    ok = np.maximum(lo[i], lo[j]) - np.minimum(hi[i], hi[j]) < LEVEL
    i, j = i[ok], j[ok]
    return connected_components(coo_matrix((np.ones(len(i)), (i, j)), shape=(len(T), len(T))), directed=False)[1]


def dp(R, txz, ty):
    """Douglas-Peucker on a closed 3D ring (n, 3; no repeated last point): plan and height tolerances together"""
    n = len(R)
    if n <= 4:
        return R
    S = R / np.array([txz, ty, txz])   # 1 unit = the tolerance
    a = int(np.argmax(((S - S[0]) ** 2).sum(1)))
    b = int(np.argmax(((S - S[a]) ** 2).sum(1)))
    if a == b:
        return R
    a, b = min(a, b), max(a, b)
    S = np.concatenate([S, S])
    keep = np.zeros(2 * n, bool)
    keep[[a, b, a + n]] = True
    st = [(a, b), (b, a + n)]
    while st:
        p, q = st.pop()
        if q - p < 2:
            continue
        d = S[q] - S[p]
        L2 = d @ d
        X = S[p + 1:q] - S[p]
        t = np.clip(X @ d / L2, 0, 1) if L2 > 1e-12 else np.zeros(len(X))
        e = ((X - t[:, None] * d) ** 2).sum(1)
        k = int(np.argmax(e))
        if e[k] > 1.0:
            k += p + 1
            keep[k] = True
            st += [(p, k), (k, q)]
    return R[keep[:n] | keep[n:]]


def polys(g):
    return [p for p in getattr(g, 'geoms', [g]) if p.geom_type == 'Polygon' and p.area > 1e-4]


def dedupe(c, eps=1e-3):
    d = np.hypot(*(c - np.roll(c, 1, 0)).T)
    return c[d > eps]


def surface(T, G, tree, poly, txz, ty):
    """polygon -> top triangles + its simplified rings [(n, 3)] (outside first, counter-clockwise in x / z)"""
    rings = []
    for k, r in enumerate([poly.exterior] + list(poly.interiors)):
        c = dedupe(shapely.get_coordinates(r)[:-1, :2])
        if len(c) < 3:
            if k == 0:
                return None
            continue
        if k and abs(Polygon(c).area) < 0.05:
            continue   # a pin hole
        idx = tree.nearest(shapely.points(c))
        y = lift(T[idx], c)
        lo, hi = T[idx][:, :, 1].min(1) - 0.3, T[idx][:, :, 1].max(1) + 0.3
        rings.append(dp(np.stack([c[:, 0], np.clip(y, lo, hi), c[:, 1]], 1), txz, ty))
    q = Polygon(rings[0][:, [0, 2]], [r[:, [0, 2]] for r in rings[1:] if len(r) >= 3])
    if not q.is_valid or q.area < 1e-4:
        return None
    Y = {(round(p[0], 6), round(p[2], 6)): p[1] for r in rings for p in r}
    tri = shapely.get_coordinates(shapely.constrained_delaunay_triangles(q)).reshape(-1, 4, 2)[:, :3]
    try:
        out = np.array([[(x, Y[(round(x, 6), round(z, 6))], z) for x, z in t] for t in tri])
    except KeyError:
        return None
    if len(out) == 0:
        return None
    n, _ = normals(out)
    f = n[:, 1] < 0
    out[f] = out[f][:, [0, 2, 1]]
    return out, [r for r in rings if len(r) >= 3], q


def walls(rings, skip):
    """vertical faces down from the outline, facing out; skip(points) -> True where nothing shows"""
    out = []
    for k, r in enumerate(rings):
        a, b = r, np.roll(r, -1, 0)
        area = (a[:, 0] * b[:, 2] - b[:, 0] * a[:, 2]).sum()
        s = 1.0 if area > 0 else -1.0
        d = b - a
        L = np.hypot(d[:, 0], d[:, 2])
        o = np.stack([d[:, 2], -d[:, 0]], 1) * s / np.maximum(L, 1e-9)[:, None]   # out of the ring
        if k:
            o = -o   # a hole: out = into the hole
        ok = L > 0.02
        if skip is not None and ok.any():
            ok &= ~skip(((a + b) / 2)[:, [0, 2]] + o * 0.2)
        for p, q, n in zip(a[ok], b[ok], o[ok]):
            p2, q2 = p - (0, DEPTH, 0), q - (0, DEPTH, 0)
            t = np.array([[p, q, q2], [p, q2, p2]])
            m = np.cross(t[0][1] - t[0][0], t[0][2] - t[0][0])
            if m[0] * n[0] + m[2] * n[1] < 0:
                t = t[:, [0, 2, 1]]
            out.append(t)
    return np.concatenate(out) if out else np.zeros((0, 3, 3))


def outline(T, kind):
    """up faces -> [(triangle indices, polygon)] per connected layer, slits closed"""
    close, _, _, amin = SET[kind]
    G = shapely.polygons(T[:, :, [0, 2]])
    lab = layers(T, G, close)
    order = np.argsort(lab, kind='stable')
    cuts = np.flatnonzero(np.diff(lab[order])) + 1
    out = []
    for ii in np.split(order, cuts):
        g = shapely.union_all(G[ii]).buffer(close, join_style='mitre', mitre_limit=2.0)
        g = shapely.make_valid(g.buffer(-close, join_style='mitre', mitre_limit=2.0))
        for p in polys(g):
            if p.area >= amin:
                out.append((ii, p))
    return G, out


def clean(cell_rows):
    cell, rows = cell_rows
    t0 = time.time()
    src = collections.defaultdict(list)
    cache = {}
    for v in rows:
        if v['kind'] not in GROUP and v['kind'] not in ('MG', 'R', 'RC', 'RA', 'RU'):
            continue
        g = v['glb']
        if g not in cache:
            cache[g] = read_glb(os.path.join(ROOT, g) if not g.startswith('p8:') else g)
        src[GROUP.get(v['kind'], 'ROAD' if v['kind'][0] == 'R' else v['kind'])].append(np.asarray(cache[g][v['name']], float))
    p8 = any(v['glb'].startswith('p8:') for v in rows)
    st = collections.OrderedDict(cell=cell)
    up = {}
    for k, L in src.items():
        T = np.concatenate(L)
        n, L2 = normals(T)
        st['in_' + k] = len(T)
        u = (n[:, 1] > 0.5 * L2) & (L2 > 1e-6)
        up[k] = T[u]
    out = {}
    lay = {k: outline(up[k], k) for k in SET if k in up and len(up[k])}
    # kerb scraps lying inside a carriageway (stubs of a mouth cut, stuck to the real kerb): out. Medians and noses are
    # far bigger than SCRAP, so they stay
    if 'K' in lay and 'ROAD' in up:
        RT, KU = up['ROAD'], up['K']
        RG = shapely.polygons(RT[:, :, [0, 2]])
        rtree = shapely.STRtree(RG)
        Gk, items = lay['K']
        new, cut = [], 0
        for ii, p in items:
            lo, hi = KU[ii][:, :, 1].min() - 1.5, KU[ii][:, :, 1].max() + 0.5
            j = rtree.query(p, predicate='intersects')
            j = j[(RT[j][:, :, 1].min(1) < hi) & (RT[j][:, :, 1].max(1) > lo)]
            if len(j):
                road = shapely.union_all(RG[j]).buffer(-0.25)
                bits = [b for b in polys(shapely.make_valid(p.intersection(road))) if b.area < SCRAP]
                if bits:
                    cut += len(bits)
                    p = shapely.make_valid(p.difference(shapely.union_all(bits).buffer(0.02, join_style='mitre')))
            new += [(ii, q) for q in polys(p) if q.area >= SET['K'][3]]
        lay['K'] = (Gk, new)
        st['scraps'] = cut
    # pavement runs under the kerb it touches
    if 'P' in lay and 'K' in lay:
        KG = [p for _, p in lay['K'][1]]
        KH = np.array([np.median(up['K'][ii][:, :, 1]) for ii, _ in lay['K'][1]])
        kt = shapely.STRtree(KG)
        Gp, items = lay['P']
        new = []
        for ii, p in items:
            lo, hi = up['P'][ii][:, :, 1].min() - 1.5, up['P'][ii][:, :, 1].max() + 1.5
            near = [j for j in kt.query(p, predicate='dwithin', distance=0.3) if lo <= KH[j] <= hi or
                    (up['K'][lay['K'][1][j][0]][:, :, 1].min() <= hi and up['K'][lay['K'][1][j][0]][:, :, 1].max() >= lo)]
            if near:
                under = shapely.union_all([KG[j] for j in near])
                ext = shapely.intersection(p.buffer(EXT, join_style='mitre', mitre_limit=2.0), under.buffer(0.01))
                q = shapely.union_all([p.buffer(0.15, join_style='mitre', mitre_limit=2.0).intersection(under.buffer(0.15)), p, ext])
                q = [x for x in polys(shapely.make_valid(q.buffer(0))) if x.area > 0.5]
                new += [(ii, x) for x in q]
            else:
                new.append((ii, p))
        lay['P'] = (Gp, new)
    hide = {}
    flat = {k: shapely.union_all([p for _, p in lay[k][1]]) for k in lay if k in ('K', 'P') and lay[k][1]}
    if 'MG' in up and len(up['MG']):
        flat['MG'] = shapely.union_all(shapely.buffer(shapely.polygons(up['MG'][:, :, [0, 2]]), 0.05))
    against = [flat[k] for k in ('P', 'MG') if k in flat]
    if against:
        g = shapely.union_all(against)
        shapely.prepare(g)
        hide['K'] = lambda q, g=g: shapely.contains_xy(g, q[:, 0], q[:, 1])
    if 'K' in flat:
        g = flat['K']
        shapely.prepare(g)
        hide['P'] = lambda q, g=g: shapely.contains_xy(g, q[:, 0], q[:, 1])
    for k, (G, items) in lay.items():
        _, txz, ty, _ = SET[k]
        if p8:
            txz, ty = max(txz, 0.07), max(ty, 0.05)   # the P8 dump is on a 0.05 grid
        tops, wl, kept, err, miss, tot = [], [], 0, 0.0, 0.0, 0.0
        for ii, p in items:
            T = up[k][ii]
            tree = shapely.STRtree(G[ii])
            for f in (1, 0.6, 0.35, 0.2, 0.1, 0.03, 0.001):   # a simplified outline that crosses itself: finer
                r = surface(T, G[ii], tree, p, txz * f, ty * f)
                if r is not None:
                    break
            if r is None:
                tops.append(T)
                kept += len(T)
                continue
            t, rings, q = r
            # check: old triangle middles against the new surface
            c = T.mean(1)
            nt = shapely.STRtree(shapely.polygons(t[:, :, [0, 2]]))
            pi, ti = nt.query(shapely.points(c[:, [0, 2]]), predicate='intersects')
            e = np.abs(lift(t[ti], c[pi][:, [0, 2]]) - c[pi, 1]) if len(pi) else np.zeros(0)
            best = np.full(len(c), np.inf)
            np.minimum.at(best, pi, e)
            seen = np.isfinite(best)
            a = normals(T)[1] / 2
            tot += a.sum()
            miss += a[~seen].sum()
            bad = seen & (best > 0.12)
            if bad.any() and a[bad].sum() > 0.02 * a.sum():   # an uneven field: keep the old pieces there
                tops.append(T)
                kept += len(T)
                continue
            if seen.any():
                err = max(err, float(np.percentile(best[seen], 99)))
            tops.append(t)
            if k in ('K', 'P'):
                wl.append(walls(rings, hide.get(k)))
        T = np.concatenate(tops + wl) if tops else np.zeros((0, 3, 3))
        out[k] = T.astype(np.float64)
        st['out_' + k] = len(T)
        st['kept_' + k] = kept
        st['err_' + k] = round(err, 3)
        st['miss_' + k] = round(miss / max(tot, 1e-9), 5)
    os.makedirs(os.path.join(WORK, 'npz'), exist_ok=True)
    np.savez_compressed(os.path.join(WORK, 'npz', cell + '.npz'), **out)
    st['s'] = round(time.time() - t0, 1)
    return st


def init(work):
    global WORK
    WORK = work


def main(work, only=None, procs=8):
    M = json.load(open(os.path.join(work, 'match.json')))['match']
    rows = collections.defaultdict(list)
    for v in M.values():
        rows[v['cell']].append(v)
    have = {(v['cell'], v['kind']) for v in M.values()}
    for v in json.load(open(P8))['match'].values():   # P8's meshes: dumped from Studio
        if v['glb'].startswith('p8:') and (v['cell'], v['kind']) not in have:
            rows[v['cell']].append(v)
    todo = [(c, r) for c, r in rows.items() if not only or c in only]
    todo.sort(key=lambda cr: -len(cr[1]))
    stats = []
    with Pool(min(procs, len(todo)), init, (work,)) as pool:
        for s in pool.imap_unordered(clean, todo):
            stats.append(s)
    json.dump(stats, open(os.path.join(work, 'clean_stats%s.json' % ('_test' if only else '')), 'w'))
    S = collections.Counter()
    for s in stats:
        for k, v in s.items():
            if k.startswith(('in_', 'out_', 'kept_', 'scraps')):
                S[k] += v
    print('cells', len(stats), dict(sorted(S.items())))
    for k in SET:
        e = [s.get('err_' + k, 0) for s in stats]
        m = [(s.get('miss_' + k, 0), s['cell']) for s in stats]
        print(k, 'height error max %.3f' % max(e), 'not covered worst', sorted(m)[-3:])
    print('slowest', sorted((s['s'], s['cell']) for s in stats)[-3:])


if __name__ == '__main__':
    main(sys.argv[1], set(sys.argv[2].split(',')) if len(sys.argv) > 2 else None)

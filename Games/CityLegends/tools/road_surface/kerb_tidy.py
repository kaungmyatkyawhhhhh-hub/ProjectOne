"""Kerbs and pavements, second pass over road_clean.py's cells (26 Dec 2026): scraps out, ragged islands redrawn, grass
wedges between two pavements closed, fewer triangles.
    python kerb_tidy.py <work dir> [cells]    reads ../road_clean/npz, OT.npy and npz/ (road_rebuild.py) -> <work dir>/kp/<cell>.npz (K, P)
A kerb or pavement piece with less than SCRAP of anything within 1 stud is a scrap. An island inside the road up to ISLE big gets
one round outline: 0.9 of kerb round one pavement (bigger ones, up to BIG, when they are paved all over)."""
import collections, json, os, sys, time
from multiprocessing import Pool
import numpy as np
import shapely
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import road_clean
from road_clean import normals, polys, surface, walls, outline, SET
from road_rebuild import CELL, LOST, Sheet, close, grow, union
import road_drape

SRC = os.path.abspath(os.path.join(HERE, '..', '..', 'build', 'road_clean', 'npz'))
SCRAP, ISLE, KERB = 20.0, 450.0, 0.9
BIG = 6000.0       # bigger islands too, when they are paved all over (a ring round a block of houses is not an island)
TOLS = {'K': (0.10, 0.04), 'P': (0.12, 0.04)}


def init(w):
    global W, A
    W = w
    A = {k: np.load(os.path.join(w, k + '.npy'), mmap_mode='r') for k in ('OT', 'ob')}
    A['OK'] = np.load(os.path.join(w, 'OK.npy'))
    road_drape.init(w)


def comps(G, y, gap):
    i, j = shapely.STRtree(G).query(G, predicate='dwithin', distance=gap)
    m = (i < j) & (np.abs(y[i] - y[j]) < 1.2)
    i, j = i[m], j[m]
    return connected_components(coo_matrix((np.ones(len(i)), (i, j)), shape=(len(G), len(G))), directed=False)[1]


def one(cell):
    t0 = time.time()
    LOST[:] = [0, 0]
    cx, cz = map(int, cell.split('x'))
    st = collections.Counter()
    z = np.load(os.path.join(SRC, cell + '.npz'))
    up = {}
    for k in ('K', 'P'):
        if k in z.files and len(z[k]):
            T = z[k]
            n, L = normals(T)
            up[k] = T[(n[:, 1] > 0.5 * L) & (L > 1e-6)]
            st['in_' + k] = len(T)
    items = []             # [kind, sheet, polygon]
    for k in up:
        if len(up[k]):
            G, it = outline(up[k], k)
            for ii, p in it:
                items.append([k, Sheet(up[k][ii], G[ii], np.zeros(len(ii))), p])
    if not items:
        return cell, st
    box = (cx * CELL - 60, cz * CELL - 60, (cx + 1) * CELL + 60, (cz + 1) * CELL + 60)
    i = np.flatnonzero((A['ob'][:, 0] <= box[2]) & (A['ob'][:, 2] >= box[0]) & (A['ob'][:, 1] <= box[3]) & (A['ob'][:, 3] >= box[1]) & (A['OK'] <= 2))
    T, k = np.asarray(A['OT'][i]), A['OK'][i]
    n, L = normals(T)
    u = n[:, 1] > 0.5 * L
    T, k = T[u], k[u]
    G = shapely.polygons(T[:, :, [0, 2]])
    y = T[:, :, 1].mean(1)
    ar = shapely.area(G)
    wide = comps(G, y, 1.0)
    wa = np.bincount(wide, ar)
    tight = comps(G, y, 0.15)
    ta = np.bincount(tight, ar)
    kk = np.stack([np.bincount(tight, ar * (k == j), minlength=len(ta)) for j in (0, 1, 2)], 1)
    tree = shapely.STRtree(G)
    road = road_drape.new_road(cx, cz)
    rg = shapely.polygons(road[:, :, [0, 2]])
    ry = road[:, :, 1].mean(1)
    rt = shapely.STRtree(rg)

    def roadnear(g, h):
        j = rt.query(g, predicate='intersects')
        j = j[np.abs(ry[j] - h) < 2.0]
        return union(rg[j]) if len(j) else shapely.Polygon()
    keep, isles = [], collections.defaultdict(list)
    for it in items:
        q = it[2].representative_point()
        h = float(it[1].height(np.array([q.coords[0]]))[0])
        j = tree.query(q, predicate='intersects')
        j = j[np.abs(y[j] - h) < 1.2]
        it.append(h)
        if not len(j):
            keep.append(it)
            continue
        c = tight[j[0]]
        if wa[wide[j[0]]] < SCRAP:
            st['scraps'] += 1
            continue
        if 20 <= ta[c] < BIG and kk[c, 2] == 0 and kk[c, 0] > (0.12 if ta[c] < ISLE else 0.03) * ta[c] and kk[c, 1] > 0:
            isles[c].append(it)
        else:
            keep.append(it)
    for c, its in isles.items():
        ks = [x for x in its if x[0] == 'K']
        ps = [x for x in its if x[0] == 'P']
        done = False
        if ks and ps:
            o = union([x[2] for x in its])
            big = ta[c] >= ISLE
            o = o.buffer(2.2 if big else 0.8).buffer(-2.2 if big else -0.8)
            o = o.buffer(-1.3).buffer(1.3, quad_segs=6)
            o = max(polys(o), key=lambda g: g.area) if polys(o) else None
            if big and o is not None and (shapely.Polygon(o.exterior).area > 1.06 * o.area or o.area < 0.9 * union([x[2] for x in its]).area):
                o = None
            st['big islands'] += int(big and o is not None)
            if o is not None and o.area > 12:
                o = shapely.Polygon(o.exterior).simplify(0.08)
                ring = o.buffer(1.2).difference(o)
                if roadnear(ring, its[0][3]).intersection(ring).area > (0.75 if big else 0.85) * ring.area:
                    Sk = Sheet(np.concatenate([x[1].T for x in ks]), np.concatenate([x[1].G for x in ks]), None)
                    Sp = Sheet(np.concatenate([x[1].T for x in ps]), np.concatenate([x[1].G for x in ps]), None)
                    keep.append(['K', Sk, o.difference(o.buffer(-KERB)), its[0][3]])
                    inner = o.buffer(-(KERB - 0.6))
                    for g in polys(inner):
                        keep.append(['P', Sp, g, its[0][3]])
                    st['islands redrawn'] += 1
                    done = True
        if not done:
            keep += its
    items = keep
    # wedges of grass between two pavements or kerbs
    P = [x for x in items if x[0] == 'P']
    for x in P:
        near = [q[2] for q in items if q is not x and abs(q[3] - x[3]) < 1.5 and q[2].distance(x[2]) < 2.4] if len(items) < 40 else None
        if near is None:
            break
    pt = shapely.STRtree([x[2] for x in items])
    for x in P:
        j = [int(q) for q in pt.query(x[2], predicate='dwithin', distance=2.4) if abs(items[q][3] - x[3]) < 2.5]
        a = union([items[q][2] for q in j])
        add = []
        for g in polys(shapely.make_valid(close(a, 1.2).difference(a))):
            if 0.05 < g.area < 60 and g.distance(x[2]) < 0.02:
                h = float(x[1].height(np.array([g.representative_point().coords[0]]))[0])
                r = roadnear(g, h)
                m = tree.query(g, predicate='intersects')
                m = m[(k[m] == 2) & (np.abs(y[m] - h) < 2)]
                if r.intersection(g).area < 0.05 * g.area and not len(m):
                    add.append(g)
        if add:
            st['wedges closed'] += len(add)
            q = shapely.make_valid(close(union([x[2]] + [grow(g, 0.12) for g in add]), 0.02))
            q = [g for g in polys(q) if g.area > 0.5]
            if len(q) == 1:
                x[2] = q[0]
    flat = {}
    for kind in ('K', 'P'):
        g = [x[2] for x in items if x[0] == kind]
        if g:
            flat[kind] = union(g)
    if (k == 2).any():
        flat['MG'] = union(shapely.buffer(G[k == 2], 0.05))
    hide = {}
    ag = [flat[q] for q in ('P', 'MG') if q in flat]
    if ag:
        g = union(ag)
        shapely.prepare(g)
        hide['K'] = lambda q, g=g: shapely.contains_xy(g, q[:, 0], q[:, 1])
    if 'K' in flat:
        g = flat['K']
        shapely.prepare(g)
        hide['P'] = lambda q, g=g: shapely.contains_xy(g, q[:, 0], q[:, 1])
    out = collections.defaultdict(list)
    for kind, S, p, _ in items:
        txz, ty = TOLS[kind]
        for f in (1, 0.6, 0.35, 0.2, 0.1, 0.03, 0.001):
            r = surface(S.T, S.G, S.tree, p, txz * f, ty * f)
            if r is not None:
                break
        if r is None:
            out[kind].append(S.T)
            st['kept'] += len(S.T)
            continue
        out[kind].append(r[0])
        st['top_' + kind] += len(r[0])
        out[kind].append(walls(r[1], hide.get(kind)))
    res = {q: np.concatenate(v) for q, v in out.items()}
    for q, v in res.items():
        st['out_' + q] = len(v)
    d = os.path.join(W, 'kp')
    os.makedirs(d, exist_ok=True)
    np.savez(os.path.join(d, cell + '.npz'), **res)
    st['ms'] = int(1000 * (time.time() - t0))
    st['library slips caught'], st['not repaired'] = LOST
    return cell, st


if __name__ == '__main__':
    w = sys.argv[1]
    only = set(sys.argv[2].split(',')) if len(sys.argv) > 2 else None
    cells = sorted((f[:-4] for f in os.listdir(SRC) if not only or f[:-4] in only), key=lambda c: -os.path.getsize(os.path.join(SRC, c + '.npz')))
    t0, S, slow = time.time(), collections.Counter(), []
    with Pool(min(int(os.environ.get("PROCS", 8)), len(cells)), init, (w,)) as p:
        for c, s in p.imap_unordered(one, cells):
            slow.append((s['ms'], c))
            S.update(s)
    print(dict(S), 'slowest', sorted(slow)[-3:], round(time.time() - t0), 's')

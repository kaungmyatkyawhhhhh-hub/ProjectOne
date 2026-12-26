"""Lays the paint (L, LY, LZ) and the lane wear (W) on the rebuilt road surface and packs everything (26 Dec 2026).
    python road_drape.py <work dir> [cells]     npz/*.npz (road_rebuild.py), bridge.npz (bridge_rebuild.py) -> <work dir>/glb/road26_<n>.glb + road26_files.json
Paint lies PAINT over the road and follows every bend of it (a piece that would dip in or float is cut along the road's own
triangles); wear lies WEAR over it. Small streets' concrete (RC) gets one picture running on over the whole town (turned
27 degrees, 64 x 32 studs), so there is no seam where two streets meet and nothing is stretched."""
import collections, glob, json, math, os, sys, time
from multiprocessing import Pool
import numpy as np
import shapely
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import glb_join, road_pack
from road_clean import lift
from road_pack import code

ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
CELL = 1536.0
PAINT, WEAR = 0.08, 0.17
KN = {4: 'L', 5: 'LY', 6: 'LZ'}
ANG = math.radians(27)


def init(w):
    global W, A
    W = w
    A = {k: np.load(os.path.join(w, k + '.npy'), mmap_mode='r') for k in ('OT', 'ob')}
    A['OK'] = np.load(os.path.join(w, 'OK.npy'))


def new_road(cx, cz, pad=40.0):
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
                        t = t[(lo[:, 0] <= (cx + 1) * CELL + pad) & (hi[:, 0] >= cx * CELL - pad) & (lo[:, 1] <= (cz + 1) * CELL + pad) & (hi[:, 1] >= cz * CELL - pad)]
                    out.append(t)
    return np.concatenate(out) if out else np.zeros((0, 3, 3))


class Road:
    def __init__(self, T):
        self.T, self.G = T, shapely.polygons(T[:, :, [0, 2]])
        self.tree = shapely.STRtree(self.G)

    def at(self, q):
        """height of the road under points q (n, 3), at their own level; nan = none"""
        i, j = self.tree.query(shapely.points(q[:, [0, 2]]), predicate='intersects')
        y = lift(self.T[j], q[i][:, [0, 2]])
        d = np.abs(y - (q[i, 1] - PAINT))
        o = np.lexsort((d, i))
        i, y, d = i[o], y[o], d[o]
        u, f = np.unique(i, return_index=True)
        out = np.full(len(q), np.nan)
        ok = d[f] < 1.6
        out[u[ok]] = y[f][ok]
        return out


def drape(T, R, up):
    """triangles laid 'up' over the road; those that would dip or float are cut along the road's triangles"""
    v = T.reshape(-1, 3).copy()
    y = R.at(v)
    miss = np.isnan(y)
    v[~miss, 1] = y[~miss] + up
    N = v.reshape(-1, 3, 3)
    miss = miss.reshape(-1, 3).any(1)
    a, b, c = N[:, 0], N[:, 1], N[:, 2]
    P = np.stack([(a + b) / 2, (b + c) / 2, (c + a) / 2, (a + b + c) / 3, (a * 3 + b) / 4, (a + 3 * b) / 4, (b * 3 + c) / 4, (b + 3 * c) / 4, (c * 3 + a) / 4, (c + 3 * a) / 4], 1)
    d = P[:, :, 1] - R.at(P.reshape(-1, 3)).reshape(len(N), -1) - up
    cut = ~miss & (np.nan_to_num(np.abs(d), nan=0).max(1) > 0.025)
    out = [N[~cut]]
    ii = np.flatnonzero(cut)
    if len(ii):
        G = shapely.polygons(N[ii][:, :, [0, 2]])
        i, j = R.tree.query(G, predicate='intersects')
        m = np.abs(R.T[j][:, :, 1].mean(1) - N[ii][i][:, :, 1].mean(1)) < 1.6
        i, j = i[m], j[m]
        X = shapely.intersection(G[i], R.G[j])
        for g, k in zip(X, j):
            if g.geom_type != 'Polygon' or g.area < 2e-3:
                continue
            c = shapely.get_coordinates(g)[:-1]
            q = np.stack([c[:, 0], lift(np.repeat(R.T[k][None], len(c), 0), c) + up, c[:, 1]], 1)
            t = np.stack([np.repeat(q[:1], len(q) - 2, 0), q[1:-1], q[2:]], 1)
            n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])[:, 1]
            t[n < 0] = t[n < 0][:, [0, 2, 1]]
            out.append(t[np.abs(n) > 1e-4])
    return np.concatenate(out), int(miss.sum()), len(ii)


def cell_paint(cell):
    cx, cz = map(int, cell.split('x'))
    T = new_road(cx, cz)
    st, out = collections.Counter(), {}
    if not len(T):
        return cell, out, st
    R = Road(T)
    z = np.load(os.path.join(W, 'paint_src', cell + '.npz')) if os.path.exists(os.path.join(W, 'paint_src', cell + '.npz')) else None
    if z is not None:
        for k in z.files:
            t, miss, cut = drape(z[k], R, PAINT)
            out[k] = t
            st.update({'paint_in': len(z[k]), 'paint_out': len(t), 'paint_off_road': miss, 'paint_cut': cut})
    f = os.path.join(W, 'wear_src', cell + '.npz')
    if os.path.exists(f):
        z = np.load(f)
        P = z['P'].copy()
        P[:, 1] -= WEAR - PAINT
        y = R.at(P)
        bad = np.isnan(y)
        P[:, 1] = np.where(bad, P[:, 1] + WEAR - PAINT, y + WEAR)
        out['W'] = (P, z['N'], z['U'], z['C'], z['I'])
        st.update(wear=len(z['I']), wear_off_road=int(bad.sum()))
    return cell, out, st


def sources(work):
    """paint and wear per cell, once"""
    d = os.path.join(work, 'paint_src')
    if not os.path.isdir(d):
        os.makedirs(d)
        c = os.path.join(ROOT, 'build', 'road_clean', 'npz')
        for f in os.listdir(c):
            z = np.load(os.path.join(c, f))
            q = {k: z[k] for k in ('L', 'LY', 'LZ') if k in z.files and len(z[k])}
            if q:
                np.savez(os.path.join(d, f), **q)
    d = os.path.join(work, 'wear_src')
    if not os.path.isdir(d):
        os.makedirs(d)
        from roadbugs_index import num
        for f in glob.glob(os.path.join(ROOT, 'imports', 'sync', 'wear', 'wear_*.glb')):
            j, b = glb_join.read(f)

            def acc(i, n):
                a = j['accessors'][i]
                v = j['bufferViews'][a['bufferView']]
                ty = {5126: '<f4', 5123: '<u2', 5125: '<u4', 5121: 'u1'}[a['componentType']]
                return np.frombuffer(b, ty, a['count'] * n, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, n)
            for m in j['meshes']:
                p = m['primitives'][0]
                at = p['attributes']
                q = m['name'].split('_')
                c = np.array([num(q[2]), num(q[3]), num(q[4])])
                assert q[1].endswith('s0'), m['name']
                np.savez(os.path.join(d, q[1][:-2] + '.npz'), P=acc(at['POSITION'], 3).astype(float) * [-1, 1, -1] + c, N=acc(at['NORMAL'], 3).astype(float) * [-1, 1, -1],
                         U=acc(at['TEXCOORD_0'], 2).astype(float), C=acc(at['COLOR_0'], 4)[:, :3], I=acc(p['indices'], 1).astype(int).reshape(-1, 3))


def concrete_uv(T, cell):
    cx, cz = map(int, cell.split('x'))
    c, s = math.cos(ANG), math.sin(ANG)
    x, z = T[:, :, 0], T[:, :, 2]
    u, v = (x * c + z * s) / 64.0, (z * c - x * s) / 32.0
    X, Z = (cx + 0.5) * CELL, (cz + 0.5) * CELL
    return np.stack([u - round((X * c + Z * s) / 64.0), v - round((Z * c - X * s) / 32.0)], 2)


def pack(work, cells, done):
    named = []

    def add(kind, cell, w):
        if not len(w[4]):
            return
        lo, hi = w[0].min(0), w[0].max(0)
        assert (hi - lo).max() <= 2048, (kind, cell, hi - lo)
        n = sum(1 for q in named if q[3] == (kind, cell))
        named.append((code(kind, '%ss%d' % (cell, n), tuple((lo + hi) / 2), tuple(np.maximum(hi - lo, 0.05))), (lo + hi) / 2, w, (kind, cell)))

    def tris(kind, cell, T, C=None, U=None):
        for k in range(0, len(T), road_pack.MAX_TRIS):
            s = slice(k, k + road_pack.MAX_TRIS)
            add(kind, cell, road_pack.weld(T[s], None if C is None else C[s], None if U is None else U[s], snap=False))
    br = np.load(os.path.join(work, 'bridge.npz')) if os.path.exists(os.path.join(work, 'bridge.npz')) else {}
    for cell in cells:
        f = os.path.join(work, 'npz', cell + '.npz')
        if os.path.exists(f):
            z = np.load(f)
            for k in z.files:
                T = z[k]
                T = T[np.argsort(T[:, :, 0].mean(1) // 768 * 10 + T[:, :, 2].mean(1) // 768)] if len(T) > road_pack.MAX_TRIS else T
                tris(k, cell, T, None, concrete_uv(T, cell) if k == 'RC' else None)
        for part in ('kp', 'mg'):                        # kerbs and pavements (kerb_tidy.py), medians (median_split.py)
            f = os.path.join(work, part, cell + '.npz')
            if os.path.exists(f):
                z = np.load(f)
                for k in z.files:
                    T = z[k]
                    tris(k, cell, T[np.lexsort((T[:, :, 2].mean(1) // 256, T[:, :, 0].mean(1) // 768))])
        for k, v in done.get(cell, {}).items():
            if k == 'W':
                add('W', cell, v)
            else:
                tris(k, cell, v)
        for k in ('B', 'BR', 'BG'):
            if k + '_' + cell in br:
                tris(k, cell, br[k + '_' + cell], br[k + '_' + cell + '_c'] if k == 'BG' else None)
    d = os.path.join(work, 'glb')
    os.makedirs(d, exist_ok=True)
    for f in glob.glob(os.path.join(d, '*.glb')):
        os.remove(f)
    files, cur, size = [], [], 0
    for m in named:
        b = len(m[2][0]) * 36 + m[2][4].size * (4 if len(m[2][0]) >= 65535 else 2) + 900
        if cur and size + b > 16e6:
            files.append(cur)
            cur, size = [], 0
        cur.append(m)
        size += b
    files.append(cur)
    for i, f in enumerate(files):
        road_pack.write_glb(os.path.join(d, 'road26_%d.glb' % (i + 1)), [m[:3] for m in f])
    json.dump([[m[0] for m in f] for f in files], open(os.path.join(work, 'road26_files.json'), 'w'))
    n = collections.Counter()
    for m in named:
        n[m[3][0]] += len(m[2][4])
    print('files', len(files), 'meshes', len(named), 'triangles', dict(n), 'all', sum(n.values()))


def main(work, only=None):
    t0 = time.time()
    sources(work)
    cells = sorted({f[:-4] for d in ('npz', 'paint_src', 'wear_src') for f in os.listdir(os.path.join(work, d)) if f.endswith('.npz')})
    cells = [c for c in cells if not only or c in only]
    st, done = collections.Counter(), {}
    with Pool(int(os.environ.get("PROCS", 9)), init, (work,)) as p:
        for c, o, s in p.imap_unordered(cell_paint, cells):
            done[c] = o
            st.update(s)
    print(dict(st), round(time.time() - t0), 's')
    pack(work, cells, done)
    print(round(time.time() - t0), 's')


if __name__ == '__main__':
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'yangon', 'city'))
    main(sys.argv[1], set(sys.argv[2].split(',')) if len(sys.argv) > 2 else None)

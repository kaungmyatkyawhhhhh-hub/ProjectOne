"""Road surface as one clean skin per cell: no slits, no false holes, a tenth of the triangles (26 Dec 2026).

Why (owner, 26 Dec: "some roads have holes, lines, glitched textures and bugs"): the surface meshes (R, RA, RC, RU) were
6.9 million loose cut pieces. 211,000 of their edges did not meet their neighbour, and every one is a thin dark line on
the road. The dark patches and tar seams cut into the asphalt read as glitches too: gone.

    python road_rebuild.py <work dir> [cells, comma separated]      -> <work dir>/npz/<cell>.npz (kind -> triangles), stats
work dir holds T.npy K.npy (surface triangles, kind) and OT.npy OK.npy (kerbs, pavements, medians, barriers, paint).

How, per cell (the cells share only the points on their common line, which both work out from the same pieces):
  1 LEVELS: a piece with another road under it is one level up; touching pieces of one level = one sheet.
  2 each sheet: its pieces joined, slits up to 0.14 closed, holes with no kerb, median or pavement in them filled,
    then EXT wider all round, so it ends under the kerb (or under the next sheet) and no slit can show there.
  3 outlines, borders between asphalt and concrete and the cell's edge: simplified in 3D, then triangulated (cdt_blender.py).
  4 where the new surface is more than TOL off the old one, a point goes in, until it fits.
"""
import collections, json, os, socket, struct, subprocess, sys, time
from multiprocessing import Pool
import numpy as np
import shapely
from scipy.sparse import coo_matrix
from scipy.spatial import cKDTree
from scipy.sparse.csgraph import connected_components, dijkstra

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from road_clean import dp, lift, polys

BLENDER = r'C:/Program Files/Blender Foundation/Blender 3.6/blender.exe'
KINDS = ['R', 'RA', 'RC', 'RU']
CELL, MARGIN = 1536.0, 72.0
CLOSE = 0.07
EXT = 0.3
TOL = 0.03        # height (the paint and the lane wear are laid on the new surface again: road_drape.py)
TXZ, TY = 0.10, 0.02
GAP = 1.5         # closest two extra points
CLIFF = 2.0       # with more than this between them they are two roads
STEP = 0.9        # two pieces that touch with less than this between them are one road (old strips lie up to 0.7 apart)
FILL = 260.0      # a hole up to this big without anything in it is a mistake
SCRAP = 12.0


class CDT:
    def __init__(self):
        s = socket.socket()
        s.bind(('127.0.0.1', 0))
        s.listen(1)
        self.p = subprocess.Popen([BLENDER, '-b', '--factory-startup', '--python', os.path.join(HERE, 'cdt_blender.py'), '--', str(s.getsockname()[1])],
                                  stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        s.settimeout(60)
        self.s = s.accept()[0]
        self.s.settimeout(120)

    def take(self, n):
        b = bytearray()
        while len(b) < n:
            c = self.s.recv(min(1 << 20, n - len(b)))
            if not c:
                raise EOFError('triangulator gone')
            b += c
        return bytes(b)

    def __call__(self, P, E):
        self.s.sendall(struct.pack('<II', len(P), len(E)) + P.astype('<f8').tobytes() + E.astype('<i4').tobytes())
        n, m = struct.unpack('<II', self.take(8))
        V = np.frombuffer(self.take(16 * n), '<f8').reshape(-1, 2).copy()
        src = np.frombuffer(self.take(4 * n), '<i4')
        F = np.frombuffer(self.take(12 * m), '<i4').reshape(-1, 3)
        V[src >= 0] = P[src[src >= 0]]
        return V, F


def valid(g):
    return shapely.make_valid(g, method='structure', keep_collapsed=False)      # areas only, never a stray line


LOST = [0, 0]     # grow() caught a wrong answer; could not repair it


def grow(g, d):
    """wider (d > 0) or narrower. On a big outline the library now and then loses a whole ring: a block between streets paved over,
    or all side streets of an area gone (26 Dec, cells 16x15 and 26x25). So the area may only change by what d can explain."""
    first = None
    for k, grid in ((1, 0), (1.004, 0), (1, 0.001), (0.996, 0.003), (1.01, 0.005), (1, 0.01)):
        q = valid(shapely.set_precision(g, grid)) if grid else g
        r = q.buffer(d * k, join_style='mitre', mitre_limit=2.0)
        room = 1.5 * g.length * abs(d) + 12 * d * d * max(1, shapely.get_num_geometries(g)) + 1
        da = (r.area - g.area) * (1 if d > 0 else -1)
        if -1e-3 * g.length - 1 <= da <= room:
            return r
        LOST[0] += first is None
        first = r if first is None else first
    LOST[1] += 1
    return first


def union(gs, grid_size=None):
    """all joined. Never bigger than the parts together and never smaller than the biggest: the library broke that too (16x15: a block
    between streets came back as road)."""
    a = shapely.area(gs)
    if not len(a):
        return shapely.union_all(gs)
    first = None
    for grid in (grid_size, 0.0005, 0.001, 0.003, 0.01):
        r = shapely.union_all(gs, grid_size=grid) if grid == grid_size else shapely.union_all(shapely.make_valid(shapely.set_precision(gs, grid)), grid_size=grid)
        if a.max() - 1 <= r.area <= a.sum() + 1:
            return r
        LOST[0] += first is None
        first = r if first is None else first
    LOST[1] += 1
    return first


def close(g, d=CLOSE):
    return valid(grow(grow(g, d), -d))


class Sheet:
    def __init__(self, T, G, K):
        self.T, self.G, self.K = T, G, K
        self.tree = shapely.STRtree(G)

    fix = None

    def height(self, q):
        """the old height, except where a strip was tilted wrong: there the height of the driving surface (Boxes)"""
        h = self.old(q)
        return h if self.fix is None else self.fix(q, h)

    def old(self, q):
        """old height at points q (n, 2): the mean of the pieces that touch there, else the nearest piece's plane"""
        pt = shapely.points(q)
        i, j = self.tree.query(pt, predicate='dwithin', distance=0.02)
        y = lift(self.T[j], q[i])
        t = self.T[j][:, :, 1]
        y = np.clip(y, t.min(1) - 0.02, t.max(1) + 0.02)
        n = np.bincount(i, minlength=len(q))
        out = np.bincount(i, y, minlength=len(q)) / np.maximum(n, 1)
        far = np.flatnonzero(n == 0)
        if len(far):
            j = self.tree.nearest(pt[far])
            y = lift(self.T[j], q[far])
            t = self.T[j][:, :, 1]
            out[far] = np.clip(y, t.min(1) - 0.05, t.max(1) + 0.05)
        return out


class Boxes:
    """The invisible boxes cars drive on (build/city_1to1/RoadCollide_*.luau: middle, run, width) near a cell. They are smooth; many old
    road strips are tilted across, up to 2 studs at one end."""
    def __init__(self, box):
        b = A['bx']
        r = np.hypot(b[:, 3], b[:, 5]) / 2 + b[:, 6]
        b = b[(b[:, 0] > box[0] - r) & (b[:, 0] < box[2] + r) & (b[:, 2] > box[1] - r) & (b[:, 2] < box[3] + r)]
        L = np.hypot(b[:, 3], b[:, 5])
        self.b, self.u, self.L = b, b[:, [3, 5]] / L[:, None], L
        n = np.stack([-self.u[:, 1], self.u[:, 0]], 1)
        c, a, w = b[:, [0, 2]], self.u * (L / 2 + 0.3)[:, None], n * (b[:, 6] / 2)[:, None]
        self.tree = shapely.STRtree(shapely.polygons(np.stack([c - a - w, c + a - w, c + a + w, c - a + w], 1)))

    def at(self, q, h):
        """height of the box nearest to height h under each point, nan = none within 2.3 studs"""
        i, j = self.tree.query(shapely.points(q), predicate='intersects')
        t = ((q[i] - self.b[j][:, [0, 2]]) * self.u[j]).sum(1)
        y = self.b[j, 1] + t / self.L[j] * self.b[j, 4]
        d = np.abs(y - h[i])
        o = np.lexsort((d, i))
        i, y, d = i[o], y[o], d[o]
        k, f = np.unique(i, return_index=True)
        out = np.full(len(q), np.nan)
        out[k] = np.where(d[f] < 2.3, y[f], np.nan)
        return out

    def straighten(self, S, area):
        """gives sheet S its fix: where the old road leaves the usual distance to its box by more than 0.15 to 0.35, the box counts"""
        if not len(self.b):
            return 0
        x0, z0, x1, z1 = area.bounds
        g = np.stack(np.meshgrid(np.arange(x0 + 0.7, x1, 3.0), np.arange(z0 + 0.7, z1, 3.0)), 2).reshape(-1, 2)
        shapely.prepare(area)
        g = g[shapely.contains_xy(area, g[:, 0], g[:, 1])]
        if len(g) < 12:
            return 0
        h = S.old(g)
        b = self.at(g, h)
        k = np.isfinite(b)
        if k.sum() < 12:
            return 0
        g, e = g[k], (h - b)[k]
        tr = cKDTree(g)
        d, i = tr.query(g, k=min(75, len(g)), distance_upper_bound=16.0)
        v = np.where(np.isfinite(d), np.append(e, np.nan)[i], np.nan)
        m = np.nanmedian(v, axis=1)
        good = (np.abs(v - m[:, None]) < 0.2).sum(1) > 0.65 * np.isfinite(v).sum(1)
        good &= np.abs(m) < 0.3     # the box fits most of the road here (some areas were rebuilt after these boxes)
        off = np.flatnonzero(good & (np.abs(e - m) > 0.12))
        if len(off):         # only a strip with a step beside it is tilted wrong; a slope between two lanes has none
            r = np.arange(0, 9.1, 0.5)
            step = np.zeros(len(off))
            for u in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                q = (g[off][:, None] + r[None, :, None] * np.array(u)).reshape(-1, 2)
                y = S.old(q)
                y[~shapely.contains_xy(area, q[:, 0], q[:, 1])] = np.nan
                j = np.abs(np.diff(y.reshape(len(off), -1), axis=1))
                step = np.fmax(step, np.max(np.nan_to_num(j), axis=1))
            v = np.cross(S.T[:, 1] - S.T[:, 0], S.T[:, 2] - S.T[:, 0])[S.tree.nearest(shapely.points(g[off]))]
            good[off[(step < 0.2) | (np.hypot(v[:, 0], v[:, 2]) > 0.07 * np.abs(v[:, 1]))]] = False

        bad = np.flatnonzero(good & (np.abs(e - m) > 0.12))
        if not len(bad):
            return 0
        near_bad, dev = cKDTree(g[bad]), (e - m)[bad]

        def fix(q, h):       # only close to a strip found tilted, and only the way it is tilted
            b = self.at(q, h)
            dd, n = near_bad.query(q)
            want = b + m[bad][n]
            off = h - want
            ok = np.isfinite(b) & (dd < 4.5) & (off * dev[n] > 0) & (np.abs(off) < np.abs(dev[n]) + 0.5)
            w = np.where(ok, np.clip((np.abs(off) - 0.1) / 0.2, 0, 1), 0.0)
            return np.where(ok, h * (1 - w) + np.where(ok, want, 0) * w, h)
        S.fix = fix
        return int((good & (np.abs(e - m) > 0.35)).sum())


def load(work):
    global W, A, CD
    W = work
    A = {k: np.load(os.path.join(work, k + '.npy'), mmap_mode='r') for k in ('T', 'K', 'OT', 'OK')}
    A['tb'] = np.load(os.path.join(work, 'tb.npy'))
    A['ob'] = np.load(os.path.join(work, 'ob.npy'))
    A['bx'] = np.load(os.path.join(work, 'boxes_nov.npy'))
    CD = CDT()


def near(b, box):
    return np.flatnonzero((b[:, 0] <= box[2]) & (b[:, 2] >= box[0]) & (b[:, 1] <= box[3]) & (b[:, 3] >= box[1]))


def layers_of(T, G):
    """Splits the pieces into sheets. Two pieces that touch seen from above at different heights (a bridge's edge over a street) can
    never share a sheet, also when a ramp joins them further on: the ramp is cut halfway between the nearest such places.
    -> (one number per connected piece, one number per sheet, pairs of touching sheets with the pieces that touch, conflicts left)"""
    lo, hi = T[:, :, 1].min(1), T[:, :, 1].max(1)
    i, j = shapely.STRtree(G).query(G, predicate='dwithin', distance=2 * CLOSE)
    m = i < j
    i, j = i[m], j[m]
    d = np.where(lo[i] > hi[j], lo[i] - hi[j], np.where(lo[j] > hi[i], hi[i] - lo[j], 0.0))
    e = np.flatnonzero((np.maximum(hi[i], hi[j]) - np.minimum(lo[i], lo[j]) > 0.5) & (np.abs(d) <= STEP))
    if len(e):
        c = shapely.get_coordinates(shapely.shortest_line(G[i[e]], G[j[e]])).reshape(-1, 2, 2)
        y = [np.clip(lift(T[k[e]], c[:, q]), lo[k[e]] - 0.02, hi[k[e]] + 0.02) for q, k in enumerate((i, j))]
        d[e] = y[0] - y[1]
    n, w = len(T), T.mean(1)
    net = lambda q: connected_components(coo_matrix((np.ones(int(q.sum())), (i[q], j[q])), shape=(n, n)), directed=False)[1]
    same = np.abs(d) < STEP
    whole = net(same)
    v = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    road = (np.hypot(v[:, 0], v[:, 2]) < 0.5 * np.abs(v[:, 1])) & (np.abs(v[:, 1]) > 0.3)      # not the slivers and little cliffs between strips
    con = (np.abs(d) > CLIFF) & (whole[i] == whole[j]) & road[i] & road[j]
    up, dn = np.where(d[con] > 0, i[con], j[con]), np.where(d[con] > 0, j[con], i[con])
    lev = np.zeros(n, int)
    for _ in range(12):
        new = np.zeros(n, int)
        np.maximum.at(new, up, lev[dn] + 1)
        if (new == lev).all():
            break
        lev = new
    if len(up):
        src = np.unique(np.concatenate([up, dn]))
        far = np.linalg.norm(w[i[same]] - w[j[same]], axis=1) + 0.01
        _, _, by = dijkstra(coo_matrix((far, (i[same], j[same])), shape=(n, n)).tocsr(), directed=False, indices=src, min_only=True, return_predecessors=True)
        ok = by >= 0
        lev[ok] = lev[by[ok]]
    lab = net(same & (lev[i] == lev[j]))
    x = same & (lab[i] != lab[j])
    return whole, lab, (i[x], j[x]), int((lab[up] == lab[dn]).sum())


def tidy(U, sight):
    """asphalt and concrete meet on a clean line: teeth up to 6 studs go, and so does a small patch of the other kind"""
    for a, b in ((0, 2), (0, 1), (1, 2), (3, 2), (0, 3)):
        if a not in U or b not in U:
            continue
        both = close(union([U[a], U[b]]))
        for x, y in ((a, b), (b, a)):            # stray patches
            for p in polys(U[x]):
                if p.area < 1800 and sight.contains(p):
                    n = p.buffer(1.0).intersection(U[y]).area
                    if n > 0.25 * p.length:
                        U[x], U[y] = U[x].difference(p), union([U[y], p])
        A = []
        r = 5.0 if (a, b) == (0, 2) else 3.0      # asphalt and concrete: tongues up to 10 studs wide too
        for p in polys(U[a]):
            q = valid(grow(grow(grow(p, -r), 2 * r), -r)).intersection(both)
            A.append(q if q.area > 0.75 * p.area else p)
        A = valid(union(A))
        back = [g for g in polys(valid(U[a].difference(A))) if g.buffer(0.1).intersection(U[b]).area < 0.025 * g.length]
        if back:                                 # a tooth with none of the other kind next to it stays what it was
            A = valid(union([A] + back))
        U[b] = close(shapely.difference(both, A))
        U[a] = close(A.intersection(both))
        for k in (a, b):
            if U[k].is_empty:
                del U[k]
    return U


def rebuild(cell):
    t0 = time.time()
    LOST[:] = [0, 0]
    cx, cz = map(int, cell.split('x'))
    x0, z0 = cx * CELL, cz * CELL
    box = (x0, z0, x0 + CELL, z0 + CELL)
    big = (x0 - MARGIN, z0 - MARGIN, x0 + CELL + MARGIN, z0 + CELL + MARGIN)
    st = collections.OrderedDict(cell=cell, slits=0, slit_area=0.0, holes=[], scraps=[], steps=0, steep=0)
    idx = near(A['tb'], big)
    if not len(idx):
        return st
    T, K = np.asarray(A['T'][idx]), np.asarray(A['K'][idx])
    st['tri_in'] = int((near(A['tb'], box)).size)
    e = np.linalg.norm(T - np.roll(T, 1, 1), axis=2).max(1)
    v = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    junk = (np.ptp(T[:, :, 1], axis=1) > 0.6) & (np.abs(v[:, 1]) / np.maximum(e, 1e-9) < 0.5) & (np.hypot(v[:, 0], v[:, 2]) > 0.2 * np.abs(v[:, 1]))
    junk |= (np.ptp(T[:, :, 1], axis=1) > 1.0) & (np.hypot(v[:, 0], v[:, 2]) > 1.1 * np.abs(v[:, 1]))      # a thread of a triangle that hangs down into the ground or to a road below
    st['junk'] = int(junk.sum())
    JT, JK = T[junk], K[junk]
    T, K = T[~junk], K[~junk]
    G = shapely.polygons(T[:, :, [0, 2]])
    oi = near(A['ob'], big)
    OT, OK = np.asarray(A['OT'][oi]), np.asarray(A['OK'][oi])
    n = np.cross(OT[:, 1] - OT[:, 0], OT[:, 2] - OT[:, 0])
    up = (OK <= 3) & (np.abs(n[:, 1]) > 0.5 * np.linalg.norm(n, axis=1))
    OG = shapely.polygons(OT[up][:, :, [0, 2]])
    OY = OT[up][:, :, 1].mean(1)
    ot = shapely.STRtree(OG)
    pl = OT[OK >= 4]
    PG, PY = shapely.polygons(pl[:, :, [0, 2]]), pl[:, :, 1].mean(1)
    pt = shapely.STRtree(PG)
    whole, lab, seam, st['conflicts'] = layers_of(T, G)
    area = shapely.area(G)
    wa = np.bincount(whole, area)
    inner = shapely.box(*box)
    frame = shapely.box(box[0] - 8, box[1] - 8, box[2] + 8, box[3] + 8)
    whole_in = shapely.box(big[0] + 6, big[1] + 6, big[2] - 6, big[3] - 6)   # a hole is judged only when all of it is in sight
    touch = lambda g: g.intersects(frame)
    sheets, lines = [], []
    bx = Boxes(big)
    for c in np.unique(lab):
        ii = np.flatnonzero(lab == c)
        if wa[whole[ii[0]]] < SCRAP:
            p = T[ii].mean((0, 1))
            if box[0] <= p[0] < box[2] and box[1] <= p[2] < box[3]:
                st['scraps'].append([round(float(v), 1) for v in p] + [round(float(area[ii].sum()), 2)])
            continue
        S = Sheet(T[ii], G[ii], K[ii])
        U = {}
        raw = {k: union(S.G[S.K == k]) for k in np.unique(S.K)}
        for k in raw:
            U[k] = close(raw[k])
        if len(U) > 1:
            U = tidy(U, whole_in)
        raw = union(list(raw.values()))
        P = close(union(list(U.values())))
        if not P.is_empty:
            st['tilted'] = st.get('tilted', 0) + bx.straighten(S, P) * 9
        d = shapely.difference(P, raw)
        for g in polys(d):
            if g.area > 0.003 and frame.contains(g):
                st['slits'] += 1
                st['slit_area'] += g.area
        # wider slits and wedges along a kerb: closed too, unless a kerb, median, pavement or barrier stands in them
        ym = lambda g: float(S.height(np.asarray(g.representative_point().coords))[0])

        def flat(g):
            """the road round a hole lies in one plane: no filling between an upper and a lower road"""
            c = shapely.get_coordinates(shapely.segmentize(shapely.Polygon(g.exterior) if g.geom_type == 'Polygon' else g, 1.0))
            if len(c) < 3:
                return False
            y = S.height(c)
            M = np.column_stack([c - c.mean(0), np.ones(len(c))])
            return np.ptp(y) < STEP or np.abs(M @ np.linalg.lstsq(M, y, rcond=None)[0] - y).max() < STEP
        def empty(h, y):
            j = ot.query(h, predicate='intersects')
            j = j[np.abs(OY[j] - y) < 3.0]
            return (union(OG[j]).intersection(h).area / h.area if len(j) else 0.0) < 0.25
        more = [g for g in polys(valid(shapely.difference(close(P, 0.6), P))) if g.area > 0.02 and touch(g)]
        more = [g for g in more if empty(g, ym(g)) and flat(g)]
        P1 = union([P] + [grow(g, 0.05) for g in more]) if more else P
        wedge = [g for g in polys(valid(shapely.difference(close(P1, 3.0), P1))) if 0.3 < g.area < 150 and touch(g)]   # an open V between two roads
        more += [g for g in wedge if empty(g, ym(g)) and flat(g)]
        j = np.unique(ot.query(P.buffer(0.5), predicate='intersects')) if not P.is_empty else []
        if len(j):
            y = S.height(shapely.get_coordinates(shapely.centroid(OG[j])))
            j = j[np.abs(OY[j] - y) < 1.6]
        if len(j):
            ob = close(union(OG[j]))
            Pb = P.buffer(0.25)
            shapely.prepare(Pb)
            for p in polys(close(union([P, ob]), 0.1)):
                for r in p.interiors:
                    h = shapely.Polygon(r)
                    if 0.3 < h.area < FILL and touch(h) and shapely.boundary(h).intersection(Pb).length > 0.4 * h.length and empty(h, ym(h)) and flat(h):
                        more.append(h)
        for g in polys(valid(shapely.difference(close(P, 6.0), P))):       # an open fan or gap with paint across it
            if g.area > 0.3 and touch(g) and len(pl):
                y = ym(g)
                j = pt.query(g, predicate='intersects')
                j = j[np.abs(PY[j] - y) < 1.2]
                if len(j) and union(PG[j]).intersection(g).area > 0.05 and empty(g, y) and flat(g):
                    more.append(g)
        more = [g for g in more if whole_in.contains(g)]
        if more:
            for g in more:
                q = g.centroid
                if inner.contains(q) and g.area > 0.3:
                    st['holes'].append([round(q.x, 1), round(ym(g), 1), round(q.y, 1), round(g.area, 2)])
            P = close(union([P] + [grow(g, 0.05) for g in more]))
        out = []
        for p in polys(P):
            keep = []
            for r in p.interiors:
                h = shapely.Polygon(r)
                if h.area < 0.15:
                    continue
                fill = False
                if h.area < FILL and touch(h) and whole_in.contains(h):
                    y = ym(h)
                    fill = empty(h, y) and flat(h)
                    if fill:
                        q = h.centroid
                        if inner.contains(q):
                            st['holes'].append([round(q.x, 1), round(y, 1), round(q.y, 1), round(h.area, 2)])
                if not fill:
                    keep.append(r)
            out.append(shapely.Polygon(p.exterior, keep))
        P = valid(union(out))
        S.area = valid(grow(P, EXT)).intersection(frame)
        if S.area.is_empty:
            continue
        S.c = c
        ks = [k for k in (0, 1, 2, 3) if k in U]
        rim = shapely.boundary(P).buffer(0.12)
        done = None
        for k in ks[:-1] if len(ks) > 1 else []:
            b = shapely.boundary(U[k])
            b = b.difference(rim if done is None else union([rim, done.buffer(0.12)]))
            lines.append(b.intersection(inner))
            done = U[k] if done is None else union([done, U[k]])
        S.kinds = [k for k in ks]
        S.kg = [U[k] for k in ks]
        sheets.append(S)
    st['rings'] = list(LOST)
    if not sheets:
        return st
    # two sheets of one ramp meet on one line and share its heights
    no, pairs = {S.c: k for k, S in enumerate(sheets)}, collections.defaultdict(list)
    for i, j in zip(*seam):
        a, b = no.get(lab[i]), no.get(lab[j])
        if a is not None and b is not None:
            pairs[min(a, b), max(a, b)].append((i, j))
    for (a, b), l in pairs.items():
        l = np.array(l)
        side = lab[l] == sheets[a].c
        zone = shapely.intersection(*[close(union(G[np.unique(l[q])]), 0.02).buffer(0.7) for q in (side, ~side)])
        cut = sheets[a].area.intersection(zone)
        r = valid(sheets[b].area.difference(cut)) if not cut.is_empty else sheets[b].area
        if not r.is_empty:
            sheets[b].area = r
    lines += [shapely.boundary(valid(S.area.intersection(inner))) for S in sheets]
    # one net of lines, on a 0.01 grid
    lines.append(shapely.boundary(inner))
    flat = [g for l in lines if l is not None and not l.is_empty for g in shapely.get_parts(l) if g.length > 0]
    net = union(flat, grid_size=0.01)
    net = shapely.line_merge(net)
    areas = [S.area for S in sheets]
    for a in areas:
        shapely.prepare(a)
    X0 = np.array([x0 + CELL / 2, z0 + CELL / 2])
    pts, seg, key = [], [], {}

    def pid(p):
        k = (round(p[0] * 100), round(p[1] * 100))
        if k not in key:
            key[k] = len(pts)
            pts.append((k[0] / 100, k[1] / 100))
        return key[k]
    parts = shapely.get_parts(net)
    parts = parts[shapely.length(parts) >= 0.02]
    mids = shapely.get_coordinates(shapely.line_interpolate_point(parts, 0.5, normalized=True))
    wide = [a.buffer(0.05) for a in areas]
    for a in wide:
        shapely.prepare(a)
    on = np.stack([shapely.contains_xy(a, mids[:, 0], mids[:, 1]) for a in wide], 1)
    for l, at in zip(parts, on):
        at = np.flatnonzero(at)
        if not len(at):
            continue
        c = shapely.get_coordinates(shapely.segmentize(l, 6.0))
        if tuple(c[0]) > tuple(c[-1]):
            c = c[::-1]                          # the same way round in both cells
        ring = bool((np.abs(c[0] - c[-1]) < 1e-9).all())
        Y = [sheets[s].height(c) for s in at[:3]]
        if ring and len(c) > 4:
            R = np.stack([c[:-1, 0], Y[0][:-1], c[:-1, 1]], 1)
            q = dp(R, TXZ, TY)
            c = np.concatenate([q, q[:1]])[:, [0, 2]]
        elif len(c) > 2:
            c = c[dpn(np.concatenate([c / TXZ] + [y[:, None] / TY for y in Y], 1))]
        ids = [pid(p) for p in c]
        seg += [(a, b) for a, b in zip(ids, ids[1:]) if a != b]
    # the old corners are what the new surface must go through
    samp = []
    for s, S in enumerate(sheets):
        v = np.unique(np.round(S.T.reshape(-1, 3)[:, [0, 2]] * 100), axis=0) / 100
        m = (v[:, 0] > box[0] + 0.5) & (v[:, 0] < box[2] - 0.5) & (v[:, 1] > box[1] + 0.5) & (v[:, 1] < box[3] - 0.5)
        v = v[m]
        if len(v):
            samp.append((s, v, S.height(v)))
    E = np.unique(np.sort(np.array(seg), 1), axis=0)
    for rnd in range(14):
        P = np.array(pts)
        V, F = CD(P - X0, E)
        V = V + X0
        c = V[F].mean(1)
        tris = shapely.polygons(V[F])
        ok = shapely.area(tris) > 5e-5
        own, H = [], []
        for S in sheets:
            f = np.flatnonzero(ok & shapely.contains_xy(S.area, c[:, 0], c[:, 1]))
            h = np.full(len(V), np.nan)
            u = np.unique(F[f])
            if len(u):
                h[u] = S.height(V[u])
            own.append(f)
            H.append(h)
        for a in range(len(sheets)):
            for b in range(a + 1, len(sheets)):
                f = np.intersect1d(own[a], own[b], assume_unique=True)
                if (a, b) not in pairs and not len(f):
                    continue
                m = np.abs(H[a] - H[b]) < STEP
                H[a][m] = H[b][m] = (H[a][m] + H[b][m]) / 2
                own[b] = np.setdiff1d(own[b], f[m[F[f]].all(1)], assume_unique=True)       # the same ground twice: once is enough
        if rnd == 13:
            break
        add = 0
        have = shapely.STRtree(shapely.points(P))
        worst = 0.0
        for s, v, y in samp:
            f = own[s]
            if not len(f):
                continue
            t3 = np.concatenate([V[F[f]], H[s][F[f]][:, :, None]], 2)[:, :, [0, 2, 1]]
            i, j = shapely.STRtree(tris[f]).query(shapely.points(v), predicate='intersects')
            e = np.abs(lift(t3[j], v[i]) - y[i])
            o = np.argsort(-e)
            i, j, e = i[o], j[o], e[o]
            fst = np.unique(j, return_index=True)[1]
            i, e = i[fst], e[fst]
            m = e > TOL
            i, e = i[m], e[m]
            if not len(i):
                continue
            free = shapely.distance(shapely.points(v[i]), shapely.points(P[have.nearest(shapely.points(v[i]))])) > GAP
            for q in v[i[free]]:
                k = len(pts)
                if pid(q) == k:
                    add += 1
        if not add:
            break
    out = collections.defaultdict(list)
    err = []
    for s, S in enumerate(sheets):
        f = own[s]
        if not len(f):
            continue
        t = np.stack([V[F[f]][:, :, 0], H[s][F[f]], V[F[f]][:, :, 1]], 2)
        n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
        flip = n[:, 1] < 0
        t[flip] = t[flip][:, [0, 2, 1]]
        steep = (np.abs(n[:, 1]) < 0.75 * np.linalg.norm(n, axis=1)) & (np.ptp(t[:, :, 1], axis=1) > CLIFF)   # a cliff between two roads side by side: open, as before
        st['steep'] += int(steep.sum())
        t = t[~steep]
        if not len(t):
            continue
        k = np.full(len(t), S.kinds[0])
        if len(S.kinds) > 1:
            q = shapely.points(t.mean(1)[:, [0, 2]])
            k = np.array(S.kinds)[np.argmin(np.stack([shapely.distance(q, g) for g in S.kg], 1), 1)]
        for a in np.unique(k):
            out[KINDS[a]].append(t[k == a])
        for s2, v, y in samp:
            if s2 == s:
                i, j = shapely.STRtree(shapely.polygons(t[:, :, [0, 2]])).query(shapely.points(v), predicate='intersects')
                err.append(np.abs(lift(t[j], v[i]) - y[i]))
    if len(JT):      # threads that together make a bank between two roads (nothing else covers it) stay
        q = JT[:, :, [0, 2]].mean(1)
        m = shapely.contains_xy(inner, q[:, 0], q[:, 1])
        for a in areas:
            m &= ~shapely.contains_xy(a, q[:, 0], q[:, 1])
        if m.any():
            g = shapely.polygons(JT[m][:, :, [0, 2]])
            bank = close(union(g), 0.05).buffer(-0.2)
            if not bank.is_empty:
                bank = bank.buffer(0.3)
                shapely.prepare(bank)
                k = shapely.intersects(bank, g)
                st['banks'] = int(k.sum())
                for a in np.unique(JK[m][k]):
                    out[KINDS[a]].append(JT[m][k][JK[m][k] == a])
    out = {k: np.concatenate(v) for k, v in out.items()}
    if out:   # the paint must still lie on it: every corner and middle of the lines, 0.03 to 0.13 over the road
        N = np.concatenate(list(out.values()))
        L = OT[OK >= 4]
        q = np.concatenate([L.reshape(-1, 3), L.mean(1)])
        q = q[(q[:, 0] > box[0]) & (q[:, 0] < box[2]) & (q[:, 2] > box[1]) & (q[:, 2] < box[3])]
        i, j = shapely.STRtree(shapely.polygons(N[:, :, [0, 2]])).query(shapely.points(q[:, [0, 2]]), predicate='intersects')
        d = q[i, 1] - lift(N[j], q[i][:, [0, 2]])
        m = np.abs(d) < 1.5
        best = np.full(len(q), np.nan)
        best[i[m]] = d[m]
        st['paint'] = len(q)
        st['paint_low'] = int((best < 0.03).sum())
        st['paint_high'] = int((best > 0.15).sum())
        bad = q[(best < 0.03) | (best > 0.15)]
        st['paint_bad'] = np.round(bad[:: max(1, len(bad) // 12)], 1).tolist()[:12]
    e = np.concatenate(err) if err else np.zeros(1)
    st.update(tri_out=int(sum(map(len, out.values()))), rounds=rnd, err99=round(float(np.percentile(e, 99)), 4), err_over=int((e > 0.04).sum()), samples=len(e),
              sheets=len(sheets), slit_area=round(st['slit_area'], 1), s=round(time.time() - t0, 1))
    os.makedirs(os.path.join(W, 'npz'), exist_ok=True)
    json.dump(st, open(os.path.join(W, 'npz', cell + '.json'), 'w'))
    np.savez(os.path.join(W, 'npz', cell + '.npz'), **out)
    return st


def safe(cell):
    try:
        return rebuild(cell)
    except Exception as e:
        import traceback
        return dict(cell=cell, error=repr(e)[:200] + traceback.format_exc()[-400:])


def dpn(S):
    """Douglas-Peucker on an open line in any number of columns, 1 unit = the tolerance -> kept rows"""
    keep = np.zeros(len(S), bool)
    keep[[0, -1]] = True
    st = [(0, len(S) - 1)]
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
    return keep


def main(work, only=None, procs=int(os.environ.get('PROCS', 5))):
    for a, b in (('T', 'tb'), ('OT', 'ob')):
        if not os.path.exists(os.path.join(work, b + '.npy')):
            t = np.load(os.path.join(work, a + '.npy'), mmap_mode='r')
            np.save(os.path.join(work, b + '.npy'), np.concatenate([t[:, :, [0, 2]].min(1), t[:, :, [0, 2]].max(1)], 1))
    b = np.load(os.path.join(work, 'tb.npy'))
    cnt = collections.Counter(map(tuple, np.floor(np.concatenate([b[:, :2], b[:, 2:]]) / CELL).astype(int).tolist()))
    cells = [f'{x}x{z}' for (x, z), _ in cnt.most_common()]
    if only:
        cells = [c for c in cells if c in only]
    t0, S = time.time(), []
    if not only:     # a stopped run goes on where it was
        cells = [c for c in cells if not os.path.exists(os.path.join(work, 'npz', c + '.json'))]
        S = [json.load(open(os.path.join(work, 'npz', f))) for f in (os.listdir(os.path.join(work, 'npz')) if os.path.isdir(os.path.join(work, 'npz')) else []) if f.endswith('.json')]
    with Pool(min(procs, len(cells)), load, (work,)) as pool:
        for s in pool.imap_unordered(safe, cells):
            S.append(s)
    bad = [s for s in S if 'error' in s]
    if bad:
        print('FAILED', [(s['cell'], s['error']) for s in bad])
        S = [s for s in S if 'error' not in s]
    json.dump(S, open(os.path.join(work, 'rebuild%s.json' % ('_test' if only else '')), 'w'))
    f = lambda k: sum(s.get(k, 0) for s in S)
    print('cells', len(S), 'triangles', f('tri_in'), '->', f('tri_out'), '| slits', f('slits'), 'area', round(f('slit_area')), '| holes filled', sum(len(s['holes']) for s in S),
          '| scraps', sum(len(s['scraps']) for s in S), '| level conflicts left', f('conflicts'), '| tilted strips put level, sq studs', f('tilted'), '| hanging threads out', f('junk'), 'of them kept as banks', f('banks'), '| steep dropped', f('steep'), '| off by more than 0.04:', f('err_over'), 'of', f('samples'), '| paint', f('paint'), 'too low', f('paint_low'), 'too high', f('paint_high'), '|', round(time.time() - t0), 's')
    print('slowest', sorted(((s.get('s', 0), s['cell'], s.get('rounds')) for s in S))[-4:], 'worst 99%', sorted((s.get('err99', 0), s['cell']) for s in S)[-4:])


if __name__ == '__main__':
    main(sys.argv[1], set(sys.argv[2].split(',')) if len(sys.argv) > 2 else None)

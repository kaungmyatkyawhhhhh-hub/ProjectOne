"""Rebuild one place of the road map as clean drawn shapes (29 Dec 2026): what every place script shares.
A place = a region D. All drawn road, kerb, pavement, median and paint inside D goes out; new shapes go in, at the old heights.
    P = Place(cells, D)      old triangles (P.old[dir, kind]), P.H(xz) = smooth height of the old road, P.poly(kinds) = old outline
    P.top(kind, polygon, up)   a surface;  P.wall(kind, line, up0, up1)   a standing face;  P.paint(kind, polygon)   a marking
    P.save(work)               writes npz/ kp/ mg/ paint_src/ of the cells into <work>
Heights over the road: kerb 0.58, pavement and median 0.48 / 0.52."""
import os, re, sys
import numpy as np
import shapely
from shapely.geometry import LineString, Point, Polygon
from scipy.interpolate import LinearNDInterpolator, NearestNDInterpolator, RegularGridInterpolator
from scipy.ndimage import gaussian_filter
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.dirname(HERE))
from road_clean import lift
OLD = os.path.join(ROOT, 'build', 'road26')
KERB, UPK, UPP, GRID = 0.9, 0.58, 0.48, 20.0
DIRS = {'npz': ('R', 'RA', 'RC', 'RU'), 'kp': ('K', 'P'), 'mg': ('MG', 'MC'), 'paint_src': ('L', 'LY', 'LZ')}
WHERE = {k: d for d, ks in DIRS.items() for k in ks}


def src(work, d, c):
    """file of a cell; lines come from the whole map's new ones (paint_map.py) when they are there: build/road29b/paint_a"""
    a = os.path.join(ROOT, 'build', 'road29b', 'paint_a', c + '.npz')
    own = 'roads29' in os.path.abspath(work).replace(os.sep, '/').split('/')         # build/roads29/live and later: complete by themselves
    return a if d == 'paint_src' and not own and os.path.exists(a) else os.path.join(work, d, c + '.npz')


def polys(g):
    return [p for p in shapely.get_parts(g) if p.geom_type == 'Polygon' and p.area > 1e-3] if g is not None and not g.is_empty else []


def flat(T):
    """outline seen from above of the triangles that face up"""
    if not len(T):
        return Polygon()
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    T = T[np.abs(n[:, 1]) > 0.5 * np.linalg.norm(n, axis=1)]
    return shapely.union_all(shapely.buffer(shapely.polygons(T[:, :, [0, 2]]), 0.03, join_style='mitre')) if len(T) else Polygon()


def smooth(g, close, open_, q=10):
    """no corner sharper than these radii: inner corners 'close', outer corners 'open_'"""
    g = g.buffer(close, quad_segs=q).buffer(-close - open_, quad_segs=q).buffer(open_, quad_segs=q)
    return g.simplify(0.05)


def lanes(box):
    """traffic lanes near a box: [(road, way, lane, kind, points)]"""
    out = []
    for k in range(1, 100):
        f = os.path.join(ROOT, 'src', 'shared', f'YangonLanes1to1_{k}.lua')
        if not os.path.exists(f):
            break
        for m in re.finditer(r'\{ road = "([^"]*)", way = (-?\d+), lane = (\d+), kind = "(\w+)", closed = (\w+), yangon = true,(.*?)pts = \{ ([^}]*) \}', open(f, encoding='utf-8').read()):
            p = [float(v) for v in m[7].split(',') if v.strip()]
            p = np.array(p[:len(p) // 3 * 3]).reshape(-1, 3)
            i = (p[:, 0] > box[0]) & (p[:, 0] < box[2]) & (p[:, 2] > box[1]) & (p[:, 2] < box[3])
            if i.sum() > 1:
                if m[5] == 'true':
                    p, i = np.vstack([p, p[:1]]), np.append(i, i[0])
                out.append((m[1], int(m[2]), int(m[3]), m[4], p))
    return out


def cut_wall(t, m, a, b, D):
    """[(triangle, inside D)]: a standing face is cut where its foot line crosses the edge (31 Dec 2026: before, a long one stayed whole)"""
    L = float(np.hypot(*(b - a)))
    whole = [(t, bool(shapely.contains_xy(D, *(a + b) / 2)))]
    if L < 1e-3:
        return whole
    u = (b - a) / L
    foot = shapely.LineString([a, b])
    at = sorted({0.0, L, *[round(float(np.dot(c - a, u)), 4) for c in shapely.get_coordinates(foot.intersection(D.boundary))]})
    at = [v for i, v in enumerate(at) if i in (0, len(at) - 1) or .02 < v < L - .02]
    if len(at) < 3:
        return whole
    flat2 = np.column_stack([(t[:, [0, 2]] - a) @ u, t[:, 1]])
    g, out = shapely.Polygon(flat2), []
    for p, q in zip(at, at[1:]):
        inside = bool(shapely.contains_xy(D, *(a + u * (p + q) / 2)))
        for r in polys(g.intersection(shapely.box(p if p else -1, -1e5, q if q < L else L + 1, 1e5))):
            for e in shapely.get_parts(shapely.constrained_delaunay_triangles(r)):
                c = np.array(e.exterior.coords)[:3]
                w = np.column_stack([a[0] + u[0] * c[:, 0], c[:, 1], a[1] + u[1] * c[:, 0]])
                out.append((w[::-1] if np.dot(np.cross(w[1] - w[0], w[2] - w[0]), m) < 0 else w, inside))
    return out or whole


class Place:
    def __init__(self, cells, D, work=OLD, tidy=False):
        self.cells, self.D, self.keep, self.new = cells, D, {}, {}
        self.old = {}
        for d, ks in DIRS.items():
            for c in cells:
                f = src(work, d, c)
                z = np.load(f) if os.path.exists(f) else {}
                for k in z:
                    self.keep[d, c, k], cut = self.split(z[k])
                    self.old.setdefault(k, []).append(cut)
        self.old = {k: np.concatenate(v) for k, v in self.old.items()}
        self.tidy = tidy
        self.heights(work)

    def split(self, T, D=None):
        """(outside D, inside D); triangles on the edge are cut, at their own height"""
        D = self.D if D is None else D
        n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
        G = shapely.polygons(T[:, :, [0, 2]])
        shapely.prepare(D)
        far = ~shapely.intersects(D, G)
        if far.all():
            return T, T[:0]
        ins = ~far & shapely.covers(D, G)
        out, inn = [T[far]], [T[ins]]
        E = D.exterior
        for t, m, g in zip(T[~far & ~ins], n[~far & ~ins], G[~far & ~ins]):
            if abs(m[1]) < 0.02 * np.linalg.norm(m):                 # a standing face: cut along its foot line
                a = t[:, [0, 2]]
                i, j = max(((0, 1), (1, 2), (0, 2)), key=lambda e: np.hypot(*(a[e[0]] - a[e[1]])))
                for w, inside in cut_wall(t, m, a[i], a[j], D):
                    (inn if inside else out).append(w[None])
                continue
            for part, L in ((shapely.difference(g, D), out), (shapely.intersection(g, D), inn)):
                for p in polys(part):
                    for q in shapely.get_parts(shapely.constrained_delaunay_triangles(p)):
                        c = np.array(q.exterior.coords)[:3]
                        w = np.column_stack([c[:, 0], lift(np.repeat(t[None], 3, 0), c), c[:, 1]])
                        if np.cross(w[1] - w[0], w[2] - w[0])[1] * m[1] < 0:
                            w = w[::-1]
                        L.append(w[None])
        return np.concatenate(out), np.concatenate(inn)

    def heights(self, work):
        b = self.D.buffer(70).bounds
        S = []
        raw = []
        for c in self.cells:
            for d, k, up in (('npz', None, 0), ('kp', 'K', UPK), ('kp', 'P', UPP)):
                f = os.path.join(work, d, c + '.npz')
                if not os.path.exists(f):
                    continue
                z = np.load(f)
                for q in ([k] if k else z.files):
                    if q not in z.files:
                        continue
                    T = z[q]
                    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
                    lo, hi = T[:, :, [0, 2]].min(1), T[:, :, [0, 2]].max(1)
                    T = T[(n[:, 1] > 0.5 * np.linalg.norm(n, axis=1)) & (hi[:, 0] > b[0]) & (lo[:, 0] < b[2]) & (hi[:, 1] > b[1]) & (lo[:, 1] < b[3])]
                    if d == 'npz':
                        raw.append(T)
                    S.append(np.concatenate([T.reshape(-1, 3), T.mean(1)]) - [0, up, 0])
        self.raw = np.concatenate(raw)
        self.wide = {}
        big = self.D.buffer(60)
        for d, ks in DIRS.items():
            for c in ['%dx%d' % (i, k) for i in range(int(b[0] // 1536), int(b[2] // 1536) + 1) for k in range(int(b[1] // 1536), int(b[3] // 1536) + 1)] if d != 'paint_src' else ():
                f = os.path.join(work, d, c + '.npz')
                z = np.load(f) if os.path.exists(f) else {}
                for k in z:
                    T = z[k]
                    m = shapely.intersects(big, shapely.polygons(T[:, :, [0, 2]]))
                    self.wide.setdefault(k, []).append(T[m])
        self.wide = {k: shapely.make_valid(flat(np.concatenate(v))) for k, v in self.wide.items()}
        S = np.concatenate(S)
        if self.tidy:                                        # flat ground: pieces that hang down into a hole of the old road do not count
            from scipy.ndimage import distance_transform_edt, median_filter
            o = np.array(b[:2])
            from scipy.stats import binned_statistic_2d
            i = (S[:, 0] > b[0]) & (S[:, 0] < b[2]) & (S[:, 2] > b[1]) & (S[:, 2] < b[3])
            G = binned_statistic_2d(S[i, 0], S[i, 2], S[i, 1], 'median', [np.arange(b[k], b[k + 2] + 8, 8) for k in (0, 1)]).statistic
            j = distance_transform_edt(np.isnan(G), return_distances=False, return_indices=True)
            G = median_filter(G[tuple(j)], 9)
            level = lambda p: G[tuple(np.clip(((p - o) // 8).astype(int), 0, np.array(G.shape) - 1).T)]
            S = S[np.abs(S[:, 1] - level(S[:, [0, 2]])) < 1.4]
            self.raw = self.raw[(np.abs(self.raw[:, :, 1] - level(self.raw[:, :, [0, 2]].reshape(-1, 2)).reshape(-1, 3)) < 1.4).all(1)]
        self.rtree = shapely.STRtree(shapely.polygons(self.raw[:, :, [0, 2]]))
        u, i = np.unique(np.round(S[:, [0, 2]], 1), axis=0, return_index=True)
        self.lin, self.near = LinearNDInterpolator(u, S[i, 1]), NearestNDInterpolator(u, S[i, 1])
        gx, gz = np.arange(b[0], b[2] + 4, 4.0), np.arange(b[1], b[3] + 4, 4.0)
        X, Z = np.meshgrid(gx, gz, indexing='ij')
        q = np.column_stack([X.ravel(), Z.ravel()])
        Y = self.exact(q).reshape(X.shape)
        # only places with road under them count: beside a bridge the ground or the next bridge must not pull its edge up or down
        from scipy.ndimage import distance_transform_edt
        on = np.zeros(len(q), bool)
        on[np.unique(self.rtree.query(shapely.points(q), predicate='intersects')[0])] = True
        on = on.reshape(X.shape)
        w = gaussian_filter(on.astype(float), 1.2)
        F = np.where(on, gaussian_filter(np.where(on, Y, 0.0), 1.2) / np.maximum(w, 1e-9), Y)
        d, j = distance_transform_edt(~on, return_indices=True)
        F = np.where(on | (d > 4), F, F[tuple(j)])           # up to 16 studs beside the road: level with it
        self.field = RegularGridInterpolator((gx, gz), F, bounds_error=False, fill_value=None)

    def exact(self, q):
        """the old road's own height (highest where two lie over each other), else from what is around"""
        y = self.lin(q)
        y = np.where(np.isnan(y), self.near(q), y)
        i, j = self.rtree.query(shapely.points(q), predicate='intersects')
        if len(i):
            h = lift(self.raw[j], q[i])
            o = np.argsort(h)
            y[i[o]] = h[o]
        return y

    def H(self, q):
        """smooth in the middle, exactly the old road on the region's edge"""
        q = np.asarray(q, float).reshape(-1, 2)
        w = np.clip(shapely.distance(self.D.exterior, shapely.points(q)) / 24.0, 0, 1)
        y = self.field(q)
        m = w < 1
        if m.any():
            on = np.zeros(m.sum(), bool)
            on[self.rtree.query(shapely.points(q[m]), predicate='intersects')[0]] = True
            y[m] = np.where(on, w[m] * y[m] + (1 - w[m]) * self.exact(q[m]), y[m])
        return y

    def add(self, kind, T, C=None):
        if len(T):
            self.new.setdefault(kind, []).append(np.asarray(T, float))

    def even_boxes(self, g, grid, H, top=80.0, tol=0.04):
        """squares of 80, cut smaller only where the ground is not one slope: [(box, polygon part)]"""
        out, b = [], g.bounds
        todo = [(i * top, k * top, top) for i in range(int(b[0] // top), int(b[2] // top) + 1) for k in range(int(b[1] // top), int(b[3] // top) + 1)]
        while todo:
            x, z, s = todo.pop()
            q = shapely.intersection(g, shapely.box(x, z, x + s, z + s))
            if q.is_empty:
                continue
            if s > grid:
                e = q.bounds
                c = np.stack(np.meshgrid(np.linspace(e[0], e[2], 7), np.linspace(e[1], e[3], 7)), -1).reshape(-1, 2)
                c = np.vstack([c[shapely.dwithin(q, shapely.points(c), 1.0)], shapely.get_coordinates(q)[::3]])
                y = H(c)
                A = np.c_[c - c.mean(0), np.ones(len(c))]
                if np.abs(A @ np.linalg.lstsq(A, y, rcond=None)[0] - y).max() > tol:
                    todo += [(x + i * s / 2, z + k * s / 2, s / 2) for i in (0, 1) for k in (0, 1)]
                    continue
            out.append(q)
        return out

    def top(self, kind, g, up=0.0, grid=GRID, H=None):
        H = H or self.H
        out = []
        if getattr(self, 'lean', False) and not callable(up) and not g.is_empty:
            g, grid = shapely.GeometryCollection([p for q in self.even_boxes(g, grid, H) for p in polys(q)]), 1e6
        for p in polys(g):
            b = p.bounds
            for i in range(int(b[0] // grid), int(b[2] // grid) + 1):
                for k in range(int(b[1] // grid), int(b[3] // grid) + 1):
                    for q in polys(shapely.intersection(p, shapely.box(i * grid, k * grid, (i + 1) * grid, (k + 1) * grid))):
                        for t in shapely.get_parts(shapely.constrained_delaunay_triangles(q)):
                            c = np.array(t.exterior.coords)[:3]
                            a = (c[1, 0] - c[0, 0]) * (c[2, 1] - c[0, 1]) - (c[2, 0] - c[0, 0]) * (c[1, 1] - c[0, 1])
                            if abs(a) > 1e-4:
                                out.append(c if a < 0 else c[::-1])           # faces up (x, z seen from above)
        if out:
            c = np.array(out)
            y = H(c.reshape(-1, 2)).reshape(-1, 3)
            self.add(kind, np.stack([c[:, :, 0], y + (up(c.reshape(-1, 2)).reshape(-1, 3) if callable(up) else up), c[:, :, 1]], 2))

    def wall(self, kind, line, hi, lo, H=None, skip=None, step=GRID):
        """a standing face under every outline of a polygon (outward) or a line (to its right); hi / lo over the road"""
        H = H or self.H
        step = 40.0 if getattr(self, 'lean', False) and step == GRID else step
        for ln in ([r for p in polys(line) for r in [shapely.geometry.polygon.orient(p).exterior, *shapely.geometry.polygon.orient(p).interiors]] if line.geom_type in ('Polygon', 'MultiPolygon', 'GeometryCollection') else [line]):
            c = np.array(shapely.segmentize(ln, step).coords)
            f = lambda v, q: v(q) if callable(v) else np.full(len(q), v)
            y = H(c)
            a, b = np.column_stack([c[:, 0], y + f(hi, c), c[:, 1]]), np.column_stack([c[:, 0], y + f(lo, c), c[:, 1]])
            m = (c[1:] + c[:-1]) / 2
            ok = np.ones(len(m), bool) if skip is None else ~shapely.dwithin(skip, shapely.points(m), 0.15)
            for i in np.flatnonzero(ok):
                q = np.array([[a[i], b[i], b[i + 1]], [a[i], b[i + 1], a[i + 1]]])
                # orient(): outside lies to the right of travel in (x, z) seen with z as y
                d, n = c[i + 1] - c[i], np.cross(q[0, 1] - q[0, 0], q[0, 2] - q[0, 0])
                if n[0] * d[1] - n[2] * d[0] < 0:
                    q = q[:, ::-1]
                self.add(kind, q)

    def paint(self, kind, g):
        """long pieces are cut every 32 studs: road_drape loses parts of long ones on a slope; dashes stay whole"""
        big = [np.hypot(p.bounds[2] - p.bounds[0], p.bounds[3] - p.bounds[1]) > 30 for p in polys(g)]
        for w, grid in ((True, 32), (False, 1e6)):
            self.top(kind, shapely.union_all([p for p, x in zip(polys(g), big) if x == w]), 0.08, grid)

    def save(self, work):
        for d, ks in DIRS.items():
            os.makedirs(os.path.join(work, d), exist_ok=True)
            for c in self.cells:
                r = {}
                for k in ks:
                    v = [self.keep[d, c, k]] if (d, c, k) in self.keep else []
                    for T in self.new.get(k, []):
                        q = np.floor(T.mean(1)[:, [0, 2]] / 1536).astype(int)
                        v.append(T[(q == list(map(int, c.split('x')))).all(1)])
                    v = np.concatenate(v) if v else np.zeros((0, 3, 3))
                    if len(v):
                        r[k] = v
                np.savez(os.path.join(work, d, c + '.npz'), **r)


def dashes(ln, on, off, start=0.0):
    s, out = start, []
    while s < ln.length - on * 0.4:
        out.append(shapely.ops.substring(ln, s, min(s + on, ln.length)))
        s += on + off
    return out


def stripe(ln, w):
    return ln.buffer(w / 2, cap_style='flat', join_style='mitre')

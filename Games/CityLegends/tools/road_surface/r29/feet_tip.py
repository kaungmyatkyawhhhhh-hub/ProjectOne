"""The end of a bridge's parapet (31 Dec 2026). It runs on until the ramp and the road beside it are level (before, it stopped up to 2.5 studs
too high: an open step), comes down from full height to 0.95 in the last 24 studs, yellow and black on the last 6."""
import numpy as np
import shapely
from scipy.ndimage import gaussian_filter1d
from kit import *
from foot_parts import YB
RUN, LOWEST, LEVEL, MOST = 24.0, 0.95, 0.45, 76.0


def near_cells(p, r):
    a, b = np.floor((np.asarray(p) - r) / 1536).astype(int), np.floor((np.asarray(p) + r) / 1536).astype(int)
    return ['%dx%d' % (i, k) for i in range(a[0], b[0] + 1) for k in range(a[1], b[1] + 1)]


class Road:
    """top layer of the drawn road (and of kerbs) near a place"""
    def __init__(self, work, p, r):
        self.t = {}
        for name, d, ks in (('road', 'npz', DIRS['npz']), ('up', 'kp', ('K', 'P')), ('med', 'mg', ('MG', 'MC'))):
            T = []
            for c in near_cells(p, r):
                f = os.path.join(work, d, c + '.npz')
                if os.path.exists(f):
                    z = np.load(f)
                    T += [z[k] for k in z.files if k in ks]
            T = np.concatenate(T) if T else np.zeros((0, 3, 3))
            m = np.hypot(*(T.mean(1)[:, [0, 2]] - p).T) < r + 60
            T = T[m]
            n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
            T = T[np.abs(n[:, 1]) > .3 * np.linalg.norm(n, axis=1)]
            self.t[name] = T, shapely.STRtree(shapely.polygons(T[:, :, [0, 2]]))

    def __call__(self, q, name='road'):
        T, tr = self.t[name]
        y = np.full(len(q), -1e9)
        i, j = tr.query(shapely.points(q), predicate='intersects')
        if len(i):
            np.maximum.at(y, i, lift(T[j], q[i]))
        return np.where(y < -1e8, np.nan, y)


def tip_end(work, br, tip, inward, centre, most=MOST, to=None):
    """br = the dictionary of bridge.npz, changed in place. Returns (outline of the wall, its new tip, outward direction, how far it was run on)"""
    tip, u = np.array(tip, float), -np.array(inward, float) / np.hypot(*inward)          # u: outward, down the ramp
    n = np.array([-u[1], u[0]])
    n = n if (np.asarray(centre, float) - tip) @ n > 0 else -n                               # n: to the ramp's side
    cells = near_cells(tip, 110)
    R = Road(work, tip, 110)
    B = np.concatenate([br['B_' + c] for c in cells if 'B_' + c in br])
    B = B[np.hypot(B[:, :, 0] - tip[0], B[:, :, 2] - tip[1]).min(1) < 90]
    m = np.cross(B[:, 1] - B[:, 0], B[:, 2] - B[:, 0])
    F = B[m[:, 1] > .6 * np.linalg.norm(m, axis=1)]
    q = F.mean(1)[:, [0, 2]]
    a, o = (q - tip) @ u, (q - tip) @ n
    # the ramp's height along the wall
    s = np.arange(-70, 90, 2.0)
    import warnings
    warnings.simplefilter('ignore')
    y = np.nanmax([R(tip + u * s[:, None] + n * k) for k in (2.5, 4.5)], axis=0)
    ok = np.isfinite(y)
    if ok.sum() < 8:
        return print('   no ramp at', tip.round(1))
    y = gaussian_filter1d(np.interp(s, s[ok], y[ok]), 1.5, mode='nearest')
    H = lambda p: np.interp((np.asarray(p, float).reshape(-1, 2) - tip) @ u, s, y)
    i = np.hypot(F[:, :, 0] - tip[0], F[:, :, 2] - tip[1]).argmin(1)                    # judged at its corner nearest to the end: some are 60 long
    F1 = F[np.arange(len(F)), i]
    keep = np.abs(F1[:, 1] - H(F1[:, [0, 2]]) - 2.6) < 2.0
    keep |= np.abs(F.mean(1)[:, 1] - H(q) - 2.6) < 2.0
    g = shapely.union_all(shapely.buffer(shapely.polygons(F[keep][:, :, [0, 2]]), .05, join_style='mitre'))
    g = [p for p in polys(g) if p.distance(Point(tip)) < 2]
    if not g:
        return print('   no wall at', tip.round(1))
    g = max(g, key=lambda p: p.area)
    # how far the ramp stays over the road beside it, and where that step runs
    ext, seat = 0.0, []
    for t in np.arange(1, most, 2.0):
        k = np.arange(-6, 6.1, .5)
        h = R(tip + u * t + n * k[:, None])
        h2 = np.nan_to_num(h, nan=-1e9)
        up = [(np.nanmin(h[i + 1:i + 4]) - np.nanmax(h[i - 3:i + 1]) if np.isfinite(h[i - 3:i + 4]).all() else -9, k[i] + .25) for i in range(3, len(k) - 4)]
        d, at = max(up)
        if d < LEVEL:
            if t - ext > 5:
                break
            continue
        ext = t + 1
        seat.append((t, at))
    turn = 0.0
    if ext > 6 and len(seat) > 3:
        v = np.array(seat)
        w = np.median(v[:, 1])
        v = v[np.abs(v[:, 1] - w) < 2.5]
        turn = float(np.clip((v[:, 0] @ (v[:, 1] - 0)) / (v[:, 0] @ v[:, 0]), -.1, .1)) if len(v) > 3 else 0.0
    ext = ext if ext > 3 else 0.0
    if to is not None:                                                 # runs on to a given point
        ext, turn = float((np.array(to) - tip) @ u), float((np.array(to) - tip) @ n / ((np.array(to) - tip) @ u))
    plane = lambda lo, hi: Polygon([tip + u * lo - n * 7, tip + u * lo + n * 7, tip + u * hi + n * 7, tip + u * hi - n * 7])
    low = -(RUN + 2 - ext) if ext < RUN - 2 else -3.0                       # the old wall is replaced from here on
    old = max(polys(g.intersection(plane(low, 6))), key=lambda p: p.area)
    c = shapely.get_coordinates(old)
    e = c[(c - tip) @ u > -4.0]
    lo, hi = ((e - tip) @ n).min(), ((e - tip) @ n).max()
    if hi - lo > 2.6 or hi - lo < .8:
        mid_ = (lo + hi) / 2 if hi - lo > 2.6 else 0
        lo, hi = mid_ - .9, mid_ + .9
    if ext:
        u2 = u + n * turn
        w = shapely.union_all([old, Polygon([tip + u * -1.5 + n * lo, tip + u * -1.5 + n * hi, tip + u2 * ext + n * hi, tip + u2 * ext + n * lo])]).buffer(.05).buffer(-.05)
        w = max(polys(w), key=lambda p: p.area)
        end = tip + u2 * ext + n * (lo + hi) / 2
    else:
        w, end = old, tip
    # the old piece goes out
    P = Place(near_cells(tip, 12), Point(tip).buffer(6), work=work)
    P.keep, P.H = {}, H
    P.bg = ([], [])
    cut = old.buffer(.45, join_style='mitre').intersection(plane(low, 8))
    gone, tall = 0, []
    for c in cells:
        for k in ('B', 'BR'):
            key = f'{k}_{c}'
            if key not in br:
                continue
            out, i = P.split(br[key], cut)
            if not len(i):
                continue
            h = i[:, :, 1] - H(i[:, :, [0, 2]].reshape(-1, 2)).reshape(-1, 3)
            bad = np.ones(len(i), bool) if k == 'BR' else h.max(1) > .15
            if k == 'B':
                tall.append(i[bad])
            gone += int(bad.sum())
            br[key] = np.concatenate([out, i[~bad]])
    tall = np.concatenate(tall) if tall else np.zeros((0, 3, 3))
    v = tall.reshape(-1, 3)
    ty = v[:, 1] - H(v[:, [0, 2]])
    m = ((v[:, [0, 2]] - tip) @ u < low + 1) if len(v) else np.zeros(0, bool)
    full = float(np.clip(ty[m].max(), 1.6, 4.0)) if m.any() else 2.6
    foot = float(np.clip(np.percentile(ty, 3), -6, -1)) if len(v) else -3.6

    def up(p):
        t = np.clip(shapely.distance(Point(end), shapely.points(p)) / RUN, 0, 1)
        return LOWEST + (full - LOWEST) * t * t * (3 - 2 * t)
    c, pts = np.array(shapely.geometry.polygon.orient(w.simplify(.04)).exterior.coords), []
    for a, b in zip(c, c[1:]):
        L, s_ = np.hypot(*(b - a)), [0.0]
        while s_[-1] < L:
            d = np.hypot(*(a + (b - a) * s_[-1] / L - end))
            s_.append(s_[-1] + (6.0 if d < 30 else 14.0))
        pts += [a + (b - a) * x / L for x in s_[:-1]]
    o = Polygon(pts)
    P.top('B', o, up, grid=1e6)
    P.wall('B', o, up, min(-1.2, foot) if not ext else min(-3.2, foot), step=1e6, skip=plane(low - 1, low + .02))
    h = o.buffer(.07, join_style='mitre')
    for i in range(4):
        r = h.intersection(Point(end).buffer(1.5 * (i + 1) + .2, quad_segs=2).difference(Point(end).buffer(1.5 * i + .2, quad_segs=2) if i else Polygon()))
        for p in polys(r.simplify(.12)):
            P.top('_', p, lambda x: up(x) + .07, grid=1e6)
            P.wall('_', p, lambda x: up(x) + .07, -.6)
            t = np.concatenate(P.new.pop('_'))
            P.bg[0].append(t)
            P.bg[1].append(np.tile(YB[i % 2], (len(t), 3, 1)))
    C = np.concatenate(P.bg[1])
    new = {'B': np.concatenate(P.new['B']), 'BG': np.concatenate(P.bg[0])}
    for k, T in new.items():
        qc = np.floor(T.mean(1)[:, [0, 2]] / 1536).astype(int)
        for a in np.unique(qc, axis=0):
            i, c = (qc == a).all(1), '%dx%d' % tuple(a)
            z = np.zeros((0, 3, 3))
            br[f'{k}_{c}'] = np.concatenate([br.get(f'{k}_{c}', z), T[i]])
            if k == 'BG':
                br[f'BG_{c}_c'] = np.concatenate([br.get(f'BG_{c}_c', z).reshape(-1, 3, 3), C[i]])
    box = []                                                         # the wall that is new stands on small solid boxes, 2 studs square
    if ext:
        for t in np.arange(1, ext, 2.0):
            p = tip + (u + n * turn) * t + n * (lo + hi) / 2
            box.append(dict(x=round(p[0], 2), z=round(p[1], 2), top=round(float(H(p[None])[0] + up(p[None])[0]), 2), sx=1.8, sz=1.8, slopeX=0, slopeZ=0))
    print('   tip', tip.round(1), 'run on', round(ext), 'height', round(full, 2), 'foot', round(foot, 2), 'old out', gone, 'new', len(new['B']), '+', len(new['BG']), flush=True)
    return dict(wall=shapely.union_all([g, o]), tip=end, u=u, ext=ext, box=box)

"""Driving boxes around redrawn roundabouts (30 Dec 2026).  python ring_boxes.py <old work> <new work> <out prefix> x,z,r x,z,r ...
Writes <prefix>_road.json and <prefix>_raised.json (pavement, islands, dome). A box is needed where the drawn top is new or moved more than
0.3, and on pavement beside spots where an old pavement box has to go. A square of 12 (dome 16) is halved until its plane is nowhere above
ANYTHING drawn there, road at its foot included, and nowhere more than 0.3 below what it carries. Too small to fit = no box, never a high one."""
import json, os, sys
import numpy as np
import shapely
from scipy.spatial import cKDTree
import kit  # noqa (sets the path)
from road_clean import lift

LOW, SMALLEST = 0.30, 3.0


def top(work, D, g, folders):
    """highest drawn surface over every point"""
    T = []
    for d, kinds in folders:
        for c in os.listdir(os.path.join(work, d)):
            if not c.endswith('.npz'):
                continue
            i, k = map(int, c[:-4].split('x'))
            if shapely.box(i * 1536, k * 1536, i * 1536 + 1536, k * 1536 + 1536).intersects(D):
                q = np.load(os.path.join(work, d, c))
                T += [q[n] for n in q.files if n in kinds and q[n].ndim == 3]
    T = np.concatenate(T)
    P = shapely.polygons(T[:, :, [0, 2]])
    m = shapely.intersects(D, P)
    T, P = T[m], P[m]
    a = np.abs(shapely.area(P)) > 1e-3                             # standing faces of kerbs carry nothing
    T, P = T[a], P[a]
    i, j = shapely.STRtree(P).query(shapely.points(g), predicate='intersects')
    y = np.full(len(g), -1e9)
    np.maximum.at(y, i, lift(T[j], g[i]))
    return np.where(y < -1e8, np.nan, y)


ROAD, UP = [('npz', ('R', 'RC', 'RA', 'RU'))], [('kp', ('P', 'K')), ('mg', ('MG', 'MC'))]


def cover(g, y, need, size, out, why):
    """squares over the needed points of one kind"""
    def one(idx, x0, z0, s):
        if len(idx) < 3:
            return 0
        p = g[idx]
        lo, hi = p.min(0) - edge, p.max(0) + edge
        c = (lo + hi) / 2
        a = np.linalg.lstsq(np.c_[p - c, np.ones(len(p))], y[idx], rcond=None)[0] if len(idx) > 3 and np.all(np.ptp(p, axis=0) > 0) else np.array([0, 0, y[idx].min()])
        q = np.array(tree.query_ball_point(c, np.hypot(*(hi - lo)) / 2 + .3))
        q = q[np.all((g[q] > lo - .3) & (g[q] < hi + .3), axis=1)]
        a[2] -= max(0, (((g[q] - c) @ a[:2] + a[2]) - Y[q]).max())
        if (y[idx] - ((p - c) @ a[:2] + a[2])).max() <= LOW and np.abs(a[:2]).max() < .5:
            out.append(dict(x=round(float(c[0]), 1), z=round(float(c[1]), 1), top=round(float(a[2]) - .005, 2), sx=round(float(hi[0] - lo[0]), 1), sz=round(float(hi[1] - lo[1]), 1),
                            slopeX=round(float(a[0]), 4), slopeZ=round(float(a[1]), 4), why=why))
            return 0
        if s / 2 < SMALLEST:
            return len(idx)
        h, left = s / 2, 0
        for u in (0, 1):
            for v in (0, 1):
                m = (p[:, 0] >= x0 + u * h) & (p[:, 0] < x0 + u * h + h) & (p[:, 1] >= z0 + v * h) & (p[:, 1] < z0 + v * h + h)
                left += one(idx[m], x0 + u * h, z0 + v * h, h)
        return left
    edge = .5 if why == 'road' else 0.0                            # a raised box never hangs over the road beside it
    global Y
    Y = Y_all
    sq = {}
    for i in np.flatnonzero(need & ~np.isnan(y)):
        sq.setdefault((g[i, 0] // size, g[i, 1] // size), []).append(i)
    return sum(one(np.array(v), k[0] * size, k[1] * size, size) for k, v in sq.items())


def main(old, new, out, *spots):
    global Y_all, tree
    road, raised = [], []
    for s in spots:
        x, z, r = map(float, s.split(','))
        D = shapely.Point(x, z).buffer(r)
        g = np.stack(np.meshgrid(np.arange(x - r, x + r), np.arange(z - r, z + r)), -1).reshape(-1, 2) + .013
        g = g[shapely.contains_xy(D, g[:, 0], g[:, 1])]
        nr, nu, or_, ou = (top(w, D, g, f) for w, f in ((new, ROAD), (new, UP), (old, ROAD), (old, UP)))
        nr = np.where(~np.isnan(nu) & (nu > np.where(np.isnan(nr), -1e9, nr)), np.nan, nr)          # road hidden under pavement
        nu = np.where(np.isnan(nr), nu, np.nan)
        orr = np.where(~np.isnan(ou) & (ou > np.where(np.isnan(or_), -1e9, or_)), np.nan, or_)
        oa = np.fmax(ou, or_)
        Y_all = np.where(np.isnan(np.fmax(nr, nu)), 1e9, np.fmax(nr, nu))
        tree = cKDTree(g)
        need_r = ~np.isnan(nr) & (np.isnan(orr) | (np.abs(nr - orr) > .3))
        need_u = ~np.isnan(nu) & (np.isnan(oa) | (np.abs(nu - oa) > .3))
        gone = ~np.isnan(nr) & ~np.isnan(ou) & np.isnan(orr)                                        # an old pavement box stood here
        if gone.any():
            need_u |= ~np.isnan(nu) & (cKDTree(g[gone]).query(g, distance_upper_bound=12)[0] < 12)
        a, b = len(road), len(raised)
        l1 = cover(g, nr, need_r, 12, road, 'road')
        l2 = cover(g, nu, need_u, 16, raised, 'raised')
        print(s, 'road points', int(need_r.sum()), 'boxes', len(road) - a, 'no box', l1, '| raised points', int(need_u.sum()), 'boxes', len(raised) - b, 'no box', l2, flush=True)
    json.dump(road, open(out + '_road.json', 'w'), indent=0)
    json.dump(raised, open(out + '_raised.json', 'w'), indent=0)


if __name__ == '__main__':
    main(*sys.argv[1:])

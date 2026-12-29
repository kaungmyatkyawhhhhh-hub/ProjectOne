"""Where cars need a small driving box more.  python boxes.py <old work> <new work> <out.json> x,z,r x,z,r ...
A point every 2 studs on the new asphalt against the old drawn road (which lies on the driving boxes in Studio): no old road there,
or more than 0.3 studs up or down = a box of 12 x 12 at most, 1 thick, top on the new road. boxes_nov.npy is not used: a third of
the live road has no box in it."""
import json, os, sys
import numpy as np
import shapely
import kit  # noqa (sets the path)
from road_clean import lift


def surface(work, D, g):
    T = []
    for c in os.listdir(os.path.join(work, 'npz')):
        i, k = map(int, c[:-4].split('x'))
        if shapely.box(i * 1536, k * 1536, i * 1536 + 1536, k * 1536 + 1536).intersects(D):
            q = np.load(os.path.join(work, 'npz', c))
            T += [q[k] for k in q.files]
    T = np.concatenate(T)
    T = T[shapely.intersects(D, shapely.polygons(T[:, :, [0, 2]]))]
    i, j = shapely.STRtree(shapely.polygons(T[:, :, [0, 2]])).query(shapely.points(g), predicate='intersects')
    y = np.full(len(g), -1e9)
    np.maximum.at(y, i, lift(T[j], g[i]))
    return np.where(y < -1e8, np.nan, y)


def main(old, new, out, *spots):
    res = []
    for s in spots:
        x, z, r = map(float, s.split(','))
        D = shapely.Point(x, z).buffer(r)
        g = np.stack(np.meshgrid(np.arange(x - r, x + r, 2.0), np.arange(z - r, z + r, 2.0)), -1).reshape(-1, 2)
        g = g[shapely.contains_xy(D, g[:, 0], g[:, 1])]
        y, o = surface(new, D, g), surface(old, D, g)
        k = ~np.isnan(y)
        g, y, d = g[k], y[k], (y - o)[k]
        bad = np.isnan(d) | (np.abs(d) > 0.3)
        q = {}
        for p, h, e in zip(g[bad], y[bad], d[bad]):
            q.setdefault((p[0] // 12, p[1] // 12), []).append((*p, h, e))
        n = 0
        for v in q.values():
            v = np.array(v)
            if len(v) < 4:
                continue
            n += 1
            lo, hi = v[:, :2].min(0) - 1, v[:, :2].max(0) + 1
            a = np.linalg.lstsq(np.c_[v[:, :2] - (lo + hi) / 2, np.ones(len(v))], v[:, 2], rcond=None)[0]
            res.append(dict(x=round(float(lo[0] + hi[0]) / 2, 1), z=round(float(lo[1] + hi[1]) / 2, 1), top=round(float(a[2]), 2), sx=round(float(hi[0] - lo[0]), 1), sz=round(float(hi[1] - lo[1]), 1),
                            slopeX=round(float(a[0]), 4), slopeZ=round(float(a[1]), 4), why='no road before' if np.isnan(v[:, 3]).mean() > .5 else 'height %+.2f' % np.nanmedian(v[:, 3])))
        print(s, 'points', len(g), 'no road before', int(np.isnan(d).sum()), 'over 0.3 off', int((np.abs(d) > .3).sum()), 'worst', np.nanmax(np.abs(d)).round(2), 'boxes', n)
    json.dump(res, open(out, 'w'), indent=0)


if __name__ == '__main__':
    main(*sys.argv[1:])

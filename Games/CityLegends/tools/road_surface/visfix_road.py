"""The old patch plates (Roads.VisibleFix_*, <work dir>/visfix.txt: x y z sx sy sz look) become road where no road is (26 Dec 2026).
    python visfix_road.py <work dir>    adds triangles to T.npy, K.npy, tb.npy (once: visfix.done), so the plates can go"""
import os, sys
import numpy as np
import shapely
from road_clean import lift, polys
W = sys.argv[1]
if os.path.exists(os.path.join(W, 'visfix.done')):
    sys.exit('already in')
T, K, tb = np.load(os.path.join(W, 'T.npy')), np.load(os.path.join(W, 'K.npy')), np.load(os.path.join(W, 'tb.npy'))
new, area, whole = [], 0.0, 0.0
done = []
for l in open(os.path.join(W, 'visfix.txt')):
    x, y, z, sx, sy, sz, lx, ly, lz = map(float, l.split())
    f = np.array([lx, lz]) / np.hypot(lx, lz)
    r = np.array([-f[1], f[0]])
    c = np.array([x, z]) + np.array([[-1, -1], [1, -1], [1, 1], [-1, 1]]) @ np.stack([r * sx / 2, f * sz / 2])
    p = shapely.Polygon(c)
    h = lambda q: y + sy / 2 + (q - [x, z]) @ f * ly / np.hypot(lx, lz)
    b = p.bounds
    i = np.flatnonzero((tb[:, 0] <= b[2]) & (tb[:, 2] >= b[0]) & (tb[:, 1] <= b[3]) & (tb[:, 3] >= b[1]))
    t = T[i]
    t = t[np.abs(t[:, :, 1].mean(1) - h(t[:, :, [0, 2]].mean(1))) < 1.6]
    have = [shapely.union_all(shapely.buffer(shapely.polygons(t[:, :, [0, 2]]), 0.03))] + [g for g, e in done if abs(e - y) < 1.6 and g.intersects(p)]
    rest = p.difference(shapely.union_all(have))
    done.append((p, y))
    whole += p.area
    for g in polys(rest):
        if g.buffer(-0.05).is_empty:
            continue
        for d in shapely.get_parts(shapely.constrained_delaunay_triangles(g)):
            q = shapely.get_coordinates(d)[:3]
            if d.area > 0.01:
                area += d.area
                new.append(np.stack([q[:, 0], h(q), q[:, 1]], 1))
new = np.array(new)
n = np.cross(new[:, 1] - new[:, 0], new[:, 2] - new[:, 0])[:, 1]
new[n < 0] = new[n < 0][:, [0, 2, 1]]
print(len(done), 'plates', round(whole), 'sq studs; not on road', round(area), 'in', len(new), 'triangles')
np.save(os.path.join(W, 'T.npy'), np.concatenate([T, new.astype(T.dtype)]))
np.save(os.path.join(W, 'K.npy'), np.concatenate([K, np.zeros(len(new), K.dtype)]))
np.save(os.path.join(W, 'tb.npy'), np.concatenate([tb, np.concatenate([new[:, :, [0, 2]].min(1), new[:, :, [0, 2]].max(1)], 1).astype(tb.dtype)]))
open(os.path.join(W, 'visfix.done'), 'w').write(str(len(new)))

"""Road where cars drive but nothing was drawn (26 Dec 2026, owner: "some roads have holes, lines").
    python hole_fill.py <work dir>       once (holes.done); changes T.npy K.npy tb.npy
<work dir>/hole_boxes.txt: the driving boxes over a hole, one a line, 4 top corners x20 y50 z20 (RoadHoles26.luau lists them).
What of a box has no road, kerb, pavement or median at its level becomes road, at the height of the road round it. """
import os, sys, time
import numpy as np
import shapely
from road_clean import lift, polys
W, t0 = sys.argv[1], time.time()
if os.path.exists(os.path.join(W, 'holes.done')):
    sys.exit('already in')
load = lambda n: np.load(os.path.join(W, n + '.npy'))
T, K, tb, OT, OK, ob = load('T'), load('K'), load('tb'), load('OT'), load('OK'), load('ob')


class Near:
    """which triangles' boxes touch a box: 256-stud squares first"""
    def __init__(self, b):
        self.b = b
        k = np.floor((b[:, :2] + b[:, 2:]) / 512).astype(np.int64)
        k = k[:, 0] * 100000 + k[:, 1]
        self.o = np.argsort(k, kind='stable')
        self.k = k[self.o]

    def __call__(self, x, d=0):
        r = [np.arange(0)]
        for i in range(int((x[0] - d) // 256) - 1, int((x[2] + d) // 256) + 2):
            a, e = np.searchsorted(self.k, [i * 100000 + int((x[1] - d) // 256) - 1, i * 100000 + int((x[3] + d) // 256) + 2])
            r.append(self.o[a:e])
        r = np.concatenate(r)
        b = self.b[r]
        return r[(b[:, 0] <= x[2] + d) & (b[:, 2] >= x[0] - d) & (b[:, 1] <= x[3] + d) & (b[:, 3] >= x[1] - d)]


ntb, nob = Near(tb), Near(ob)


def level(t, h, d):
    return t[np.abs(t[:, :, 1].mean(1) - h(t[:, :, [0, 2]].mean(1))) < d]


new, kind, done, area = [], [], [], 0.0
for l in open(os.path.join(W, 'hole_boxes.txt')):
    c = np.array(l.split(), float).reshape(4, 3) / [20, 50, 20]
    p = shapely.Polygon(c[:, [0, 2]])
    M = np.linalg.lstsq(np.column_stack([c[:, [0, 2]] - c[:, [0, 2]].mean(0), np.ones(4)]), c[:, 1], rcond=None)[0]
    m = c[:, [0, 2]].mean(0)
    h = lambda q, M=M, m=m: (np.asarray(q) - m) @ M[:2] + M[2]
    b = p.bounds
    i = ntb(b, 6)
    i = i[np.abs(T[i][:, :, 1].mean(1) - h(T[i][:, :, [0, 2]].mean(1))) < 1.6]
    t = T[i]
    o = nob(b)
    o = o[OK[o] <= 3]
    g = OT[o]
    n = np.cross(g[:, 1] - g[:, 0], g[:, 2] - g[:, 0])
    g = level(g[n[:, 1] > 0.5 * np.linalg.norm(n, axis=1)], h, 2.2)
    have = [shapely.union_all(shapely.make_valid(shapely.buffer(shapely.polygons(np.concatenate([t, g])[:, :, [0, 2]]), 0.03)))] if len(t) + len(g) else []
    have += [q for q, e in done if abs(e - M[2]) < 1.6 and q.intersects(p)]
    rest = p.difference(shapely.union_all(have)) if have else p
    done.append((p, M[2]))
    if rest.is_empty:
        continue
    off, k = 0.0, 0
    if len(t):
        G = shapely.polygons(t[:, :, [0, 2]])
        w = shapely.area(shapely.intersection(shapely.make_valid(G), rest.buffer(4)))
        if w.sum() > 1:
            e = t[:, :, 1].mean(1) - h(t[:, :, [0, 2]].mean(1))
            s = np.argsort(e)
            off = float(np.clip(e[s][np.searchsorted(np.cumsum(w[s]), w.sum() / 2)], -0.6, 0.6))
            k = int(np.argmax(np.bincount(K[i], w, 4)))
    for q in polys(rest):
        if q.buffer(-0.9).is_empty:          # a thin strip along the road's edge: road_rebuild closes real slits itself
            continue
        for d in shapely.get_parts(shapely.constrained_delaunay_triangles(q)):
            if d.area > 0.01:
                x = shapely.get_coordinates(d)[:3]
                new.append(np.stack([x[:, 0], h(x) + off, x[:, 1]], 1))
                kind.append(k)
                area += d.area
new, kind = np.array(new), np.array(kind, K.dtype)
n = np.cross(new[:, 1] - new[:, 0], new[:, 2] - new[:, 0])[:, 1]
new[n < 0] = new[n < 0][:, [0, 2, 1]]
print(len(done), 'boxes; road added', round(area), 'sq studs,', len(new), 'triangles, kinds', np.bincount(kind, minlength=4), round(time.time() - t0), 's', flush=True)
T = np.concatenate([T, new.astype(T.dtype)])
K = np.concatenate([K, kind])
tb = np.concatenate([tb, np.concatenate([new[:, :, [0, 2]].min(1), new[:, :, [0, 2]].max(1)], 1).astype(tb.dtype)])

for n, a in (('T', T), ('K', K), ('tb', tb)):
    np.save(os.path.join(W, n + '.npy'), a)
open(os.path.join(W, 'holes.done'), 'w').write(str(len(new)))

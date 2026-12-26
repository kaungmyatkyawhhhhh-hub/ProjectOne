"""The roundabout at 35288,38108 (26 Dec 2026): the old map had a slab of road through its island, a quarter of the island and a piece of the
ring road missing, and white spikes in the grass. Draws island, kerb and the missing road again.
    python roundabout_fix.py <work dir>      once, after edge_smooth.py, before road_drape.py; changes npz/ mg/ kp/ of cells 22x24 and 23x24"""
import os, sys
import numpy as np
import shapely
W = sys.argv[1]
C, R = np.array([35288.0, 38108.5]), 76.0
CELLS = ('22x24', '23x24')
F = {(d, c): dict(np.load(os.path.join(W, d, c + '.npz'))) for d in ('npz', 'mg', 'kp') for c in CELLS}
if os.path.exists(os.path.join(W, 'roundabout.done')):
    sys.exit('already in')
rad = lambda t: np.hypot(t[:, :, 0] - C[0], t[:, :, 2] - C[1])
P2 = lambda t: shapely.make_valid(shapely.polygons(t[:, :, [0, 2]]))
cell = lambda t: '%dx%d' % tuple((t[:, [0, 2]].mean(0) // 1536).astype(int))


def add(d, k, tri):
    for c in CELLS:
        m = [t for t in tri if ('22x24' if t[:, 0].mean() < 35328 else '23x24') == c]
        if m:
            F[d, c][k] = np.concatenate([F[d, c].get(k, np.zeros((0, 3, 3))), np.array(m)])


def up(t):
    n = np.cross(t[1] - t[0], t[2] - t[0])
    return t if n[1] > 0 else t[::-1]


# out: grass, spikes and kerb of the old island, road inside it
for c in CELLS:
    for d, k, lim in (('mg', 'MG', 82), ('mg', 'MC', 82), ('kp', 'K', 79), ('kp', 'P', 74)):
        if k in F[d, c]:
            t = F[d, c][k]
            out = rad(t).max(1) < lim
            print(c, k, 'out', int(out.sum()))
            F[d, c][k] = t[~out]
# the road: what lies in the island goes, the ring gets its missing piece
road = np.concatenate([F['npz', c]['R'] for c in CELLS])
near = road[rad(road).min(1) < 160]
disc = shapely.Point(C).buffer(R - 0.6, quad_segs=48)
U = shapely.union_all(shapely.buffer(P2(near), 0.02))
isl = [np.concatenate([F['kp', c][k] for c in CELLS]) for k in ('K', 'P')] + [np.concatenate([F['mg', c]['MC'] for c in CELLS])]
isl = np.concatenate(isl)
isl = isl[(rad(isl).min(1) < 170)]
n = np.cross(isl[:, 1] - isl[:, 0], isl[:, 2] - isl[:, 0])
I = shapely.union_all(shapely.buffer(P2(isl[n[:, 1] > 0.5 * np.linalg.norm(n, axis=1)]), 0.02))
hole = U.buffer(16).buffer(-16).difference(U).difference(disc).difference(I)
hole = [g for g in shapely.get_parts(hole) if g.area > 6 and 60 < g.centroid.distance(shapely.Point(C)) < 135 and g.centroid.x > 35330 and g.centroid.y > 38120]
print('road missing in the ring:', [(round(g.area), [round(v) for v in g.centroid.coords[0]]) for g in hole])
from road_clean import lift
tree = shapely.STRtree(P2(near))


def tris(g, y):
    g = shapely.segmentize(g, 12)
    out = []
    for t in shapely.get_parts(shapely.constrained_delaunay_triangles(g)):
        q = np.array(t.exterior.coords)[:3]
        out.append(up(np.column_stack([q[:, 0], y(q), q[:, 1]])))
    return out


def level(q):
    i = tree.nearest(shapely.points(q))
    return np.array([lift(near[[a]], p[None])[0] if shapely.dwithin(shapely.Polygon(near[a][:, [0, 2]]), shapely.Point(p), 0.5) else near[a][:, 1].mean() for a, p in zip(i, q)])


for c in CELLS:
    t = F['npz', c]['R']
    m = rad(t).min(1) < R + 1
    keep, cut = [t[~m]], []
    for a in t[m]:
        g = shapely.difference(shapely.Polygon(a[:, [0, 2]]), disc)
        if g.area > 0.02:
            h = lambda q, a=a: lift(np.repeat(a[None], len(q), 0), q)
            for p in shapely.get_parts(g):
                if p.geom_type == 'Polygon' and p.area > 0.02:
                    cut += tris(p, h)
    F['npz', c]['R'] = np.concatenate(keep + ([np.array(cut)] if cut else []))
new = [t for g in hole for t in tris(g.buffer(0.05), level)]
add('npz', 'R', new)
print('road triangles added', len(new))
# kerb ring and the round lawn
a = np.linspace(0, 2 * np.pi, 97)
pt = lambda r, y: np.column_stack([C[0] + r * np.cos(a), np.full(97, y), C[1] + r * np.sin(a)])
Y, TOP = 49.13, 49.71
k1, k0, kb = pt(R, TOP), pt(R - 0.9, TOP), pt(R, Y - 0.35)
K = []
for i in range(96):
    K += [up(np.array([k0[i], k1[i], k1[i + 1]])), up(np.array([k0[i], k1[i + 1], k0[i + 1]]))]
    for t in (np.array([k1[i], kb[i], kb[i + 1]]), np.array([k1[i], kb[i + 1], k1[i + 1]])):
        n = np.cross(t[1] - t[0], t[2] - t[0])
        o = t.mean(0) - [C[0], 0, C[1]]
        K.append(t if n @ o > 0 else t[::-1])
add('kp', 'K', K)
rings = [(R - 0.9, TOP - 0.06), (R - 6, 50.35), (R - 16, 51.0), (R - 30, 51.45), (22.0, 51.85)]
G = []
for (r1, y1), (r0, y0) in zip(rings, rings[1:]):
    p, q = pt(r1, y1), pt(r0, y0)
    for i in range(0, 96):
        G += [up(np.array([q[i], p[i], p[i + 1]])), up(np.array([q[i], p[i + 1], q[i + 1]]))]
q, m = pt(22.0, 51.85), np.array([C[0], 52.0, C[1]])
G += [up(np.array([m, q[i], q[i + 1]])) for i in range(0, 96)]
add('mg', 'MG', G)
print('kerb', len(K), 'lawn', len(G))
for (d, c), z in F.items():
    np.savez(os.path.join(W, d, c + '.npz'), **{k: v for k, v in z.items() if len(v)})
open(os.path.join(W, 'roundabout.done'), 'w').write('26 Dec 2026')

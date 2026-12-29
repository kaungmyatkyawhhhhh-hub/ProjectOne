"""Does a place look finished? (29 Dec 2026)   python check.py <work> <x> <z> <radius>
Reads the finished pieces (npz, kp, mg, paint29) and the traffic lanes, nothing from the scripts that drew them:
  kerb gaps    places on the road's outline with no kerb, wall, median or lane road within 1.3 studs
  sharp        corners of that outline that turn more than 35 degrees within 4 studs
  no line      places between two lanes of the same way and road with no line within 1.5 studs in 24 studs of driving
  off road     points of a line with no road under them;  stubs  = pavement pieces smaller than 60 sq studs"""
import os, sys
import numpy as np
import shapely
from shapely.geometry import LineString, Point
from kit import OLD, flat, lanes, polys


def load(work, d, box):
    out = {}
    for i in range(int(box.bounds[0] // 1536), int(box.bounds[2] // 1536) + 1):
        for k in range(int(box.bounds[1] // 1536), int(box.bounds[3] // 1536) + 1):
            f = os.path.join(work, d, f'{i}x{k}.npz')
            z = np.load(f) if os.path.exists(f) else {}
            for q in z:
                T = z[q]
                if T.ndim == 3 and len(T):
                    out.setdefault(q, []).append(T[shapely.intersects(box, shapely.polygons(T[:, :, [0, 2]]))])
    return {k: flat(np.concatenate(v)) for k, v in out.items()}


def main(work, x, z, r):
    D = Point(x, z).buffer(r)
    box = D.buffer(40)
    G = {}
    for d in ('npz', 'kp', 'mg', 'paint29'):
        G.update(load(work, d, box))
    e = shapely.Point()
    g = lambda *k: shapely.union_all([G.get(q, e) for q in k])
    road, conc = g('R').buffer(.15).buffer(-.15), g('RC', 'RA', 'RU')
    br = np.load(os.path.join(work, 'bridge.npz') if os.path.exists(os.path.join(work, 'bridge.npz')) else os.path.join(OLD, 'bridge.npz'))
    B = [br[k] for k in br.files if k.startswith('B_') and shapely.box(*[int(c) * 1536 for c in k[2:].split('x')], *[int(c) * 1536 + 1536 for c in k[2:].split('x')]).intersects(D)]
    B = np.concatenate(B) if B else np.zeros((0, 3, 3))
    B = B[shapely.intersects(D, shapely.points(B.mean(1)[:, [0, 2]]))]
    side = shapely.union_all([g('K', 'MC', 'MG', 'P'), flat(B), conc]).buffer(1.3)
    bad, sharp = [], []
    for p in polys(road):
        for ring in (p.exterior, *p.interiors):
            s = np.arange(0, ring.length, 1.0)
            q = shapely.line_interpolate_point(ring, s)
            c = shapely.get_coordinates(q)
            i = shapely.contains_xy(D, c[:, 0], c[:, 1]) & ~shapely.contains_xy(side, c[:, 0], c[:, 1])
            bad += [tuple(v) for v in c[i]]
            a, b = np.roll(c, 2, 0), np.roll(c, -2, 0)
            u, v = c - a, b - c
            t = np.abs(np.degrees(np.arctan2(u[:, 0] * v[:, 1] - u[:, 1] * v[:, 0], (u * v).sum(1))))
            j = (t > 35) & shapely.contains_xy(D, c[:, 0], c[:, 1]) & (ring.length > 20) & (shapely.distance(conc, q) > 4)
            sharp += [tuple(w) for w in c[j]]
    spots = lambda P: sorted({(int(a // 8 * 8), int(b // 8 * 8)) for a, b in P})
    L = {}
    for rd, w, l, k, p in lanes(box.bounds):
        L.setdefault((rd, w, l), []).append(LineString(p[:, [0, 2]]))
    white = g('L', 'LY')
    miss = []
    for (rd, w, l), A in L.items():
        for a in A:
            for b in L.get((rd, w, l + 1), []):
                a_ = a.intersection(D)
                for s in np.arange(12, a_.length - 12, 12.0):
                    q = a_.interpolate(s)
                    o = b.interpolate(b.project(q))
                    if not 6 < q.distance(o) < 14:
                        continue
                    m = Point((q.x + o.x) / 2, (q.y + o.y) / 2)
                    if road.contains(m) and white.distance(m) > 13.5:
                        miss.append((m.x, m.y))
    rng = np.random.default_rng(1)
    off = 0
    P = [t for q in polys(white.intersection(D)) for t in [q.representative_point()]]
    off = [(t.x, t.y) for t in P if not shapely.union_all([road, conc]).buffer(.2).contains(t)]
    stubs = [p for p in polys(g('P').buffer(.1).intersection(D.buffer(-10))) if p.area < 60]
    print(os.path.basename(work), 'kerb gaps', len(spots(bad)), spots(bad)[:9], '| sharp', len(spots(sharp)), spots(sharp)[:9], '| no line', len(spots(miss)), spots(miss)[:9],
          '| off road', len(off), [(round(a), round(b)) for a, b in off[:8]], '| stubs', [(round(p.centroid.x), round(p.centroid.y), round(p.area)) for p in stubs])


if __name__ == '__main__':
    main(sys.argv[1], *map(float, sys.argv[2:5]))

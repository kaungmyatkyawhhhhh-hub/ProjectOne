"""Solid concrete sides under the feet of flyover ramps (26 Dec 2026), as every real Yangon flyover has them. Before, you looked under
the deck into a wedge of stub pillars and bits of the lower road.
    python ramp_feet.py <work dir>     decks.pkl, T.npy, OT.npy, bridge.npz (bridge_rebuild.py) -> bridge.npz again (first copy: bridge_open.npz)
A foot is where the deck comes down to the road beside it. The wall reaches to where the road on the deck is LOW studs over the ground:
no car fits under that (deck 2 thick), so driving stays as it was. Pillars, heads and guards inside a foot go out."""
import collections, os, pickle, shutil, sys, time
import numpy as np
import shapely
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from bridge_rebuild import by_cell, sheet, solid
from road_clean import polys
from road_rebuild import close, grow

LOW, WING, IN = 7.0, 1.5, 0.45


def main(work):
    t0 = time.time()
    f, keep = os.path.join(work, 'bridge.npz'), os.path.join(work, 'bridge_open.npz')
    if not os.path.exists(keep):
        shutil.copy(f, keep)
    br = dict(np.load(keep))
    decks = pickle.load(open(os.path.join(work, 'decks.pkl'), 'rb'))
    T, tb = np.load(os.path.join(work, 'T.npy'), mmap_mode='r'), np.load(os.path.join(work, 'tb.npy'))
    OT, OK, ob = np.load(os.path.join(work, 'OT.npy'), mmap_mode='r'), np.load(os.path.join(work, 'OK.npy')), np.load(os.path.join(work, 'ob.npy'))
    D = [(shapely.make_valid(a), sheet(t)) for a, t in decks]
    dt = shapely.STRtree([a for a, _ in D])
    st, feet, new = collections.Counter(), [], collections.defaultdict(list)
    for n, (area, S) in enumerate(D):
        b = np.array(area.bounds) + (-160, -160, 160, 160)
        g = []
        for t, q, m in ((T, tb, None), (OT, ob, OK <= 1)):
            k = (q[:, 0] <= b[2]) & (q[:, 2] >= b[0]) & (q[:, 1] <= b[3]) & (q[:, 3] >= b[1])
            g.append(np.asarray(t[np.flatnonzero(k if m is None else k & m)]))
        g = np.concatenate(g)
        v = np.cross(g[:, 1] - g[:, 0], g[:, 2] - g[:, 0])
        g = g[np.abs(v[:, 1]) > np.maximum(0.8 * np.linalg.norm(v, axis=1), 0.05)]
        c = g.mean(1)
        on = np.zeros(len(g), bool)                       # what lies on a deck is no ground
        i, j = dt.query(shapely.points(c[:, [0, 2]]), predicate='dwithin', distance=2.0)
        for d in np.unique(j):
            k = i[j == d]
            on[k] |= np.abs(D[d][1].height(c[k][:, [0, 2]]) - c[k, 1]) < 1.2
        # ... except at the very end of a ramp, where the deck runs into the street
        g, c = g[~on], c[~on]
        q = S.T.mean(1)
        if not len(g):
            continue
        G = shapely.STRtree(shapely.polygons(g[:, :, [0, 2]]))
        i, j = G.query(shapely.points(q[:, [0, 2]]), predicate='dwithin', distance=45.0)
        dy = q[i, 1] - c[j, 1]
        ok = (dy > -0.8)
        i, j, dy = i[ok], j[ok], dy[ok]
        dist = shapely.distance(shapely.points(q[i][:, [0, 2]]), G.geometries[j])
        high = np.full(len(q), np.inf)                     # deck over the ground: the nearest few pieces count
        o = np.lexsort((dist, i))
        i, dy, dist = i[o], dy[o], dist[o]
        for u, s, e in zip(*(lambda u, s, m: (u, s, s + m))(*np.unique(i, return_index=True, return_counts=True))):
            w = dy[s:e][dist[s:e] <= dist[s] + 6.0]
            high[u] = np.median(w)
        k = high < LOW
        if not k.any():
            continue
        R = close(shapely.union_all(shapely.polygons(S.T[k][:, :, [0, 2]])), 0.6)
        R = grow(grow(R, -2.0), 2.0).intersection(area.buffer(-IN))
        for p in polys(shapely.make_valid(R)):
            m = shapely.contains_xy(p.buffer(1), q[:, 0], q[:, 2])
            if p.area < 250 or not m.any() or high[m].min() > 1.6:
                st['low deck without a foot, left open'] += p.area > 250
                continue
            p = shapely.Polygon(p.exterior)
            under = S.T.copy()
            under[:, :, 1] -= WING - 0.05
            U = sheet(under)
            for cell, a in by_cell(p):
                t = solid(a, U, LOW + 5.0, 0.2, 0.08, lid=False, foot=True)
                if t is None:
                    st['failed'] += 1
                    continue
                v = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
                t = t[np.abs(v[:, 1]) < 0.5 * np.linalg.norm(v, axis=1)]       # sides only
                mid = t.mean(1)                                                  # no walls on the lines between two areas
                x = np.stack([mid[:, 0] % 1536, mid[:, 2] % 1536], 1)
                fl = np.ptp(t[:, :, [0, 2]], axis=1)
                edge = ((np.minimum(x[:, 0], 1536 - x[:, 0]) < 0.02) & (fl[:, 0] < 0.02)) | ((np.minimum(x[:, 1], 1536 - x[:, 1]) < 0.02) & (fl[:, 1] < 0.02))
                new['B_' + cell].append(t[~edge])
            st['feet'] += 1
            st['studs of ramp closed'] += int(p.length / 2)
            feet.append((n, p, S))
    # what stands inside a foot
    for key in list(br):
        if key.endswith('_c') or key.startswith('BR'):
            continue
        t = br[key]
        c = t.mean(1)
        out = np.zeros(len(t), bool)
        for _, p, S in feet:
            b = p.bounds
            i = np.flatnonzero((c[:, 0] > b[0]) & (c[:, 0] < b[2]) & (c[:, 2] > b[1]) & (c[:, 2] < b[3]))
            if len(i):
                i = i[shapely.contains_xy(p.buffer(-0.3), t[i][:, :, 0], t[i][:, :, 2]).all(1)]
            if len(i):
                y = S.height(c[i][:, [0, 2]])
                out[i[(t[i][:, :, 1].max(1) < y - WING - 0.3) & (c[i, 1] > y - 20)]] = True
        st['triangles hidden inside, out'] += int(out.sum())
        br[key] = t[~out]
        if key + '_c' in br:
            br[key + '_c'] = br[key + '_c'][~out]
    for k, v in new.items():
        v = np.concatenate(v)
        st['new triangles'] += len(v)
        br[k] = np.concatenate([br[k], v]) if k in br else v
    np.savez(f, **br)
    pickle.dump([(n, p) for n, p, _ in feet], open(os.path.join(work, 'feet.pkl'), 'wb'))
    print(dict(st), round(time.time() - t0), 's')
    print([(n, *map(round, p.centroid.coords[0]), round(p.length / 2)) for n, p, _ in feet][:60])


if __name__ == '__main__':
    main(sys.argv[1])

"""python seam_pair.py <work> <plan.pkl> <force.json>     a side street must not run over the road it meets (31 Dec 2026)
Two borders of the same two surfaces that lie face to face over one road: the patch between them gets the surface of the road that goes on
behind both of them. Writes npz in place; force.json = the new borders at the mouths, for one more round of seam_plan.py (FORCE=force.json)."""
import collections, json, os, pickle, sys, time
import numpy as np
import shapely
from shapely.geometry import LineString, Point, Polygon
from seam_cut import BRIDGE, halves, paint
from seam_plan import KINDS, load


def main(work, plan, force):
    t0 = time.time()
    T, K, C = load(work)
    G = shapely.polygons(T[:, :, [0, 2]])
    tree = shapely.STRtree(G)
    LP, LG = paint(work)
    LT = shapely.STRtree(LG)
    R = [r for r in pickle.load(open(plan, 'rb')) if r['corners'] == 0 and 8 < r["long"] < 110]
    mid = np.array([r['old'].interpolate(.5, normalized=True).coords[0] for r in R])
    st, now, spots = collections.Counter(), {}, []
    pairs = []
    for i in range(len(R)):
        for j in np.flatnonzero(np.hypot(*(mid[i + 1:] - mid[i]).T) < 75) + i + 1:
            if R[i]['kinds'] == R[j]['kinds'] and abs(R[i]['y'] - R[j]['y']) < 4:
                pairs.append((np.hypot(*(mid[i] - mid[j])), i, j))
    used = set()
    for dist, i, j in sorted(pairs):
        if i in used or j in used:
            continue
        a, b = (np.array([r['old'].coords[0], r['old'].coords[-1]]) for r in (R[i], R[j]))
        if np.hypot(*(a - b).T).sum() > np.hypot(*(a - b[::-1]).T).sum():
            b = b[::-1]
        u, v = a[1] - a[0], b[1] - b[0]
        if u @ v < .25 * np.hypot(*u) * np.hypot(*v):
            continue
        q = Polygon([a[0], a[1], b[1], b[0]])
        if not q.is_valid or q.area < 40:
            continue
        y = (R[i]['y'] + R[j]['y']) / 2
        n = tree.query(q.buffer(12), predicate='intersects')
        n = n[np.abs(T[n][:, :, 1].mean(1) - y) < 4]
        ar = {k: shapely.area(shapely.intersection(G[n[K[n] == k]], q)).sum() for k in R[i]['kinds']}
        B = max(ar, key=ar.get)                                    # the patch
        A = next(k for k in ar if k != B)
        if ar[B] < .85 * q.area:
            continue
        # which open side is a street of the patch's own surface, which one a kerb
        sides, reg = [], [q.buffer(.08, join_style='mitre')]
        for e in (0, 1):
            p1, p2 = a[e], b[e]
            w = p2 - p1
            L = np.hypot(*w)
            o = np.array([-w[1], w[0]]) / max(L, .1)
            if o @ ((p1 + p2) / 2 - np.array(q.centroid.coords[0])) < 0:
                o = -o
            t = shapely.points([(p1 + w * s + o * 5) for s in (.35, .5, .65)])
            on = {k: [tree_hit(G, n[K[n] == k], z) for z in t] for k in (A, B)}
            if sum(on[B]) >= 2 and L > 6:
                sides.append((p1, p2))
            elif any(on[A]):
                sides = None
                break
            else:
                reg.append(Polygon([p1, p2, p2 + o * 6, p1 + o * 6]).buffer(.08, join_style='mitre'))
        if not sides or len(sides) == 2 and A > B:
            st['no street behind it' if sides is not None and not sides else 'left alone'] += 1
            continue
        if any(c in BRIDGE for c in C[n]):
            st['bridge'] += 1
            continue
        reg = shapely.union_all(reg)
        if A > B:
            w = LT.query(reg, predicate='intersects')
            w = w[np.abs(LP[w][:, :, 1].mean(1) - y) < 3]
            if shapely.area(shapely.intersection(LG[w], reg)).sum() > 1:
                st['lines on it'] += 1
                continue
        used |= {i, j}
        shapely.prepare(reg)
        for m in n[K[n] == B]:
            P = now.get(m, [(T[m], K[m])])
            new = []
            for t, k in P:
                ps = [t]
                for p1, p2 in sides:
                    w = (p2 - p1) / np.hypot(*(p2 - p1))
                    ps = [h for t_ in ps for h, _ in halves(t_, p1, np.array([-w[1], w[0]]))]
                new += [(h, A if k == B and shapely.contains_xy(reg, *h.mean(0)[[0, 2]]) else k) for h in ps] if k == B else [(t, k)]
            if {k for _, k in new} != {k for _, k in P}:
                now[m] = new if len({k for _, k in new}) > 1 else [(t, A) for t, _ in P]
        spots += [[float(x) for x in (np.array(s[0]) + s[1]) / 2] for s in sides]
        st['patch, %d street%s behind it' % (len(sides), 's' * (len(sides) > 1))] += 1
    N = collections.defaultdict(list)
    for m, P in now.items():
        for t, k in P:
            N[C[m], int(k)].append(t)
    keep = np.ones(len(T), bool)
    keep[list(now)] = False
    for c in sorted({c for c, _ in N}):
        o = {}
        for k, name in enumerate(KINDS):
            v = np.concatenate([T[(C == c) & keep & (K == k)]] + ([np.array(N[c, k])] if N.get((c, k)) else []))
            if len(v):
                o[name] = v
        np.savez(os.path.join(work, 'npz', c + '.npz'), **o)
    json.dump(spots, open(force, 'w'))
    print(dict(st), 'cells', len({c for c, _ in N}), round(time.time() - t0), 's')


def tree_hit(G, i, p):
    return bool(shapely.intersects(G[i], p).any())


if __name__ == '__main__':
    main(*sys.argv[1:])

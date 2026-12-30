"""One clean line where two road surfaces meet (30 Dec 2026).  python seam_plan.py <work> <seeds.npz> <out.pkl> [x,z,r ...]
Finds every border between asphalt and concrete, kerb to kerb, counts its corners and plans the new line: at the kerb line of the road that runs
through, where both kerb curves end; where a street runs in at a flat angle straight across that street at the tip between the two.
Nothing is changed here: seam_cut.py moves the triangles between to the other surface."""
import collections, os, pickle, sys, time
import numpy as np
import json, os
import shapely
import shapely.ops
from shapely.geometry import LineString, Point
from scipy.spatial import cKDTree
from seams import corners

KINDS = ('R', 'RA', 'RC', 'RU')
REACH, TURN = 46, 20.0


def polys(g):
    return [p for p in shapely.get_parts(shapely.make_valid(g)) if p.geom_type == 'Polygon' and p.area > 1e-3] if g is not None and not g.is_empty else []


def load(work):
    T, K, C = [], [], []
    for f in sorted(os.listdir(os.path.join(work, 'npz'))):
        if f.endswith('.npz'):
            z = np.load(os.path.join(work, 'npz', f))
            for i, k in enumerate(KINDS):
                if k in z.files and len(z[k]):
                    T.append(z[k]), K.append(np.full(len(z[k]), i)), C.append(np.full(len(z[k]), f[:-4]))
    return np.concatenate(T), np.concatenate(K), np.concatenate(C)


class Kerb:
    """the road's edge around one end of a border: points 1 apart, s > 0 walks along the kerb out to the side 'far' lies on"""
    def __init__(self, Q, p, far, near, reach=REACH):
        r = min((r for g in polys(Q) for r in (g.exterior, *g.interiors)), key=lambda r: r.distance(p))
        self.L, self.r = r.length, r
        s0 = r.project(p)
        n = int(min(reach, r.length / 2 - 1))
        s = np.arange(-n, n + 1.0)
        c = shapely.get_coordinates(shapely.line_interpolate_point(r, (s0 + s) % r.length))
        t = shapely.get_coordinates(shapely.line_interpolate_point(r, (s0 + s + 1.5) % r.length)) - shapely.get_coordinates(shapely.line_interpolate_point(r, (s0 + s - 1.5) % r.length))
        g = shapely.points(c)
        a = shapely.distance(far, g) < .1
        k = slice(max(0, n - 9), n + 10)
        if (a[k] * np.sign(s[k])).sum() < 0:
            c, t, s = c[::-1], -t[::-1], s
        self.c, self.t, self.n = c, t / np.maximum(np.hypot(*t.T), 1e-9)[:, None], n

    def corner(self, other, start=-22):
        """how far out the kerb goes before it runs along the new line; None = it never turns away"""
        i0 = max(1, self.n + start)
        for i in range(i0, len(self.c) - 1):
            d = self.c[i] - other
            d = d / max(np.hypot(*d), 1e-9)
            cs, cr = self.t[i] @ d, 0
            if cs > np.cos(np.radians(TURN)):
                return max(i0, i - 1) if i > i0 else None
        return None


def plan_one(Q, major, minor, p, q, ln):
    """(line, corners found) for 'minor' running into 'major'"""
    A, B = Kerb(Q, p, major, minor), Kerb(Q, q, major, minor)
    a, b = A.c[A.n], B.c[B.n]
    ca = cb = None
    for _ in range(8):
        i = A.corner(b)
        ca = i
        if i is not None:
            a = A.c[i]
        else:
            w = A.c[max(0, A.n - 40):A.n + 40]
            a = w[np.hypot(*(w - b).T).argmin()] if cb is not None or _ else a
        j = B.corner(a)
        cb = j
        if j is not None:
            b = B.c[j]
        else:
            w = B.c[max(0, B.n - 40):B.n + 40]
            b = w[np.hypot(*(w - a).T).argmin()]
    n = (ca is not None) + (cb is not None)
    if n == 0:                                                  # a street that changes its surface half way: straight across, in the middle of the old border
        m = np.array(ln.interpolate(.5, normalized=True).coords[0])
        a, b = (k.c[np.hypot(*(k.c - m).T).argmin()] for k in (A, B))
    return LineString([a, b]), n


def across(Q, major, minor, p, q, reach):
    """a street that runs in at a flat angle: straight over it, as far out as it still has its own width (= at the tip)"""
    A, B = Kerb(Q, p, major, minor, reach), Kerb(Q, q, major, minor, reach)
    best = None
    for U, V in ((A, B), (B, A)):
        d, j = cKDTree(V.c).query(U.c)
        w = d[:max(5, U.n)].min()
        w = max(w, np.median(d[:max(5, U.n // 2)]) * .7)
        i = 0
        while i + 1 < len(d) and d[i + 1] <= max(1.12 * w, w + 1.5):
            i += 1
        c = LineString([U.c[i], V.c[j[i]]])
        if c.length > 4 and (best is None or c.length < best.length):
            best = c
    return best, 2


def main(work, seeds, out, *spots):
    t0 = time.time()
    T, K, C = load(work)
    G = shapely.polygons(T[:, :, [0, 2]])
    tree = shapely.STRtree(G)
    z = np.load(seeds)
    P, l = z['P'], z['l']
    o = np.argsort(l, kind='stable')
    groups = np.split(o, np.cumsum(np.bincount(l))[:-1])
    if spots:
        w = np.array([list(map(float, s.split(','))) for s in spots])
        groups = [g for g in groups if (np.hypot(P[g, 0].mean() - w[:, 0], P[g, 2].mean() - w[:, 1]) < w[:, 2]).any()]
    force = json.load(open(os.environ['FORCE'])) if 'FORCE' in os.environ else []      # borders that seam_pair.py has just made
    res, st, seen = [], collections.Counter(), set()
    for gi, g in enumerate(groups):
        pts = P[g]
        lo, hi = pts[:, [0, 2]].min(0) - 60, pts[:, [0, 2]].max(0) + 60
        i = tree.query(shapely.box(*lo, *hi), predicate='intersects')
        m = T[i].mean(1)
        d, j = cKDTree(pts[:, [0, 2]]).query(m[:, [0, 2]])
        i = i[np.abs(m[:, 1] - pts[j, 1]) < 1.0 + .12 * d]           # one level: a flyover above does not count
        kind = {k: shapely.union_all(shapely.buffer(G[i[K[i] == k]], .02, join_style='mitre')) for k in np.unique(K[i])}
        Q = shapely.union_all(list(kind.values())).buffer(.05, join_style='mitre').buffer(-.05, join_style='mitre')
        ks = sorted(kind)
        for x in range(len(ks)):
            for y in range(x + 1, len(ks)):
                a, b = kind[ks[x]], kind[ks[y]]
                s = shapely.intersection(a.boundary, b.buffer(.03))
                s = shapely.line_merge(shapely.union_all([e for e in shapely.get_parts(s) if e.length > 0])) if not s.is_empty else s
                s = [e for e in shapely.get_parts(s) if e.geom_type == 'LineString']
                if not s:
                    continue
                S = shapely.union_all(s).buffer(.12)
                for part in polys(S):                             # pieces with a hair between them are one border
                    mine = [e for e in s if e.intersects(part)]
                    tot = sum(e.length for e in mine)
                    if tot < 3 or np.min(cKDTree(pts[:, [0, 2]]).query(shapely.get_coordinates(mine[0]))[0]) > 5:
                        continue
                    ln = max(mine, key=lambda e: e.length)
                    if len(mine) > 1:
                        st['pieces'] += 1
                        c = shapely.get_coordinates(shapely.union_all(mine))
                        far = np.hypot(*(c[:, None] - c[None]).transpose(2, 0, 1))
                        u, v = np.unravel_index(far.argmax(), far.shape)
                        ends = c[u], c[v]
                        if ln.length < .8 * tot:
                            st['broken border'] += 1
                            continue
                    p, q = Point(ln.coords[0]), Point(ln.coords[-1])
                    key = (ks[x], ks[y], round(ln.centroid.x), round(ln.centroid.y), round(ln.length))
                    if key in seen:
                        continue
                    seen.add(key)
                    body = shapely.ops.substring(ln, 3.5, ln.length - 3.5) if ln.length > 14 else ln          # a little hook at the kerb is no zigzag
                    r = dict(cluster=gi, kinds=(ks[x], ks[y]), old=ln, y=float(np.median(pts[:, 1])), corners=corners(body), long=ln.length)
                    ch = LineString([p, q])
                    r['off'] = ln.hausdorff_distance(ch) if ch.length > .5 else 0
                    res.append(r)
                    if ln.is_ring or ch.length < 2 or p.distance(Q.boundary) > .4 or q.distance(Q.boundary) > .4:
                        r['why'] = 'not from kerb to kerb'
                        continue
                    slant = ch.length > 60 and (lambda u, v: np.sort(cKDTree(u.c).query(v.c)[0])[:20].max())(Kerb(Q, p, a, b, ch.length + 30), Kerb(Q, q, a, b, ch.length + 30)) < .4 * ch.length
                    if r['corners'] == 0 and not slant and not any(ln.distance(Point(e)) < 3 for e in force):
                        r['why'] = 'clean already'
                        continue
                    try:
                        one, two = plan_one(Q, a, b, p, q, ln), plan_one(Q, b, a, p, q, ln)
                        if slant:
                            one, two = across(Q, a, b, p, q, ch.length + 30), across(Q, b, a, p, q, ch.length + 30)
                            two = one if two[0] is None else two
                            one = two if one[0] is None or two[0].length < .7 * one[0].length else one
                    except ValueError as e:
                        r['why'] = 'kerb too short'
                        continue
                    opt = [(n, -t, f) for t, (f, n) in enumerate((one, two))]
                    opt = [v for v in opt if v[2].difference(Q.buffer(.15)).length < .4 and 2 < v[2].length < 1.25 * ch.length + 10 and v[2].distance(ln) < 25 and not (slant and v[2].length > .6 * ch.length)] or [(0, -2, ch)]
                    n, t, f = max(opt, key=lambda v: v[:2])
                    if slant and r['corners'] == 0 and f.length > .6 * ch.length:
                        r['why'] = 'clean already'
                        continue
                    if f.difference(Q.buffer(.15)).length > (.35 * f.length if t == -2 else .4):       # over the tip of an island is fine
                        r['why'] = 'line would leave the road'
                        continue
                    r.update(new=f, minor=ks[y] if t == 0 else ks[x], turns=n, simple=t == -2)
        mine = [r for r in res if r['cluster'] == gi and 'new' in r]
        for e, r in enumerate(mine):                             # two new lines that cross: the worse border first, the other one in the next round
            for q in mine[:e]:
                if 'new' in q and 'new' in r and r['new'].crosses(q['new']):
                    w = min(r, q, key=lambda v: v['corners'])
                    w.pop('new')
                    w['why'] = 'waits for its neighbour'
        if gi % 500 == 0:
            print(gi, len(groups), round(time.time() - t0), flush=True)
    pickle.dump(res, open(out, 'wb'))
    st.update(collections.Counter('new line, %d kerb curves%s' % (r['turns'], ', plain chord' if r['simple'] else '') if 'new' in r else r['why'] for r in res))
    print(len(res), 'borders', dict(st), '| corners over 25 degrees', sum(r['corners'] for r in res), 'in', sum(r['corners'] > 0 for r in res), 'borders', round(time.time() - t0), 's')


if __name__ == '__main__':
    main(*sys.argv[1:])

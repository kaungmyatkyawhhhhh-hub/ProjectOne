"""Moves the triangles between the old and the new border to the right surface (30 Dec 2026).  python seam_cut.py <work> <plan.pkl> <out work>
Triangles are only cut along the new line and change their kind: no height, no outer edge moves. Reads <work>/npz, writes the touched cells to <out>/npz."""
import collections, glob, json, os, pickle, sys, time
import numpy as np
import shapely
from seam_plan import KINDS, load, polys


BRIDGE = ('19x29', '20x28', '20x29', '20x30', '20x31', '21x29')                 # the Dala bridge belongs to another job


LEAVE = ((48146, 17622), (48164, 17708), (35390, 37842), (37633, 26549))          # looked worse after the rule; to be drawn by hand


def paint(work):
    out = []
    for f in glob.glob(os.path.join(work, 'paint29', '*.npz')):
        d = np.load(f)
        out += [d[k].reshape(-1, 3, 3) for k in ('L', 'LY', 'LZ') if k in d.files and len(d[k])]
    P = np.concatenate(out)
    return P, shapely.polygons(P[:, :, [0, 2]])


def halves(t, a, n):
    """one triangle cut along the line through a with normal n (seen from above): [(triangle, side)], heights on the triangle itself"""
    d = (t[:, [0, 2]] - a) @ n
    d[np.abs(d) < .06] = 0
    if (d >= 0).all() or (d <= 0).all():
        return [(t, np.sign(d.sum()))]
    out = []
    for s in (1, -1):
        p = []
        for i in range(3):
            j = (i + 1) % 3
            if d[i] * s >= 0:
                p.append(t[i])
            if d[i] * d[j] < 0:
                lo, hi = (i, j) if tuple(t[i]) < tuple(t[j]) else (j, i)             # same point from both sides of a shared edge
                p.append(t[lo] + (t[hi] - t[lo]) * (d[lo] / (d[lo] - d[hi])))
        for k in range(1, len(p) - 1):
            q = np.array([p[0], p[k], p[k + 1]])
            if np.linalg.norm(np.cross(q[1] - q[0], q[2] - q[0])) > 1e-3:
                out.append((q, s))
    return out


def main(work, plan, out):
    t0 = time.time()
    T, K, C = load(work)
    G = shapely.polygons(T[:, :, [0, 2]])
    tree = shapely.STRtree(G)
    LP, LG = paint(work)
    LT = shapely.STRtree(LG)
    st, area, done = collections.Counter(), 0.0, []
    now = {}                                                      # triangle -> its pieces now [(triangle, kind)]
    for r in pickle.load(open(plan, 'rb')):
        if 'new' not in r:
            continue
        new, old, (ka, kb) = r['new'], r['old'], r['kinds']
        a, b = np.array(new.coords[0]), np.array(new.coords[-1])
        u = (b - a) / np.hypot(*(b - a))
        n = np.array([-u[1], u[0]])
        if min(np.hypot(x - new.centroid.x, z - new.centroid.y) for x, z in LEAVE) < 90 and new.length > 45:
            st['left for a drawing by hand'] += 1
            continue
        win = shapely.union_all([new, old]).envelope.buffer(12)
        i = tree.query(win, predicate='intersects')
        m = T[i].mean(1)
        c3 = np.array(old.interpolate(.5, normalized=True).coords[0])
        d = np.hypot(*(m[:, [0, 2]] - c3).T)
        i = i[(np.abs(m[:, 1] - r['y']) < 1.5 + .12 * d) & np.isin(K[i], (ka, kb))]
        if np.isin(C[i], BRIDGE).any():
            st['bridge, left alone'] += 1
            continue
        P = [(j, q, k) for j in i for q, k in now.get(j, [(T[j], K[j])])]
        # which side of the line belongs to whom: the surface that has most ground there, close to the line
        pieces = []
        for j, q, k in P:
            h = halves(q, a, n)
            pieces.append((j, q, k, h))
        # polygons of either kind on either side
        g = {(k, s): [] for k in (ka, kb) for s in (1, -1)}
        for j, q, k, h in pieces:
            for w, s in h:
                if s:
                    g[k, int(s)].append(shapely.polygons(w[:, [0, 2]]))
        g = {e: shapely.union_all(shapely.buffer(v, .02, join_style='mitre')) if v else shapely.Polygon() for e, v in g.items()}
        minor = r['minor']
        major = ka if minor == kb else kb
        near = lambda k, s: g[k, s].intersection(new.buffer(30)).area
        s_minor = 1 if near(minor, 1) - near(major, 1) > near(minor, -1) - near(major, -1) else -1
        reach = shapely.union_all([old, new]).buffer(.1)
        hull = shapely.union_all([old, new]).convex_hull.buffer(.4)     # only what lies between the two lines
        shapely.prepare(hull)
        flip = []
        for k, s, to in ((minor, -s_minor, major), (major, s_minor, minor)):
            for p in polys(g[k, s].intersection(hull)):
                if p.intersects(reach) and p.area > .02:
                    flip.append((k, s, to, p))
        tot = sum(p.area for *_, p in flip)
        lim = max(40 * new.length, 1.3 * shapely.union_all([old, new]).convex_hull.area + 60)
        if tot > lim or any(p.area > lim for *_, p in flip):
            st['too much would change'] += 1
            r['why'] = 'too much would change (%d)' % tot
            continue
        lost = 0
        for k, s_, to, p in flip:
            if to > k:                                             # lines stay on the asphalt they were painted on
                w = LT.query(p, predicate='intersects')
                w = w[np.abs(LP[w][:, :, 1].mean(1) - r['y']) < 3]
                lost += shapely.area(shapely.intersection(LG[w], p)).sum()
        if lost > 1:
            st['would take ground with lines'] += 1
            continue
        for *_, p in flip:
            shapely.prepare(p)
        n_ = 0
        for j, q, k, h in pieces:
            mine = [(s, to, p) for kk, s, to, p in flip if kk == k]
            if not mine:
                continue
            res, hit = [], False
            for w, s in h:
                c = w.mean(0)[[0, 2]]
                to = next((to for ss, to, p in mine if ss == s and shapely.contains_xy(p, *c)), k)
                hit |= to != k
                res.append((w, to))
            if hit:
                L = now.setdefault(j, [(T[j], K[j])])
                x = next(e for e, (t, _) in enumerate(L) if np.array_equal(t, q))
                L[x:x + 1] = res if len({e[1] for e in res}) > 1 else [(q, res[0][1])]
                n_ += 1
        st['done' if n_ else 'nothing to move'] += 1
        area += tot
        done.append(dict(x=round(c3[0]), z=round(c3[1]), long=round(new.length), corners=r['corners'], area=round(tot), kinds=[KINDS[ka], KINDS[kb]]))
    os.makedirs(os.path.join(out, 'npz'), exist_ok=True)
    keep = np.ones(len(T), bool)
    keep[list(now)] = False
    N = collections.defaultdict(list)
    for j, L in now.items():
        for t, k in L:
            N[C[j], int(k)].append(t)
    cells = sorted({c for c, _ in N})
    for c in cells:
        m = C == c
        o = {}
        for k, name in enumerate(KINDS):
            v = [T[m & keep & (K == k)]] + ([np.array(N[c, k])] if N.get((c, k)) else [])
            v = np.concatenate(v)
            if len(v):
                o[name] = v
        np.savez(os.path.join(out, 'npz', c + '.npz'), **o)
        st['triangles more'] += sum(map(len, o.values())) - int(m.sum())
    json.dump(dict(cells=cells, seams=done), open(os.path.join(out, 'seams.json'), 'w'), indent=0)
    print(dict(st), 'area moved', round(area), 'cells', len(cells), round(time.time() - t0), 's')


if __name__ == '__main__':
    main(*sys.argv[1:])

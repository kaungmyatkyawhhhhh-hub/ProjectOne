"""Flyovers and bridges as clean closed shapes (26 Dec 2026, owner: "most of the overhead bridges are messed up too").

The baked bridges were 10,040 loose boxes: walls and slabs one box per 8 studs with a dark slit at every joint, no
underside between the slab and the wall (sky showed through: the far wall floated), pillar heads sticking out through the
walls, 33 heads with no pillar under them and 5 pillars standing in a road. Here:
  walls   one closed wall along the whole deck (top, both sides, bottom)
  slab    one girder under the deck, straight edges
  wings   the deck's own underside from wall to wall, WING under the road
  heads   only where a pillar stands, never wider than the deck
  guards  yellow and black bands round the foot of pillars beside a road (real: every Yangon flyover)
  rail    the metal rail on top of the walls

    python bridge_rebuild.py <work dir>    B.pkl (pieces.py) + T.npy  -> <work dir>/bridge.npz: B_<cell>, BR_<cell>, BG_<cell> (+ _c colours)
"""
import collections, os, pickle, sys, time
from multiprocessing import Pool
import numpy as np
import shapely

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from road_clean import dedupe, dp, layers, lift, polys
from road_rebuild import CELL, Sheet, grow

WING = 1.5
RAIL_H, RAIL_W, POST = 0.95, 0.22, 12.0
BAND, BANDS, GUARD = 0.9, 6, 0.07


def faces(p):
    n = np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])
    L = np.maximum(np.linalg.norm(n, axis=1), 1e-9)
    return p[n[:, 1] > 0.5 * L], p[n[:, 1] < -0.5 * L]


def sheet(T):
    T = T[shapely.area(shapely.polygons(T[:, :, [0, 2]])) > 1e-3]
    return Sheet(T, shapely.polygons(T[:, :, [0, 2]]), np.zeros(len(T))) if len(T) else None


def rings_of(poly, S, txz, ty):
    out = []
    for k, r in enumerate([poly.exterior] + list(poly.interiors)):
        c = dedupe(shapely.get_coordinates(shapely.segmentize(r, 12.0))[:-1, :2])
        if len(c) < 3 or (k and shapely.Polygon(c).area < 0.5):
            continue
        q = dp(np.stack([c[:, 0], S.height(c), c[:, 1]], 1), txz, ty)
        if len(q) >= 3:
            out.append(q)
    return out


def solid(poly, top, bot, txz, ty, lid=True, foot=True):
    """closed shape between the heights of two sheets (bot: a sheet or studs under the top)"""
    for f in (1, 0.5, 0.2, 0.05):
        R = rings_of(poly, top, txz * f, ty)
        if not R:
            return np.zeros((0, 3, 3))
        q = shapely.Polygon(R[0][:, [0, 2]], [r[:, [0, 2]] for r in R[1:]])
        if q.is_valid and q.area > 1e-3:
            break
    else:
        return None
    Y = {(round(p[0], 6), round(p[2], 6)): p[1] for r in R for p in r}
    low = [r[:, 1] - bot if isinstance(bot, float) else np.minimum(bot.height(r[:, [0, 2]]), r[:, 1] - 0.05) for r in R]
    YB = {(round(p[0], 6), round(p[2], 6)): b for r, l in zip(R, low) for p, b in zip(r, l)}
    t = shapely.get_coordinates(shapely.constrained_delaunay_triangles(q)).reshape(-1, 4, 2)[:, :3]
    out = []
    for Yk, up, use in ((Y, True, lid), (YB, False, foot)):
        if not use:
            continue
        a = np.array([[(x, Yk[(round(x, 6), round(z, 6))], z) for x, z in w] for w in t])
        n = np.cross(a[:, 1] - a[:, 0], a[:, 2] - a[:, 0])[:, 1]
        f = (n > 0) != up
        a[f] = a[f][:, [0, 2, 1]]
        out.append(a)
    if lid or foot:
        for r, l in zip(R, low):
            a, b = r, np.roll(r, -1, 0)
            a2, b2 = a.copy(), b.copy()
            a2[:, 1], b2[:, 1] = l, np.roll(l, -1)
            w = np.concatenate([np.stack([a, b, b2], 1), np.stack([a, b2, a2], 1)])
            n = np.cross(w[:, 1] - w[:, 0], w[:, 2] - w[:, 0])
            m = w.mean(1) + n / np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None] * 0.02
            f = shapely.contains_xy(q, m[:, 0], m[:, 2])
            w[f] = w[f][:, [0, 2, 1]]
            out.append(w)
    return np.concatenate(out)


def groups(P, gap, level):
    """touching pieces at one level -> lists of piece numbers"""
    if not P:
        return []
    import road_clean
    road_clean.LEVEL = level
    H = np.array([p[2] for p in P], object)
    T = np.array([[[0, p[1][:, :, 1].max(), 0], [0, np.median(p[1][:, :, 1].max(1)), 0], [0, p[1][:, :, 1].max(), 0]] for p in P])
    lo = np.array([faces(p[1])[0][:, :, 1].min() if len(faces(p[1])[0]) else p[1][:, :, 1].min() for p in P])
    T[:, 0, 1] = lo
    lab = layers(T, H, gap)
    o = np.argsort(lab, kind='stable')
    return np.split(o, np.flatnonzero(np.diff(lab[o])) + 1)


def by_cell(g):
    if g.is_empty:
        return
    b = g.bounds
    for i in range(int(b[0] // CELL), int(b[2] // CELL) + 1):
        for k in range(int(b[1] // CELL), int(b[3] // CELL) + 1):
            c = g.intersection(shapely.box(i * CELL, k * CELL, (i + 1) * CELL, (k + 1) * CELL))
            for p in polys(c):
                if p.area > 0.02:
                    yield f'{i}x{k}', p


def rail(ring, S):
    """a square metal bar along a wall's middle line with posts"""
    out = []
    P = ring
    d = np.diff(P, axis=0)
    L = np.hypot(d[:, 0], d[:, 2])
    keep = L > 0.05
    if not keep.any():
        return out
    P = np.concatenate([P[:-1][keep], P[-1:]])
    d = np.diff(P, axis=0)
    u = d / np.maximum(np.hypot(d[:, 0], d[:, 2]), 1e-9)[:, None]
    t = np.concatenate([u[:1], u[:-1] + u[1:], u[-1:]])
    t /= np.maximum(np.hypot(t[:, 0], t[:, 2]), 1e-9)[:, None]
    s = np.stack([-t[:, 2], np.zeros(len(t)), t[:, 0]], 1) * RAIL_W / 2
    y0, y1 = np.array([0, RAIL_H - RAIL_W, 0]), np.array([0, RAIL_H, 0])
    A, B, C, D = P - s + y1, P + s + y1, P + s + y0, P - s + y0
    for a, b in ((A, B), (B, C), (C, D), (D, A)):
        out.append(np.concatenate([np.stack([a[:-1], b[:-1], b[1:]], 1), np.stack([a[:-1], b[1:], a[1:]], 1)]))
    T = np.concatenate(out)
    mid = np.tile(np.concatenate([(P[:-1] + P[1:]) / 2 + (0, RAIL_H - RAIL_W / 2, 0)] * 2), (4, 1))
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    f = (n * (T.mean(1) - mid)).sum(1) < 0
    T[f] = T[f][:, [0, 2, 1]]
    res = [T]
    line = shapely.LineString(P[:, [0, 2]])
    k = max(1, int(round(line.length / POST)))
    for q in (np.arange(k) + 0.5) * line.length / k:
        c = np.array(line.interpolate(q).coords[0])
        c1 = np.array(line.interpolate(min(q + 0.3, line.length)).coords[0])
        e = c1 - c
        e = e / max(np.hypot(*e), 1e-9) * 0.13
        y = float(S.height(c[None])[0])
        v = [c + e + [-e[1], e[0]], c - e + [-e[1], e[0]], c - e - [-e[1], e[0]], c + e - [-e[1], e[0]]]
        res.append(box_sides(v, y - 0.05, y + RAIL_H - RAIL_W))
    return res


def box_sides(v, y0, y1):
    c = np.mean(v, 0)
    out = []
    for a, b in zip(v, v[1:] + v[:1]):
        t = np.array([[(a[0], y0, a[1]), (b[0], y0, b[1]), (b[0], y1, b[1])], [(a[0], y0, a[1]), (b[0], y1, b[1]), (a[0], y1, a[1])]])
        n = np.cross(t[0][1] - t[0][0], t[0][2] - t[0][0])
        if n[0] * ((a[0] + b[0]) / 2 - c[0]) + n[2] * ((a[1] + b[1]) / 2 - c[1]) < 0:
            t = t[:, [0, 2, 1]]
        out.append(t)
    return np.concatenate(out)


def middle(poly, S):
    """a long wall's middle line: halfway between its two long sides"""
    r = shapely.get_coordinates(poly.exterior)[:-1]
    k = shapely.minimum_rotated_rectangle(poly)
    if poly.area < 8:
        return []
    L = poly.exterior.length / 2
    w = poly.area / max(L - 1, 1)
    if not 0.7 < w < 1.6:
        return []
    # the two ends: the sharpest pair of corners about one wall width apart
    n = len(r)
    d = np.hypot(*(np.roll(r, -1, 0) - r).T)
    cum = np.concatenate([[0], np.cumsum(d)])
    short = [i for i in range(n) if 0.6 * w < d[i] < 1.7 * w]
    best = None
    for i in short:
        for j in short:
            if j <= i:
                continue
            a = cum[j] - cum[i + 1]
            b = cum[-1] - a - d[i] - d[j]
            v = abs(a - b)
            if best is None or v < best[0]:
                best = (v, i, j)
    if best is None or best[0] > 0.25 * L:
        return []
    _, i, j = best
    side = shapely.LineString(r[i + 1:j + 1]) if j - i >= 2 else None
    other = shapely.LineString(np.concatenate([r[j + 1:], r[:i + 1]])[::-1]) if n - (j - i) >= 2 else None
    if side is None or other is None:
        return []
    m = max(2, int(side.length / 8) + 1)
    q = np.linspace(0.02, 0.98, m)
    a = shapely.get_coordinates(shapely.line_interpolate_point(side, q, normalized=True))
    b = shapely.get_coordinates(shapely.line_interpolate_point(other, shapely.line_locate_point(other, shapely.points(a))))
    c = (a + b) / 2
    P = np.stack([c[:, 0], S.height(c), c[:, 1]], 1)
    from road_rebuild import dpn
    return [P[dpn(P / [0.05, 0.03, 0.05])]]


def main(work):
    t0 = time.time()
    R = pickle.load(open(os.path.join(work, 'B.pkl'), 'rb'))
    T, tb = np.load(os.path.join(work, 'T.npy'), mmap_mode='r'), np.load(os.path.join(work, 'tb.npy'))
    out, st = collections.defaultdict(list), collections.Counter()
    kind = collections.defaultdict(list)
    for r in R:
        t = r[0]
        if t == 'other':
            t = 'wall' if r[5] > 4.5 else 'slab'
        kind[t].append(r)

    def put(k, cell, t):
        if t is not None and len(t):
            out[k + '_' + cell].append(t)

    def road_at(b, y0, y1):
        i = np.flatnonzero((tb[:, 0] <= b[2]) & (tb[:, 2] >= b[0]) & (tb[:, 1] <= b[3]) & (tb[:, 3] >= b[1]))
        t = np.asarray(T[i])
        m = t[:, :, 1].mean(1)
        return t[(m > y0) & (m < y1)]
    # slabs, and the wings over them
    slabs = kind['slab']
    decks = []                    # (deck area, road sheet, slab top)
    for g in groups(slabs, 0.6, 1.0):
        p = np.concatenate([slabs[i][1] for i in g])
        up, dn = faces(p)
        S, D = sheet(up), sheet(dn)
        if S is None or D is None:
            continue
        poly = shapely.union_all([slabs[i][2] for i in g])
        poly = grow(grow(grow(poly, 1.2), -2.4), 1.2)
        for cell, q in by_cell(shapely.make_valid(poly)):
            t = solid(q, S, D, 0.35, 0.05, lid=False)
            put('B', cell, t)
        b = None if poly.is_empty else poly.bounds
        if not b:
            continue
        rt = road_at((b[0] - 8, b[1] - 8, b[2] + 8, b[3] + 8), S.T[:, :, 1].min() + 0.3, S.T[:, :, 1].max() + 6)
        if not len(rt):
            continue
        c = rt.mean(1)
        dy = c[:, 1] - S.height(c[:, [0, 2]])
        near = shapely.distance(shapely.points(c[:, [0, 2]]), poly) < 9.0
        rt = rt[(dy > 0.8) & (dy < 4.0) & near]
        if not len(rt):
            continue
        A = shapely.make_valid(shapely.union_all(shapely.polygons(rt[:, :, [0, 2]]).tolist()).intersection(poly.buffer(9.0)))
        A = grow(grow(A, 0.5), -0.5)
        RS = sheet(rt)
        decks.append((grow(A, 0.35), RS))
        low = RS.T.copy()
        low[:, :, 1] -= WING
        LS = sheet(low)
        for cell, q in by_cell(grow(A, 0.35)):
            t = solid(q, LS, 0.02, 0.12, 0.03, lid=False)
            if t is not None:
                n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
                put('B', cell, t[n[:, 1] < -0.5 * np.linalg.norm(n, axis=1)])
                st['wings'] += 1
    # walls
    walls = kind['wall']
    for g in groups(walls, 0.5, 0.8):
        p = np.concatenate([walls[i][1] for i in g])
        up, dn = faces(p)
        S, D = sheet(up), sheet(dn)
        if S is None or D is None:
            put('B', '%dx%d' % tuple((p[0, 0, [0, 2]] // CELL).astype(int)), p)
            st['odd walls kept'] += 1
            continue
        poly = shapely.union_all([walls[i][2] if walls[i][3] < 1.8 else shapely.union_all(shapely.polygons(faces(walls[i][1])[0][:, :, [0, 2]])) for i in g])
        poly = shapely.make_valid(grow(grow(poly, 0.3), -0.3))
        tall = np.median(up[:, :, 1]) - np.median(dn[:, :, 1]) > 3.5
        for cell, q in by_cell(poly):
            q = shapely.Polygon(q.exterior, [r for r in q.interiors if shapely.Polygon(r).area > 1.0])
            t = solid(q, S, D, 0.06, 0.04)
            if t is None:
                st['wall failed'] += 1
                t = p
            put('B', cell, t)
            if tall and decks:
                for m in middle(q, S):
                    L = np.hypot(*np.diff(m[:, [0, 2]], axis=0).T).sum()
                    if L > 24:
                        for x in rail(m, S):
                            put('BR', cell, x)
                        st['rail studs'] += int(L)
                    else:
                        st['wall studs without a rail'] += int(L)
    # pillars, heads, guards
    dt = shapely.STRtree([a for a, _ in decks])
    caps = kind['cap']
    ct = shapely.STRtree([c[2] for c in caps])
    used = set()
    for r in kind['pier']:
        h, p = r[2], r[1]
        y0, y1 = p[:, :, 1].min(), p[:, :, 1].max()
        b = h.bounds
        ground = road_at((b[0] - 6, b[1] - 6, b[2] + 6, b[3] + 6), y0 - 1, y1 - 5)
        G = shapely.union_all(shapely.polygons(ground[:, :, [0, 2]])) if len(ground) else None
        if G is not None and G.intersection(h).area > 0.1 * h.area:
            st['pillars in a road, out'] += 1
            continue
        cell = '%dx%d' % (h.centroid.x // CELL, h.centroid.y // CELL)
        q = shapely.get_coordinates(shapely.minimum_rotated_rectangle(h))[:4]
        put('B', cell, box_sides([v for v in q], y0, y1))
        for j in ct.query(h, predicate='intersects'):
            if abs(caps[j][1][:, :, 1].min() - y1) < 2.0:
                used.add(int(j))
        if G is not None and G.distance(h) < 5.0:
            base = float(np.median(ground[:, :, 1]))
            c = q.mean(0)
            v = [c + (x - c) * (1 + 2 * GUARD / max(np.hypot(*(x - c)), 1)) for x in q]
            for k in range(BANDS):
                t = box_sides(v, base + 0.2 + k * BAND, base + 0.2 + (k + 1) * BAND)
                out['BG_' + cell].append(t)
                out['BG_' + cell + '_c'].append(np.broadcast_to(np.array((236, 186, 32) if k % 2 == 0 else (28, 28, 30), float), (len(t), 3, 3)))
            st['guards'] += 1
    for j, r in enumerate(caps):
        if j not in used:
            st['heads without a pillar, out'] += 1
            continue
        y0, y1 = r[1][:, :, 1].min(), r[1][:, :, 1].max()
        h = r[2]
        i = [k for k in dt.query(h, predicate='intersects') if 0.5 < float(decks[k][1].height(np.array([h.centroid.coords[0]]))[0]) - y1 < 7]
        if i:
            g = h.intersection(grow(shapely.union_all([decks[k][0] for k in i]), -2.2))
            g = max(polys(g), key=lambda x: x.area) if polys(g) else h
            if g.area > 0.4 * h.area:
                if g.area < 0.97 * h.area:
                    st['heads made narrower'] += 1
                h = g
        q = shapely.get_coordinates(h.convex_hull.simplify(0.1))[:-1]
        cell = '%dx%d' % (h.centroid.x // CELL, h.centroid.y // CELL)
        t = box_sides([v for v in q], y0, y1)
        f = np.array([[(q[0][0], y0, q[0][1]), (q[k][0], y0, q[k][1]), (q[k + 1][0], y0, q[k + 1][1])] for k in range(1, len(q) - 1)])
        n = np.cross(f[:, 1] - f[:, 0], f[:, 2] - f[:, 0])[:, 1]
        f[n > 0] = f[n > 0][:, [0, 2, 1]]
        put('B', cell, np.concatenate([t, f]))
        st['heads'] += 1
    for t in ('flat',):
        st['flat pieces dropped'] += len(kind[t])
    res = {k: np.concatenate(v) for k, v in out.items()}
    np.savez(os.path.join(work, 'bridge.npz'), **res)
    pickle.dump([(a, rs.T) for a, rs in decks], open(os.path.join(work, 'decks.pkl'), 'wb'))
    n = collections.Counter()
    for k, v in res.items():
        if not k.endswith('_c'):
            n[k.split('_')[0]] += len(v)
    print(dict(st), 'triangles', dict(n), 'before', sum(len(r[1]) for r in R), round(time.time() - t0, 1), 's')


if __name__ == '__main__':
    main(sys.argv[1])

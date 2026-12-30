"""Feet of the flyovers (31 Dec 2026): python feet.py <work> <nr,nr..>     numbers = feet.json (r29), what is special per foot = feet_spec.py
Order: 1 patches (kerb scraps out of the road, side roads that stopped square run into the main road), 2 parapet ends, 3 pavement runs out, 4 lines."""
import json, os, sys
from kit import *
from feet_tip import tip_end
import feet_spec
HERE_ = os.path.dirname(os.path.abspath(__file__))
FEET = json.load(open(os.path.join(HERE_, 'feet.json')))


def cells_of(D):
    b = D.bounds
    return ['%dx%d' % (i, k) for i in range(int(b[0] // 1536), int(b[2] // 1536) + 1) for k in range(int(b[1] // 1536), int(b[3] // 1536) + 1)]


def U(v):
    v = [p for g in v for p in polys(shapely.make_valid(g))]                      # faces only: a stray line in it breaks the next step
    return shapely.union_all(v) if v else Polygon()


def seam(P, D):
    """corner points of the road that stays, on the region's edge: (x, z), height (the middle where two levels meet)"""
    T = [T for (d, c, k), T in P.keep.items() if d == 'npz' and len(T)]
    v = np.concatenate(T)
    n = np.cross(v[:, 1] - v[:, 0], v[:, 2] - v[:, 0])
    v = v[np.abs(n[:, 1]) > .3 * np.linalg.norm(n, axis=1)].reshape(-1, 3)
    b = D.bounds
    v = v[(v[:, 0] > b[0] - 1) & (v[:, 0] < b[2] + 1) & (v[:, 2] > b[1] - 1) & (v[:, 2] < b[3] + 1)]
    v = v[shapely.distance(D.exterior, shapely.points(v[:, [0, 2]])) < .012]
    u, i = np.unique(np.round(v[:, [0, 2]], 2), axis=0, return_inverse=True)
    i = i.ravel()
    hi, lo = np.full(len(u), -1e9), np.full(len(u), 1e9)
    np.maximum.at(hi, i, v[:, 1])
    np.minimum.at(lo, i, v[:, 1])
    if len(u):
        print('      seam points', len(u), 'two levels', [(*u[k].round().tolist(), round(hi[k] - lo[k], 2)) for k in np.flatnonzero(hi - lo > .25)][:6])
    return u, hi                                                   # the upper one: the lower road ends hidden under it


def insert(g, pts):
    """the same polygons with these points as corners where they lie on an edge"""
    out = []
    for p in polys(g):
        rings = []
        for r in (p.exterior, *p.interiors):
            c = np.array(r.coords)
            near = pts[shapely.distance(r, shapely.points(pts)) < .03] if len(pts) else pts
            L = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(c, axis=0).T))])
            q = [(L[k], tuple(c[k])) for k in range(len(c) - 1)]
            for a in near:
                t = r.project(Point(a))
                m = np.abs(L - t)
                if m.min() < .03:
                    k = int(m.argmin()) % (len(c) - 1)
                    q[k] = (q[k][0], tuple(a))
                else:
                    q.append((t, tuple(a)))
            q.sort(key=lambda w: w[0])
            rings.append([w[1] for w in q])
        w = Polygon(rings[0], rings[1:])
        out.append(w if w.is_valid else p)
    return shapely.GeometryCollection(out)


def patch(work, D=None, clear=(), add=(), pave=(), bare=(), r=0.0, loose=(), fresh=False):
    """inside D: kerbs, pavements and low walls inside 'clear' become road, 'add' is new road, 'pave' new pavement, 'bare' = nothing any more"""
    only = D is None
    D = U(clear) if D is None else D                             # only scraps: everything raised in there goes
    P = Place(cells_of(D), D, work=work, tidy=True)
    P.lean = True
    W = {k: P.wide.get(k, Polygon()).intersection(D) for k in ('R', 'RC', 'RA', 'RU', 'K', 'P', 'MC', 'MG')}
    clear, add, pave, bare = U(clear), U(add), U(pave), U(bare)
    if fresh:                                                    # nothing of the old shapes in there is used again
        pave = pave.intersection(D).difference(bare)
        add = D.difference(U([pave, bare]))
        clear = add
    hard = U([W['K'], W['P'], W['MC']]).buffer(.1).buffer(-.1)
    other = U([W['RC'], W['RA'], W['RU']])
    Q = U([U([W['R'], hard.intersection(clear)]).difference(other), clear, add]).difference(bare).buffer(.35, join_style='mitre').buffer(-.35, join_style='mitre')
    Q = Q.difference(pave.difference(add))
    Q = Q.difference(U([hard.difference(clear)]).difference(add)).difference(other.difference(U([clear, add])))
    if r:
        core = Q.buffer(r).buffer(-r).buffer(-r).buffer(r)
        Q = U([core, Q.intersection(D.exterior.buffer(r + 1))]).difference(bare)
    Q = U([U([p for p in polys(Q.simplify(.05)) if p.area > 2]).intersection(D)])
    left = hard.difference(U([clear, add, bare, Q]))
    pv = U([left, pave.difference(U([Q, other])) if pave.area else pave]).intersection(D).buffer(.15).buffer(-.15)
    pv = U([p for p in polys(pv.difference(Q.buffer(.02))) if p.area > 1.5])
    rest = D.difference(U([Q, pv, other.difference(U([clear, add])), bare]))                    # hairs that rounding left open along the edge belong to the road
    hair = [g for g in polys(rest) if g.buffer(-.3).is_empty and g.distance(Q) < .05 and U([W['R'], W['K'], W['P'], add]).buffer(.05).covers(g)]
    if hair:
        Q = U([Q.union(U(hair), grid_size=.001)])
    newQ = Q.boundary.intersection(U([clear, add, pave, bare]).buffer(1.5))
    road = U([Q, other.difference(U([clear, add]))])
    kerb = U([Polygon() if fresh else W['K'].difference(U([clear, add, bare, Q])).intersection(pv), road.buffer(KERB, join_style='mitre').intersection(pv).intersection(newQ.buffer(KERB + .3))])
    kerb = U([p for p in polys(kerb.buffer(.05).buffer(-.05)) if p.area > .4]).intersection(pv)
    flags = pv.difference(kerb.buffer(-.02))
    pts, y = seam(P, D)
    if loose:                                                 # along here the road beside it lies lower: a wall stands there, no slope
        m = shapely.distance(U([l.buffer(.01) for l in loose]), shapely.points(pts)) > .4
        pts, y = pts[m], y[m]
    if len(pts) > 5:
        from scipy.interpolate import RBFInterpolator
        old = P.field
        if only:
            P.H = RBFInterpolator(pts, y, kernel='linear', neighbors=min(80, len(pts)))
        else:
            f_ = RBFInterpolator(pts, y - old(pts), kernel='linear', neighbors=min(80, len(pts)))
            far = lambda q: np.clip(1 - shapely.distance(shapely.MultiPoint(pts), shapely.points(q)) / 24, 0, 1)
            P.H = lambda q: old(np.asarray(q, float).reshape(-1, 2)) + f_(np.asarray(q, float).reshape(-1, 2)) * far(np.asarray(q, float).reshape(-1, 2))
        Q = insert(Q, pts)
    P.lean = False
    grid = 1e6 if only and D.area < 900 else 20
    P.top('R', Q, grid=grid)
    P.lean = True
    for k in ('RC', 'RA', 'RU'):
        P.top(k, W[k].difference(U([clear, add, bare])))
    P.top('K', kerb, UPK, grid=40)
    P.top('P', U([p for p in polys(flags) if p.area > .3]), UPP, grid=40)
    P.wall('K', pv, UPP + .02, -.35, skip=U([D.exterior.buffer(.03), flags.difference(kerb.buffer(.1))]))
    P.wall('P', pv, UPP, -4.0, skip=U([D.exterior.buffer(.03), road.buffer(.4)]))
    P.wall('R', Q, 0, -1.2, skip=U([D.exterior.buffer(.03), pv.buffer(.4), other.buffer(.5)]))
    for d_, ks in DIRS.items():                                  # medians with grass and the lines stay as they were (they only lie in the region)
        for k in ks:
            if k in ('MG', 'L', 'LY', 'LZ') and k in P.old and len(P.old[k]):
                T = P.old[k]
                if k == 'MG':
                    m = T.mean(1)[:, [0, 2]]
                    T = T[~shapely.contains_xy(U([clear, add]), m[:, 0], m[:, 1])]
                P.add(k, T)
    P.save(work)
    print('   patch', [round(v) for v in D.centroid.coords[0]], 'road', round(W['R'].area), '->', round(Q.area), 'pavement', round(W['P'].area), '->', round(pv.area))
    return Q


def path(q):
    """a smooth line through the points"""
    q = np.array(q, float)
    if len(q) < 3:
        return q
    from scipy.interpolate import PchipInterpolator
    t = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(q, axis=0).T))])
    return PchipInterpolator(t, q)(np.linspace(0, t[-1], max(4, int(t[-1] / 5))))


def white(work, D, todo):
    """('D' double, 'S' single, '-' dashes, points): the old white lines along it go out; an end that meets an old line is moved sideways onto it"""
    P = Place(cells_of(D), D, work=work)
    T = []
    for c in P.cells:
        f = src(work, 'paint_src', c)
        z = np.load(f) if os.path.exists(f) else {}
        T += [z['L']] if 'L' in z else []
    old = U([g for g in polys(flat(np.concatenate(T))) if g.intersects(D)])
    wipe, new = [], []
    for how, q in todo:
        q = np.array(q, float)
        for e, w in ((0, 1), (-1, -2)):
            d = (q[e] - q[w]) / np.hypot(*(q[e] - q[w]))
            m = np.array([-d[1], d[0]])
            if how != '-':
                near = old.intersection(Polygon([q[e] + d * .3 - m * 2.6, q[e] + d * .3 + m * 2.6, q[e] + d * 3 + m * 2.6, q[e] + d * 3 - m * 2.6]))
                if near.area > .3:
                    q[e] += m * ((np.array(near.centroid.coords[0]) - q[e]) @ m)
        l = LineString(path(q))
        wipe.append(l.buffer(2.6 if how == 'D' else 1.2, cap_style='flat'))
        k = [l] if how == 'S' else [l.parallel_offset(.65, 'left'), l.parallel_offset(.65, 'right')] if how == 'D' else dashes(l, 9, 11)
        new += [stripe(v, .45) for v in k]
    lines(work, D, [(g, ('L',), None) for g in wipe], [('L', g) for g in new])


def lines(work, D, wipe=(), add=()):
    """wipe: (polygon, kinds, None or (direction, degrees): only pieces that turn away more); add: (kind, polygon)"""
    P = Place(cells_of(D), D, work=work)
    keep = {}
    for k in ('L', 'LY', 'LZ'):
        for c in P.cells:
            f = src(work, 'paint_src', c)
            z = np.load(f) if os.path.exists(f) else {}
            if k in z:
                T = z[k]
                for w, kinds, turn in wipe:
                    if k not in kinds:
                        continue
                    if turn == 'whole':                                 # zebra bars that only touch the place go completely
                        w = U([g for g in polys(flat(T[np.hypot(*(T.mean(1)[:, [0, 2]] - np.array(w.centroid.coords[0])).T) < 60])) if g.intersects(w)]).buffer(.1)
                        m = T.mean(1)[:, [0, 2]]
                        T = T[~shapely.contains_xy(w, m[:, 0], m[:, 1])]
                        continue
                    o, i = P.split(T, w)
                    if turn and len(i):
                        e = np.roll(i, -1, 1)[:, :, [0, 2]] - i[:, :, [0, 2]]           # the long side of each triangle
                        e = e[np.arange(len(e)), np.hypot(e[:, :, 0], e[:, :, 1]).argmax(1)]
                        v = np.array(turn[0], float) / np.hypot(*turn[0])
                        i = i[np.abs(e @ v) >= np.cos(np.radians(turn[1])) * np.hypot(*e.T)]
                        o = np.concatenate([o, i])
                    T = o
                P.keep['paint_src', c, k] = T
    for d, c, k in list(P.keep):
        if d != 'paint_src':
            P.keep[d, c, k] = np.load(os.path.join(work, d, c + '.npz'))[k]
    for k, g in add:
        P.paint(k, g)
    P.save(work)


def run_out(work, tip, inward, wall):
    """the pavement (about 8 wide) beside the end of a parapet runs out along its outside"""
    tip, d = np.array(tip), np.array(inward) / np.hypot(*inward)
    ring = shapely.geometry.polygon.orient(wall)
    n = np.array([-d[1], d[0]])
    P = Place(cells_of(Point(tip).buffer(48)), Point(tip).buffer(46), work=work)
    road = U([P.wide.get(k, Polygon()) for k in ('R', 'RC', 'RA', 'RU')])
    pv = U([P.wide.get(k, Polygon()) for k in ('K', 'P')]).buffer(.1).buffer(-.1)
    med = P.wide.get('MG', Polygon())
    side = [road.intersection(Point(tip + d * 14 + n * s * 5).buffer(3)).area for s in (1, -1)]
    if min(side) > 6 or max(side) < 6:
        return 'between two roads' if min(side) > 6 else 'no road beside it'
    n = n if side[0] < side[1] else -n                               # away from the road
    o = tip - d * 1.0
    ray = pv.intersection(LineString([o + n * -1.5, o + n * 14]))
    full = max([(np.array(c) - tip) @ n for c in shapely.get_coordinates(ray)], default=0)
    if full < 2.5:
        return 'no pavement at the end'
    # outer face of the wall every 4 studs
    s = np.linspace(0, 34, 9)
    face = []
    for v in s:
        c = shapely.get_coordinates(ring.intersection(LineString([tip + d * v - n * 9, tip + d * v + n * 9])))
        face.append((c - tip - d * v) @ n if len(c) else [np.nan])
    f = np.array([np.max(v) for v in face])
    if np.isnan(f).sum() > 3:
        return 'wall not found'
    f = np.interp(s, s[~np.isnan(f)], f[~np.isnan(f)])
    f[0] = f[1]
    w = (min(full, 9.5) - f[0]) * .5 * (1 + np.cos(np.pi * s / 34)) + .25
    A = tip + d * s[:, None] + n * (f - .25)[:, None]
    B = tip + d * s[:, None] + n * (f + w)[:, None]
    g = Polygon(np.vstack([A, B[::-1]])).buffer(0)
    g = g.difference(U([road.buffer(.3), med, pv.buffer(-.05)]))
    # the slit between the wall's end and the old pavement
    slit = Polygon([tip - d * 1.6 + n * (f[0] - 2.2), tip + d * .1 + n * (f[0] - 2.2), tip + d * .1 + n * full, tip - d * 1.6 + n * full]).difference(U([road, pv]))
    g = U([g, slit]).buffer(.06).buffer(-.06).difference(road)
    G = [p for p in polys(g.simplify(.2)) if p.area > 3]
    if not G:
        return 'no room'
    G = U(G)
    D = max(polys(G.buffer(.3, join_style='mitre')), key=lambda p: p.area)
    P.top('P', G, UPP, grid=40)
    P.wall('P', G, UPP, -4.0, skip=U([pv.buffer(.12), wall.buffer(-.3).buffer(.4)]))
    for c in P.cells:
        for dd, ks in DIRS.items():
            f_ = src(work, dd, c)
            z = np.load(f_) if os.path.exists(f_) else {}
            for k in z:
                P.keep[dd, c, k] = z[k]
    P.save(work)
    return 'pavement runs out, width %.1f' % full


def hatch(work, tip, u, long=36.0, w=5.0):
    """yellow chevrons in front of a nose between two roads (as on the satellite photo of foot 3): widest at the nose, a point at the far end"""
    tip, u = np.array(tip, float), np.array(u, float) / np.hypot(*u)
    n = np.array([-u[1], u[0]])
    P = Place(cells_of(Point(tip).buffer(48)), Point(tip).buffer(46), work=work)
    road = P.wide.get('R', Polygon())
    z = [T for (d, c, k), T in P.keep.items() if k == 'LZ'] + [P.old.get('LZ', np.zeros((0, 3, 3)))]
    no = U([P.wide.get(k, Polygon()) for k in ('K', 'P', 'MG', 'MC', 'RC', 'RA')] + [flat(T) for T in z if len(T)])
    while long >= 16:
        g = Polygon([tip + u * 1.5 - n * w / 2, tip + u * 1.5 + n * w / 2, tip + u * long])
        if road.intersection(g).area > .985 * g.area and g.distance(no) > .6:
            break
        long -= 4
    else:
        return 'no room for chevrons'
    new = [LineString([tip + u * 1.5 + n * w / 2 * k, tip + u * long]).buffer(.2, cap_style='flat') for k in (1, -1)]
    inner = g.buffer(-.45)
    for s in np.arange(5, long, 5.0):                                   # the arms point away from the nose
        a = tip + u * s
        new.append(LineString([a + n * 4 - u * 4, a, a - n * 4 - u * 4]).buffer(.35, cap_style='flat', join_style='mitre').intersection(inner))
    z = g.buffer(.8)
    side = Polygon([tip - n * 4, tip + n * 4, tip + u * long + n * 4, tip + u * long - n * 4])
    lines(work, Point(tip).buffer(60), [(z, ('L',), None), (side, ('LY',), None)], [('LY', p) for g_ in new for p in polys(g_) if p.area > .3])
    return 'chevrons %d' % long


def link(work, br, a, b, w=1.0):
    """closes a gap in a parapet"""
    a, b = np.array(a, float), np.array(b, float)
    g = LineString([a, b]).buffer(w, cap_style='flat')
    P = Place(cells_of(g), Point(a).buffer(20), work=work)
    P.keep = {}
    P.top('B', g, 2.6)
    P.wall('B', g, 2.6, -3.5)
    T = np.concatenate(P.new['B'])
    k = 'B_%dx%d' % tuple(np.floor((a + b) / 2 / 1536).astype(int))
    br[k] = np.concatenate([br.get(k, np.zeros((0, 3, 3))), T])


def main(work, nrs):
    f = os.path.join(work, 'bridge.npz')
    br = dict(np.load(f))
    box = []
    for n in nrs:
        np.savez(f, **br)
        F, S = FEET[n], feet_spec.SPEC.get(n, {})
        print(n, F['x'], F['z'], flush=True)
        for p in S.get('patch', ()):
            patch(work, **p)
        noses = []
        for i, t in enumerate(F['tips']):
            if i in S.get('skip', ()):
                continue
            o = tip_end(work, br, t[:2], t[2:4], np.mean([q[:2] for q in F['tips']], axis=0) + np.array(F['out']) * -20, S.get('most', {}).get(i, 76.0), S.get('to', {}).get(i))
            if o:
                box += o['box']
                if i not in S.get('no_run', ()):
                    how = run_out(work, o['tip'], -o['u'], o['wall'])
                    print('   ', how)
                    if how == 'between two roads' and i not in S.get('plain', ()):
                        noses.append((o['tip'], o['u']))
        v = np.array(F['out'])
        c = np.array([F['x'], F['z']])
        for a, b in S.get('link', ()):
            link(work, br, a, b)
        if S.get('wipe') or S.get('line'):
            lines(work, Point(c).buffer(130), S.get('wipe', ()), S.get('line', ()))
        if S.get('white'):
            white(work, Point(c).buffer(S.get('far', 130)), S['white'])
        for q in noses:
            print('   ', hatch(work, *q))
    np.savez(f, **br)
    json.dump(box, open(os.path.join(work, 'wall_boxes.json'), 'w'))


if __name__ == '__main__':
    main(sys.argv[1], [int(v) for v in sys.argv[2].split(',')])

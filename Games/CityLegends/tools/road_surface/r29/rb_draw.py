"""Draws the roundabout planned by roundabout.py:  python rb_draw.py <work>   (also <work>/bg.npz: beds with their own colour)"""
import sys
from roundabout import *


def draw(S, work):
    B = build(S, work)
    P, D, A, rc, isl, islands, W0, C = (B[k] for k in ('P', 'D', 'A', 'rc', 'isl', 'islands', 'W0', 'C'))
    solid = shapely.union_all([p for _, p in islands])
    P.top('R', A.difference(shapely.union_all([solid.difference(shapely.union_all(S.get('strip', [])).buffer(0.2)).buffer(-0.6), isl.buffer(-2)])).intersection(D))
    P.top('RC', rc.intersection(D), grid=40)
    # kerb all round, closed; pavement behind it, also over every piece of asphalt no lane needs any more
    Q = shapely.union_all([A, rc]).buffer(0.06).buffer(-0.06)
    Q = shapely.union_all([Polygon(p.exterior, [h for h in p.interiors if Polygon(h).area > 30]) for p in polys(Q)])
    kerb = Q.buffer(KERB, quad_segs=3).difference(Q).simplify(0.04).intersection(D)
    kerb = shapely.union_all([g for g in polys(kerb) if g.area > 1])
    P.top('K', kerb, UPK, grid=40)
    P.wall('K', kerb, UPK, -0.35, skip=D.exterior)
    pave = shapely.union_all([A.buffer(8.4), W0['P'], W0['K'], W0['R'].difference(A)]).buffer(18, quad_segs=6).buffer(-36, quad_segs=6).buffer(18, quad_segs=6)
    pave = shapely.union_all([pave, A.buffer(8.4), W0['P'].intersection(rc.buffer(10)), W0['P'].difference(D.buffer(-14))]).buffer(5).buffer(-6.6).buffer(1.6, quad_segs=4)
    pave = pave.difference(Q.buffer(0.3)).simplify(0.08).intersection(D)
    pave = shapely.union_all([g for g in polys(pave) if g.area > 25])
    P.top('P', pave, UPP, grid=40)
    P.wall('P', pave, UPP, -4.0, skip=shapely.union_all([D.exterior, Q.buffer(KERB)]))
    for k, p in islands:
        P.top('K', p.difference(p.buffer(-KERB)).intersection(D), UPK, grid=40)
        P.wall('K', p.intersection(D), UPK, -0.35, skip=D.exterior)
        P.top(k, p.buffer(-KERB + 0.4).intersection(D), UPP, grid=40)
    centre(P, S, C)
    paint(B, S, solid)
    P.save(work)
    np.savez(os.path.join(work, 'bg.npz'), T=np.concatenate(P.bg[0]), C=np.concatenate(P.bg[1]))
    B['Q'], B['pave'], B['kerb'], B['solid'] = Q, pave, kerb, solid
    return B


def centre(P, S, C):
    """kerb, paved ring, hedge, lawn that rises to the middle, flower beds like spokes (Bahan Road: satellite picture)"""
    r = S['r_in']
    y0 = float(np.median(P.H(np.array(Point(C).buffer(r + 4).exterior.coords))))
    flat_h = lambda q: np.full(len(q), y0)
    disc = lambda a: Point(C).buffer(a, quad_segs=16)
    P.top('K', disc(r).difference(disc(r - KERB)), UPK, H=flat_h)
    P.wall('K', disc(r), UPK, -0.5, H=flat_h)
    P.top('P', disc(r - KERB + 0.4).difference(disc(r - 5.4)), UPP, grid=60, H=flat_h)
    dome = lambda q: 0.55 + 2.4 * (1 - np.clip(np.hypot(*(q - C).T) / (r - 5.4), 0, 1) ** 2)
    P.top('MG', disc(r - 5.4), dome, grid=24, H=flat_h)
    P.wall('MG', disc(r - 5.4), 0.55, 0.3, H=flat_h)
    P.bg = ([], [])

    def bed(g, h, col):
        n0 = {k: len(v) for k, v in P.new.items()}
        P.top('_', g, lambda q: dome(q) + h, grid=40, H=flat_h)
        P.wall('_', g, lambda q: dome(q) + h, lambda q: dome(q) - 0.3, H=flat_h)
        T = np.concatenate(P.new.pop('_'))
        P.bg[0].append(T)
        P.bg[1].append(np.tile(np.array(col, float), (len(T), 3, 1)))
    bed(disc(r - 6.6).difference(disc(r - 9.0)), 0.9, (92, 108, 44))
    for k in range(8):
        a = k * np.pi / 4 + 0.2
        u, v = np.array([np.cos(a), np.sin(a)]), np.array([-np.sin(a), np.cos(a)])
        bed(Polygon([C + u * 17 - v * 1.0, C + u * 58 - v * 3.2, C + u * 60, C + u * 58 + v * 3.2, C + u * 17 + v * 1.0]).buffer(0.8, quad_segs=1), 0.6, (86, 44, 40))
    bed(disc(11), 0.9, (92, 108, 44))


def paint(B, S, solid):
    P, D, A, rc, C, ro = B['P'], B['D'], B['A'], B['rc'], B['C'], S['r_out']
    white, yellow = [], []
    rng = Point(C).buffer(ro + 1.5, quad_segs=48)
    rm = Point(C).buffer(ro + SOLID)
    gore = shapely.union_all([g for g, _ in B['gores']])

    def line(m, into):
        """solid (into the ring) or short dashes (out of it) near the ring, long dashes further off"""
        for q in shapely.get_parts(m.intersection(D.buffer(40)).difference(rng)):
            if q.geom_type != 'LineString' or q.length < 8 or into and q.difference(solid.buffer(3)).length < 45:       # no stumps
                continue
            for z in shapely.get_parts(q.intersection(rm)):
                if z.geom_type == 'LineString':
                    white.extend([stripe(z, W)] if into else [stripe(d, W) for d in dashes(z, *RDASH)])
            for z in shapely.get_parts(q.difference(rm)):
                if z.geom_type == 'LineString':
                    white.extend(stripe(d, W) for d in dashes(z, *DASH, start=4.0))
    for a in B['arms'].values():
        for ls, into in ((a['i'], True), (a['o'], False)):
            for x, y in zip(ls, ls[1:]):
                m = mid(x, y)
                if m is not None:
                    line(m, into)
            # a strip as wide as a lane between the inner lane and the median: that is a lane too
            e = ls[0].offset_curve(-5.4)
            far = shapely.union_all([e.difference(shapely.union_all([solid, gore]).buffer(6.5))])
            for q in shapely.get_parts(far):
                if q.geom_type == 'LineString' and q.length > 40 and np.hypot(*(np.array(q.centroid.coords[0]) - C)) > ro + 20:
                    line(q, into)
    for r in (ro - 25.1, ro - 13.1):
        white += [stripe(d, W) for d in dashes(LineString(Point(C).buffer(r, quad_segs=32).exterior.coords), *RDASH)]
    for g, axis in B['gores']:
        for q in polys(g):
            if q.area > 12:
                yellow += [q.difference(q.buffer(-YW)), chevrons(q, axis, C)]
    yellow.append(solid.buffer(2 * YW).difference(solid.buffer(YW)))
    band = shapely.union_all([Polygon(p.exterior) for p in polys(shapely.union_all([A, rc]).buffer(0.06).buffer(-0.06))])
    yellow.append(band.buffer(-0.9).difference(band.buffer(-0.9 - YW)).difference(rc.buffer(9)))
    yellow.append(Point(C).buffer(S['r_in'] + 1.35, quad_segs=24).difference(Point(C).buffer(S['r_in'] + 0.9, quad_segs=24)))
    inside = A.difference(solid.buffer(0.2)).intersection(D)
    Y = shapely.union_all([g.buffer(0) for g in yellow]).simplify(0.05).intersection(inside)
    Y = shapely.union_all([g for g in polys(Y) if g.area > 0.3])
    P.paint('LY', Y)
    X = shapely.union_all(white).simplify(0.03).intersection(inside).difference(shapely.union_all([Y.buffer(0.6), gore])).buffer(-0.17).buffer(0.17, join_style='mitre')
    P.paint('L', shapely.union_all([g for g in polys(X) if g.area > 0.8]))


if __name__ == '__main__':
    B = draw(RB1, sys.argv[1])
    P = B['P']
    print({k: (len(P.old.get(k, ())), sum(map(len, P.new.get(k, ())))) for k in sorted(set(P.old) | set(P.new))}, 'beds', sum(map(len, P.bg[0])))

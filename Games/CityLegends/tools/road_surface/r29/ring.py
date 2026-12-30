"""Any roundabout, drawn by rule from the traffic lanes and the old outline (30 Dec 2026):  python ring.py <work> <nr,nr..>
<work> is read and written, so roundabouts that share a cell go one after the other. Extra data (planting, ground to cut): <work>/ring_<nr>.json
Roundabout 1 has its own plan (roundabout.py); only its middle is redone here (nr 1)."""
import json, sys
from roundabout import *
import seams

RBS = {int(r[0]): r[1:] for r in json.load(open(os.path.join(ROOT, 'build', 'roads29', 'c', 'rbs.json')))}
# what the satellite pictures show in the middle: spokes = (number, curved, rows, from, to in shares of the radius), rim = hedge along the edge
MIDDLE = {1: dict(spokes=(8, 0, 2, .24, .80), rim=1, ball=.14), 2: dict(spokes=(10, 1, 1, .12, .88), rim=1), 3: dict(spokes=(10, 0, 2, .22, .84), rim=1, spot='statue'),
          4: dict(paved=1), 5: dict(spokes=(6, 0, 4, .24, .84), rim=1, spot='statue', ball=.2), 6: dict(tree=3, shrub=8), 7: dict(tree=1, shrub=6, big=1),
          25: dict(rim=1, palm=4, shrub=7), 26: dict(tree=2, shrub=6),
          8: dict(rings=(.35, .62), rim=1), 9: dict(tree=1, big=1, shrub=4), 10: dict(rim=1, palm=3, shrub=5), 11: dict(tree=2, shrub=7), 12: dict(tree=1, shrub=3),
          13: dict(tree=2, big=1, shrub=5), 14: dict(tree=1, big=1, shrub=6), 15: dict(rim=1, tree=1, shrub=6), 16: dict(tree=1, shrub=5),
          17: dict(rings=(.16, .36, .56, .76), rim=1), 18: dict(tree=1, shrub=5), 19: dict(tree=1, big=1, shrub=4), 20: dict(tree=1, big=1, shrub=5),
          21: dict(palm=3, shrub=9), 22: dict(tree=1, shrub=4), 23: dict(tree=1, shrub=4), 24: dict(paved=1, rings=(.42, .78))}
EDGE = {3: 'Pyay Road'}                       # yellow line along the outer kerb: only the park avenues of paint_rules.py
ZEBRA = {4: 24.0}                             # crossings the satellite shows and the old road had not: distance from the ring
SMALL = 60.0
ROUND = {17: (7, 4)}                          # small corners, so the ring stays a clear circle
ISLET = {13: 25}                              # small islands the satellite shows: kept from this size on (else 160)
REACH = {21: 44}                               # how far out it is redrawn: another street's corner lies on the usual edge


def fillet(Q, radii, lim=1.4):
    """round every inner corner with the largest radius that fits; long slots between two roads stay open"""
    for r in radii:
        F = Q.buffer(r, quad_segs=12).buffer(-r, quad_segs=12).difference(Q)
        Q = shapely.union_all([Q, *[f.buffer(.03) for f in polys(F) if .02 < f.area < (lim if r < 15 else .6) * r * r]])
    return Q


def open_(g, r):
    return g.buffer(-r, quad_segs=10).buffer(r, quad_segs=10)


def find_arms(C, ro, reach):
    """[dict(road, i = lanes in, o = lanes out, inner lane first)] as they lie in the lane data"""
    G = {}
    for r, w, l, k, p in lanes((*(C - ro - reach), *(C + ro + reach))):
        q = p[:, [0, 2]]
        d = np.hypot(*(q - C).T)
        if 'Roundabout' in r or len(p) < 5:
            continue
        for end in (True, False):                              # its last point at the ring = it leads in
            e, f = (-1, -4) if end else (0, 3)
            if d[e] < ro + 62 and d[f] > d[e] + 8:
                keep = np.flatnonzero(d < ro + reach)
                run = [e % len(d)]                              # only the stretch that hangs together with this end
                while 0 <= run[-1] + (-1 if end else 1) < len(d) and d[run[-1]] < ro + reach:
                    run.append(run[-1] + (-1 if end else 1))
                G.setdefault(r, {}).setdefault('i' if end else 'o', []).append((l, q[sorted(run)]))
    out = []
    for r, a in G.items():
        L = {}
        for k in 'io':
            v = sorted(a.get(k, []), key=lambda t: t[0])
            L[k] = [to_ring(ease(p), C, ro - 6, k == 'i') for _, p in v]
        out.append(dict(road=r, **L))
    return out


def ease(p):
    from scipy.ndimage import gaussian_filter1d
    ln = LineString(p)
    q = np.array([ln.interpolate(s).coords[0] for s in np.linspace(0, ln.length, max(8, int(ln.length / 4)))])
    r = 2 * q[:1] - q[1:30][::-1], 2 * q[-1:] - q[-30:-1][::-1]
    return LineString(gaussian_filter1d(np.vstack([r[0], q, r[1]]), 4, axis=0)[len(r[0]):len(r[0]) + len(q)])


def plan(n, work):
    x, z, ri, ro, nl = RBS[n]
    C, small = np.array([x, z]), ro < SMALL
    ro += 1.0
    S = dict(n=n, c=(x, z), r_in=ri, r_out=ro, small=small)
    D = Point(C).buffer(ro + REACH.get(n, 58 if small else 172), quad_segs=16)
    b = D.bounds
    cells = ['%dx%d' % (i, k) for i in range(int(b[0] // 1536), int(b[2] // 1536) + 1) for k in range(int(b[1] // 1536), int(b[3] // 1536) + 1)
             if D.intersects(shapely.box(i * 1536, k * 1536, i * 1536 + 1536, k * 1536 + 1536)) and os.path.exists(os.path.join(work, 'npz', '%dx%d.npz' % (i, k)))]
    S['cells'] = cells
    P = Place(cells, D, work=work, tidy=True)
    P.lean = True
    W0 = {k: P.wide.get(k, Polygon()) for k in ('R', 'RC', 'RA', 'RU', 'K', 'P', 'MG', 'MC')}
    arms = find_arms(C, ro, 60 if small else 232)
    ring = Point(C).buffer(ro, quad_segs=48)
    ls = [l for a in arms for l in a['i'] + a['o']]
    lane = shapely.union_all([l.buffer(HALF + (0.4 if small else SIDE), cap_style='flat') for l in ls])
    drive = shapely.union_all([ring, lane]).intersection(D.buffer(-20 if small else -50))
    disc = Point(C).buffer(ri + 1.5)
    big = D.buffer(60)
    # everything a car drives on, with medians and islands in it filled
    old = shapely.union_all([W0[k] for k in ('R', 'RC', 'RA', 'RU', 'MG', 'MC')] + [disc]).intersection(big).buffer(1.2).buffer(-1.2)
    raised = shapely.union_all([W0[k] for k in ('P', 'K', 'MG', 'MC')]).buffer(.6).buffer(-.6)
    holes, fills = [], []
    for p in polys(old):
        for h in p.interiors:
            h = Polygon(h)
            (holes if h.difference(raised).area > 150 else fills).append(h)
    med_ = shapely.union_all([W0['MG'], W0['MC']])
    for a in arms:                                              # torn ground in front of a median: road, the painted wedge comes there
        if a['i'] and a['o']:
            gap = shapely.make_valid(Polygon(np.vstack([np.array(a['i'][0].coords), np.array(a['o'][0].coords)])))
            if med_.intersection(gap).area > 100:
                torn = [h for h in holes if h.area < 3000 and h.intersection(gap).area > .5 * h.area]
                holes = [h for h in holes if not any(h is t for t in torn)]
                fills += torn
                a['torn'] = shapely.union_all(torn)
    torn = shapely.union_all([a['torn'] for a in arms if 'torn' in a])
    full = shapely.union_all([old, *fills])
    # a street that ends a few studs before the road it belongs to: the gap goes
    near_ = [g for g in polys(full.buffer(3, quad_segs=4).buffer(-3.2, quad_segs=4).difference(full)) if g.area < 420]
    kinds = [W0[k].buffer(.1) for k in ('R', 'RC', 'RA', 'RU') if not W0[k].is_empty]
    full = shapely.union_all([full, *[g.buffer(.3) for g in near_ if max(np.ptp(shapely.get_coordinates(shapely.minimum_rotated_rectangle(g)), axis=0)) < 34 and sum(g.buffer(1.0).intersection(k).area > 3 for k in kinds) > 1]])
    main = max(polys(shapely.union_all([open_(full, 4.0), drive])), key=lambda g: g.intersection(D).area)
    rest_ = [g for g in polys(open_(full, 1.0)) if not g.intersects(main.buffer(-1)) and g.area > 60]      # another road that only passes by
    ext = Polygon(main.exterior)
    was = ext
    holes += [h for h in (Polygon(r) for r in main.interiors) if h.intersection(torn).area < .5 * h.area and h.difference(raised).area > 150]
    stay = shapely.union_all([W0['RC']]) if not small else Point(1e6, 1e6)
    if n not in ROUND:
        ext = even(ext, D, stay if not stay.is_empty else Point(1e6, 1e6), s=3 if small else 8)
    tight = shapely.union_all([ring, drive.intersection(Point(C).buffer(ro + (20 if small else 40)))])        # further out the smoothed outline is enough
    ext = max(polys(shapely.union_all([ext, tight])), key=lambda g: g.area)
    ext = open_(ext, 4.0).union(tight)
    ext = fillet(ext, (26, 18, 12, 8, 5) if not small else ROUND.get(n, (20, 14, 9, 5)))
    whole = max(polys(ext), key=lambda g: g.area)
    inner = Polygon(whole.exterior)
    holes += [Polygon(r) for r in whole.interiors if Polygon(r).area > 60]      # a slot between two roads that a corner further out closed
    hs = [q for h in holes for q in polys(open_(h.buffer(.05), 1.6).difference(tight)) if q.area > 60]
    hs = [q for h in hs for q in polys(even(Polygon(h.exterior), D, Point(1e6, 1e6), s=3 if small else 6)) if q.area > 60]
    Q = inner.difference(shapely.union_all(hs)) if hs else inner
    # at the region's edge the old outline, untouched
    e = D.buffer(-3)
    Q = shapely.union_all([Q.intersection(e), old.union(shapely.union_all(fills)).difference(e), *[g for g in rest_]]).buffer(.4).buffer(-.8).buffer(.4)
    Q = shapely.union_all([g for g in polys(Q) if g.area > 40]).simplify(0.03)
    # asphalt or concrete: as it was; new corners go to the neighbour they touch most
    base = 'R' if W0['R'].intersection(ring).area > W0['RC'].intersection(ring).area else 'RC'
    part = {}
    asphalt = W0['R'].buffer(.6).buffer(-.6)
    if base == 'R':
        asphalt = shapely.union_all([asphalt.buffer(-4.5, join_style='mitre').buffer(4.5, join_style='mitre').intersection(asphalt.buffer(.5)), tight])
    part['R'] = asphalt.intersection(Q)
    for k in ('RC', 'RA', 'RU'):
        part[k] = W0[k].buffer(.6).buffer(-.6).intersection(Q).difference(shapely.union_all([part[j] for j in part]))
    if base == 'RC':
        part['RC'] = shapely.union_all([part['RC'], ring.intersection(Q)]).difference(part['R'])
    side_ = shapely.union_all([part[j] for j in part if j != 'R' and not part[j].is_empty]).buffer(14 if base == 'R' else 1e4)
    new_ = Q.difference(shapely.union_all(list(part.values())))
    far_ = lambda g: np.hypot(g.bounds[2] - g.bounds[0], g.bounds[3] - g.bounds[1]) > 75          # a long thin strip beside the main road stays asphalt
    for g in [q for g in polys(new_) for q in (polys(g.intersection(side_)) + polys(g.difference(side_)) if far_(g) else [g])]:
        touch = {j: part[j].intersection(g.buffer(.3)).area if not part[j].is_empty else 0 for j in part}
        k = max(touch, key=lambda j: touch[j] * (1 if j == 'R' else 6))          # concrete runs on to the end of the kerb's curve
        part[k] = shapely.union_all([part[k], g.buffer(.02).intersection(Q)])
    order = ['R', 'RC', 'RA', 'RU']
    for i, k in enumerate(order):                               # crumbs of one kind inside another
        crumbs = [g for g in polys(part[k]) if g.area < 90 and g.intersects(D)]
        if crumbs:
            part[k] = part[k].difference(shapely.union_all(crumbs))
            for g in crumbs:
                j = max((j for j in order if j != k), key=lambda j: part[j].intersection(g.buffer(.3)).area)
                part[j] = shapely.union_all([part[j], g.buffer(.02)])
    # one clean net: shared borders lie point on point, few corners, no slits between the kinds
    done = Polygon()
    for k in order:
        part[k] = part[k].intersection(Q).difference(done)
        done = done.union(part[k])
    net = [g for g in shapely.get_parts(shapely.polygonize([shapely.union_all([Q.boundary] + [g.boundary for g in part.values() if not g.is_empty])])) if Q.contains(g.representative_point())]
    who = [max(order, key=lambda k: part[k].intersection(g).area if not part[k].is_empty else 0) for g in net]
    big_ = [i for i, g in enumerate(net) if 2 * g.area / g.length > .5]        # a sliver between two borders joins the piece it touches most
    for i, g in enumerate(net):
        if i not in big_:
            touch = [(shapely.length(net[j].boundary.intersection(g.boundary)), who[j]) for j in big_ if net[j].distance(g) < 1e-6]
            who[i] = max(touch)[1] if touch else who[i]
    cov = [shapely.union_all([g for g, w in zip(net, who) if w == k]) for k in order]
    use = [i for i, g in enumerate(cov) if not g.is_empty]
    lean = shapely.coverage_simplify([shapely.MultiPolygon(polys(cov[i])) for i in use], 0.5)
    cov = [shapely.make_valid(lean[use.index(i)]) if i in use else Polygon() for i in range(len(cov))]
    part = {k: g for k, g in zip(order, cov)}
    for k in order[1:]:
        if not part[k].is_empty and not part['R'].is_empty:
            part['R'], part[k], _ = seams.straight(part['R'], part[k], shapely.union_all([g for g in part.values()]).buffer(0))
    if base == 'R':                                             # at the ring itself the border follows the circle
        r_ = ring.intersection(shapely.union_all([p for g in part.values() for p in polys(g)]))
        part = {k: shapely.union_all([g, r_]) if k == 'R' else g.difference(r_) for k, g in part.items()}
    cov = list(part.values())
    Q = shapely.union_all([p for g in cov for p in polys(g)])
    Q = shapely.union_all(polys(Q.buffer(0)))
    # islands and medians: where they stand today, clear of the lanes, round ends
    isl, gores = [], []
    keep = shapely.union_all([l.buffer(4.6) for l in ls] + [Point(C).buffer(ro - .5, quad_segs=48)])
    kind = lambda p: max(('MG', 'MC', 'P'), key=lambda k: W0[k].intersection(p).area)
    body = shapely.union_all([g.buffer(-1.4) for g in polys(Polygon(inner.exterior))])
    body = body.intersection(shapely.union_all([was.buffer(-1.4), shapely.union_all([W0['MG'], W0['MC']]).buffer(1.2)]))       # not the old outer kerb where the corner grew
    for g in polys(raised.intersection(body).intersection(Q).difference(keep)):
        if g.area < 25:
            continue
        r = 0.42 * min(10.0, 2 * g.area / g.length)
        if kind(g) == 'P' and g.area < ISLET.get(n, 160):
            continue
        isl += [(kind(p), p) for p in polys(g.buffer(1.0).buffer(-1.0 - r).buffer(r, quad_segs=8).simplify(0.05)) if p.area > 25 and p.distance(Q.boundary) > .5]
    near = Point(C).buffer(ro - 1.5, quad_segs=48)
    for a in arms:                                              # a stump of pavement in front of a median: the painted wedge lies there
        if a['i'] and a['o']:
            gap = shapely.make_valid(Polygon(np.vstack([np.array(a['i'][0].coords), np.array(a['o'][0].coords)])))
            if any(k != 'P' and p.intersection(gap).area > .6 * p.intersection(D).area > 60 for k, p in isl):
                isl = [(k, p) for k, p in isl if k != 'P' or p.intersection(gap).area < .5 * p.area]
        d = [x.distance(y.interpolate(.5, normalized=True)) for v in (a['i'], a['o']) for x, y in zip(v, v[1:])]
        a['tight'] = bool(d) and float(np.median(d)) < 7.4        # traffic lanes squeezed together: the painted lanes keep their width (batch B)
    solid = shapely.union_all([p for _, p in isl])
    for a in arms:
        if not a['i'] or not a['o'] or small:
            continue
        x_, y_ = a['i'][0], a['o'][0]
        gap = shapely.make_valid(Polygon(np.vstack([np.array(x_.coords), np.array(y_.coords)])))
        gap = polys(gap.difference(shapely.union_all([x_.buffer(4.5), y_.buffer(4.5), near])))
        gap = [g for g in gap if g.distance(near) < 6 and g.area > 30]
        if not gap:
            continue
        gap = max(gap, key=lambda g: g.area)
        med = [p for _, p in isl if p.intersects(gap)]
        if med:
            long = min(med, key=lambda p: p.distance(Point(C)))
            q = np.array(long.exterior.coords)
            rr = np.hypot(*(q - C).T)
            nose = shapely.multipoints(q[rr < rr.min() + 4])
        else:
            far = gap.difference(Point(C).buffer(ro + 70))      # no median: the wedge runs out over 70 studs
            nose = gap.intersection(Point(C).buffer(ro + 72)).difference(Point(C).buffer(ro + 68)) if not far.is_empty else gap.centroid
        hull = shapely.union_all([nose, gap.intersection(near.buffer(5))]).convex_hull
        g = hull if hull.difference(gap.buffer(1.3)).area < 12 else hull.intersection(gap)
        g = g.difference(near)
        if med and g.area < 1.5 * gap.intersection(near.buffer(5)).area:
            g = gap
        g = shapely.union_all([p for p in polys(open_(g, .8).difference(solid.buffer(.45))) if p.area > 20])
        if g.is_empty:
            continue
        m = np.array(nose.centroid.coords[0]) - C
        gores.append((g, m / np.hypot(*m)))
    S.update(P=P, D=D, C=C, Q=Q, part=part, islands=isl, gores=gores, arms=arms, W0=W0, solid=solid, ring=ring, base=base, lanes_in_ring=int(nl))
    return S

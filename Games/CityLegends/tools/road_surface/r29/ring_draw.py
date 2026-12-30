"""Draws the roundabouts planned by ring.py:  python ring_draw.py <work> <nr,nr..>"""
import sys
from ring import *


def middle(P, S, data):
    """kerb, paved ring, grass that swells gently (kind MG = Roblox Grass, no picture); hedges, shrubs and trees are points for Studio"""
    n, C, r = S['n'], np.array(S['c']), S['r_in']
    M = MIDDLE.get(n, dict(tree=1, shrub=6))
    y0 = float(np.median(P.H(np.array(Point(C).buffer(r + 4).exterior.coords))))
    level = lambda q: np.full(len(q), y0)
    disc = lambda a: Point(C).buffer(a, quad_segs=15 if r > SMALL else 11)
    P.top('K', disc(r).difference(disc(r - KERB)), UPK, H=level)
    P.wall('K', disc(r), UPK, -0.5, H=level)
    if M.get('paved'):
        P.top('P', disc(r - KERB + 0.4), UPP, grid=60, H=level)
        data['middle'] = 'paved, flat at %.2f' % (y0 + UPP)
        for v in M.get('rings', ()):                               # low hedges set in the paving
            ln = LineString(disc(r * v).exterior.coords)
            for s in np.arange(1.5, ln.length, 3.0):
                a, b = (np.array(ln.interpolate(e).coords[0]) for e in (max(0, s - .5), min(ln.length, s + .5)))
                data['plants'].append(dict(x=round((a + b)[0] / 2, 2), z=round((a + b)[1] / 2, 2), y=round(y0 + UPP, 2), kind='hedge', yaw=round(float(np.degrees(np.arctan2((b - a)[0], (b - a)[1]))) % 360, 1)))
        return
    lip = 5.0 if r > SMALL else 2.6
    P.top('P', disc(r - KERB + 0.4).difference(disc(r - lip)), UPP, grid=60, H=level)
    g, rise = r - lip, 2.6 if r > SMALL else 1.6
    wave = lambda q: 0.28 * np.sin(q[:, 0] / 9.1 + n) * np.sin(q[:, 1] / 11.3 + 2 * n)

    def dome(q):
        t = np.clip(1 - (np.hypot(*(q - C).T) / g) ** 2, 0, 1)
        return UPP + 0.1 + (rise + (wave(q) if r > SMALL else 0)) * t
    P.top('MG', disc(g), dome, grid=15 if r > SMALL else 9, H=level)
    P.wall('MG', disc(g), UPP + 0.1, 0.2, H=level)
    pts = data['plants']

    def put(kind, q, yaw=0.0):
        q = np.asarray(q, float)
        pts.append(dict(x=round(q[0], 2), z=round(q[1], 2), y=round(y0 + float(dome(q[None])[0]), 2), kind=kind, yaw=round(float(np.degrees(yaw)) % 360, 1)))

    def row(kind, ln, step):
        for s in np.arange(step / 2, ln.length, step):
            a, b = (np.array(ln.interpolate(v).coords[0]) for v in (max(0, s - .5), min(ln.length, s + .5)))
            put(kind, (a + b) / 2, np.arctan2((b - a)[0], (b - a)[1]))                          # yaw: long side of the hedge along +z when 0
    if M.get('rim'):
        row('hedge', LineString(disc(g - 1.8).exterior.coords), 3.0)
    if 'spokes' in M:
        k, curved, rows, a, b = M['spokes']
        for i in range(k):
            for j in range(rows):
                t = 2 * np.pi * (i + 0.15) / k
                s = np.linspace(a, b, 14) * g
                w = t + (0.55 * (s / g) ** 1.5 if curved else 0) + (j - (rows - 1) / 2) * 2.6 / np.maximum(s, 1)
                row('hedge', LineString(np.column_stack([C[0] + s * np.cos(w), C[1] + s * np.sin(w)])), 3.0)
        rng = np.random.default_rng(n)
        for i in range(k):                                       # a few round shrubs between the spokes
            t = 2 * np.pi * (i + 0.65) / k + rng.uniform(-.08, .08)
            put('shrub', C + g * rng.uniform(.5, .72) * np.array([np.cos(t), np.sin(t)]), rng.uniform(0, 6.28))
    if M.get('ball'):
        row('hedge', LineString(disc(g * M['ball']).exterior.coords), 3.0)
    for v in M.get('rings', ()):
        row('hedge', LineString(disc(g * v).exterior.coords), 3.0)
    if M.get('spot'):
        put(M['spot'], C)
    rng = np.random.default_rng(100 + n)
    for kind in ('tree', 'palm', 'shrub'):
        m = M.get(kind, 0)
        for i in range(m):
            t = 2 * np.pi * (i + rng.uniform(-.15, .15)) / m + {'tree': .4, 'palm': 1.1, 'shrub': .1}[kind]
            f = {'tree': 0 if m == 1 else .34, 'palm': .3, 'shrub': .7}[kind] * rng.uniform(.9, 1.1)
            put('tree_big' if kind == 'tree' and M.get('big') else kind, C + g * f * np.array([np.cos(t), np.sin(t)]), rng.uniform(0, 6.28))


def lay(S, data):
    P, D, Q, C, W0, solid, small = (S[k] for k in ('P', 'D', 'Q', 'C', 'W0', 'solid', 'small'))
    hole = shapely.union_all([solid.buffer(-0.6), Point(C).buffer(S['r_in'] - 2)])
    for k, g in S['part'].items():
        P.top(k, g.difference(hole).intersection(D), grid=GRID if k == 'R' else 40)
    kerb = Q.buffer(KERB, quad_segs=2).difference(Q).simplify(0.1).intersection(D)
    kerb = shapely.union_all([g for g in polys(kerb) if g.area > 1])
    P.top('K', kerb, UPK, grid=40)
    far = D.buffer(30).difference(Point(C).buffer(S['r_out'] + 25))

    def wide(ln):                                              # how wide the pavement along this kerb is today, away from the ring
        got = []
        for l in shapely.get_parts(ln.intersection(far)):
            for t in np.arange(3, l.length - 3, 6.0) if l.geom_type == 'LineString' else ():
                a, b = (np.array(l.interpolate(t + e).coords[0]) for e in (-.5, .5))
                u = np.array([-(b - a)[1], (b - a)[0]]) / max(1e-6, np.hypot(*(b - a)))
                m = (a + b) / 2
                u = u if not Q.contains(Point(m + u * .6)) else -u
                hit = shapely.contains_xy(oldp, *(m + u * np.arange(1.2, 12, .5)[:, None]).T)
                if hit[0]:
                    got.append(1.0 + .5 * (len(hit) if hit.all() else np.argmin(hit)))
        return float(np.clip(np.median(got), 4.2, 8.4)) if len(got) > 3 else 6.0
    oldp = shapely.union_all([W0['P'], W0['K']]).buffer(.6).buffer(-.6)
    wideP = open_(shapely.union_all([W0['P'], W0['K']]).buffer(.6).buffer(-.6), 5.0)
    runs = shapely.get_parts(shapely.line_merge(Q.boundary.intersection(D.buffer(30))))
    runs = [(r, wide(r)) for r in runs if r.length > 1]
    strip = shapely.union_all([r.buffer(w, quad_segs=6) for r, w in runs])
    print('pavement', [round(w, 1) for r, w in runs if r.length > 60])
    nigh = Point(C).buffer(S['r_out'] + (30 if small else 75))          # further out the old pavement stays; only where there is none along the road it gets a new strip
    bare = Q.boundary.difference(oldp.buffer(1.7)).difference(nigh).buffer(6.0)
    strip = shapely.union_all([strip.intersection(nigh), open_(oldp, .8).difference(nigh), bare.intersection(strip)])
    edge = shapely.union_all([W0['P'], W0['K']]).difference(D.buffer(-10))
    gone = shapely.union_all([W0[k] for k in ('R', 'RC')]).difference(Q)
    pave = shapely.union_all([strip, wideP, edge, gone]).buffer(4, quad_segs=4).buffer(-4.7, quad_segs=4).buffer(.7, quad_segs=4)
    pave = pave.intersection(shapely.union_all([strip.buffer(1), wideP.buffer(2), edge, gone.buffer(3)])).difference(Q.buffer(0.3)).simplify(0.08).intersection(D)
    hem = pave.buffer(14).buffer(-14).difference(pave).difference(Q.buffer(.3)).intersection(nigh.buffer(28).difference(nigh.buffer(-28)))
    pave = shapely.union_all([pave, *[g.buffer(.05) for g in polys(hem) if g.area < 45]]).difference(Q.buffer(.3)).simplify(0.12).difference(Q.buffer(.3)).intersection(D)      # no step where new meets old
    pave = shapely.union_all([g for g in polys(pave) if g.area > 25])
    F, rim = shapely.union_all([Q.buffer(.4), pave]).buffer(.1), []       # the back edge of the pavement in one easy line: no nicks where old and new width meet
    for p in polys(F):
        o = even(Polygon(p.exterior), D, Point(1e6, 1e6), s=6)
        hs = [even(Polygon(r), D, Point(1e6, 1e6), s=5) for r in p.interiors if Polygon(r).area > 25]
        rim.append(o.difference(shapely.union_all(hs)) if hs else o)
    calm = shapely.union_all([shapely.make_valid(g) for g in rim]).union(Q.buffer(3.4).intersection(pave.buffer(.2)))
    inn = D.buffer(-14)
    pave = shapely.union_all([calm.intersection(inn), pave.difference(inn)]).buffer(.3).buffer(-.3).difference(Q.buffer(.3)).simplify(.12).difference(Q.buffer(.3)).intersection(D)
    drawn = shapely.union_all([g for g in W0.values()]).buffer(.3).buffer(-.3)       # a thin strip of grass between two roads keeps its old edges
    bare = D.buffer(20).difference(drawn)
    slots = [g for g in polys(bare.difference(open_(bare, 6.0))) if g.area > 100 and g.length > 60]
    if slots:
        pave = pave.difference(shapely.union_all(slots).difference(Q.buffer(2.6)))
    pave = shapely.union_all([g for g in polys(pave) if g.area > 25])
    P.top('P', pave, UPP, grid=40)
    P.wall('K', kerb, UPK, -0.35, skip=shapely.union_all([D.exterior, pave.buffer(-.2)]))        # no face on the pavement's side: it was a dark stripe
    P.wall('P', pave, UPP, -4.0, skip=shapely.union_all([D.exterior, Q.buffer(KERB)]))
    for k, p in S['islands']:
        P.top('K', p.difference(p.buffer(-KERB)).intersection(D), UPK, grid=40)
        P.wall('K', p.intersection(D), UPK, -0.35, skip=D.exterior)
        P.top(k, p.buffer(-KERB + 0.4).intersection(D), UPP, grid=40)
    mc = shapely.union_all([p for k, p in S['islands'] if k == 'MC'])
    if 'MC' in P.old and not mc.is_empty:                       # the low wall and rail on a concrete median stay as they are
        T = P.old['MC']
        q = T.reshape(-1, 3)[:, [0, 2]]
        h = (T.reshape(-1, 3)[:, 1] - P.H(q)).reshape(-1, 3)
        T = T[(h.max(1) > 1.0) & (h.min(1) > 0) & shapely.contains_xy(mc.buffer(-.1), q[:, 0], q[:, 1]).reshape(-1, 3).all(1)]
        if len(T):
            P.add('MC', T)
    S.update(kerb=kerb, pave=pave)
    middle(P, S, data)
    lines(S)
    # where the ground must stay under the drawn road: outline, and squares of 16 with the height the ground may reach
    G = shapely.union_all([Q, kerb, pave, Point(C).buffer(S['r_in'] + 2)]).intersection(D).buffer(.3).buffer(-.3)
    data['ground'] = []
    for g in polys(G.simplify(.5)):
        if g.area < 60:
            continue
        cells, b = [], g.bounds
        for i in range(int(b[0] // 16), int(b[2] // 16) + 1):
            for k in range(int(b[1] // 16), int(b[3] // 16) + 1):
                q = shapely.box(i * 16, k * 16, i * 16 + 16, k * 16 + 16).intersection(g)
                if q.area > 2:
                    c = np.vstack([shapely.get_coordinates(q), [i * 16 + 8, k * 16 + 8]])
                    cells.append([i * 16 + 8, k * 16 + 8, round(float(P.H(c).min()) - 0.6, 2)])
        data['ground'].append(dict(outline=[[round(a, 1), round(c, 1)] for a, c in g.exterior.coords], holes=[[[round(a, 1), round(c, 1)] for a, c in r.coords] for r in g.interiors if Polygon(r).area > 40],
                                   lowest=min(c[2] for c in cells), squares=cells))


def zebra(S, a, off):
    """yellow bars across an arm (3.2 apart, 13 long), clear of islands"""
    ls = a['i'] + a['o']
    C, r = S['C'], S['r_out'] + off
    lens = {}
    for o in range(int(off) - 6, int(off) + 50, 4):                # not in the funnel at the ring: the first place where the arm has its normal width
        p = [np.array(shapely.get_coordinates(l.intersection(Point(C).buffer(S['r_out'] + o).exterior))[0]) for l in ls if l.intersects(Point(C).buffer(S['r_out'] + o).exterior)]
        if len(p) == len(ls):
            l = max(ls, key=lambda v: v.length)
            t = l.project(Point(np.mean(p, 0)))
            e = np.subtract(l.interpolate(t + 4).coords[0], l.interpolate(t - 4).coords[0])
            e = np.array([-e[1], e[0]]) / np.hypot(*e)
            g = [z for z in shapely.get_parts(LineString([np.mean(p, 0) - e * 90, np.mean(p, 0) + e * 90]).intersection(S['Q'])) if z.distance(Point(np.mean(p, 0))) < 5]
            lens[o] = sum(z.length for z in g)
    if lens:
        r = S['r_out'] + next(o for o in sorted(lens) if lens[o] < 1.12 * min(lens.values()))
    q = np.array([shapely.get_coordinates(l.intersection(Point(C).buffer(r).exterior))[0] for l in ls if l.intersects(Point(C).buffer(r).exterior)])
    d = []
    for l in a['o'] + [shapely.reverse(l) for l in a['i']]:
        s = l.project(Point(q.mean(0)))
        d.append(np.subtract(l.interpolate(s + 6).coords[0], l.interpolate(max(0, s - 6)).coords[0]))
    d = np.mean(d, 0)
    d /= np.hypot(*d)
    u, m = np.array([-d[1], d[0]]), q.mean(0)
    cross = LineString([m - u * 90, m + u * 90]).intersection(S['Q'].difference(S['solid'].buffer(1)))
    cross = [g for g in shapely.get_parts(cross) if g.distance(Point(m)) < 40]
    out = []
    for g in cross:
        for s in np.arange(1.6, g.length - 1, 3.2):
            p = np.array(g.interpolate(s).coords[0])
            out.append(LineString([p - d * 6.5, p + d * 6.5]).buffer(0.85, cap_style='flat'))
    return out


def lines(S):
    P, D, Q, C, ri, ro, solid, small, n = (S[k] for k in ('P', 'D', 'Q', 'C', 'r_in', 'r_out', 'solid', 'small', 'n'))
    white, yellow = [], []
    rng, rm = Point(C).buffer(ro + 1.5, quad_segs=48), Point(C).buffer(ro + SOLID)
    gore = shapely.union_all([g for g, _ in S['gores']])
    asphalt = S['part']['R']

    def line(m, how):
        """into the ring: solid near it; out of it: short dashes near it; long dashes further off; centre = solid all the way"""
        for q in shapely.get_parts(m.intersection(D.buffer(40)).difference(rng)):
            if q.geom_type != 'LineString' or q.length < 8 or how == 'i' and q.difference(solid.buffer(3)).length < 45:
                continue
            if how == 'c':
                white.append(stripe(q, W))
                continue
            for z in shapely.get_parts(q.intersection(rm)):
                if z.geom_type == 'LineString':
                    white.extend([stripe(z, W)] if how == 'i' else [stripe(d, W) for d in dashes(z, *RDASH)])
            for z in shapely.get_parts(q.difference(rm)):
                if z.geom_type == 'LineString':
                    white.extend(stripe(d, W) for d in dashes(z, *DASH, start=4.0))
    Z = [z for a in S['arms'] if n in ZEBRA for z in zebra(S, a, ZEBRA[n])]
    own = []
    for a in S['arms']:
        if a['tight']:
            own += [l.buffer(4).intersection(S['ring'].buffer(3)) for l in a['i'] + a['o']]
            continue
        if small and mid(a['i'][0], a['o'][0]) is None if a['i'] and a['o'] else small:
            continue
        own += [l.buffer(HALF + SIDE + 6) for l in a['i'] + a['o']]
        for how in 'io':
            for x, y in zip(a[how], a[how][1:]):
                m = mid(x, y)
                if m is not None:
                    line(m, how)
        if a['i'] and a['o']:
            m = mid(a['i'][0], a['o'][0])
            if m is not None:
                m = m.difference(shapely.union_all([gore.buffer(1.5), solid.buffer(8)]))
                own.append(m.buffer(8))
                line(shapely.union_all([q for q in shapely.get_parts(m) if q.length > 20]), 'c')
    for k in range(1, S['lanes_in_ring']):
        white += [stripe(d, W) for d in dashes(LineString(Point(C).buffer(ri + 12 * k, quad_segs=32).exterior.coords), *RDASH)]
    for g, axis in S['gores']:
        for q in polys(g):
            if q.area > 12:
                yellow += [q.difference(q.buffer(-YW)), chevrons(q, axis, C)]
    if not small:
        med = shapely.union_all([p for k, p in S['islands'] if k != 'P'])
        yellow.append(med.buffer(2 * YW).difference(med.buffer(YW)))
        yellow.append(Point(C).buffer(ri + 1.35, quad_segs=24).difference(Point(C).buffer(ri + 0.9, quad_segs=24)))
    if n in EDGE:
        near = shapely.union_all([rng.buffer(6)] + [l.buffer(30) for a in S['arms'] if a['road'].startswith(EDGE[n]) for l in a['i'] + a['o']])
        band = Polygon(max(polys(Q), key=lambda g: g.area).exterior)
        yellow.append(band.buffer(-0.9).difference(band.buffer(-0.9 - YW)).intersection(near).difference(shapely.union_all([S['part'][k] for k in ('RC', 'RA')]).buffer(9)))
    inside = asphalt.difference(solid.buffer(0.2)).difference(Point(C).buffer(ri + .4)).intersection(D)
    own = shapely.union_all(own + [rng.buffer(12 if small else 6), gore.buffer(1.5)] + ([] if small else [rng.buffer(75).difference(shapely.union_all([l.buffer(9) for a in S['arms'] if a['tight'] for l in a['i'] + a['o']]))]))
    own = {'L': own, 'LY': own if small else shapely.union_all([own, rng.buffer(100), solid.buffer(4)])}
    old = {k: flat(P.old[k]).buffer(-.03).difference(own[k]) if k in P.old and k != 'LZ' else Polygon() for k in ('L', 'LY')}       # other roads in the region keep their lines
    oldz = flat(P.old['LZ']).buffer(-.03) if 'LZ' in P.old else Polygon()
    zz = shapely.union_all([oldz.difference(rng.buffer(4)), *Z]).intersection(inside)
    zz = shapely.union_all([g for g in polys(zz) if g.area > 3])
    P.paint('LZ', zz)
    clear = zz.buffer(1.6).buffer(1).buffer(-1)
    Y = shapely.union_all([g.buffer(0) for g in yellow] + [old['LY']]).simplify(0.05).intersection(inside).difference(clear)
    Y = shapely.union_all([g for g in polys(Y) if g.area > 0.3])
    P.paint('LY', Y)
    X = shapely.union_all(white + [old['L']]).simplify(0.03).intersection(inside).difference(shapely.union_all([Y.buffer(0.6), gore, clear])).buffer(-0.17).buffer(0.17, join_style='mitre')
    P.paint('L', shapely.union_all([g for g in polys(X) if g.area > 0.8]))


def main(work, nrs):
    for n in nrs:
        data = dict(nr=n, plants=[], ground=[])
        if n == 1:                                               # the shapes of batch A stay; only the middle, on the same heights
            x, z, *_ = RBS[1]
            C, r = np.array(RB1['c']), RB1['r_in']
            D = Point(C).buffer(r + .02, quad_segs=48)
            P = Place(RB1['cells'], D, work=work, tidy=True)
            P.lean = True
            for k in ('R', 'RC'):                                 # road under the kerb's foot stays
                if k in P.old:
                    P.add(k, P.old[k])
            middle(P, dict(n=1, c=C, r_in=r), data)
        else:
            S = plan(n, work)
            P = S['P']
            lay(S, data)
            np.savez(os.path.join(work, 'ring_%d.npz' % n), arms=np.array([a['road'] for a in S['arms']]))
        P.save(work)
        json.dump(data, open(os.path.join(work, 'ring_%d.json' % n), 'w'), default=float)
        print(n, P.cells, {k: (len(P.old.get(k, ())), sum(map(len, P.new.get(k, ())))) for k in sorted(set(P.old) | set(P.new))}, 'plants', len(data['plants']),
              'arms', [(a['road'], len(a['i']), len(a['o'])) for a in S['arms']] if n > 1 else '', flush=True)


if __name__ == '__main__':
    main(sys.argv[1], [int(v) for v in sys.argv[2].split(',')])

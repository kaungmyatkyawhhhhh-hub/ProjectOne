"""One roundabout redrawn from the traffic lanes themselves (29 Dec 2026). Numbers: build/roads29/HANDOVER.md, table real / ours / fix.
    python roundabout.py <work>"""
import json, sys
from kit import *
import shapely.ops

HALF, SIDE = 5.25, 1.6            # half a lane, strip between the outer lane and the kerb
DASH, RDASH = (9.0, 11.0), (5.0, 5.0)     # lines on roads (3 m on, 3.5 off) and in / next to a ring (1.6 m on, 1.6 off)
SOLID = 60.0                      # entry lanes: solid lines this far back from the ring
W, YW = 0.45, 0.45
RB1 = dict(cells=['22x24', '23x24'], c=(35288.23, 38108.4), r_in=76.0, r_out=114.0, R=286.0,
           arms=dict(N=dict(inn=[[('Bahan Road', -1, k)] for k in (1, 2)], out=[[('Bahan Road', 1, k)] for k in (1, 2)], extra=3),
                     W=dict(inn=[[('U Htaung Bo Road', -1, k)] for k in (1, 2, 3, 4)], out=[[('U Htaung Bo Road', 1, k)] for k in (1, 2, 3, 4)], extra_in=1),
                     S=dict(inn=[[('Zoological Garden Road', 1, min(k, 3))] * (k < 4) + [('Zoological Garden Road #3', 1, k)] for k in (1, 2, 3, 4)],
                            out=[[('Zoological Garden Road #4', 1, k), ('Zoological Garden Road', -1, k + 1)] for k in (1, 2)],
                            gap=[('Zoological Garden Road #4', 1, 1), ('Zoological Garden Road', -1, 1)], more=[[('Zoological Garden Road', -1, 1)]]),
                     E=dict(inn=[[('Kan Yeiktha', -1, k)] * (k < 3) + [('Kan Yeiktha Road', 1, k)] for k in (1, 2, 3, 4)],
                            out=[[('Kan Yeiktha #2', 1, k), ('Kan Yeiktha', 1, k)] for k in (1, 2)])),
           off=shapely.union_all([Polygon([(35384, 37898), (35366, 37960), (35366, 38026), (35420, 38026), (35420, 37898)]), shapely.box(35345, 38225, 35380, 38300)]),
           isle_at=[(35440, 38135)],
           mouths=[Polygon([(35386, 38195.4), (35416, 38195.8), (35428, 38198.6), (35428, 38228), (35400, 38228)]), Polygon([(35381.5, 37884), (35383, 37899.8), (35400, 37900.5), (35400, 37884)])],
           strip=[LineString([(35385.6, 37836.2), (35382.6, 37848), (35381.6, 37861)]).buffer(1.9, quad_segs=6)], slips=[('Lane #8112', 5.6)])


def chain(L, segs):
    """lane pieces one after the other, eased where they join (inside one or two samples)"""
    p = np.concatenate([L[s][:, [0, 2]] for s in segs])
    keep = np.append(True, np.hypot(*np.diff(p, axis=0).T) > 1.0)
    p = p[keep]
    p = np.array(shapely.segmentize(LineString(p), 12).coords)
    from scipy.ndimage import gaussian_filter1d
    ln = LineString(p)                                       # one smooth line through the joins (within 1 to 2 studs)
    q = np.array([ln.interpolate(s).coords[0] for s in np.linspace(0, ln.length, max(8, int(ln.length / 4)))])
    r = 2 * q[:1] - q[1:30][::-1], 2 * q[-1:] - q[-30:-1][::-1]           # straight on at both ends
    return LineString(gaussian_filter1d(np.vstack([r[0], q, r[1]]), 4, axis=0)[len(r[0]):len(r[0]) + len(q)])


def to_ring(ln, C, r, end):
    """the lane runs on, straight, until radius r"""
    c = np.array(ln.coords)
    a, b = (c[-4], c[-1]) if end else (c[3], c[0])
    d = (b - a) / np.hypot(*(b - a))
    for s in np.arange(0, 90, 1.0):
        if np.hypot(*(b + d * s - C)) < r:
            break
    q = (b + d * s)[None]
    return LineString(np.vstack([c, q]) if end else np.vstack([q, c]))


def mid(a, b):
    """the line halfway between two lanes, over the length where both run"""
    s = np.arange(0, a.length + 1, 4.0)
    p = np.array([a.interpolate(x).coords[0] for x in s])
    t = np.array([b.project(Point(q)) for q in p])
    q = np.array([b.interpolate(x).coords[0] for x in t])
    d = np.hypot(*(p - q).T)
    ok = (t > 0.5) & (t < b.length - 0.5) & (d < 17)
    if ok.sum() < 3:
        return None
    i = np.flatnonzero(ok)
    return LineString((p + q)[i[0]:i[-1] + 1] / 2)


def chevrons(g, axis, tip, pitch=4.4, w=0.95, deep=60.0):
    """yellow strokes from both long sides of a gore, pointing away from the ring, open in the middle where it is wide"""
    out, u = [], np.array([-axis[1], axis[0]])
    S = np.array(g.exterior.coords) - tip
    lo, hi = (S @ axis).min(), (S @ axis).max()
    core = g.buffer(-0.7)
    rim = g.exterior.buffer(deep)
    ap = LineString([tip + axis * (lo - 60), tip + axis * (hi + 60)])
    for s in np.arange(lo - 60, hi + 60, pitch):
        a = tip + axis * s
        for k in (-1, 1):
            out.append(LineString([a, a + (-axis * 1.0 + u * k) * 90]).buffer(w / 2, cap_style='flat'))
    side = [shapely.union_all(out[0::2]), shapely.union_all(out[1::2])]
    half = shapely.ops.split(shapely.box(*g.buffer(30).bounds), ap)
    r = []
    for h in half.geoms:
        k = 1 if (np.array(h.representative_point().coords[0]) - tip) @ u > 0 else 0
        r.append(side[k].intersection(h))
    return shapely.union_all([p for p in polys(shapely.union_all(r).intersection(core).intersection(rim)) if p.area > 0.45])


def even(p, D, stay, step=2.0, s=8):
    """the outline as one flowing line (weights over about 16 studs); it stays where it is at the region's edge and at side roads"""
    from scipy.ndimage import gaussian_filter1d
    r = p.exterior
    q = np.array([r.interpolate(x).coords[0] for x in np.arange(0, r.length, step)])
    pt = shapely.points(q)
    w = np.clip(shapely.distance(D.exterior, pt) / 40, 0, 1) * np.where(shapely.contains(D, pt), 1, 0) * np.clip((shapely.distance(stay, pt) - 4) / 24, 0, 1)
    f = gaussian_filter1d(q, s, axis=0, mode='wrap')
    return Polygon(q + (f - q) * w[:, None]).buffer(0)


def pole(g):
    return np.array(shapely.get_coordinates(shapely.centroid(g))[0])


def build(S, work):
    C = np.array(S['c'])
    D = Point(C).buffer(S['R'], quad_segs=16)
    P = Place(S['cells'], D, tidy=True)
    big = D.buffer(60)
    L = {}
    for r, w, l, k, p in lanes(big.bounds):                 # a lane may come in several pieces: the longest one here
        i = shapely.contains_xy(D.buffer(50), p[:, 0], p[:, 2])
        if i.sum() > max(1, len(L.get((r, w, l), ()))):
            j = np.flatnonzero(i)
            L[r, w, l] = p[max(0, j[0] - 1):j[-1] + 2]
    ro = S['r_out']
    ring = Point(C).buffer(ro, quad_segs=48)
    D0 = json.load(open(os.path.join(ROOT, 'build/city_1to1/roads05_LP1to12/roads.json'), encoding='utf-8'))
    slip = [LineString([(q[0], q[2]) for q in r['s']]).buffer(h) for r in D0['roads'] for n, h in S['slips'] if r['name'] == n]
    arms = {}
    for n, a in S['arms'].items():
        i = [to_ring(chain(L, s), C, ro - 6, True) for s in a['inn']]
        o = [to_ring(chain(L, s), C, ro - 6, False) for s in a['out']]
        o += [o[-1].offset_curve(10.5 * k) for k in range(1, a.get('extra', 0) + 1)]
        i += [shapely.ops.substring(i[-1].offset_curve(10.5 * k), i[-1].length - 105, i[-1].length) for k in range(1, a.get('extra_in', 0) + 1)]
        g = to_ring(chain(L, a['gap']), C, ro - 6, False) if 'gap' in a else o[0]
        arms[n] = dict(i=i, o=[chain(L, s) for s in a.get('more', ())] + o, gap=(i[0], g))
    W0 = {k: P.wide.get(k, Polygon()) for k in ('R', 'RC', 'K', 'P', 'MG', 'MC')}
    lane = shapely.union_all([l.buffer(HALF + SIDE, cap_style='flat') for a in arms.values() for l in a['i'] + a['o'] + [a['gap'][1]]])
    drive = shapely.union_all([ring, lane, *slip])
    # the shape of the asphalt: the old outline and the lanes, less what no lane needs; every corner round
    old = shapely.union_all([W0['R'], W0['MG'], W0['MC']]).buffer(1.2).buffer(-1.2)
    A = shapely.union_all([drive.intersection(D.buffer(-50)), old.difference(S['off'])])
    A = Polygon(max(polys(A.buffer(16, quad_segs=12).buffer(-16, quad_segs=12)), key=lambda g: g.area).exterior)
    A = Polygon(max(polys(A.buffer(40, quad_segs=16).buffer(-62, quad_segs=16).buffer(22, quad_segs=16)), key=lambda g: g.area).exterior)
    A = A.union(drive.intersection(D.buffer(-50)))
    A = even(Polygon(max(polys(A), key=lambda g: g.area).exterior), D, W0['RC'])
    A = A.union(drive.intersection(D.buffer(-50))).buffer(24, quad_segs=16).buffer(-48, quad_segs=16).buffer(24, quad_segs=16).simplify(0.12)
    rc = smooth(shapely.union_all([W0['RC'].intersection(big), A]), 0.5, 3.0).difference(A)
    rc = shapely.union_all([p for p in polys(rc) if p.area > 40 and p.intersection(W0['RC']).area > 0.6 * p.area])
    both = shapely.union_all([A, rc])
    fill = both.buffer(10, quad_segs=8).buffer(-10, quad_segs=8).difference(both)
    A = shapely.union_all([A, *[g.buffer(0.03) for g in polys(fill) if g.distance(rc) < .1 and g.distance(A) < .1 and g.area > .3]]).difference(rc)
    A = max(polys(A), key=lambda g: g.area)
    rc = shapely.union_all([rc, *[A.intersection(m) for m in S.get('mouths', ())]]).buffer(0.05).buffer(-0.05)       # concrete up to the end of the kerb's curve
    A = A.difference(rc)
    A = max(polys(A), key=lambda g: g.area)
    # what no lane needs between lanes in and lanes out: kerbed where an island or median stands today, painted in front of it
    islands, gores = [], []
    st = shapely.union_all([W0[k] for k in ('MG', 'MC', 'P', 'K')]).buffer(1.2).buffer(-1.2)
    kind = lambda p: max(('MG', 'MC', 'P'), key=lambda k: W0[k].intersection(p).area)
    near = Point(C).buffer(ro - 1.5, quad_segs=48)
    for n, a in arms.items():
        x, y = a['gap']
        gap = shapely.make_valid(Polygon(np.vstack([np.array(x.coords), np.array(y.coords)])))
        gap = max(polys(gap.difference(shapely.union_all([x.buffer(4.5), y.buffer(4.5), near]))), key=lambda g: g.area)
        med = []
        for g in polys(st.intersection(gap.buffer(-0.05))):
            if g.area > 25:
                r = 0.42 * min(10.0, 2 * g.area / g.length)
                med += [p for p in polys(g.buffer(1.0).buffer(-1.0 - r).buffer(r, quad_segs=8).simplify(0.05)) if p.area > 25]
        islands += [(kind(p), p) for p in med]
        long = max(med, key=lambda p: p.length ** 2 / p.area)
        q = np.array(long.exterior.coords)
        nose = shapely.multipoints(q[np.hypot(*(q - C).T) < np.hypot(*(q - C).T).min() + 4])
        hull = shapely.union_all([nose, gap.intersection(near.buffer(5))]).convex_hull
        g = hull if hull.difference(gap.buffer(1.3)).area < 12 else hull.intersection(gap)          # straight sides where the lanes leave room
        g = g.difference(near)
        if g.area < 1.5 * gap.intersection(near.buffer(5)).area:
            g = gap
        m = np.array(nose.centroid.coords[0]) - C
        gores.append((g.difference(shapely.union_all([p.buffer(0.45) for p in med])), m / np.hypot(*m)))
    islands += [('P', g.simplify(0.04)) for g in S.get('strip', ())]        # a side street beside the ring road: a kerbed strip between them, open at its mouth
    free = A.difference(drive)
    for at in S['isle_at']:
        for g in polys(free):
            if g.distance(Point(at)) < 1:
                g = min(polys(g.buffer(-4.0).buffer(3.6, quad_segs=10)), key=lambda q: q.distance(Point(at)))
                g = g.buffer(14).buffer(-16).buffer(2, quad_segs=10).simplify(0.06)
                print('isle', round(g.area))
                islands.append(('P', g))
    return dict(P=P, D=D, A=A, rc=rc, isl=Point(C).buffer(S['r_in'], quad_segs=32), islands=islands, gores=gores, arms=arms, W0=W0, C=C)

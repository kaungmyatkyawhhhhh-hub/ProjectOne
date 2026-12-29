"""The overpass at (36098, 42859), Sule Pagoda Road into Alan Pya Pagoda Road and Gyophyu Road (29 Dec 2026): one deck that
splits in two one-way bridges. Smooth edges, one planted median all the way, a parapet that starts low, lines from the traffic lanes.
    python foot.py <work>"""
import sys
from roundabout import *
from scipy.ndimage import gaussian_filter1d
Z0, ZV, Z1, ZS = 42635.4, 42836.0, 43265.0, 43436.0     # deck ends north, gap between the bridges ends, deck ends south, stop line
RL, RR = np.array([36178.4, 42616.4]), np.array([36234.0, 42602.1])       # the right bridge ends here: left and right parapet
YB = np.array([[236, 186, 32], [28, 28, 30]], float)
PROF = 2.6                                          # parapet over the road (as before)


def edge(poly, z, k, side):
    """x of an edge of the k-th strip of road at height z in the picture"""
    g = poly.intersection(LineString([(35900, z), (36400, z)]))
    s = sorted([p.bounds[::2] for p in shapely.get_parts(g) if p.length > 25])
    return s[k][side] if len(s) > abs(k) - (k < 0) else np.nan


def ribbon(P, kind, ln, side, w, up, lo):
    g = ln.buffer(side * w, single_sided=True, join_style='mitre')
    P.top(kind, g, up, grid=1e6 if ln.length < 1 else 40)
    P.wall(kind, g, up, lo)
    return g


def main(work):
    zz = np.arange(42560.0, 43440.0, 4.0)
    D = Polygon([(36030, Z0), (36106, Z0), (36106, 42760), tuple(RL + (RL - RR) * .35), tuple(RR + (RR - RL) * .3),
                 (36196, 42760), (36170, 42850), (36160, Z1), (36030, Z1)])
    P = Place(['23x27', '23x28'], D)
    road = P.wide['R'].buffer(1.5).buffer(-1.5)
    trunk = zz >= ZV
    L = {}
    for r, w, l, k, p in lanes((36000, 42560, 36260, 43440)):
        i = (p[:, 2] > 42540) & (p[:, 2] < 43470)
        if i.sum() > 3 and ('Sule' in r or 'Alan' in r or 'Gyo' in r):
            q = p[i][:, [0, 2]]
            L[r.split()[0], w, l] = np.interp(zz, *(lambda a: (a[:, 1], a[:, 0]))(q[np.argsort(q[:, 1])]), left=np.nan, right=np.nan)
    ew = np.array([edge(road, z, 0, 0) for z in zz])
    ee = np.array([edge(road, z, -1, 1) for z in zz])
    mw = np.where(trunk, L['Sule', -1, 1] + 5.7, np.array([edge(road, z, 0, 1) for z in zz]))
    me = np.where(trunk, L['Sule', 1, 1] - 5.7, np.array([edge(road, z, 1, 0) for z in zz]))
    mw = np.where(mw > 36115, np.nan, mw)                      # one strip only: that was the far side

    def reach(v):
        """straight on where the edge is not known"""
        i = np.flatnonzero(np.isfinite(v))
        r = np.interp(zz, zz[i], v[i])
        for e, m in ((i[:5], zz < zz[i[0]]), (i[-5:], zz > zz[i[-1]])):
            r[m] = np.polyval(np.polyfit(zz[e], v[e], 1), zz[m])
        return r

    def even(v, s):
        ok = np.isfinite(v)
        v = reach(v)
        t = np.polyfit(zz, v, 1)
        return gaussian_filter1d(v - np.polyval(t, zz), s, mode='nearest') + np.polyval(t, zz)
    deck = zz < Z1 + 2
    f = {}
    for n, v, s in (('ew', ew, 9), ('ee', ee, 14), ('mw', mw, 5), ('me', me, 5)):
        v = np.where((zz < Z0 + 4) & (n in ('ew', 'mw')), np.nan, v)
        v = np.where(((zz < RR[1] + 2) & (n == 'ee')) | ((zz < RL[1] + 2) & (n == 'me')), np.nan, v)
        u = even(v, s)
        w = np.clip(np.minimum(np.abs(zz - Z1), np.abs(zz - (Z0 if n in ('ew', 'mw') else RR[1] if n == 'ee' else RL[1]))) / 50, 0, 1)
        f[n] = w * u + (1 - w) * reach(v)              # the ends stay where the kerbs are
        d = np.abs(f[n] - v)[deck & np.isfinite(v)]
        print(n, 'moved at most', round(np.nanmax(d), 1))
    ln = lambda n, a, b: LineString([(np.interp(z, zz, f[n]), z) for z in sorted({a, *zz[(zz > a) & (zz < b)], b})])
    pg = lambda n, m, a, b: Polygon([*ln(n, a, b).coords, *list(ln(m, a, b).coords)[::-1]])
    full = pg('ew', 'ee', 42560, 43440)
    void = pg('mw', 'me', 42560, ZV)
    void = void.buffer(-5.4).buffer(5.4, quad_segs=10)
    south = full.buffer(-1.5).intersection(shapely.box(35900, Z1 - 0.01, 36400, ZS - 1))
    D2 = shapely.union_all([D, south.buffer(0.02)])
    P2 = Place(['23x27', '23x28'], D2)
    P2.bg = ([], [])
    crumb = Point(36195.3, 42590.3).buffer(6.0)                    # a kerbed crumb in the middle of the junction
    for (d, c, k), T in list(P2.keep.items()):
        if k in ('K', 'P', 'MC'):
            P2.keep[d, c, k] = T[~shapely.contains_xy(crumb, T.mean(1)[:, 0], T.mean(1)[:, 2])]
    P2.top('R', crumb.difference(P2.wide['R'].buffer(-0.05)))
    old_s = P2.wide['K'].union(P2.wide['MG']).buffer(1).buffer(-1).intersection(south)
    m_end = max(p.bounds[3] for p in polys(old_s))
    med = pg('mw', 'me', ZV - 14, m_end).difference(void.buffer(-0.08))
    med = med.buffer(-3).buffer(3, quad_segs=10).union(med.intersection(shapely.box(35900, 42800, 36400, ZV + 14)))
    med = max(polys(med.difference(void.buffer(-0.08))), key=lambda g: g.area).simplify(0.06)
    A = full.simplify(0.05).difference(void).intersection(D2)
    seam = P2.wide['R'].intersection(D2).intersection(LineString([RL + (RL - RR) * .06, RR]).buffer(2.5))
    A = shapely.union_all([A, seam.difference(void)]).buffer(0.03).buffer(-0.03)
    tip = shapely.box(35900, m_end - 24, 36400, 43500)            # the end by the stop line: a half circle
    med = med.difference(tip).union(med.intersection(tip).buffer(-6.6).buffer(6.6, quad_segs=10)).union(med.intersection(shapely.box(35900, m_end - 24.1, 36400, m_end - 12))).buffer(0.02)
    P2.top('R', A.difference(med.buffer(-0.6)), grid=28)
    # median: planted on the solid ramp, paved where the bridge runs over the railway
    P2.top('K', med.difference(med.buffer(-KERB)), UPK, grid=40)
    P2.wall('K', med, UPK, -0.4, skip=void.exterior, step=32)
    core = med.buffer(-KERB + 0.4)
    cut = 43020.0
    P2.top('MC', core.intersection(shapely.box(35900, 42700, 36400, cut)), UPP, grid=40)
    P2.top('MG', core.intersection(shapely.box(35900, cut, 36400, 43500)), UPP, grid=40)
    P2.top('K', core.intersection(shapely.box(35900, cut - 0.6, 36400, cut + 0.6)), UPK, grid=40)
    # parapets
    W_, E_ = ln('ew', Z0, Z1), ln('ee', 42560, Z1)
    k = E_.project(Point(RR))
    E_ = shapely.ops.substring(E_, k, E_.length)
    v = shapely.geometry.polygon.orient(void)
    ringc = np.array(v.exterior.coords)[:-1]
    # the U round the gap: from the left bridge's end, round the south, to the right bridge's end
    lft = [c for c in ln('mw', Z0, ZV - 14).coords]
    rgt = [c for c in ln('me', 42560, ZV - 14).coords]
    rgt = shapely.ops.substring(LineString(rgt), LineString(rgt).project(Point(RL)), 1e9)
    U = LineString([*lft, *[c for c in _arc(v, ZV - 13)], *list(rgt.coords)[::-1]])
    ends = [W_.coords[0], W_.coords[-1], E_.coords[0], E_.coords[-1], U.coords[0], U.coords[-1]]
    ep = shapely.multipoints(ends)

    def up(q):
        t = np.clip(shapely.distance(ep, shapely.points(q)) / 24, 0, 1)
        return 0.95 + (PROF - 0.95) * t * t * (3 - 2 * t)
    flat_H, dent = P2.H, np.array([36174.5, 42617.0])      # the old street lies 1.2 lower in one small spot at RL: the wall runs on level over it
    P2.H = lambda q: np.where(np.hypot(*(np.asarray(q, float).reshape(-1, 2) - RL).T) < 9, np.maximum(flat_H(q), 35.12), flat_H(q))
    for l, s in ((W_, 1), (E_, -1), (U, 1)):
        g = l.buffer(-s * 1.0, single_sided=True, quad_segs=6)
        if g.intersection(A).area > g.area * .5:
            g = l.buffer(s * 1.0, single_sided=True, quad_segs=6)
        g = g.simplify(0.04)
        g = dense(g, ep)
        P2.top('B', g, up, grid=1e6)
        P2.wall('B', g, up, -3.6, step=1e6)
        mid_ = l.offset_curve(0.5 * (1 if g.contains(Point(l.offset_curve(0.5).interpolate(l.length / 2))) else -1))
        rail(P2, mid_, ep, up)
        for q in (l.coords[0], l.coords[-1]):
            hazard(P2, g, Point(q), up, -1.3 if np.hypot(*(np.array(q) - RL)) < 2 else 0.05)
    nose(P2, U, up, void)
    # pavements end in a curve against the parapet, not in the middle of nothing
    def ramp(q):
        d = np.clip(np.hypot(*(np.asarray(q, float).reshape(-1, 2) - dent).T) / 22, 0, 1)
        return np.where(d < 1, 33.95 + (flat_H(q) - 33.95) * d * d * (3 - 2 * d), flat_H(q))
    P2.H = ramp
    for l, at, sgn in ((W_, 1, 1), (E_, 1, -1), (W_, 0, 1), (U, 0, -1), (U, 1, -1), (E_, 0, -1)):
        taper(P2, l, at, A)
    P2.H = flat_H
    bridge(P2, work, A)
    lines(P2, L, zz, f, A, med, void, work)
    P2.save(work)
    boxes(P2, med)
    print({k: (len(P2.old.get(k, ())), sum(map(len, P2.new.get(k, ())))) for k in sorted(set(P2.old) | set(P2.new))})
    return P2


def dense(g, ep):
    """points every 2.5 studs where a parapet starts low (its stripes lie 0.07 over it), every 28 elsewhere"""
    out = []
    c = np.array(shapely.geometry.polygon.orient(g).exterior.coords)
    for a, b in zip(c, c[1:]):
        L = np.hypot(*(b - a))
        s = [0.0]
        while s[-1] < L:
            p = Point(a + (b - a) * s[-1] / L)
            d = p.distance(ep)
            s.append(s[-1] + (2.5 if d < 9 else 6.0 if d < 25 else min(28.0, d - 22)))
        out += [a + (b - a) * x / L for x in s[:-1]]
    return Polygon(out)


def _arc(v, z):
    """the south end of the gap's outline, west to east"""
    c = np.array(shapely.geometry.polygon.orient(v).exterior.coords)[:-1]
    c = c[c[:, 1] > z]
    m = c[:, 0].mean()
    a = np.arctan2(c[:, 0] - m, c[:, 1] - z)
    return c[np.argsort(a)]


from foot_parts import *
if __name__ == '__main__':
    main(sys.argv[1])

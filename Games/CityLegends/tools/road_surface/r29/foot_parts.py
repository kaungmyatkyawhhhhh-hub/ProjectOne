"""Pieces of a bridge end: rail, striped ends, pavement that runs out, old parapets out, lines (foot.py)"""
import json
from roundabout import *
YB = np.array([[236, 186, 32], [28, 28, 30]], float)


def box(P, kind, a, b, w, y0, y1, faces=((0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (6, 7, 1, 0), (1, 7, 5, 3), (0, 2, 4, 6))):
    """a straight bar from a to b (x, z), w wide, from y0 to y1 (each: height at a, at b)"""
    a, b = np.array(a, float), np.array(b, float)
    d = (b - a) / max(np.hypot(*(b - a)), 1e-6)
    n = np.array([-d[1], d[0]]) * w / 2
    c = [np.array([p[0], y, p[1]]) for p, i in ((a - n, 0), (a + n, 0), (b + n, 1), (b - n, 1)) for y in (y0[i], y1[i])]
    m = np.mean(c, 0)
    T = []
    for q in faces:
        for t in ((q[0], q[1], q[2]), (q[0], q[2], q[3])):
            t = np.array([c[i] for i in t])
            T.append(t if np.cross(t[1] - t[0], t[2] - t[0]) @ (t.mean(0) - m) > 0 else t[::-1])
    P.add(kind, T)


# corners: 0 1 = left of a (low, high), 2 3 = right of a, 4 5 = right of b, 6 7 = left of b
SIDES = ((0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (6, 7, 1, 0))
BAR = ((2, 3, 5, 4), (6, 7, 1, 0), (1, 7, 5, 3))           # a rail seen from the road: both sides and the top


def rail(P, l, ep, up):
    """steel rail on the parapet: posts every 16 studs, the bars follow the curve"""
    s = np.arange(0, l.length, 16.0)
    bend = [l.project(Point(c)) for c in l.simplify(0.4).coords]
    s = np.unique(np.round(np.concatenate([s, bend]), 2))
    s = s[np.append(True, np.diff(s) > 0.8)]
    q = np.array([l.interpolate(x).coords[0] for x in s])
    y = P.H(q)
    ok = shapely.distance(ep, shapely.points(q)) > 23
    for i in range(len(q)):
        if ok[i] and abs(s[i] % 16) < 0.01:
            t = y[i] + up(q[i:i + 1])[0]
            box(P, 'BR', q[i] - [0, .15], q[i] + [0, .15], 0.3, (t, t), (t + 0.84,) * 2, SIDES)
        if i + 1 < len(q) and ok[i] and ok[i + 1]:
            a, b = y[i] + PROF_ + 0.82, y[i + 1] + PROF_ + 0.82
            box(P, 'BR', q[i], q[i + 1], 0.3, (a, b), (a + 0.24, b + 0.24), BAR)


PROF_ = 2.6
Z0_, RRZ = 42636.0, 42603.0


def hazard(P, g, p, up, lo=0.05):
    """yellow and black on the first 6 studs of a parapet, 0.06 off its faces"""
    h = g.buffer(0.07, join_style='mitre')
    c = np.array(g.centroid.coords[0])
    for i in range(4):
        r = h.intersection(p.buffer(1.5 * (i + 1) + .2).difference(p.buffer(1.5 * i + .2) if i else Polygon()))
        for q in polys(r.simplify(0.02)):
            solid_bg(P, q, lambda x: up(x) + 0.35, lo, YB[i % 2])          # a small cap: the road dips under one of these ends


def solid_bg(P, g, hi, lo, col):
    P.top('_', g, hi, grid=1e6)
    P.wall('_', g, hi, lo)
    T = np.concatenate(P.new.pop('_'))
    P.bg[0].append(T)
    P.bg[1].append(np.tile(col, (len(T), 3, 1)))


def nose(P, U, up, void):
    """stripes on the round end between the two bridges, seen by who comes from the south"""
    s0 = max(np.arange(0, U.length, 0.5), key=lambda s: U.interpolate(s).y)
    n = 5
    for i in range(-n, n):
        a = shapely.ops.substring(U, s0 + i * 2.2, s0 + (i + 1) * 2.2)
        o = a.simplify(0.06).buffer(0.1, cap_style='flat', join_style='mitre')
        solid_bg(P, o, 2.45, 0.55, YB[i % 2])


def taper(P, l, at, A):
    """the pavement (8 wide) runs out along the outside of the parapet in 34 studs"""
    s = np.linspace(0, 34, 8)
    L = l.length
    pt = np.array([l.interpolate(x if at == 0 else L - x).coords[0] for x in s])
    d = np.gradient(pt, axis=0)
    d /= np.hypot(*d.T)[:, None]
    n = np.stack([-d[:, 1], d[:, 0]], 1)
    if A.contains(Point(pt[4] + n[4] * 3)):
        n = -n
    o = pt[0] - d[0] * 0.6
    ray = P.wide['P'].buffer(0.3).intersection(LineString([o + n[0] * 0.5, o + n[0] * 14]))
    full = max([np.hypot(*(np.array(c) - o)) for c in shapely.get_coordinates(ray)], default=8.4)
    w = 1.0 + (min(full, 9.5) - 1.0) * 0.5 * (1 + np.cos(np.pi * s / 34))
    g = Polygon(np.vstack([pt + n * 0.75, (pt + n * w[:, None])[::-1]])).buffer(0)
    b = pt[0] - d[0] * 9
    g = g.union(Polygon([b + n[0] * 0.95, pt[0] + n[0] * 0.95, pt[0] + n[0] * w[0], b + n[0] * w[0]]).buffer(0.01).intersection(P.D.buffer(1.3)).difference(P.wide['P'].difference(P.D))).buffer(0.05).buffer(-0.05)
    g = max(polys(g), key=lambda p: p.area).simplify(0.12)
    P.top('P', g, UPP, grid=1e6)
    P.wall('P', g, UPP, -4.0, skip=P.D.exterior)
    # a sill 0.07 lower under the joint of old and new pavement and kerb: no slit to see the ground through
    a, b, u = pt[0] - d[0] * 2.2, pt[0] + d[0] * 0.5, n[0]
    P.top('P', Polygon([a - u * 0.05, b - u * 0.05, b + u * (w[0] - 0.4), a + u * (w[0] - 0.4)]), UPP - 0.07, grid=1e6)


def bridge(P, work, A):
    """the old parapets and rails in the region go out of bridge.npz, the new ones and the stripes in"""
    old = dict(np.load(os.path.join(OLD, 'bridge.npz')))
    out = {k: v for k, v in old.items() if any('_' + c in k for c in ('23x27', '23x28', '22x24', '23x24'))}
    D = P.D.buffer(1.5)
    gone = 0
    for c in P.cells:
        for k in ('B', 'BR'):
            T = out.get(f'{k}_{c}')
            if T is None:
                continue
            m = T.mean(1)
            i = shapely.contains_xy(D, m[:, 0], m[:, 2])
            y = np.full(len(T), -1e9)
            y[i] = (T[i][:, :, 1] - P.H(T[i][:, :, [0, 2]].reshape(-1, 2)).reshape(-1, 3)).max(1)
            lo = np.full(len(T), -1e9)
            lo[i] = (T[i][:, :, 1] - P.H(T[i][:, :, [0, 2]].reshape(-1, 2)).reshape(-1, 3)).min(1)
            size = np.ptp(T[:, :, [0, 2]], axis=1).min(1)
            bad = i & ((y > 0.2) | (k == 'BR'))
            low = i & ~bad & (k == 'B') & (lo > -3.9) & (y < -3.1) & (size < 1.3)             # undersides of the old walls
            gone += int(bad.sum() + low.sum())
            out[f'{k}_{c}'] = T[~bad & ~low]
    for k in ('B', 'BR'):
        T = np.concatenate(P.new.pop(k))
        q = np.floor(T.mean(1)[:, [0, 2]] / 1536).astype(int)
        for c in P.cells:
            out[f'{k}_{c}'] = np.concatenate([out.get(f'{k}_{c}', np.zeros((0, 3, 3))), T[(q == list(map(int, c.split('x')))).all(1)]])
        print(k, 'old out', gone, 'new', len(T))
    np.savez(os.path.join(work, 'bridge_foot.npz'), **out)
    np.savez(os.path.join(work, 'bg_foot.npz'), T=np.concatenate(P.bg[0]), C=np.concatenate(P.bg[1]))


def tip(p):
    c = np.array(p.exterior.coords)
    return c[c[:, 1].argmax()]


def lines(P, L, zz, f, A, med, void, work):
    white, yellow = [], []
    at = lambda v, a, b: LineString([(x, z) for x, z in zip(v, zz) if a <= z <= b and np.isfinite(x)])
    ew, ee = f['ew'], f['ee']
    def full(k, br, w):
        """one lane from the branch into the trunk"""
        a, b = L[br, 1, k], L['Sule', w, k]
        v = np.where(np.isfinite(b) & (zz > 42836), b, a)
        ok = np.isfinite(v)
        v = np.interp(zz, zz[ok], v[ok])
        t = np.polyfit(zz, v, 1)
        return gauss(v - np.polyval(t, zz), 4) + np.polyval(t, zz)
    from scipy.ndimage import gaussian_filter1d
    gauss = lambda v, s: gaussian_filter1d(v, s, mode='nearest')
    for br, w in (('Alan', -1), ('Gyophyu', 1)):
        V = [full(k, br, w) for k in (1, 2, 3, 4)]
        for a, b in zip(V, V[1:]):
            m = at((a + b) / 2, 42592 if br == 'Gyophyu' else 42590, 43400 if w < 0 else 43416)
            if w < 0:                                    # solid the last 50 studs before the stop line
                white.append(stripe(at((a + b) / 2, 43372, 43416), W))
                m = at((a + b) / 2, 42590, 43366)
            white += [stripe(d, W) for d in dashes(m, *DASH, start=3.0)]
    for v, s in ((ew, 1.0), (ee, -1.0)):                   # yellow along the parapets
        yellow.append(stripe(at(v + s, Z0_ if s > 0 else RRZ, 43262), YW))
    mm = shapely.union_all([med, void]).buffer(0.1).buffer(-0.1)
    yellow.append(mm.buffer(1.0 + YW / 2).difference(mm.buffer(1.0 - YW / 2)).intersection(shapely.union_all([shapely.box(35900, 42640, 36120, 43500), shapely.box(36110, 42617, 36400, 43500)])))
    inside = A.buffer(-0.3)
    Dp = Polygon([(36030, 42590), (36112, 42590), (36112, 42700), (36150, 42660), (36183, 42585), (36250, 42585), (36170, 42850), (36160, 43436), (36030, 43436)])
    Y = shapely.union_all(yellow).intersection(shapely.union_all([inside, Dp.difference(P.D)])).difference(med.buffer(0.3)).simplify(0.04)
    Y = Y.intersection(Dp)
    X = shapely.union_all(white).intersection(Dp).difference(Y.buffer(0.6)).difference(med.buffer(1.5))
    for d, c, k in list(P.keep):                          # the old lines of the whole stretch go out, arrows at the stop line stay
        if d == 'paint_src' and k != 'LZ':
            z = np.load(os.path.join(OLD, d, c + '.npz'))[k]
            _, cut_ = P.split(z, Dp)
            keep = P.split(np.load(src(OLD, d, c))[k], Dp)[0]
            if k == 'L':
                t = cut_[(cut_.mean(1)[:, 2] > 43396)]
                g = [p for p in polys(flat(t)) if p.area > 1.5 and min(LineString(p.minimum_rotated_rectangle.exterior.coords[i:i + 2]).length for i in (0, 1)) > 0.8]        # arrows and the stop line, no dashes
                t = t[shapely.contains_xy(shapely.union_all(g).buffer(.05), t.mean(1)[:, 0], t.mean(1)[:, 2])]
                # each arrow onto the middle of its own lane (they stood on the old, wrong lane division)
                ar = sorted([p for p in g if p.bounds[2] - p.bounds[0] < 8 and p.centroid.y < 43430], key=lambda p: tip(p)[0])
                mids = sorted((lambda i: L['Sule', -1, i][np.argmin(np.abs(zz - 43410))])(i) for i in (1, 2, 3, 4))
                t = t.copy()
                print('arrows', len(ar), [round(tip(p)[0], 1) for p in ar], np.round(mids, 1))
                move = [(shapely.contains_xy(p.buffer(.06), t.mean(1)[:, 0], t.mean(1)[:, 2]), x - tip(p)[0]) for p, x in zip(ar, mids)] if len(ar) == 4 else []
                for i, dx in move:
                    t[i, :, 0] += dx
                if move:                                 # the outer one was drawn half under the kerb: a copy of the next one
                    a, b = move[0][0], move[1][0]
                    t = np.concatenate([t[~a], t[b] - [mids[1] - mids[0], 0, 0]])
                    t[np.flatnonzero(move[3][0][~a]), :, 0] -= 1.4
                keep = np.concatenate([keep, t[~shapely.contains_xy(med.buffer(.3), t.mean(1)[:, 0], t.mean(1)[:, 2])]])
            P.keep[d, c, k] = keep
    P.paint('LY', shapely.union_all([g for g in polys(Y) if g.area > .3]))
    P.paint('L', shapely.union_all([g for g in polys(X) if g.area > .8]))


def boxes(P, med):
    """small solid boxes for the new median (the driving boxes know nothing of it)"""
    r = []
    b = med.bounds
    for z in np.arange(b[1], b[3], 24.0):
        g = med.intersection(shapely.box(b[0], z, b[2], min(z + 24, b[3])))
        if g.area > 20:
            x0, z0, x1, z1 = g.bounds
            y0, y1 = P.H([[(x0 + x1) / 2, z0], [(x0 + x1) / 2, z1]])
            r.append(dict(x=round((x0 + x1) / 2, 2), z=round((z0 + z1) / 2, 2), y=round((y0 + y1) / 2 + 0.53 - 0.5, 2), sx=round(g.area / (z1 - z0), 2), sy=1, sz=round(float(np.hypot(z1 - z0, y1 - y0)), 2),
                          pitch=round(float(np.degrees(np.arctan2(y0 - y1, z1 - z0))), 3)))
    json.dump(r, open(os.path.join(ROOT, 'build', 'roads29', 'boxes_foot.json'), 'w'))
    print('median boxes', len(r))

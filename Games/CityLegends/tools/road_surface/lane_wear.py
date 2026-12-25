"""Used lanes on the main roads: two polished wheel tracks and an oil-drip stripe per lane (26 Dec 2026).

Owner: the streets "clean, but used". One thin see-through strip per PAINTED lane, one mesh per road cell (kind W: becomes
RMeshW), one texture (lane_wear.png) for all of them. Nothing else: no litter, cracks, patches or plates.

    python lane_wear.py mesh <work dir>          -> imports/sync/wear/wear_<n>.glb, <work dir>/km.json, why.npz
    python lane_wear.py picture                  -> imports/sync/wear/lane_wear.png
    python lane_wear.py check <work dir>         -> overlaps, heights, triangles, from the .glb files only
    python lane_wear.py look <work dir> <out dir> [x,z ...]   -> top-down pictures (road, paint, wear)
Into the place: LaneWear.luau. <work dir> also keeps a cache of the road meshes (~400 MB, safe to delete).

Where the strips go
  * the middle of each PAINTED lane (roads05_paint.lane_lines, the same offsets the lines were laid with). The game's
    traffic lanes (src/shared/YangonLanes1to1_*.lua) say WHICH lanes are driven: a painted lane needs one inside it, the
    same way, at the same height. They are not the middle themselves: where a road narrows, traffic keeps its full lane count
    squeezed, 30 % of it runs more than 2 studs beside the painted lane's middle (a wheel track on a white line).
  * flyovers: the same, from the deck's own lines. Lanes under MIN_W are left out. Roundabouts: the ring lanes. Turns through a junction: none.
  * where two strips would lie on each other (merges, crossings) the smaller road's strip fades out before it.
Heights: HEIGHT over the built road (rsurf meshes, the ones in the place). The paint lies 0.08 over it (0.055-0.107), and
  zebras, arrows and stop lines lie under the strips, so 0.06 would flicker with them: the strips run over the paint,
  0.09 above it (and dull it a little, as tyres do).
Pictures: 5 columns in U (COLS), V = along the lane, 24 studs a repeat. Fades and changes are columns too (a
  SurfaceAppearance ignores vertex alpha): each is used only between V0 and V1, where its two ends are flat, so they join.
"""
import collections, glob, itertools, json, math, os, re, sys, time
from multiprocessing import Pool
import numpy as np
import shapely
from scipy.spatial import cKDTree

os.environ.setdefault('YANGON_SCALE', '1to1')
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, 'tools', 'yangon', 'city'))
import glb_join, road_pack

NET = os.path.join(ROOT, 'build', 'city_1to1', 'roads05_P1_P2_P3_P4_P5_P6_P7_P8_P9_P10_P11_P12')
SURF = os.path.join(ROOT, 'build', 'road_split24b', 'glb')   # R RC RA RU as in the place (world = -x, y, -z + centre)
CLEAN = os.path.join(ROOT, 'build', 'road_clean', 'npz')     # K P L LY LZ as in the place
LANES = os.path.join(ROOT, 'src', 'shared', 'YangonLanes1to1_%d.lua')
OUT = os.path.join(ROOT, 'imports', 'sync', 'wear')
CELL = 1536.0

HALF = 3.75          # half a strip
HEIGHT = 0.17        # over the road
TOL = 0.03           # a strip may be this far off HEIGHT
TOL_XZ = 0.2         # and its middle this far off the lane's
MIN_W, MAX_W = 7.5, 20.0
STEP = 0.1           # a road less even than this across a strip is no lane (two roads' faces beside each other)
DS = 3.0             # one station every 3 studs; 24 studs = one repeat of the picture
OFFS = np.array([-3.5, -1.75, 0.0, 1.75, 3.5])   # where the road is measured across a strip (the picture is empty past 3.5)
FADE = 6             # stations in a fade or a change
MIN_RUN = 24         # stations: a shorter strip is left out
QUEUE = 25           # stations of heavy wear before a stop line or a junction (75 studs = 25 m)
V0, V1 = 0.125, 0.875
PLAZA_STRAIGHT = True    # lanes in front of Myanmar Plaza straight (owner, 27 Nov); False = beside the bent lines of road_clean.py's cell 22x17
COLS = dict(N=0, H=1, NH=2, N0=3, H0=4)   # normal, heavy, normal -> heavy, normal -> nothing, heavy -> nothing
PROCS = 8


# ------------------------------------------------------------------------------------------------ lanes
def chaikin(P, it=2):
    """the paint's own smoothing (roads05_paint.smooth), for any number of columns"""
    for _ in range(it):
        if len(P) < 3:
            break
        a, b = P[:-1], P[1:]
        P = np.concatenate([P[:1], np.stack([0.75 * a + 0.25 * b, 0.25 * a + 0.75 * b], 1).reshape(-1, P.shape[1]), P[-1:]])
    return P


def driven_line(P):
    """stations of a lane without its sudden sideways steps (a lane middle jumps where a road's width changes, most of
    all inside junctions, where nothing is painted): cars drift over about 40 studs. Moves a lane 0.4 in a bend of
    radius 100, nothing where it is straight"""
    for _ in range(2):
        q = np.pad(P[:, :2], [(3, 3), (0, 0)], mode='reflect', reflect_type='odd')
        P[:, :2] = np.lib.stride_tricks.sliding_window_view(q, 7, axis=0).mean(-1)
    return P


def resample(P, closed=False):
    """points every DS along P (x, z, ...); a closed lane gets a whole number of picture repeats"""
    L = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(P[:, :2], axis=0).T))])
    n = max(1, int(round(L[-1] / 24))) * 8 if closed else int(L[-1] // DS)
    if n < 1:
        return P[:0]
    t = np.linspace(0, L[-1] if closed else n * DS, n + 1)
    return np.stack([np.interp(t, L, P[:, k]) for k in range(P.shape[1])], 1)


def straighten(road, X, q, sg, k):
    """the stretch in front of Myanmar Plaza where the paint was laid straight (paint_straight.STRAIGHT): lane k from the
    centre line (0 first) runs in the middle between those straight lines, and eases back over 5 samples past them"""
    from paint_straight import STRAIGHT, _frame
    for s in STRAIGHT if PLAZA_STRAIGHT else ():
        if s['road'] != road:
            continue
        a, u, n = _frame(s)
        v = X[:, :2] - a
        lat, lon = v @ n, v @ u
        m = (X[:, 1] > s['z'][0]) & (X[:, 1] < s['z'][1]) & (np.abs(lat) < s['maxlat']) & (np.abs(lon) < 900)
        if not m.any():
            continue
        c0, c1 = sorted(s['centre'])
        if (q[m, 3:5] @ u * sg).mean() > 0:
            L = [c1] + sorted(x for x in s['lane'] if x > c1)
        else:
            L = [c0] + sorted((x for x in s['lane'] if x < c0), reverse=True)
        mid = [(p + r) / 2 for p, r in zip(L, L[1:])] + [L[-1] + (6.5 if L[0] == c1 else -5.0)]
        if k >= len(mid):
            continue
        ins = np.flatnonzero(m)
        near = ins[np.argmin(np.abs(np.arange(len(X))[:, None] - ins[None]), 1)]
        d = (mid[k] - lat)[near] * np.clip(1 - np.abs(np.arange(len(X)) - near) / 5, 0, 1)
        X[:, :2] += np.nan_to_num(d)[:, None] * n
    return X


def painted():
    """painted lanes of every main road and flyover: dicts road (names), rank, P (x, z, width, height) in the driving
    direction; km too narrow"""
    import roads05_paint as rp
    d = json.load(open(os.path.join(NET, 'roads.json'), encoding='utf-8'))
    cut = {k: set(v) for k, v in d['cut'].items()}
    out, km = [], collections.Counter()

    def add(r, q, lo, hi, sg, k, fold):
        w, m = np.abs(hi - lo), (hi + lo) / 2
        ok = ~np.isnan(w)
        km['painted'] += ok.sum() * 8 / 3000
        km['too narrow'] += (ok & (w < MIN_W)).sum() * 8 / 3000
        ok &= (w >= MIN_W) & (w <= MAX_W) & ~fold
        X = straighten(r['name'], np.stack([q[:, 0] - q[:, 4] * m, q[:, 2] + q[:, 3] * m, w, q[:, 1]], 1), q, sg, k)
        for i, j in rp.runs(list(ok)):
            if j - i >= 2:
                out.append(dict(road={r['name']}, rank=r['rank'], P=X[i:j + 1] if sg > 0 else X[i:j + 1][::-1], closed=False))
    for r in d['roads']:
        if r['kind'] not in ('route', 'side'):
            continue
        s, c = r['s'], cut.get(r['name'], set())
        bad = set(rp.folds(s))
        for a, b in rp.runs([i not in c for i in range(len(s))]):
            if b - a < 2:
                continue
            idx, sides = rp.lane_lines(s, a, b, bool(r.get('oneway')))
            q = np.array([s[i][:5] for i in idx], float)
            fold = np.array([i in bad for i in idx])
            for sg, (inner, outer, nn, lines) in sides.items():
                B = [inner] + list(lines)
                for k in range(len(B)):
                    lo = B[k]
                    hi = np.where(np.isnan(B[k + 1]), outer, B[k + 1]) if k + 1 < len(B) else outer
                    add(r, q, lo, hi, sg, k, fold)
    # flyovers: the paint lays a centre line and one lane line a side, a lane's width out; the lanes past it are as wide
    R = {r['name']: r for r in d['roads']}
    for k in d['decks']:
        r = R[k['of']]
        if r['kind'] in ('route', 'side'):
            q = np.array([p[:12] for p in k['s']], float)
            fold = np.array([i in set(rp.folds(k['s'])) for i in range(len(q))])
            for sg, half in ((1, q[:, 7]), (-1, q[:, 6])):
                for n in range(int((half / q[:, 10]).max() + 0.05)):
                    hi = np.where((n + 1) * q[:, 10] <= half + 0.5, (n + 1) * q[:, 10], np.nan)
                    add(r, q, sg * n * q[:, 10], sg * hi, sg, n, fold)
    # a lane that runs on (onto its flyover, into the next road) is one lane
    S = np.array([l['P'][0] for l in out])
    tree = cKDTree(S[:, [0, 1, 3]] * (1, 1, 6))
    way = lambda P, a, b: (P[b, :2] - P[a, :2]) / max(np.hypot(*(P[b, :2] - P[a, :2])), 1e-9)
    SD = np.array([way(l['P'], 0, 2) for l in out])
    want = {}
    for i, l in enumerate(out):
        e, f = l['P'][-1], way(l['P'], -3, -1)
        best = None
        for j in tree.query_ball_point(e[[0, 1, 3]] * (1, 1, 6), 20):
            v = S[j, :2] - e[:2]
            if j != i and SD[j] @ f > 0.95 and abs(v[0] * f[1] - v[1] * f[0]) < 3 and v @ f > -9:
                c = abs(v[0] * f[1] - v[1] * f[0]) * 3 + np.hypot(*v)
                if best is None or c < best[0]:
                    best = (c, j)
        if best and best < want.get(best[1], (1e9,)):
            want[best[1]] = (best[0], i)
    after = {i: j for j, (_, i) in want.items()}
    joined, done = [], set()
    for i in [i for i in range(len(out)) if i not in want] + list(range(len(out))):      # (whole loops last)
        if i in done:
            continue
        l, P = out[i], out[i]['P']
        done.add(i)
        while i in after and after[i] not in done:
            i = after[i]
            done.add(i)
            f = way(P, -3, -1)
            while len(P) > 3 and (out[i]['P'][0, :2] - P[-1, :2]) @ f < 3:
                P = P[:-1]
            P = np.concatenate([P, out[i]['P']])
            l['road'] |= out[i]['road']
            l['rank'] = min(l['rank'], out[i]['rank'])
        if len(P) >= 6:
            joined.append(dict(l, P=chaikin(P)))
    km['lanes joined to the next'] = len(out) - len(joined)
    return joined, km


def traffic():
    """the game's lanes: [(road, closed, points x y z)] and the links between them"""
    pat = re.compile(r'\{ road = "((?:[^"\\]|\\.)*)", way = -?\d+, lane = \d+, kind = "\w+", closed = (\w+)[^{]*?pts = \{ ([^}]*) \} \}')
    link = re.compile(r'^\s*\{ (\d+), (\d+), (\d+), (\d+) \},\s*$', re.M)
    T, K = [], []
    for k in range(1, 1000):
        if not os.path.exists(LANES % k):
            break
        t = open(LANES % k, encoding='utf-8').read()
        m = pat.findall(t)
        assert len(m) == len(re.findall(r'\{ road = ', t)), k
        T += [(a, b == 'true', np.array(c.split(','), float).reshape(-1, 3)) for a, b, c in m]
        K += [tuple(map(int, x)) for x in link.findall(t)]
    return T, K


def stop_points(T, K):
    """traffic lane ends where cars wait: every end that doesn't simply run on into the next road"""
    out = []
    on = collections.defaultdict(list)
    for a, ka, b, kb in K:
        on[a - 1].append((ka, b - 1, kb))
    for i, (_, closed, P) in enumerate(T):
        if closed:
            continue
        d = P[-1] - P[-2]
        d = d[[0, 2]] / max(np.hypot(d[0], d[2]), 1e-9)
        run_on = False
        for ka, b, kb in on[i]:
            Q = T[b][2]
            if ka >= len(P) and kb == 1:
                v, e = Q[0] - P[-1], Q[1] - Q[0]
                if np.hypot(v[0], v[2]) < 20 and (e[0] * d[0] + e[2] * d[1]) > 0.9 * np.hypot(e[0], e[2]):
                    run_on = True
        if not run_on and on[i]:
            out.append((*P[-1], *d))
    return np.array(out)


# ------------------------------------------------------------------------------------------------ road surface
def _read(f):
    num = lambda s: -int(s[1:]) / 100 if s[0] == 'n' else int(s) / 100
    j, b = glb_join.read(f)
    out = []
    for m in j['meshes']:
        kind, cid, *box = m['name'].split('_')
        p = m['primitives'][0]
        out.append((kind, re.sub(r's\d+$', '', cid), acc(j, b, p['attributes']['POSITION'], 3).astype(float) * [-1, 1, -1] + [num(c) for c in box[:3]],
                    acc(j, b, p['indices'], 1).reshape(-1, 3).astype(int), acc(j, b, p['attributes']['TEXCOORD_0'], 2).astype(float)))
    return out


def acc(j, b, i, n):
    a = j['accessors'][i]
    v = j['bufferViews'][a['bufferView']]
    ty = {5126: '<f4', 5123: '<u2', 5125: '<u4', 5121: 'u1'}[a['componentType']]
    return np.frombuffer(b, ty, a['count'] * n, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, n)


def ups(T, steep=0.5):
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    L = np.linalg.norm(n, axis=1)
    return T[(n[:, 1] > steep * L) & (L > 1e-6)]


def lift(tri, xz):
    n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    return tri[:, 0, 1] - (n[:, 0] * (xz[:, 0] - tri[:, 0, 0]) + n[:, 2] * (xz[:, 1] - tri[:, 0, 2])) / n[:, 1]


def surfaces(work):
    """<work>/surf/<cell>.npz: road = up faces of the road meshes (kind of each), high = kerb and pavement tops"""
    d = os.path.join(work, 'surf')
    if os.path.isdir(d):
        return d
    by = collections.defaultdict(list)
    with Pool(PROCS) as pool:
        for ms in pool.imap_unordered(_read, sorted(glob.glob(os.path.join(SURF, '*.glb')))):
            for kind, cell, P, I, _ in ms:
                T = ups(P[I], 0.95)      # (without the steep slivers at the slabs' edges)
                by[cell].append((T, np.full(len(T), {'R': 0, 'RA': 1, 'RC': 2, 'RU': 3}[kind], np.uint8)))
    os.makedirs(d + '_')
    for cell, L in by.items():
        f = os.path.join(CLEAN, cell + '.npz')
        z = np.load(f) if os.path.exists(f) else {}
        H = [ups(z[k]) for k in ('K', 'P') if k in z and len(z[k])]
        np.savez(os.path.join(d + '_', cell + '.npz'), road=np.concatenate([t for t, _ in L]).astype('f8'), kind=np.concatenate([k for _, k in L]),
                 high=np.concatenate(H) if H else np.zeros((0, 3, 3)))
    os.rename(d + '_', d)
    return d


def around(d, cell, key, lo, hi):
    """triangles of a cell and its 8 neighbours that touch the box lo..hi (x, z)"""
    i, j = map(int, cell)
    out, kinds = [np.zeros((0, 3, 3))], [np.zeros(0, np.uint8)]
    for a in (-1, 0, 1):
        for b in (-1, 0, 1):
            f = os.path.join(d, '%dx%d.npz' % (i + a, j + b))
            if os.path.exists(f):
                z = np.load(f)
                T = z[key]
                m = (T[:, :, 0].max(1) >= lo[0]) & (T[:, :, 0].min(1) <= hi[0]) & (T[:, :, 2].max(1) >= lo[1]) & (T[:, :, 2].min(1) <= hi[1])
                out.append(T[m])
                kinds.append(z['kind'][m] if key == 'road' else np.zeros(m.sum(), np.uint8))
    return np.concatenate(out), np.concatenate(kinds)


def _probe(job):
    """road height under points (n, 2) near heights ref -> y (nan = no road, inf = something else lies on it), kind"""
    d, cell, X, ref = job
    lo, hi = X.min(0) - 1, X.max(0) + 1
    T, K = around(d, cell, 'road', lo, hi)
    y, kind = np.full(len(X), np.nan), np.full(len(X), 9, np.uint8)
    if not len(T):
        return y, kind
    pts = shapely.points(X)
    i, t = shapely.STRtree(shapely.polygons(T[:, :, [0, 2]])).query(pts, predicate='intersects')
    h = lift(T[t], X[i])
    e = np.abs(h - ref[i])
    ok = e < 4
    i, t, h, e = i[ok], t[ok], h[ok], e[ok]
    score = np.where(e < 1.5, 100 + h - ref[i], -e)      # the highest face near the lane's height, else the nearest one
    o = np.lexsort((score, i))
    last = np.flatnonzero(np.diff(np.append(i[o], -1)))
    y[i[o][last]], kind[i[o][last]] = h[o][last], K[t[o][last]]
    under = h > y[i] + 0.12                                # another road's face lies over it: nobody sees this one
    y[i[under]] = np.inf
    H, _ = around(d, cell, 'high', lo, hi)
    if len(H):
        i, t = shapely.STRtree(shapely.polygons(H[:, :, [0, 2]])).query(pts, predicate='intersects')
        over = lift(H[t], X[i]) - y[i]
        y[i[(over > 0.15) & (over < 4)]] = np.inf
    return y, kind


def heights(pool, d, X, ref):
    c = np.floor(X / CELL).astype(int)
    key, inv = np.unique(c, axis=0, return_inverse=True)
    o = np.argsort(inv.reshape(-1), kind='stable')
    parts = np.split(o, np.flatnonzero(np.diff(inv.reshape(-1)[o])) + 1)
    y, kind = np.empty(len(X)), np.empty(len(X), np.uint8)
    for p, (a, b) in zip(parts, pool.imap(_probe, [(d, key[k], X[p], ref[p]) for k, p in enumerate(parts)])):
        y[p], kind[p] = a, b
    return y, kind


# ------------------------------------------------------------------------------------------------ strips
def frames(P, closed):
    """unit direction at every station"""
    if closed:
        d = np.roll(P[:-1], -1, 0) - np.roll(P[:-1], 1, 0)
        d = np.concatenate([d, d[:1]])
    else:
        d = np.gradient(P, axis=0) if len(P) > 1 else np.ones_like(P)
    return d / np.maximum(np.hypot(*d.T), 1e-9)[:, None]


def rects_meet(ca, da, cb, db, hl, hw):
    """do two rectangles (centres, directions, half length and width) touch: separating axes, for arrays of pairs"""
    v = cb - ca
    ok = np.ones(len(ca), bool)
    for ax in (da, np.stack([-da[:, 1], da[:, 0]], 1), db, np.stack([-db[:, 1], db[:, 0]], 1)):
        r = sum(hl * np.abs((d * ax).sum(1)) + hw * np.abs(-d[:, 1] * ax[:, 0] + d[:, 0] * ax[:, 1]) for d in (da, db))
        ok &= np.abs((v * ax).sum(1)) < r
    return ok


def cross(Y):
    """the straight cross line that fits the road best (a crown is shared out over and under): middle, slope"""
    s = (Y * OFFS).sum(1) / (OFFS * OFFS).sum()
    r = Y - s[:, None] * OFFS
    return (r.max(1) + r.min(1)) / 2, s


def runs_of(ok):
    """[first, last] station of every unbroken stretch"""
    e = np.flatnonzero(np.diff(np.concatenate([[0], ok.astype(int), [0]])))
    return [(a, b - 1) for a, b in zip(e[::2], e[1::2])]


def plan(n, heavy):
    """stations 0..n and heavy stations -> pieces (first, last, column, v at first, v at last)"""
    h = np.zeros(n, bool)
    for a, b in heavy:
        h[max(0, a):max(0, min(n, b))] = True
    for want, need in ((False, 2 * FADE + 4), (True, FADE + 4)):      # no short stretches between two changes
        for a, b in runs_of(h == want):
            if b - a + 1 < need:
                h[a:b + 1] = not want
    if h[:FADE + 4].any():
        h[:FADE + 4] = True
    if h[n - FADE - 4:].any():
        h[n - FADE - 4:] = True
    z = [(a, b + 1, 'H') for a, b in runs_of(h)] + [(a, b + 1, 'N') for a, b in runs_of(~h)]
    z.sort()
    out = [(0, FADE, z[0][2] + '0', V1, V0)]
    at, v = FADE, V0
    for k, (a, b, c) in enumerate(z):
        nxt = z[k + 1][2] if k + 1 < len(z) else None
        end = b - FADE if nxt is None or c == 'N' else b          # a change always lies in the normal stretch
        ve = V1 if nxt and c == 'H' else V0
        m = round((end - at) / 8 - ((ve - v) % 1))
        out.append((at, end, c, v, v + (ve - v) % 1 + max(m, 0 if (ve - v) % 1 else 1)))
        at = end
        if nxt is None:
            out.append((at, at + FADE, c + '0', V0, V1))
        elif c == 'N':
            out.append((at, at + FADE, 'NH', V0, V1))
            at, v = at + FADE, V1
        else:
            out.append((at, at + FADE, 'NH', V1, V0))
            at, v = at + FADE, V0
    return [p for p in out if p[1] > p[0]]


def envelope(Y):
    """the road a strip follows: the road itself where it is even; where it is built of slabs with steps of 0.05-0.3 (Strand
    Road) a smooth surface over the slabs, never under one -> heights at OFFS, how much higher a strip may float there"""
    w = 3
    pad = lambda a, **k: np.pad(a, [(w, w)] + [(0, 0)] * (a.ndim - 1), **k)
    win = lambda a: np.lib.stride_tricks.sliding_window_view(a, 2 * w + 1, axis=0)
    x = np.stack([Y.mean(1), (Y * OFFS).sum(1) / (OFFS * OFFS).sum()], 1)
    x = win(pad(x, mode='reflect', reflect_type='odd')).mean(-1)
    Z = x[:, :1] + x[:, 1:] * OFFS
    R = Y - Z
    up = win(pad(np.maximum(R.max(1), 0), mode='edge')).max(-1)
    Z = Z + win(pad(up, mode='edge')).mean(-1)[:, None]
    rough = win(pad(np.abs(R).max(1), mode='edge')).max(-1) > 0.05
    return np.where(rough[:, None], Z, Y), np.where(rough, 0.08, 0.0)


def fits(C, Y, E, up, i, j):
    """one quad from station i to j: None, or its diagonal (0 / 1). Y = road at OFFS, E = strip edges (left, right) without HEIGHT"""
    c = C[i:j + 1]
    d = c[-1] - c[0]
    L = math.hypot(*d)
    if L < 1e-6:
        return None
    v = c - c[0]
    if np.abs(v[:, 0] * d[1] - v[:, 1] * d[0]).max() > TOL_XZ * L:
        return None
    t = ((v @ d) / (L * L))[:, None]
    u = (OFFS + HALF) / (2 * HALF)
    (a, b), (e, f) = E[i], E[j]      # left, right at i; left, right at j
    best = None
    for k, y in enumerate((np.where(u >= t, a + u * (b - a) + t * (f - b), a + t * (e - a) + u * (f - e)),
                           np.where(u + t <= 1, a + u * (b - a) + t * (e - a), f + (1 - u) * (e - f) + (1 - t) * (b - f)))):
        r = y - Y[i:j + 1]
        r = max(-r.min(), (r.max(1) - up[i:j + 1]).max())
        if r <= TOL and (best is None or r < best[0]):
            best = (r, k)
    return None if best is None else best[1]


def _strip(job):
    """one unbroken strip -> quads: cell, corners (left i, right i, right j, left j), uvs, diagonal"""
    C, D, Y, pieces, flip = job
    Y, up = envelope(Y)
    m, s = cross(Y)
    E = np.stack([m - s * HALF, m + s * HALF], 1)
    N = np.stack([-D[:, 1], D[:, 0]], 1)          # right of the way driven
    V = np.stack([np.stack([C[:, 0] + g * HALF * N[:, 0], E[:, k] + HEIGHT, C[:, 1] + g * HALF * N[:, 1]], 1) for k, g in enumerate((-1, 1))], 1)
    cell = np.floor((C[:-1] + C[1:]) / 2 / CELL).astype(int)
    out, tight = [], 0
    for a, b, col, va, vb in pieces:
        i = a
        cuts = [k for k in range(a + 1, b) if (cell[k] != cell[k - 1]).any()] + [b]
        for stop in cuts:
            while i < stop:
                lo, step, dia = i + 1, 2, fits(C, Y, E, up, i, i + 1)
                if dia is None:
                    dia, tight = 0, tight + 1
                else:
                    hi = None
                    while lo < stop:                     # double the length while it fits, then halve the gap
                        j = min(stop, i + step)
                        k = fits(C, Y, E, up, i, j)
                        if k is None:
                            hi = j
                            break
                        lo, dia, step = j, k, step * 2
                    while hi is not None and hi - lo > 1:
                        j = (lo + hi) // 2
                        k = fits(C, Y, E, up, i, j)
                        if k is None:
                            hi = j
                        else:
                            lo, dia = j, k
                u0 = (COLS[col] + 0.02) / 5
                u1 = (COLS[col] + 0.98) / 5
                if flip:
                    u0, u1 = u1, u0
                v0, v1 = (va + (vb - va) * (k - a) / (b - a) for k in (i, lo))
                out.append((tuple(cell[i]), (V[i, 0], V[i, 1], V[lo, 1], V[lo, 0]), ((u0, v0), (u1, v0), (u1, v1), (u0, v1)), dia))
                i = lo
    return out, tight


def mesh(work):
    t0 = time.time()
    os.makedirs(work, exist_ok=True)
    d = surfaces(work)
    lanes, km = painted()
    T, K = traffic()
    km['game lanes'] = sum(np.hypot(*np.diff(p[:, [0, 2]], axis=0).T).sum() for _, _, p in T) / 3000
    # the ring lanes come from the game's lanes (the paint has no lane list for them)
    for road, closed, p in T:
        if closed:
            q = np.concatenate([p, p[:1]])[:, [0, 2]]
            lanes.append(dict(road={road}, rank=-1, P=np.concatenate([chaikin(q), np.full((len(chaikin(q)), 1), 12.0), np.full((len(chaikin(q)), 1), p[:, 1].mean())], 1), closed=True))
            lanes[-1]['P'][-1] = lanes[-1]['P'][0]
    for l in lanes:
        l['P'] = resample(l['P'], l['closed'])
    lanes = [l for l in lanes if len(l['P']) > MIN_RUN]
    for l in lanes:
        if not l['closed']:
            l['P'] = driven_line(l['P'])
    lanes = sorted(lanes, key=lambda l: (l['rank'], -len(l['P'])))
    n = np.array([len(l['P']) for l in lanes])
    first = np.concatenate([[0], np.cumsum(n)])
    lane = np.repeat(np.arange(len(lanes)), n)
    A = np.concatenate([l['P'] for l in lanes])
    C, W = A[:, :2], A[:, 2]
    D = np.concatenate([frames(l['P'][:, :2], l['closed']) for l in lanes])
    print('lanes', len(lanes), 'stations', len(C), 'km', round(len(C) * DS / 3000), round(time.time() - t0), 's', flush=True)

    # 1. driven: a game lane inside this painted lane, the same way; it also tells the height (decks)
    G = []
    for _, closed, p in T:
        q = np.concatenate([p, p[:1]]) if closed else p
        e = np.diff(q, axis=0)
        L = np.hypot(e[:, 0], e[:, 2])
        for f in np.arange(8) / 8:
            G.append(np.concatenate([q[:-1] + e * f, e[:, [0, 2]] / np.maximum(L, 1e-9)[:, None]], 1))
    G = np.concatenate(G)
    dd, ii = cKDTree(G[:, [0, 2]]).query(C, k=24, distance_upper_bound=12)
    ii = np.where(np.isfinite(dd), ii, 0)
    v = G[ii][:, :, [0, 2]] - C[:, None]
    lat = np.abs(v[:, :, 0] * -D[:, None, 1] + v[:, :, 1] * D[:, None, 0])
    lon = np.abs((v * D[:, None]).sum(2))
    good = np.isfinite(dd) & (lat <= W[:, None] / 2 + 0.3) & (lon < 5) & ((G[ii][:, :, 3:] * D[:, None]).sum(2) > 0.85)
    pick = np.argmin(np.where(good, dd, np.inf), 1)
    driven = good[np.arange(len(C)), pick]
    ref = G[ii[np.arange(len(C)), pick], 1]
    km['wide enough'] = len(C) * DS / 3000
    km['driven'] = driven.sum() * DS / 3000

    # 2. the built road under it
    N = np.stack([-D[:, 1], D[:, 0]], 1)
    X = (C[:, None] + OFFS[None, :, None] * N[:, None]).reshape(-1, 2)
    m = np.repeat(driven, len(OFFS))
    y, kind = np.full(len(X), np.nan), np.full(len(X), 9, np.uint8)
    with Pool(PROCS) as pool:
        y[m], kind[m] = heights(pool, d, X[m], np.repeat(ref, len(OFFS))[m])
    Y, kind = y.reshape(-1, len(OFFS)), kind.reshape(-1, len(OFFS))
    same = lane[1:] == lane[:-1]
    # one place far off its neighbours along the lane (a sliver at a slab's edge, a face of the old road below): a hole
    m = np.flatnonzero((lane[4:] == lane[:-4]) & driven[2:-2]) + 2
    y5 = np.stack([Y[m + g] for g in range(-2, 3)])
    y5 = np.where(np.isfinite(y5), y5, np.nan)
    with np.errstate(all='ignore'):
        import warnings
        warnings.simplefilter('ignore', RuntimeWarning)       # (five holes in a row have no middle value)
        Y[m] = np.where(np.isfinite(Y[m]) & (np.abs(Y[m] - np.nanmedian(y5, 0)) > 0.3), np.nan, Y[m])
    # holes up to 2 stations long in the road mesh: the strip runs on over them
    hole = np.isnan(Y) & driven[:, None]
    idx = np.arange(len(Y))
    for c in range(len(OFFS)):
        for i, j in runs_of(hole[:, c]):
            if j - i < 2 and i > 0 and j + 1 < len(Y) and lane[i - 1] == lane[j + 1] and np.isfinite(Y[[i - 1, j + 1], c]).all():
                Y[i:j + 1, c] = np.interp(idx[i:j + 1], [i - 1, j + 1], Y[[i - 1, j + 1], c])
                km['holes bridged (places)'] += 1
    why = np.zeros(len(C), np.uint8)                       # why a station has no strip (the first reason counts)
    say = lambda m, k: why.__setitem__(m & (why == 0), k)
    say(~driven, 1)
    say(np.isinf(Y).any(1), 2)
    Y[np.isinf(Y)] = np.nan
    say(np.isnan(Y).any(1), 3)
    ok = why == 0
    fit = cross(Y)
    ok &= np.abs(np.where(ok[:, None], Y - fit[0][:, None] - fit[1][:, None] * OFFS, 0)).max(1) < STEP   # a step across the strip
    jump = same & ok[1:] & ok[:-1] & (np.abs(np.diff(Y, axis=0)) > 0.25 * DS).any(1)
    turn = same & ((D[1:] * D[:-1]).sum(1) < math.cos(DS / (HALF + 1.5)))    # tighter than a strip can bend
    for j in (jump, turn):
        ok[1:][j] = ok[:-1][j] = False
    # a slab's edge under 1 to 3 stations is a step of a few hundredths, not the end of the lane
    even = why == 0
    for i, j in runs_of(even & ~ok):
        if j - i < 3 and i > 0 and j + 1 < len(Y) and lane[i - 1] == lane[j + 1] and ok[i - 1] and ok[j + 1] and not turn[i - 1:j + 1].any():
            t = np.linspace(0, 1, j - i + 3)[1:-1, None]
            z = Y[i - 1] * (1 - t) + Y[j + 1] * t
            if np.abs(Y[i:j + 1] - z).max() < 0.35:
                ok[i:j + 1] = True
    say(~ok, 4)
    km['on the road'] = ok.sum() * DS / 3000
    print('driven %.0f km, on the road %.0f km' % (km['driven'], km['on the road']), round(time.time() - t0), 's', flush=True)

    # 3. strips never lie on each other: the bigger road's stays
    pr = cKDTree(np.concatenate([C, ref[:, None] * 2.5], 1)[ok]).query_pairs(9.0, output_type='ndarray')
    pr = np.flatnonzero(ok)[pr]
    far = (lane[pr[:, 0]] != lane[pr[:, 1]]) | (np.abs(pr[:, 0] - pr[:, 1]) * DS > 24)
    cl = np.array([l['closed'] for l in lanes])
    ring = (lane[pr[:, 0]] == lane[pr[:, 1]]) & cl[lane[pr[:, 0]]]
    pr = np.sort(pr[far & ~ring], 1)
    pr = pr[rects_meet(C[pr[:, 0]], D[pr[:, 0]], C[pr[:, 1]], D[pr[:, 1]], DS / 2 + 0.1, HALF - 0.02)]
    pr = pr[np.argsort(pr[:, 1], kind='stable')]          # (stations are in the order of importance already)
    s0, s1 = np.searchsorted(pr[:, 1], first[:-1]), np.searchsorted(pr[:, 1], first[1:])
    kept, strips = np.zeros(len(C), bool), []
    for k in range(len(lanes)):
        a, b = first[k], first[k + 1]
        o = ok[a:b].copy()
        q = pr[s0[k]:s1[k]]
        o[q[kept[q[:, 0]], 1] - a] = False
        q = q[(q[:, 0] >= a)]                              # a lane that comes back over itself
        o[q[o[q[:, 0] - a], 1] - a] = False
        if cl[k] and o.all():
            kept[a:b] = True
            strips.append((k, 0, b - a - 1, True))
            continue
        for i, j in runs_of(o):
            if j - i >= MIN_RUN:
                kept[a + i:a + j + 1] = True
                strips.append((k, i, j, False))
    say(ok & ~kept, 5)
    np.savez(os.path.join(work, 'why.npz'), C=C, lane=lane, why=why, ref=ref, D=D, W=W, road=np.array([' + '.join(sorted(l['road'])) for l in lanes]), pairs=pr[kept[pr[:, 0]]])
    for k, t in enumerate(('no game lane inside', 'kerb or another road on it', 'no road mesh', 'a step in the road, or too tight a bend', 'another strip there, or too short'), 1):
        km['left out: ' + t] = (why == k).sum() * DS / 3000
    km['covered'] = sum(j - i for _, i, j, _ in strips) * DS / 3000

    # 4. where cars wait: stop lines (paint.json) and the ends of lanes at a junction
    items = [i for i in json.load(open(os.path.join(NET, 'paint.json'), encoding='utf-8'))['items'] if i['w'] == 'stop']
    G2 = shapely.buffer(shapely.polygons([np.array(i['p']) for i in items]) if len({len(i['p']) for i in items}) == 1 else
                        np.array([shapely.Polygon(i['p']) for i in items], object), 1.0)
    si, st = shapely.STRtree(G2).query(shapely.points(C), predicate='intersects')
    sel = np.array([items[t].get('r') in lanes[lane[s]]['road'] for s, t in zip(si, st)], bool)
    stop = np.zeros(len(C), bool)
    stop[si[sel]] = True
    ends = stop_points(T, K)
    e = cKDTree(ends[:, [0, 2]]).query(C, k=1)
    q = ends[e[1]]
    wait = (np.abs(((q[:, [0, 2]] - C) * N).sum(1)) < W / 2 + 0.3) & (np.abs(((q[:, [0, 2]] - C) * D).sum(1)) < 6) & ((q[:, 3:] * D).sum(1) > 0.85)
    rng = np.random.default_rng(26)
    jobs, queued, stretch = [], 0, []
    kinds = collections.Counter()
    for k, i, j, closed in strips:
        a = first[k]
        S = np.flatnonzero(stop[a + i:a + j + 1])
        S = S[np.diff(np.append(S, 10 ** 9)) > 1]          # the last station of each line
        near_end = np.flatnonzero(wait[a + i:a + j + 1])
        H = [(s - QUEUE, s) for s in S]
        E = [int(x) for x in near_end[-1:] if j - i - x < 14] if not closed else []
        # neighbours start and end at the same place: shift them, or the picture's drips line up across the road
        if not closed and j - i > 70:
            c = int(rng.integers(0, 8))
            i += c
            H = [(p - c, q - c) for p, q in H]
            if not E:
                j -= int(rng.integers(0, 8))
        n = j - i
        if E:
            H.append((n - QUEUE - FADE, n))
        if closed:
            pieces = [(0, n, 'N', 0.0, n / 8)]
        else:
            pieces = plan(n, H)
        queued += sum(q - p for p, q, c, _, _ in pieces if 'H' in c) * DS / 3000
        stretch += [((q - p) / 8 / abs(vb - va), q - p) for p, q, c, va, vb in pieces if len(c) == 1]
        r = slice(a + i, a + j + 1)
        kinds.update(kind[r][:, 2].tolist())
        jobs.append((C[r], D[r], Y[r], pieces, bool(rng.integers(0, 2))))
    km['queue'] = queued
    stretch = np.array(stretch)
    print('strips', len(jobs), 'picture length x24: worst', stretch[:, 0].min().round(2), stretch[:, 0].max().round(2),
          'within 10 %%: %.0f %%' % (100 * stretch[np.abs(stretch[:, 0] - 1) < 0.1, 1].sum() / stretch[:, 1].sum()), round(time.time() - t0), 's', flush=True)
    cells, tight = collections.defaultdict(list), 0
    with Pool(PROCS) as pool:
        for q, t in pool.imap(_strip, jobs, chunksize=16):
            tight += t
            for (c, _), L in itertools.groupby(q, key=lambda r: (r[0], r[2][0][0])):
                L = list(L)
                sh = math.floor(np.mean([u[1] for _, _, U, _ in L for u in U]))    # small V numbers in every mesh
                for _, P, U, dia in L:
                    U = [(u, v - sh) for u, v in U]
                    for t3 in (((0, 1, 2), (0, 2, 3)) if dia == 0 else ((0, 1, 3), (1, 2, 3))):
                        cells[c].append(([P[k] for k in t3], [U[k] for k in t3]))
    os.makedirs(OUT, exist_ok=True)
    named = []
    for (i, j), L in sorted(cells.items()):
        P, U = np.array([p for p, _ in L]), np.array([u for _, u in L])
        up = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])[:, 1] > 0
        P[~up], U[~up] = P[~up][:, [0, 2, 1]], U[~up][:, [0, 2, 1]]
        w = road_pack.weld(P, None, U, snap=False)
        lo, hi = w[0].min(0), w[0].max(0)
        assert (hi - lo).max() <= 2048, (i, j, hi - lo)
        mid = np.round((lo + hi) / 2, 2)                    # (the name carries hundredths: LaneWear puts it there)
        named.append((road_pack.code('W', '%dx%ds0' % (i, j), tuple(mid), tuple(np.maximum(hi - lo, 0.05))), mid, w))
    for f in glob.glob(os.path.join(OUT, 'wear_*.glb')):
        os.remove(f)
    files, cur, size = [], [], 0
    for x in named:
        b = len(x[2][0]) * 36 + x[2][4].size * 2
        if cur and (size + b > 15e6 or len(cur) >= road_pack.FILE_MESHES):
            files.append(cur)
            cur, size = [], 0
        cur.append(x)
        size += b
    files.append(cur)
    for i, f in enumerate(files):
        p = os.path.join(OUT, 'wear_%d.glb' % (i + 1))
        road_pack.write_glb(p, f)
        print(os.path.basename(p), len(f), 'cells', round(os.path.getsize(p) / 1e6, 1), 'MB')
    print('km', {k: round(v, 1) for k, v in km.items()}, '| on (0 asphalt, 1 lane asphalt, 2 concrete, 3 gravel)', dict(kinds), '| short quads forced', tight)
    json.dump({k: round(v, 2) for k, v in km.items()}, open(os.path.join(work, 'km.json'), 'w'))
    print(round(time.time() - t0), 's')


# ------------------------------------------------------------------------------------------------ checks (from the files)
def wear():
    """{cell: (triangles (n, 3, 3), uvs (n, 3, 2))} as they will stand in the place"""
    out = {}
    for f in sorted(glob.glob(os.path.join(OUT, 'wear_*.glb'))):
        for kind, cell, P, I, U in _read(f):
            assert kind == 'W' and cell not in out, (kind, cell)
            out[cell] = (P[I], U[I])
    return out


def _check(job):
    d, cell, T, near = job
    G = shapely.polygons(T[:, :, [0, 2]])
    A = shapely.area(G)
    # overlap inside the cell and with the cells beside it (counted once there)
    B = np.concatenate([T, near])
    GB = shapely.polygons(B[:, :, [0, 2]])
    i, j = shapely.STRtree(GB).query(G, predicate='intersects')
    m = (i < j) & (np.abs(T[i][:, :, 1].mean(1) - B[j][:, :, 1].mean(1)) < 3)
    i, j = i[m], j[m]
    o = shapely.area(shapely.intersection(G[i], GB[j]))
    worst = int(np.argmax(o)) if len(o) else -1
    where = B[j[worst]][:, [0, 2]].mean(0).round().tolist() if len(o) else None
    # heights at random places on the strips
    rng = np.random.default_rng(int(A.sum()))
    k = rng.choice(len(T), min(6000, int(A.sum() / 4) + 50), p=A / A.sum())
    r = np.sort(rng.random((len(k), 2)), 1)
    X = (T[k] * np.stack([r[:, 0], r[:, 1] - r[:, 0], 1 - r[:, 1]], 1)[:, :, None]).sum(1)
    lo, hi = X[:, [0, 2]].min(0) - 1, X[:, [0, 2]].max(0) + 1
    R, _ = around(d, cell.split('x'), 'road', lo, hi)
    i, t = shapely.STRtree(shapely.polygons(R[:, :, [0, 2]])).query(shapely.points(X[:, [0, 2]]), predicate='intersects')
    e = X[i, 1] - lift(R[t], X[i][:, [0, 2]])
    ok = np.abs(e) < 2
    h = np.full(len(X), np.inf)
    np.minimum.at(h, i[ok], e[ok])                    # over the highest road face there
    # and over the paint under them
    f = os.path.join(CLEAN, cell + '.npz')
    z = np.load(f) if os.path.exists(f) else {}
    L = [ups(z[q]) for q in ('L', 'LY', 'LZ') if q in z and len(z[q])]
    paint = np.zeros(0)
    if L:
        L = np.concatenate(L)
        c = L.mean(1)                                 # places on the paint, where a strip lies over it
        i, t = shapely.STRtree(G).query(shapely.points(c[:, [0, 2]]), predicate='intersects')
        e = lift(T[t], c[i][:, [0, 2]]) - c[i, 1]
        paint = e[np.abs(e) < 2]
    return cell, len(T), float(A.sum()), float(o.sum()), (float(o[worst]) if len(o) else 0.0, where), h, X, paint


def check(work):
    d, W = surfaces(work), wear()
    jobs = []
    for c, (T, _) in W.items():
        lo, hi = T[:, :, [0, 2]].min((0, 1)), T[:, :, [0, 2]].max((0, 1))
        i, j = map(int, c.split('x'))
        near = [W[n][0] for n in ('%dx%d' % (i + a, j + b) for a in (0, 1) for b in (-1, 0, 1) if (a, b) > (0, 0)) if n in W]
        near = [t[((t[:, :, [0, 2]].max(1) >= lo) & (t[:, :, [0, 2]].min(1) <= hi)).all(1)] for t in near]
        jobs.append((d, c, T, np.concatenate(near) if near else np.zeros((0, 3, 3))))
    with Pool(PROCS) as pool:
        S = pool.map(_check, jobs, chunksize=4)
    n = np.array([s[1] for s in S])
    print('cells', len(S), 'triangles', n.sum(), 'mean %.0f median %.0f max %d' % (n.mean(), np.median(n), n.max()), 'most:', sorted(((s[1], s[0]) for s in S), reverse=True)[:4])
    a, o = sum(s[2] for s in S), sum(s[3] for s in S)
    print('strip area %.0f, lying on another strip %.1f = %.4f %%, worst places' % (a, o, 100 * o / a), sorted((s[4] for s in S), key=lambda w: -w[0])[:4])
    h, X = np.concatenate([s[5] for s in S]), np.concatenate([s[6] for s in S])
    b = np.isfinite(h)
    print('over the road: %d places, %d without road' % (len(h), (~b).sum()), 'min / 0.1 / 1 / 50 / 99 / 99.9 / max', np.percentile(h[b], [0, 0.1, 1, 50, 99, 99.9, 100]).round(3))
    print('   under 0.05: %.4f %%, 0.05-0.13: %.3f %%, over 0.21: %.2f %%, over 0.45: %.4f %%' % tuple(100 * x.mean() for x in (h[b] < 0.05, (h[b] >= 0.05) & (h[b] < 0.13), h[b] > 0.21, h[b] > 0.45)))
    for q in np.argsort(np.where(b, h, 1))[:3].tolist() + np.argsort(np.where(b, -h, 1))[:3].tolist():
        print('   %.3f at' % h[q], X[q].round(1).tolist())
    p = np.concatenate([s[7] for s in S])
    print('over the paint under it: %d places' % len(p), 'min / 0.1 / 1 / 50 / max', np.percentile(p, [0, 0.1, 1, 50, 100]).round(3), 'under 0.05: %.2f %%' % (100 * (p < 0.05).mean()))


# ------------------------------------------------------------------------------------------------ the picture
def noise(shape, period, rng, octaves=3):
    """smooth noise -1..1 that tiles in V (rows); period = (rows, columns) of one bump"""
    out = np.zeros(shape)
    for o in range(octaves):
        ny, nx = max(1, round(shape[0] / period[0] * 2 ** o)), max(2, round(shape[1] / period[1] * 2 ** o) + 2)
        g = rng.uniform(-1, 1, (ny, nx))
        y, x = np.arange(shape[0]) * ny / shape[0], np.arange(shape[1]) * (nx - 1) / shape[1]
        i, j = y.astype(int), x.astype(int)
        f, h = y - i, x - j
        f, h = (f * f * (3 - 2 * f))[:, None], (h * h * (3 - 2 * h))[None]
        a, b = g[i % ny], g[(i + 1) % ny]
        j1 = np.minimum(j + 1, nx - 1)
        out += ((a[:, j] * (1 - h) + a[:, j1] * h) * (1 - f) + (b[:, j] * (1 - h) + b[:, j1] * h) * f) * 0.5 ** o
    return out / sum(0.5 ** o for o in range(octaves))


def picture():
    from PIL import Image
    S = 1024
    rng = np.random.default_rng(2612)
    w = S // 5                                            # one column = 204 px = 7.8 studs across, 24 studs along
    x = (np.arange(w) + 0.5) / w
    x = ((x - 0.02) / 0.96 - 0.5) * 2 * HALF              # studs from the lane's middle, as the strips' UVs
    PX, PY = w * 0.96 / (2 * HALF), S / 24                # pixels a stud
    n = lambda along, across, o=3: noise((S, w), (along * PY, across * PX), rng, o)
    bell = lambda d, s: np.exp(-0.5 * (d / s) ** 2)
    # two wheel tracks: soft, their middle and width wander a little, a finer grain inside
    a = np.zeros((S, w))
    for c in (-2.3, 2.3):
        mid = c + 0.16 * noise((S, 1), (12 * PY, 1), rng, 2)
        wide = 0.62 * (1 + 0.14 * noise((S, 1), (8 * PY, 1), rng, 2))
        a = np.maximum(a, 0.178 * bell(x - mid, wide) * (1 + 0.16 * n(7, 1.2) + 0.14 * n(0.5, 0.25, 2)))
    # the lane between and beside them is a touch darker than the bare road too
    a = np.maximum(a, 0.035 * np.clip(1.6 - np.abs(x) / 2.2, 0, 1) * (1 + 0.5 * n(3, 1.5)))
    # oil: a narrow broken stripe (drip after drip while cars roll slowly), with drops beside it
    mid = 0.22 * noise((S, 1), (9 * PY, 1), rng, 3)
    film = 0.115 * bell(x - mid, 0.42) * np.clip(0.75 + 0.55 * n(4, 3) + 0.25 * n(0.8, 0.4, 2), 0, None)
    drops = np.zeros((S, w))
    yy = np.arange(S)[:, None]
    for _ in range(210):
        cy, cx = rng.uniform(0, S), rng.normal(0, 0.3)
        r = rng.uniform(0.05, 0.13) if rng.random() < 0.8 else rng.uniform(0.13, 0.26)
        dy = (yy - cy + S / 2) % S - S / 2
        d = np.hypot(dy / PY / rng.uniform(1.0, 1.9), x - cx - mid[int(cy)]) / r
        drops = 1 - (1 - drops) * (1 - rng.uniform(0.25, 0.75) * np.clip(1.35 - d, 0, 1) ** 1.2 * (d < 1.35))
    gaps = np.clip(0.62 + 0.9 * noise((S, 1), (5 * PY, 1), rng, 2), 0.12, 1)
    oil = film * (0.55 + 0.45 * gaps) + 0.17 * drops * gaps
    # no spot much darker than the rest: it would come back every 24 studs and be seen
    k = int(2.5 * PY)
    row = oil.sum(1)
    near = np.convolve(np.concatenate([row[-k:], row, row[:k]]), np.ones(2 * k + 1) / (2 * k + 1), 'same')[k:-k]
    oil *= ((row.mean() / near) ** 0.7)[:, None]
    a = 1 - (1 - a) * (1 - np.minimum(oil, 0.28))
    edge = np.clip((3.5 - np.abs(x)) / 0.55, 0, 1)
    N = np.clip(a * edge * edge * (3 - 2 * edge), 0, 0.29)
    H = np.clip(1.4 * N, 0, 0.40)
    v = (np.arange(S) + 0.5) / S                           # row 0 = V 0
    f = np.clip((v - 0.17) / (0.83 - 0.17), 0, 1)
    f = (f * f * (3 - 2 * f))[:, None]
    A = np.zeros((S, S))
    for name, c in dict(N=N, H=H, NH=N * (1 - f) + H * f, N0=N * (1 - f), H0=H * (1 - f)).items():
        A[:, COLS[name] * S // 5:COLS[name] * S // 5 + w] = c
    t = noise((S, S), (90, 60), rng, 2)[:, :, None]
    rgb = np.array([24, 22, 20]) + t * 3                   # near black, a little warm; the same under alpha 0 (no light rims)
    # (alpha in whole steps of 1/255: a fine random step hides the bands in the soft parts)
    A8 = np.floor(np.clip(A * 255 + rng.random((S, S)) * (A > 0.002), 0, 255))
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray(np.dstack([rgb, A8]).round().clip(0, 255).astype(np.uint8), 'RGBA').save(os.path.join(OUT, 'lane_wear.png'))
    k = np.abs(np.abs(x) - 2.3) < 0.2
    o = np.abs(x) < 0.5
    print('wheel tracks: mean alpha in their middle %.3f, 99 %% %.3f | oil: mean %.3f, 99 %% %.3f | heavy x%.2f | seam (row 0 against the last) %.4f, usual row to row %.4f'
          % (N[:, k].mean(), np.percentile(N[:, k], 99), N[:, o].mean(), np.percentile(N[:, o], 99), H.sum() / N.sum(), np.abs(N[0] - N[-1]).mean(), np.abs(np.diff(N, axis=0)).mean()))


# ------------------------------------------------------------------------------------------------ pictures to look at
def look(work, out, places, r=60.0, px=1400):
    """top-down: road, paint and the strips with their picture through the files' own UVs"""
    from PIL import Image
    os.makedirs(out, exist_ok=True)
    d, W = surfaces(work), wear()
    tex = np.asarray(Image.open(os.path.join(OUT, 'lane_wear.png')).convert('RGBA')).astype(float) / 255
    if not places:
        rng = np.random.default_rng(5)
        for c in rng.choice(sorted(c for c in W if len(W[c][0]) > 300), 5, replace=False):
            places.append(tuple(W[c][0][rng.integers(len(W[c][0]))].mean(0)[[0, 2]]))
    for n, (cx, cz) in enumerate(places):
        lo, hi = np.array([cx - r, cz - r]), np.array([cx + r, cz + r])
        img = np.empty((px, px, 3))
        img[:] = (0.23, 0.32, 0.18)
        top = np.full((px, px), -1e9)
        cell = [int(cx // CELL), int(cz // CELL)]
        R, _ = around(d, cell, 'road', lo, hi)
        K, _ = around(d, cell, 'high', lo, hi)
        layers = [(R, (0.33, 0.33, 0.34)), (K, (0.52, 0.51, 0.48))]
        ij = [(cell[0] + a, cell[1] + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]
        for a, b in ij:
            f = os.path.join(CLEAN, '%dx%d.npz' % (a, b))
            if os.path.exists(f):
                z = np.load(f)
                layers += [(ups(z[k]), c) for k, c in (('L', (0.85, 0.85, 0.82)), ('LY', (0.80, 0.64, 0.2)), ('LZ', (0.78, 0.65, 0.4))) if k in z and len(z[k])]
        grit = np.random.default_rng(1).normal(0, 0.012, (px, px, 1))
        for T, c in layers:
            for i, (yy, xx, B, h) in _raster(T, lo, r, px, top):
                img[yy, xx] = c
        img += grit
        for a, b in ij:
            if '%dx%d' % (a, b) in W:
                T, U = W['%dx%d' % (a, b)]
                m = (np.abs(T[:, :, 0].mean(1) - cx) < 3000)
                for i, (yy, xx, B, h) in _raster(T[m], lo, r, px, top):
                    q = tex[(np.floor((B @ U[m][i])[:, 1] * 1024).astype(int)) % 1024, np.clip(((B @ U[m][i])[:, 0] * 1024).astype(int), 0, 1023)]
                    img[yy, xx] = img[yy, xx] * (1 - q[:, 3:]) + q[:, :3] * q[:, 3:]
        p = os.path.join(out, 'spot_%d_%d_%d.png' % (n + 1, cx, cz))
        Image.fromarray((img.clip(0, 1) * 255).astype(np.uint8)).save(p)
        print(p)


def _raster(T, lo, r, px, top):
    """triangle by triangle: pixels, corner weights, heights where it is the highest thing so far"""
    s = px / (2 * r)
    Q = (T[:, :, [0, 2]] - lo) * s
    for i in np.flatnonzero((Q.max(1) >= 0).all(1) & (Q.min(1) <= px).all(1)):
        (x0, y0), (x1, y1), (x2, y2) = Q[i]
        a, b = np.maximum(np.floor(Q[i].min(0)).astype(int), 0), np.minimum(np.ceil(Q[i].max(0)).astype(int) + 1, px)
        den = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
        if abs(den) < 1e-9 or (b <= a).any():
            continue
        yy, xx = np.mgrid[a[1]:b[1], a[0]:b[0]]
        l0 = ((y1 - y2) * (xx + 0.5 - x2) + (x2 - x1) * (yy + 0.5 - y2)) / den
        l1 = ((y2 - y0) * (xx + 0.5 - x2) + (x0 - x2) * (yy + 0.5 - y2)) / den
        l2 = 1 - l0 - l1
        h = l0 * T[i, 0, 1] + l1 * T[i, 1, 1] + l2 * T[i, 2, 1]
        m = (l0 >= 0) & (l1 >= 0) & (l2 >= 0)
        m &= h > top[yy, xx]
        yy, xx = yy[m], xx[m]
        top[yy, xx] = h[m]
        yield i, (yy, xx, np.stack([l0[m], l1[m], l2[m]], 1), h[m])


if __name__ == '__main__':
    what = sys.argv[1]
    if what == 'mesh':
        mesh(sys.argv[2])
    elif what == 'check':
        check(sys.argv[2])
    elif what == 'picture':
        picture()
    elif what == 'look':
        look(sys.argv[2], sys.argv[3], [tuple(map(float, a.split(','))) for a in sys.argv[4:]])

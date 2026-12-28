"""Judge of parked_1to1.py (28 Dec 2026): reads only what the game reads (src/shared/YangonStreetLifeParked*.lua) and asks
every rule again, its own way: point by point on the raw road / pavement triangles in the place (build/road26), not with the
builder's outlines, stations or widths. Prints PASS / FAIL per rule with counts, writes build/parked/test.json (the places
that fail) and pictures from above (build/parked/top_*.png).

    sh tools/swarm/slot.sh python tools/yangon/city/parked_1to1_test.py [pictures only: --pics]
"""
import collections, glob, json, math, os, re, sys, time
from multiprocessing import Pool

import numpy as np
import shapely
from shapely import STRtree
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
SH = os.path.join(ROOT, 'src', 'shared')
MESH = os.path.join(ROOT, 'build', 'road26')
C1 = os.path.join(ROOT, 'build', 'city_1to1')
OUT = os.path.join(ROOT, 'build', 'parked')
LEN = {'A': 12.0, 'B': 12.6, 'C': 13.2, 'D': 14.7, 'E': 13.8, 'F': 15.9, 'T': 15.0}
PICS = {'downtown': (35790, 44800, 330), 'township': (34640, 28376, 330), 'start_avenue': (34605, 27700, 330)}


def read(names):
    out = []
    for f in names:
        t = open(f, encoding='utf-8').read()
        for a in re.findall(r'(?m)^C (-?\d+) (-?\d+) (-?\d+) (-?\d+) (\w) (\d+) (-?\d+)$', t):
            out.append((int(a[0]) / 10 + 27900, int(a[1]) / 10 - 6500, int(a[2]) / 10, math.radians(int(a[3]) / 10), a[4], int(a[5]), int(a[6])))
    return out


def corners(c):
    """x, z, yaw, length -> the 4 corners; the front is (-sin yaw, -cos yaw)"""
    x, z, w, L = c
    f, r = (-math.sin(w), -math.cos(w)), (math.cos(w), -math.sin(w))
    return [(x + f[0] * a * L / 2 + r[0] * b * 3, z + f[1] * a * L / 2 + r[1] * b * 3) for a, b in ((1, 1), (1, -1), (-1, -1), (-1, 1))]


class Ground:
    """raw triangles round a cell: heights at points"""

    def __init__(self, gx, gz, pad=70):
        self.T = {}
        for g, d in (('road', 'npz'), ('pave', 'kp'), ('median', 'mg')):
            L = []
            for x in (gx - 1, gx, gx + 1):
                for z in (gz - 1, gz, gz + 1):
                    f = os.path.join(MESH, d, '%dx%d.npz' % (x, z))
                    if os.path.exists(f):
                        for k, t in np.load(f).items():
                            m = (t[:, :, 0].max(1) > gx * 1536 - pad) & (t[:, :, 0].min(1) < gx * 1536 + 1536 + pad) & (t[:, :, 2].max(1) > gz * 1536 - pad) & (t[:, :, 2].min(1) < gz * 1536 + 1536 + pad)
                            t = t[m]
                            ar = np.abs((t[:, 1, 0] - t[:, 0, 0]) * (t[:, 2, 2] - t[:, 0, 2]) - (t[:, 2, 0] - t[:, 0, 0]) * (t[:, 1, 2] - t[:, 0, 2]))
                            sl = np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1)
                            L.append(t[(ar > 1e-4) & (ar > 0.5 * sl)])
            t = np.concatenate(L) if L else np.zeros((0, 3, 3))
            self.T[g] = (t, STRtree(shapely.polygons(t[:, :, [0, 2]])))

    def at(self, g, p, y, tol=2.5):
        """height of g at the points p nearest to y (nan = none within tol)"""
        t, tree = self.T[g]
        p = np.asarray(p, float).reshape(-1, 2)
        y = np.broadcast_to(np.asarray(y, float), len(p))
        r, best = np.full(len(p), np.nan), np.full(len(p), tol)
        i, j = tree.query(shapely.points(p), predicate='dwithin', distance=0.02)
        a, b, c = t[j, 0], t[j, 1], t[j, 2]
        n = np.cross(b - a, c - a)
        v = a[:, 1] - (n[:, 0] * (p[i, 0] - a[:, 0]) + n[:, 2] * (p[i, 1] - a[:, 2])) / n[:, 1]
        for q, h in zip(i, v):
            if abs(h - y[q]) < best[q]:
                best[q], r[q] = abs(h - y[q]), h
        return r


def one(job):
    (gx, gz), cars, others = job
    G = Ground(gx, gz)
    bad = collections.defaultdict(list)
    val = []
    ob = shapely.polygons([corners((o[0], o[1], o[3], LEN[o[4]])) for o in others])
    ot = STRtree(ob)
    for n, (x, z, y, w, kind, col, up) in cars:
        L = LEN[kind]
        f, r = np.array((-math.sin(w), -math.cos(w))), np.array((math.cos(w), -math.sin(w)))
        c = np.array((x, z))
        fail = lambda k: bad[k].append(n)
        # where it stands: points on its outline and inside
        grid = [(a, b) for a in np.linspace(-L / 2, L / 2, 9) for b in (-3, -1.5, 0, 1.5, 3)]
        P = np.array([c + f * a + r * b * (1 if up == 0 or b * up < 0 else 0.94) for a, b in grid])   # (a pavement ends right beside a car)
        road, pave, med = G.at('road', P, y), G.at('pave', P, y + 0.5), G.at('median', P, y)
        lat = np.array([b for _, b in grid]) * (up or 1)       # up side = +
        if up == 0:
            if np.isnan(road).any() or (~np.isnan(pave)).any() or (~np.isnan(med)).any():
                fail('on the carriageway')
        else:
            if np.isnan(road[lat == -3]).any() or np.isnan(pave[lat == 3]).any() or np.isnan(np.where(np.isnan(road), pave, road)).any() or (~np.isnan(med)).any():
                fail('half up: road under one side, pavement under the other')
        s = 0 if up == 0 else -(3 - 0.4) * up
        wheels = G.at('road', [c + f * a * L * 0.31 + r * b for a in (1, -1) for b in ((2.4, -2.4) if up == 0 else (s,))], y)
        mid = G.at('road', [c + r * s], y)[0]
        e = abs(mid - y)
        val.append((e, np.nanmax(np.abs(wheels - y)) if np.isfinite(wheels).any() else 9))
        if not e < 0.1:
            fail('height within 0.1 of the road')
        if not val[-1][1] < 0.3:
            fail('wheels within 0.3 of the road')
        # free road beside it: a line straight across at three places
        near = [ob[k] for k in ot.query(shapely.Point(x, z).buffer(60))]
        for a in (-L / 2 + 0.3, 0, L / 2 - 0.3):
            t = np.arange(-50, 50.01, 0.2)
            q = c + f * a + t[:, None] * r
            on = ~np.isnan(G.at('road', q, y)) & np.isnan(G.at('median', q, y)) & np.isnan(G.at('pave', q, y + 0.5, 1.2))
            pts = shapely.points(q)
            busy = np.zeros(len(t), bool)
            for b in near:
                if b.distance(shapely.LineString([q[0], q[-1]])) < 0.01:
                    busy |= shapely.intersects(b, pts)
            free = on & ~busy
            # the run of road this car stands in or beside, without leaving the road
            k0 = np.flatnonzero(on & (np.abs(t) <= 3.2))
            best = 0.0
            if len(k0):
                i, j = k0[0], k0[-1]
                while i > 0 and on[i - 1]:
                    i -= 1
                while j < len(t) - 1 and on[j + 1]:
                    j += 1
                run = 0
                for k in range(i, j + 1):
                    run = run + 1 if free[k] else 0
                    best = max(best, run * 0.2)
            if best < 10.95:
                fail('11 studs of free road')
                break
        # junction mouths: both kerbs run on for 24 studs before and after it (no opening)
        mouth = False
        for sgn in (1, -1):
            t = np.arange(0, 45, 0.5)
            q = c + sgn * r * t[:, None]
            on = ~np.isnan(G.at('road', q, y))
            if not on.any():
                continue
            k = np.flatnonzero(on)[0]
            while k + 1 < len(t) and on[k + 1]:
                k += 1
            edge0 = t[k]
            if edge0 > 43:
                continue
            for way in (1, -1):
                edge = edge0
                for a in np.arange(2, L / 2 + 23.6, 2):
                    v = np.arange(-2.5, 4.01, 0.5)
                    o = ~np.isnan(G.at('road', c + way * f * a + sgn * r * (edge + v)[:, None], y))
                    if o.all():
                        mouth = True
                        break
                    if o.any():      # follow this kerb (not over the pavement to the next road)
                        k = np.flatnonzero(o)[0]
                        while o[k + 1]:
                            k += 1
                        edge = edge + v[k]
                if mouth:
                    break
            if mouth:
                break
        if mouth:
            fail('24 studs from an opening in the kerb')
    return dict(bad), val


def lua_points():
    pts = []
    for f in glob.glob(os.path.join(SH, '*.lua')):
        b = os.path.basename(f)
        if re.match(r'Yangon(Lanes|StreetLife|Kit|Roadside)|HolyPlaces|FirstDrive|MenuShots', b):
            continue
        t = open(f, encoding='utf-8').read()
        if b == 'YangonWorld.lua':
            t = '\n'.join(q for q in t.split('\n') if 'chips' not in q)
        for m in re.finditer(r'(\d{5}(?:\.\d+)?), -?\d+(?:\.\d+)?, (\d{5}(?:\.\d+)?)', t):
            pts.append((float(m[1]), float(m[2])))
    return np.array(pts)


def main():
    t0 = time.time()
    files = sorted(glob.glob(os.path.join(SH, 'YangonStreetLifeParked*.lua')), key=lambda f: int(re.search(r'(\d+)\.lua', f)[1]))
    cars = read(files)
    old = read([os.path.join(SH, 'YangonStreetLife%s.lua' % k) for k in ('Cars', 'Meet', 'Rank')])
    if '--pics' in sys.argv:
        return pictures(cars, old)
    N = len(cars)
    B = shapely.polygons([corners((c[0], c[1], c[3], LEN[c[4]])) for c in cars])
    fails, res = {}, []

    def rule(name, bad, note=''):
        bad = sorted(set(int(b) for b in bad))
        fails[name] = [[round(cars[b][0], 1), round(cars[b][1], 1)] for b in bad if N > 1]
        res.append(not bad)
        print('%s  %-58s %d of %d wrong %s' % ('PASS' if not bad else 'FAIL', name, len(bad), N, note), flush=True)
    hit = lambda G, d: STRtree(G).query(B, predicate='dwithin', distance=d)[0]
    # the files
    lines = sum(len(re.findall(r'(?m)^C ', open(f, encoding='utf-8').read())) for f in files)
    big = max(os.path.getsize(f) for f in files)
    rule('files: every line reads, under 185,000 characters', [] if lines == N and big < 185000 and N <= 14000 else [0], '(%d files, biggest %d)' % (len(files), big))
    rule('kinds and colours exist', [i for i, c in enumerate(cars) if c[4] not in 'ABCDEF' or not 1 <= c[5] <= 11 or c[6] not in (-1, 0, 1)])
    # NPC lanes
    seg, ends, links = [], [], []
    for k in range(1, 31):
        t = open(os.path.join(SH, 'YangonLanes1to1_%d.lua' % k), encoding='utf-8').read()
        a, b = t.split('links = {')
        for m in re.finditer(r'pts = \{([^}]*)\}', a):
            v = np.fromstring(m[1], sep=',').reshape(-1, 3)[:, [0, 2]]
            ends.append(v)
            seg += [(p, q) for p, q in zip(v[:-1], v[1:]) if (p != q).any()]
        links += [list(map(int, q)) for q in re.findall(r'\{ (\d+), (\d+), (\d+), (\d+) \}', b)]
    for a, i, b, j in links:
        p, q = ends[a - 1][min(i, len(ends[a - 1])) - 1], ends[b - 1][min(j, len(ends[b - 1])) - 1]
        if (p != q).any() and np.hypot(*(p - q)) < 250:
            seg.append((p, q))
    rule('4.0 studs from every NPC lane and turn', hit(shapely.linestrings(np.array(seg)), 3.999), '(%d lane pieces)' % len(seg))
    # things that stand there
    i, j = STRtree(B).query(B, predicate='dwithin', distance=0.8)
    rule('no car within 0.8 of another', i[i != j])
    rule('not on the cars that stood there already', hit(shapely.polygons([corners((c[0], c[1], c[3], LEN[c[4]])) for c in old]), 5), '(%d of them)' % len(old))
    house = [shapely.Polygon(p['poly']) for k in range(1, 13) for p in json.load(open(os.path.join(C1, 'buildings_P%d' % k, 'plots.json'), encoding='utf-8')) if len(p['poly']) > 2]
    rule('not in a building', hit(np.array(house), 0.3))
    tree = np.array([q[2:4] for k in range(1, 13) for q in json.load(open(os.path.join(C1, 'green_P%d' % k, 'trees.json')))])
    rule('not in a tree', hit(shapely.points(tree), 1.5))
    it = [q for q in json.load(open(os.path.join(C1, 'street_P1', 'items.json'), encoding='utf-8'))['items'] if q['kind'] in ('pole', 'lamp', 'sign', 'stall', 'tea', 'trishaw', 'busstop', 'signal', 'bin')]
    rule('not in a pole, stall, sign (P1 street kit)', hit(shapely.points([(q['x'], q['z']) for q in it]), 1.0))
    walk = []
    for f in glob.glob(os.path.join(SH, 'YangonStreetLife[234.]*lua')):
        for q in re.findall(r'(?m)^P \w \d+ (.*)$', open(f, encoding='utf-8').read()):
            q = np.cumsum(np.array(q.split(), float).reshape(-1, 3)[:, :2], 0) / 10 + (27900, -6500)
            walk.append(shapely.LineString(q))
    rule('off the walkers\' paths', hit(np.array(walk), 1.7), '(%d paths)' % len(walk))
    data = json.load(open(os.path.join(C1, 'roads05_LP1to12', 'roads.json'), encoding='utf-8'))
    dk = [shapely.LineString([(q[0], q[2]) for q in d['s']]) for d in data['decks']]
    rule('not on, under or beside a flyover', np.concatenate([hit(np.array([g]), d['half'] + 8) for g, d in zip(dk, data['decks'])]))
    A = np.load(os.path.join(MESH, '_all.npz'))
    b = np.concatenate([A[k] for k in ('B', 'BR', 'BG')])[:, :, [0, 2]].mean(1)
    rule('no bridge part within 8', hit(shapely.points(b), 8))
    rule('24 studs from every zebra', hit(shapely.points(A['LZ'][:, :, [0, 2]].reshape(-1, 2)), 24))
    rs = open(os.path.join(SH, 'YangonRoadsideData.lua'), encoding='utf-8').read()
    P = {k: np.array([tuple(map(float, q.split(',')[:2])) for q in re.search(k + r' = "([^"]*)"', rs)[1].split()]) for k in ('Gates', 'Stops')}
    rule('8 studs from bus stops', hit(shapely.points(P['Stops']), 8))
    rule('8 studs from compound gates', hit(shapely.points(P['Gates']), 8))
    v = lua_points()
    rule('8 studs from every place the scripts name', hit(shapely.points(v), 8), '(%d places)' % len(v))
    cfg = open(os.path.join(SH, 'Config.lua'), encoding='utf-8').read()
    cfg = cfg[cfg.index('Config.YangonVenues'):cfg.index('Config.Spawn')]
    doors = []
    for m in re.finditer(r'x = ([\d.]+), z = ([\d.]+), fx = (-?[\d.]+), fz = (-?[\d.]+)([^\n]*)', cfg):
        x, z, fx, fz = map(float, m.groups()[:4])
        s = re.search(r'\bsize = (\d+)', m[5])
        s = float(s[1]) / 2 if s else 50.0
        doors.append(shapely.LineString([(x, z), (x + fx * (s + 45), z + fz * (s + 45))]))
    rule('8 studs from the venues\' doors and the way in', hit(np.array(doors), 8 + 6), '(%d venues)' % len(doors))
    h = open(os.path.join(SH, 'HolyPlaces.lua'), encoding='utf-8').read()
    h = np.array(re.findall(r'\d+', h[h.index('C = {'):h.index('CELL')]), float).reshape(-1, 3)
    d, _ = cKDTree(h[:, :2]).query(P['Gates'])
    holy = [g for g in P['Gates'] if (np.hypot(h[:, 0] - g[0], h[:, 1] - g[1]) < h[:, 2] + 30).any()]
    rule('60 studs from the gates of pagodas and holy places', hit(shapely.points(np.array(holy)), 60), '(%d gates)' % len(holy))
    # everything that needs the ground
    by = collections.defaultdict(list)
    for n, c in enumerate(cars):
        by[int(c[0] // 1536), int(c[1] // 1536)].append((n, c))
    X = np.array([c[:2] for c in cars + old])
    allc = cars + old
    jobs = []
    for (gx, gz), L in sorted(by.items(), key=lambda q: -len(q[1])):
        m = (np.abs(X[:, 0] - gx * 1536 - 768) < 850) & (np.abs(X[:, 1] - gz * 1536 - 768) < 850)
        jobs.append(((gx, gz), L, [allc[k] for k in np.flatnonzero(m)]))
    bad, val = collections.defaultdict(list), []
    with Pool(4) as p:
        for b, v in p.imap_unordered(one, jobs):
            for k, q in b.items():
                bad[k] += q
            val += v
    val = np.array(val)
    for k in ('on the carriageway', 'half up: road under one side, pavement under the other', 'height within 0.1 of the road', 'wheels within 0.3 of the road', '11 studs of free road', '24 studs from an opening in the kerb'):
        rule(k, bad.get(k, []), '(99%%: %.2f, worst %.2f)' % (np.percentile(val[:, 0], 99), val[:, 0].max()) if k.startswith('height') else '(99%%: %.2f, worst %.2f)' % (np.percentile(val[:, 1], 99), val[:, 1].max()) if k.startswith('wheels') else '')
    # the rows: heading along the street, which way, gaps
    R = [(shapely.LineString([(q[0], q[2]) for q in r['s']]), r) for r in data['roads'] if len(r['s']) > 1]
    rt = STRtree([g for g, _ in R])
    k = rt.nearest(shapely.points(X[:N]))
    against, turned, skew = 0, 0, []
    for n, i in enumerate(k):
        g, r = R[i]
        c = cars[n]
        s = g.project(shapely.Point(c[:2]))
        a, b = g.interpolate(max(s - 4, 0)), g.interpolate(min(s + 4, g.length))
        t = math.atan2(b.y - a.y, b.x - a.x)
        fx, fz = -math.sin(c[3]), -math.cos(c[3])
        dev = abs(math.sin(t) * fx - math.cos(t) * fz)
        skew.append(math.degrees(math.asin(min(dev, 1))))
        # the street's middle lies on the driver's left when he drives on the right
        m = g.interpolate(s)
        left = (m.x - c[0]) * fz - (m.y - c[1]) * fx      # left of (fx, fz) seen from above, z down
        along = fx * math.cos(t) + fz * math.sin(t)
        against += (along < 0) if r.get('oneway') else left < 0
    skew = np.array(skew)
    rule('along the street (under 6 degrees off)', np.flatnonzero(skew > 6), '(middle %.1f)' % np.median(skew))
    s = against / N
    rule('1 in 10 the other way (7 to 13%)', [] if 0.07 < s < 0.13 else [0], '(%.1f%%)' % (100 * s))
    tr = cKDTree(X[:N])
    gaps, tight = [], []
    for n, c in enumerate(cars):
        f = np.array((-math.sin(c[3]), -math.cos(c[3])))
        ahead = []
        for q in tr.query_ball_point(c[:2], 45):
            v = X[q] - X[n]
            a = v @ f
            if q != n and a > 0 and abs(v[0] * f[1] - v[1] * f[0]) < 2.5:
                ahead.append(a - LEN[c[4]] / 2 - LEN[cars[q][4]] / 2)
        if ahead:
            gaps.append(min(ahead))
            if gaps[-1] < 1.3:
                tight.append(n)
    gaps = np.array(gaps)
    rule('gaps between neighbours 1.3 studs or more', tight, '(quarter points %s; %d%% over 6: a missing car)' % (np.percentile(gaps, [25, 50, 75]).round(1).tolist(), 100 * (gaps > 6).mean()))
    kinds, cols = collections.Counter(c[4] for c in cars), np.array([c[5] for c in cars])
    print('kinds', {k: '%d%%' % (100 * v / N) for k, v in sorted(kinds.items())}, '| white-grey %d%%, dark-colour %d%%, own paint %d%%' % (100 * (cols < 7).mean(), 100 * ((cols > 6) & (cols < 11)).mean(), 100 * (cols == 11).mean()), '| half up', sum(c[6] != 0 for c in cars))
    for name, (x0, z0, x1, z1) in {'downtown': (33000, 43000, 38500, 48000), 'start (3,000 round)': (31605, 24700, 37605, 30700)}.items():
        print('  %-20s %d cars' % (name, ((X[:N, 0] > x0) & (X[:N, 0] < x1) & (X[:N, 1] > z0) & (X[:N, 1] < z1)).sum()))
    d = tr.query_ball_point([p for p in X[:N:50]], 285)
    print('  within 285 studs of a parked car: middle %d, most %d (Config CarMax 60)' % (np.median([len(q) for q in d]), max(len(q) for q in d)))
    json.dump(fails, open(os.path.join(OUT, 'test.json'), 'w'), indent=0)
    print('ALL PASS' if all(res) else '%d rules FAIL' % res.count(False), '| %d cars | %.0f s' % (N, time.time() - t0))
    pictures(cars, old)


def pictures(cars, old):
    from PIL import Image, ImageDraw
    seg = []
    for k in range(1, 31):
        for m in re.finditer(r'pts = \{([^}]*)\}', open(os.path.join(SH, 'YangonLanes1to1_%d.lua' % k), encoding='utf-8').read()):
            seg.append(np.fromstring(m[1], sep=',').reshape(-1, 3)[:, [0, 2]])
    house = [np.array(p['poly']) for k in range(1, 13) for p in json.load(open(os.path.join(C1, 'buildings_P%d' % k, 'plots.json'), encoding='utf-8'))]
    PAINT = [(242, 242, 238), (232, 232, 226), (196, 198, 200), (172, 176, 180), (132, 136, 140), (92, 96, 100), (30, 30, 32), (36, 52, 90), (106, 32, 38), (196, 182, 150), (60, 120, 200)]
    for name, (cx, cz, h) in PICS.items():
        S = 1600
        k = 2 * S / (2 * h)
        im = Image.new('RGB', (2 * S, 2 * S), (70, 96, 62))
        d = ImageDraw.Draw(im)
        T = lambda p: [((x - cx + h) * k, (z - cz + h) * k) for x, z in p]
        near = lambda p: abs(p[0] - cx) < h + 40 and abs(p[1] - cz) < h + 40
        for g in house:
            if near(g[0]) or near(g.mean(0)):
                d.polygon(T(g), fill=(122, 106, 96), outline=(90, 78, 70))
        for dd, col in (('npz', {'R': (62, 62, 66), 'RC': (104, 102, 98), 'RA': (74, 70, 72), 'RU': (70, 80, 80)}), ('mg', {'MG': (50, 120, 50), 'MC': (150, 150, 140)}), ('kp', {'P': (176, 166, 150), 'K': (225, 225, 220)})):
            for gx in range(int((cx - h) // 1536), int((cx + h) // 1536) + 1):
                for gz in range(int((cz - h) // 1536), int((cz + h) // 1536) + 1):
                    f = os.path.join(MESH, dd, '%dx%d.npz' % (gx, gz))
                    if os.path.exists(f):
                        Z = np.load(f)
                        for q in col:
                            if q in Z.files:
                                t = Z[q]
                                for a in t[(np.abs(t[:, :, 0].mean(1) - cx) < h + 60) & (np.abs(t[:, :, 2].mean(1) - cz) < h + 60)]:
                                    d.polygon(T(a[:, [0, 2]]), fill=col[q])
        for v in seg:
            if any(near(p) for p in v[::2]):
                d.line(T(v), fill=(0, 190, 255), width=2)
        for c in cars + old:
            if near(c):
                p = corners((c[0], c[1], c[3], LEN[c[4]]))
                d.polygon(T(p), fill=PAINT[c[5] - 1], outline=(255, 120, 0) if c[6] else (0, 0, 0), width=2)
                f = (-math.sin(c[3]), -math.cos(c[3]))
                a = (c[0] + f[0] * LEN[c[4]] * 0.18, c[1] + f[1] * LEN[c[4]] * 0.18)
                d.line(T([a, (a[0] + f[0] * 3, a[1] + f[1] * 3)]), fill=(255, 0, 0), width=4)
        im.resize((S, S), Image.LANCZOS).save(os.path.join(OUT, 'top_%s.png' % name))


if __name__ == '__main__':
    main()

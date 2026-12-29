"""Parked cars for the whole 1:1 map (28 Dec 2026): src/shared/YangonStreetLifeParked<k>.lua, C lines in streetlife.py's
format (see there) and streetlife_1to1.py's origin, read by src/client/YangonStreetLife.lua as extra chunks.

Real Yangon: downtown lanes almost full, township streets 40-60%, main roads a few half up in front of the shops.
  1. every road of the network (roads05_LP1to12) gets a station each STEP studs on both kerbs; a station is good when a
     car of the longest kind (16 x 6) can stand there: tested against the road, pavement and median meshes that are IN THE
     PLACE (build/road26: npz roads, kp kerbs and pavements, mg medians), every NPC lane and turn, the junction mouths,
     zebras, decks, bends, buildings, trees, bus stops, gates, venues, pagoda gates, and the cars that already stand
  2. how it stands follows the street's width (11 studs stay free): R on the road at the kerb; U half up on the pavement,
     its middle UP studs past the kerb. A 20 wide street: R on one side, U on the other. 16.5 and 12 wide: U on one side.
     U goes on the side where client/YangonRoadside puts no poles first (its pole side is worked out here the same way);
     on the pole side it keeps off the poles
  3. a row is filled car by car: gaps of 1.5 to 5 studs, sometimes a missing car, some skew, one in ten the other way
  4. far from where people play the rows get thinner (at most MAXCARS on the map)
Heights: the road mesh under the car (the pavement half: the road at its foot; the client lifts and leans it, up = 1/-1).

    sh tools/swarm/slot.sh python tools/yangon/city/parked_1to1.py           (4 processes; then parked_1to1_test.py)
"""
import collections, glob, json, math, os, pickle, random, re, sys, time
from multiprocessing import Pool

import numpy as np
import shapely
from shapely import STRtree

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
SH = os.path.join(ROOT, 'src', 'shared')
C1 = os.path.join(ROOT, 'build', 'city_1to1')
MESH = os.path.join(ROOT, 'build', 'road26')
OUT = os.path.join(ROOT, 'build', 'parked')
OX, OZ = 27900, -6500   # streetlife_1to1.py's origin
CELL = 1536.0
STEP = 3.0
CAR_L, CAR_W = 16.0, 6.0
LENGTHS = {'A': 12.0, 'B': 12.6, 'C': 13.2, 'D': 14.7, 'E': 13.8, 'F': 15.9}   # Config.Traffic.ModelLengths
KIND_W = [('E', 0.32), ('A', 0.22), ('D', 0.14), ('C', 0.12), ('B', 0.10), ('F', 0.10)]
KERB_GAP = 0.45
FREE = 11.05        # free carriageway beside the cars
LANE_CLEAR = 4.1
MOUTH = 24.5        # junction mouths, corners, zebras
UPS = (0.8, 0.0, 2.15)   # how far the middle of a half-up car is past the kerb, first that fits
SLOPE = 0.2         # a wheel at most this far off the ground
MAXCARS = 17500
MAX_CHARS = 180000
DOWNTOWN = (33000, 43000, 38500, 48000)
SHOPS = ('market', 'walkup', 'colonial', 'township')


def boxes(x, z, fx, fz, L, W):
    """car footprints: middle, heading, length, width"""
    a, b = np.asarray(L) / 2, np.asarray(W) / 2
    c = [np.stack([x + fx * a * i - fz * b * j, z + fz * a * i + fx * b * j], -1) for i, j in ((1, 1), (1, -1), (-1, -1), (-1, 1))]
    return shapely.polygons(np.stack(c, 1))


def lift(T, p):
    """height of the triangles T at the points p (x, z)"""
    a, b, c = T[:, 0], T[:, 1], T[:, 2]
    d = (b[:, 0] - a[:, 0]) * (c[:, 2] - a[:, 2]) - (c[:, 0] - a[:, 0]) * (b[:, 2] - a[:, 2])
    d = np.where(np.abs(d) < 1e-9, np.nan, d)
    u = ((p[:, 0] - a[:, 0]) * (c[:, 2] - a[:, 2]) - (c[:, 0] - a[:, 0]) * (p[:, 1] - a[:, 2])) / d
    v = ((b[:, 0] - a[:, 0]) * (p[:, 1] - a[:, 2]) - (p[:, 0] - a[:, 0]) * (b[:, 2] - a[:, 2])) / d
    return a[:, 1] + u * (b[:, 1] - a[:, 1]) + v * (c[:, 1] - a[:, 1])


# ---------------------------------------------------------------- what is on the map
def lane_segments():
    """every NPC lane's pieces and its links (a straight line and the turn's curve, as RivieraTraffic draws it)"""
    lanes, links = [], []
    k = 1
    while os.path.exists(os.path.join(SH, 'YangonLanes1to1_%d.lua' % k)):
        t = open(os.path.join(SH, 'YangonLanes1to1_%d.lua' % k), encoding='utf-8').read()
        for m in re.finditer(r'closed = (\w+)[^\n]*?pts = \{([^}]*)\}', t):
            v = np.array([float(q) for q in m.group(2).split(',') if q.strip()]).reshape(-1, 3)
            lanes.append((m.group(1) == 'true', v[:, [0, 2]]))
        links += [tuple(map(int, q)) for q in re.findall(r'\{ (\d+), (\d+), (\d+), (\d+) \}', t)]
        k += 1
    out = []
    for closed, v in lanes:
        if closed:
            v = np.concatenate([v, v[:1]])
        out.append(np.stack([v[:-1], v[1:]], 1))
    t = np.linspace(0, 1, 13)[:, None]
    for a, i, b, j in links:
        va, vb = lanes[a - 1][1], lanes[b - 1][1]
        i, j = min(i, len(va)), min(j, len(vb))
        for back in (0, 2):
            for ahead in (0, 3):
                i2, j2 = max(i - back, 2), min(j + ahead, len(vb) - 1)
                if len(va) < 2 or len(vb) < 2:
                    continue
                p, q = va[i2 - 1], vb[j2 - 1]
                if np.hypot(*(q - p)) > 250:
                    continue
                d, e = p - va[i2 - 2], vb[j2] - q
                den = d[0] * e[1] - d[1] * e[0]
                c = (p + q) / 2
                if abs(den) > 1e-6:
                    s = ((q[0] - p[0]) * e[1] - (q[1] - p[1]) * e[0]) / den
                    r = ((q[0] - p[0]) * d[1] - (q[1] - p[1]) * d[0]) / den
                    if s > 0 and r < 0:
                        c = p + d * s
                w = p * (1 - t) ** 2 + c * 2 * t * (1 - t) + q * t ** 2
                out.append(np.stack([w[:-1], w[1:]], 1))
    s = np.concatenate(out)
    return s[np.hypot(*(s[:, 1] - s[:, 0]).T) > 0.01], lanes


def block(x, z, fx, fz, w, back, front):
    """a venue's lot: w wide, `back` behind its middle, `front` before it"""
    return shapely.Polygon([(x + fx * a - fz * b, z + fz * a + fx * b) for a, b in ((front, w / 2), (front, -w / 2), (-back, -w / 2), (-back, w / 2))])


def keepouts(data):
    """[polygon], each already as big as the clearance it asks for"""
    out = []
    num = r'(-?\d+(?:\.\d+)?)'
    skip = re.compile(r'YangonLanes|StreetLife|HolyPlaces|YangonKitData|YangonRoadsideData|FirstDrive|MenuShots')
    pts = set()
    for f in glob.glob(os.path.join(SH, '*.lua')) + glob.glob(os.path.join(ROOT, 'src', 'server', '*.lua')):
        if skip.search(f):
            continue
        t = open(f, encoding='utf-8').read()
        t = re.sub(r'chips = \{.*', '', t) if f.endswith('YangonWorld.lua') else t
        # (every place the game's scripts name: spawn points, travel spots, job places, shop doors, robberies, races)
        pts |= {(float(a), float(b)) for a, b in re.findall(r'(\d{5}(?:\.\d+)?),\s*-?\d+(?:\.\d+)?,\s*(\d{5}(?:\.\d+)?)', t)}
        pts |= {(float(a), float(b)) for a, b in re.findall(r'x = (\d{5}(?:\.\d+)?),.{0,20}?z = (\d{5}(?:\.\d+)?)', t)}
    pts = [p for p in pts if 14000 < p[0] < 62000 and 5000 < p[1] < 56000]
    out += [shapely.Point(p).buffer(14) for p in pts]
    cfg = open(os.path.join(SH, 'Config.lua'), encoding='utf-8').read()
    cfg = cfg[cfg.index('Config.YangonVenues'):cfg.index('Config.Spawn')]
    for ln in cfg.split('\n'):
        m = re.search(r'x = %s, z = %s, fx = %s, fz = %s' % (num, num, num, num), ln)
        if m:
            x, z, fx, fz = map(float, m.groups())
            g = lambda k, d: float((re.search(r'\b%s = %s' % (k, num), ln) or [0, d])[1])
            s = g('size', 216 if 'inside' not in ln else 2 * g('hd', 50))
            w = g('w', s if 'inside' not in ln else 2 * g('hw', 60))
            out.append(block(x, z, fx, fz, w + 24, s / 2 + 12, s / 2 + 12))
            out.append(block(x, z, fx, fz, min(w, 90), 0, max(s / 2 + 70, g('kerbDepth', 0) + 25)))
    wld = open(os.path.join(SH, 'YangonWorld.lua'), encoding='utf-8').read()
    for m in re.finditer(r'x = %s, y = %s, z = %s, fx = %s, fz = %s, w = (\d+), d = (\d+)' % ((num,) * 5), wld):   # house lots
        x, _, z, fx, fz, w, d = map(float, m.groups())
        out.append(block(x, z, fx, fz, w + 16, d / 2 + 8, d / 2 + 40))
    m = re.search(r'site = \{ x = %s, z = %s, fx = %s, fz = %s' % ((num,) * 4), wld)
    x, z, fx, fz = map(float, m.groups())
    out.append(block(x, z, fx, fz, 240, 120, 170))
    # the police station, the prison, the taxi rank and the parcel depot (shared/JailData, PrisonData: J.Frame)
    j = open(os.path.join(SH, 'JailData.lua'), encoding='utf-8').read()
    f = list(map(float, re.search(r'fromMatrix\(v\(%s, %s, %s\), v\(%s, 0, %s\), Vector3.yAxis, v\(%s, 0, %s\)\)' % ((num,) * 7), j).groups()))
    w = lambda a, b: (f[0] + a * f[3] + b * f[5], f[2] + a * f[4] + b * f[6])
    out.append(shapely.Polygon([w(-520, -45), w(130, -45), w(130, 345), w(-520, 345)]))
    rs = open(os.path.join(SH, 'YangonRoadsideData.lua'), encoding='utf-8').read()
    gates = [tuple(map(float, q.split(','))) for q in re.search(r'Gates = "([^"]*)"', rs)[1].split()]
    stops = [tuple(map(float, q.split(',')[:2])) for q in re.search(r'Stops = "([^"]*)"', rs)[1].split()]
    out += [shapely.Point(p).buffer(16) for p in gates] + [shapely.Point(p).buffer(26) for p in stops]
    out += [shapely.Point(d['x'], d['z']).buffer(d['hw'] + 20) for d in data['driveways']]
    # pagodas: 60 studs from every gate in or at a holy place, from the small ones' own walls and from Shwedagon's hill
    h = open(os.path.join(SH, 'HolyPlaces.lua'), encoding='utf-8').read()
    h = np.array([float(q) for q in re.findall(r'\d+', h[h.index('local C = {'):h.index('local CELL')])]).reshape(-1, 3)
    g = np.array(gates)
    for x, z, r in h:
        out += [shapely.Point(p).buffer(62) for p in g[np.hypot(g[:, 0] - x, g[:, 1] - z) < r + 40]]
    pag = [q for ln in open(os.path.join(ROOT, 'build', 'pagodas', 'PagodaData.txt'), encoding='utf-8') for q in [ln.split('|')] if len(q) > 6]
    for f in glob.glob(os.path.join(C1, 'pagodas_P*.txt')):
        pag += [q for ln in open(f, encoding='utf-8') for q in [ln.split('|')] if len(q) > 6]
    for q in pag:
        x, z, w = float(q[2]), float(q[3]), float(q[5])
        if z > 5000:
            out.append(shapely.Point(x, z).buffer(w / 2 + 62))
    for x, z, r in ((33150, 37135, 560), (35999, 45119, 150), (35235, 17660, 200), (40337, 47395, 120)):   # Shwedagon, Sule, Kaba Aye, Botataung
        out.append(shapely.Point(x, z).buffer(r))
    # cars that stand there already: the car jobs' street stays as it is (its cars are the job), the meet, the taxi rank
    for f in ('Cars', 'Meet', 'Rank'):
        for a, b in re.findall(r'(?m)^C (-?\d+) (-?\d+) ', open(os.path.join(SH, 'YangonStreetLife%s.lua' % f), encoding='utf-8').read()):
            out.append(shapely.Point(int(a) / 10 + OX, int(b) / 10 + OZ).buffer(60 if f == 'Cars' else 25))
    return out


def solids():
    """trees and P1's own street kit: [(polygon with its clearance)], and the buildings"""
    out, houses, shops = [], [], []
    for i in range(1, 13):
        for q in json.load(open(os.path.join(C1, 'green_P%d' % i, 'trees.json'))):
            out.append((q[2], q[3], 2.0))
        for p in json.load(open(os.path.join(C1, 'buildings_P%d' % i, 'plots.json'), encoding='utf-8')):
            if len(p['poly']) >= 3:
                houses.append(shapely.Polygon(p['poly']))
                if p['arch'] in SHOPS:
                    shops.append(houses[-1])
    R = {'pole': 1.4, 'lamp': 1.4, 'sign': 1.2, 'bin': 1.5, 'fence': 3, 'signal': 3, 'stall': 6, 'tea': 8, 'trishaw': 6, 'busstop': 16}
    for q in json.load(open(os.path.join(C1, 'street_P1', 'items.json'), encoding='utf-8'))['items']:
        if q['kind'] in R:
            out.append((q['x'], q['z'], R[q['kind']]))
    a = np.array(out)
    return shapely.buffer(shapely.points(a[:, :2]), a[:, 2], quad_segs=3), shapely.make_valid(np.array(houses)), np.array(shops)


def main_poles(lanes_txt):
    """where YangonRoadside.plan stands its main-road poles: 10.5 right of the outer lane, moved -1.5 to 4.5 outwards"""
    outer, L, out = {}, [], []
    for t in lanes_txt:
        for m in re.finditer(r'road = "([^"]*)", way = (-?\d+), lane = (\d+)[^\n]*?pts = \{([^}]*)\}', t):
            v = np.array([float(q) for q in m.group(4).split(',') if q.strip()]).reshape(-1, 3)[:, [0, 2]]
            L.append((m.group(1), m.group(2), int(m.group(3)), v))
            outer[m.group(1, 2)] = max(outer.get(m.group(1, 2), 0), int(m.group(3)))
    for road, way, lane, v in L:
        if lane != outer[road, way]:
            continue
        acc = len(road.encode()) * 37 % 105
        d = np.diff(v, axis=0)
        s = np.hypot(*d.T)
        c = np.concatenate([[0], np.cumsum(s)])
        for t in np.arange(105 - acc, c[-1], 105):
            i = min(np.searchsorted(c, t, 'right') - 1, len(d) - 1)
            u = d[i] / max(s[i], 1e-6)
            p, r = v[i] + u * (t - c[i]), np.array([-u[1], u[0]])
            out += [p + r * (10.5 + o) for o in (0, -1.5, 1.5)]
    return np.array(out)


def side_poles():
    """where YangonRoadside.sideOf stands a side street's pole (one a 96 stud square, 3.5 off the road box, moved up to 12
    along the street): that whole piece of kerb"""
    b = np.load(os.path.join(MESH, 'boxes_nov.npy'))
    L = np.hypot(b[:, 3], b[:, 5])
    b, L = b[(b[:, 6] >= 10) & (b[:, 6] <= 36) & (L >= 10)], L[(b[:, 6] >= 10) & (b[:, 6] <= 36) & (L >= 10)]
    ax, az = b[:, 3] / L, b[:, 5] / L
    f = np.where((ax < -0.01) | ((np.abs(ax) <= 0.01) & (az < 0)), -1, 1)
    ax, az = ax * f, az * f
    best = {}
    for q, l, ux, uz in zip(b, L, ax, az):
        for t in np.arange(-l / 2, l / 2 + 0.01, 12):
            x, z = q[0] + ux * t - uz * (q[6] / 2 + 3.5), q[2] + uz * t + ux * (q[6] / 2 + 3.5)
            c = (x // 96, z // 96)
            d = math.hypot(x - (c[0] + 0.5) * 96, z - (c[1] + 0.5) * 96)
            if c not in best or d < best[c][0]:
                best[c] = (d, x, z, ux, uz)
    v = np.array(list(best.values()))
    return shapely.linestrings(np.stack([v[:, 1:3] - 12 * v[:, 3:5], v[:, 1:3] + 12 * v[:, 3:5]], 1))


def walkers():
    """the paths the people walk (P lines: decimetres, the first point, then steps)"""
    out = []
    for f in glob.glob(os.path.join(SH, 'YangonStreetLife*.lua')):
        for ln in open(f, encoding='utf-8'):
            if ln.startswith('P '):
                v = np.array(ln.split()[3:], float).reshape(-1, 3)
                v = np.cumsum(v, 0) / 10 + (OX, OZ, 0)
                out += [shapely.LineString(v[i:i + 8, :2]) for i in range(0, len(v) - 1, 7)]
    return out


# ---------------------------------------------------------------- stations
def weight(x, z):
    """how full a row is here (share of the kerb that can be parked on), before the map-wide limit"""
    d = np.full(len(x), 1e9)
    for cx, cz, r in ((34605, 27700, 2600), (31690, 31500, 900), (35000, 23000, 1200), (27440, 30000, 700), (28330, 32100, 700), (34050, 28900, 900), (33700, 22000, 500), (38840, 45130, 900), (39500, 46900, 800)):
        d = np.minimum(d, np.maximum(np.hypot(x - cx, z - cz) - r, 0))
    x0, z0, x1, z1 = DOWNTOWN
    dt = np.hypot(np.maximum(np.maximum(x0 - x, x - x1), 0), np.maximum(np.maximum(z0 - z, z - z1), 0))
    return dt == 0, np.minimum(d, dt)


def stations(data):
    """one row per road, side and STEP: numpy columns"""
    dk = {}
    for d in data['decks']:
        dk.setdefault(d['of'], []).append((d['from'], d['to']))
    S = collections.defaultdict(list)
    for ri, r in enumerate(data['roads']):
        q = np.array([s[:9] for s in r['s']], float)
        if len(q) < 4:
            continue
        s = np.concatenate([[0], np.cumsum(np.hypot(np.diff(q[:, 0]), np.diff(q[:, 2])))])
        t = np.arange(8, s[-1] - 8, STEP)
        if len(t) < 4:
            continue
        g = lambda k: np.interp(t, s, q[:, k])
        x, z = g(0), g(2)
        tx, tz = np.interp(t + 4, s, q[:, 0]) - np.interp(t - 4, s, q[:, 0]), np.interp(t + 4, s, q[:, 2]) - np.interp(t - 4, s, q[:, 2])
        n = np.hypot(tx, tz)
        tx, tz = tx / np.maximum(n, 1e-6), tz / np.maximum(n, 1e-6)
        # corners: the heading 30 studs before and after differs by less than 25 degrees
        a = np.unwrap(np.arctan2(tz, tx))
        k = 11
        i = np.arange(len(t))
        w = np.stack([a[np.clip(i + j, 0, len(t) - 1)] for j in range(-k, k + 1)])
        ok = (np.ptp(w, axis=0) < math.radians(25)) & (n > 7)
        for c in data['cut'].get(r['name'], []):
            if c < len(s):
                ok &= np.abs(t - s[c]) > 60
        for c0, c1 in dk.get(r['name'], []):
            ok &= (t < s[min(c0, len(s) - 1)] - 70) | (t > s[min(c1, len(s) - 1)] + 70)
        i = np.clip(np.searchsorted(s, t), 1, len(s) - 1)
        hl, hr = np.minimum(q[i, 6], q[i - 1, 6]), np.minimum(q[i, 7], q[i - 1, 7])
        wide = np.min([(hl + hr)[np.clip(np.arange(len(t)) + j, 0, len(t) - 1)] for j in range(-3, 4)], 0)   # the narrowest along the car
        ax = np.where((tx < -0.01) | ((np.abs(tx) <= 0.01) & (tz < 0)), -1, 1)   # the pole side: 1 = right of the line
        for side in (1, -1):
            S['road'].append(np.full(len(t), ri)); S['side'].append(np.full(len(t), side)); S['t'].append(t)
            S['x'].append(x); S['z'].append(z); S['y'].append(g(1)); S['tx'].append(tx); S['tz'].append(tz)
            S['h'].append(hr if side == 1 else hl); S['o'].append(hl if side == 1 else hr); S['ok'].append(ok)
            S['main'].append(np.full(len(t), r['kind'] != 'street')); S['pole'].append(ax == side)
            S['walk'].append(np.full(len(t), r.get('walkR' if side == 1 else 'walkL') or 0.0))
            S['walk2'].append(np.full(len(t), r.get('walkL' if side == 1 else 'walkR') or 0.0))
            S['wide'].append(wide)
    return {k: np.concatenate(v) for k, v in S.items()}


def mouths(data):
    """where two roads' carriageways meet (each 1 wider, ends 2 longer)"""
    G, own = [], []
    for ri, r in enumerate(data['roads']):
        q = np.array([s[:9] for s in r['s']], float)
        for a in range(0, len(q) - 1, 12):   # short pieces: small boxes for the tree
            p = q[a:a + 13]
            if len(p) < 2:
                continue
            h = max(p[:, 6].max(), p[:, 7].max()) + 1
            G.append(shapely.LineString(p[:, [0, 2]]).buffer(h, cap_style='flat' if a and a + 13 < len(q) else 'square' if h < 3 else 'flat'))
            own.append(ri)
    for r in data['roundabouts']:
        G.append(shapely.Point(r['c'][0], r['c'][2]).buffer(r['r_out'] + 2)); own.append(-1 - len(G))
    G, own = shapely.make_valid(np.array(G)), np.array(own)
    i, j = STRtree(G).query(G, predicate='intersects')
    m = (own[i] < own[j])
    M = shapely.intersection(G[i[m]], G[j[m]])
    A = shapely.area(M)
    return M[A > 0.2]


# ---------------------------------------------------------------- one cell of the map
def init():
    global P
    P = pickle.load(open(os.path.join(OUT, 'pre.pkl'), 'rb'))
    P['tree'] = {k: STRtree(v) for k, v in P['geo'].items()}
    seg = P['seg']
    P['ltree'] = STRtree(shapely.linestrings(seg))


def mesh(gx, gz, pad=48.0):
    """the triangles that look up, by group (road, pave, median, zebra), of a cell and its rim"""
    out = collections.defaultdict(list)
    for x in (gx - 1, gx, gx + 1):
        for z in (gz - 1, gz, gz + 1):
            for d in ('npz', 'kp', 'mg'):
                f = os.path.join(MESH, d, '%dx%d.npz' % (x, z))
                if not os.path.exists(f):
                    continue
                Z = np.load(f)
                for k in Z.files:
                    t = Z[k]
                    if not len(t):
                        continue
                    n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
                    m = np.abs(n[:, 1]) > 0.5 * np.linalg.norm(n, axis=1)
                    m &= (np.abs(n[:, 1]) > 1e-4)
                    m &= (t[:, :, 0].max(1) > gx * CELL - pad) & (t[:, :, 0].min(1) < (gx + 1) * CELL + pad)
                    m &= (t[:, :, 2].max(1) > gz * CELL - pad) & (t[:, :, 2].min(1) < (gz + 1) * CELL + pad)
                    out['road' if d == 'npz' else 'pave' if d == 'kp' else 'median'].append(t[m])
    return {k: np.concatenate(v) for k, v in out.items()}


def height(T, tree, p, near):
    """the mesh height at p nearest to `near`, nan where there is none; the second value: another level is there too"""
    y, two = np.full(len(p), np.nan), np.zeros(len(p), bool)
    i, j = tree.query(shapely.points(p), predicate='intersects')
    v = lift(T[j], p[i])
    d = np.abs(v - near[i])
    m = np.isfinite(d)
    i, v, d = i[m], v[m], d[m]
    o = np.argsort(-d, kind='stable')
    y[i[o]] = v[o]
    two[i[np.abs(v - y[i]) > 0.9]] = True
    return y, two


def cell(job):
    (gx, gz), S = job
    n = len(S['x'])
    mode, up, Y = np.zeros(n, 'U1'), np.zeros(n), np.zeros(n)
    M = mesh(gx, gz)
    if 'road' not in M or 'pave' not in M:
        return mode, up, Y, np.full(n, 2), collections.Counter()
    st = collections.Counter()
    rp = shapely.polygons(M['road'][:, :, [0, 2]])
    rt = STRtree(rp)
    road = shapely.union_all(shapely.buffer(rp, 0.03, join_style='mitre'))
    pt = STRtree(shapely.polygons(M['pave'][:, :, [0, 2]]))
    pave = shapely.union_all(shapely.buffer(shapely.polygons(M['pave'][:, :, [0, 2]]), 0.03, join_style='mitre'))
    med = STRtree(shapely.polygons(M['median'][:, :, [0, 2]])) if 'median' in M else None
    shapely.prepare(road); shapely.prepare(pave)
    nx, nz = -S['tz'] * S['side'], S['tx'] * S['side']          # towards this kerb
    wide = S['wide']
    U_IN = CAR_W / 2 - UPS[0]                                    # what a half-up car takes of the road
    R_IN = CAR_W + KERB_GAP
    tries = [('R', 0.0)] + [('U', c) for c in UPS]
    left = S['ok'].copy()
    on = lambda d: shapely.covers(road, shapely.points(S['x'] + nx * d, S['z'] + nz * d))
    gap = np.where(on(S['h'] + 1.4) | on(-S['o'] - 1.4), 2, np.where(on(S['h'] - 0.2) & on(0.2 - S['o']), 0, 1))
    for md, c in tries:
        inn = R_IN if md == 'R' else CAR_W / 2 - c
        if md == 'R':
            want = ~S['main'] & (S['pole'] & (wide - inn - U_IN >= FREE) | (wide >= 2 * R_IN + FREE))
        else:
            both = wide - 2 * inn >= FREE                        # room for a row on the other side too
            across = np.zeros(n)                                # what a row on the other side takes of the road
            for c2 in UPS[::-1]:
                w = CAR_W / 2 - c2
                across = np.where((S['walk2'] >= c2 + 2.95) & (wide - w >= FREE), w, across)
            want = np.where(S['main'], both, np.where(S['pole'], wide - inn - across >= FREE, wide - inn >= FREE))
            want &= S['walk'] >= c + 2.95
            want &= ~(~S['main'] & (wide >= R_IN + U_IN + FREE) & (S['pole'] | (inn > U_IN + 0.01)))   # (across from a car on the road)
        k = np.flatnonzero(left & want)
        if not len(k):
            continue
        off = S['h'][k] - (KERB_GAP + CAR_W / 2) if md == 'R' else S['h'][k] + c
        x, z = S['x'][k] + nx[k] * off, S['z'][k] + nz[k] * off
        B = boxes(x, z, S['tx'][k], S['tz'][k], CAR_L, CAR_W)
        ok = np.ones(len(k), bool)

        def rule(name, bad):
            st[md + ' ' + name] += int((ok & bad).sum())
            ok[bad] = False
        far = lambda q, B, d: np.isin(np.arange(len(B)), P['tree'][q].query(B, predicate='dwithin' if d else 'intersects', **({'distance': d} if d else {}))[0])
        rule('mouth', far('mouth', B, MOUTH))
        rule('zebra', far('zebra', B, MOUTH))
        rule('deck', far('deck', B, 12.0))
        rule('place', far('keep', B, 0))
        rule('house', far('house', B, 0.5))
        rule('solid', far('solid', B, 0))
        rule('lane', np.isin(np.arange(len(B)), P['ltree'].query(B, predicate='dwithin', distance=LANE_CLEAR + (0.3 if md == 'R' else 0))[0]))
        if md == 'U':
            rule('pole', far('pole', B, 1.0) & S['main'][k])
            rule('side pole', far('side pole', B, 1.6) & S['pole'][k])
            # (29 Dec: no walkers in the game since 28 Dec, so half-up cars may stand on their old paths: lanes are full on both sides)
        q = S['main'][k]
        rule('no shop', q & ~far('shop', B, 22.0))
        i = np.flatnonzero(ok)
        k, x, z, B = k[i], x[i], z[i], B[i]
        if not len(k):
            continue
        ok = np.ones(len(k), bool)
        fx, fz, sx, sz = S['tx'][k], S['tz'][k], nx[k], nz[k]
        near = S['y'][k]
        P2 = lambda a, b: np.stack([x + fx * a + sx * b, z + fz * a + sz * b], 1)   # along the car, towards the kerb
        if med is not None:
            rule('median', np.isin(np.arange(len(B)), med.query(B, predicate='intersects')[0]))
        if md == 'R':
            rule('off road', ~shapely.covers(road, boxes(x, z, fx, fz, CAR_L, CAR_W + 0.55)))
            rule('kerb', np.isin(np.arange(len(B)), pt.query(boxes(x, z, fx, fz, CAR_L, CAR_W + 0.55), predicate='intersects')[0]))
            W = [height(M['road'], rt, P2(a, b), near) for a, b in ((0, 0), (4.6, 2.3), (4.6, -2.3), (-4.6, 2.3), (-4.6, -2.3), (6.5, 0), (-6.5, 0))]
            y = W[0][0]
        else:
            m = (inn - 0.12) / 2
            cx, cz = x - sx * (CAR_W / 2 - m), z - sz * (CAR_W / 2 - m)
            rule('off road', ~shapely.covers(road, boxes(cx, cz, fx, fz, CAR_L, 2 * m)))
            m = (CAR_W - inn - 0.1) / 2
            cx, cz = x + sx * (CAR_W / 2 - m), z + sz * (CAR_W / 2 - m)
            rule('pavement', ~shapely.covers(pave, boxes(cx, cz, fx, fz, CAR_L, 2 * m - 0.1)))
            e = -(CAR_W / 2 - inn / 2)                              # the middle of its strip on the road
            W = [height(M['road'], rt, P2(a, e), near) for a in (0, 4.6, -4.6, 6.5, -6.5)]
            y = W[0][0]
            for a in (4.6, -4.6):
                v = height(M['pave'], pt, P2(a, 2.3), near + 0.5)[0]
                rule('step', ~(np.abs(v - y - 0.5) < 0.25))
        w = np.stack([v[0] for v in W])
        rule('levels', np.any([v[1] for v in W], axis=0) | ~np.isfinite(w).all(0))
        mid = (np.nanmax(w[1:], 0) + np.nanmin(w[1:], 0)) / 2 if len(w) else y
        rule('height', (np.abs(y - near) > 1.5) | (np.abs(mid - y) > 0.06))
        rule('slope', np.nanmax(np.abs(w[1:5 if md == 'R' else 3] - y), 0) > SLOPE)
        i = k[ok]
        mode[i], up[i], Y[i], left[i] = md, c, y[ok], False
        st[md + ' good'] += len(i)
    return mode, up, Y, gap, st


# ---------------------------------------------------------------- the rows
def pick(rng, W):
    r = rng.random()
    for k, w in W:
        r -= w
        if r <= 0:
            return k
    return W[0][0]


def colour(rng):
    r = rng.random()
    return rng.randint(1, 6) if r < 0.70 else rng.randint(7, 10) if r < 0.88 else 11


def rows(S, data, scale):
    """[car], fills every run of good stations; scale thins the outskirts"""
    dt, dist = weight(S['x'], S['z'])
    cars = []
    use = collections.Counter()
    key = S['road'] * 2 + (S['side'] > 0)
    cut = np.flatnonzero(np.diff(key)) + 1
    for a, b in zip(np.r_[0, cut], np.r_[cut, len(key)]):
        r = data['roads'][S['road'][a]]
        side = int(S['side'][a])
        rng = random.Random('%s|%d|%.0f|%d' % (r['name'], S['road'][a], S['x'][a], side))
        good = S['mode'][a:b] != ''
        if not good.any():
            continue
        base = rng.uniform(0.40, 0.60)
        kind, kept = 'E', False
        front, hole, left = None, 0.0, 0       # the last car's nose; the hole after it; cars left in this cluster
        for i in range(a, b):
            if not good[i - a]:
                continue
            area = 'downtown' if dt[i] else 'main' if S['main'][i] else 'near' if dist[i] < 1 else 'far'
            use[area] += STEP
            if S['main'][i]:
                f = 0.5 if dt[i] or dist[i] < 1 else 0.5 * scale * math.exp(-dist[i] / 4000)
            elif dt[i]:
                f = 0.88
            else:
                f = base if dist[i] < 1 else max(base * scale * math.exp(-dist[i] / 3500), 0.03 * scale)
            if front is None or S['t'][i] - front > max(hole, 0) + 60:      # a new run: where its first cluster starts
                front = S['t'][i] - CAR_L / 2
                full = f > 0.8
                left = rng.randint(4, 14) if full else rng.randint(2, 6)
                hole = rng.uniform(-17 * left, left * 17 * (1 - f) / f)          # anywhere in the row's pattern
                if hole < 0:
                    left, hole = max(1, left - int(-hole / 17)), rng.uniform(0, 8)
            kind = kind if i > a and kept else pick(rng, KIND_W)
            kept = True
            L = LENGTHS[kind]
            late = S['t'][i] - (front + hole + L / 2)
            if late < 0:
                continue
            late = late if late < STEP and i > a and good[i - 1 - a] and S['mode'][i - 1] == S['mode'][i] and S['up'][i - 1] == S['up'][i] else 0.0
            kept = False
            md, c = S['mode'][i], S['up'][i]
            nx, nz = -S['tz'][i] * side, S['tx'][i] * side
            v = late / STEP                                     # (between this station and the one before)
            at = lambda k: S[k][i] * (1 - v) + S[k][i - 1] * v
            off = at('h') - (KERB_GAP + CAR_W / 2) - rng.uniform(0, 0.2) if md == 'R' else at('h') + c
            x, z = at('x') + nx * off, at('z') + nz * off
            fx, fz = S['tx'][i] * side, S['tz'][i] * side        # right-hand traffic: each kerb faces its own way
            if r.get('oneway'):
                fx, fz = S['tx'][i], S['tz'][i]
            if rng.random() < 0.1:
                fx, fz = -fx, -fz
            yaw = math.degrees(math.atan2(-fx, -fz)) + (rng.uniform(-1.9, 1.9) if md == 'R' else rng.uniform(-0.4, 0.4))
            w = math.radians(yaw)
            u = 0 if md == 'R' else 1 if math.cos(w) * nx - math.sin(w) * nz > 0 else -1
            cars.append((x, z, at('Y'), (yaw + 180) % 360 - 180, kind, colour(rng), u, area))
            use[area + ' cars'] += 1
            use[area + ' filled'] += L + 2.6
            front = S['t'][i] - late + L / 2
            hole = rng.uniform(1.5, 5)
            left -= 1
            if left <= 0:              # the cluster is full: a hole that keeps the row at its share
                n = rng.randint(4, 14) if f > 0.8 else rng.randint(2, 6) if f > 0.25 else rng.randint(1, 4)
                hole += rng.uniform(0.6, 1.4) * n * 17 * (1 - f) / f
                left = n
    return cars, use


def far_apart(cars):
    """no two cars nearer than 1 stud (two streets' rows, both kerbs of a narrow one)"""
    A = np.array([c[:4] for c in cars], float)
    w = np.radians(A[:, 3])
    B = boxes(A[:, 0], A[:, 1], -np.sin(w), -np.cos(w), np.array([LENGTHS[c[4]] for c in cars]), CAR_W)
    i, j = STRtree(B).query(B, predicate='dwithin', distance=1.0)
    out = {int(b) for a, b in zip(i, j) if a < b}
    return [c for k, c in enumerate(cars) if k not in out], len(out)


def write(cars):
    cars = sorted(cars, key=lambda c: (c[0] // 1024, c[1] // 1024, c[1]))
    lines = ['C %d %d %d %d %s %d %d' % (round((c[0] - OX) * 10), round((c[1] - OZ) * 10), round(c[2] * 10), round(c[3] * 10), c[4], c[5], c[6]) for c in cars]
    chunks, cur, n = [], [], 0
    for ln in lines:
        if n + len(ln) + 1 > MAX_CHARS:
            chunks.append(cur)
            cur, n = [], 0
        cur.append(ln)
        n += len(ln) + 1
    chunks.append(cur)
    for f in glob.glob(os.path.join(SH, 'YangonStreetLifeParked*.lua')):
        os.remove(f)
    for k, ch in enumerate(chunks):
        t = ('-- generated by tools/yangon/city/parked_1to1.py (28 Dec 2026, the 1:1 map\'s parked cars; OpenStreetMap contributors, ODbL): part %d of %d, do not edit\n'
             '-- C x*10 z*10 ground*10 yaw*10 kind colour up, origin { %d, %d } (client/YangonStreetLife)\nreturn [==[\n%s\n]==]\n') % (k + 1, len(chunks), OX, OZ, '\n'.join(ch))
        open(os.path.join(SH, 'YangonStreetLifeParked%d.lua' % (k + 1)), 'w', encoding='utf-8', newline='\n').write(t)
    return len(chunks), sum(map(len, lines))


def drop():
    """--drop: the cars the test (parked_1to1_test.py, build/parked/test.json) finds wrong go out of the written files"""
    bad = {tuple(p) for k, v in json.load(open(os.path.join(OUT, 'test.json'))).items() if not k.startswith(('files', '1 in 10')) for p in v}
    cars, n = [], 0
    for f in glob.glob(os.path.join(SH, 'YangonStreetLifeParked*.lua')):
        for ln in open(f, encoding='utf-8'):
            b = ln.split()
            if b and b[0] == 'C':
                x, z = int(b[1]) / 10 + OX, int(b[2]) / 10 + OZ
                if (round(x, 1), round(z, 1)) in bad:
                    n += 1
                else:
                    cars.append((x, z, int(b[3]) / 10, int(b[4]) / 10, b[5], int(b[6]), int(b[7])))
    print(n, 'cars taken out,', len(cars), 'left,', write(cars))


def main():
    t0 = time.time()
    if '--drop' in sys.argv:
        return drop()
    say = lambda *a: print('%5.0f s' % (time.time() - t0), *a, flush=True)
    os.makedirs(OUT, exist_ok=True)
    data = json.load(open(os.path.join(C1, 'roads05_LP1to12', 'roads.json'), encoding='utf-8'))
    pre = os.path.join(OUT, 'stations.pkl')
    if '--rows' not in sys.argv:
        S = stations(data)
        say(len(S['x']), 'stations')
        seg, _ = lane_segments()
        solid, house, shop = solids()
        zeb = [shapely.box(t[:, 0].min(), t[:, 2].min(), t[:, 0].max(), t[:, 2].max()) for f in glob.glob(os.path.join(MESH, 'npz', '*.npz')) for k, v in np.load(f).items() if k == 'LZ' for t in v]
        A = np.load(os.path.join(MESH, '_all.npz'))
        zeb += list(shapely.polygons(A['LZ'][:, :, [0, 2]]))
        deck = [shapely.LineString([(q[0], q[2]) for q in d['s']]).buffer(d['half'] + 2) for d in data['decks'] if len(d['s']) > 1]
        br = np.concatenate([A[k] for k in ('B', 'BR', 'BG')])
        deck += list(shapely.box(br[:, :, 0].min(1), br[:, :, 2].min(1), br[:, :, 0].max(1), br[:, :, 2].max(1)))
        txt = [open(os.path.join(SH, 'YangonLanes1to1_%d.lua' % k), encoding='utf-8').read() for k in range(1, 31)]
        geo = {'mouth': mouths(data), 'zebra': zeb, 'deck': deck, 'keep': keepouts(data), 'house': house, 'solid': solid, 'shop': shop,
               'pole': shapely.points(main_poles(txt)), 'side pole': side_poles(), 'walk': walkers()}
        say({k: len(v) for k, v in geo.items()}, len(seg), 'lane pieces')
        pickle.dump({'geo': {k: np.array(v) for k, v in geo.items()}, 'seg': seg}, open(os.path.join(OUT, 'pre.pkl'), 'wb'))
        # all but the junctions' own middles (the kerbs beside them tell where a rounded corner starts)
        n = len(S['x'])
        S['mode'], S['up'], S['Y'], S['gap'] = np.zeros(n, 'U1'), np.zeros(n), np.zeros(n), np.zeros(n, int)
        hit = STRtree(geo['mouth']).query(shapely.points(S['x'], S['z']), predicate='dwithin', distance=3)[0]
        send = np.ones(n, bool)
        send[hit] = False
        S['ok'] &= send
        i = np.flatnonzero(send)
        gx, gz = (S['x'][i] // CELL).astype(int), (S['z'][i] // CELL).astype(int)
        by = collections.defaultdict(list)
        for k, c in zip(i, zip(gx, gz)):
            by[c].append(k)
        jobs = sorted(((c, np.array(k)) for c, k in by.items()), key=lambda j: -len(j[1]))
        cols = ('x', 'z', 'y', 'tx', 'tz', 'h', 'o', 'side', 'main', 'pole', 'walk', 'walk2', 'wide', 'ok')
        say(len(i), 'left for', len(jobs), 'cells')
        st = collections.Counter()
        with Pool(4, init) as p:
            for (c, k), (md, up, Y, gap, s) in zip(jobs, p.imap(cell, (((c, {q: S[q][k] for q in cols}) for c, k in jobs)), chunksize=2)):
                S['mode'][k], S['up'][k], S['Y'][k], S['gap'][k] = md, up, Y, gap
                st += s
        # an opening in either kerb within 24 studs, a street narrower than its data beside the car
        key = S['road'] * 2 + (S['side'] > 0)
        out = np.zeros(n, bool)
        for d in range(-12, 13):
            i = np.arange(max(0, -d), min(n, n - d))
            out[i] |= (key[i] == key[i + d]) & ((S['gap'][i + d] == 2) | ((S['gap'][i + d] == 1) & (abs(d) <= 3)))
        st['kerb open or narrow'] = int((out & (S['mode'] != '')).sum())
        S['mode'][out] = ''
        say(dict(sorted(st.items())))
        pickle.dump(S, open(pre, 'wb'))
    S = pickle.load(open(pre, 'rb'))
    scale = 1.0
    for _ in range(20):
        cars, use = rows(S, data, scale)
        if len(cars) <= MAXCARS:
            break
        scale *= 0.95 * (MAXCARS - len(cars) + use['far cars']) / use['far cars']      # only the outskirts give way
    cars, gone = far_apart(cars)
    n, size = write(cars)
    for a in ('downtown', 'near', 'far', 'main'):
        say('%-9s %6d cars, %7.0f studs of kerb, %2.0f%% full' % (a, use[a + ' cars'], use[a], 100 * use[a + ' filled'] / max(use[a], 1)))
    say(len(cars), 'cars (%d too near another taken out),' % gone, n, 'modules,', size, 'characters, outskirts x%.2f' % scale)


if __name__ == '__main__':
    main()

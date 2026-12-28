"""footway_1to1.py (28 Dec 2026): what stands on Yangon's pavements: src/shared/YangonStreetLifeFootway<k>.lua, one line a group:
    G x*10 z*10 ground*10 yaw*10 kind          origin { 27900, -6500 } like the parked cars; kinds: KIND below
x, z = the middle of the group's back edge (it stands against the house front, or on the pavement's rear edge where the house is
further back); its front looks along (-sin yaw, -cos yaw), at the street, as the cars' noses do.
Downtown and the area round the start only. Roads, kerbs, houses, trees, poles, stops, gates, venues, pagodas: parked_1to1.py's own
(build/parked/pre.pkl and stations.pkl, made by it); cars: every C line of the Parked modules and the older ones.
  1. each STEP studs on both kerbs: how wide the pavement really is (the mesh in the place), how far the house front is
  2. a stretch with shop fronts is busy (a group each 7-9 m), any other is quiet (each 13-15 m)
  3. the kind is drawn by street, never the one of a neighbour within NEAR studs; its true outline is tested, then its ground height

    sh tools/swarm/slot.sh python tools/yangon/city/footway_1to1.py        (then footway_1to1_test.py)
"""
import collections, glob, json, math, os, pickle, random, re, sys, time
import numpy as np
import shapely
from shapely import STRtree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import parked_1to1 as P

AREA = (P.DOWNTOWN, (34700, 27700, 3000))
KIND = dict(T='FTW_tea', S='FTW_snack', C='FTW_cart', P='FTW_plants', B='FTW_baskets', W='FTW_bottles', D='FTW_board', E='FTW_power')
BUSY = dict(S=.20, T=.18, C=.15, B=.17, W=.09, D=.10, P=.06, E=.05)
QUIET = dict(P=.42, W=.18, D=.18, B=.07, T=.07, E=.08)
SIZE = json.load(open(os.path.join(P.ROOT, 'build', 'dress28', 'footway', 'size.json')))
FREE, STRIP, YARD, NEAR = 3.0, 3.2, 12.0, 60.0      # walkers' way; a strip this narrow between pavement and house is stood on; the furthest house; neighbours
STEP = P.STEP
UMB = 1.0                                           # the cart's umbrella keeps this far behind the kerb


def dims(k):
    """left, right, depth on the ground (the cart's umbrella hangs above heads and counts only against the kerb)"""
    s = SIZE[KIND[k]]
    return s['lo'][0], s['hi'][0], (3.65 if k == 'C' else -s['lo'][2]), -s['lo'][2]


def foot(x, z, nx, nz, k, grow=0.):
    """outline on the ground; n = from the street to the house. Seen with the back to the house, +x of the mesh is to the right hand"""
    lo, hi, d, _ = dims(k)
    rx, rz = nz, -nx                                # CFrame.Angles(0, yaw, 0).RightVector for a front at -n
    lo, hi, d = lo - grow, hi + grow, d + grow
    return shapely.Polygon([(x + rx * a - nx * b, z + rz * a - nz * b) for a, b in ((lo, -grow), (hi, -grow), (hi, d), (lo, d))])


def cars():
    """[outline] of every car that is parked"""
    A = []
    for f in glob.glob(os.path.join(P.SH, 'YangonStreetLife*.lua')):
        for a in re.findall(r'(?m)^C (-?\d+) (-?\d+) (-?\d+) (-?\d+) (\w)', open(f, encoding='utf-8').read()):
            A.append((int(a[0]) / 10 + P.OX, int(a[1]) / 10 + P.OZ, math.radians(int(a[3]) / 10), P.LENGTHS.get(a[4], 16)))
    A = np.array(A)
    return P.boxes(A[:, 0], A[:, 1], -np.sin(A[:, 2]), -np.cos(A[:, 2]), A[:, 3], P.CAR_W)


def inside(x, z):
    a, c = AREA
    return ((x > a[0]) & (z > a[1]) & (x < a[2]) & (z < a[3])) | (np.hypot(x - c[0], z - c[1]) < c[2])


def measure(S, house):
    """per station: pavement start and end past the road's edge, house front, from the meshes in the place"""
    n = len(S['x']); a, w, d = np.full(n, 99.), np.zeros(n), np.full(n, 99.)
    nx, nz = -S['tz'] * S['side'], S['tx'] * S['side']; E = np.stack([S['x'] + nx * S['h'], S['z'] + nz * S['h']], 1); U = np.stack([nx, nz], 1)
    L = shapely.linestrings(np.stack([E, E + U * 60], 1)); i, j = house.query(L, predicate='intersects')
    np.minimum.at(d, i, shapely.distance(shapely.points(E[i]), shapely.intersection(L[i], house.geometries[j])))
    gx, gz = (S['x'] // P.CELL).astype(int), (S['z'] // P.CELL).astype(int); off = np.arange(-.5, 24, .25); M = {}
    for c in sorted(set(zip(gx, gz))):
        m = P.mesh(*c)
        if 'pave' not in m or 'road' not in m: continue
        k = np.flatnonzero((gx == c[0]) & (gz == c[1])); M[c] = m
        pv = shapely.union_all(shapely.buffer(shapely.polygons(m['pave'][:, :, [0, 2]]), .03, join_style='mitre')); shapely.prepare(pv)
        q = E[k][:, None] + U[k][:, None] * off[None, :, None]; on = shapely.contains_xy(pv, q[..., 0], q[..., 1])
        first = on.argmax(1); run = np.array([(~r[f:]).argmax() if not r[f:].all() else len(r) - f for r, f in zip(on, first)])
        ok = on.any(1); a[k[ok]] = off[first[ok]]; w[k[ok]] = run[ok] * .25; M[c]['union'] = pv
    return a, w, d, nx, nz, E, M


def main():
    t0 = time.time(); say = lambda *q: print('%4.0f s' % (time.time() - t0), *q, flush=True)
    S = pickle.load(open(os.path.join(P.OUT, 'stations.pkl'), 'rb')); keep = inside(S['x'], S['z']); S = {k: v[keep] for k, v in S.items()}
    G = pickle.load(open(os.path.join(P.OUT, 'pre.pkl'), 'rb'))['geo']; T = {k: STRtree(G[k]) for k in ('mouth', 'zebra', 'deck', 'keep', 'house', 'solid', 'shop', 'pole', 'side pole')}
    T['car'] = STRtree(cars()); say(len(S['x']), 'stations,', len(T['car'].geometries), 'cars')
    a, w, d, nx, nz, E, M = measure(S, T['house']); say('pavements and house fronts measured')
    at = E + np.stack([nx, nz], 1) * np.minimum(d, 40)[:, None]; shop = np.zeros(len(a), bool); shop[T['shop'].query(shapely.points(at), predicate='dwithin', distance=1.)[0]] = True
    key = S['road'] * 2 + (S['side'] > 0); cut = np.flatnonzero((np.diff(key) != 0) | (np.abs(np.diff(S['t'])) > STEP * 1.5)) + 1
    ground = {}; st = collections.Counter(); out = []; grid = collections.defaultdict(list)
    CLEAR = {'mouth': 6., 'zebra': 6., 'deck': 2., 'keep': 0., 'house': 0., 'solid': .2, 'pole': 1.2, 'side pole': .9, 'car': .8}
    order = np.r_[0, cut]; runs = sorted(zip(order, np.r_[cut, len(key)]), key=lambda r: S['main'][r[0]])       # lanes first, then the main roads
    for lo, hi in runs:
        rng = random.Random('footway|%d|%d|%.0f' % (S['road'][lo], S['side'][lo], S['x'][lo])); nxt = S['t'][lo] + rng.uniform(4, 24); last = None
        for i in range(lo, hi):
            if S['t'][i] < nxt: continue
            q = slice(max(lo, i - 15), min(hi, i + 16)); busy = shop[q].mean() > .5
            end = a[i] + w[i]; gap = d[i] - end
            if a[i] > 1.2 or w[i] < 2.4: st['no pavement'] += 1; continue
            if gap > YARD or gap < -1.5: st['no house front'] += 1; continue
            wall = gap <= STRIP; back = (d[i] if wall else end) - rng.uniform(.08, .25)                            # how far behind the road's edge the back stands
            room = back - a[i]; W = BUSY if busy else QUIET
            near = [g for u in (-1, 0, 1) for v in (-1, 0, 1) for g in grid[int(E[i, 0] // 64) + u, int(E[i, 1] // 64) + v]]
            x, z = E[i, 0] + nx[i] * back, E[i, 1] + nz[i] * back
            if any(math.hypot(g[0] - x, g[1] - z) < 20.5 for g in near): st['too near another street\'s'] += 1; continue
            c = (int(S['x'][i] // P.CELL), int(S['z'][i] // P.CELL))
            if c not in M: st['no mesh'] += 1; continue
            taken = {g[4] for g in near if math.hypot(g[0] - x, g[1] - z) < NEAR} | {last}
            taken |= {'E'} if any(g[4] == 'E' and math.hypot(g[0] - x, g[1] - z) < 130 for g in near) else set()
            fit = [k for k in W if k not in taken and room >= dims(k)[2] + (FREE if room >= 6.5 else .15) and room >= (dims(k)[3] + UMB if k == 'C' else 0)]
            if not fit: st['too narrow'] += 1; continue
            done = False
            while fit and not done:                                                     # draw a kind; if its outline does not fit here, the next
                k = rng.choices(fit, [W[q] for q in fit])[0]; fit.remove(k); F = foot(x, z, nx[i], nz[i], k)
                bad = next((n for n, r in CLEAR.items() if len(T[n].query(F if n != 'house' else F.buffer(-.04), predicate='dwithin' if r else 'intersects', **({'distance': r} if r else {})))), None)
                if bad: st[bad] += 1; continue
                pv = M[c]['union']; loose = F.difference(pv)
                if loose.area > .02:                                                  # only the strip along the wall may be without pavement
                    if not wall or loose.area > (max(gap, 0) + .5) * (dims(k)[1] - dims(k)[0]) or shapely.distance(loose, shapely.Point(E[i])) < end - .6: st['off the pavement'] += 1; continue
                if c not in ground: ground[c] = [(M[c][n], STRtree(shapely.polygons(M[c][n][:, :, [0, 2]]))) for n in ('pave', 'road')]
                (tp, tr), (rp, rr) = ground[c]
                if len(rr.query(F, predicate='intersects')) and any(shapely.intersection(rr.geometries[j], F).area > .01 for j in rr.query(F, predicate='intersects')): st['on the road'] += 1; continue
                L, R, D, _ = dims(k); rx, rz = nz[i], -nx[i]; b0 = back - min(back, end - .3)                      # heights at the corners that lie on the pavement
                p = np.array([(x + rx * u - nx[i] * v, z + rz * u - nz[i] * v) for u in (L + .1, 0, R - .1) for v in (b0 + .05, max(D - .1, b0 + .1))])
                y, two = P.height(tp, tr, p, np.full(len(p), S['y'][i] + .5)); g = y[np.isfinite(y)]
                if len(g) < 4 or two.any() or np.ptp(g) > .45 or abs(np.median(g) - S['y'][i]) > 2: st['ground'] += 1; continue
                yaw = math.degrees(math.atan2(nx[i], nz[i])); rec = (x, z, float((g.max() + g.min()) / 2), yaw, k, busy, room - dims(k)[2], bool(wall))
                out.append(rec); grid[int(x // 64), int(z // 64)].append(rec); last = k; done = True; st['placed'] += 1
                nxt = S['t'][i] + (rng.uniform(21, 25) if busy else rng.uniform(39, 44))
    say(dict(st)); return out, S, (a, w, d, shop)


def write(rows):
    rows = sorted(rows, key=lambda c: (c[0] // 1024, c[1] // 1024, c[1])); L = ['G %d %d %d %d %s' % (round((r[0] - P.OX) * 10), round((r[1] - P.OZ) * 10), round(r[2] * 10), round(r[3] * 10), r[4]) for r in rows]
    parts, cur, n = [], [], 0
    for ln in L:
        if n + len(ln) + 1 > P.MAX_CHARS - 600: parts.append(cur); cur, n = [], 0
        cur.append(ln); n += len(ln) + 1
    parts.append(cur)
    for f in glob.glob(os.path.join(P.SH, 'YangonStreetLifeFootway*.lua')): os.remove(f)
    for k, c in enumerate(parts):
        t = ('-- generated by tools/yangon/city/footway_1to1.py (28 Dec 2026, what stands on the pavements; OpenStreetMap contributors, ODbL): part %d of %d, do not edit\n'
             '-- G x*10 z*10 ground*10 yaw*10 kind (%s), origin { %d, %d }: the middle of the back edge\nreturn [==[\n%s\n]==]\n') % (k + 1, len(parts), ' '.join(a + '=' + b for a, b in KIND.items()), P.OX, P.OZ, '\n'.join(c))
        open(os.path.join(P.SH, 'YangonStreetLifeFootway%d.lua' % (k + 1)), 'w', encoding='utf-8', newline='\n').write(t)
    return len(parts), n


if __name__ == '__main__':
    out, S, _ = main(); print(len(out), 'groups', collections.Counter(r[4] for r in out), 'busy', sum(r[5] for r in out), 'against the wall', sum(r[7] for r in out))
    dt = [r for r in out if r[1] > 40000]; print('downtown', len(dt), 'round the start', len(out) - len(dt), '| 1 m free or more', sum(r[6] >= 3 for r in out)); print(write(out))
    json.dump([(round(r[0], 1), round(r[1], 1), bool(r[5]), round(float(r[6]), 2)) for r in out], open(os.path.join(P.ROOT, 'build', 'dress28', 'footway', 'placed.json'), 'w'))

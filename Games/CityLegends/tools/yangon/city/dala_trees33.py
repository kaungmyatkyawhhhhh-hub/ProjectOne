"""dala_trees33.py: which Dala tree becomes what, from work/plan.pkl + work/out.pkl (dala_town33*.py) -> tools/yangon/DalaTrees33.luau, out/dala_trees33.glb, work/trees33.pkl
ZONE = within 300 studs of a road, crossing, toll or the bridge leg a player can drive. In it: full street trees (kit ot1, op1, op2) beside the road, light ones behind,
all with a far look that hides while the near one is built. From 300 to 640 studs: the far look alone. Further out the old cheap trees stay, thinner."""
import sys, os, math, pickle, random, collections, json
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..')); os.chdir(ROOT); sys.path[:0] = [HERE, 'build/dala29']
import numpy as np, shapely
from shapely.geometry import Polygon, Point
from shapely.strtree import STRtree
import dala_trees33_mesh as TM
from route import main, S_DALA
W = 'build/swarm31/dalatown/'; D = pickle.load(open(W + 'work/plan.pkl', 'rb')); O = pickle.load(open(W + 'work/out.pkl', 'rb')); X0, Z0, GY = D['BOX'][0], D['BOX'][1], D['GY']; ZONE, RING = 300, 640; RN = random.Random(33)
FULL_GAP, FULL_MAX, LIGHT_GAP, DROP = 104., 84., 25., .50      # studs between full trees, how far from the road they stand, between light ones, share of the outer trees that goes
road = shapely.unary_union([D['DONE'], D['LEG']]); shapely.prepare(road); allroad = shapely.unary_union([road, D['NEW'], D['PAVE'], D['TROAD']]); shapely.prepare(allroad); shapely.prepare(D['lane_u']); shapely.prepare(D['pond_u'])
def rect(h, g=0.): c, s = math.cos(h['t']), math.sin(h['t']); a, b = h['l'] / 2 + g, h['w'] / 2 + g; return Polygon([(h['x'] + c * p * a - s * q * b, h['z'] + s * p * a + c * q * b) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
HP = [rect(h) for h in O['H']]; HT = STRtree(HP); top = [h['e'] + h['rise'] for h in O['H']]
def pick(x, z, W=(10, 9, 7, 1, 1)):                     # KD.pick with the weights of BroadleafTrees.luau
    a = ((math.floor(x + .5) * 73856093) % 2**32) ^ ((math.floor(z + .5) * 19349663) % 2**32); k = (a >> 5) % sum(W)
    for i, w in enumerate(W):
        if k < w: return ('RainA', 'RainB', 'Shade', 'FlameA', 'FlameB')[i]
        k -= w
def clear(x, z, r, trunk=1.2):                         # crown off the roads, trunk off houses, lanes and ponds, crown not deep in a roof
    p = Point(x, z)
    if allroad.distance(p) < r + 2 or D['lane_u'].distance(p) < trunk or D['pond_u'].distance(p) < trunk: return False
    return not len(HT.query(p.buffer(trunk + .6), predicate='intersects')) and sum(HP[int(j)].intersection(p.buffer(r * .8)).area for j in HT.query(p.buffer(r * .8))) < 1.1 * r * r
old = O['TREES']; dist = [road.distance(Point(t['x'], t['z'])) for t in old]; zone = [i for i, a in enumerate(dist) if a < ZONE]; NEW = []
# rows of the bridge tool's own street trees along the leg's foot
import re
s = open('tools/yangon/DalaBridge29.luau', encoding='utf8').read(); m = re.search(r'TREES\s*=\s*"([^"]*)"', s) or re.search(r'TREES\s*=\s*\[\[(.*?)\]\]', s, re.S); side = [tuple(map(float, r.split()[:2])) for r in re.split(r'[;\n]', m.group(1)) if len(r.split()) >= 2] if m else []
print('street trees of the bridge tool', len(side)); grid = collections.defaultdict(list)
def near(x, z, gap, pool): return any(math.hypot(x - a, z - b) < gap for a, b in pool)
def run():
    full = []; cand = sorted(zone, key=lambda i: (not (old[i]['k'] and dist[i] < 75), dist[i] > 60, dist[i])); SHP = {'RainA': (27.1, 37.9), 'RainB': (27.5, 39.1), 'Shade': (17.8, 43.1)}   # palms first: they stand out most
    for i in cand:
        t = old[i]
        if dist[i] > FULL_MAX + 25: continue
        gap = 78. if t["k"] else FULL_GAP * (.8 if 49150 < t['z'] < 49800 else 1.)
        done = False
        for k in range(60):
            x, z = round(t['x'] + RN.uniform(-26, 26) * min(1, k / 8)), round(t['z'] + RN.uniform(-26, 26) * min(1, k / 8)); d = road.distance(Point(x, z))
            if d > FULL_MAX or near(x, z, gap, full) or near(x, z, 34, side): continue
            if t['k'] and k < 50:
                r, kind, sc = 11., 1 if len(full) % 3 else 2, RN.uniform(.86, 1.04)
            else:
                sh = pick(x, z)
                if sh[:5] == 'Flame': continue
                sc = RN.uniform(.66, .86) if d < 45 or sh == 'Shade' else RN.uniform(.8, .98); r, kind = SHP[sh][0] * sc, 0
            if not clear(x, z, r): continue
            full.append((x, z)); NEW.append(dict(x=x, z=z, near=kind, r=sc, h=sc, yaw=RN.uniform(0, 6.283), far=2 if kind else (1 if sh == 'Shade' else 0), shape=sh if kind == 0 else 'op%d' % kind, rad=r, d=d)); done = True; break
    print('full', len(full), collections.Counter(n['shape'] for n in NEW))
    pool = collections.defaultdict(list)
    def free(x, z, r):
        a, b = int(x // 60), int(z // 60)
        return all(math.hypot(x - p, z - q) > max(gap, 0) for i in (-1, 0, 1) for j in (-1, 0, 1) for p, q, R in pool[a + i, b + j] for gap in ((r + R) * .82 if R > 13.5 or r > 13.5 else LIGHT_GAP,))
    def put(x, z, r): pool[int(x // 60), int(z // 60)].append((x, z, r))
    for n in NEW: put(n['x'], n['z'], n['rad'])
    for x, z in side: put(x, z, 13.6)
    order = sorted(zone, key=lambda i: (dist[i] > 120, RN.random()))
    for i in order:
        t = old[i]; x, z = round(t['x']), round(t['z']); pl = bool(t['k']); hv = RN.random() < .55; f = 2 if pl else 0 if hv else 1
        r = RN.uniform(10, 12.5) if pl else min(max(t['r'] * RN.uniform(.92, 1.12), 11), 19) if hv else min(max(t['r'] * RN.uniform(.8, .95), 9), 15)
        if not (free(x, z, min(r, 13.4) if pl else r) and clear(x, z, min(r, max(dist[i] - 3, 7)))): continue
        r = min(r, max(dist[i] - 3, 7)); sc = r / (15, 11, 12)[f]; h = (RN.uniform(.72, 1.06) if pl else sc ** .6 * RN.uniform(.86, 1.05)); put(x, z, min(r, 13.4) if pl else r)
        NEW.append(dict(x=x, z=z, near=3 + f, r=min(max(sc, .5), 1.7), h=min(max(h, .5), 1.4), yaw=RN.uniform(0, 6.283), far=f, shape='dl', rad=r, d=dist[i]))
    # outer trees: every so many goes, small ones first (the view budget)
    outer = [i for i in range(len(old)) if dist[i] >= ZONE]; RN.shuffle(outer); outer.sort(key=lambda i: old[i]['r'] + RN.uniform(0, 9)); gone = set(zone) | set(outer[:int(len(outer) * DROP)])
    for i in outer:                                        # the next ring: the far look only (no player gets near), same cost as the old lump
        t = old[i]
        if i in gone or dist[i] > RING or D['pond_u'].distance(Point(round(t['x']), round(t['z']))) < .8 or D['lane_u'].distance(Point(round(t['x']), round(t['z']))) < .8: continue
        f = 2 if t['k'] else 0 if RN.random() < .55 else 1; gone.add(i); NEW.append(dict(x=round(t['x']), z=round(t['z']), near=7, far=f, r=min(t['r'] / (15, 11, 12)[f], 1.9), h=min(t['h'] / (31, 29, 38)[f], 1.5), yaw=RN.uniform(0, 6.283), shape='far', rad=t['r'], d=dist[i]))
    mm = TM.meshes(); J = TM.pack(W + 'out/dala_trees33.glb', mm); np.savez(W + 'work/trees33.npz', **{f'{n}|{k}': v for n, q in mm.items() for k, v in q.items() if k != 'mat'})
    B64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
    def bits(vals):
        n = t = 0
        for v, b in vals: v = int(round(v)); assert 0 <= v < 1 << b, (v, b, vals); n = n << b | v; t += b
        k = -(-t // 6); n <<= k * 6 - t; return ''.join(B64[n >> 6 * (k - 1 - i) & 63] for i in range(k))
    NEW.sort(key=lambda n: (n['z'] // 256, n['x'] // 256)); rows = []
    for n in NEW: n['r'], n['h'], n['yaw'] = round(n['r'] * 32) / 32, round(n['h'] * 32) / 32, round(n['yaw'] / 6.2832 * 32) % 32 / 32 * 2 * math.pi; rows.append(bits([(n['x'] - X0, 12), (n['z'] - Z0, 13), (n['near'], 3), (n['far'], 2), (n['r'] * 32, 6), (n['h'] * 32, 6), (n['yaw'] / 2 / math.pi * 32, 5)]))
    TN = ['dt_crown', 'dt_grove', 'dt_palm']; og = []       # where the middle of an old tree is: the turn of the upload does not move it
    for i in sorted(gone):
        t = old[i]; y = round(t['t'] / 6.2832 * 31) / 31 * 2 * math.pi; m = O['J'][TN[t['m']]]['mid']; a, b = m[0] * t['r'], m[2] * t['r']; x, z = round((t['x'] - X0) * 4) / 4 + X0, round((t['z'] - Z0) * 4) / 4 + Z0
        og.append(bits([((x + math.cos(y) * a + math.sin(y) * b - X0) * 4, 14), ((z - math.sin(y) * a + math.cos(y) * b - Z0) * 4, 15)]))
    def lean(P): ar = np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1); xs = P[:, :, 0].mean(1); lo, hi = P[:, :, 0].min(), P[:, :, 0].max(); return float(((xs * ar).sum() / ar.sum() - (lo + hi) / 2) / (hi - lo))
    LN = max(J, key=lambda n: abs(lean(mm[n]['P']))); lv = lean(mm[LN]['P']); print('lean', LN, lv); assert abs(lv) > .03
    wrap = lambda L, n: '\n'.join(''.join(L[i:i + n]) for i in range(0, len(L), n)); s = open(HERE + '/dala_trees33.src.luau', encoding='utf8').read()
    for k, v in dict(X0=X0, Z0=Z0, GY=GY, SAFE=48960, TREES=wrap(rows, 22), GONE=wrap(og, 34), NL=len(rows[0]), GL=len(og[0]), LEANN=LN, LEAN='%.4f' % abs(lv), LEANPOS='true' if lv > 0 else 'false',
            PIECES='\n'.join('%s %d %s' % (n, v['tris'], ' '.join('%.3f' % q for q in [*v['mid'], *v['size']])) for n, v in J.items())).items(): s = s.replace('@%s@' % k, str(v))
    assert '@' not in s, s[s.find('@') - 60:s.find('@') + 60]; open('tools/yangon/DalaTrees33.luau', 'w', encoding='utf8', newline='\n').write(s)
    pickle.dump(dict(NEW=NEW, gone=gone, dist=dist, J=J), open(W + 'work/trees33.pkl', 'wb')); print('zone old', len(zone), 'new', len(NEW), collections.Counter((n['near']) for n in NEW), 'outer', len(outer), 'gone', len(gone), 'luau', len(s))
if __name__ == '__main__': run()

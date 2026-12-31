"""dala_town33_test.py: proves the town before Studio. Reads the numbers back out of the finished DalaTown33.luau, not out of the generator.
Nothing on a road, lane, pond, bridge, on DalaTown31 or on the riverside's houses; no two houses in each other; nothing near the deck; counts and the view budget."""
import sys, os, re, math, json, pickle, collections
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..')); os.chdir(ROOT); sys.path[:0] = [HERE, 'build/dala29']
import numpy as np, shapely
from shapely.geometry import Polygon, Point
from shapely.strtree import STRtree
from route import main, S_DALA
D = pickle.load(open('build/swarm31/dalatown/work/plan.pkl', 'rb')); O = pickle.load(open('build/swarm31/dalatown/work/out.pkl', 'rb'))
s = open('tools/yangon/DalaTown33.luau', encoding='utf8').read(); B64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
grab = lambda n: re.search(r'local %s = \[\[\n(.*?)\n?\]\]' % n, s, re.S).group(1); HL, TL = map(int, re.search(r'HL, TL = (\d+), (\d+)', s).groups()); X0, Z0, GY = D['BOX'][0], D['BOX'][1], D['GY']
def un(t, W):
    n = 0
    for c in t: n = n * 64 + B64.index(c)
    k = len(t) * 6; o = []
    for w in W: k -= w; o.append(n >> k & (1 << w) - 1)
    return o
t = re.sub(r'\s', '', grab('HOUSES')); H = [un(t[i:i + HL], (14, 15, 9, 8, 9, 7, 6, 9, 7, 3)) for i in range(0, len(t), HL)]
H = [dict(x=X0 + a / 4, z=Z0 + b / 4, l=c * .4, w=d * .4, t=e / 512 * math.pi, e=f / 4, rise=g * .2, roof=h, wall=i, form=j) for a, b, c, d, e, f, g, h, i, j in H]
t = re.sub(r'\s', '', grab('TREES')); TR = [un(t[i:i + TL], (14, 15, 7, 6, 5, 2)) for i in range(0, len(t), TL)]; TR = [dict(x=X0 + a / 4, z=Z0 + b / 4, r=c / 2, h=d, m=f) for a, b, c, d, e, f in TR]
def poly(h, g=0.): c, q = math.cos(h['t']), math.sin(h['t']); a, b = h['l'] / 2 + g, h['w'] / 2 + g; return Polygon([(h['x'] + c * p * a - q * r * b, h['z'] + q * p * a + c * r * b) for p, r in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
P = [poly(h) for h in H]; bad = 0
def zero(name, n, note=''):
    global bad; print(('PASS ' if not n else 'FAIL '), name, n if n else '', note); bad += bool(n)
hit = lambda z, eps=.6: [i for i, p in enumerate(P) if p.intersects(z) and p.intersection(z).area > eps]
for k in ('lane_u', 'NEW', 'DONE', 'LEG', 'pond_u'): shapely.prepare(D[k])
zero('houses on a lane', len(hit(D['lane_u']))); [print('   lane', {k: round(v, 1) for k, v in H[i].items()}, round(P[i].intersection(D['lane_u']).area, 1)) for i in hit(D['lane_u'])]; zero('houses on a main road', len(hit(D['NEW']))); zero('houses on the crossing, toll, station or flats (DalaTown31)', len(hit(D['DONE']))); zero('houses in a pond or ditch', len(hit(D['pond_u']))); zero('houses under the deck or on a pier', len(hit(D['LEG'].buffer(3))))
P3 = shapely.unary_union([Polygon(p['poly']) for p in json.load(open('build/city_1to1/buildings_P3/plots.json')) if p['poly'][0][1] > 47400 and 28800 < p['poly'][0][0] < 32900]); zero("houses in the riverside's old houses", len(hit(P3)))
bx = [list(map(float, r.split(','))) for r in open('build/swarm31/dala/map_boxes.txt').read().replace('\n', ';').split(';') if r.count(',') >= 4]
def rb(b): c, q = math.cos(b[4]), math.sin(b[4]); return Polygon([(b[0] + c * p * b[2] / 2 + q * r * b[3] / 2, b[1] - q * p * b[2] / 2 + c * r * b[3] / 2) for p, r in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
RB = [rb(b) for b in bx if abs(b[4]) < 7]; T = STRtree(RB); n = sum(any(RB[int(j)].intersection(p).area > .6 for j in T.query(p)) for p in P); zero('houses on a road or floor box that is in the place now', n, '(%d boxes)' % len(RB))
T = STRtree(P); two = 0; near = 0
for i, p in enumerate(P):
    for j in T.query(p):
        j = int(j)
        if j > i:
            if P[j].intersection(p).area > .5:
                a, b = H[i], H[j]
                if not (max(a['l'], b['l']) > 130): two += 1; print('   ', {k: round(v, 1) for k, v in a.items()}, {k: round(v, 1) for k, v in b.items()})
zero('two houses in each other (the big hall is three on purpose)', two)
# planes: two walls or eaves closer than 0.05
ed = 0
for i, p in enumerate(P):
    for j in T.query(p.buffer(.05)):
        j = int(j)
        if j > i and P[j].distance(p) < .05 and max(H[i]['l'], H[j]['l']) < 130 and abs(H[i]['e'] - H[j]['e']) < .05: ed += 1
zero('neighbours nearer than 0.05 with eaves at one height', ed)
tp = [Point(t['x'], t['z']) for t in TR]; road = shapely.unary_union([D['NEW'], D['DONE'], D['LEG']]); shapely.prepare(road); zero('tree crowns over a main road or the bridge', sum(road.distance(p) < t['r'] for p, t in zip(tp, TR))); zero('trunks on a lane, in water or in a house', sum(D['lane_u'].distance(p) < .5 or D['pond_u'].contains(p) or len(T.query(p, predicate='within')) > 0 for p in tp))
ss = np.arange(main.proj([(30870, 47700)])[0][0], S_DALA, 15.); L = main.at(ss); low = 0
for q in [(h['x'], h['z'], h['e'] * 1.45 if h['form'] in (3, 4) else h['e'] + h['rise'], math.hypot(h['l'], h['w']) / 2) for h in H] + [(t['x'], t['z'], t['h'], t['r']) for t in TR]:
    d = np.hypot(L[:, 0] - q[0], L[:, 1] - q[1]); k = int(d.argmin())
    if d[k] - q[3] < 33 and GY + q[2] > main.y(ss[k]) - 6: low += 1
print('note: things beside the leg that reach up to the deck level (beside, never under):', low)
# numbers
J = O['J']; F = {0: 'dt_gable', 1: 'dt_hip', 3: 'dt_house', 4: 'dt_houseb', 5: 'dt_gable', 7: 'dt_hip'}; TM = ['dt_crown', 'dt_grove', 'dt_palm']; it = []
VR = re.search(r'local ROOFS = "(.*?)"', s).group(1).split(); VW = re.search(r'local WALLS = "(.*?)"', s).group(1).split()
for h in H:
    k = F.get(h['form'])
    if k: it.append((h['x'], GY + h['e'], h['z'], J[k]['tris'], (k, VR[h['roof']].split(',')[0]), 20))
    if h['form'] not in (3, 4): it.append((h['x'], GY + 4, h['z'], 12, ('box', VW[h['wall']].split(',')[0].split(':')[0]), 20))
for t in TR: it.append((t['x'], GY + 10, t['z'], J[TM[t['m']]]['tris'], (TM[t['m']],), 20))
for n, v in J.items():
    if n[:7] in ('dt_road', 'dt_kerb', 'dt_pain') or n[:3] == 'NWH': it.append((*v['mid'], v['tris'], (n,), max(v['size']) / 2))
A = np.array([i[:4] for i in it]); R = np.array([i[5] for i in it]); K = [i[4] for i in it]
print('houses', len(H), collections.Counter(h['form'] for h in H), 'trees', len(TR), 'parts', len(it), 'triangles', int(A[:, 3].sum()), 'roof looks', len(set(v.split(',')[0] for v in VR)))
kt = {k: v for k, v in O['ktris'].items()}
def view(name, pos, to, fov=70, asp=16 / 9, R0=2048):
    pos, to = np.array(pos, float), np.array(to, float); f = to - pos; f /= np.linalg.norm(f); r = np.cross(f, [0, 1, 0]); r /= np.linalg.norm(r); u = np.cross(r, f); d = A[:, :3] - pos; z = d @ f; tv = math.tan(math.radians(fov / 2)); th = tv * asp
    ok = (z > -R) & (abs(d @ r) < z * th + R * 1.6) & (abs(d @ u) < z * tv + R * 1.6) & (np.hypot(d[:, 0], d[:, 2]) - R < R0); kits = [(i, j) for (i, j) in kt if math.hypot((i + .5) * 256 - pos[0], (j + .5) * 256 - pos[2]) < 300]; ok &= ~np.array([K[k][0] == 'box' and K[k][1] == 'KIT' and (int(A[k, 0] // 256), int(A[k, 2] // 256)) in kits for k in range(len(K))])      # (a built tile hides its shells)
    near_kit = sum(v for (i, j), v in kt.items() if math.hypot((i + .5) * 256 - pos[0], (j + .5) * 256 - pos[2]) < 300 and ((np.array([(i + .5) * 256, 20, (j + .5) * 256]) - pos) @ f) > -130)
    g = set(K[i] for i in np.flatnonzero(ok) if not K[i][0].startswith('NWH')); print('VIEW %-34s parts %5d  triangles %6d + kit %5d = %6d   draw groups %3d + kit' % (name, ok.sum(), A[ok, 3].sum(), near_kit, A[ok, 3].sum() + near_kit, len(g))); return A[ok, 3].sum() + near_kit, len(g)
v = []
for z, zt in ((46600, 48600), (47900, 49900), (48700, 50400), (49500, 50700)):
    s0 = float(main.proj([(30850, z)])[0][0]); a = main.at(s0); b = main.at(s0 + 500); y = float(main.y(s0)); v.append(view('driving south, deck z %d' % z, (a[0], y + 12, a[1]), (b[0], float(main.y(s0 + 500)) + 6, b[1])))
v.append(view('toll plaza, south', (30795, 26, 50380), (30740, 20, 50800))); v.append(view('crossing, looking west', (30850, 26, 50780), (30500, 20, 50710))); v.append(view('crossing, looking north (leaving)', (30760, 26, 50760), (30800, 40, 50300)))
zero('views over 60,000 triangles', sum(a > 60000 for a, _ in v)); zero('views over 60 draw groups', sum(b > 60 for _, b in v))
for f in ('DalaTown33.luau', 'DalaTown33Ground.luau'): n = len(open('tools/yangon/' + f, encoding='utf8').read()); zero(f + ' over 190,000 characters', max(0, n - 190000), str(n))
print('ALL PASS' if not bad else '%d FAIL' % bad)

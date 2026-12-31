"""dala_town33.py (1 Jan 2027): the township south of the Dala bridge, 1:1 from the satellite picture. No Studio, no upload.
    python tools/yangon/city/dala_town33.py          -> build/swarm31/dalatown/work/plan.pkl  (houses, trees, ground, roads)
    then dala_town33_out.py (mesh file + Studio tool), dala_town33_test.py, dala_town33_view.py
Inputs (build/, never in git): swarm31/dalatown/work/roofs_px0/1.json (detect2.py: roofs read off the satellite), osm_roads.json,
osm_areas.json (OpenStreetMap lanes and ponds), swarm31/dala (the toll, crossing and station that DalaTown31 puts there).
Every house stands where a roof is in the picture: place, turn, size and sheet colour are the roof's. Heights and walls are guessed."""
import sys, os, json, math, pickle, random
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..')); os.chdir(ROOT)
sys.path[:0] = [HERE, 'build/swarm31/dalatown', 'build/swarm31/dala', 'build/dala29']
import numpy as np, cv2, shapely
from shapely.geometry import Polygon, LineString, Point, box as sbox
from shapely.ops import unary_union
from shapely.strtree import STRtree
from geo19 import px, studs
import town_road as TR
from town_plan import main, EW, NS, X_W, X_E, Z_S, HR, S_DALA, G
W = 'build/swarm31/dalatown/work/'
GY = 14.2                                       # the town's ground, 0.4 under the crossing (14.6)
BOX = (29000, 47700, 32650, 52250)              # x0 z0 x1 z1
RN = random.Random(33)
P2 = lambda p: (float(p[0]), float(p[1]))

# ------------------------------------------------------------------------------------------------------------ roads
osm = json.load(open(W + 'osm_roads.json')); areas = json.load(open(W + 'osm_areas.json'))
def smooth(pts, n=3):
    p = np.array(pts, float)
    for _ in range(n): p = np.vstack([p[:1], np.stack([.75 * p[:-1] + .25 * p[1:], .25 * p[:-1] + .75 * p[1:]], 1).reshape(-1, 2), p[-1:]])
    return LineString(p).simplify(.35)
def by_name(n, f): return [np.array(r['p']) for r in osm if r['n'] and n in r['n'] and f(np.array(r['p']))]
u = np.array([1, .19]); u /= np.linalg.norm(u)
tw = [r for r in by_name('Twante', lambda p: len(p) > 5)]
west = min(tw, key=lambda p: p[:, 0].min()); east = max(tw, key=lambda p: p[:, 0].max())
def ext(first, d, q, lim):
    """leaves the finished crossing straight on, then follows the real road"""
    a = np.array(first, float); d = np.array(d, float); q = [k for k in q if (k - a) @ d > 170 and lim(k)]
    q.sort(key=lambda k: (k - a) @ d); return smooth([a, a + d * 60] + q)
R_W = ext((X_W, EW(X_W)), -u, list(west), lambda k: k[0] > 28650)
R_E = ext((X_E, EW(X_E)), u, list(east), lambda k: k[0] < 32950)
so = by_name('Bo Tayza', lambda p: True)[0]
R_S = ext((NS(Z_S), Z_S), (-.242, .970), list(so), lambda k: k[1] < 52420)
MAIN = [('W', R_W, HR, HR), ('E', R_E, HR, HR), ('S', R_S, HR, 23.)]
def ribbon(l, h0, h1, step=24., taper=220., grow=0.):
    n = max(2, int(l.length / step)); L, R = [], []
    for k in range(n + 1):
        s = l.length * k / n; a, b = np.array(l.interpolate(max(s - 3, 0)).coords[0]), np.array(l.interpolate(min(s + 3, l.length)).coords[0]); d = (b - a) / np.linalg.norm(b - a)
        c = np.array(l.interpolate(s).coords[0]); h = h0 + (h1 - h0) * min(1, s / taper) + grow; q = np.array([-d[1], d[0]]); L.append(c - q * h); R.append(c + q * h)
    return np.array(L), np.array(R)
def poly_of(l, h0, h1, grow=0.): a, b = ribbon(l, h0, h1, grow=grow); return Polygon(np.vstack([a, b[::-1]])).buffer(0)
NEW = unary_union([poly_of(l, a, b) for _, l, a, b in MAIN])
ss = np.arange(float(main.proj([(30870, 47700)])[0][0]), S_DALA + 30, 20.)
LEG = Polygon(np.vstack([main.off(ss, np.full(len(ss), -33.)), main.off(ss, np.full(len(ss), 33.))[::-1]])).buffer(0)
def rect(cx, cz, dx, dz, w, l):                 # d = direction of the length l
    d = np.array([dx, dz]); n = np.array([-dz, dx]); c = np.array([cx, cz]); return Polygon([c + n * a * w / 2 + d * b * l / 2 for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
TOWN = json.load(open('build/swarm31/dala/out/town.json'))
SOLID = unary_union([rect(b[1][0], b[1][2], b[2][0], b[2][2], b[3][0], b[3][2]) for b in TOWN['boxes'] if b[0] in 'RH' and b[1][2] > 49600])
DONE = unary_union([TR.road, TR.lot, TR.pave, SOLID])        # everything DalaTown31 has on the ground
HALF = dict(tertiary=11., unclassified=8.5, residential=5.6, service=5., path=2.6, footway=2.6)
bb = sbox(*BOX); LANES = []
for r in osm:
    if r['h'] not in HALF or (r['n'] and 'Bo Tayza' in r['n']): continue
    l = LineString(r['p']).intersection(bb.buffer(100))
    if r['h'] in ('tertiary', 'unclassified') and l.intersection(LEG.buffer(70)).length > .5 * l.length: continue        # (the bridge itself, mapped as a street)
    for g in getattr(l, 'geoms', [l]):
        if g.length > 5: LANES.append((g, HALF[r['h']], r['h']))
BIG = unary_union([NEW, DONE, LEG])
lane_u = unary_union([g.buffer(h) for g, h, _ in LANES])
POND = [Polygon(a['p']).buffer(0) for a in areas if (a['t'].get('natural') == 'water' or a['t'].get('landuse') == 'basin') and a['t'].get('water') != 'river']
POND = [p for p in POND if p.intersects(bb) and p.area > 900]
RIVER = unary_union([Polygon(a['p']).buffer(0) for a in areas if a['t'].get('water') == 'river'])
pond_u = unary_union(POND).difference(unary_union([lane_u.buffer(5), BIG.buffer(12)])).buffer(-3, join_style=1).buffer(2)
PITCH = unary_union([Polygon(a['p']).buffer(0) for a in areas if a['t'].get('leisure') in ('pitch', 'playground', 'sports_centre')])
# bare fields without a house in the picture (small picture's pixels: 2 zoom-18 pixels each)
def small(q): return Polygon([P2(studs(4 * a + (201074 * 2 - 402150) * 256, 4 * b + (118684 * 2 - 237368) * 256)) for a, b in q])
FIELD = [small(q) for q in (((442, 925), (640, 975), (625, 1030), (440, 985)), ((738, 1322), (782, 1322), (770, 1470), (716, 1470)), ((735, 1530), (762, 1560), (800, 1700), (735, 1700)),
                           ((60, 895), (300, 900), (300, 955), (40, 955)), ((1010, 725), (1140, 735), (1130, 805), (1062, 800)), ((870, 1485), (940, 1490), (935, 1580), (868, 1580)), ((1300, 345), (1370, 350), (1360, 455), (1285, 420)))]
field_u = unary_union(FIELD)
cs = np.arange(40, 900, 30.); CANAL = LineString([np.array(R_S.interpolate(k).coords[0]) + np.array([-.97, -.242]) * 50 for k in cs]).buffer(5, cap_style=2)
pond_u = unary_union([pond_u, CANAL.difference(lane_u.buffer(3))])                 # the ditch beside Bo Tayza Road
# what the riverside district (P3) already has: houses and trees stay, nothing new on them
P3H = unary_union([Polygon(p['poly']).buffer(4) for p in json.load(open('build/city_1to1/buildings_P3/plots.json')) if p['poly'][0][1] > 47500 and BOX[0] - 200 < p['poly'][0][0] < BOX[2] + 200])
P3T = [(k[2], k[3]) for k in json.load(open('build/city_1to1/green_P3/trees.json')) if k[3] > 47600 and BOX[0] < k[2] < BOX[2]]
p3t = unary_union([Point(q).buffer(5) for q in P3T]); p3c = unary_union([Point(q).buffer(15) for q in P3T]); shapely.prepare(p3c)
# big roofs the detector cuts to pieces, measured by hand on the same picture: x z length width turn(degrees) sheet tint eave rise
HAND = [(31440, 48822, 180, 94, 96, 'KRT', (228, 240, 255), 17, 9), (31424, 48822, 138, 46, 96, 'KRT', (228, 240, 255), 28, 11), (31372, 48806, 44, 27, 5, 'KRT', (228, 240, 255), 14, 6),
        (31480, 48652, 72, 40, 14, 'KRT', (228, 240, 255), 14, 7), (31535, 48710, 62, 26, 8, 'KRT', (228, 240, 255), 11, 5), (31260, 48455, 112, 38, 97, 'KRT', (204, 228, 255), 20, 7), (31221, 48455, 118, 27, 97, 'KRF', (255, 255, 255), 14, 5),
        (31285, 48290, 78, 25, 5, 'KRT', (228, 240, 255), 11, 5), (31185, 48262, 70, 46, 100, 'KRT', (204, 228, 255), 17, 7), (31215, 48620, 66, 36, 97, 'KRT', (204, 228, 255), 14, 6), (31262, 48850, 82, 52, 8, 'KRT', (204, 228, 255), 17, 8), (31125, 48680, 78, 46, 100, 'KRT', (204, 228, 255), 14, 7),
        (30709, 48556, 86, 32, 92, 'KRT', (204, 228, 255), 13.5, 6), (30748, 48556, 86, 32, 92, 'KRT', (204, 228, 255), 13.5, 6), (30661, 48424, 132, 30, 22, 'KRB', (228, 204, 132), 13.5, 6), (30968, 48432, 64, 42, 4, 'KRB', (240, 192, 144), 14, 7), (30950, 48536, 78, 42, 2, 'KRT', (228, 240, 255), 17, 8),
        (30920, 50607, 86, 26.5, 101, 'KRB', (255, 216, 132), 13.5, 5), (30951.5, 50607, 86, 33, 101, 'KRB', (255, 216, 132), 13.75, 5.5), (30984, 50612, 90, 25, 101, 'KRF', (255, 255, 255), 13.5, 5), (31021, 50626, 96, 44, 101, 'KRB', (255, 192, 132), 14, 6.5),
        (30940, 50538, 46, 44, 11, 'KRB', (192, 156, 132), 12, 6), (31005, 50547, 80, 32, 9, 'KRB', (255, 216, 108), 12, 5.5), (30890, 50408, 66, 25, 9, 'KRB', (240, 204, 168), 11, 4.5), (30958, 50419, 66, 25, 9, 'KRB', (228, 216, 144), 11.25, 4.5), (31053, 50440, 94, 23, 9, 'KRB', (192, 156, 144), 11, 4.5)]

def turned(x, z, l, w, a, g=0.): c, q = math.cos(math.radians(a)), math.sin(math.radians(a)); return Polygon([(x + c * p * (l / 2 + g) - q * r * (w / 2 + g), z + q * p * (l / 2 + g) + c * r * (w / 2 + g)) for p, r in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
pond_u = pond_u.difference(unary_union([turned(*a[:5], 7) for a in HAND]))          # (the great hall stands in a pond: the water goes round it)
# floors and roads that are in the place already
BX = [list(map(float, r.split(','))) for r in open('build/swarm31/dala/map_boxes.txt').read().replace('\n', ';').split(';') if r.count(',') >= 4]
FLOORS = unary_union([Polygon([(b[0] + math.cos(b[4]) * p * b[2] / 2 + math.sin(b[4]) * r * b[3] / 2, b[1] - math.sin(b[4]) * p * b[2] / 2 + math.cos(b[4]) * r * b[3] / 2) for p, r in ((-1, -1), (1, -1), (1, 1), (-1, 1))]) for b in BX])
# ----------------------------------------------------------------------------------------------------------- houses
raw = []
for i in (0, 1): raw += json.load(open(W + 'roofs_px%d.json' % i))
K = .8571
H = []
for x, y, w, h, a, sc, r, g, b in raw:
    X, Z = map(float, studs(x, y)); t = math.radians(-a); l, d = w * K, h * K
    if l < d: l, d, t = d, l, t + math.pi / 2
    H.append(dict(x=X, z=Z, l=l, w=d, t=t % math.pi, sc=sc, c=(r, g, b)))
def poly(h, g=0.): c, s = math.cos(h['t']), math.sin(h['t']); a, b = h['l'] / 2 + g, h['w'] / 2 + g; return Polygon([(h['x'] + c * p * a - s * q * b, h['z'] + s * p * a + c * q * b) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
def near(c, d): return max(abs(a - b) for a, b in zip(c, d))
def merge(H):
    """two halves of one roof (same sheet, same line) become one"""
    H = sorted(H, key=lambda h: -h['l'] * h['w']); T = STRtree([poly(h) for h in H]); gone = set(); out = []; n = 0
    for i, h in enumerate(H):
        if i in gone: continue
        for j in T.query(poly(h, 4)):
            j = int(j); k = H[j]
            if j == i or j in gone or j < i and j in gone or near(h['c'], k['c']) > 30: continue
            dt = (k['t'] - h['t'] + math.pi / 4) % (math.pi / 2) - math.pi / 4
            if abs(dt) > .14: continue
            c, s = math.cos(h['t']), math.sin(h['t']); f = lambda p: ((p[0] - h['x']) * c + (p[1] - h['z']) * s, -(p[0] - h['x']) * s + (p[1] - h['z']) * c)
            q = [f(p) for p in list(poly(k).exterior.coords)[:4]] + [(-h['l'] / 2, -h['w'] / 2), (h['l'] / 2, h['w'] / 2)]
            x0, x1, z0, z1 = min(p[0] for p in q), max(p[0] for p in q), min(p[1] for p in q), max(p[1] for p in q); L_, W_ = x1 - x0, z1 - z0
            if (h['l'] * h['w'] + k['l'] * k['w']) / (L_ * W_) < .84 or max(L_, W_) > 74 or min(L_, W_) > 40: continue
            m = ((x0 + x1) / 2, (z0 + z1) / 2); A, B = h['l'] * h['w'], k['l'] * k['w']; h = dict(h, x=h['x'] + m[0] * c - m[1] * s, z=h['z'] + m[0] * s + m[1] * c, l=L_, w=W_, c=tuple((A * p + B * q_) / (A + B) for p, q_ in zip(h['c'], k['c'])))
            if W_ > L_: h.update(l=W_, w=L_, t=(h['t'] + math.pi / 2) % math.pi)
            gone.add(j); n += 1; break
        gone.add(i); out.append(h)
    return out, n
n0 = len(H)
H = [h for h in H if BOX[0] < h['x'] < BOX[2] and BOX[1] < h['z'] < BOX[3]]
for _ in range(3):
    H, m = merge(H)
    if m < 20: break
KEEP = unary_union([FLOORS.buffer(1), P3H, p3t, BIG.buffer(5), pond_u.buffer(4), PITCH, field_u, RIVER.buffer(14)])
shapely.prepare(KEEP); shapely.prepare(lane_u)
out = []; why = dict(road=0, small=0, lane=0, brown=0)
main_l = [l for _, l, _, _ in MAIN] + [LineString([(X_W, EW(X_W)), (X_E, EW(X_E))]), LineString([(NS(50755), 50755), (NS(Z_S), Z_S)]), LineString(main.off(np.arange(S_DALA, 7230, 30.), np.zeros(len(np.arange(S_DALA, 7230, 30.)))))]
main_u = unary_union(main_l)
HANDS = [dict(x=a[0], z=a[1], l=a[2], w=a[3], t=math.radians(a[4]) % math.pi, sc=2., c=(150, 120, 110), hand=k, rf=a[5], tint=a[6], e=a[7], rise=a[8]) for k, a in enumerate(HAND)]
hand_u = unary_union([poly(h, 1) for h in HANDS]); H = [h for h in H if hand_u.intersection(poly(h)).area < .12 * h['l'] * h['w']]
def fits(h): p = poly(h, .8); return not KEEP.intersects(p) and not lane_u.intersects(p)
KEEP2 = unary_union([KEEP, hand_u.buffer(.5)]); KEEP0, KEEP = KEEP, KEEP2; shapely.prepare(KEEP)
for h in H:
    p = poly(h)
    if KEEP.intersection(p).area > .3 * p.area: why['road'] += 1; continue
    ok = fits(h)
    if not ok:                                  # a roof over the lane's edge: pushed back at most 9 studs, then made smaller
        zone = unary_union([KEEP.intersection(p.buffer(30)), lane_u.intersection(p.buffer(30))]); best = None
        for d in (2, 4, 6, 9):
            for k in range(8):
                q = dict(h, x=h['x'] + d * math.cos(k * math.pi / 4), z=h['z'] + d * math.sin(k * math.pi / 4))
                if not zone.intersects(poly(q, .8)): best = q; break
            if best: break
        if not best and h['l'] > 22:
            for d in (4, 8, 12):
                for k in range(8):
                    q = dict(h, l=h['l'] * .72, w=max(12, h['w'] * .85), x=h['x'] + d * math.cos(k * math.pi / 4), z=h['z'] + d * math.sin(k * math.pi / 4))
                    if not zone.intersects(poly(q, .8)): best = q; break
                if best: break
        if not best: why['lane'] += 1; continue
        h = best
    out.append(h)
# no two roofs in each other: the smaller one gives way along its shorter overlap
out.sort(key=lambda h: -(h['l'] * h['w']) * (1 + h['sc'])); kept = []; grid = {}
def cells(p): x0, z0, x1, z1 = p.bounds; return [(i, j) for i in range(int(x0 // 60), int(x1 // 60) + 1) for j in range(int(z0 // 60), int(z1 // 60) + 1)]
for h in out:
    for t in range(9):
        p = poly(h, .45); hit = [q for c in cells(p) for q in grid.get(c, ()) if q.intersects(p)]
        if not hit: break
        o = max(hit, key=lambda q: q.intersection(p).area).intersection(p)
        if o.area > .45 * p.area: t = 8; break
        c, s = math.cos(h['t']), math.sin(h['t']); q = [((a - h['x']) * c + (b - h['z']) * s, -(a - h['x']) * s + (b - h['z']) * c) for a, b in (o.exterior.coords if o.geom_type == 'Polygon' else [o.centroid.coords[0]])]
        x0, x1, z0, z1 = min(a for a, _ in q), max(a for a, _ in q), min(b for _, b in q), max(b for _, b in q)
        if (x1 - x0) / h['l'] <= (z1 - z0) / h['w']: e = x1 - x0 + .15; m = (-(e / 2) if x0 + x1 > 0 else e / 2, 0); h = dict(h, l=h['l'] - e)
        else: e = z1 - z0 + .15; m = (0, -(e / 2) if z0 + z1 > 0 else e / 2); h = dict(h, w=h['w'] - e)
        h['x'] += m[0] * c - m[1] * s; h['z'] += m[0] * s + m[1] * c
        if min(h['l'], h['w']) < 10: t = 8; break
    if t == 8 or not fits(h): why['small'] += 1; continue
    if h['w'] > h['l']: h.update(l=h['w'], w=h['l'], t=(h['t'] + math.pi / 2) % math.pi)
    if h['l'] * h['w'] < 210: why['small'] += 1; continue
    p = poly(h, .45); kept.append(h)
    for c in cells(p): grid.setdefault(c, []).append(p)
H = kept
T = STRtree([poly(h) for h in H])
# a lone brown patch far from any lane or neighbour is bare earth, not a roof
H2 = []
for i, h in enumerate(H):
    r, g, b = h['c']; nb = len(T.query(poly(h, 26), predicate='intersects')) - 1
    if (nb < 1 and h['sc'] < .5) or (r - b > 32 and nb < 2 and lane_u.distance(Point(h['x'], h['z'])) > 60): why['brown'] += 1; continue
    H2.append(h)
H = H2
# further than 760 studs from the main roads: neighbours in a row share one long roof, sheds of a few metres are left out
def rows(H):
    H = sorted([h for h in H if h['l'] * h['w'] > 330], key=lambda h: h['x'] * .3 + h['z']); P = [poly(h) for h in H]; T = STRtree(P); used = set(); out = []
    for i, h in enumerate(H):
        if i in used: continue
        used.add(i); cur = h; mem = [i]
        for _ in range(3):
            best = None
            for j in T.query(poly(cur, 7)):
                j = int(j); k = H[j]
                if j in used or near(cur['c'], k['c']) > 75: continue
                dt = (k['t'] - cur['t'] + math.pi / 4) % (math.pi / 2) - math.pi / 4
                if abs(dt) > .2: continue
                c, s = math.cos(cur['t']), math.sin(cur['t']); q = [((p[0] - cur['x']) * c + (p[1] - cur['z']) * s, -(p[0] - cur['x']) * s + (p[1] - cur['z']) * c) for g in (P[j], poly(cur)) for p in list(g.exterior.coords)[:4]]
                x0, x1, z0, z1 = min(p[0] for p in q), max(p[0] for p in q), min(p[1] for p in q), max(p[1] for p in q); L_, W_ = x1 - x0, z1 - z0; A, B = cur['l'] * cur['w'], k['l'] * k['w']
                fill = (A + B) / (L_ * W_)
                if fill < .68 or max(L_, W_) > 110 or min(L_, W_) > 38: continue
                m = ((x0 + x1) / 2, (z0 + z1) / 2); n = dict(cur, x=cur['x'] + m[0] * c - m[1] * s, z=cur['z'] + m[0] * s + m[1] * c, l=L_, w=W_, c=cur['c'] if A > B else k['c'])
                if W_ > L_: n.update(l=W_, w=L_, t=(cur['t'] + math.pi / 2) % math.pi)
                pn = poly(n, .3)
                if lane_u.intersects(pn) or KEEP.intersects(pn) or any(int(v) != j and int(v) not in mem and P[int(v)].intersects(pn) for v in T.query(pn)) or any(o.intersects(pn) for o in outp[-60:]): continue
                if best is None or fill > best[0]: best = (fill, j, n)
            if not best: break
            used.add(best[1]); mem.append(best[1]); cur = best[2]
        out.append(cur); outp.append(poly(cur, .3))
    return out
outp = []
for h in H: h['d'] = main_u.distance(Point(h['x'], h['z']))
farH = [h for h in H if h['d'] > 700]; H = [h for h in H if h['d'] <= 700]; outp = [poly(h, .3) for h in H if h['d'] > 560]; nf = len(farH)
OUT0 = STRtree(outp); farH = rows(farH); farH = [h for h in farH if not any(outp[int(j)].intersects(poly(h)) for j in OUT0.query(poly(h)) if int(j) < len(OUT0.geometries))]
print('far', nf, '->', len(farH)); H = H + farH
T = STRtree([poly(h) for h in H]); bad = set()                # (last look: nothing in anything)
for i, h in enumerate(H):
    for j in T.query(poly(h), predicate='intersects'):
        j = int(j)
        if j != i and i not in bad and j not in bad and poly(h).intersection(poly(H[j])).area > .5: bad.add(i if h['l'] * h['w'] < H[j]['l'] * H[j]['w'] else j)
H = [h for i, h in enumerate(H) if i not in bad and not KEEP0.intersects(poly(h, .3)) and not lane_u.intersects(poly(h, .3))]
HANDS = [h for h in HANDS if h['hand'] in (0, 1, 2) or KEEP0.intersection(poly(h)).area < 2]; print('hand', len(HANDS), 'of', len(HAND)); HU = unary_union([poly(h, .5) for h in HANDS]); H = [h for h in H if not HU.intersects(poly(h))] + HANDS
print('roofs read', n0, 'houses', len(H), why)

# looks: sheet (variant, tint), walls, storeys, zone
TEX = dict(KRF=(107, 69, 56), KRB=(107, 155, 231), KRG=(125, 121, 104), KRT=(176, 99, 67), STL=(214, 214, 210))
def sheet(c):
    r, g, b = c; v = (r + g + b) / 3; m = [min(255., k * 1.28 + 6) for k in c]
    if b > r + 26: k = 'KRB'
    elif v > 150 and max(c) - min(c) < 62: k = 'STL'
    elif b > r - 6 or (g > r + 8 and v > 85): k = 'KRB'; m = [m[0] * 1.02, m[1], max(m[2], m[1] * 1.02) if b > r - 6 else m[2]]
    elif r - b > 52 and r > 118: k = 'KRT'
    elif r > g + 3 and v < 112: k = 'KRF'
    else: k = 'KRG'
    t = [min(1., m[i] / TEX[k][i]) for i in range(3)]; top = max(t)
    if top < .62: t = [q * .62 / top for q in t]        # (the picture's shade side must not turn a roof black)
    return k, tuple(int(round(q * 255 / 12) * 12) if q < 1 else 255 for q in t)
WALLS = [('WPT', (224, 214, 190)), ('WPT', (170, 196, 178)), ('WPT', (160, 184, 196)), ('WPT', (206, 190, 158)), ('WRW', (214, 196, 170)), ('WRW', (178, 164, 146)), ('WTK', (210, 190, 170)), ('WZN', (226, 226, 222)), ('WZN', (190, 200, 206)),
         ('SHV', (226, 220, 206)), ('SHV', (196, 212, 200)), ('SHV', (208, 196, 168)), ('SHV', (190, 204, 214)), ('SHV', (222, 204, 192))]
WP = [6, 6, 5, 5, 10, 9, 7, 9, 6, 11, 8, 8, 6, 4]
shapely.prepare(main_u)
for h in H:
    hand = {k: h[k] for k in ('rf', 'tint', 'e', 'rise') if 'hand' in h}
    r = random.Random(round(h['x'] * 7) * 31 + round(h['z'] * 7)); A = h['l'] * h['w']; p = Point(h['x'], h['z']); d = main_u.distance(p); v = sum(h['c']) / 3
    h['d'] = d; h['rf'], h['tint'] = sheet(h['c']); h['a'] = not hand and DONE.distance(p) < 52 + h['w'] / 2 and h['z'] > 49720 and h['w'] > 12
    first = d < 32 + 46 and h['z'] > 49720
    h['fl'] = 2 if r.random() < (.62 if first else .16 + (A > 900) * .3) else 1
    h['shop'] = first and A > 420 and r.random() < .6
    h['flat'] = (h['rf'] == 'STL' and A > 620 and v > 165) or (h['shop'] and v > 125 and h['rf'] in ('STL', 'KRG'))
    if h['flat']: h['fl'] = 2 + (r.random() < .35)
    if A > 2300: h['fl'] = 1; h['flat'] = False
    if hand: h['flat'] = h['shop'] = h['a'] = False
    h['wall'] = r.choices(range(len(WALLS)), WP if d > 320 else [p * (2.6 if i > 8 else 1) for i, p in enumerate(WP)])[0]
    if h['flat'] or h['fl'] > 1 and r.random() < .6: h['wall'] = r.choice([9, 9, 10, 11, 12, 13])
    h['e'] = 13.5 if A > 2300 else {1: 9.9, 2: 19.9, 3: 29.9}[h['fl']] if (h['a'] or h['flat']) else (8.6 + r.random() * 2. if h['fl'] == 1 else 16.8 + r.random() * 2.6)
    h['arch'] = 'township' if h['shop'] or h['flat'] else 'house'
    if h['a'] and h['arch'] == 'township': h['fl'] = max(2, h['fl']); h['e'] = 13. + 10. * (h['fl'] - 1)
    h['rise'] = min(max(h['w'] * .5 * (.40 + .12 * r.random()), 2.4), 8.5)
    h.update(hand)
    if hand: h['fl'] = 1; h['wall'] = 9 if hand['rf'] == 'KRT' else 7
    h['hip'] = h['hand'] < 3 or h['hand'] in (5, 8, 11, 16) if hand else (not h['flat'] and h['l'] / h['w'] < 1.75 and r.random() < .3)
# eaves: neighbours that touch never share a height
# from 250 studs on a house is one piece (walls and roof together, dt_house 1 storey, dt_houseb 2 storeys)
for h in H:
    h['one'] = not ('hand' in h or h['a'] or h['flat']) and h['d'] > 250 and h['l'] * h['w'] < 2600
    if h['one']: h['hip'] = False; h['rise'] = h['e'] * (.42 if h['fl'] == 1 else .26)
T = STRtree([poly(h) for h in H]); lev = {}
for i, h in enumerate(H):
    used = {lev[int(j)] for j in T.query(poly(h, 1.2), predicate='intersects') if int(j) in lev}; lev[i] = next(k for k in range(40) if k not in used); h['lv'] = lev[i]
    if not h['a'] and not h['flat'] and 'hand' not in h: h['e'] = round(h['e'] - .25 * lev[i], 2)

# ------------------------------------------------------------------------------------------------------------ trees
im = cv2.imread(W + 'sat19.png'); s = cv2.GaussianBlur(im, (0, 0), 3).astype(np.float32); b_, g_, r_ = s[..., 0], s[..., 1], s[..., 2]; v_ = (r_ + g_ + b_) / 3
veg = ((2 * g_ - r_ - b_) / np.maximum(v_, 1) > .55) & (v_ < 78)
hs = cv2.cvtColor(im, cv2.COLOR_BGR2GRAY).astype(np.float32); rough = cv2.GaussianBlur((hs - cv2.GaussianBlur(hs, (0, 0), 4)) ** 2, (0, 0), 6)
veg &= rough > 14                               # (smooth green is grass or a pond)
dens = cv2.GaussianBlur(veg.astype(np.float32), (0, 0), 9)
hp = [poly(h) for h in H]; HT = STRtree(hp); no = unary_union([pond_u, PITCH, field_u.buffer(-14), RIVER.buffer(8)]); shapely.prepare(no); big10 = BIG.buffer(3); shapely.prepare(big10); shapely.prepare(lane_u)
cand = []
for z in np.arange(BOX[1] + 8, BOX[3] - 8, 7.): 
    xs = np.arange(BOX[0] + 8, BOX[2] - 8, 7.); pu, pv = px(xs, np.full(len(xs), z)); q = dens[np.clip(pv.astype(int), 0, dens.shape[0] - 1), np.clip(pu.astype(int), 0, dens.shape[1] - 1)]
    cand += [(float(q[k]) + RN.random() * .25, float(xs[k]) + RN.uniform(-3, 3), float(z) + RN.uniform(-3, 3)) for k in range(len(xs)) if q[k] > .46]
cand.sort(reverse=True); TREES = []; tg = {}
for q, x, z in cand:
    p = Point(x, z); d = main_u.distance(p) if z > 49500 else abs(LEG.distance(p)) + 33; far = d > 420
    kind = 1 if d < 700 and RN.random() < .2 else 0
    rad = 7.5 if kind else RN.uniform(9, 14.5) if d < 180 else RN.uniform(13, 19) if d < 420 else RN.uniform(18, 26) if d < 900 else RN.uniform(24, 32)
    sp = rad * (1.95 if d < 180 else 2.3 if d < 420 else 2.6) * (1.7 if kind else 1)
    c = (int(x // 40), int(z // 40))
    if any((x - a) ** 2 + (z - b) ** 2 < (.5 * (sp + s2)) ** 2 for i in (-1, 0, 1) for j in (-1, 0, 1) for a, b, s2 in tg.get((c[0] + i, c[1] + j), ())): continue
    if FLOORS.distance(p) < rad or p3c.intersects(p) or no.intersects(p) or big10.distance(p) < rad + 2 or lane_u.distance(p) < 2.5: continue
    near_h = HT.query(p.buffer(3.0 if not far else 1.5), predicate='intersects')
    if len(near_h): continue
    # the crown may hang over a roof only when it is taller than it
    tall = max([H[int(j)]['e'] + H[int(j)]['rise'] for j in HT.query(p.buffer(rad * .72), predicate='intersects')], default=0)
    hgt = RN.uniform(30, 40) if kind else min(42, max(RN.uniform(1.75, 2.3) * rad if rad < 15 else RN.uniform(26, 34), min(tall + rad * .95, 34)))
    TREES.append(dict(x=x, z=z, r=rad, h=hgt, k=kind, t=RN.uniform(0, 6.28), d=d)); tg.setdefault(c, []).append((x, z, sp))
print('trees', len(TREES), 'palms', sum(t['k'] for t in TREES))

# ----------------------------------------------------------------------------------------------------------- ground
C = 4; NX, NZ = (BOX[2] - BOX[0]) // C, (BOX[3] - BOX[1]) // C
def ras(g, m=None):
    a = np.zeros((NZ, NX), np.uint8) if m is None else m
    for q in getattr(g, 'geoms', [g]):
        if q.is_empty or q.geom_type != 'Polygon': continue
        f = lambda c: np.int32(np.round((np.array(c)[:, :2] - [BOX[0] + C / 2, BOX[1] + C / 2]) / C * 256))
        t = np.zeros((NZ, NX), np.uint8); cv2.fillPoly(t, [f(q.exterior.coords)], 1, shift=8)
        for i in q.interiors: cv2.fillPoly(t, [f(i.coords)], 0, shift=8)
        a |= t
    return a
xs, zs = np.meshgrid(np.arange(NX) * C + BOX[0] + C / 2, np.arange(NZ) * C + BOX[1] + C / 2); pu, pv = px(xs, zs)
sm = cv2.GaussianBlur(im, (0, 0), 6)[np.clip(pv.astype(int), 0, im.shape[0] - 1), np.clip(pu.astype(int), 0, im.shape[1] - 1)].astype(np.float32); green = (2 * sm[..., 1] - sm[..., 0] - sm[..., 2]) / np.maximum(sm.mean(2), 1)
GR = np.full((NZ, NX), ord('L'), np.uint8); GR[green < .55] = ord('D')
yard = cv2.dilate(ras(unary_union([p.buffer(2) for p in hp])), np.ones((3, 3), np.uint8)); yard = cv2.morphologyEx(yard, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8)); GR[(yard > 0) & (green < .62)] = ord('P')
GR[ras(PITCH) > 0] = ord('D'); GR[(ras(field_u) > 0) & (green < .5)] = ord('E')
main_b = ras(NEW.buffer(13)); GR[main_b > 0] = ord('P')
GR[ras(unary_union([g.buffer(h) for g, h, k in LANES if k not in ('tertiary',)])) > 0] = ord('P'); GR[ras(unary_union([g.buffer(h) for g, h, k in LANES if k == 'tertiary'])) > 0] = ord('C')
bank = ras(pond_u.buffer(5)); GR[bank > 0] = ord('M')
med = GR.copy()                                  # single cells out (short data, calm ground)
for ch in b'LDPE':
    pass
WA = ras(pond_u); FL = ras(unary_union([DONE, NEW]).buffer(-5.5))
low = [k for k in np.arange(S_DALA - 260, S_DALA + 30, 10.) if main.y(k) < 27]
FOOT = Polygon(np.vstack([main.off(np.array(low), np.full(len(low), -36.)), main.off(np.array(low), np.full(len(low), 36.))[::-1]])).buffer(0); FL |= ras(FOOT)
RV = ras(RIVER.buffer(30)) | ras(P3H)
code = GR.copy(); code[FL > 0] = ord('F'); code[WA > 0] = ord('w'); code[RV > 0] = ord('.')
pickle.dump(dict(H=H, TREES=TREES, code=code, BOX=BOX, C=C, GY=GY, MAIN=[(n, list(l.coords), a, b) for n, l, a, b in MAIN], LANES=[(list(g.coords), h, k) for g, h, k in LANES], BIG=BIG, NEW=NEW, DONE=DONE, PAVE=TR.pave, TROAD=TR.road, LEG=LEG, lane_u=lane_u, pond_u=pond_u, RIVER=RIVER, WALLS=WALLS, TEX=TEX, why=why, n0=n0), open(W + 'plan.pkl', 'wb'))
import collections
print('zone a', sum(h['a'] for h in H), 'shops', sum(h['shop'] for h in H), 'flat', sum(h['flat'] for h in H), collections.Counter(h['rf'] for h in H), 'ground', collections.Counter(map(chr, code.ravel())))

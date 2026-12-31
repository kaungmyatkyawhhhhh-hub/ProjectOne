"""dala_town33_out.py: plan.pkl (dala_town33.py) -> build/swarm31/dalatown/out/dala_town33.glb + tools/yangon/DalaTown33.luau + DalaTown33Ground.luau
No Studio, no upload. The luau files are written from dala_town33.src.luau next to this file."""
import sys, os, json, math, pickle, random, collections, glob
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..')); os.chdir(ROOT)
sys.path[:0] = [HERE, 'build/swarm31/dala', 'build/dala29']
import numpy as np, shapely
from shapely.geometry import Polygon, Point, LineString
from shapely.strtree import STRtree
import mk; from mk import M, pack
import kit_layout as KL, kit_pack, kit_panels
D = pickle.load(open('build/swarm31/dalatown/work/plan.pkl', 'rb')); H, TREES, code, BOX, GY = D['H'], D['TREES'], D['code'], D['BOX'], D['GY']
OUT = 'build/swarm31/dalatown/out/'; os.makedirs(OUT, exist_ok=True); X0, Z0 = BOX[0], BOX[1]; SAFE = 48960
B64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"; RN = random.Random(5)
def bits(vals):                                       # [(value, bits)] -> characters of 6 bits
    n = t = 0
    for v, b in vals: v = int(round(v)); assert 0 <= v < 1 << b, (v, b, vals); n = n << b | v; t += b
    k = -(-t // 6); n <<= k * 6 - t; return ''.join(B64[n >> 6 * (k - 1 - i) & 63] for i in range(k))
H = [h for h in H if X0 + 20 < h['x'] < BOX[2] - 20 and Z0 + 10 < h['z'] < BOX[3] - 20]; TREES = [t for t in TREES if X0 + 10 < t['x'] < BOX[2] - 10 and t['z'] < BOX[3] - 10]
def rect(h, g=0.): c, s = math.cos(h['t']), math.sin(h['t']); a, b = h['l'] / 2 + g, h['w'] / 2 + g; return [(h['x'] + c * p * a - s * q * b, h['z'] + s * p * a + c * q * b) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
# thinner with the distance (the view budget): beyond 760 to 850 studs from the main roads small roofs and every second tree are left out
RT = random.Random(8); H = [h for h in H if h['d'] < 850 or h['l'] * h['w'] > 480 or RT.random() < .25]
H = [h for h in H if h['d'] < 480 or h['l'] * h['w'] > 420 or RT.random() < .2]
TREES = [t for t in TREES if (t['d'] < 420 or RT.random() < (.46 if t['d'] < 760 else .34)) and D['lane_u'].distance(Point(t['x'], t['z'])) > .8 and D['pond_u'].distance(Point(t['x'], t['z'])) > .8]
HQ = STRtree([Polygon(rect(h)) for h in H]); TREES = [t for t in TREES if not len(HQ.query(Point(t['x'], t['z']).buffer(.8), predicate='intersects'))]
EAVE = 1.3                                            # how far the roof stands over the wall
# numbers as the tool will read them back
for h in H:
    h.update(x=round((h['x'] - X0) * 4) / 4 + X0, z=round((h['z'] - Z0) * 4) / 4 + Z0, l=round(h['l'] / .4) * .4, w=round(h['w'] / .4) * .4, t=round((h['t'] % math.pi) / math.pi * 512) % 512 * math.pi / 512, e=round(h['e'] * 4) / 4, rise=round(h['rise'] / .2) * .2)
# ------------------------------------------------------------------------------------------- kit houses (first row)
have = set()
for f in glob.glob('imports/sync/ygn1to1_p*/ygnkit_p*.rbxmx'): have |= set(KL._folder(f)['Meta'].split('PIDS=')[1].split('\n')[0].split())
kit = kit_panels.Kit(); DONE = D['DONE']; tiles = collections.defaultdict(list); pids, codes = {}, {}; ktris = collections.Counter(); lit = []; KV = []; nk = 0; missing = collections.Counter()
KW = {'KW0': (226, 224, 216), 'KW1': (216, 198, 158), 'KW2': (168, 198, 200), 'KW3': (190, 168, 138), 'KW4': (200, 208, 204), 'KW6': (222, 212, 194), 'KW7': (188, 200, 164)}
NIGHT = [(204, 160, 104), (204, 160, 104), (196, 190, 176), (176, 190, 200)]
HT = STRtree([Polygon(rect(h, .3)) for h in H])
def panel(key): return kit.panel(*key)
for i, h in enumerate(H):
    h['kit'] = False
    if not h['a'] or DONE.distance(Point(h['x'], h['z'])) > 40 + h['w'] / 2: h['a'] = False; continue
    g = Polygon(rect(h, -EAVE)); ring = list(g.exterior.coords)[:-1]; ring = ring if g.exterior.is_ccw else ring[::-1]; edges = []
    for k in range(4):
        a, b = ring[k], ring[(k + 1) % 4]; L = math.dist(a, b); nx, nz = (b[1] - a[1]) / L, -(b[0] - a[0]) / L; m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        if any(int(j) != i for j in HT.query(Point(m[0] + nx * 3.6, m[1] + nz * 3.6), predicate='intersects')): edges.append(1); continue
        front = LineString([m, (m[0] + nx * 75, m[1] + nz * 75)]).intersects(D['DONE']); edges.append((2 if front else 0) | (4 if front and h['arch'] == 'township' else 0))
    wall = RN.choice(list(KW)); tile = (int(h['x'] // 256), int(h['z'] // 256)); fl = h['fl']
    rec = KL.enc_building(tile, h['arch'], fl, wall, 0 if h['flat'] else 1, GY, ring, edges); recs = KL.expand('!' + rec, tile[0], tile[1], panel, kit.prop, info=[])
    lost = [r[1] for r in recs if r[0] in 'PQ' and r[1] not in have]
    if lost: missing.update(lost); h['a'] = False; continue
    nk += 1; h.update(kit=True, kwall=wall, tile=tile); tiles[tile].append(rec); h['e'] = round(kit_panels.height(h['arch'], fl) * 12) / 4
    for r in recs:
        if r[0] == 'B': codes.setdefault(r[8], len(codes)); ktris[tile] += 12; continue
        pids.setdefault(r[1], len(pids)); codes.setdefault(r[7], len(codes)); q = kit.data[r[1]]; ktris[tile] += sum(q[k].tris for k in 'WMCRG')
        nx, nz = math.sin(r[5]), math.cos(r[5])
        for kl in 'WMCRG':
            ms = q[kl]
            if ms.tris: KV.append((r[2], r[3], r[4], r[5], r[6], 1. if r[0] == 'P' else r[8], 1. if r[0] == 'P' else r[9], kl, KW[wall], np.array(ms.P)[np.array(ms.T)], np.array(ms.C)[np.array(ms.T)]))
        for pane in q.get('panes', ()):
            if RN.random() < .3: lit.append(([(r[2] + nz * a * r[6] + nx * (c + .1), r[3] + b, r[4] - nx * a * r[6] + nz * (c + .1)) for a, b, c in pane], (nx, 0, nz)))
print('kit houses', nk, 'tiles', len(tiles), 'pieces', len(pids), 'missing panels', dict(missing.most_common(3)), 'tris', sum(ktris.values()), 'worst tile', max(ktris.values(), default=0))
WALLN = list(KL.WALLS)
META = 'TILE=256\nLOAD=300\nPIDS=%s\nCODES=%s\n' % (' '.join(sorted(pids, key=pids.get)), ' '.join(sorted(codes, key=codes.get))) + KL.meta_lines()
# ------------------------------------------------------------------------------------------- walls (a box) and their looks
W, WI = [], {}
VAR = dict(WPT='YgnWoodPainted', WRW='YgnWoodRaw', WTK='YgnTeakPanel', WZN='YgnCorrugatedZinc')
def look(h):
    if h['kit']: k = ('KIT ' + h['kwall'], KW[h['kwall']])
    else:
        n, c = D['WALLS'][h['wall']]
        if h['flat'] and h['fl'] > 1: v = 'YgnShellShop%d' % (round(((h['e'] - 13.) % 10) / 2.5) % 4)
        elif n == 'SHV': v = 'YgnShellVilla%d' % (round(((h['e'] - 10.3) % 10) / 2.5) % 4)
        else: v = VAR[n]
        k = (v, c)
    if k not in WI: WI[k] = len(W); W.append(k)
    return WI[k]
P, PI = [], {}
def roof(h):
    k = (h['rf'], h['tint'])
    if k not in PI: PI[k] = len(P); P.append(k)
    return PI[k]
hs = []
for h in H:
    form = 3 if h['one'] and h['fl'] == 1 else 4 if h['one'] else (6 if h['kit'] else 2) if h['flat'] else 1 if h['hip'] else 0
    if h['kit'] and not h['flat']: form = 7 if h['hip'] else 5
    h['form'] = form; h['ri'] = roof(h)
    if h['one']: h['wi'] = 0
    else: h['wi'] = look(h)
    hs.append(bits([((h['x'] - X0) * 4, 14), ((h['z'] - Z0) * 4, 15), (h['l'] / .4, 9), (h['w'] / .4, 8), (h['t'] / math.pi * 512, 9), (h['e'] * 4, 7), (h['rise'] / .2, 6), (roof(h), 9), (h['wi'], 7), (form, 3)]))
assert len(W) <= 128, len(W)
TN = ['dt_crown', 'dt_grove', 'dt_palm']; ts = []
for t in TREES:
    t['m'] = 2 if t['k'] else 0 if t['d'] < 85 else 1; t['r'] = round(t['r'] * 2) / 2; t['h'] = round(t['h'])
    ts.append(bits([((t['x'] - X0) * 4, 14), ((t['z'] - Z0) * 4, 15), (t['r'] * 2, 7), (t['h'], 6), (t['t'] / 6.2832 * 31, 5), (t['m'], 2)]))
# ------------------------------------------------------------------------------------------- meshes
WHITE = (255, 255, 255); UP = np.array([0, 1., 0])
def house(name, e, wall):                              # 30 x 18 on plan with eaves, wall height e, ridge 9 over it
    m = M(name, 'roof'); a, b, r = 15., 9., 9.; s = math.hypot(b, r); U = 5.4
    for z in (-1, 1):                                  # sheets lie down the slope
        q = [(-a, e, z * b), (a, e, z * b), (a, e + r, 0), (-a, e + r, 0)]; m.poly(q, WHITE, np.array([0, b, z * r]), [(-a / U, s / U), (a / U, s / U), (a / U, 0), (-a / U, 0)], [.86, .86, 1, 1])
    if wall:
        x, z = a - EAVE, b - EAVE; g = (208, 203, 194)
        for f in (-1, 1):
            m.poly([(-x, 0, f * z), (x, 0, f * z), (x, e + .1, f * z), (-x, e + .1, f * z)], g, np.array([0, 0, f]), [(-x / U, e / U), (x / U, e / U), (x / U, 0), (-x / U, 0)], [.72, .72, .62, .62])
            m.poly([(f * x, 0, -z), (f * x, 0, z), (f * x, e + r * EAVE / b, z), (f * x, e + r, 0), (f * x, e + r * EAVE / b, -z)], g, np.array([f, 0, 0]), [(-z / U, e / U), (z / U, e / U), (z / U, 0), (0, -r / U), (-z / U, 0)], [.72, .72, .74, .9, .74])
    else:
        m.poly([(-a, e, -b), (a, e, -b), (a, e, b), (-a, e, b)], (110, 106, 100), -UP)
        for f in (-1, 1): m.poly([(f * (a - .8), e, -b), (f * (a - .8), e, b), (f * (a - .8), e + r, 0)], (214, 208, 196), np.array([f, 0, 0]), None, [.7, .7, .9])
m = M('dt_hip', 'roof')
for q in ([(-15, 0, -9), (15, 0, -9), (6, 9, 0), (-6, 9, 0)], [(15, 0, 9), (-15, 0, 9), (-6, 9, 0), (6, 9, 0)], [(15, 0, -9), (15, 0, 9), (6, 9, 0)], [(-15, 0, 9), (-15, 0, -9), (-6, 9, 0)]):
    c = np.mean(q, 0); i = 0 if abs(c[2]) > abs(c[0]) else 2; m.poly(q, WHITE, np.array([c[0], 9, c[2]]), [(p[i] / 5.4, (1 - p[1] / 9) * 2.36) for p in q], [.86, .86, 1, 1][:len(q)] if len(q) == 4 else [.86, .86, 1])
m.poly([(-15, 0, -9), (15, 0, -9), (15, 0, 9), (-15, 0, 9)], (110, 106, 100), -UP)
house('dt_gable', 0., False); E1, E2 = 9 / .42, 9 / .26; house('dt_house', E1, True); house('dt_houseb', E2, True)
ATL = json.load(open('imports/trees/tree_atlas.json')); SP = {k: v['rect'] for k, v in ATL['sprites'].items()}; bark = ATL['bark']; BK = ((bark[0] + bark[2]) / 2, (bark[1] + bark[3]) / 2)
def lobe(m, c, r, hh, n, sp, seed, teeth):
    """a jagged leafy hat: round top, hem of long and short tips"""
    q = random.Random(seed); x0, y0, x1, y1 = SP[sp]; um, vm, su, sv = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) * .32, (y1 - y0) * .32; a0 = q.uniform(0, 6)
    def ring(k, rad, y, j=0.): return [(c[0] + math.cos(a0 + 6.2832 * i / k) * (rr := rad * (1 + j * (-1) ** i) * q.uniform(.92, 1.08)), c[1] + y * q.uniform(.94, 1.06) + (0 if not j else (-1) ** i * -.05 * hh), c[2] + math.sin(a0 + 6.2832 * i / k) * rr) for i in range(k)]
    up, low = ring(n, r * .74, hh * .76), ring(teeth, r, hh * .2, .1); top = (c[0] + r * .1, c[1] + hh, c[2] - r * .06)
    def uv(p):                                         # (by the way down from the top, so steep sides don't smear)
        dx, dz = p[0] - c[0], p[2] - c[2]; q_ = math.hypot(dx, dz) or 1; w_ = 0 if p is top else .5 if p in up else 1.; return um + dx / q_ * w_ * su, vm + dz / q_ * w_ * sv
    f = lambda a, b, d, s: m.tri([a, b, d], WHITE, np.array([(a[0] + b[0] + d[0]) / 3 - c[0], hh * .5, (a[2] + b[2] + d[2]) / 3 - c[2]]), [uv(a), uv(b), uv(d)], s)
    for i in range(n): f(top, up[i], up[(i + 1) % n], [.92, .78, .78])
    w = teeth // n
    for i in range(n):
        a, b = up[i], up[(i + 1) % n]; L = [low[(i * w + k) % teeth] for k in range(w + 1)]
        f(a, L[0], L[1], [.78, .42, .5]); f(a, L[1], b, [.78, .5, .78])
        if w == 2: f(b, L[1], L[2], [.78, .5, .42])
def trunk(m, r, y): 
    for k in range(3):
        a, b = (r * math.cos(2.094 * k), r * math.sin(2.094 * k)), (r * math.cos(2.094 * (k + 1)), r * math.sin(2.094 * (k + 1))); m.poly([(a[0], 0, a[1]), (b[0], 0, b[1]), (b[0] * .7, y, b[1] * .7), (a[0] * .7, y, a[1] * .7)], WHITE, np.array([a[0] + b[0], 0, a[1] + b[1]]), [BK] * 4, [.7, .7, .45, .45])
m = M('dt_crown', 'leaf'); trunk(m, .07, .42); lobe(m, (0, .26, 0), .9, .7, 5, 'broad', 3, 10); lobe(m, (.42, .2, .3), .55, .5, 4, 'rainA', 8, 4)       # height 1, radius about 1
m = M('dt_grove', 'leaf'); lobe(m, (0, .08, 0), 1., .9, 4, 'broadB', 4, 8)
m = M('dt_palm', 'leaf'); trunk(m, .13, .8); q = random.Random(9); x0, y0, x1, y1 = SP['rainC']; um, vm = (x0 + x1) / 2, (y0 + y1) / 2
for k in range(7):                                      # (height 1; a frond bends down over 1 radius)
    a = 6.2832 * k / 7 + q.uniform(-.2, .2); c, s = math.cos(a), math.sin(a); w = .2; r = q.uniform(.85, 1.05); y = .8; p = lambda d, u, h: (c * d - s * u, y + h, s * d + c * u); lift = q.uniform(.08, .2)
    A, B0, B1, T = p(.04, 0, .02), p(r * .5, -w, lift * .8), p(r * .5, w, lift * .8), p(r, 0, -.12 - .1 * q.random())
    for t_, sh in (((A, B0, B1), (.6, .8, .85)), ((B0, T, B1), (.8, .55, .85))): m.tri(t_, WHITE, UP, [(um + (v[0]) * .1, vm + v[2] * .06) for v in t_], sh)
# roads on from the crossing: slab, pavements, low median, paint (0.06 over the slab)
Y = 14.6; road_tris = 0; WH, YE = (225, 224, 216), (214, 170, 60)
for n, pts, h0, h1 in D['MAIN']:
    l = LineString(pts); k = n.lower(); RD, KB, PT = M('dt_road_' + k, 'ccroad'), M('dt_kerb_' + k, 'conc'), M('dt_paint_' + k, 'white')
    step = 34.; N = int(l.length / step); fr = []
    for i in range(N + 1):
        s = l.length * i / N; a, b = np.array(l.interpolate(max(s - 4, 0)).coords[0]), np.array(l.interpolate(min(s + 4, l.length)).coords[0]); d = (b - a) / np.linalg.norm(b - a); c = np.array(l.interpolate(s).coords[0]); fr.append((s, c, np.array([-d[1], d[0]]), h0 + (h1 - h0) * min(1, s / 220)))
    v3 = lambda p, y: (p[0], y, p[1])
    for (s0, c0, q0, w0), (s1, c1, q1, w1) in zip(fr[:-1], fr[1:]):
        L0, L1, R0, R1 = c0 - q0 * w0, c1 - q1 * w1, c0 + q0 * w0, c1 + q1 * w1; RD.poly([v3(L0, Y), v3(R0, Y), v3(R1, Y), v3(L1, Y)], WHITE, UP, [p / 60 for p in (L0, R0, R1, L1)])
        if s0 == 0:                                      # a lip 0.05 lower under the finished road's end: no dark hairline between the two
            d = (c1 - c0) / np.linalg.norm(c1 - c0) * 2.5; RD.poly([v3(L0 - d, Y - .05), v3(R0 - d, Y - .05), v3(R0, Y - .05), v3(L0, Y - .05)], WHITE, UP, [p / 60 for p in (L0 - d, R0 - d, R0, L0)])
        if s0 < 640:
            for f, a, b, w in ((-1, L0, L1, 0), (1, R0, R1, 0)):
                if s0 == 0:                             # joins the finished pavement, which ends square to the map and not to the road: no overlap, no gap
                    d = (c1 - c0) / np.linalg.norm(c1 - c0); g_ = Polygon([a - d * 16, b, b + q1 * f * 8, a - d * 16 + q0 * f * 8]).difference(D['PAVE'].buffer(.05)).difference(D['TROAD'].buffer(.02))
                    for p in getattr(g_, 'geoms', [g_]):
                        if p.area > 1: KB.area(p, Y + .55, (176, 170, 158), uv=None); KB.wall(p, GY - .5, Y + .55, (180, 174, 162))
                    continue
                a2, b2 = a + q0 * f * 8, b + q1 * f * 8; KB.poly([v3(a, Y + .55), v3(b, Y + .55), v3(b2, Y + .55), v3(a2, Y + .55)], (176, 170, 158), UP); KB.poly([v3(a, Y - .3), v3(b, Y - .3), v3(b, Y + .55), v3(a, Y + .55)], (188, 184, 172), np.array([-q0[0] * f, 0, -q0[1] * f])); KB.poly([v3(a2, GY - .5), v3(b2, GY - .5), v3(b2, Y + .55), v3(a2, Y + .55)], (170, 164, 150), np.array([q0[0] * f, 0, q0[1] * f]))
        else:
            for f, a, b in ((-1, L0, L1), (1, R0, R1)): RD.poly([v3(a, GY - .5), v3(b, GY - .5), v3(b, Y), v3(a, Y)], (190, 186, 176), np.array([q0[0] * f, 0, q0[1] * f]))
        if s0 > 20:
            for f in (-1, 1): KB.poly([v3(c0 + q0 * f * 1.6, Y - .1), v3(c1 + q1 * f * 1.6, Y - .1), v3(c1 + q1 * f * 1.6, Y + .5), v3(c0 + q0 * f * 1.6, Y + .5)], (196, 190, 176), np.array([q0[0] * f, 0, q0[1] * f]))
            KB.poly([v3(c0 - q0 * 1.6, Y + .5), v3(c0 + q0 * 1.6, Y + .5), v3(c1 + q1 * 1.6, Y + .5), v3(c1 - q1 * 1.6, Y + .5)], (120, 128, 92), UP)
        if s0 < 800:
            for f in (-1, 1):
                a, d = c0 + q0 * f * w0 * .5, (c1 - c0) / np.linalg.norm(c1 - c0); b = a + d * 9; q = np.array([-d[1], d[0]]) * .225; PT.poly([v3(a - q, Y + .06), v3(b - q, Y + .06), v3(b + q, Y + .06), v3(a + q, Y + .06)], WH, UP)
                a, b = c0 + q0 * f * 3.2, c1 + q1 * f * 3.2; PT.poly([v3(a - q0 * .2, Y + .06), v3(b - q1 * .2, Y + .06), v3(b + q1 * .2, Y + .06), v3(a + q0 * .2, Y + .06)], YE, UP)
# lit windows at night: the kit's own panes, and one or two on the wall of the other houses that looks at the road
main_l = shapely.unary_union([LineString(p) for _, p, _, _ in D['MAIN']] + [D['DONE'], D['LEG']])
for i, h in enumerate(H):
    if h['kit'] or 'hand' in h or h['d'] > 620 or RN.random() > (.62 if h['d'] < 250 else .3): continue
    ex = EAVE; c, s = math.cos(h['t']), math.sin(h['t']); best = None
    sc = (h['l'] / 30, h['w'] / 18) if h['one'] else (1, 1); a, b = h['l'] / 2 - ex * sc[0], h['w'] / 2 - ex * sc[1]
    for f, (nx, nz, d, half) in enumerate(((c, s, a, b), (-c, -s, a, b), (-s, c, b, a), (s, -c, b, a))):
        p = Point(h['x'] + nx * (d + 5), h['z'] + nz * (d + 5))
        if len(HT.query(p, predicate='intersects')): continue
        v = main_l.distance(p) - half * .3
        if best is None or v < best[0]: best = (v, nx, nz, d, half)
    if not best: continue
    _, nx, nz, d, half = best; tx, tz = -nz, nx
    for y in ((3.4,) if h['fl'] == 1 else (3.6, 13.)):
        for u in ([0] if half < 9 else RN.sample([-half * .45, half * .45], RN.choice((1, 1, 2)))):
            q = lambda a_, b_: (h['x'] + nx * (d + .14) + tx * a_, GY + b_, h['z'] + nz * (d + .14) + tz * a_); base = 0
            if h['z'] < SAFE: continue                 # (there the ground is only known in Studio)
            lit.append(([q(u - 1.5, y), q(u + 1.5, y), q(u + 1.5, y + 2.8), q(u - 1.5, y + 2.8)], (nx, 0, nz)))
cell = {}
for w, n in lit:
    c = (int(w[0][0] // 1100), int(w[0][2] // 1100)); cell.setdefault(c, len(cell)); nm = 'NWH%d' % cell[c]; m = M.all.get(nm) or M(nm, 'night'); m.poly(w, RN.choice(NIGHT), np.array(n, float))
J = pack(OUT + 'dala_town33.glb', dict(linear=False))
print('glb', os.path.getsize(OUT + 'dala_town33.glb'), {k: (v['tris'], [round(q) for q in v['size']]) for k, v in J.items()}, 'lit', len(lit))
assert all(max(v['size']) < 2040 for v in J.values())
lean = lambda n: (lambda v: (lambda ar, xs, lo, hi: float(((xs * ar).sum() / ar.sum() - (lo + hi) / 2) / (hi - lo)))(np.linalg.norm(np.cross(v[:, 1] - v[:, 0], v[:, 2] - v[:, 0]), axis=1), v[:, :, 0].mean(1), v[:, :, 0].min(), v[:, :, 0].max()))(np.concatenate(M.all[n].V).reshape(-1, 3, 3))
LN = max((n for n in J if n[:7] == 'dt_kerb' or n[:7] == 'dt_road'), key=lambda n: abs(lean(n))); print('lean', LN, lean(LN)); assert abs(lean(LN)) > .03
# ------------------------------------------------------------------------------------------- ground, run lengths
from scipy import ndimage
g = code.copy(); new = np.zeros_like(g, bool)
import cv2
def ras(p_):
    t = np.zeros(g.shape, np.uint8)
    for p in getattr(p_, 'geoms', [p_]):
        if p.geom_type == 'Polygon': cv2.fillPoly(t, [np.int32(np.round((np.array(q.coords) - [X0 + 2, Z0 + 2]) / 4 * 256)) for q in [p.exterior, *p.interiors]], 1, shift=8)   # (even-odd: holes stay open)
    return t > 0
g[ras(D['NEW']) & ~ras(D['DONE'])] = ord('R')
lets = [ord(c) for c in 'LDPE']                         # calm edges: each cell takes what most of its 5 x 5 neighbours are
free = np.isin(g, lets); vote = np.stack([ndimage.uniform_filter((g == c).astype(np.float32), 5) for c in lets]); g[free] = np.array(lets, np.uint8)[vote.argmax(0)][free]
lane = ras(D['lane_u']) & free; g[lane] = ord('P')
for ch in 'LDPE':                                      # specks under 6 cells go to what is round them
    lab, n = ndimage.label(g == ord(ch)); sz = ndimage.sum(np.ones_like(lab), lab, np.arange(n + 1)); small = (sz[lab] < 12) & (lab > 0); keep = np.isin(g, [ord(c) for c in 'LDPE']) & ~small
    idx = ndimage.distance_transform_edt(~keep, return_distances=False, return_indices=True); g[small] = g[tuple(idx)][small]
rows = []
for r in g:
    cut = np.flatnonzero(np.diff(r)) + 1; st = np.r_[0, cut, len(r)]; rows.append(''.join(chr(r[a]) + (B64[n] if (n := int(b - a)) < 48 else B64[48 + (n >> 6)] + B64[n & 63]) for a, b in zip(st[:-1], st[1:])))
assert max(len(r) for r in g) < 1024
GT = '\n'.join(rows); print('ground', g.shape, len(GT))
# ponds: one level each; north of SAFE under the lowest bank round it
S = np.load('build/city_1to1/terrain_P3_state.npz'); TH, OR = S['H'], S['origin']; ponds = []
for p in getattr(D['pond_u'], 'geoms', [D['pond_u']]):
    if p.is_empty: continue
    b = p.bounds; lev = 12.4
    if (b[1] + b[3]) / 2 < SAFE:
        ring = np.array(p.buffer(10).exterior.coords); i, j = ((ring[:, 1] - OR[1]) // 4).astype(int), ((ring[:, 0] - OR[0]) // 4).astype(int); A = TH if TH.shape[1] > TH.shape[0] else TH.T; lev = min(12.4, float(np.min(TH[j.clip(0, TH.shape[0] - 1), i.clip(0, TH.shape[1] - 1)])) - 1.4)
        ponds.append('%d,%d,%d,%d,%.1f' % (b[0] - 6, b[1] - 6, b[2] + 6, b[3] + 6, lev))
print('ponds with an own level', ponds)
# ------------------------------------------------------------------------------------------- the tool
src = open(os.path.join(HERE, 'dala_town33.src.luau'), encoding='utf8').read()
def long(s): assert ']==]' not in s; return '[==[' + s + ']==]'
def wrapl(L, n): return '\n'.join(''.join(L[i:i + n]) for i in range(0, len(L), n))
sub = dict(HOUSES=wrapl(hs, 12), TREES=wrapl(ts, 22), ROOFS=' '.join('%s,%d,%d,%d' % (a, *b) for a, b in P), WALLS=' '.join('%s,%d,%d,%d' % (a.replace(' ', ':'), *b) for a, b in W), META=META, KIT='\n'.join('%d_%d !%s' % (*t, ''.join(v)) for t, v in sorted(tiles.items())),
           PIECES='\n'.join('%s %s %d %d %d %d %d %d %d' % (n, v['mat'], v['tris'], *[round(100 * q) for q in v['mid']], *[round(100 * q) for q in v['size']]) for n, v in J.items()), LEANN=LN, LEAN='%.4f' % abs(lean(LN)), LEANPOS='true' if lean(LN) > 0 else 'false', PONDS=';'.join(ponds),
           X0=X0, Z0=Z0, NX=g.shape[1], NZ=g.shape[0], GY=GY, SAFE=SAFE, NH=len(hs), NT=len(ts), HL=len(hs[0]), TL=len(ts[0]), E1='%.4f' % E1, E2='%.4f' % E2, KTRIS=sum(ktris.values()))
for k, v in sub.items(): src = src.replace('@%s@' % k, str(v))
import re; assert not re.findall(r'@[A-Z0-9]+@', src), re.findall(r'@[A-Z0-9]+@', src)
main_, gnd = src.split('--==GROUND==--\n'); gnd = gnd.replace('$GROUNDTEXT$', GT)
open('tools/yangon/DalaTown33.luau', 'w', encoding='utf8', newline='\n').write(main_); open('tools/yangon/DalaTown33Ground.luau', 'w', encoding='utf8', newline='\n').write(gnd); print('luau', len(main_), len(gnd)); assert max(len(main_), len(gnd)) < 190000
pickle.dump(dict(KV=KV, H=H, TREES=TREES, g=g, J=J, W=W, P=P, ktris=ktris, lit=lit, E1=E1, E2=E2, EAVE=EAVE, tiles=dict(tiles), meta=META, V={n: (np.concatenate(m.V), np.concatenate(m.C), np.concatenate(m.U)) for n, m in M.all.items()}), open('build/swarm31/dalatown/work/out.pkl', 'wb'))

"""pack_place.py: layout.json + scene.pkl -> the DATA block of ../GemsMuseumInside.luau (what stands where, the plain boxes behind the
meshes, the lights, the points the server uses), and the checks that need no Studio.   GEMS_TMP=<scratch> python pack_place.py
room space: x right (south), y up from the floor, z into the building; turn = CFrame.Angles(0, rad(turn), 0)"""
import json, os, pickle, math, re, sys
import numpy as np
D = os.path.dirname(os.path.abspath(__file__)); L = json.load(open(os.path.join(D, 'layout.json'))); A, SC = pickle.load(open(os.path.join(os.environ['GEMS_TMP'], 'scene.pkl'), 'rb')); X = 42.4
B = []                                                          # name, kind (S = solid, hidden right behind a mesh; C = clear), shape, x y z, sx sy sz, turn
def lohi(n, k, a, b): B.append((n, k, 'B', *[(p + q) / 2 for p, q in zip(a, b)], *[q - p for p, q in zip(a, b)], 0))
def rod(n, k, x, z, r, y0, y1): B.append((n, k, 'Y', x, (y0 + y1) / 2, z, r * 2, y1 - y0, r * 2, 0))
lohi('FloorHall', 'C', (-42.4, -1, -14.5), (42.4, 0, 62)); lohi('FloorLobby', 'C', (0, -1, -40.6), (42.4, 0, -14.5))
lohi('Right', 'S', (42.5, 0, -39.6), (42.75, 13.2, 62)); lohi('Left', 'S', (-42.75, 0, -14), (-42.5, 13.2, 62)); lohi('Back', 'S', (-42.4, 0, 62.1), (42.4, 13.2, 63))
for a, b in ((-42.4, 5.2), (11.9, 30.7), (37.4, 42.4)): lohi('Middle', 'S', (a, 0, -14.9), (b, 13.2, -14.1))
for a, b in ((5.2, 11.9), (30.7, 37.4)): lohi('Lintel', 'S', (a, 8.5, -14.9), (b, 13.2, -14.1))
lohi('LobbyLeft', 'S', (-1, 0, -39.6), (-.1, 13.2, -15)); lohi('FrontA', 'S', (0, 0, -40.5), (18.9, 13.2, -39.7)); lohi('FrontB', 'S', (29.1, 0, -40.5), (42.4, 13.2, -39.7))
lohi('TopHall', 'S', (-42.4, 12.2, -14), (42.4, 12.8, 62)); lohi('TopLobby', 'S', (0, 13.5, -39.6), (42.4, 14, -15))
for x, z in L['columns']: lohi('Column', 'S', (x - 1.24, .1, z - 1.24), (x + 1.24, 11.9, z + 1.24))
for x, z in L['mosaic']: rod('Column', 'S', x, z, 1.18, .1, 12.6)
def local(n, x, z, turn, a, b):
    c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn)); m = [(p + q) / 2 for p, q in zip(a, b)]; B.append((n, 'C', 'B', x + m[0] * c + m[2] * s, m[1], z - m[0] * s + m[2] * c, *[q - p for p, q in zip(a, b)], turn))
for x, z, w in L['stalls']:
    local('Counter', x, z, w, (-5, 0, -4), (5, 3.1, -2.3))
    for s in (-1, 1): local('Counter', x, z, w, (s * 5.375 - .875, 0, -2.75), (s * 5.375 + .875, 3.1, 4))
for x, w in ((4.6, -90), (37.8, 90)): local('Desk', x, -31.4, w, (-3.6, 0, -1.4), (3.6, 2.9, 1.3))
local('Board', 9.4, -27.4, -24, (-2.5, 0, -.12), (2.5, 6.4, .25)); rod('ShowStand', 'C', *L['show'], 3.3, 0, 2.95)
for x, z, _ in L['statues']: rod('Statue', 'C', x, z, .85, 0, 5.4)
for x, z in L['trees']: rod('Tree', 'C', x, z, 1.0, 0, 2.2)
P = dict(ShopDesk=(6.6, 3, -31.4), VipDesk=(35.8, 3, -31.4), Alarm=(0, 11, 19), AlarmLobby=(21.2, 11.6, -28))
bad = []
# 1. nothing visible may be buried in a solid box, or lie within 0.05 of its face (that would flicker)
M = {n: [np.array(t[0]) for t in T] for n, tex, T in A}; T = np.concatenate([np.stack([p @ np.array(m)[:3, :3].T + np.array(m)[:3, 3] for p in M[n]]) for n, m in SC]); names = np.concatenate([[n] * len(M[n]) for n, m in SC])
print(len(T), 'triangles in the hall'); e = np.linalg.norm(T - np.roll(T, 1, 1), axis=2).max(1); pts, own = [], []
for i, t in enumerate(T):
    k = int(min(40, max(2, e[i] / .5))); a, b = np.meshgrid(np.arange(k + 1) / k, np.arange(k + 1) / k); a, b = a.ravel(), b.ravel(); q = a + b <= 1.0001; a, b = a[q], b[q]; pts.append(t[0] + a[:, None] * (t[1] - t[0]) + b[:, None] * (t[2] - t[0])); own.append(np.full(len(a), i))
pts, own = np.concatenate(pts), np.concatenate(own)
for b in B:
    if b[1] != 'S': continue
    d = np.abs(pts - np.array(b[3:6])) - np.array(b[6:9]) / 2
    if b[2] == 'Y': r = np.hypot(pts[:, 0] - b[3], pts[:, 2] - b[5]) - b[6] / 2; hit = (r < .05) & (d[:, 1] < .05)
    else: hit = (d < .05).all(1)
    if hit.any(): c = sorted(set(names[own[hit]])); q = pts[hit]; bad.append('visible faces in or on %s at %s: %s %s..%s' % (b[0], [round(v, 1) for v in b[3:6]], c, q.min(0).round(2), q.max(0).round(2)))
# 2. solid boxes do not run into each other
S = [b for b in B if b[1] == 'S']
for i, a in enumerate(S):
    for b in S[i + 1:]:
        if all(abs(a[3 + k] - b[3 + k]) < (a[6 + k] + b[6 + k]) / 2 - .001 for k in range(3)): bad.append('boxes overlap: %s %s / %s %s' % (a[0], a[3:9], b[0], b[3:9]))
# 3. walk paths: a round body 6 studs wide from the street door
g = .25; xs = np.arange(-X, X, g); zs = np.arange(-41, 62, g); GX, GZ = np.meshgrid(xs, zs, indexing='ij'); far = np.full(GX.shape, 99.)
for b in B:
    if b[4] - b[7] / 2 > 5 or b[4] + b[7] / 2 < .2: continue
    if b[2] == 'Y': d = np.hypot(GX - b[3], GZ - b[5]) - b[6] / 2
    else:
        c, s = math.cos(math.radians(b[9])), math.sin(math.radians(b[9])); u, v = GX - b[3], GZ - b[5]; lx, lz = u * c - v * s, u * s + v * c; ex, ez = np.abs(lx) - b[6] / 2, np.abs(lz) - b[8] / 2; d = np.hypot(np.maximum(ex, 0), np.maximum(ez, 0)) + np.minimum(np.maximum(ex, ez), 0)
    far = np.minimum(far, d)
free = far >= 3.0; seen = np.zeros_like(free); st = [(int((24 + X) / g), int((-37 + 41) / g))]; assert free[st[0]], 'the street door is blocked'; seen[st[0]] = True
while st:
    i, j = st.pop()
    for a, b in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
        if 0 <= a < free.shape[0] and 0 <= b < free.shape[1] and free[a, b] and not seen[a, b]: seen[a, b] = True; st.append((a, b))
def reach(n, x, y, z, lim):
    d = np.sqrt((GX - x) ** 2 + (GZ - z) ** 2 + (3 - y) ** 2)[seen].min()
    if d > lim: bad.append('%s: nearest free spot %.1f away, limit %.1f' % (n, d, lim))
    return d
R = []
for i, (x, z, w) in enumerate(L['stalls']): c, s = math.cos(math.radians(w)), math.sin(math.radians(w)); R.append(reach('stall %d' % (i + 1), x - 3.1 * s, 2.6, z - 3.1 * c, 7))
R += [reach('shop desk', *P['ShopDesk'], 9), reach('VIP desk', *P['VipDesk'], 9), reach('Legends Heart', L['show'][0], 4.3, L['show'][1], 8)]
print('walk paths 6 studs wide from the street door: free spot to prompt %.1f to %.1f studs (12 stalls, 2 desks, the Heart)' % (min(R), max(R))); print('PROBLEMS', len(bad)); [print('  ', b) for b in bad]
# 4. the data block
f = lambda v: ('%.3f' % v).rstrip('0').rstrip('.').replace('-0', '0') if abs(v) < .0005 else ('%.3f' % v).rstrip('0').rstrip('.'); row = lambda *v: '\t\t{ ' + ', '.join('"%s"' % q if isinstance(q, str) else f(q) for q in v) + ' },'
o = ['-- DATA (written by gems/pack_place.py; do not edit by hand)', 'local DATA = {', '\ttriangles = %d,' % L['total'], '\t-- mesh = { middle x, y, z, size x, y, z, triangles, look }']
for k in ('Kit', 'Room'): o.append('\t%s = {' % k); o += ['\t\t%s = { %s, %d, "%s" },' % (n, ', '.join(f(v) for v in i['centre'] + i['size']), i['tris'], i['tex']) for n, i in L['info'][k].items() if not n.startswith('KitRef')]; o.append('\t},')
o.append('\tstalls = { -- x, z, turn'); o += [row(*s) for s in L['stalls']]; o.append('\t},'); o.append('\tpieces = { -- mesh, x, z, turn')
for n, k in (('Column', 'columns'), ('MosaicColumn', 'mosaic'), ('Stool', 'stools'), ('Statue', 'statues'), ('Tree', 'trees')): o += [row(n, *(list(p) + [0])[:3]) for p in L[k]]
o.append('\t},'); o.append('\tboxes = { -- name, S solid (hidden behind a mesh, stops the camera) / C clear, B box / Y upright cylinder, middle, size, turn'); o += [row(*b) for b in B]; o.append('\t},')
o.append('\tlights = { -- x, y, z, range, where'); o += [row(*b) for b in L['lights']]; o.append('\t},'); o.append('\tpoints = {'); o += ['\t\t%s = { %s },' % (n, ', '.join(f(v) for v in p)) for n, p in P.items()]; o += ['\t},', '\tshow = { %s },' % ', '.join(f(v) for v in L['show']), '}', '-- END DATA']
p = os.path.join(D, '..', 'GemsMuseumInside.luau')
if os.path.exists(p): s = open(p, encoding='utf8').read(); s = re.sub(r'-- DATA \(.*?-- END DATA', lambda m: '\n'.join(o), s, flags=re.S); open(p, 'w', encoding='utf8', newline='\n').write(s); print('wrote', os.path.normpath(p))
print(len(B), 'boxes'); sys.exit(1 if bad else 0)

"""dala_trees33_test.py: reads the trees back out of the finished DalaTrees33.luau; places, and the view budget of town + trees at 120 cameras."""
import os, re, io, contextlib, math, pickle, collections
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..')); os.chdir(ROOT)
src = open(HERE + '/dala_town33_test.py', encoding='utf8').read().replace('for t in TR: it.append', 'for t in []: it.append').replace('__file__', repr(HERE + '/x.py')); qq = io.StringIO()
with contextlib.redirect_stdout(qq): exec(src)
s = open('tools/yangon/DalaTrees33.luau', encoding='utf8').read(); Q = pickle.load(open('build/swarm31/dalatown/work/trees33.pkl', 'rb')); bad = 0
PT = {r.split()[0]: int(r.split()[1]) for r in grab('PIECES').split('\n')}; t = re.sub(r'\s', '', grab('TREES')); nl = 8; N33 = [un(t[i:i + nl], (12, 13, 3, 2, 6, 6, 5)) for i in range(0, len(t), nl)]; N33 = [dict(x=X0 + a, z=Z0 + b, near=c, far=d, r=e / 32, h=f / 32) for a, b, c, d, e, f, _ in N33]
from dala_trees33 import pick, side
FT = dict(RainA=1632, RainB=1420, Shade=1526, FlameA=2030, FlameB=2034); RAD = dict(RainA=27.1, RainB=27.5, Shade=17.8, FlameA=27, FlameB=27); FN = ['df_rain', 'df_broad', 'df_palm']; LN_ = ['dl_rain', 'dl_broad', 'dl_palm']
for n in N33: k = pick(n['x'], n['z']); n['nt'] = FT[k] if n['near'] == 0 else 1190 if n['near'] < 3 else PT[LN_[n['near'] % 7 - 3]]; n['ft'] = PT[FN[n['far']]]; n['nt'] = n['ft'] if n['near'] == 7 else n['nt']; n['R'] = RAD[k] * n['r'] if n['near'] == 0 else 11 * n['r'] if n['near'] < 3 else (15, 11, 12)[n['far']] * n['r']; n['T'] = (n['x'] // 256, n['z'] // 256)
pp = [Point(n['x'], n['z']) for n in N33]
zero('crowns over a road, toll, crossing or the bridge', sum(road.distance(p) < n['R'] for p, n in zip(pp, N33))); zero('trunks in a house', sum(any(P[int(j)].intersects(p.buffer(1.)) for j in STRtree(P).query(p.buffer(1.))) for p in pp))
zero('trunks on a lane', sum(D['lane_u'].distance(p) < .8 for p in pp)); zero('trunks in a pond', sum(D['pond_u'].distance(p) < .8 for p in pp)); zero('trunks at the same spot as a bridge-tool tree', sum(any(math.hypot(n['x'] - a, n['z'] - b) < 8 for a, b in side) for n in N33)); zero('flame trees', sum(pick(n['x'], n['z'])[0] == 'F' for n in N33 if n['near'] == 0))
zero('a far look that is another tree than the near one', sum((n['far'] == 2) != (n['near'] in (1, 2, 5)) for n in N33 if n['near'] < 7))
base = A.copy(), R.copy(); keep = [t for i, t in enumerate(O['TREES']) if i not in Q['gone']]; ka = np.array([(t['x'], GY + 10, t['z'], J[TM[t['m']]]['tris']) for t in keep], float); na = np.array([(n['x'], GY + 12, n['z'], n['nt'], n['ft']) for n in N33], float); tc = np.array([((n['T'][0] + .5) * 256, (n['T'][1] + .5) * 256) for n in N33])
def seen(X, rad, pos, to, fov=70, asp=16 / 9):
    f = to - pos; f = f / np.linalg.norm(f); r = np.cross(f, [0, 1, 0]); r /= np.linalg.norm(r); u = np.cross(r, f); d = X[:, :3] - pos; z = d @ f; tv = math.tan(math.radians(fov / 2)); th = tv * asp
    return (z > -rad) & (abs(d @ r) < z * th + rad * 1.6) & (abs(d @ u) < z * tv + rad * 1.6) & (np.hypot(d[:, 0], d[:, 2]) - rad < 2048)
def count(pos, to, fov=70):
    pos, to = np.array(pos, float), np.array(to, float); f = (to - pos) / np.linalg.norm(to - pos); h = A[seen(A, R, pos, to, fov), 3].sum(); k = sum(v for (i, j), v in kt.items() if math.hypot((i + .5) * 256 - pos[0], (j + .5) * 256 - pos[2]) < 300 and ((np.array([(i + .5) * 256, 20, (j + .5) * 256]) - pos) @ f) > -130)
    o = ka[seen(ka, 20, pos, to, fov), 3].sum(); m = seen(na, 20, pos, to, fov); nr = np.hypot(tc[:, 0] - pos[0], tc[:, 1] - pos[2]) < 300; return h, k, o, na[m & nr, 3].sum(), na[m & ~nr, 4].sum(), (m & nr).sum(), (m & nr & (na[:, 3] > 1000)).sum()
C = [('first picture', (30850, 42, 49280), (30950, 28, 49800), 75), ('toll, south', (30795, 26, 50380), (30740, 20, 50800), 70), ('crossing, west', (30850, 26, 50780), (30500, 20, 50710), 70), ('crossing, north', (30760, 26, 50760), (30850, 24, 50200), 70)]
for z in list(range(47800, 50700, 100)) + list(range(49420, 49600, 20)):
    s0 = float(main.proj([(30850, z)])[0][0]); a = main.at(min(s0, S_DALA)); y = float(main.y(min(s0, S_DALA))) + 12
    for nm, ds in (('south', 400), ('north', -400)): b = main.at(s0 + ds); C.append(('deck z %d %s' % (z, nm), (a[0], y, a[1]), (b[0], float(main.y(s0 + ds)) + 6, b[1]), 70))
    if z > 49000: C += [('deck z %d %s' % (z, nm), (a[0], y, a[1]), (a[0] + dx, y - 12, a[1] + dz), 70) for nm, dx, dz in (('SE', 300, 300), ('SW', -300, 300), ('NE', 300, -300), ('NW', -300, -300))]
res = [(sum(v[:5]), n, v) for n, v in ((c[0], count(*c[1:])) for c in C)]
fmt = lambda r: 'VIEW %-18s = %6d  town %6d  kit houses %5d  outer trees %5d  near trees %5d (%d, %d full)  far looks %5d' % (r[1], r[0], *r[2][:4], r[2][5], r[2][6], r[2][4])
for r in res[:4]: print(fmt(r))
print('worst ten of', len(res)); [print(fmt(r)) for r in sorted(res, reverse=True)[:10]]
pos = np.array(C[[c[0] for c in C].index('deck z 49500 south')][1], float); to = np.array(C[[c[0] for c in C].index('deck z 49500 south')][2], float); m = seen(na, 20, pos, to); nr = np.hypot(tc[:, 0] - pos[0], tc[:, 1] - pos[2]) < 300; vs = seen(A, R, pos, to)
near_ = collections.Counter(n['near'] if n['near'] else pick(n['x'], n['z']) for n, q in zip(N33, m & nr) if q); print('draw groups at deck z 49500: town %d, far looks 3, old 3, near trees at most %d (a mesh in one of four greens)' % (len(set(K[i] for i in np.flatnonzero(vs) if not K[i][0].startswith('NWH'))), sum(min(4, v) for v in near_.values())))
zero('views over 60,000 triangles', sum(r[0] > 60000 for r in res)); print(len(N33), 'zone trees, kept outer', len(keep), 'far looks all together', int(na[:, 4].sum())); print('ALL PASS' if not bad else '%d FAIL' % bad)

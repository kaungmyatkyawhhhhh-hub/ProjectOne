"""Judge of footway_1to1.py (28 Dec 2026): reads what the game reads (YangonStreetLifeFootway*.lua) and asks every rule again on the raw
road and pavement triangles, point by point. PASS / FAIL with numbers, build/dress28/footway/test.json, and a picture from above.
    sh tools/swarm/slot.sh python tools/yangon/city/footway_1to1_test.py [--pics] [--drop]      --drop: the failing groups go out of the files"""
import collections, glob, json, math, os, re, sys
from multiprocessing import Pool
import numpy as np
import shapely
from shapely import STRtree
from scipy.spatial import cKDTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import parked_1to1 as P
import parked_1to1_test as Q

OUT = os.path.join(P.ROOT, 'build', 'dress28', 'footway'); SIZE = json.load(open(os.path.join(OUT, 'size.json')))
NAME = dict(T='tea', S='snack', C='cart', P='plants', B='baskets', W='bottles', D='board', E='power')
COL = dict(T='#d62728', S='#ff7f0e', C='#1f77b4', P='#2ca02c', B='#bcbd22', W='#17becf', D='#9467bd', E='#555555')


def read():
    out = []
    for f in sorted(glob.glob(os.path.join(P.SH, 'YangonStreetLifeFootway*.lua'))):
        for a in re.findall(r'(?m)^G (-?\d+) (-?\d+) (-?\d+) (-?\d+) (\w)$', open(f, encoding='utf-8').read()):
            out.append((int(a[0]) / 10 + 27900, int(a[1]) / 10 - 6500, int(a[2]) / 10, math.radians(int(a[3]) / 10), a[4]))
    return out


def outline(g, depth=None):
    """the same sum as the game's: position + right * x - look * z of the mesh's corners"""
    x, z, _, w, k = g; s = SIZE['FTW_' + NAME[k]]; f, r = (-math.sin(w), -math.cos(w)), (math.cos(w), -math.sin(w)); D = depth or (3.65 if k == 'C' else -s['lo'][2])
    return [(x + r[0] * a + f[0] * b, z + r[1] * a + f[1] * b) for a, b in ((s['lo'][0], 0), (s['hi'][0], 0), (s['hi'][0], D), (s['lo'][0], D))]


def one(job):
    (gx, gz), L = job; G = Q.Ground(gx, gz); bad, val = collections.defaultdict(list), []
    for n, g in L:
        x, z, y, w, k = g; c = np.array(outline(g)); f = np.array((-math.sin(w), -math.cos(w))); D = np.hypot(*(c[2] - c[1]))
        u, v = np.meshgrid(np.linspace(.01, .99, 7), np.linspace(.01, .99, 6)); u, v = u.ravel(), v.ravel()
        p = c[0] + (c[1] - c[0]) * u[:, None] + (c[2] - c[1]) * v[:, None]
        pv, rd = G.at('pave', p, y, 1.5), G.at('road', p, y - .5, 1.5)
        if (np.isfinite(rd) & ~np.isfinite(pv)).any(): bad['not on the road'].append(n)
        off = ~np.isfinite(pv)
        if (off & (v * D > 3.6)).any() or not np.isfinite(pv[v > .9]).all(): bad['front half on the pavement'].append(n)
        h = np.nanmax(np.abs(pv - y)) if np.isfinite(pv).any() else 9
        if h > .32: bad['height within 0.3 of the pavement'].append(n)
        t = np.arange(.1, 30, .2); m = (c[2] + c[3]) / 2 + f * t[:, None]; on = np.isfinite(G.at('pave', m, y, 1.5)) & ~np.isfinite(G.at('road', m, y - .5, .3)); free = t[(~on).argmax()] if not on.all() else 30.
        val.append((n, off.mean(), h, free, free + D))
    return dict(bad), val


def picture(L, cars, cx=35807, cz=44700, half=300):
    import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
    from matplotlib.collections import PolyCollection
    fig, ax = plt.subplots(figsize=(16, 16)); box = shapely.box(cx - half, cz - half, cx + half, cz + half); ax.set_facecolor('#dfe3d6')
    for gx in range(int((cx - half) // 1536), int((cx + half) // 1536) + 1):
        for gz in range(int((cz - half) // 1536), int((cz + half) // 1536) + 1):
            G = Q.Ground(gx, gz)
            for k, col in (('road', '#8d9094'), ('pave', '#e9d9b8'), ('median', '#b9c49a')): ax.add_collection(PolyCollection(G.T[k][0][:, :, [0, 2]], facecolor=col, edgecolor=col, lw=.2))
    H = P.solids()[1]; H = H[STRtree(H).query(box)]
    for h in H:
        for q in getattr(h, 'geoms', [h]): ax.fill(*q.exterior.xy, fc='#b9a99a', ec='#6d6258', lw=.6)
    for q in cars[STRtree(cars).query(box)]: ax.fill(*q.exterior.xy, fc='white', ec='#333', lw=.5)
    n = collections.Counter()
    for g in L:
        if abs(g[0] - cx) < half and abs(g[1] - cz) < half:
            c = outline(g); ax.fill(*zip(*c), fc=COL[g[4]], ec='k', lw=.4); ax.plot(*zip(c[2], c[3]), c='yellow', lw=1.2); n[g[4]] += 1
    for k in COL: ax.fill([0], [0], fc=COL[k], label='%s %s: %d' % (k, NAME[k], n[k]))
    ax.legend(loc='upper right', fontsize=11); ax.set_xlim(cx - half, cx + half); ax.set_ylim(cz + half, cz - half); ax.set_aspect('equal'); ax.set_title('200 x 200 m round (%d, %d): %d groups (yellow = front), parked cars white, houses brown' % (cx, cz, sum(n.values())))
    fig.tight_layout(); fig.savefig(os.path.join(OUT, 'top_footway.png'), dpi=95)


def main():
    L = read(); A = np.array([g[:4] for g in L]); K = np.array([g[4] for g in L]); B = shapely.polygons([outline(g) for g in L]); import footway_1to1 as F; cars = F.cars(); picture(L, cars)
    if '--pics' in sys.argv: return
    bad = collections.defaultdict(list); hit = lambda T, d=0, b=B: sorted(set((T.query(b, predicate='dwithin', distance=d) if d else T.query(b, predicate='intersects'))[0].tolist()))
    by = collections.defaultdict(list)
    for n, g in enumerate(L): by[int(g[0] // 1536), int(g[1] // 1536)].append((n, g))
    val = []
    with Pool(4) as p:
        for b, v in p.imap_unordered(one, by.items()):
            val += v
            for k, q in b.items(): bad[k] += q
    val = np.array(sorted(val)); solid, house, shop = P.solids(); data = json.load(open(os.path.join(P.C1, 'roads05_LP1to12', 'roads.json'), encoding='utf-8'))
    bad['not inside a house'] = hit(STRtree(shapely.buffer(house, -.05))); dist = np.full(len(L), 99.); i, d = STRtree(house).query_nearest(shapely.points(A[:, :2]), return_distance=True, all_matches=False); dist[i[0]] = d
    bad['house front at most 12 studs behind'] = np.flatnonzero(dist > 12.6).tolist(); bad['not in a tree or street kit'] = hit(STRtree(solid)); bad['0.7 studs from every parked car'] = hit(STRtree(cars), .7)
    rs = open(os.path.join(P.SH, 'YangonRoadsideData.lua'), encoding='utf-8').read(); pts = lambda k: STRtree(shapely.points([tuple(map(float, q.split(',')[:2])) for q in re.search(k + r' = "([^"]*)"', rs)[1].split()]))
    bad['16 studs from every gate'] = hit(pts('Gates'), 15.9); bad['26 studs from every bus stop'] = hit(pts('Stops'), 25.7); bad['pagodas (62), venues, spawn and job places free'] = hit(STRtree(np.array(P.keepouts(data))))
    T = cKDTree(A[:, :2]); d, j = T.query(A[:, :2], 2); bad['20 studs to the next group'] = np.flatnonzero(d[:, 1] < 20).tolist(); bad['the next group is another kind'] = np.flatnonzero((K == K[j[:, 1]]) & (d[:, 1] < 60)).tolist()
    a, b = STRtree(B).query(B, predicate='intersects'); bad['no two overlap'] = sorted({int(x) for x, y in zip(a, b) if x < y})
    free, room = val[:, 3], val[:, 4]; wide = room >= 7.6; bad['3 studs free where the pavement is 7.6 or wider'] = val[wide & (free < 2.7), 0].astype(int).tolist()
    x0, z0, x1, z1 = P.DOWNTOWN; inn = ((A[:, 0] > x0 - 40) & (A[:, 0] < x1 + 40) & (A[:, 1] > z0 - 40) & (A[:, 1] < z1 + 40)) | (np.hypot(A[:, 0] - 34700, A[:, 1] - 27700) < 3040); bad['inside the two areas'] = np.flatnonzero(~inn).tolist()
    size = [os.path.getsize(f) for f in glob.glob(os.path.join(P.SH, 'YangonStreetLifeFootway*.lua'))]
    print(len(L), 'groups', dict(collections.Counter(K.tolist())), 'files', size); names = ['not on the road', 'front half on the pavement', 'height within 0.3 of the pavement'] + [k for k in bad]
    for k in dict.fromkeys(names): print('%s %-52s %d wrong' % ('PASS' if not bad.get(k) else 'FAIL', k, len(bad.get(k, []))))
    print('height off: middle %.2f, worst %.2f | next group: middle %.0f studs, nearest %.1f | on pavement: %.0f%% of the outline' % (np.median(val[:, 2]), val[:, 2].max(), np.median(d[:, 1]), d[:, 1].min(), 100 * (1 - val[:, 1].mean())))
    print('free for walkers on the pavement: 3 studs or more at %d (%.0f%%), middle %.1f, less than 1 at %d | back within 0.6 of a house front: %d' % ((free >= 2.9).sum(), 100 * (free >= 2.9).mean(), np.median(free), (free < 1).sum(), (dist < .6).sum()))
    json.dump({k: [[round(q, 1) for q in L[n][:2]] for n in v] for k, v in bad.items() if v}, open(os.path.join(OUT, 'test.json'), 'w'))
    n90 = max(len(T.query_ball_point(q, 220)) for q in A[:, :2]); print('most groups within 220 studs of one place:', n90)
    if '--drop' in sys.argv:
        out = {n for v in bad.values() for n in v}; F.write([(*g[:3], math.degrees(g[3]), g[4]) for n, g in enumerate(L) if n not in out]); print(len(out), 'taken out')


if __name__ == '__main__':
    main()

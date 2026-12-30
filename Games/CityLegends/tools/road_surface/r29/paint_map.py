"""The lines of the whole map by the table of 29 Dec (HANDOVER.md), laid on the roads as they stand (nothing else changes).
    python paint_map.py plan <new.pkl> <plan.pkl> <old.pkl>        pieces of paint_old.py + what traffic says -> pieces with a height, per cell
    python paint_map.py lay <plan.pkl> <road dir> <work> [cells]    -> <work>/paint_src/<cell>.npz (L, LY, LZ), ready for run.py's drape"""
import collections, json, math, os, pickle, sys, time
from multiprocessing import Pool
import numpy as np
import shapely, shapely.affinity, shapely.ops
from shapely.geometry import LineString, Point, Polygon
from scipy.spatial import cKDTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))        # road_drape brings another kit.py along
from kit import OLD, ROOT, flat, polys
import road_drape as rd
KIND = dict(LW='L', LY='LY')
LINES = ('centre', 'deck centre', 'median', 'edge', 'lane', 'deck lane', 'ring lane', 'add')


def long_axis(p):
    e = np.array(shapely.minimum_rotated_rectangle(p).exterior.coords)
    d = np.diff(e, axis=0)
    i = np.argmax(np.hypot(*d.T))
    return d[i] / max(np.hypot(*d[i]), 1e-9)


def plan(src, out, old):
    from lane_lines import Traffic
    from roundabout import chevrons
    d = pickle.load(open(src, 'rb'))
    data = json.load(open(os.path.join(ROOT, 'build', 'city_1to1', 'roads05_LP1to12', 'roads.json'), encoding='utf-8'))
    T = Traffic()
    S = {r['name']: np.array([q[:3] for q in r['s']]) for r in data['roads'] + data['decks']}
    tree = {}
    ringy = [(g['name'], g['c']) for g in data['roundabouts']]
    S.update({n: np.array([c]) for n, c in ringy})

    def y_of(name, c):
        if name not in tree:
            tree[name] = cKDTree(S[name][:, [0, 2]])
        return S[name][tree[name].query(c)[1], 1]
    busy = {T.names[i][0] for i in range(len(T.names))}
    st, W = collections.Counter(), collections.defaultdict(list)

    def put(k, w, g, name, y=None):
        """one piece, long ones cut every 32 studs (road_drape loses parts of long pieces on a slope)"""
        b = g.bounds
        ps = [g]
        if max(b[2] - b[0], b[3] - b[1]) > 30:
            ps = [q for i in range(int(b[0] // 32), int(b[2] // 32) + 1) for j in range(int(b[1] // 32), int(b[3] // 32) + 1)
                  for q in polys(g.intersection(shapely.box(i * 32, j * 32, i * 32 + 32, j * 32 + 32)))]
        for q in ps:
            c = np.array(q.representative_point().coords[0])
            W['%dx%d' % (c[0] // 1536, c[1] // 1536)].append((k, w, shapely.to_wkb(q), float(y_of(name, c) if y is None else y)))
        st[w] += 1
    # two solid lines under 6 apart (a lane that tapers out right before the stop line): only the longer one stays
    L = [i for i in d['items'] if i['w'] == 'lane' and Polygon(i['p']).length > 40]
    G = [shapely.make_valid(Polygon(i['p'])) for i in L]
    a, b = shapely.STRtree(G).query(G, predicate='dwithin', distance=6.8)
    drop = {id(L[i] if G[i].area < G[j].area else L[j]) for i, j in zip(a, b) if i < j and L[i].get('r') == L[j].get('r')
            and abs(long_axis(G[i]) @ long_axis(G[j])) > .97 and G[i].distance(G[j]) > .3}
    d['items'] = [i for i in d['items'] if id(i) not in drop]
    st['solid line in a tapering lane, out'] = len(drop)
    seen = collections.defaultdict(list)
    # arrows as they were before (the new solid lines cut some of them), made smaller where they would touch a line
    solid = [shapely.make_valid(Polygon(i['p'])) for i in d['items'] if i['k'] == 'LW' and i['w'] not in ('arrow', 'stop')]
    white = shapely.STRtree(solid)
    d['items'] = [i for i in d['items'] if i['w'] != 'arrow'] + [i for i in pickle.load(open(old, 'rb'))['items'] if i['w'] == 'arrow']
    # on a flyover the lines come from the traffic lanes alone (the old ones knew 2 + 2 lanes, many carry 4 + 4)
    DV = T.dividers()
    dk = cKDTree(np.concatenate([S[q['name']] for q in data['decks']])[:, [0, 2]])
    dy = np.concatenate([S[q['name']] for q in data['decks']])[:, 1]
    decks = shapely.union_all([LineString(S[q['name']][:, [0, 2]]).buffer(q['half'], cap_style='flat') for q in data['decks']])
    shapely.prepare(decks)
    for e in DV:
        c = e['p'][:, [0, 2]]
        e['deck'] = shapely.contains_xy(decks, c[:, 0], c[:, 1]) & (np.abs(dy[dk.query(c)[1]] - e['p'][:, 1]) < 2.5)
    on = cKDTree(np.concatenate([e['p'][e['deck'] & (e['w'] > 7.4)] for e in DV])[:, [0, 2]])
    lines = []                                                    # points on every white line, to see where one is missing
    for it in d['items']:
        k, w, n = it['k'], it['w'], it.get('r')
        if k == 'LZ' or w in ('hatch', 'hatch edge', 'giveway'):
            continue
        g = shapely.make_valid(Polygon(it['p']))
        if w == 'edge' and g.length < 60:                        # a stump of kerb line between two mouths
            st['short kerb line, out'] += 1
            continue
        if w == 'centre' and n in busy:                          # one-way there (the branches of an overpass): no centre line
            c = np.array(g.representative_point().coords[0])
            i = np.array(T.tree.query_ball_point(c, 24.0), int)
            i = i[np.abs(T.P[i, 1] - y_of(n, c)) < 3]
            if len(i):
                h = T.H[i] @ long_axis(shapely.intersection(g, Point(c).buffer(30)))
                if not ((h > .8).any() and (h < -.8).any()):
                    st['centre on a one-way road, out'] += 1
                    continue
        if w == 'arrow':                                         # onto the lane traffic really drives, where lanes have their full width
            c = np.array(g.centroid.coords[0])
            ax = long_axis(g)
            i = np.array(T.tree.query_ball_point(c, 8.0), int)
            if len(i):
                i = i[np.abs(T.H[i] @ ax) > .95]
            if len(i):
                u = np.array([-ax[1], ax[0]])
                lat = (T.P[i][:, [0, 2]] - c) @ u
                j = np.argmin(np.abs(lat))
                wide = np.nanmin([T.lat[i[j]] if T.lat[i[j]] > 0 else np.nan, T.lat[T.left[i[j]]] if T.left[i[j]] >= 0 else np.nan, 99])
                st['arrow off its lane, over 1.5'] += int(abs(lat[j]) > 1.5)
                if wide > 9 and .4 < abs(lat[j]) < 4:
                    h = shapely.transform(g, lambda q: q + u * lat[j])
                    if not len(white.query(h.buffer(.25), predicate='intersects')):
                        g = h
                        st['arrow moved'] += 1
            for f in (1, .85, .72, .6):
                h = shapely.affinity.scale(g, f, f)
                if not len(white.query(h.buffer(.25), predicate='intersects')):
                    break
            st['arrow smaller'] += f < 1
            g = h
            c = np.array(g.centroid.coords[0])
            if any(np.hypot(*(c - q)) < 4.5 for q in seen[int(c[0] // 32), int(c[1] // 32)]):      # two arrows in one lane
                st['arrow beside another, out'] += 1
                continue
            for u_ in (-9, 9):
                for v_ in (-9, 9):
                    seen[int((c[0] + u_) // 32), int((c[1] + v_) // 32)].append(c)
            if len(white.query(g, predicate='intersects')):
                st['arrow on a line, out'] += 1
                continue
        if w == 'deck lane' and on.query(np.array(g.centroid.coords[0]))[0] < 14:
            st['deck line out, traffic lanes know better'] += 1
            continue
        put(KIND[k], w, g, n)
        if w in ('lane', 'deck lane', 'ring lane', 'centre', 'deck centre'):
            for q in polys(g):
                e = np.array(q.exterior.coords)
                a = long_axis(q)
                s = e @ a
                lines.append(q.centroid.coords[0]) if np.ptp(s) < 4 else lines.extend(e[[s.argmin(), s.argmax()]])
                if np.ptp(s) > 12:
                    lines.extend(shapely.get_coordinates(shapely.line_interpolate_point(q.exterior, np.arange(0, q.exterior.length, 6.0))))
    # wedges between a median's nose and a ring
    for g, c, n in d['zones']['split']:
        for q in polys(g):
            if q.area > 12:
                m = np.array(q.centroid.coords[0]) - [c[0], c[1]]
                put('LY', 'wedge', shapely.union_all([q.difference(q.buffer(-.45)), chevrons(q, m / np.hypot(*m), np.array(c))]), n)
    # two lanes side by side at their full width and no line anywhere near the middle: a dashed one
    t = cKDTree(np.array(lines))
    no = d['zones']['no'].union(d['zones']['zebra'])
    shapely.prepare(no)
    for e in DV:
        p = e['p']
        miss = (e['w'] > 9) & (t.query(p[:, [0, 2]])[0] > 8.0)
        c = p[:, [0, 2]]
        miss &= ~shapely.contains_xy(no, c[:, 0], c[:, 1]) | e['deck']
        miss = np.where(e['deck'], e['w'] > 7.4, miss)
        i = 0
        while i < len(p):                                        # runs of at least 60 studs
            j = i
            while j < len(p) and miss[j]:
                j += 1
            if j - i >= 15:
                st['line added, studs'] += (j - i) * 4
                name = T.names[e['lane']][0]
                ph = e['c'][i:j] % 20
                for a in np.flatnonzero(ph < 4):
                    q = c[i + a:min(i + a + 3, j)]
                    if len(q) == 3:
                        ln = shapely.ops.substring(LineString(q), 0, 9)
                        put('L', 'add', ln.buffer(.225, cap_style='flat'), name, p[i + a + 1, 1])
            i = max(j, i + 1)
    # leftovers: groups of lane dashes (each within 30 of the next) with under 60 studs of line to them, and no other white line near
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    P = [(c, n, i[1], g.centroid.coords[0], g.area / .45) for c, v in W.items() for n, i in enumerate(v) if i[0] == 'L' and i[1] not in ('arrow', 'stop') for g in [shapely.from_wkb(i[2])]]
    q = np.array([p[3] for p in P])
    e = cKDTree(q).query_pairs(30.0, output_type='ndarray')
    lab = connected_components(coo_matrix((np.ones(len(e)), e.T), (len(q), len(q))), directed=False)[1]
    size = np.bincount(lab, [p[4] for p in P])
    dash = np.bincount(lab, [p[2] not in ('lane', 'add') for p in P]) == 0
    lone = {(p[0], p[1]) for p, l in zip(P, lab) if dash[l] and size[l] < 60}
    st['pieces of leftover lines, out'] = len(lone)
    W = {c: [i for n, i in enumerate(v) if (c, n) not in lone] for c, v in W.items()}
    print(dict(st))
    pickle.dump(dict(W), open(out, 'wb'))


def init(w, o, p):
    global WORK, ROAD, PLAN
    WORK, ROAD, PLAN = o, w, pickle.load(open(p, 'rb'))
    rd.W = w


def near(cell, d, names):
    cx, cz = map(int, cell.split('x'))
    r = []
    for i in (-1, 0, 1):
        for k in (-1, 0, 1):
            f = os.path.join(ROAD, d, f'{cx + i}x{cz + k}.npz')
            z = np.load(f) if os.path.exists(f) else None
            for q in names:
                if z is not None and q in z.files:
                    t = z[q]
                    if i or k:
                        lo, hi = t[:, :, [0, 2]].min(1), t[:, :, [0, 2]].max(1)
                        t = t[(lo[:, 0] < (cx + 1) * 1536 + 40) & (hi[:, 0] > cx * 1536 - 40) & (lo[:, 1] < (cz + 1) * 1536 + 40) & (hi[:, 1] > cz * 1536 - 40)]
                    n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
                    r.append(t[np.abs(n[:, 1]) > .5 * np.linalg.norm(n, axis=1)])
    return np.concatenate(r) if r else np.zeros((0, 3, 3))


def lay(cell):
    R = rd.new_road(*map(int, cell.split('x')))
    st = collections.Counter()
    out, LOST = collections.defaultdict(list), []
    f = os.path.join(OLD, 'paint_src', cell + '.npz')
    z = np.load(f) if os.path.exists(f) else {}
    items = PLAN.get(cell, [])
    if len(R) and items:
        E = np.concatenate([near(cell, 'kp', ('K', 'P')), near(cell, 'mg', ('MG', 'MC'))])
        gr, ge = shapely.polygons(R[:, :, [0, 2]]), shapely.polygons(E[:, :, [0, 2]])
        tr, te = shapely.STRtree(gr), shapely.STRtree(ge)
        G = shapely.from_wkb([i[2] for i in items])
        Y = np.array([i[3] for i in items])

        def under(t, A, g, B, tol, grow):
            """for every piece: the outline of the triangles of its own level that touch it"""
            i, j = t.query(shapely.buffer(G, grow + .05), predicate='intersects')
            c = shapely.get_coordinates(shapely.centroid(G[i]))
            m = np.abs(rd.lift(A[j], c) - Y[i]) < tol if len(i) else np.zeros(0, bool)
            m |= (np.abs(A[j].mean(1)[:, 1] - Y[i]) < tol) if len(i) else m
            r = collections.defaultdict(list)
            for a, b in zip(i[m], j[m]):
                r[a].append(b)
            return {a: shapely.union_all(shapely.buffer(g[b], grow, join_style='mitre')) for a, b in r.items()}
        on, off = under(tr, R, gr, None, 2.2, .04), under(te, E, ge, None, 2.6, .3) if len(E) else {}
        # a lane line under 5.5 from a kerb leaves no lane beside it: a lane that tapers out, no line there
        a, b = te.query(shapely.centroid(G), predicate='dwithin', distance=5.5) if len(E) else (np.zeros(0, int),) * 2
        slim = set(a[np.abs(E[b][:, :, 1].mean(1) - Y[a]) < 2.0].tolist())
        for n, (k, w, _, y) in enumerate(items):
            g = G[n]
            if n in slim and w in ('lane', 'add'):
                st['beside a kerb, out'] += 1
                continue
            if n not in on:
                st['no road, ' + w] += 1
                continue
            q = g.intersection(on[n])
            if n in off:
                q = q.difference(off[n])
            ps = [p for p in polys(q.buffer(-.06).buffer(.06, join_style='mitre')) if p.area > (.12 if w in LINES else .5)]
            if w in LINES:
                ps = [p for p in ps if p.area > (1.3 if w in ('lane', 'deck lane', 'ring lane', 'add') else .12)]
            left = sum(p.area for p in ps) / g.area
            if w in ('arrow', 'stop') and left < .9:             # a whole arrow or none
                st['cut, out: ' + w] += 1
                if w == 'arrow' or left < .5:
                    continue
            if left < .98:
                st['shortened ' + w if ps else 'gone ' + w] += 1
                LOST.append((w, len(ps), *g.representative_point().coords[0]))
            for p in ps:
                p = p.simplify(.01)
                for t in shapely.get_parts(shapely.constrained_delaunay_triangles(p)):
                    c = np.array(t.exterior.coords)[:3]
                    a = (c[1, 0] - c[0, 0]) * (c[2, 1] - c[0, 1]) - (c[2, 0] - c[0, 0]) * (c[1, 1] - c[0, 1])
                    if abs(a) > 1e-3:
                        c = c if a < 0 else c[::-1]
                        out[k].append(np.column_stack([c[:, 0], np.full(3, y + .08), c[:, 1]]))
    r = {k: np.array(v) for k, v in out.items()}
    # their height: the road's own, nearest level (drape() looks only 1.6 up and down)
    if r:
        Rr = Wide(R)
        for k in r:
            v = r[k].reshape(-1, 3)
            h = Rr.at(v)
            v[:, 1] = np.where(np.isnan(h), v[:, 1], h + .08)
            r[k] = v.reshape(-1, 3, 3)
    if 'LZ' in z:
        r['LZ'] = z['LZ']
    np.savez(os.path.join(WORK, 'paint_src', cell + '.npz'), **r)
    return cell, st, LOST


class Wide(rd.Road):
    def at(self, q):
        out = np.full(len(q), np.nan)
        for d in ((0, 0), (.04, .04), (-.04, .04), (.04, -.04), (-.04, -.04)):
            m = np.flatnonzero(np.isnan(out))
            if not len(m):
                break
            i, j = self.tree.query(shapely.points(q[m][:, [0, 2]] + d), predicate='intersects')
            y = rd.lift(self.T[j], q[m][i][:, [0, 2]])
            e = np.abs(y - q[m][i][:, 1])
            for a, b, c in sorted(zip(i, y, e), key=lambda t: -t[2]):
                if c < 2.8:
                    out[m[a]] = b
        return out


if __name__ == '__main__':
    t0 = time.time()
    if sys.argv[1] == 'plan':
        plan(*sys.argv[2:5])
    else:
        p, road, work = sys.argv[2:5]
        os.makedirs(os.path.join(work, 'paint_src'), exist_ok=True)
        have = {f[:-4] for f in os.listdir(os.path.join(OLD, 'paint_src'))} | set(pickle.load(open(p, 'rb')))
        cells = sorted(set(sys.argv[5].split(',')) if len(sys.argv) > 5 else have)
        st = collections.Counter()
        with Pool(4, init, (road, work, p)) as P:
            lost = []
            for c, s, l in P.imap_unordered(lay, cells):
                st.update(s)
                lost += l
        json.dump(lost, open(os.path.join(work, 'lost.json'), 'w'))
        print(len(cells), 'cells', json.dumps(dict(sorted(st.items())), indent=0).replace('\n', ' '))
    print(round(time.time() - t0), 's')

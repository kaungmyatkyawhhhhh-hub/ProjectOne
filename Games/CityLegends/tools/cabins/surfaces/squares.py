"""Drawn pieces (a vent, a belt guide, a switch) are flat squares with a picture bigger than the thing on it. This finds every such square, the wall round it,
and gives the empty rim of the picture the wall's own colour (or its wood, carried on). Used by the cars' designs; python squares.py <id> lists them."""
import sys, os; H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H+'/../../..')+'/'; sys.path[:0] = [H, R+'tools/cars', R+'tools/cabins', R+'tools']
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
CUT = set()
def x2(a, b): return a[..., 0]*b[..., 1]-a[..., 1]*b[..., 0]
def normals(p): f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); return f/np.maximum(np.linalg.norm(f, axis=1, keepdims=True), 1e-12)
def area(uv, size): a = (uv-uv[:, :1])*size; return abs(a[:, 1, 0]*a[:, 2, 1]-a[:, 1, 1]*a[:, 2, 0])/2
def edges(p, uv):
    """pairs of triangles that share an edge in the room and in the picture"""
    q = np.round(np.concatenate([p/.004, uv*2000], 2)).astype(int); D = {}; out = []
    for i, t in enumerate(q):
        for a, b in ((0, 1), (1, 2), (2, 0)): D.setdefault(tuple(sorted((tuple(t[a]), tuple(t[b])))), []).append(i)
    for v in D.values(): out += [(v[0], j) for j in v[1:]]
    return np.array(out)
def spread(p, uv, k, size=1024, limit=30):
    """a square is one thing: when one of its two triangles has a drawing, the other one belongs to it (also where it happens to be empty)"""
    e = edges(p, uv); f = normals(p); a = area(uv, size); e = e[(abs((f[e[:, 0]]*f[e[:, 1]]).sum(1)) > .985) & (a[e] > limit).all(1)]; k = k.copy(); n = 0
    for _ in range(3):
        for i, j in np.concatenate([e, e[:, ::-1]]):
            if k[i] == 'x' and k[j] != 'x': k[j] = 'x'; n += 1
    return k, n
def patches(p, uv, drawn, wood):
    """connected flat groups of drawn triangles that are not wood"""
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    ok = drawn & ~wood; e = edges(p, uv); e = e[ok[e].all(1)]; n = len(p); c = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), False)[1]; return [np.where(ok & (c == i))[0] for i in np.unique(c[ok])]
def rim(p, idx):
    """the outer edges: (middle, outward in the plane, the normal)"""
    f = normals(p[idx]); V = np.round(p[idx]/.004).astype(int); E = {}
    for t in range(len(idx)):
        for a, b in ((0, 1), (1, 2), (2, 0)): E.setdefault(tuple(sorted((tuple(V[t, a]), tuple(V[t, b])))), []).append((t, a, b))
    for v in E.values():
        if len(v) > 1: continue
        t, a, b = v[0]; A, B = p[idx[t], a], p[idx[t], b]; o = np.cross(B-A, f[t]); o /= max(np.linalg.norm(o), 1e-9); c = p[idx[t]].mean(0); o = o if o@((A+B)/2-c) > 0 else -o
        for s in (.15, .5, .85): yield A+(B-A)*s, o, f[t]
def wall(p, idx, tree, skip):
    """the triangles seen just outside the rim, straight on"""
    out = []
    for m, o, f in rim(p, idx):
        for s in (1, -1):
            t, h = tree.hit((m+o*.035+f*s*.12)[None], (-f*s)[None], .24)
            if h[0] >= 0 and np.isfinite(t[0]) and h[0] not in skip: out.append(int(h[0])); break
    return out
def table(p, uv, drawn, wood, group, size=1024):
    import geo
    T = geo.Tree(p); L = []
    for idx in patches(p, uv, drawn, wood):
        w = wall(p, idx, T, set(idx.tolist())); g, n = np.unique([('Wood' if wood[i] else group[i]) for i in w], return_counts=True) if w else ([], []); u = uv[idx] % 1; L.append(dict(idx=idx, wall=dict(zip(map(str, g), map(int, n))), tris=w, box=[int(u[..., 0].min()*size), int((1-u[..., 1].max())*size), int(u[..., 0].max()*size)+1, int((1-u[..., 1].min())*size)+1], at=p[idx].mean((0, 1)), size=np.ptp(p[idx].reshape(-1, 3), axis=0)))
    return L
def clean(c, r, m, n, p, uv, L, wood, paint, empty, keep=()):
    """paint = {wall: (colour, shine)}; empty = True where the picture has nothing. Every square gets its empty rim filled from the edge inwards with what lies round it"""
    h, w = c.shape[:2]; log = []
    for q in L:
        if int(q['idx'][0]) in CUT or not q['wall'] or min(q['box'][1:4:2]) > 918: continue
        g = max(q['wall'], key=q['wall'].get)
        if g not in paint and g != 'Wood' or any(abs(np.array(q['box'])-np.array(b)).max() < 12 for b in keep): continue
        U0 = uv[q['idx']]-np.floor(uv[q['idx']].mean((0, 1))); M = Image.new('L', (3*w, 3*h)); d = ImageDraw.Draw(M)
        for t in U0: d.polygon([(w+a*w, h+(1-b)*h) for a, b in t], fill=255, outline=255)
        big = ndimage.binary_dilation(np.asarray(M) > 0, iterations=1); E = np.tile(empty, (3, 3)) & big; lab, _ = ndimage.label(E); edge = big & ~ndimage.binary_erosion(big, iterations=2); ids = np.unique(lab[edge & E]); F = np.isin(lab, ids[ids > 0]); lab, _ = ndimage.label(big & ~np.tile(empty, (3, 3))); cnt = np.bincount(lab.ravel()); F |= np.isin(lab, [i for i in np.unique(lab[edge]) if i and cnt[i] < .06*big.sum()])          # (crumbs of the next drawing)
        if not F.any(): continue
        Y, X = np.where(F); ys, xs = Y % h, X % w; n[ys, xs] = (128, 128, 255); m[ys, xs] = 0
        if g != 'Wood': c[ys, xs] = paint[g][0]; r[ys, xs] = paint[g][1]
        else:
            px = np.stack([(X-w+.5)/w, 1-(Y-h+.5)/h], 1); P = np.zeros((len(px), 3)); best = np.full(len(px), 9.)
            for t, u in zip(q['idx'], U0): k0 = bary(u, px); o = np.maximum(-k0, 0).sum(1); k = o < best; P[k] = k0[k]@p[t]; best[k] = o[k]
            W = np.array(sorted({i for i in q['tris'] if wood[i]})); near = W[np.argmin(((P[:, None]-p[W].mean(1)[None])**2).sum(2), 1)]; x0, x1, y0, y1 = WOOD
            for t in np.unique(near):
                k = near == t; B = np.stack([p[t, 1]-p[t, 0], p[t, 2]-p[t, 0]], 1); G = np.linalg.lstsq(B, (P[k]-p[t, 0]).T, rcond=None)[0].T; V = uv[t, 0]+G@np.stack([uv[t, 1]-uv[t, 0], uv[t, 2]-uv[t, 0]]); i = (x0+(V[:, 0]*w-x0) % (x1-x0)).astype(int); j = (y0+((1-V[:, 1])*h-y0) % (y1-y0)).astype(int); c[ys[k], xs[k]] = c[j, i]
            r[ys, xs] = .6
        log.append((g, q['box'], len(ys)))
    return log
def cut(p, n, uv, name, k, empty, wood):
    """a flat square with a rounded picture becomes the picture's own outline (at most 14 corners), so no square rim is left"""
    from scipy.spatial import ConvexHull
    h, w = empty.shape; gone = []; out = [[], [], [], [], []]; num = 0
    for idx in patches(p, uv, k == 'x', wood):
        if len(idx) != 2: continue
        U = uv[idx]-np.floor(uv[idx].mean((0, 1))); q = U*[w, h]; q[..., 1] = h-q[..., 1]; M = Image.new('L', (w, h)); d = ImageDraw.Draw(M)
        for t in q: d.polygon([tuple(map(float, c)) for c in t], fill=255)
        M = np.asarray(M) > 0; S = M & ~empty
        if M.sum() < 150 or S.sum() < .12*M.sum(): continue
        lab, _ = ndimage.label(ndimage.binary_closing(S, iterations=3)); cnt = np.bincount(lab.ravel()); cnt[0] = 0; S = np.isin(lab, np.where(cnt > .1*cnt.max())[0]) & M; y, x = np.where(S); P = np.stack([x+.5, y+.5], 1); V = P[ConvexHull(P).vertices]; c = V.mean(0); V = V+(V-c)/np.maximum(np.linalg.norm(V-c, axis=1, keepdims=True), 1)*.3
        ar = lambda V: abs(x2(V, np.roll(V, -1, 0)).sum())/2
        while len(V) > 4:
            a = [abs(x2(V[i]-V[i-1], V[(i+1) % len(V)]-V[i-1])) for i in range(len(V))]; i = int(np.argmin(a))
            if len(V) <= 14 and a[i] > .012*ar(V): break
            V = np.delete(V, i, 0)
        if ar(V) > .955*M.sum(): continue
        t0 = q[0]; B = bary(t0, V); X = B@p[idx[0]]; Y = B@n[idx[0]]; T = B@uv[idx[0]]; back = np.cross(p[idx[0], 1]-p[idx[0], 0], p[idx[0], 2]-p[idx[0], 0])
        for i in range(1, len(V)-1):
            j = [0, i, i+1]; j = j if np.cross(X[i]-X[0], X[i+1]-X[0])@back > 0 else [0, i+1, i]
            for o, v in zip(out, (X[j], Y[j], T[j], name[idx[0]], 'x')): o.append(v)
        gone += idx.tolist(); num += 1
    keep = np.ones(len(p), bool); keep[gone] = False; CUT.update(range(int(keep.sum()), int(keep.sum())+len(out[0]))); print('squares cut to their outline:', num, 'with', len(out[0]), 'triangles for', len(gone)); return tuple(np.concatenate([a[keep], np.array(o, a.dtype if a.dtype != object else object).reshape((-1,)+a.shape[1:])]) for a, o in zip((p, n, uv, name, k), out))
def tears(p0, p, n, reach=.045):
    """two open edges that run side by side less than reach (1.5 cm) apart were one edge once: a narrow strip closes the gap -> (neighbour, corners, normals, which corners)"""
    from scipy.spatial import cKDTree
    q = np.round(p/.0005).astype(int); D = {}; I, P, N, C = [], [], [], []
    for i, t in enumerate(q):
        for a, b in ((0, 1), (1, 2), (2, 0)):
            A, B = tuple(t[a]), tuple(t[b])
            if A != B: D.setdefault((A, B) if A < B else (B, A), []).append((i, a, b) if A < B else (i, b, a))
    E = [v[0] for v in D.values() if len(v) == 1]; E = [e for e in E if np.linalg.norm(p[e[0], e[1]]-p[e[0], e[2]]) > 2.2*reach]; A = np.array([p[i, a] for i, a, b in E]); B = np.array([p[i, b] for i, a, b in E]); T = cKDTree(np.concatenate([np.concatenate([A, B], 1), np.concatenate([B, A], 1)])); f = normals(p); m = len(E); done = set()
    for x, y in T.query_pairs(reach*1.3):
        if x >= m: x, y = y, x
        if x >= m: continue
        turn = y >= m; y %= m
        if x == y or (min(x, y), max(x, y)) in done: continue
        (i, a, b), (j, c, d) = E[x], E[y]
        if turn: c, d = d, c
        g1, g2 = np.linalg.norm(p[i, a]-p[j, c]), np.linalg.norm(p[i, b]-p[j, d])
        if max(g1, g2) > reach or max(g1, g2) < 1e-4 or i == j or abs(f[i]@f[j]) < .5: continue
        # the two triangles must lie on opposite sides of the gap, otherwise one is a cover over the other
        o = lambda t, u, v: p[t, 3-u-v]-(p[t, u]+p[t, v])/2
        if o(i, a, b)@o(j, c, d) > 0: continue
        done.add((min(x, y), max(x, y)))
        if g1 > 1e-4: I.append(i); P.append([p[i, a], p[i, b], p[j, c]]); N.append([n[i, a], n[i, b], n[i, a]]); C.append((a, b, a))
        if g2 > 1e-4: I.append(i); P.append([p[i, b], p[j, d], p[j, c]]); N.append([n[i, b], n[i, b], n[i, a]]); C.append((b, b, a))
    return np.array(I, int), np.array(P).reshape(-1, 3, 3), np.array(N).reshape(-1, 3, 3), np.array(C, int).reshape(-1, 3)
def thin(p, uv, k, group, pieces, walls, width, ok):
    """dark splinters narrower than width on a light wall take the wall's surface -> new group per triangle"""
    import geo
    T = geo.Tree(p); d = ok & ~np.isin(group, walls); c = pieces(d); g2 = group.copy(); n = 0
    for i in np.unique(c[d]):
        idx = np.where(c == i)[0]; A = np.linalg.norm(np.cross(p[idx, 1]-p[idx, 0], p[idx, 2]-p[idx, 0]), axis=1).sum()/2; l = np.linalg.norm(np.ptp(p[idx].reshape(-1, 3), axis=0))
        if A/max(l, 1e-9) > width: continue
        w = [group[j] for j in wall(p, idx, T, set(idx.tolist()))]; lw = [x for x in w if x in walls]
        if len(lw) > .6*max(len(w), 1): g2[idx] = max(set(lw), key=lw.count); n += len(idx)
    return g2, n
def backing(p, n, group, pairs, deep, flat=.8):
    """behind a border between two surfaces lies a copy of the triangles next to it: whatever opens there shows the same surface, not the paint behind"""
    q = np.round(p/.004).astype(int); D = {}; f = normals(p); I = set()
    for i, t in enumerate(q):
        for a, b in ((0, 1), (1, 2), (2, 0)): D.setdefault(tuple(sorted((tuple(t[a]), tuple(t[b])))), []).append(i)
    for v in D.values():
        for a in v:
            for b in v:
                if a < b and group[a] != group[b] and group[a] in pairs and group[b] in pairs and abs(f[a]@f[b]) > flat: I |= {a, b}
    I = np.array(sorted(I), int); return I, p[I]-n[I]*deep
WOOD = (482, 1022, 34, 314)
def bary(t, x): A = np.stack([t[1]-t[0], t[2]-t[0]], 1); D = np.linalg.det(A); G = (x-t[0])@np.linalg.inv(A).T if abs(D) > 1e-12 else np.full((len(x), 2), 9.); return np.stack([1-G.sum(1), G[:, 0], G[:, 1]], 1)
if __name__ == '__main__':
    import importlib, resurface as rs
    car = importlib.import_module('cars.'+sys.argv[1]); A = car.picture(); _, p, n, uv, name = rs.triangles(car); k = rs.sort(A, uv); k, x = spread(p, uv, k); print('joined', x); s, g = car.surfaces(p, n, uv, name, k, lambda m: rs.pieces(p, m)); wood = car.wood(uv)
    L = table(p, uv, np.isin(g, ['Detail', 'Wheel_Detail']), wood, g)
    for i, q in enumerate(sorted(L, key=lambda q: -np.prod(np.sort(q['size'])[1:]))[:90]): print(i, len(q['idx']), q['box'], 'at', q['at'].round(2), 'size', q['size'].round(2), q['wall'])
    im = Image.fromarray(A).resize((2048, 2048)); d = ImageDraw.Draw(im)
    for u, a in zip(uv, g):
        if 'Detail' in a or a in ('Satin', 'Wheel_Satin'): d.polygon([(x % 1*2048, (1-y) % 1*2048) for x, y in u], outline=(0, 255, 0) if 'Detail' in a else (255, 60, 60))
    im.crop((0, 0, 2048, 1900)).save(R+'build/swarm33/cabins/out/atl.jpg')

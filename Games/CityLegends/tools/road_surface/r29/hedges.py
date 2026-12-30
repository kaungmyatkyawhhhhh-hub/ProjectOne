"""Hedges on the roundabout islands: one mesh per island, our own hedge (Lane30.Hedge) bent along the planted runs.
python hedges.py <places.luau> <hedge.txt> <out.glb>   -> also <out>.json with the middle of each piece"""
import sys, re, math, json, numpy as np, trimesh
places, src, out = sys.argv[1:4]
v, f = open(src).read().split(' F ')
V = np.array([[float(x) for x in s.split()] for s in v[2:].strip().split('/')])
F = np.array([[int(x) - 1 for x in s.split()] for s in f.strip().split('/')])
LONG = 97.6
F = F[~((np.abs(V[F][:, :, 0]) > 48.7).all(1))]            # the two end faces come back per run
scene, info = trimesh.Scene(), {}
for b in re.split(r'\{ nr = ', open(places).read())[1:]:
    nr = int(b.split(',')[0])
    pts = [(float(a), float(y), float(c)) for a, y, c, k in re.findall(r'\{([-\d.]+),([-\d.]+),([-\d.]+),"(\w+)"', b) if k == 'hedge']
    runs, cur = [], []
    for p in pts:
        if cur and math.dist((p[0], p[2]), (cur[-1][0], cur[-1][2])) > 4.5:
            runs.append(cur); cur = []
        cur.append(p)
    if cur: runs.append(cur)
    vs, fs, us, n = [], [], [], 0
    for k, r in enumerate(runs):
        if len(r) < 2: continue
        P = np.array(r); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P[:, [0, 2]], axis=0), axis=1))]
        off = (k * 17.3) % 60
        L, s0 = d[-1], 0.0
        while s0 < L - .05:
            take = min(LONG, L - s0)
            sel = F[(V[F][:, :, 0].min(1) >= -48.8) & (V[F][:, :, 0].min(1) < -48.8 + take)]
            s = np.clip(V[:, 0] + 48.8, 0, take) + s0
            x, y, z = (np.interp(s, d, P[:, i]) for i in range(3))
            a = [np.interp(np.clip(s + e, 0, L), d, P[:, i]) for i in (0, 2) for e in (-.8, .8)]
            tx, tz = a[1] - a[0], a[3] - a[2]; q = np.hypot(tx, tz) + 1e-9; tx, tz = tx / q, tz / q
            W = np.c_[x - tz * V[:, 2], y + V[:, 1] + 1.3, z + tx * V[:, 2]]
            use, inv = np.unique(sel, return_inverse=True)
            vs.append(W[use]); us.append(V[use][:, 3:5]); fs.append(inv.reshape(-1, 3) + n); n += len(use)
            s0 += take
        for e, sg in ((0, -1), (len(r) - 1, 1)):                 # closed ends
            j = 1 if e == 0 else e - 1
            t = (P[e] - P[j])[[0, 2]]; t = t / np.linalg.norm(t)
            ring = [(-1.32, 1.1), (.9, 1.0), (1.25, .1), (.9, -1.0), (-1.32, -1.1)]
            c = [[P[e][0] - t[1] * w, P[e][1] + h + 1.3, P[e][2] + t[0] * w] for h, w in ring]
            vs.append(np.array(c)); us.append(np.array([[.7265 + w * .0157, .952 - h * .0158] for h, w in ring]))
            fs.append(np.array([[0, 1, 2], [0, 2, 3], [0, 3, 4]]) + n); n += 5
    if not vs: continue
    A, G, U = np.vstack(vs), np.vstack(fs), np.vstack(us)
    # outside faces out: compare with the nearest run point
    from scipy.spatial import cKDTree
    Q = np.array(pts) + [0, 1.3, 0]; T = A[G]; m = T.mean(1); nn = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    c = Q[cKDTree(Q).query(m)[1]]
    flip = ((m - c) * nn).sum(1) < 0
    G[flip] = G[flip][:, ::-1]
    mid = (A.min(0) + A.max(0)) / 2; B = A - mid; B[:, [0, 2]] *= -1       # glb -> Studio turns x and z
    U = U.copy(); U[:, 1] = 1 - U[:, 1]
    mesh = trimesh.Trimesh(B, G, process=False, visual=trimesh.visual.TextureVisuals(uv=U))
    scene.add_geometry(mesh, geom_name=f'Hedge_{nr}', node_name=f'Hedge_{nr}')
    info[nr] = dict(mid=mid.round(3).tolist(), size=(A.max(0) - A.min(0)).round(3).tolist(), runs=len(runs), tris=len(G), flip=int(flip.sum()))
    print(nr, info[nr])
scene.export(out); json.dump(info, open(out[:-4] + '.json', 'w'))

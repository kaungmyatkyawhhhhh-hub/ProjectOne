"""Hairline cracks in the paint of a new car: where two paint pieces meet without sharing corners, the black behind shows through as
a thin dark dash (far out on the map corners snap to 1.3 mm). Lays a 7 mm strip of paint 1.2 mm behind every such seam.
  python tools/newcar/seams.py <car id> ...   -> imports/sync/new5/<id>_seams.glb + build/SeamsData.luau (28 Dec 2026)
Wedge slits (up to 2 cm wide, closed at both ends; a shut line never closes) are filled flush with paint.
Parts: Seam (body), Seam_DL ... (doors). Place it in Studio with tools/newcar/SeamsPlace.luau. Shut lines (3 mm and wider) stay dark."""
import json, os, re, sys
import numpy as np, trimesh
from scipy.spatial import cKDTree
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__))+'/../..'); OFF, W, NEAR = .0012, .0035, .0016
def slits(P, n, f, ix):
    """A straight rim edge on one side, a chain of short ones on the other, both ends shared: the paint missing in between."""
    from heapq import heappush, heappop
    ends = P[ix].reshape(-1, 3); t = cKDTree(ends); lab = np.full(len(ends), -1); c = 0
    for i in range(len(ends)):
        if lab[i] < 0: near = [j for j in t.query_ball_point(ends[i], .0005) if lab[j] < 0]; lab[near] = c; c += 1
    pos = np.zeros((c, 3)); pos[lab] = ends; e = lab.reshape(-1, 2); G = {}
    for k, (a, b) in enumerate(e):
        if a != b: w = np.linalg.norm(pos[a]-pos[b]); G.setdefault(a, []).append((b, w, k)); G.setdefault(b, []).append((a, w, k))
    Q, N, seen = [], [], set()
    for k, (a, b) in enumerate(e):
        L = np.linalg.norm(pos[a]-pos[b])
        if a == b or L < .004: continue
        D = {a: 0.}; via = {}; H = [(0., a)]; lim = L*1.03+.0006
        while H:
            d, u = heappop(H)
            if u == b: break
            if d > D[u]: continue
            for v, w, kk in G[u]:
                if kk != k and d+w <= lim and d+w < D.get(v, 9): D[v] = d+w; via[v] = u; heappush(H, (d+w, v))
        if b not in via: continue
        ch = [b]
        while ch[-1] != a: ch.append(via[ch[-1]])
        if len(ch) < 3: continue
        q = pos[ch]; ax = (pos[b]-pos[a])/L; off = (q-pos[a])-((q-pos[a])@ax)[:, None]*ax; wide = np.linalg.norm(off, axis=1).max(); key = tuple(sorted(ch))
        if not .0008 < wide < .02 or key in seen: continue
        seen.add(key); m = n[f[ix[k]]]
        for i in range(1, len(ch)-1): Q.append([q[0], q[i], q[i+1], q[i+1]]); N.append(m)
        WIDE.append(wide)
    return np.array(Q).reshape(-1, 4, 3), np.array(N).reshape(-1, 3)
WIDE = []
def strips(T, tag):
    n = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); a = np.linalg.norm(n, axis=1); ok = a > 1e-10; T, n, tag = T[ok], n[ok]/a[ok][:, None], tag[ok]
    q = np.round(T.reshape(-1, 3)/.00004).astype(np.int64); _, v = np.unique(q, axis=0, return_inverse=True); F = v.reshape(-1, 3)
    E = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]); f = np.tile(np.arange(len(F)), 3); P = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]])
    k = np.sort(E, 1); u, inv, cnt = np.unique(k, axis=0, return_inverse=True, return_counts=True); inv = inv.ravel()
    lone = cnt[inv] == 1                                      # an edge of one face only: the rim of a piece
    t0 = np.full(len(u), 99); t1 = np.full(len(u), -1); np.minimum.at(t0, inv, tag[f]); np.maximum.at(t1, inv, tag[f]); split = (t0 != t1)[inv]   # shared by two parts: each part rounds its corners its own way
    ix = np.where(lone)[0]; S, own = [], []
    for i in ix:
        a, b = P[i]; m = max(2, int(np.linalg.norm(b-a)/.0015)+1); S.append(a+(b-a)*np.linspace(0, 1, m)[:, None]); own.append(np.full(m, i))
    S, own = np.concatenate(S), np.concatenate(own); tree = cKDTree(S); hit = []
    for i in ix:
        a, b = P[i]; mids = a+(b-a)*np.array([.2, .5, .8])[:, None]; got = 0; long = np.linalg.norm(b-a) > .0095   # (one long edge against two short ones that share its ends)
        for near in tree.query_ball_point(mids, NEAR): got += any(own[j] != i and (long or not (set(E[own[j]]) & set(E[i]))) for j in near)
        if got: hit.append(i)
    hit = np.unique(np.concatenate([hit, np.where(split)[0]]).astype(int)) if len(hit) else np.where(split)[0]
    a, b, N = P[hit, 0], P[hit, 1], n[f[hit]]; d = b-a; L = np.linalg.norm(d, axis=1); g = L > .0004; a, b, N, d = a[g], b[g], N[g], d[g]/L[g][:, None]
    c = np.cross(N, d)*W; i = N*OFF; e = d*.001; Q = np.stack([a-c-i-e, b-c-i+e, b+c-i+e, a+c-i-e], 1)
    q2, n2 = slits(P, n, f, ix); return np.concatenate([Q, q2]), np.concatenate([N, n2]), len(ix)
out = {}
for cid in sys.argv[1:]:
    Z = np.load(R+f'/build/new4/{cid}/car.npz'); g = {}; ref = {}; have = {k[5:-2] for k in Z.files if k.startswith('game/') and k.endswith('/p')}
    for k in Z.files:
        if not k.endswith('/p') or 'Body_Paint' not in k: continue
        if k.startswith('src/'):   # a part that has no copy under game/
            nm = k[4:-2].split(':')[0]
            if nm in have or '_Door' in nm or re.search(r'_D[LR]2?$', nm): continue
        else: nm = k[5:-2]
        door = nm.split('__')[0] if '__' in nm else ''; T = Z[k].astype(float); g.setdefault(door, []).append(T); q = T.reshape(-1, 3)
        r = ref.setdefault(door, []); r.append((nm.split('__')[-1].split('.')[0], np.ptp(q, axis=0), (q.min(0)+q.max(0))/2))
    f = lambda p: np.stack([-p[..., 0], p[..., 2], p[..., 1]], -1); sc = trimesh.Scene(); row = {}
    for door, L in sorted(g.items()):
        T = np.concatenate(L); tag = np.concatenate([np.full(len(x), i) for i, x in enumerate(L)]); Q, N, lone = strips(T, tag)
        if not len(Q): continue
        V = f(Q).reshape(-1, 3); nn = np.repeat(f(N), 4, 0); b = np.arange(len(Q))*4; F = np.concatenate([np.stack([b, b+1, b+2], 1), np.stack([b, b+2, b+3], 1)])
        w = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]); fl = (w*nn[F[:, 0]]).sum(1) < 0; F[fl] = F[fl][:, ::-1]
        for part in range(0, len(F), 18000):
            FF = F[part:part+18000]; uq, iv = np.unique(FF, return_inverse=True); vv = V[uq]; c = (vv.min(0)+vv.max(0))/2
            nm = 'Seam'+('_'+door if door else '')+(f'_{part//18000}' if part else ''); m = trimesh.Trimesh(vv-c, iv.reshape(-1, 3), vertex_normals=nn[uq], process=False); sc.add_geometry(m, node_name=nm, geom_name=nm)
            big = max(ref[door], key=lambda r: np.prod(r[1])); bs, bc = big[1][[0, 2, 1]], f(big[2])
            row[nm] = dict(door=door, size=[round(float(x), 5) for x in np.ptp(vv, axis=0)], ref=big[0], refsize=[round(float(x), 5) for x in bs], off=[round(float(x), 5) for x in c-bc])
            if door:   # the model without opening doors: measured from the body
                br = max(ref[''], key=lambda r: np.prod(r[1])); row[nm].update(bref=br[0], brefsize=[round(float(x), 5) for x in br[1][[0, 2, 1]]], boff=[round(float(x), 5) for x in c-f(br[2])])
        print(cid, door or 'body', 'rims', lone, 'seams', len(Q), 'slits filled', len(WIDE), 'widest mm', [round(x*1000, 1) for x in sorted(WIDE)[-3:]]); WIDE.clear()
    open(R+f'/imports/sync/new5/{cid}_seams.glb', 'wb').write(sc.export(file_type='glb', include_normals=True)); out[cid] = row
def lua(v):
    if isinstance(v, dict): return '{'+','.join(f'[{json.dumps(k)}]={lua(x)}' for k, x in v.items())+'}'
    return '{'+','.join(map(lua, v))+'}' if isinstance(v, list) else json.dumps(v)
open(R+'/build/SeamsData.luau', 'w').write('return '+lua(out))

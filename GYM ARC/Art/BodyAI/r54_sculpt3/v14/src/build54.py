# build54.py base            : lo.npz -> base.npz (edges put on the muscle borders, every corner shaded by its own muscle)
# build54.py stage <G...>    : base warped onto that stage's block -> raw_<l>.glb + tab_<l>.json + rest_<l>.npz
import sys, os, json, numpy as np, trimesh; from scipy.interpolate import PchipInterpolator
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); import sculpt54 as S; from sculpt54 import U, BK, WR, TL, CORE, Block
from scipy.spatial import cKDTree
LIMB = ('UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'); I3 = np.eye(3); unit = lambda g: g / np.maximum(np.linalg.norm(g, axis=-1, keepdims=True), 1e-9)
def parts(n):
    def mk(kk, ts):
        def f(q):
            c = WR[n](q); e = ts[0](*c)
            for t in ts[1:]: e = S.smin(e, t(*c), kk)
            return e
        return f
    B = BK[n]; y1 = {'LowerArm': B.y0 + .16, 'LowerLeg': B.y0 + .42, 'UpperLeg': B.y0 + .09}.get(n, -9)      # by the wrist and ankle the plain limb owns the surface: no muscle border runs into the ring
    return [lambda q: BK[n](q, CORE[n]) - 2 * np.clip((y1 - q[..., 1]) / .06, 0, 1)] + [mk(kk, ts) for kk, ts in TL[n].values()]
grad = lambda f, p, h=.006: unit(np.stack([f(p + I3[a] * h) - f(p - I3[a] * h) for a in range(3)], -1)); ss = lambda t: (lambda t: t * t * (3 - 2 * t))(np.clip(t, 0, 1))
if sys.argv[1] == 'base':
    CUT = {n: (parts(n), (BK[n].y0, BK[n].y1)) for n in S.PART}; d = 1; field = None
    exec(open(f'{H}/crisp30.py', encoding='utf-8').read().replace(' | (V[:, 0] > 1.352)', '')); surf = S.surf; L = np.load(f'{H}/lo.npz'); ONLY = os.environ.get('ONLY', '').split(',') if os.environ.get('ONLY') else list(S.PART); o = dict(np.load(f'{H}/base.npz')) if os.environ.get('ONLY') else {}
    for n in S.PART:
        if n not in ONLY: continue
        V, F, own = crisp(n, L[n + '_v'].astype(float), L[n + '_f']); B = BK[n]
        if n == 'UpperTorso': V, F, own = mirror(V, F, own)
        sg = np.where(V[F].mean(1)[:, 0] < 0, -1, 1) if n == 'UpperTorso' else np.ones(len(F)); p = V[F].copy(); p[:, :, 0] *= sg[:, None]; p[:, :, 0] = np.abs(p[:, :, 0]) if n == 'UpperTorso' else p[:, :, 0]; y = p[:, :, 1]; full = grad(lambda q: S.surf(n, q), p); N = full.copy(); P = parts(n)
        for i in np.unique(own): m = own == i; N[m] = grad(P[i], p[m])
        w = {'LowerArm': 1 - ss((y - B.y0 - .25) / .30), 'LowerLeg': 1 - ss((y - B.y0 - .55) / .40), 'UpperLeg': 1 - ss((y - B.y0 - .10) / .36), 'UpperArm': ss((y - B.y1 + .45) / .30), 'UpperTorso': np.maximum(ss((y - B.y1 + .30) / .25), ss((3.74 - y) / .14) * ss(-p[:, :, 2] / .3))}.get(n, 0 * y)[..., None]; lo_, hi_ = S.ENDS_[n]; w = np.maximum(w, np.maximum(ss((y - B.y1 + .22) / .18) if hi_ else 0 * y, ss((B.y0 + .16 - y) / .14) if lo_ else 0 * y)[..., None]); w = np.maximum(w, ((y < B.y0 + .01) | (y > B.y1 - .01) | (n in ('LowerArm', 'LowerLeg')))[..., None]); w = np.maximum(w, ss((y - B.y1 + .60) / .30)[..., None]) if n == 'UpperLeg' else w; N = unit(N * (1 - w) + full * w)
        for a in (N, full): a[:, :, 0] *= sg[:, None]
        fn = unit(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])); cap = (np.abs(V[F][:, :, 1] - B.y0).max(1) < .004) & (S.ENDS_[n][0] == 0) | ((np.abs(V[F][:, :, 1] - B.y1).max(1) < .004) & (n == 'UpperTorso')); bad = np.einsum('ijk,ik->ij', N, fn) < .10; N = np.where(bad[..., None], full, N); bad = np.einsum('ijk,ik->ij', N, fn) < .05; N = np.where((bad | cap[:, None])[..., None], fn[:, None], N)
        o.update({n + '_V': V, n + '_F': F, n + '_N': N, n + '_S': np.where(cap[:, None, None], fn[:, None], full), n + '_o': own}); print(n, len(L[n + '_f']), '->', len(F), 'watertight', trimesh.Trimesh(V, F, process=False).is_watertight)
    np.savez(f'{H}/base.npz', **o); sys.exit()
exec(open(f'{H}/curve.py', encoding='utf-8').read()); C0 = np.load(f'{H}/base.npz'); BJ = S.BJ; DN = np.load(f'{H}/dense.npz'); EXA = 2.2
exec(open(f'{H}/cuff.py', encoding='utf-8').read())
DD = [(0, 0), (1, .30), (3, .48), (8, .82), (16, .91), (25, 1)]      # how much of the muscle height a stage keeps, as a share of its own width
def young(n, q, G):      # how much of its height each muscle keeps at this stage, blended smoothly between neighbours
    a = np.clip((G - 8) / 17, 0, 1); d = np.array([(lambda v: v + (1 - v) * a)(S.YOUNG.get(k, 1)) for k in TL[n]]); p = q.copy(); p[:, 0] = np.abs(p[:, 0]) if n == 'UpperTorso' else p[:, 0]; e = np.array(S.masses(n, p)); w = np.exp(-(e - e.min(0)) / .035); return (w * d[:, None]).sum(0) / w.sum(0)
def warp(n, q, bg, D):
    a = BK[n]; X, y, f = q[:, 0], q[:, 1], q[:, 2]; cx, cf, rx, rf, p = a.at(y); u, v = (X - cx) / rx, (f - cf) / rf; n_ = (np.abs(u) ** p + np.abs(v) ** p) ** (1 / p); r = np.maximum(np.hypot(u, v), 1e-9); s, c = u / r, v / r; k = ss((n_ - .55) / .25); n2 = n_ + (1 - D) * (1 - n_) * k
    Y = PchipInterpolator(a.ys, bg.ys)(y) if n == 'UpperTorso' else bg.y0 + (y - a.y0) / (a.y1 - a.y0) * (bg.y1 - bg.y0); cx, cf, rx, rf, p = bg.at(Y); m = n2 * (np.abs(s) ** p + np.abs(c) ** p) ** (-1 / p); return np.stack([cx + rx * m * s, Y, cf + rf * m * c], -1)
src = open(f'{H}/pieces30.py', encoding='utf-8').read(); exec(src[src.index('TP = ') if 'TP = ' in src else 0:src.index('; out = trimesh.Scene()')] + '; EXT, JNT = {}, {}') ; YR = None; exec(src[src.index('def tpl(n)'):src.index('def corner_normals')].replace('p = (V - c) / e;', 'p = (V - c) / e; p[:, 1] = np.clip((V[:, 1] - YR[0]) / (YR[1] - YR[0]) - .5, -.5, .5) if YR else p[:, 1];'))      # clothing is laid between the joints, the hidden round ends don't shift it
from scipy.spatial import ConvexHull as _CH
_z = np.load(f'{H}/stock_Hand.npz'); _hv = _z['V'] * (.7508, .9878, .7687) - (-.055, .1289, 0); _he = np.unique(np.sort(np.r_[_z['F'][:, :2], _z['F'][:, 1:], _z['F'][:, ::2]], 1), axis=0); HLEV = np.arange(0, .345, .03)
def _cut(y): a, b = _hv[_he[:, 0]], _hv[_he[:, 1]]; m = (a[:, 1] - y) * (b[:, 1] - y) < 0; q = a[m] + (b[m] - a[m]) * ((y - a[m, 1]) / (b[m, 1] - a[m, 1]))[:, None]; return _CH(np.c_[q[:, 0], -q[:, 2]]).equations
HSEC = [_cut(y + 1e-4) for y in HLEV]
def _hd(Q, w, G):      # distance outside the stock hand's own outline at that height (+ = outside), and the way out; all in body units
    k = hs(G) / 4.264 * U; q = (Q - w) / k; h = q[:, 1]; f = np.clip(h / .03, 0, len(HLEV) - 1.001); i = f.astype(int); t = f - i; D_ = np.full(len(Q), 9.); N_ = np.zeros((len(Q), 2)); near = (h < HLEV[-1] + .03) & (h > 0)
    for l in np.unique(i[near]):
        m = near & (i == l); d, n = [], []
        for e in (HSEC[l], HSEC[l + 1]): x = q[m][:, [0, 2]] @ e[:, :2].T + e[:, 2]; g = np.exp((x - x.max(1, keepdims=True)) / .02); d.append(x.max(1)); n.append(g @ e[:, :2] / g.sum(1, keepdims=True))
        a = t[m]; D_[m] = (d[0] * (1 - a) + d[1] * a) * k; N_[m] = n[0] * (1 - a)[:, None] + n[1] * a[:, None]
    return D_, N_ / np.maximum(np.linalg.norm(N_, axis=1), 1e-9)[:, None]
BC = np.array([(1, 0, 0), (0, 1, 0), (0, 0, 1), (.5, .5, 0), (.5, 0, .5), (0, .5, .5), (.34, .33, .33), (.25, .75, 0), (.75, .25, 0), (.25, 0, .75), (.75, 0, .25), (0, .25, .75), (0, .75, .25)])
def glove(V, F, w, G):      # the stock hand reaches far up inside the forearm: wherever its real outline would come through the skin (corners AND flat triangles between them), the skin steps out over it. Every stage, same triangles
    V = V.copy(); T = F[(V[F][:, :, 1].min(1) < w[1] + .75)]
    for _ in range(25):
        dV = np.zeros(len(V)); nV = np.zeros((len(V), 2))
        for b in BC:
            Q = (V[T] * b[None, :, None]).sum(1); D_, N_ = _hd(Q, w, G); o = np.interp(Q[:, 1] - w[1], (.03, .06, .10, .75), (-.03, .004, .012, .012)) - D_; m = o > 1e-4
            for i in range(3):
                if b[i] > 0: np.maximum.at(dV, T[m, i], o[m]); np.add.at(nV, T[m, i], N_[m] * o[m][:, None] * b[i])
        dV[V[:, 1] < w[1] + .03] = 0
        if dV.max() < 1e-4: break
        V[:, [0, 2]] += nV / np.maximum(np.linalg.norm(nV, axis=1), 1e-9)[:, None] * (dV * .7)[:, None]
    return V
WJ = f'{H}/w54.json'; WT = json.load(open(WJ)) if os.path.exists(WJ) else {}
for G in map(int, sys.argv[2:]):
    LV = letter(G); out = trimesh.Scene(); EXT, JNT = {}, {}; D = lin(DD, G); R_ = lambda j: (lambda a, b: a + (b - a) * G / 25)(*J_[j]); J_ = dict(hip=(.508, .500), knee=(.292, .305), ank=(.0547, .0547 * 1.10), wa=(.602, .580), sh=(.941, .944), el=(.760, .735), wr=(.570, .505)); b = BJ[str(G)]; rest = {}; ext = {}; tris = 0; yr = {}; exa = {}
    ax, lx = b['UpperArm'][-1][1], b['LowerLeg'][-1][1]; ua = max(r[3] for r in b['UpperArm']); P = {k: np.array(v) * U for k, v in dict(Shoulder=(ax - .62 * ua, R_('sh'), 0), Elbow=(ax, R_('el'), 0), Wrist=(ax, R_('wr'), 0), Hip=(lx, R_('hip'), 0), Knee=(lx, R_('knee'), -.004), Ankle=(lx, ankh(G), -.010), Neck=(0, nk(G), 0), Waist=(0, R_('wa'), 0)).items()}
    def joints(nm, c, e, s, js):
        for j in js: q = (P[j] * [s, 1, 1] - c) / e; JNT.setdefault(nm, {})[j] = [float(-q[0]), float(q[1]), float(-q[2])]
    for n in S.PART:
        V0, F, N, SM = (C0[n + k] for k in ('_V', '_F', '_N', '_S')); sym = n == 'UpperTorso'; sg = np.where(V0[:, 0] < 0, -1, 1) if sym else np.ones(len(V0)); bg = Block(G, S.PART[n][1]); W_ = lambda q: warp(n, q, bg, D * young(n, q, G)); V = W_(V0)
        if n == 'LowerArm': V = glove(V, F, P['Wrist'], G)
        vd, fd = DN[n + '_v'].astype(float), DN[n + '_f']; dd_ = D * young(n, vd, G); xa = warp(n, vd, bg, dd_ * EXA); xs = warp(n, vd, bg, dd_); na = np.zeros_like(xa); fa_ = np.cross(xa[fd[:, 1]] - xa[fd[:, 0]], xa[fd[:, 2]] - xa[fd[:, 0]]); [np.add.at(na, fd[:, i], fa_) for i in range(3)]; na = unit(na) * (1 if (na * (xa - xa.mean(0))).sum() > 0 else -1)      # a copy with the relief exaggerated: ao54 works out the shade on it, the real body only wears the result
        _, i_ = np.unique(np.floor(xs / .062).astype(int), axis=0, return_index=True); exa.update({n + '_A': (xa * [-1, 1, 1]).astype(np.float32), n + '_F': fd, n + '_i': i_, n + '_P': (xs * [-1, 1, 1])[i_], n + '_N': (na * [-1, 1, 1])[i_]})
        t = np.clip((.62 - D) / .3, 0, 1) * .8; N = unit(N * (1 - t) + SM * t); p = V0[F].reshape(-1, 3); m = N.reshape(-1, 3); t1 = unit(np.cross(m, np.where(np.abs(m[:, 1:2]) > .8, [[1., 0, 0]], [[0, 1., 0]]))); t2 = np.cross(m, t1); h = .004; FN = unit(np.cross(W_(p + t1 * h) - W_(p - t1 * h), W_(p + t2 * h) - W_(p - t2 * h))).reshape(-1, 3, 3)
        fn = unit(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])); FN = np.where((np.einsum('ijk,ik->ij', FN, fn) < .05)[..., None], fn[:, None], FN)
        z = np.linalg.norm(FN, axis=-1) < .5      # a sliver triangle has no direction of its own: borrow it from the triangles round the same corner
        if z.any(): va = np.zeros_like(V); np.add.at(va, F, np.where(z[..., None], 0, FN)); g_ = np.linalg.norm(va, axis=1) > 1e-3; near = np.where(g_)[0][cKDTree(V[g_]).query(V)[1]]; FN = np.where(z[..., None], unit(va[near])[F], FN)
        if n == 'LowerArm':      # the block's edge at the elbow drew a thin light line: share the normals out across it
            vn = np.zeros_like(V); np.add.at(vn, F, FN); vn = unit(vn); E_ = np.unique(np.sort(np.r_[F[:, :2], F[:, 1:], F[:, [2, 0]]], 1), axis=0); k = 1 - ss((np.abs(V0[:, 1] - BK[n].y1) - .16) / .24)
            for _ in range(8): q = vn.copy(); np.add.at(q, E_[:, 0], vn[E_[:, 1]]); np.add.at(q, E_[:, 1], vn[E_[:, 0]]); vn = unit(q)
            k = k[F][..., None]; FN = unit(FN * (1 - k) + vn[F] * k)
        if n == 'LowerLeg': V, F, FN = cuff(V, F, FN, bg, G)
        for side in (('',) if sym else ('Right', 'Left')):
            s = -1 if side != 'Left' else 1; X, fN, f_ = V * [s, 1, 1], FN * [s, 1, 1], F
            if trimesh.Trimesh(X, f_, process=False).volume < 0: f_, fN = f_[:, ::-1], fN[:, ::-1]
            YR = (bg.y0, bg.y1) if n != 'UpperTorso' else None; c, e = save(side + n, X, f_, fN, tpl(side + n)); yr[side + n] = (bg.y0, bg.y1); tris += len(f_); joints(side + n, c, e, s, {'UpperArm': ('Shoulder', 'Elbow'), 'LowerArm': ('Elbow', 'Wrist'), 'UpperLeg': ('Hip', 'Knee'), 'LowerLeg': ('Knee', 'Ankle'), 'UpperTorso': ('Neck', 'Waist', 'Shoulder')}[n]); rest[side + n] = c
        ext[n] = float(np.ptp(V[:, 0])) / U; ext['SW'] = 2 * float(V[:, 0].max()) / U if n == 'UpperArm' else ext.get('SW')
    bh = Block(G, 'Hips'); M = 24; ys = np.array([bh.y1, bh.ys[-2], bh.ys[-3], bh.ys[-4], bh.ys[-5], bh.y0]); th = np.linspace(0, 2 * np.pi, M, endpoint=False); V = []      # waistband + hips: plain rings from the block
    for y in ys: cx, cf, rx, rf, p = bh.at(y); r = (np.abs(np.cos(th)) ** p + np.abs(np.sin(th)) ** p) ** (-1 / p); V.append(np.c_[r * rx * np.cos(th), 0 * th + y, cf + r * rf * np.sin(th)])
    V = np.vstack(V + [[[0, ys[0], 0], [0, ys[-1], 0]]]); F = [q for j in range(5) for i in range(M) for a, a2 in [(j * M + i, j * M + (i + 1) % M)] for q in ((a, a2, a + M), (a2, a2 + M, a + M))]; nq = len(F); k = 6 * M; F = np.array(F + [((i + 1) % M, i, k) for i in range(M)] + [(5 * M + i, 5 * M + (i + 1) % M, k + 1) for i in range(M)])
    if trimesh.Trimesh(V, F, process=False).volume < 0: F = F[:, ::-1]
    FN = grad(lambda q: bh(q) * 1.0, V[F].reshape(-1, 3) * [1, .998, 1] + [0, .002 * ys.mean(), 0]).reshape(-1, 3, 3); FN[:nq, :, 1] *= .6; FN = unit(FN); FN[nq:nq + M] = [0, 1, 0]; FN[nq + M:] = [0, -1, 0]; YR = None; c, e = save('LowerTorso', V, F, FN, tpl('LowerTorso'), False); rest['LowerTorso'] = c; tris += len(F); ext['LowerTorso'] = float(e[0]) / U; ext['HX'] = lx; ext['LT'] = [float(e[1]) / U, float(R_('wa') - c[1] / U)]
    for n in ('Hand', 'Foot'): ext[n] = 0
    np.savez(f'{H}/exa_{LV}.npz', **exa); out.export(f'{H}/raw_{LV}.glb'); json.dump(dict(tier='24', G=G, d=D, ext=EXT, joints=JNT), open(f'{H}/tab_{LV}.json', 'w')); body = {}
    for nm, g in out.geometry.items(): k = nm.split('_', 1)[1]; body.update({k + '_V': g.vertices + rest[k], k + '_N': g.vertex_normals, k + '_F': g.faces})
    hw, hh = b['Head']; q = trimesh.creation.box((2 * hw * U, hh * U, 2 * hw * U)); body.update(Head_V=q.vertices + [0, (nk(G) + hh / 2) * U, 0], Head_N=q.vertex_normals, Head_F=q.faces); assert all((np.linalg.norm(v, axis=1) > .5).all() for k, v in body.items() if k.endswith('_N')), 'empty normals'; np.savez(f'{H}/body_{LV}.npz', YR=json.dumps(yr), J=json.dumps({k: v.tolist() for k, v in P.items()}), **body)
    WT[str(G)] = ext; print('stage', G, 'tris', tris, {k: v if isinstance(v, list) else round(v, 3) for k, v in ext.items()})
json.dump(WT, open(WJ, 'w'))

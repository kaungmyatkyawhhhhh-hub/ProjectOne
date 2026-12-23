# soft.py <folder> <dense|game> <pose> "yaw[:elev[:x,z,width]];..." <out.jpg> [cols] [size] [grey] : light picture without Blender (numba, ~350 MB, a few seconds). dense = the sculpt, game = the 12k mesh with its fine maps.
# Body axes: x to the viewer's right, y up (5.3 = neck joint), z toward the viewer at yaw 0. width = height of the picture in body units (whole body: 0,3.35,7.2).
import sys, os, json, math, numpy as np, numba as nb; from PIL import Image
D, MODE, POSE_, VW, OUT = sys.argv[1:6]; COLS = int(sys.argv[6]) if len(sys.argv) > 6 else 2; SZ = int(sys.argv[7]) if len(sys.argv) > 7 else 800; GREY = 'grey' in sys.argv[8:]; H = os.path.abspath(D); sys.path.insert(0, H); import rig30; U = 5.3; L = os.environ.get('LET', 'y'); G = rig30.stage(L); BJ = json.load(open(f'{H}/blocks.json'))[str(G)] if G else json.load(open(f'{H}/blocks.json'))['1']
POSE = dict(down={}, idle=dict(T=(4, 0), UA=(-2, 6), LA=(34, 0)), squat=dict(UL=(85, 10), LL=(-95, 0), UA=(60, 25), LA=(95, 0), T=(-24, 0)), curl=dict(UA=(12, 4), LA=(115, 0)), over=dict(UA=(165, 12), LA=(12, 0)), bench=dict(UA=(75, 12), LA=(70, 0)))[POSE_]
def T4(p): m = np.eye(4); m[:3, 3] = p; return m
def Rx(a): c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); m = np.eye(4); m[1:3, 1:3] = [[c, -s], [s, c]]; return m
def Rz(a): c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); m = np.eye(4); m[:2, :2] = [[c, -s], [s, c]]; return m
rot = lambda p, f, o, s: T4(p) @ Rz(o * s) @ Rx(-f) @ T4(-np.asarray(p))      # f = forward swing, o = out to the side
@nb.njit(cache=True)
def raster(P, W, Z, I, B):      # P: tris x 3 x (sx, sy, depth); nearest = largest depth
    for t in range(len(P)):
        x0, y0, z0 = P[t, 0]; x1, y1, z1 = P[t, 1]; x2, y2, z2 = P[t, 2]; d = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
        if abs(d) < 1e-9: continue
        for j in range(max(0, int(np.ceil(min(y0, y1, y2)))), min(W, int(np.floor(max(y0, y1, y2))) + 1)):
            for i in range(max(0, int(np.ceil(min(x0, x1, x2)))), min(W, int(np.floor(max(x0, x1, x2))) + 1)):
                b = ((i - x0) * (y2 - y0) - (x2 - x0) * (j - y0)) / d; c = ((x1 - x0) * (j - y0) - (i - x0) * (y1 - y0)) / d; a = 1 - b - c
                if a < -1e-6 or b < -1e-6 or c < -1e-6: continue
                z = a * z0 + b * z1 + c * z2
                if z > Z[j, i]: Z[j, i] = z; I[j, i] = t; B[j, i, 0] = a; B[j, i, 1] = b; B[j, i, 2] = c
@nb.njit(cache=True)
def ssao(Z, N, px, W):      # at half size
    # soft contact shade: how much nearer the neighbours stand, at three sizes
    o = np.ones((W, W), np.float32); K = 14
    for j in range(W):
        for i in range(W):
            if Z[j, i] < -1e8: continue
            s = 0.
            for r in (.05, .13, .34):
                for k in range(K):
                    a = 2 * np.pi * (k + .37 * ((i * 7 + j * 13) % 5)) / K; dx, dy = np.cos(a) * r, np.sin(a) * r; u, v = int(i + dx / px), int(j + dy / px)
                    if 0 <= u < W and 0 <= v < W and Z[v, u] > -1e8:
                        dz = Z[v, u] - Z[j, i]; h = dz * N[j, i, 2] + dx * N[j, i, 0] + dy * N[j, i, 1]
                        if h > 0 and dz < 2.2 * r + .15: s += min(h / r, 1.)
            o[j, i] = max(0., 1 - 1.5 * s / (3 * K))
    return o
unit = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)
def vn(V, F): n = np.zeros_like(V); f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); [np.add.at(n, F[:, k], f) for k in range(3)]; return unit(n)
SK, TK, SH = (.88, .66, .47), (.90, .895, .88), (.27, .27, .30); parts = []      # name, P[t,3,3], N[t,3,3], colour, uv, tangents, sign, maps
def srgb2(c): c = np.asarray(c, float); return np.where(c < .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
base = lambda k: srgb2((.70,) * 3 if GREY else TK if k == 'UpperTorso' else SH if k in ('LowerTorso', 'UpperLeg', 'Hips') else SK)
if MODE == 'dense':
    BL = BJ; J0 = {k: v[1] * U for k, v in rig30.J.items()}; ex = BL['UpperArm'][-1][1] * U; J = dict(Shoulder=(ex, J0['sh'], 0), Elbow=(ex, J0['el'], 0), Wrist=(BL['UpperArm'][-1][1] * U, J0['wr'], 0), Hip=(BL['LowerLeg'][0][1] * U, J0['hip'], 0), Knee=(BL['LowerLeg'][0][1] * U, J0['knee'], 0), Ankle=(BL['LowerLeg'][-1][1] * U, J0['ank'], BL['LowerLeg'][-1][2] * U), Waist=(0, J0['wa'], 0))
else: B = np.load(f'{H}/body_{L}.npz'); J = {k: (abs(v[0]), v[1], v[2]) for k, v in json.loads(str(B['J'])).items()}
j = lambda q, s: np.array([J[q][0] * s, J[q][1], J[q][2]]); pz = lambda q: POSE.get(q, (0, 0)); M = {}; TT = rot(j('Waist', 1), pz('T')[0], 0, 1); M['UpperTorso'] = M['Head'] = TT; M['LowerTorso'] = M['Hips'] = np.eye(4)
for s in (1, -1): ua = TT @ rot(j('Shoulder', s), *pz('UA'), s); la = ua @ rot(j('Elbow', s), pz('LA')[0], 0, s); ul = rot(j('Hip', s), *pz('UL'), s); ll = ul @ rot(j('Knee', s), pz('LL')[0], 0, s); M.update({('UpperArm', s): ua, ('LowerArm', s): la, ('Hand', s): la, ('UpperLeg', s): ul, ('LowerLeg', s): ll, ('Foot', s): ll})
def put(k, s, V, F, N=None, col=None, tex=None):
    N = vn(V, F) if N is None else N; m = M[k] if k in M else M[(k, s)]; V2 = V @ m[:3, :3].T + m[:3, 3]; N2 = N @ m[:3, :3].T; c = np.broadcast_to(base(k), V.shape) if col is None else col; e = dict(k=k, P=V2[F], N=N2[F], C=np.asarray(c)[F])
    if tex is not None:
        uv, nm, ro, cm = tex; e1, e2 = e['P'][:, 1] - e['P'][:, 0], e['P'][:, 2] - e['P'][:, 0]; a, b = uv[:, 1] - uv[:, 0], uv[:, 2] - uv[:, 0]; det = a[:, 0] * b[:, 1] - b[:, 0] * a[:, 1]; sg = np.where(det < 0, -1., 1.); t = unit((e1 * b[:, 1:] - e2 * a[:, 1:]) * sg[:, None]); t = np.repeat(t[:, None], 3, 1); t = unit(t - (t * e['N']).sum(-1, keepdims=True) * e['N'])
        key = np.round(np.concatenate([e['P'], e['N'], uv, np.repeat(sg[:, None, None], 3, 1)], -1).reshape(-1, 9), 4); _, inv = np.unique(key, axis=0, return_inverse=True); inv = inv.ravel(); acc = np.zeros((inv.max() + 1, 3)); np.add.at(acc, inv, t.reshape(-1, 3)); e.update(T=unit(acc[inv]).reshape(-1, 3, 3), sg=sg, uv=uv, nm=nm, ro=ro, cm=cm)
    parts.append(e)
def sup(c, i, f, rx, rz, p, m=48): t = np.linspace(0, 2 * np.pi, m, endpoint=False); a, b = np.cos(t), np.sin(t); r = (np.abs(a) ** p + np.abs(b) ** p) ** (-1 / p); return np.c_[c[0] + a * r * rx, np.full(m, c[1]), c[2] + b * r * rz]
def loft(rows, m=48):
    V = np.concatenate([sup((x, y, z), 0, 0, rx, rz, p, m) for y, x, z, rx, rz, p in rows]); F = [(a * m + i, b * m + i2, a * m + i2) if q else (a * m + i, b * m + i, b * m + i2) for a, b in zip(range(len(rows) - 1), range(1, len(rows))) for i in range(m) for i2 in [(i + 1) % m] for q in (0, 1)]; return V, np.array(F)
hw, hh = BJ['Head']; y0 = rig30.nk(G) * U; rr = [(y0 + a * hh * U, 0, 0, hw * U * b, hw * U * b, 4) for a, b in ((0, .55), (.02, .85), (.08, .97), (.14, 1), (.86, 1), (.94, .96), (.985, .82), (1, .5), (1.001, .01))]; V, F = loft(rr); put('Head', 1, V, F)
for s in (1, -1):
    for n, k, w in (('Hand', rig30.hs(G) / 4.264 * U, 'Wrist'), ('Foot', rig30.fs(G) / 4.264 * U, 'Ankle')):
        VV, FF = rig30.standin('Right' + n); z, q = map(np.array, rig30.STOCK[n]); X = np.array(VV) * z - q; c = j(w, 1); X = np.c_[c[0] + X[:, 0] * k, c[1] + X[:, 1] * k, c[2] - X[:, 2] * k] * [s, 1, 1]; Ft = np.array([t for f in FF for t in (((f[0], f[1], f[2]), (f[0], f[2], f[3])) if len(f) == 4 else [(f[0], f[a], f[a + 1]) for a in range(1, len(f) - 1)])]); fc = np.cross(X[Ft[:, 1]] - X[Ft[:, 0]], X[Ft[:, 2]] - X[Ft[:, 0]]); Ft = Ft[:, ::-1] if ((X[Ft].mean(1) - X.mean(0)) * fc).sum() < 0 else Ft; put(n, s, X, Ft)
if MODE == 'dense':
    DN = np.load(f'{H}/dense.npz')
    for n in ('UpperTorso', 'UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'):
        v, f = DN[n + '_v'].astype(float), DN[n + '_f']
        for s in ((1,) if n == 'UpperTorso' else (1, -1)): put(n, s, v * [s, 1, 1], f if s > 0 else f[:, ::-1])
    V, F = loft([[r[0] * U, r[1] * U, r[2] * U, r[3] * U, r[4] * U, r[5]] for r in BJ['Hips']]); put('Hips', 1, V, F)
else:
    BR = np.load(f'{H}/bare_{L}.npz') if os.path.exists(f'{H}/bare_{L}.npz') else {}; im = lambda n, q: (np.asarray(Image.open(f'{H}/micro/{n}_{q}.png')).astype(np.float32) / 255) if os.path.exists(f'{H}/micro/{n}_{q}.png') else None; import trimesh; g0 = {n.split('_', 1)[1]: g for n, g in trimesh.load(f'{H}/Body30{L}.glb', process=False).geometry.items()}
    for n in sorted({k.rsplit('_', 1)[0] for k in B if k.endswith('_F')} - {'Head'}):
        k = n.replace('Right', '').replace('Left', ''); s = -1 if n.startswith('Right') else 1; V, N, F = B[n + '_V'].astype(float), B[n + '_N'].astype(float), B[n + '_F']; g = g0.get(n); c = np.asarray(g.visual.vertex_attributes['color'])[:, :3] / 255. if g is not None and len(g.vertices) == len(V) else np.ones_like(V); tex = None
        if k + '_UV' in BR and len(BR[k + '_UV']) == len(F) and im(k, 'n') is not None and not os.environ.get('NOMAP'): uv = BR[k + '_UV']; uv = uv[:, ::-1] if n.startswith('Left') else uv; tex = (uv, im(k, 'n')[..., :3] * 2 - 1, im(k, 'r'), im(k, 'c') if k == 'UpperTorso' and not GREY else None)
        put(k, s, V, F, N, srgb2(c) * base(k), tex)
def shot(v):
    p = v.split(':'); yaw = math.radians(float(p[0])); el = math.radians(float(p[1]) if len(p) > 1 and p[1] else 3); cx, cy, w = [float(q) for q in p[2].split(',')] if len(p) > 2 else (0, 3.35, 7.2); W = SZ * 2; px = w / W
    Ry = np.array([[math.cos(yaw), 0, math.sin(yaw)], [0, 1, 0], [-math.sin(yaw), 0, math.cos(yaw)]]); Rx_ = np.array([[1, 0, 0], [0, math.cos(el), -math.sin(el)], [0, math.sin(el), math.cos(el)]]); R = Rx_ @ Ry; Z = np.full((W, W), -1e9); I = np.full((W, W), -1, np.int64); Bc = np.zeros((W, W, 3), np.float32); A = [q['P'] @ R.T for q in parts]; c0 = np.array([cx, cy * math.cos(el), 0])
    S = np.concatenate([np.stack([(a[..., 0] - c0[0]) / px + W / 2, (a[..., 1] - c0[1]) / px + W / 2, a[..., 2]], -1) for a in A]); raster(S, W, Z, I, Bc); N = np.zeros((W, W, 3), np.float32); C = np.zeros((W, W, 3), np.float32); Ro = np.full((W, W), .6, np.float32); off = 0
    for q in parts:
        m = (I >= off) & (I < off + len(q['P'])); t = I[m] - off; b = Bc[m][:, :, None]; off += len(q['P'])
        if not len(t): continue
        n = unit((q['N'][t] * b).sum(1)); c = (q['C'][t] * b).sum(1)
        if 'uv' in q:
            uv = (q['uv'][t] * b).sum(1); h_, w_ = q['nm'].shape[:2]; u, v_ = np.clip(uv[:, 0] * w_ - .5, 0, w_ - 1.001), np.clip((1 - uv[:, 1]) * h_ - .5, 0, h_ - 1.001); a, d = u.astype(int), v_.astype(int); fu, fv = (u - a)[:, None], (v_ - d)[:, None]; bi = lambda im_: (lambda im_: (im_[d, a] * (1 - fu) + im_[d, a + 1] * fu) * (1 - fv) + (im_[d + 1, a] * (1 - fu) + im_[d + 1, a + 1] * fu) * fv)(im_ if im_.ndim == 3 else im_[..., None]); tn = bi(q['nm']); tt = unit((q['T'][t] * b).sum(1)); bt = np.cross(n, tt) * q['sg'][t][:, None]; n = unit(tt * tn[:, :1] + bt * tn[:, 1:2] + n * tn[:, 2:3]); Ro[m] = bi(q['ro'])[:, 0]
            if q['cm'] is not None: h2, w2 = q['cm'].shape[:2]; u, v_ = np.clip(uv[:, 0] * w2 - .5, 0, w2 - 1.001), np.clip((1 - uv[:, 1]) * h2 - .5, 0, h2 - 1.001); a, d = u.astype(int), v_.astype(int); fu, fv = (u - a)[:, None], (v_ - d)[:, None]; cc = bi(q['cm']); c = c / srgb2(TK) * (srgb2(cc[:, :3]) * cc[:, 3:] + srgb2(SK) * (1 - cc[:, 3:]))
        N[m] = n @ R.T; C[m] = c
    m = I >= 0; ao = np.repeat(np.repeat(ssao(Z[::2, ::2].copy(), N[::2, ::2].copy(), px * 2, SZ), 2, 0), 2, 1); ls = [(unit(np.array(d_)).astype(np.float32), e_, np.array(c_, np.float32)) for d_, e_, c_ in (((-.50, .72, .48), 1.75, (1, .96, .90)), ((.75, .25, .55), .42, (.86, .93, 1)), ((.10, .45, -.88), .55, (1, 1, 1)))]; Lg = (.34 + .20 * N[..., 1:2]) * np.array([.92, .97, 1.05], np.float32) * (.25 + .75 * ao[..., None] ** 1.4); sp = np.zeros((W, W, 1), np.float32); 
    for d_, e_, c_ in ls: nl = np.clip(N @ d_, 0, 1)[..., None]; Lg = Lg + nl * e_ * c_ * .62 * (.45 + .55 * ao[..., None]); hv = unit(d_ + np.array([0, 0, 1.], np.float32)).astype(np.float32); g = np.clip(2 / np.maximum(Ro, .2) ** 4 - 2, 2, 400)[..., None]; sp = sp + np.clip(N @ hv, 0, 1)[..., None] ** g * (g + 8) / 25 * .04 * e_ * nl
    X = C * Lg + sp * ao[..., None]; X = np.where(m[..., None], X, srgb2((.50, .53, .56))); X = X.reshape(SZ, 2, SZ, 2, 3).mean((1, 3)); X = np.clip(X, 0, 1); X = np.where(X < .0031308, X * 12.92, 1.055 * X ** (1 / 2.4) - .055); return Image.fromarray((X[::-1] * 255).round().astype(np.uint8))
A_ = [shot(v) for v in VW.split(';')]; c = min(COLS, len(A_)); M_ = Image.new('RGB', (SZ * c, SZ * ((len(A_) + c - 1) // c))); [M_.paste(x, (SZ * (i % c), SZ * (i // c))) for i, x in enumerate(A_)]; M_.save(OUT, quality=90); print('picture', OUT, M_.size)

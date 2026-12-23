# micro54.py <letter> [size] [part...] : the fine layer. For every texel of the light game mesh: go to the true sculpt (the field, not a mesh), add fibres / veins / tendons / seams as real relief, write a tangent-space normal map.
# No darkness is painted: only the light decides what shows. Output: bare_<letter>.npz (mesh + uv), micro/<part>_n.png, micro/<part>_r.png
import sys, os, json, numpy as np, xatlas, cv2, numba as nb
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); import sculpt54 as S, skin54
L = sys.argv[1]; R = int(sys.argv[2]) if len(sys.argv) > 2 else 1024; ONLY = sys.argv[3:]; os.makedirs(f'{H}/micro', exist_ok=True); U = 5.3; unit = lambda g: g / np.maximum(np.linalg.norm(g, axis=-1, keepdims=True), 1e-9); I3 = np.eye(3)
B = np.load(f'{H}/body_{L}.npz'); G = np.load(f'{H}/col_{L}.npz') if os.path.exists(f'{H}/col_{L}.npz') else None
@nb.njit(cache=True)
def raster(uv, F, R, idx, bc):
    for t in range(len(uv)):
        x, y = uv[t, :, 0] * R - .5, uv[t, :, 1] * R - .5; d = (x[1] - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (y[1] - y[0])
        if abs(d) < 1e-9: continue
        for j in range(max(0, int(np.floor(y.min())) - 1), min(R, int(np.ceil(y.max())) + 2)):
            for i in range(max(0, int(np.floor(x.min())) - 1), min(R, int(np.ceil(x.max())) + 2)):
                b = ((i - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (j - y[0])) / d; c = ((x[1] - x[0]) * (j - y[0]) - (i - x[0]) * (y[1] - y[0])) / d; a = 1 - b - c; m = min(a, b, c)
                if m > -.02 and (idx[j, i] < 0 or m > bc[j, i, 3]): idx[j, i] = t; bc[j, i, 0] = a; bc[j, i, 1] = b; bc[j, i, 2] = c; bc[j, i, 3] = m
def noise(x, y, k):      # cheap smooth noise from a few sines
    return (np.sin(1.7 * x + 2.3 * y + k) + np.sin(-2.9 * x + 1.1 * y + 2.1 * k) + np.sin(3.7 * x + 3.1 * y - 1.3 * k)) / 3
sm = lambda t: (lambda t: t * t * (3 - 2 * t))(np.clip(t, 0, 1))
FIB = dict(pec=(.0085, .092), delt=(.0085, .085), biceps=(.0060, .085), brach=(.005, .07), triceps=(.0080, .085), brad=(.0065, .075), exr=(.0065, .07), exd=(.0065, .07), exu=(.0065, .07), flr=(.006, .07), flp=(.006, .07), flu=(.006, .07), trap=(.0065, .09), scap=(.007, .08), teres=(.006, .07), rhom=(.006, .07), lat=(.0075, .09),
  ob1=(.004, .06), ob2=(.004, .06), ob3=(.004, .06), outer=(.0075, .095), mid=(.0075, .095), tear=(.006, .085), ham=(.0065, .09), glute=(.004, .11), calf=(.0070, .08), tib=(.005, .07), per=(.005, .06))
VEIN = dict(UpperArm=[[(-.02, 4.38), (.05, 4.22), (.01, 4.04), (.08, 3.82)], [(.05, 4.22), (-.16, 4.08), (-.24, 3.88)]],
  LowerArm=[[(.06, 3.92), (.00, 3.66), (.10, 3.40), (.05, 3.10), (.12, 2.82)], [(.00, 3.66), (-.24, 3.50), (-.30, 3.22), (-.20, 2.90)], [(.10, 3.40), (.32, 3.24), (.40, 2.98)], [(.62, 3.78), (.70, 3.48), (.58, 3.20), (.62, 2.88)]],
  LowerLeg=[[(-.46, 1.60), (-.42, 1.34), (-.33, 1.08), (-.30, .78)], [(-.42, 1.34), (-.62, 1.16), (-.66, .92)], [(.40, 1.50), (.46, 1.22), (.38, .96)]])
SKIN = ('UpperArm', 'LowerArm', 'LowerLeg')      # bare skin: its relief lives in skin54.py
def micro(n, q):
    if n in SKIN: return skin54.relief(n, q)[0]
    q = q.copy(); q[..., 0] = np.abs(q[..., 0]) if n == 'UpperTorso' else q[..., 0]; s, y, e = S.WR[n](q); best = np.full(s.shape, 9e9); h = np.zeros(s.shape); hp = S.WR[n].HP; k = 0
    for name, (kk, ts) in S.TL[n].items():
        A, lam = FIB.get(name, (0, .1))
        for T in ts:
            k += 1; v_ = T(s, y, e); ds = ((s - T.s0 + 1) % 2 - 1) * T.HP; dy = T.y0 - y; u = (dy * T.c + ds * T.k) / T.a; w = (ds * T.c - dy * T.k); wn = w / T.w; m = v_ < best; best = np.where(m, v_, best)
            if A: spread = 1 + .35 * np.abs(u); ph = w / spread / (1.9 * lam) + .55 * noise(u * 1.1 + k, wn * 1.3, 2.3 * k); r = np.abs(np.sin(np.pi * ph)); r = 1 - np.exp(-(r / .42) ** 2) * 1.0; fine = np.sin(2 * np.pi * (w / spread / (.55 * lam) + .8 * noise(u * 1.7, wn * 2.1, k))); amp = sm(.30 + 1.15 * noise(u * 1.35 + 3 * k, w / .30, 1.7 * k)) * (1 - sm((np.abs(wn) - .50) / .45)) * (1 - sm((np.abs(u) - .60) / .38)); f = A * (1.05 * (r - .7) + .10 * fine) * amp
            else: f = 0 * w
            h = np.where(m, f, h)
    for vi, pl in enumerate(VEIN.get(n, [])):
        ss_, yy = s * hp + .035 * np.sin(6.3 * y + 1.9 * vi) + .016 * np.sin(14 * y + vi), y + .020 * np.sin(7 * s * hp + vi); d = np.full(s.shape, 9.); a = np.zeros(s.shape); tot = len(pl) - 1
        for i, ((a0, b0), (a1, b1)) in enumerate(zip(pl, pl[1:])): ex, ey = (a1 - a0) * hp, b1 - b0; t = np.clip(((ss_ - a0 * hp) * ex + (yy - b0) * ey) / (ex * ex + ey * ey), 0, 1); dd = np.hypot(ss_ - a0 * hp - t * ex, yy - b0 - t * ey); m = dd < d; d = np.where(m, dd, d); a = np.where(m, (i + t) / tot, a)
        rad = .046 * (1 - .35 * a) * (1 if vi == 0 else .8); h = h + .038 * (rad / .046) * np.exp(-(d / rad) ** 2) * sm(a / .12) * sm((1 - a) / .15)
    if n == 'UpperLeg':      # shorts: a corded side seam with a stitch row on each side, a stitched hem, a few folds at the front crease
        d = (s - .52) * hp; st = (np.sin(2 * np.pi * y / .058) > -.2); h = .55 * h + .013 * np.exp(-(d / .022) ** 2); h = h - .006 * np.exp(-((np.abs(d) - .055) / .010) ** 2) * st; z = y - (S.BK[n].y0 + .13); h = h - .007 * np.exp(-(z / .012) ** 2) * (np.sin(2 * np.pi * s * hp / .058) > -.2) + .006 * sm(-z / .02)
        fo = sm((y - 2.62) / .25) * sm((.42 - np.abs(s + .10)) / .22); h = h + .010 * fo * np.sin(2 * np.pi * (y * .8 + s * hp * 1.1) / .17 + 1.2 * noise(s * 5, y * 2, 3))
    if n == 'UpperTorso':      # the tank: stretched cloth. Fibres show faintly through; pull folds from the armpit and over the belt
        h = .70 * h; f1 = sm((.24 - np.hypot((s - .43) * hp, y - 4.20)) / .20); h = h + .008 * f1 * np.sin(2 * np.pi * (y - .55 * s * hp) / .085); f2 = sm((3.36 - y) / .20); h = h + .008 * f2 * np.sin(2 * np.pi * (y + .10 * np.sin(6 * s * hp)) / .10 + 1.5 * noise(s * 4, y, 2))
    return h
def tangents(P, N, UV):      # MikkTSpace in short: face tangents, angle-weighted per corner, averaged where position, normal and uv agree
    e1, e2 = P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]; a, b = UV[:, 1] - UV[:, 0], UV[:, 2] - UV[:, 0]; det = a[:, 0] * b[:, 1] - b[:, 0] * a[:, 1]; sg = np.where(det < 0, -1., 1.); T = unit((e1 * b[:, 1:] - e2 * a[:, 1:]) * sg[:, None]); T3 = np.repeat(T[:, None], 3, 1); T3 = unit(T3 - (T3 * N).sum(-1, keepdims=True) * N)
    an = np.stack([np.arccos(np.clip((unit(P[:, (i + 1) % 3] - P[:, i]) * unit(P[:, (i + 2) % 3] - P[:, i])).sum(-1), -1, 1)) for i in range(3)], 1); key = np.round(np.concatenate([P, N, UV, np.repeat(sg[:, None, None], 3, 1)], -1).reshape(-1, 9), 4); _, inv = np.unique(key, axis=0, return_inverse=True); inv = inv.ravel(); acc = np.zeros((inv.max() + 1, 3)); np.add.at(acc, inv, (T3 * an[..., None]).reshape(-1, 3)); return unit(acc[inv]).reshape(-1, 3, 3), sg
out = {}
for n in S.PART:
    if ONLY and n not in ONLY: continue
    k = n if n == 'UpperTorso' else 'Right' + n; V, N, F = B[k + '_V'].astype(float) * [-1, 1, 1], B[k + '_N'].astype(float) * [-1, 1, 1], B[k + '_F']      # chart axes: x outward
    if n != 'UpperTorso' and V[:, 0].mean() < 0: V, N = V * [-1, 1, 1], N * [-1, 1, 1]
    Vw, wi = np.unique(np.round(V, 5), axis=0, return_inverse=True); wi = wi.ravel(); Fw = wi[F]; atl = xatlas.Atlas(); atl.add_mesh(Vw.astype(np.float32), Fw.astype(np.uint32)); co = xatlas.ChartOptions(); co.max_cost = 6.0; co.normal_deviation_weight = 1.0; po = xatlas.PackOptions(); po.resolution = R; po.padding = max(4, R // 128); po.bilinear = True; po.rotate_charts = True; atl.generate(co, po)
    vm, ix, uv = atl[0]; assert (vm[ix] == Fw).all(), 'face order'; UV = uv[ix].astype(float); P, Nc = V[F], unit(N[F]); T, sg = tangents(P, Nc, UV)
    idx = np.full((R, R), -1, np.int32); bc = np.zeros((R, R, 4)); raster(UV, F, R, idx, bc); jj, ii = np.where(idx >= 0); t = idx[jj, ii]; w = bc[jj, ii, :3]; w = np.clip(w, 0, 1); w /= w.sum(1, keepdims=True); p = (P[t] * w[..., None]).sum(1); n0 = (Nc[t] * w[..., None]).sum(1); t0 = (T[t] * w[..., None]).sum(1); b0 = np.cross(n0, t0) * sg[t][:, None] * np.sign((np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]) * Nc.sum(1)).sum())      # the chart axes are mirrored (x outward), so the winding is too: without this sign the green channel came out upside down on every part
    f = lambda x: S.surf(n, x); g3 = lambda fn, x, h: np.stack([fn(x + I3[a] * h) - fn(x - I3[a] * h) for a in range(3)], -1) / (2 * h); q = p.copy()
    for _ in range(3): g = g3(f, q, .008); st = -f(q)[:, None] * g / np.maximum((g * g).sum(-1, keepdims=True), .05); ln = np.linalg.norm(st, axis=-1, keepdims=True); q = q + st * np.minimum(1, .06 / np.maximum(ln, 1e-9))
    off = np.linalg.norm(q - p, axis=1); g = unit(g3(f, q, .006)); gh = g3(lambda x: micro(n, x), q, .004); gh -= (gh * g).sum(-1, keepdims=True) * g; keep = 1 - sm((off - .05) / .05); hn = unit(g - gh); hn = np.where(((hn * n0).sum(-1) < .2)[:, None], unit(n0), hn); hn = unit(hn * keep[:, None] + unit(n0) * (1 - keep[:, None]))
    B0, N0, T0 = b0, n0, t0; M = np.stack([T0, B0, N0], -1); ts = np.linalg.solve(M, hn[..., None])[..., 0]; ts = unit(ts); ts[:, 2] = np.maximum(ts[:, 2], .15); ts = unit(ts); im = np.zeros((R, R, 3), np.float32); im[..., 2] = 1; im[jj, ii] = ts; h, rk = skin54.relief(n, q) if n in SKIN else (micro(n, q), None); ro = np.full((R, R), .88 if n in SKIN else .80, np.float32); ro[jj, ii] = rk if n in SKIN else np.clip(.80 - 9 * h, .42, .90)
    m = (idx >= 0).astype(np.uint8)
    for _ in range(po.padding):      # bleed over the seams
        d = cv2.dilate(m, np.ones((3, 3), np.uint8)); ring = (d == 1) & (m == 0); c = cv2.blur(m.astype(np.float32), (3, 3)); bl = cv2.blur(im * m[..., None], (3, 3)); br = cv2.blur(ro * m, (3, 3)); im[ring] = bl[ring] / c[ring][:, None]; ro[ring] = br[ring] / c[ring]; m = d
    im = unit(cv2.GaussianBlur(im, (0, 0), .9 * R / 512)); cv2.imwrite(f'{H}/micro/{n}_n.png', ((im[::-1][..., ::-1] * .5 + .5) * 255).round().astype(np.uint8)); cv2.imwrite(f'{H}/micro/{n}_r.png', (ro[::-1] * 255).round().astype(np.uint8))      # v up: image row 0 = v 1
    out.update({n + '_P': P, n + '_N': Nc, n + '_UV': UV, n + '_F': F}); print(n, 'charts', atl.chart_count, 'fill %.2f' % (len(t) / R / R), 'moved mean %.4f max %.3f' % (off.mean(), off.max()), 'bend %.1f deg' % np.degrees(np.arccos(np.clip((hn * unit(n0)).sum(-1), -1, 1))).mean(), flush=True)
np.savez(f'{H}/bare_{L}{"_" + ONLY[0] if ONLY else ""}.npz', **out)

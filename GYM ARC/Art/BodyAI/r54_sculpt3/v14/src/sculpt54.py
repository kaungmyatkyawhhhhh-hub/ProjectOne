# r54: ONE sculpt at true proportions (stage 25), laid over the grey blocks. Unit: 5.3 = sole to neck. x = outward (right side), y = up, f = front.
# Overlap, not grooves: the upper mass meets the lower one near its own steep edge, while the lower one runs in flat underneath.
# Every other stage = that stage's block + the same masses, warped onto it and pulled toward the block by DEF (0 = plain block, 1 = full muscle).
import json, os, sys, numpy as np
from scipy.interpolate import PchipInterpolator; from scipy.ndimage import gaussian_filter1d
H = os.path.dirname(os.path.abspath(__file__)); U = 5.3; BJ = json.load(open(f'{H}/blocks.json'))
class Block:
    def __init__(s, G, n):
        P = np.array(sorted(BJ[str(G)][n]), float); P[:, :5] *= U; y = P[:, 0]; keep = np.r_[True, np.diff(y) > 1e-6]; P = P[keep]; s.y0, s.y1, s.ys = P[0, 0], P[-1, 0], P[:, 0]; yy = np.linspace(s.y0, s.y1, 801); w = np.clip(np.minimum(yy - s.y0, s.y1 - yy) / .30, 0, 1); w = w * w * (3 - 2 * w); s.f = [(lambda v: PchipInterpolator(yy, v * (1 - w) + gaussian_filter1d(v, .11 / (yy[1] - yy[0]), mode='nearest') * w))(PchipInterpolator(P[:, 0], P[:, i])(yy)) for i in range(1, 6)]      # rounded between the rows: plain rows left a faint crease across thigh and forearm
    def at(s, y): y = np.clip(y, s.y0, s.y1); return [g(y) for g in s.f]
    def __call__(s, q, k=1.0): cx, cf, rx, rf, p = s.at(q[..., 1]); rx, rf = rx * k, rf * k; e = ((np.abs((q[..., 0] - cx) / rx) ** p + np.abs((q[..., 2] - cf) / rf) ** p) ** (1 / p) - 1) * np.minimum(rx, rf); return np.maximum(e, np.maximum(q[..., 1] - s.y1, s.y0 - q[..., 1]) - (0 if k == 1 else .60))
def hand_section():      # convex outline of the stock right hand cut at the wrist joint, stock units from the joint, (outward, front)
    from scipy.spatial import ConvexHull; z = np.load(f'{H}/stock_Hand.npz'); V = z['V'] * (.7508, .9878, .7687) - (-.055, .1289, 0); F = z['F']; E = np.unique(np.sort(np.r_[F[:, :2], F[:, 1:], F[:, ::2]], 1), axis=0); P = []
    for y in (0, .03): a, b = V[E[:, 0]], V[E[:, 1]]; m = (a[:, 1] - y) * (b[:, 1] - y) < 0; p = a[m] + (b[m] - a[m]) * ((y - a[m, 1]) / (b[m, 1] - a[m, 1]))[:, None]; P.append(np.c_[p[:, 0], -p[:, 2]])
    return np.unique(np.round(ConvexHull(np.concatenate(P)).equations, 5), axis=0)
sys.path.insert(0, H); import curve; HAND = hand_section(); HK = curve.hs(25) / 4.264 * U; HC = np.array(BJ['25']['UpperArm'][-1][1:3]) * U
def foot_section():      # convex outline of the stock right foot at its top rim, stock units from the ankle joint, (outward, front)
    from scipy.spatial import ConvexHull; V = np.load(f'{H}/stock_Foot.npz')['V']; V = V[V[:, 1] > .46] * (.7983, .4665, 1.1959) - (0, .0018, .0960); return np.unique(np.round(ConvexHull(np.c_[V[:, 0], -V[:, 2]]).equations, 5), axis=0)
FOOT = foot_section(); FK = curve.fs(25) / 4.264 * U; FC = np.array(BJ['25']['LowerLeg'][-1][1:3]) * U; FT = BJ['25']['LowerLeg'][-1][0] * U + (.4665 / 2 - .0018) * FK
def smin(a, b, k): h = np.clip(.5 + .5 * (a - b) / k, 0, 1); return a * (1 - h) + b * h - k * h * (1 - h)
exec(open(f'{H}/chart.py', encoding='utf-8').read())
class Wrap:     # surface coordinates of a block: way round (half girth = 1), height, distance off the surface
    def __init__(s, b, yr, end=.9999):
        s.b = b; s.end = end; cx, cf, rx, rf, p = b.at(yr); t = np.linspace(-np.pi, np.pi, 2881); c, z = np.sin(t), np.cos(t); r = (np.abs(c) ** p + np.abs(z) ** p) ** (-1 / p); x, f = rx * r * c, rf * r * z; l = np.r_[0, np.cumsum(np.hypot(np.diff(x), np.diff(f)))]; s.HP = l[-1] / 2; s.t, s.l = t, (l - l[1440]) / s.HP
    def __call__(s, q):
        cx, cf, rx, rf, p = s.b.at(q[..., 1]); return np.interp(np.arctan2((q[..., 0] - cx) / rx, (q[..., 2] - cf) / rf), s.t, s.l), q[..., 1], s.b(q, s.end)      # limbs never k = 1: its flat end cut switched every muscle off right at the joint (a ridge on bent knees); the torso keeps it, its top is a real surface
class Tile:
    def __init__(s, HP, v): s.HP = HP; s.s0, s.y0, s.pk, an, s.a, s.w, s.tp, s.p = v[:8]; s.tl = v[8] if len(v) > 8 else 0; s.c, s.k = np.cos(np.radians(an)), np.sin(np.radians(an))
    def __call__(s, S, y, e):
        ds = ((S - s.s0 + 1) % 2 - 1) * s.HP; dy = s.y0 - y; u = (dy * s.c + ds * s.k) / s.a; v = (ds * s.c - dy * s.k) / s.w; v = v / (1 + s.tp * np.clip(u, -1, 1)); return ((np.abs(u) ** s.p + np.abs(v) ** s.p + np.abs((e - s.pk - s.tl * (y - s.y0) + DEEP) / DEEP) ** s.p) ** (1 / s.p) - 1) * min(s.w, DEEP)
PART = dict(UpperTorso=(TORSO, 'Torso', 4.4), UpperArm=(UPPERARM, 'UpperArm', 4.4), LowerArm=(LOWERARM, 'LowerArm', 3.6), UpperLeg=(UPPERLEG, 'UpperLeg', 2.6), LowerLeg=(LOWERLEG, 'LowerLeg', 1.2)); BK, WR, TL = {}, {}, {}
for n, (ch, b, yr) in PART.items():
    BK[n] = B = Block(25, b); w = WR[n] = Wrap(B, yr, 1.0 if n == 'UpperTorso' else .9999); TL[n] = {k: (kk, [Tile(w.HP, v) for v in vs]) for k, (kk, vs) in ch.items()}
def masses(n, q):       # one field per muscle (its heads flow together)
    c = WR[n](q); o = []
    for kk, ts in TL[n].values():
        e = ts[0](*c)
        for t in ts[1:]: e = smin(e, t(*c), kk)
        o.append(e)
    return o
def field(n, q):
    e = BK[n](q, CORE[n])
    for m in masses(n, q): e = smin(e, m, KOP.get(n, KO))
    return e + WOB * wob(q)      # a slight unevenness, like a hand-shaped mass
WOB = .014; wob = lambda q: np.sin(4.7 * q[..., 0] + 2.1 * q[..., 1] + .6) * np.sin(3.9 * q[..., 1] - 1.7 * q[..., 2] + 1.9) + .6 * np.sin(6.3 * q[..., 2] + 3.1 * q[..., 0] - 1.2) * np.sin(5.6 * q[..., 1] + 2.3 * q[..., 0] + .4)
ENDS_ = dict(UpperArm=(.42, 0), LowerArm=(0, .34), UpperLeg=(0, .14), LowerLeg=(0, .64), UpperTorso=(0, 0))      # hidden round ends (bottom, top): a bent elbow or knee stays full
def surf(n, q):
    B, (lo, hi) = BK[n], ENDS_[n]; y = q[..., 1]
    if not lo and not hi: return surf0(n, q)
    qc = q.copy(); qc[..., 1] = np.clip(y, B.y0 if lo else -9, B.y1 if hi else 99); e = surf0(n, qc); hi, pw, dn = (lambda g_: (.41 - .01 * g_, 2.0 + g_, .14 * (1 - g_)))(np.exp(-((WR[n](qc)[0] - .42) / .42) ** 2)) if n == 'LowerArm' else (hi, 2.8 if n == 'LowerLeg' else 2, 0); t = np.maximum((B.y0 - y) / lo if lo else -1, (y - B.y1 + dn) / hi if np.any(hi) else -1); _, _, rx, rf, _ = B.at(qc[..., 1])
    if n in ('UpperArm', 'LowerArm', 'LowerLeg'): f_ = np.clip(t / dict(UpperArm=.85, LowerArm=.85, LowerLeg=.9)[n], 0, 1); f_ = f_ * f_ * (3 - 2 * f_); e = e * (1 - f_) + B(qc, .999) * f_      # past the joint the muscles fade out: a bent elbow shows one plain round end
    return np.maximum(e + (1 - np.clip(1 - np.clip(t, 0, 1) ** pw, 0, 1) ** (1 / pw)) * np.minimum(rx, rf) * .95 + dict(UpperArm=.03, LowerArm=0).get(n, 0) * np.clip(t / .30, 0, 1), (t - 1) * .3)
def surf0(n, q):     # finished surface at stage 25, blended into the block at the wrist and ankle rings
    if n == 'UpperTorso': q = q.copy(); q[..., 0] = np.abs(q[..., 0])
    e = field(n, q); y = q[..., 1]; B = BK[n]
    if n == 'LowerArm': t = np.clip((y - B.y0 - .16) / .46, 0, 1); t = t * t * (3 - 2 * t); e = smin(e, B(q, .999) + .08 * t, .13 - .08 * t)      # toward the wrist the ground between the muscles rises: their tails sink into it as tendons, no dark pits
    if n in ('LowerArm', 'LowerLeg'): t = np.clip((y - B.y0 - (.02 if n == 'LowerArm' else .24)) / (.36 if n == 'LowerArm' else .50), 0, 1); t = t * t * (3 - 2 * t); e = B(q, .999) * (1 - t) + e * t
    if n == 'LowerLeg':      # the same at the ankle: the shin ends on the stock foot's own top outline, then dives inside it at a clear angle
        x, z = (q[..., 0] - FC[0]) / FK, (q[..., 2] - FC[1]) / FK; d = np.full(x.shape, -9.)
        for a, b, c in FOOT: d = np.maximum(d, a * x + b * z + c)
        h = y - FT; t = np.clip(1 - (h - .04) / .46, 0, 1); t = t * t * (3 - 2 * t); e = e * (1 - t) + (d * FK - np.interp(h, (-.12, -.05, 0, .06, .20, .50), (-.07, -.035, .012, .024, .05, .11))) * t
    if n == 'LowerArm':      # the skin takes the stock hand's OWN outline at the wrist (its real section, not a rounded square): just inside it at the joint, just outside it above
        x, z = (q[..., 0] - HC[0]) / HK, (q[..., 2] - HC[1]) / HK; d = np.full(x.shape, -9.)
        for a, b, c in HAND: d = np.maximum(d, a * x + b * z + c)
        h = y - B.y0; t = np.clip(1 - (h - .05) / .50, 0, 1); t = t * t * (3 - 2 * t); e = e * (1 - t) + (d * HK - np.interp(h, (0, .07, .25, .60), (-.025, .014, .05, .10))) * t
    if n == 'UpperLeg': t = np.clip((y - B.y0 - .02) / .38, 0, 1); t = t * t * (3 - 2 * t); e = (B(q, .999) - .02) * (1 - t) + e * t; t = np.clip((y - B.y1 + .60) / .30, 0, 1); t = t * t * (3 - 2 * t); e = e * (1 - t) + smin(e, B(q, .995), .03) * t; t = np.clip((y - B.y1 + .34) / .34, 0, 1); t = .60 * t * t * (3 - 2 * t); e = e * (1 - t) + B(q, .999) * t      # one smooth ring at the shorts hem; the tops fill out to the block, so the legs meet under the band
    if n == 'UpperArm':      # round shoulder cap, highest over the middle of the arm
        cx, cf, rx, rf, _ = B.at(np.full_like(y, .868 * U)); h = np.maximum(y - .868 * U, 0) / (.155 * U); co = ((np.abs((q[..., 0] - cx) / rx) ** 2.3 + np.abs((q[..., 2] - cf) / rf) ** 2.3 + (np.maximum(y - .868 * U, 0) / (.147 * U)) ** 2.3) ** (1 / 2.3) - 1) * .58 + .22 - .32 * np.clip((y - .868 * U) / .36, 0, 1); e = np.where(y > .868 * U, smin(e, co, .12), e); w_ = np.clip((4.86 - y) / .56, 0, 1); w_ = .45 + .25 * w_ * w_ * (3 - 2 * w_); h = np.maximum(y - .868 * U, 0) / (.154 * U); g_ = ((np.abs((q[..., 0] - cx) / (rx + w_)) ** 3.0 + np.abs((q[..., 2] - cf) / (rf + w_)) ** 3.0 + h ** 3.0) ** (1 / 3.0) - 1) * .66; e = -smin(-e, -g_, .10); t = np.clip((4.14 - y) / .26, 0, 1); e = e + .065 * t * t * (3 - 2 * t)      # slimmer just above the elbow, so the forearm's top edge crosses it cleanly
    elif n == 'UpperTorso': sm = lambda t: (lambda t: t * t * (3 - 2 * t))(np.clip(t, 0, 1)); bk = sm((.40 - q[..., 2]) / .45); t = sm((3.21 + .27 * bk - y) / (.07 + .22 * bk)); e = np.maximum(e * (1 - t) + B(q, .999) * t, y - B.y1)      # the shirt runs on, slimmer, down inside the shorts
    return e      # the other ends run on past the joint; mesh() cuts them with a plane
def taubin(v, f, fix, it=3):
    from scipy.sparse import coo_matrix
    i, j = np.r_[f[:, 0], f[:, 1], f[:, 2]], np.r_[f[:, 1], f[:, 2], f[:, 0]]; A = coo_matrix((np.ones(2 * len(i)), (np.r_[i, j], np.r_[j, i])), shape=(len(v),) * 2).tocsr(); A.data[:] = 1; d = np.asarray(A.sum(1)).ravel()[:, None]
    for _ in range(it):
        for l in (.5, -.53): v = np.where(fix[:, None], v, v + l * (A @ v / d - v))
    return v
def cut(v, f, y0, up):      # clean plane cut at a joint, closed with a flat fan
    import trimesh; m = trimesh.intersections.slice_mesh_plane(trimesh.Trimesh(v, f, process=False), (0, up, 0), (0, y0, 0), cap=False); m = trimesh.Trimesh(m.vertices, m.faces, process=True); v, f = np.asarray(m.vertices), np.asarray(m.faces)
    d = np.r_[f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]; S = {(a, b) for a, b in d.tolist()}; B = [(a, b) for a, b in S if (b, a) not in S and abs(v[a, 1] - y0) < 2e-3 and abs(v[b, 1] - y0) < 2e-3]
    if not B: print('no ring at', y0, 'open edges', sum((b, a) not in S for a, b in S), 'y', v[:, 1].min(), v[:, 1].max()); return v, f
    c = v[[a for a, _ in B]].mean(0); return np.r_[v, [c]], np.r_[f, [(b, a, len(v)) for a, b in B]]
def mesh(n, s=.032):
    from skimage.measure import marching_cubes
    b = BK[n]; ys = np.linspace(b.y0, b.y1, 40); cx, cf, rx, rf, _ = b.at(ys); m = .72; x0, x1, f0, f1 = (cx - rx).min() - m, (cx + rx).max() + m, (cf - rf).min() - m, (cf + rf).max() + m
    ax = [np.arange(a, c + s, s) for a, c in ((x0, x1), (b.y0 - .14 - ENDS_[n][0], b.y1 + .14 + ENDS_[n][1] * (1.8 if n == 'LowerArm' else 1)), (f0, f1))]; g = np.stack(np.meshgrid(*ax, indexing='ij'), -1); e = surf(n, g).astype(np.float32); e[:, 0] = e[:, -1] = 1; v, f, _, _ = marching_cubes(e, 0); v = v * s + [a[0] for a in ax]
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    _, c = connected_components(coo_matrix((np.ones(2 * len(f)), (np.r_[f[:, 0], f[:, 1]], np.r_[f[:, 1], f[:, 2]])), shape=(len(v),) * 2), directed=False)
    if c.max(): k = c == np.bincount(c).argmax(); print(n, 'air pockets removed:', c.max()); f = f[k[f[:, 0]]]; ren = np.cumsum(k) - 1; v, f = v[k], ren[f]      # bubbles shut in between two muscles: never seen, cost triangles and tore the mesh
    v = taubin(v, f[:, ::-1], np.zeros(len(v), bool)); f = f[:, ::-1] if VOL(v, f) < 0 else f
    return cut(v, f, b.y0, 1) if not ENDS_[n][0] else (v, f)
VOL = lambda v, f: float(np.einsum('ij,ij->', v[f[:, 0]], np.cross(v[f[:, 1]], v[f[:, 2]])))
if __name__ == '__main__':
    ONLY = os.environ.get('ONLY', '').split(',') if os.environ.get('ONLY') else list(PART); o = dict(np.load(f'{H}/dense.npz')) if os.environ.get('ONLY') else {}
    for n in ONLY: v, f = mesh(n, .026 if n in ('UpperTorso', 'UpperArm') else .032); o[n + '_v'], o[n + '_f'] = v.astype(np.float32), f.astype(np.int32); w = np.ptp(v, axis=0) / U; print(n, len(f), 'width %.3f depth %.3f' % (w[0], w[2]))
    np.savez(f'{H}/dense.npz', **o)

"""The AMG front bumper: the CLS 250's skin stays above the line zc(x), everything under it is new (photos: front, front34_red, front34_white)."""
import numpy as np
from .lib import *
from .wrap import *
C = -1.2

def zc(x): return np.interp(np.abs(x), [0, .30, .41, .445, .475, .50, .53, .570, .605, .64, .70, .80, 1.0], [.462, .465, .476, .492, .526, .5375, .5375, .517, .497, .490, .489, .486, .478])
TS = [0, 6, 12, 18, 22, 26, 30, 34, 38, 42, 46, 50, 54, 58]
MID = [1.137, 1.128, 1.122, 1.128, 1.137, 1.158, 1.180, 1.194, 1.200, 1.193, 1.172, 1.140, 1.104, 1.066]     # z .36
LOW = [1.166, 1.158, 1.152, 1.156, 1.163, 1.176, 1.192, 1.205, 1.211, 1.204, 1.181, 1.146, 1.106, 1.066]     # z .235, the blade
HIG = [1.140, 1.130, 1.124, 1.127, 1.1335, 1.1485, 1.176, 1.1935, 1.203, 1.196, 1.175, 1.142, 1.106, 1.066]     # z .47
BOT = [1.150, 1.142, 1.136, 1.140, 1.147, 1.160, 1.176, 1.189, 1.195, 1.188, 1.166, 1.132, 1.093, 1.054]     # z .19

def build(paint):
    """paint: list of pieces -> (kept pieces, new parts {name: piece}, the skin)"""
    kept, cuts = [], []
    A = np.concatenate([q[0] for q in paint]); A = A[(A[:, :, 1].max(1) < -2.15) & (A[:, :, 2].min(1) > .42) & (A[:, :, 2].max(1) < .56)]; A = A[facen(A)[:, 1] < -.5]; fa = np.repeat(facen(A)[:, None], 3, 1)
    for q in paint:                                         # the lip under the grille: its own light, blurred over a few mm, instead of the old broken one
        V = q[0].reshape(-1, 3); k = np.flatnonzero((V[:, 1] < -2.2) & (V[:, 2] > .44) & (V[:, 2] < .53) & (np.abs(V[:, 0]) < .45) & (q[1].reshape(-1, 3)[:, 1] < -.5))
        if not len(k): continue
        u, ix = np.unique(np.round(V[k], 5), axis=0, return_inverse=True); o = np.array([[a, 0, b] for a in (-.015, 0, .015) for b in (-.007, -.0035, 0, .0035, .007)]); _, m = cast(A, (u[:, None] * [1, 0, 1] + [0, -3, 0] + o).reshape(-1, 3), [[0, 1., 0]], fa); m = unit(np.nan_to_num(m).reshape(len(u), -1, 3).sum(1)); g = np.abs(m[:, 1]) > .5
        N = q[1].reshape(-1, 3).copy(); w = g[ix.ravel()]; N[k[w]] = m[ix.ravel()][w]; q[1] = N.reshape(-1, 3, 3)
    for q in paint:
        k = q[0][:, :, 1].max(1) < -1.5; k |= (q[0][:, :, 1].min(1) < -1.79); k &= q[0][:, :, 1].max(1) < -1.2; rest = [a[~k] for a in q]; a, c = clip([b[k] for b in q], lambda p: p[:, 2] - zc(p[:, 0])); kept.append(join(rest, a)); cuts.append(c)
    base = Skin(C, False, None); P = np.concatenate([q[0] for q in paint]); N = np.concatenate([q[1] for q in paint]); k = P[:, :, 1].max(1) < -1.5; P, N = P[k], N[k]
    p, t, r = cut_curve(np.concatenate(cuts), base, 58, P); print("front cut", len(p), "points, angle", np.degrees(t[[0, -1]]).round(2), "largest gap", np.degrees(np.diff(t)).max().round(2))
    print("line .56-.67:", [tuple(v.round(4)) + (round(float(q), 4),) for v, q in zip(p, r) if .56 < v[0] < .67]); LINE = np.concatenate([(p * [-1, 1, 1])[::-1], p])      # both halves of the old skin end exactly on this line
    for q in kept:
        V = q[0].reshape(-1, 3).copy(); k = np.flatnonzero((np.abs(V[:, 2] - zc(V[:, 0])) < 2e-4) & (V[:, 1] < -1.6) & (np.abs(V[:, 0]) < p[:, 0].max() + .002))
        if not len(k): continue
        a, d = LINE[:-1], np.diff(LINE, axis=0); f = np.clip(((V[k][:, None] - a) * d).sum(2) / np.maximum((d * d).sum(1), 1e-12), 0, 1); c = a + f[:, :, None] * d; e = np.linalg.norm(c - V[k][:, None], axis=2); j = e.argmin(1); m = e.min(1); w = m < .005; V[k[w]] = c[np.arange(len(k)), j][w]; q[0] = V.reshape(-1, 3, 3)
        print("old skin set on the cut line:", w.sum(), "of", len(k), "corners, moved up to (mm)", (m[w].max() * 1000).round(2))
    if t[0] > 1e-3: p = np.concatenate([[[0, C - r[0], zc(0)]], p]); t = np.r_[0, t]; r = np.r_[r[0], r]
    # between the old skin above the cut and the AMG table under it: the least-bent surface that touches both without a kink
    low = table(TS, [.47, .36, .235, .19, .15], [HIG, MID, LOW, BOT, BOT]); H = .004; g = np.arange(-8, 58.3 * np.pi / 180 * K / H + 1) * H / K; zs = np.arange(.376, .564, H); T2, Z2 = np.meshgrid(g, zs); zt = np.interp(np.abs(g), t, p[:, 2])
    zl = np.minimum(zt - .055, .442); up = (Z2 >= zt - 1e-6) & (Z2 <= zt + .0125); dn = Z2 <= zl; d = np.stack([np.sin(T2[up]), -np.cos(T2[up]), 0 * T2[up]], 1); R = low(np.abs(T2), np.minimum(Z2, .47)); old = np.full(R.shape, np.nan); old[up] = 3 - cast(P, np.stack([3 * d[:, 0], C + 3 * d[:, 1], Z2[up]], 1), -d)
    rc = np.interp(np.abs(g), t, r)[None]; old[np.abs(old - rc) > .011] = np.nan; good = np.isfinite(old); R = np.where(good, old, R); F = fair(R, good | dn, good | dn | ((Z2 < zt) & (Z2 > zl))); ok = good | dn | (Z2 < zt)
    for i in range(1, len(zs)): F[i] = np.where(ok[i], F[i], 2 * F[i - 1] - F[i - 2])
    look = cubic(F, g[0], g[1] - g[0], zs[0], H); off = r - look(t, p[:, 2]); print("old skin found", good.sum(), "of", up.sum(), "largest step at the cut (mm)", (np.abs(off).max() * 1000).round(2), "at x z", p[np.abs(off).argmax()].round(3))
    def rad(th, z):
        th = np.abs(th); z = np.asarray(z, float); dz = z - np.interp(th, t, p[:, 2]); return np.where(z > .384, look(th, np.minimum(z, .555)) + np.interp(th, t, off) * np.exp(-np.abs(dz) / .010), low(th, np.minimum(z, .47)))
    sk = Skin(C, False, rad); top = np.stack([t * K, p[:, 2]], 1)
    # outlines in x, z (metres), left side
    arch = np.array([[56.3, .47], [55, .42], [54.25, .38], [53.75, .34], [53.3, .30], [53, .26], [52.6, .22], [52.2, .19]]); arch[:, 0] *= np.pi / 180 * K; arch = arch[arch[:, 1] < top[-1, 1] - .008]; arch[:, 0] += (top[-1, 0] - .0040 - arch[0, 0]) * np.linspace(1, 0, len(arch)); arch = dense(arch, .012, False)
    bottom = dense(sk.xz([[.80, .186], [.70, .196], [.592, .204]]), .012, False); bottom[0] = arch[-1]; bottom = bottom[1:]
    side = round_poly([[.592, .204], [.482, .424], [0, .404]], [0, .035, 0], 7); cen = dense(sk.xz(side), .012, False)
    drl = np.array([[.556, .386], [.869, .4115], [.870, .390], [.562, .361]])                                    # the light strip above the side intake
    hole = dense(sk.xz(round_poly([[.553, .388], [.872, .4145], [.858, .30], [.838, .275], [.668, .236], [.640, .243]], [.006, .008, .02, .02, .02, .02], 5)), .011)
    mid = np.stack([np.zeros(3), np.linspace(cen[-1, 1], top[0, 1], 5)[1:-1]], 1); outer = np.concatenate([top, arch, bottom[:-1], cen, mid]); outer = outer[np.r_[True, np.linalg.norm(np.diff(outer, axis=0), axis=1) > 1e-5]]
    def nfix(v, P3, N3):                                    # at the cut the light runs on from the old skin
        dz = np.interp(v[:, 0], top[:, 0], top[:, 1]) - v[:, 1]; k = np.flatnonzero(dz < .022); q = P3[k]; dd = q - [0, C, 0]; dd[:, 2] = 0; dd = unit(dd); _, m = cast(P, q + dd * .3 + [0, 0, .0015], -dd, N); w = (1 - ss(dz[k], 0, .022))[:, None] * (np.linalg.norm(m, axis=1, keepdims=True) > .5) * ss((m * N3[k]).sum(1, keepdims=True), .95, .985); N3 = N3.copy(); N3[k] = unit(N3[k] * (1 - w) + m * w); return N3
    new = {}; skin = panel(sk, outer, [hole], (.012, .010), nfix)
    e = [edge(sk, hole, True, .005, .010, flip=-1), edge(sk, cen, False, .006, .012, flip=1), edge(sk, np.concatenate([arch[-1:], bottom]), False, .006, .03, flip=1), edge(sk, np.concatenate([top[-1:], arch]), False, .004, .022, flip=1, back=[-1, 0, 0])]
    def wall(line, closed, rad, a, b, flip):                    # behind the painted rim the opening goes on in black
        q = edge(sk, line, closed, rad - .0002, b, seg=2, flip=flip); m = q[0].mean(1); d = np.linalg.norm(q[0] - np.roll(q[0], 1, 1), axis=2).max(1); k = d > .02; return [x[k] for x in q]
    new["dark"] = both(join(wall(hole, True, .005, 0, .075, -1), wall(cen, False, .006, 0, .095, 1)))
    print("dark walls", len(new["dark"][0]), new["dark"][0].reshape(-1, 3).min(0).round(3), new["dark"][0].reshape(-1, 3).max(0).round(3)); new["skin"] = both(join(skin, *e)); return kept, new, sk, dict(drl=drl, hole=hole, cen=cen)

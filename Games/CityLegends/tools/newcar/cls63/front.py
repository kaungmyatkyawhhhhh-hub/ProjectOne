"""The AMG front bumper: the CLS 250's skin stays above the line zc(x), everything under it is new (photos: front, front34_red, front34_white)."""
import numpy as np
from .lib import *
from .wrap import *
C = -1.2

def zc(x): return np.interp(np.abs(x), [0, .30, .42, .465, .53, .58, .68, .80, 1.0], [.462, .465, .477, .499, .501, .495, .493, .487, .478])
TS = [0, 6, 12, 18, 22, 26, 30, 34, 38, 42, 46, 50, 54, 58]
MID = [1.137, 1.128, 1.122, 1.128, 1.137, 1.158, 1.180, 1.194, 1.200, 1.193, 1.172, 1.140, 1.104, 1.066]     # z .36
LOW = [1.166, 1.158, 1.152, 1.156, 1.163, 1.176, 1.192, 1.205, 1.211, 1.204, 1.181, 1.146, 1.106, 1.066]     # z .235, the blade
HIG = [1.140, 1.130, 1.124, 1.128, 1.133, 1.150, 1.183, 1.196, 1.203, 1.196, 1.175, 1.142, 1.106, 1.066]     # z .47
BOT = [1.150, 1.142, 1.136, 1.140, 1.147, 1.160, 1.176, 1.189, 1.195, 1.188, 1.166, 1.132, 1.093, 1.054]     # z .19

def build(paint):
    """paint: list of pieces -> (kept pieces, new parts {name: piece}, the skin)"""
    kept, cuts = [], []
    for q in paint:
        k = q[0][:, :, 1].max(1) < -1.5; k |= (q[0][:, :, 1].min(1) < -1.79); k &= q[0][:, :, 1].max(1) < -1.2; rest = [a[~k] for a in q]; a, c = clip([b[k] for b in q], lambda p: p[:, 2] - zc(p[:, 0])); kept.append(join(rest, a)); cuts.append(c)
    base = Skin(C, False, None); P = np.concatenate([q[0] for q in paint]); N = np.concatenate([q[1] for q in paint]); k = P[:, :, 1].max(1) < -1.5; P, N = P[k], N[k]
    p, t, r = cut_curve(np.concatenate(cuts), base, 58); print("front cut", len(p), "points, angle", np.degrees(t[[0, -1]]).round(2), "largest gap", np.degrees(np.diff(t)).max().round(2))
    if t[0] > 1e-3: p = np.concatenate([[[0, C - r[0], zc(0)]], p]); t = np.r_[0, t]; r = np.r_[r[0], r]
    # how the old skin leans just above the cut
    g = np.radians(np.arange(0, 57.01, .5)); d = np.stack([np.sin(g), -np.cos(g), 0 * g], 1); z0 = np.interp(g, t, p[:, 2]); O = np.array([0, C, 0]) + 3 * d
    a, b = (cast(P, O + np.outer(z0 + h, [0, 0, 1]), -d) for h in (.002, .014)); sl = np.clip(np.nan_to_num((a - b) / .012), -.1, .35); sl = np.convolve(np.pad(sl, 4, "edge"), np.ones(9) / 9, "valid")
    g2 = np.radians(np.arange(0, 58.01, .25)); rs = np.interp(g2, t, r); w = np.exp(-.5 * (np.arange(-24, 25) * .25 / 2.2) ** 2); rs = np.convolve(np.concatenate([rs[24:0:-1], rs, 2 * rs[-1] - rs[-2:-26:-1]]), w / w.sum(), "valid")      # the same line without its sharp steps
    low = table(TS, [.47, .36, .235, .19, .15], [HIG, MID, LOW, BOT, BOT])
    def rad(th, z):
        th = np.abs(th); zz = np.interp(th, t, p[:, 2]); dz = z - zz; q = ss(-dz, 0, .035); up = np.interp(th, t, r) * (1 - q) + np.interp(th, g2, rs) * q + np.interp(th, g, sl) * np.maximum(dz, -.05); f = ss(-dz, .012, .135); return up * (1 - f) + low(th, np.minimum(z, .47)) * f
    sk = Skin(C, False, rad); top = np.stack([t * K, p[:, 2]], 1)
    # outlines in x, z (metres), left side
    arch = np.array([[56.3, .47], [55, .42], [54.25, .38], [53.75, .34], [53.3, .30], [53, .26], [52.6, .22], [52.2, .19]]); arch[:, 0] *= np.pi / 180 * K; arch = arch[arch[:, 1] < top[-1, 1] - .008]; arch = dense(arch, .012, False)
    bottom = dense(sk.xz([[.80, .186], [.70, .196], [.592, .204]]), .012, False); bottom[0] = arch[-1]; bottom = bottom[1:]
    side = round_poly([[.592, .204], [.482, .424], [0, .404]], [0, .035, 0], 7); cen = dense(sk.xz(side), .012, False)
    drl = np.array([[.556, .386], [.892, .414], [.893, .392], [.562, .361]])                                    # the light strip above the side intake
    hole = dense(sk.xz(round_poly([[.553, .388], [.895, .417], [.884, .30], [.862, .280], [.668, .236], [.640, .243]], [.006, .008, .02, .02, .02, .02], 5)), .011)
    outer = np.concatenate([top, arch, bottom[:-1], cen]); outer = outer[np.r_[True, np.linalg.norm(np.diff(outer, axis=0), axis=1) > 1e-5]]
    def nfix(v, P3, N3):                                    # at the cut the light runs on from the old skin
        dz = np.interp(v[:, 0], top[:, 0], top[:, 1]) - v[:, 1]; k = np.flatnonzero(dz < .022); q = P3[k]; dd = q - [0, C, 0]; dd[:, 2] = 0; dd = unit(dd); _, m = cast(P, q + dd * .3 + [0, 0, .0015], -dd, N); w = (1 - ss(dz[k], 0, .022))[:, None] * (np.linalg.norm(m, axis=1, keepdims=True) > .5) * ((m * N3[k]).sum(1, keepdims=True) > .75); N3 = N3.copy(); N3[k] = unit(N3[k] * (1 - w) + m * w); return N3
    new = {}; skin = panel(sk, outer, [hole], (.012, .010), nfix)
    e = [edge(sk, hole, True, .005, .010, flip=1), edge(sk, cen, False, .006, .012, flip=-1), edge(sk, np.concatenate([arch[-1:], bottom]), False, .006, .03, flip=-1), edge(sk, np.concatenate([top[-1:], arch]), False, .004, .022, flip=-1, back=[-1, 0, 0])]
    def wall(line, closed, rad, a, b, flip):                    # behind the painted rim the opening goes on in black
        q = edge(sk, line, closed, rad - .0002, b, seg=2, flip=flip); m = q[0].mean(1); d = np.linalg.norm(q[0] - np.roll(q[0], 1, 1), axis=2).max(1); k = d > .02; return [x[k] for x in q]
    new["dark"] = both(join(wall(hole, True, .005, 0, .075, 1), wall(cen, False, .006, 0, .095, -1)))
    new["skin"] = both(join(skin, *e)); return kept, new, sk, dict(drl=drl, hole=hole, cen=cen)

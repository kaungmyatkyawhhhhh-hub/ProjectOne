# skin54.py : the fine relief of bare skin (arms and lower legs). relief(n, q) -> (height, roughness), body units. micro54.py calls it; nothing here paints darkness.
# Three sizes: cords (a belly splits into 2-3 heads, reads at game distance), fibres (cuts that enter from both ends of a muscle and die out before the crown, so it never looks like wood grain), fine threads.
# Then veins (a tree: trunk, branches, twigs), tendons, joint creases, pores. All places are chart places: s = way round (0 front, + outside, 1 back), y = height, so the masses under them may still move.
import numpy as np, numba as nb, sculpt54 as S
sm = lambda t: (lambda t: t * t * (3 - 2 * t))(np.clip(t, 0, 1))
def hsh(j, k): v = np.sin(j * 127.1 + k * 311.7) * 43758.5453; return v - np.floor(v)
def low(x, y, k): return (np.sin(1.7 * x + 2.3 * y + k) + np.sin(-2.9 * x + 1.1 * y + 2.1 * k) + np.sin(3.7 * x + 3.1 * y - 1.3 * k)) / 3
# muscle: cord depth, cord width, fibre depth, fibre width, how far the lines gather with the outline at the ends (0 straight, 1 fully), lean (fibres run slanting into the tendon)
F_ = dict(delt=(.032, .34, .0095, .150, .70, 0), biceps=(.021, .28, .0088, .108, .80, .05), brach=(0, .2, .0070, .096, .7, 0), triceps=(.026, .30, .0112, .118, .70, .22), tri3=(.010, .28, .0075, .108, .7, .1), tend=(0, .2, .0030, .080, .2, 0),
  brad=(.019, .25, .0090, .102, .45, .06), exr=(.014, .21, .0084, .096, .45, 0), exd=(.014, .20, .0084, .084, .45, 0), exu=(.014, .21, .0084, .096, .45, 0), flr=(.016, .24, .0084, .098, .45, -.06), flp=(.014, .21, .0084, .096, .45, 0), flu=(.014, .22, .0084, .098, .45, 0),
  calf=(.016, .36, .0070, .125, .45, .08), tib=(.012, .24, .0075, .100, .7, .05), per=(0, .2, .0050, .078, .7, 0), soleus=(.008, .22, .0048, .088, .5, 0), shin=(0, .2, .0025, .09, .4, 0))
# vein: radius at the root, radius at the tip, points (s, y). A branch starts on its trunk.
V_ = dict(
  UpperArm=[(.042, .036, [(.24, 4.62), (.17, 4.45), (.10, 4.31), (.08, 4.17), (.02, 4.03), (.02, 3.90), (-.03, 3.70)]), (.030, .014, [(.10, 4.31), (.04, 4.21), (-.04, 4.13), (-.08, 4.02), (-.16, 3.90)]), (.022, .010, [(.02, 4.03), (.08, 3.94), (.10, 3.82)])],
  LowerArm=[(.038, .034, [(.03, 4.14), (.05, 3.96), (.07, 3.80), (.085, 3.62), (.09, 3.45), (.085, 3.29), (.07, 3.11), (.055, 2.98)]), (.030, .016, [(.07, 3.80), (.04, 3.65), (.00, 3.51), (-.05, 3.38), (-.07, 3.23), (-.12, 3.08), (-.13, 2.98)]), (.026, .012, [(.085, 3.29), (.045, 3.15), (.035, 3.05), (.02, 2.98)]), (.028, .012, [(.085, 3.62), (.125, 3.47), (.15, 3.32), (.20, 3.18), (.21, 3.04)]), (.018, .008, [(-.05, 3.38), (-.10, 3.25), (-.12, 3.13)]),
    (.034, .020, [(.54, 3.98), (.57, 3.80), (.61, 3.66), (.63, 3.52), (.64, 3.38), (.66, 3.22), (.68, 3.05)]), (.024, .010, [(.64, 3.38), (.62, 3.26), (.59, 3.13), (.57, 3.01)]), (.018, .008, [(.63, 3.52), (.67, 3.41), (.685, 3.29)])],
  LowerLeg=[(.032, .034, [(-.34, 1.74), (-.38, 1.56), (-.45, 1.42), (-.46, 1.28), (-.41, 1.12), (-.40, .96), (-.34, .80), (-.34, .56)]), (.028, .011, [(-.45, 1.42), (-.51, 1.32), (-.53, 1.20), (-.60, 1.09), (-.61, .97)]), (.018, .008, [(-.41, 1.12), (-.36, 1.02), (-.35, .92), (-.30, .83)]), (.028, .012, [(.58, 1.60), (.60, 1.44), (.66, 1.32), (.66, 1.18), (.61, 1.06), (.62, .94)]), (.018, .008, [(.66, 1.32), (.72, 1.23), (.73, 1.12), (.78, 1.03)])])
# tendon cords: half width, height, points
T_ = dict(LowerArm=[(.036, .010, [(-.10, 3.14), (-.07, 2.94), (-.06, 2.62)]), (.032, .009, [(-.24, 3.12), (-.19, 2.92), (-.17, 2.62)]), (.034, .009, [(.34, 3.10), (.28, 2.90), (.26, 2.62)]), (.030, .008, [(.60, 3.04), (.62, 2.84), (.62, 2.62)]), (.030, .008, [(.74, 3.04), (.73, 2.84), (.72, 2.62)])],
  LowerLeg=[(.060, .014, [(.93, 1.00), (.95, .74), (.96, .30)]), (.060, .014, [(-.93, 1.00), (-.95, .74), (-.96, .30)])])
# joint creases: s, y, half length, bow, depth, softness
C_ = dict(LowerArm=[(-.06, 3.93, .52, .05, .006, .014), (-.03, 3.84, .36, .06, .0035, .012), (-.10, 2.90, .38, -.03, .0040, .011), (-.07, 2.82, .44, -.03, .0045, .011)],
  UpperArm=[(-.06, 3.93, .46, .04, .004, .013)], LowerLeg=[(.02, .66, .40, -.05, .0035, .013)])
# where the skin meets a plain stock part (hand, foot) all relief dies out, so the join shows no step: from, over
FD = dict(LowerArm=(2.96, .40, 9, 1), LowerLeg=(.74, .24, 1.56, .24))
E_ = dict(LowerArm=(.03, .22), LowerLeg=(.26, .30))
def curve(pts, hp, k, st=.022, wig=.006):      # a smooth, slightly winding line through the points
    p = np.array(pts, float) * [hp, 1]; p = np.r_[[2 * p[0] - p[1]], p, [2 * p[-1] - p[-2]]]; o = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]): t = np.linspace(0, 1, max(3, int(np.hypot(*(c - b)) / st)), endpoint=False)[:, None]; o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    o = np.r_[np.concatenate(o), [p[-2]]]; g = np.gradient(o, axis=0); g /= np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9); l = np.r_[0, np.cumsum(np.hypot(*np.diff(o, axis=0).T))]; w = wig * (np.sin(8.3 * l + 1.7 * k) + .6 * np.sin(19 * l + 2.9 * k)) * sm(l / .12) * sm((l[-1] - l) / .10); return o + np.c_[-g[:, 1], g[:, 0]] * w[:, None], l / l[-1]
@nb.njit(cache=True)
def tubes(X, Y, G, H):      # highest cord over each point; G: x0 y0 x1 y1 r0 r1 h0 h1
    for i in range(len(X)):
        b = 0.
        for k in range(len(G)):
            x0, y0, x1, y1, r0, r1, h0, h1 = G[k]; m = 2.0 * max(r0, r1); x, y = X[i], Y[i]
            if x < min(x0, x1) - m or x > max(x0, x1) + m or y < min(y0, y1) - m or y > max(y0, y1) + m: continue
            ex, ey = x1 - x0, y1 - y0; t = min(1., max(0., ((x - x0) * ex + (y - y0) * ey) / max(ex * ex + ey * ey, 1e-12))); d2 = (x - x0 - t * ex) ** 2 + (y - y0 - t * ey) ** 2; r = r0 + t * (r1 - r0); z = d2 / (r * r)
            if z < 4: v = (h0 + t * (h1 - h0)) * (.74 * max(0., 1 - z / 1.35) ** 1.5 + .26 * (1 - z / 4) ** 2); b = v if v > b else b      # a round cord on a low soft foot, so it lies in the skin instead of on it
        H[i] = b
def segs(c, l, r, h): n = len(c); return np.c_[c[:-1], c[1:], r[:-1], r[1:], h[:-1], h[1:]]
GV, GT = {}, {}
for n_ in ('UpperArm', 'LowerArm', 'LowerLeg'):
    hp = S.WR[n_].HP; a = []
    for k, (r0, r1, pts) in enumerate(V_.get(n_, [])): c, l = curve(pts, hp, k + len(n_)); r = r0 + (r1 - r0) * l; L_ = np.r_[0, np.cumsum(np.hypot(*np.diff(c, axis=0).T))]; a.append(segs(c, l, r * (1 + .10 * np.sin(21 * L_ + k)), .60 * r * (.86 + .22 * np.sin(6.1 * L_ + 2.3 * k)) * sm((1 - l) / .22) * (1 if any(pts[0] in q for _, _, q in V_[n_][:k]) else sm(l / .14))))
    GV[n_] = np.concatenate(a) if a else np.zeros((0, 8)); a = []
    for k, (r, h, pts) in enumerate(T_.get(n_, [])): c, l = curve(pts, hp, k, wig=.003); a.append(segs(c, l, r * (1 - .25 * l), h * sm(l / .45) + 0 * l))
    GT[n_] = np.concatenate(a) if a else np.zeros((0, 8))
def cuts(W, u, per, A, k, wd):      # tapering cuts between strands: they come in from both ends and stop at different lengths
    ph = W / per + .30 * low(1.5 * u + k, 1.2 * W, 1.9 * k); j = np.round(ph); g = ph - j; r1, r2, r3, r4 = (hsh(j, k + i * 7.3) for i in range(4)); t = np.maximum(sm((-u - .02 - .50 * r2) / .46), sm((u - .00 - .50 * r3) / .46)); t = np.maximum(t, .55 * (r4 > .74)); return -A * (.45 + .55 * r1) * t * (np.exp(-(g / (wd * (.75 + .5 * r3))) ** 2) if wd else np.cos(np.pi * g) ** 2)
def relief(n, q):
    s, y, e = S.WR[n](q); hp = S.WR[n].HP; z0 = np.zeros(s.shape); b1, b2 = z0 + 9e9, z0 + 9e9; u, c, W, k_, ga, bd, bn = z0.copy(), z0.copy(), z0.copy(), z0.copy(), z0 + 1, z0 + 9, z0 + 9; Pm = [z0.copy() for _ in range(6)]; k = 0
    for name, (kk, ts) in S.TL[n].items():
        fp = F_.get(name, (0, .2, 0, .1, 0, 0))
        for T in ts:
            k += 1; v = T(s, y, e); m = v < b1; b2 = np.where(m, b1, np.minimum(b2, v)); b1 = np.where(m, v, b1); ds = ((s - T.s0 + 1) % 2 - 1) * T.HP; dy = T.y0 - y; u_ = (dy * T.c + ds * T.k) / T.a; w_ = (ds * T.c - dy * T.k) / T.w / (1 + T.tp * np.clip(u_, -1, 1)); fw = 1 - fp[4] * (1 - np.clip(1 - np.abs(np.clip(u_, -1, 1)) ** T.p, .02, 1) ** (1 / T.p)); c_ = w_ / fw; ga_ = fw * (1 + T.tp * np.clip(u_, -1, 1))
            u, c, W, k_, ga = np.where(m, u_, u), np.where(m, w_, c), np.where(m, c_ * T.w + fp[5] * u_ * T.a, W), np.where(m, k * 1.37, k_), np.where(m, ga_, ga); bd, bn = (np.minimum(bd, v), bn) if name == 'delt' else (bd, np.minimum(bn, v)); Pm = [np.where(m, a, b) for a, b in zip(fp, Pm)]
    side = sm((b2 - b1 - .015) / .10) * (1 - sm((np.abs(c) - .70) / .26)); side = side * (1 - sm((y - 4.98) / .22)) if n == 'UpperArm' else side; on = side * (1 - sm((np.abs(u) - .80) / .18)); pt = .62 + .38 * low(2.2 * u + k_, 2.6 * W, 1.3 * k_); gf = sm((ga - .30) / .45) * np.minimum(1, .35 + ga)      # where a belly pinches into its tendon the lines run together: they get shallower there, never a scribble
    h = cuts(W, u, Pm[1], Pm[0], k_ + 5, 0) * gf * side * (1 - sm((np.abs(u) - .88) / .14)) + (cuts(W, u, Pm[3], Pm[2], k_, .15) + cuts(W, u, .47 * Pm[3], .30 * Pm[2], k_ + 11, .20) * sm((ga - .55) / .3)) * on * pt * gf
    if n in FD: lo, l1, hi, h1 = FD[n]; h = h * sm((y - lo) / l1) * sm((hi - y) / h1)      # fibres die out before the wrist, the hem and the ankle: no pleats
    X, Y = (s * hp).ravel(), y.ravel(); tv, tt = np.zeros(X.size), np.zeros(X.size); tubes(X, Y, GV[n], tv); tubes(X, Y, GT[n], tt); tv, tt = tv.reshape(s.shape), tt.reshape(s.shape); tv = tv * sm((bd - bn - .01) / .10);      # a vein slips under the shoulder, never over it
    vm = sm(tv / .008); h = h * (1 - .8 * vm) + np.maximum(tv, tt); cr = z0.copy()
    for s0, y0, hw, bow, dp, sf in C_.get(n, []): x = ((s - s0 + 1) % 2 - 1) * hp / hw; d = y - (y0 + bow * x * x + .010 * np.sin(5 * x + 9 * y0)); f = 1 - sm((np.abs(x) - .35) / .65); cr = cr + dp * f * (.45 * np.exp(-((np.abs(d) - 2.3 * sf) / (1.4 * sf)) ** 2) - np.exp(-(d / sf) ** 2))
    a, b, d = q[..., 0] * 150, q[..., 1] * 150, q[..., 2] * 150; po = np.sin(a + .7 * b + 1.3 * np.sin(.61 * d + .33 * b)) * np.sin(.9 * d - .5 * b + 1.1 * np.sin(.57 * a)) * np.sin(b * 1.05 + .4 * a - .3 * d); h = h + cr - .0005 * sm((po - .10) / .5) * (1 - vm)
    o_, w_ = E_.get(n, (-9, 1)); f = sm((y - S.BK[n].y0 - o_) / w_); h, cr = h * f, cr * f
    bel = (1 - sm((np.abs(u) - .15) / .75)) * (1 - sm((np.abs(c) - .15) / .70)); ro = .885 - .045 * bel - 1.2 * np.clip(h, -.02, .02) + .02 * low(3 * s * hp, 3 * y, 1) - 3 * np.minimum(cr, 0); return h, np.clip(ro, .80, .95)      # matte skin (owner: no gloss): the bellies a touch smoother than the grooves

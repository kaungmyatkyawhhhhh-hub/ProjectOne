# cuff.py : a clean, regular ankle end for the shin (23 Dec). In the game the shin's rim lay within .007 stud of the stock foot's wall, finer than the mesh can hold, so the two wove in and out (a ragged line).
# Cut the shin a little above the foot, then build plain rings: down to a straight edge .014 stud outside the foot's wall and .035 stud below its flat top, then a plug inside the foot for a bent ankle.
# One triangle list for every stage (sw_stage, 23 Dec): the cut, the ring order and the zip are worked out ONCE, on stage 25, and replayed. Before, each stage cut its own shin, so the shared uv layout did not fit it.
CUFF = {}
from scipy.spatial import ConvexHull as CH_
_v = np.load(f'{H}/stock_Foot.npz')['V']; _v = _v[_v[:, 1] > .46] * (.7983, .4665, 1.1959) - (0, .0018, .0960); FOOT_ = CH_(np.c_[_v[:, 0], -_v[:, 2]]).equations      # the stock foot's own outline at its flat top, stock studs from the ankle joint (outward, front)
def cuff(V, F, FN, bg, G):
    if not CUFF:      # the cut height as a share of the shin block: the warp is linear in height, so the same share crosses the same edges at the same point on every stage
        b = Block(25, 'LowerLeg'); V0 = C0['LowerLeg_V']; CUFF['r'] = ((.2333 * fs(25) + .055) * U / 4.264) / (b.y1 - b.y0); cuff(warp('LowerLeg', V0, b, lin(DD, 25) * young('LowerLeg', V0, 25)), F, FN, b, 25)
    st = U / 4.264; fk = fs(G); top = bg.y0 + .2333 * fk * st; yc = bg.y0 + CUFF['r'] * (bg.y1 - bg.y0); yb = top - .035 * st; nv = list(V); key = {}; T, N = [], []
    def mid(a, b, na, nb):
        t = (yc - V[a, 1]) / (V[b, 1] - V[a, 1]); k = (min(a, b), max(a, b))
        if k not in key: key[k] = len(nv); p = V[a] + (V[b] - V[a]) * t; p[1] = yc; nv.append(p)
        return key[k], na + (nb - na) * t
    up = CUFF.setdefault('up', V[:, 1] > yc)
    for f, n in zip(F, FN):
        q = []
        for i in range(3):
            a, b = f[i], f[(i + 1) % 3]
            if up[a]: q.append((a, n[i]))
            if up[a] != up[b]: q.append(mid(a, b, n[i], n[(i + 1) % 3]))
        for i in range(1, len(q) - 1): T.append([q[0][0], q[i][0], q[i + 1][0]]); N.append([q[0][1], q[i][1], q[i + 1][1]])
    nv = np.array(nv); T = np.array(T); N = unit(np.array(N)); nxt = {}; E = {(a, b) for t in T for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0]))}
    for a, b in E:
        if (b, a) not in E: assert a not in nxt; nxt[a] = b
    loop = [CUFF.setdefault('start', next(iter(nxt)))]
    while nxt[loop[-1]] != loop[0]: loop.append(nxt[loop[-1]])
    assert len(loop) == len(nxt), 'more than one ring at the ankle'; loop = np.array(loop); n = len(loop); va = np.zeros_like(nv); np.add.at(va, T, N); nb = unit(va[loop])
    M = 24; cx, cf, rx, rf, p = bg.at(yc); ang = lambda v: np.arctan2((v[:, 2] - cf) / rf, (v[:, 0] - cx) / rx); lo = np.unwrap(ang(nv[loop])); sg = np.sign(lo[-1] - lo[0]); th = lo[0] + sg * np.arange(M) * 2 * np.pi / M; d = np.c_[np.cos(th), np.sin(th)]; c0 = bg.at(bg.y0); X0, Z0 = c0[0], c0[1]; rows = []; rn = []
    for y, gr, kk in ((yb, .016, 1), (yb, -.020 * fk, 1), (bg.y0, 0, .82)):
        de = d @ FOOT_[:, :2].T; q_ = np.where(de > 1e-6, (gr - FOOT_[:, 2] * fk * kk) / np.maximum(de, 1e-6), 9e9); u = d * q_.min(1)[:, None]; rows.append(np.c_[X0 + st * u[:, 0], np.full(M, y), Z0 + st * u[:, 1]]); g = (FOOT_[:, :2][None] * np.exp(-(q_ - q_.min(1)[:, None]) / .02)[..., None]).sum(1); rn.append(unit(np.c_[g[:, 0], np.zeros(M), g[:, 1]]))
    b = len(nv); nv = np.vstack([nv] + rows); R = [np.arange(M) + b + i * M for i in range(3)]; dn = np.array([0., -1, 0]); T, N = list(T), list(N); i = j = 0; lw = np.r_[lo, lo[0] + sg * 2 * np.pi]; tw = np.r_[th, th[0] + sg * 2 * np.pi]; zp = CUFF.get('zip'); z_ = []
    while i < n or j < M:      # zip the cut's own ring to the plain one, round by angle
        A, B = loop[i % n], R[0][j % M]
        z_.append(zp[len(z_)] if zp else j == M or (i < n and sg * lw[i + 1] <= sg * tw[j + 1]))
        if z_[-1]: k = (i + 1) % n; T.append([loop[k], A, B]); N.append([nb[k], nb[i % n], rn[0][j % M]]); i += 1
        else: k = (j + 1) % M; T.append([A, B, R[0][k]]); N.append([nb[i % n], rn[0][j % M], rn[0][k]]); j += 1
    CUFF['zip'] = z_
    for A, B, na, nb_ in ((R[0], R[1], [dn] * M, [dn] * M), (R[1], R[2], rn[1], rn[2])):
        for j in range(M): k = (j + 1) % M; T += [[A[k], A[j], B[j]], [A[k], B[j], B[k]]]; N += [[na[k], na[j], nb_[j]], [na[k], nb_[j], nb_[k]]]
    for j in range(1, M - 1): T.append([R[2][j + 1], R[2][j], R[2][0]]); N.append([dn] * 3)
    T = np.array(T); u, inv = np.unique(T, return_inverse=True); return nv[u], inv.reshape(-1, 3), np.array(N, float)

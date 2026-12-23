# put the mesh's edges exactly on the creases between masses (feature-aligned): snap near vertices, split the edges that still cross
def surf(n, g):     # the finished surface of a part (what marching cubes meshed)
    parts, (y0, y1), *_ = CUT[n]; e = field(parts, g); y = g[..., 1]
    if n == "UpperArm": e = smax(e, dome(g), .14) + .016 * np.clip((1.436 - y) / .027, 0, 1)      # shoulder dome
    if n == "UpperTorso": e = np.maximum(e, np.abs(g[..., 0]) - 1.36); e = e + (.10 - .03 * min(d, 1) + .22 * max(d - .9, 0)) * np.clip((.76 + .06 * min(max((d - .85) / .2, 0), 1) - y) / .24, 0, 1) ** 1.5      # flat armhole; vest hem tucks under the waistband
    if n == "LowerArm": e = e + .014 * np.clip((y - 1.436) / .03, 0, 1)      # elbow rim tucked inside the upper arm
    if n == "UpperLeg":      # the outer line slopes from under the waistband into the quad, blended so it curves
        t, k = THI_T - y, min(d / .5, 1); cut = (1.03 + .75 * np.clip(t / .45, 0, 1) ** .6) * (1 - k) + (.96 - .08 * THI_F + (.60 + .08 * THI_F) * np.clip(t / (.62 + THI_U * .7), 0, 1.6) ** (.8 + .1 * THI_F)) * k; e = smax(e, (g[..., 0] - cut) * .85, .02 + .30 * k)
    if n == "LowerLeg": e = np.maximum(e, np.hypot(g[..., 0] - .524, g[..., 2] + .12) - (.30 + .9 * np.clip((-1.130 - y) / .10, 0, 9)))      # knee end hidden in the shorts
    return e
def crisp(n, V, F):
    parts, (y0, y1), *_ = CUT[n]; V = V.copy(); F = F.copy(); I3 = np.eye(3); h = .004
    EV = lambda q: np.stack([p(q) for p in parts])
    def lockm(V): L = (np.abs(V[:, 1] - y0) < .004) | (np.abs(V[:, 1] - y1) < .004); return L | (V[:, 0] < .002) | (V[:, 0] > 1.352) if n == "UpperTorso" else L
    def to_crease(P, i, j):      # slide to: on the surface and exactly between masses i and j
        P = P.copy(); r = np.arange(len(P))
        for _ in range(6):
            fs = lambda q: np.stack([surf(n, q), (lambda E: E[i, r] - E[j, r])(EV(q))], 1); R = fs(P); Jm = np.stack([(fs(P + I3[a] * h) - fs(P - I3[a] * h)) / (2 * h) for a in range(3)], 2); A = Jm @ Jm.transpose(0, 2, 1) + 1e-6 * np.eye(2); st = -(Jm.transpose(0, 2, 1) @ np.linalg.solve(A, R[:, :, None]))[:, :, 0]; l = np.linalg.norm(st, axis=1, keepdims=True); P = P + st * np.minimum(1, .03 / np.maximum(l, 1e-9)); P[:, 1] = np.clip(P[:, 1], y0, y1)
        return P
    fnorm = lambda V, F: np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); lab = EV(V).argmin(0); lock = lockm(V); never = lock.copy()
    for rnd in range(3):         # 1 snap vertices that sit close to a crease
        e = np.unique(np.sort(np.vstack([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1), axis=0); a, b = e.T; x = (lab[a] >= 0) & (lab[b] >= 0) & (lab[a] != lab[b]); a, b = a[x], b[x]
        if not len(a): break
        E = EV(V); r = np.arange(len(a)); ga = E[lab[b], a] - E[lab[a], a]; gb = E[lab[a], b] - E[lab[b], b]; t = ga / np.maximum(ga + gb, 1e-9); L = np.linalg.norm(V[a] - V[b], axis=1); best = {}
        for k in range(len(a)):
            for v, o, tt in ((a[k], b[k], t[k]), (b[k], a[k], 1 - t[k])):
                if not never[v] and tt < .38 and (v not in best or tt < best[v][0]): best[v] = (tt, lab[v], lab[o], L[k])
        if not best: break
        vs = np.array(list(best)); i = np.array([best[v][1] for v in vs]); j = np.array([best[v][2] for v in vs]); Ls = np.array([best[v][3] for v in vs]); P = to_crease(V[vs], i, j); ok = (np.linalg.norm(P - V[vs], axis=1) < .45 * Ls) & (np.abs(surf(n, P)) < .004); never[vs[~ok]] = True; V2 = V.copy(); V2[vs[ok]] = P[ok]; N0 = fnorm(V, F)
        for _ in range(8):
            N1 = fnorm(V2, F); c = np.einsum("ij,ij->i", N0, N1) / np.maximum(np.linalg.norm(N0, axis=1) * np.linalg.norm(N1, axis=1), 1e-12); bad = (c < .35) | (np.linalg.norm(N1, axis=1) < 6e-5) & (np.linalg.norm(N0, axis=1) > 6e-5); w = np.unique(F[bad]); w = w[(V2[w] != V[w]).any(1)]
            if not len(w): break
            V2[w] = V[w]; never[w] = True
        mv = (V2 != V).any(1); lab[mv] = -1; never[mv] = True; V = V2
    e = np.unique(np.sort(np.vstack([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1), axis=0); a, b = e.T; x = (lab[a] >= 0) & (lab[b] >= 0) & (lab[a] != lab[b]); a, b = a[x], b[x]        # 2 split the rest at the crease
    if len(a):
        lo, hi = np.zeros(len(a)), np.ones(len(a)); r = np.arange(len(a))
        for _ in range(18): t = (lo + hi) / 2; E = EV(V[a] + (V[b] - V[a]) * t[:, None]); s = E[lab[a], r] < E[lab[b], r]; lo = np.where(s, t, lo); hi = np.where(s, hi, t)
        t = np.clip((lo + hi) / 2, .12, .88); M0 = V[a] + (V[b] - V[a]) * t[:, None]; P = to_crease(M0, lab[a], lab[b]); L = np.linalg.norm(V[a] - V[b], axis=1); keep = (np.linalg.norm(P - M0, axis=1) < .30 * L) & (np.abs(surf(n, P)) < .004) & ~(lock[a] & lock[b]); P = np.where(keep[:, None], P, M0); mid = {(int(p), int(q)): len(V) + k for k, (p, q) in enumerate(zip(a, b))}; V = np.vstack([V, P]); lab = np.r_[lab, np.full(len(P), -1)]; G = []
        for f in F:
            m = [mid.get((min(f[k], f[(k + 1) % 3]), max(f[k], f[(k + 1) % 3]))) for k in range(3)]; c = [k for k in range(3) if m[k] is not None]
            if not c: G.append(list(f))
            elif len(c) == 1: k = c[0]; p, q, s = f[k], f[(k + 1) % 3], f[(k + 2) % 3]; G += [[p, m[k], s], [m[k], q, s]]
            elif len(c) == 3: G += [[f[0], m[0], m[2]], [f[1], m[1], m[0]], [f[2], m[2], m[1]], [m[0], m[1], m[2]]]
            else:
                k = ({0, 1, 2} - set(c)).pop(); p, q, s = f[k], f[(k + 1) % 3], f[(k + 2) % 3]; mq, ms = m[(k + 1) % 3], m[(k + 2) % 3]; G += [[s, ms, mq]] + ([[p, q, mq], [p, mq, ms]] if np.linalg.norm(V[p] - V[mq]) < np.linalg.norm(V[q] - V[ms]) else [[p, q, ms], [q, mq, ms]])
        F = np.array(G)
    ow = np.full(len(F), -1); l = lab[F]
    for k in range(3): ow = np.where((ow < 0) & (l[:, k] >= 0), l[:, k], ow)
    un = ow < 0; ow[un] = EV(V[F[un]].mean(1)).argmin(0) if un.any() else ow[un]
    # 3 flip an edge that still jumps over a crease corner
    return V, F, ow
def mirror(V, F, ow):     # x >= 0 half -> whole torso, seam welded on x = 0
    V = V.copy(); V[np.abs(V[:, 0]) < .012, 0] = 0; s = V[:, 0] == 0
    for _ in range(20):      # an edge on the seam that already has two faces in this half would fold over itself: weld its two points
        k = ~s[F].all(1); e = np.sort(np.r_[F[k][:, [0, 1]], F[k][:, [1, 2]], F[k][:, [2, 0]]], axis=1); e = e[s[e].all(1)]; u, c = np.unique(e, axis=0, return_counts=True); u = u[c > 1]
        if not len(u): break
        F = F.copy(); F[F == u[0, 1]] = u[0, 0]; k = (F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 2] != F[:, 0]); F, ow = F[k], ow[k]
    j = np.unique(F); r = np.full(len(V), -1); r[j] = np.arange(len(j)); V, s, F = V[j], s[j], r[F]; idx = np.where(s, np.arange(len(V)), len(V) + np.cumsum(~s) - 1); W2 = np.vstack([V, V[~s] * [-1, 1, 1]]); F2 = idx[F][:, ::-1]; k = ~s[F].all(1); return W2, np.vstack([F[k], F2[k]]), np.r_[ow[k], ow[k]]

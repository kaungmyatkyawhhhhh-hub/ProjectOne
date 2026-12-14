# GYM ARC growth stages GS0-GS25 (v9). GS25 = the approved final giant (build_paintover_v8.py, its eggs are read
# from that file), GS0 = the exact default R15 Blocky (T-pose). Every stage, in ABSOLUTE studs:
#   * skeleton/proportions lerp t = gs/25 from Blocky landmarks to the giant's (giant frame x 0.832 so its head is
#     the Blocky head size: height 5.18 -> 9.17 studs),
#   * each giant muscle egg is mapped onto that skeleton (region warp: trunk / legs / arms) and INFLATES from nothing:
#     signed distance + (1 - g_i) * size, g_i = g(gs) * SIZE[muscle stat] (uneven training -> per-stat sizes json),
#   * the Blocky boxes stay as the core underneath (GS0 = only boxes); head/hands/feet = separate pieces (json).
# v10 = v9 split into R15 pieces in the Roblox rest pose (arms hanging). Body (trunk+legs) and the right arm are two
# fields; each piece = field cut by half-spaces (closed caps, ~0.06 stud overlap so no seam shows); the arm is meshed
# in T-pose, painted, then turned down about the shoulder and mirrored for the left. Writes sdf/r15/gsXX_<Part>.obj,
# _<Part>.npy (paint) and gsXX.json (joints, hand transform, pieces). Usage: python sdf/build_stages_r15.py "0,1,..,25" 
import sys, json, numpy as np
from scipy import ndimage, sparse
from skimage import measure

STAGES = [int(x) for x in (sys.argv[1] if len(sys.argv) > 1 else '0,2,5,8,11,14,17,20,23,25').split(',')]
SIZE = json.load(open(sys.argv[2])) if len(sys.argv) > 2 else {}
GS = 0.832                                   # giant frame -> studs (giant head 1.42 tall = Blocky head 1.18)

# ---- read the giant's eggs from v8 ----
SRC = open('sdf/build_paintover_v8.py', encoding='utf-8').read()
EGGS = []
def egg(name, ids, c, h, p=2.3, k=0.035, r=(0, 0, 0), mirror=True, tp=None):
    EGGS.append(dict(name=name, ids=ids, c=c, h=h, p=p, k=k, r=r, mirror=mirror, tp=tp))
exec(SRC[SRC.index('# ---- cores'):SRC.index("print('grid'")])
exec(SRC[SRC.index('def rot(r):'):SRC.index('def egg(')])          # rot() and sdist()
ARM = ('Delt', 'Biceps', 'Brachialis', 'Triceps', 'UpperArmCore', 'Brachioradialis', 'Forearm', 'Wrist')
LEG = ('ThighCore', 'Vastus', 'RectusFem', 'Adductor', 'BicepsFemoris', 'Semitend', 'Knee', 'Shin', 'Gastroc',
       'Tibialis', 'Peroneus', 'Ankle')
def region(nm):
    return 'leg' if nm.startswith(LEG) else 'arm' if nm.startswith(ARM) else 'trunk'   # BicepsFemoris = leg

# ---- giant -> Blocky warp (giant frame in, Blocky studs out) ----
ZP = np.array([(0, 0), (.55, .312), (2.5, 1.4), (3.1, 2.0), (4.9, 2.4), (7.7, 3.3), (9.4, 4.055), (11.02, 5.18)]).T
TZ = [3.1, 4.5, 5.5, 6.5, 7.7, 8.8, 9.4, 10.0]
THX = [1.8, 1.85, 1.45, 1.6, 1.95, 2.0, 1.6, 1.0]           # giant trunk half width per height
THY = [1.2, 1.2, 1.05, 1.2, 1.6, 1.5, 1.2, .8]              # giant trunk half depth
XP = np.array([(2.0, .97), (4.2, 2.02), (4.95, 2.65), (6.06, 2.97)]).T   # Blocky arm = 2 studs incl. hand
def zmap(z): return np.interp(z, ZP[0], ZP[1])
def xmap(x):
    s0 = (XP[1, 1] - XP[1, 0]) / (XP[0, 1] - XP[0, 0])
    return np.where(x < XP[0, 0], XP[1, 0] + (x - XP[0, 0]) * s0, np.interp(x, XP[0], XP[1]))
def to_blocky(P, reg):
    x, y, z = P
    if reg == 'trunk':
        return np.array([x * .97 / np.interp(z, TZ, THX), y * .5 / np.interp(z, TZ, THY), zmap(z)])
    if reg == 'leg':
        return np.array([np.sign(x) * (.5 + (abs(x) - 1.22) * .5 / 1.12), y * .49 / 1.05, zmap(z)])
    return np.array([np.sign(x) * xmap(abs(x)), y * .5 / .9, 3.5 + (z - 7.75) * .5])


def stage_map(P, reg, t):
    return (1 - t) * to_blocky(P, reg) + t * GS * np.asarray(P, float)
def stage_jac(P, reg, t, e=1e-3):
    J = np.zeros(3)
    for a in range(3):
        d = np.zeros(3); d[a] = e
        J[a] = abs(stage_map(P + d, reg, t)[a] - stage_map(P - d, reg, t)[a]) / (2 * e)
    return J
def zst(z, t): return (1 - t) * zmap(z) + t * GS * z
def xst_arm(x, t): return (1 - t) * xmap(x) + t * GS * x




def taubin(v, f, n=4):
    e = np.vstack([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]); N = len(v)
    W = sparse.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(N, N)).tocsr(); W = ((W + W.T) > 0).astype(float)
    deg = np.asarray(W.sum(1)).ravel(); deg[deg == 0] = 1
    for _ in range(n):
        for c in (.45, -.47): v = v + c * (W @ v / deg[:, None] - v)
    return v, W, deg


def build(gs):
    t = gs / 25; g = 1 - (1 - t) ** 1.6
    H_total = zst(11.02, t); sc = H_total / 11.02; u = sc / GS
    VOX = .02 + .005 * t
    masses = []
    for E in EGGS:
        for side in ((1, -1) if E['mirror'] else (1,)):
            C = np.array(E['c'], float) * [side, 1, 1]; H = np.array(E['h'], float)
            r = E['r']; R = rot((r[0], -r[1], -r[2]) if side < 0 else r)
            reg = region(E['name'])
            if reg == 'arm' and side < 0: continue                 # one arm (right, +x), mirrored later
            Cs = stage_map(C, reg, t); J = stage_jac(C, reg, t)
            if reg == 'trunk': A = np.array([0, 0, Cs[2]])
            elif reg == 'leg': A = np.array([np.sign(Cs[0]) * ((1 - t) * .5 + t * GS * 1.22), 0, Cs[2]])
            else: A = np.array([Cs[0], 0, (1 - t) * 3.5 + t * GS * 7.75])
            Hs = np.array([H[a] * np.linalg.norm(J * R[a]) for a in range(3)])
            gi = float(np.clip(g * np.mean([SIZE.get(i, 1.0) for i in E['ids']]), 0, 1.3))
            if gi <= 0.01: continue
            masses.append((reg == 'arm', E['name'], E['ids'], Cs, Hs, E['p'], R, E['tp'], side, E['k'] * float(J.mean()), gi, A))
    z0, z1 = zst(3.3, t), zst(9.35, t)
    lx = (1 - t) * .5 + t * GS * 1.22; l0, l1 = zst(.3, t), zst(3.4, t)
    a0, a1 = xst_arm(2.0, t), xst_arm(4.95, t); az = (1 - t) * 3.5 + t * GS * 7.75
    boxes = {False: [((0, 0, (z0 + z1) / 2), (.97 * (1 + .15 * t), .5 * (1 + .6 * t), (z1 - z0) / 2))]
             + [((s * lx, 0, (l0 + l1) / 2), (.5 * (1 + .3 * t), .49 * (1 + .2 * t), (l1 - l0) / 2)) for s in (1, -1)],
             True: [(((a0 + a1) / 2, 0, az), ((a1 - a0) / 2, .5 * (1 + .2 * t), .5 * (1 + .2 * t)))]}

    def make_field(isarm):
        ms = [m for m in masses if m[0] == isarm]; bx = boxes[isarm]
        pts = [m[3] for m in ms] + [np.array(b[0], float) for b in bx]
        ext = [m[4].max() * 1.6 for m in ms] + [max(b[1]) for b in bx]
        lo = np.min([p - e for p, e in zip(pts, ext)], 0) - .1; hi = np.max([p + e for p, e in zip(pts, ext)], 0) + .1
        if not isarm: lo[2] = max(lo[2], zst(.28, t))
        BOUND = np.stack([lo, hi], 1)
        nx, ny, nz = [int(round((b[1] - b[0]) / VOX)) + 1 for b in BOUND]
        gx, gy, gz = [BOUND[i, 0] + np.arange(n) * VOX for i, n in enumerate((nx, ny, nz))]
        FIELD = np.full((nx, ny, nz), 1.0, np.float32)

        def union(C, ext, dfun, k):
            lo_, hi_ = C - ext - k - 2 * VOX, C + ext + k + 2 * VOX
            sl = [slice(*np.clip(np.searchsorted(gg, [l, u_]), 0, len(gg))) for gg, l, u_ in zip((gx, gy, gz), lo_, hi_)]
            X, Y, Z = np.meshgrid(gx[sl[0]] - C[0], gy[sl[1]] - C[1], gz[sl[2]] - C[2], indexing='ij')
            d = dfun(X, Y, Z).astype(np.float32); f = FIELD[sl[0], sl[1], sl[2]]
            hh = np.clip(0.5 + 0.5 * (f - d) / k, 0, 1)
            FIELD[sl[0], sl[1], sl[2]] = f * (1 - hh) + d * hh - k * hh * (1 - hh)
        for C, B in bx:
            C = np.array(C, float); B = np.array(B, float)
            union(C, B, lambda X, Y, Z, B=B: ((np.abs(X / B[0]) ** 8 + np.abs(Y / B[1]) ** 8 + np.abs(Z / B[2]) ** 8) ** (1 / 8) - 1) * B.min(),
                  .02 + .1 * t)
        MASSES = []
        for _, nm, ids, C, Hs, p, R, tp, side, k, gi, A in ms:
            q = min(gi, 1)
            C = C + (1 - q) * .55 * (A - C)
            Hg = Hs * (.6 + .4 * q) * max(gi, 1) ** (1 / 3)
            delta = (1 - q) ** 2 * Hg.min() * .9
            k = k + (1 - q) * .35 * sc
            MASSES.append((C, Hg, p, R, tp, side))
            e_ = np.abs(R.T) @ (Hg * (1 + (abs(tp[2]) if tp else 0)))
            union(C, e_, lambda X, Y, Z, C=C, Hg=Hg, p=p, R=R, tp=tp, side=side, delta=delta:
                  sdist(np.einsum('ij,jxyz->ixyz', R, np.stack([X, Y, Z])), Hg, p, tp, side) + delta, max(k, .01))
        return ndimage.gaussian_filter(FIELD, 0.6), BOUND, (gx, gy, gz), MASSES

    def paint(v, f, F, BOUND, MASSES):
        n = len(v); v, W, deg = v, None, None
        e = np.vstack([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]])
        W = sparse.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)).tocsr(); W = ((W + W.T) > 0).astype(float)
        deg = np.asarray(W.sum(1)).ravel(); deg[deg == 0] = 1
        fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
        vn = np.zeros_like(v)
        for j in range(3): np.add.at(vn, f[:, j], fn)
        vn /= np.linalg.norm(vn, axis=1, keepdims=True) + 1e-9
        cav = np.zeros(n); x = v.copy()
        for it in range(24):
            x = W @ x / deg[:, None]
            if it in (3, 9, 23): cav += np.einsum('ij,ij->i', x - v, vn) * (1.0 if it == 3 else .6 if it == 9 else .35)
        cav = np.clip(cav / (0.03 * sc / GS), 0, 1) ** 1.2
        if MASSES:
            dm = np.stack([sdist(((v - C) @ R.T).T, H, p, tp, sd) for C, H, p, R, tp, sd in MASSES], 1)
            if dm.shape[1] == 1: dm = np.hstack([dm, dm + 9])
        else: dm = np.full((n, 2), 9.0)
        ds = np.sort(dm, 1); owner = np.argmin(dm, 1)
        belly = np.clip(-ds[:, 0] / (.25 * u), 0, 1)
        fib = np.zeros(n)
        for i, (C, H, p, R, tp, sd) in enumerate(MASSES):
            m = owner == i
            if not m.any(): continue
            L = (v[m] - C) @ R.T; al = int(np.argmax(H)); sh = [a for a in range(3) if a != al]
            fib[m] = (.5 + .5 * np.sin((L[:, sh[0]] + .6 * L[:, sh[1]]) / (.11 * u) * np.pi)) ** 4
        skin = np.array([.62, .19, .060]); lite = np.array([.80, .32, .12]); dark = np.array([.10, .022, .007])
        col = skin[None] + (lite - skin)[None] * (.55 * belly[:, None])
        col = col * (1 - .32 * g * fib[:, None] * np.clip(belly * 1.8, 0, 1)[:, None])
        touch = np.clip(1 - ds[:, 1] / (.3 * u), 0, 1); wide = np.clip(1 - (ds[:, 1] - ds[:, 0]) / (.33 * u), 0, 1) ** 1.6
        def field_at(P): return ndimage.map_coordinates(F, ((P - BOUND[:, 0]) / VOX).T, order=1, mode='nearest')
        occ = np.zeros(n)
        for dstep, wgt in ((.08, 1.0), (.18, .7), (.32, .45), (.5, .3)):
            dstep *= u; occ += wgt * np.clip(.78 * dstep - field_at(v + vn * dstep), 0, None) / dstep
        occ = np.clip(occ / .7, 0, 1)
        kk = np.clip(np.maximum.reduce([occ ** .9, .6 * wide * touch, cav]), 0, 1)[:, None] * .88
        return np.clip(col * (1 - kk) + dark[None] * kk, 0, 1).astype(np.float32)

    def cut(F, BOUND, grid, clip):
        gx, gy, gz = grid
        X, Y, Z = np.meshgrid(gx, gy, gz, indexing='ij')
        G = np.maximum(F, clip(X, Y, Z)).astype(np.float32)
        inside = np.argwhere(G < 0)
        if len(inside) == 0: return None, None
        lo = np.maximum(inside.min(0) - 2, 0); hi = np.minimum(inside.max(0) + 3, G.shape)
        Gs = G[lo[0]:hi[0], lo[1]:hi[1], lo[2]:hi[2]]
        v, f, _, _ = measure.marching_cubes(Gs, 0.0, spacing=(VOX, VOX, VOX))
        v = v + BOUND[:, 0] + lo * VOX
        v, _, _ = taubin(v, f)
        return v, f

    ov = .06 * u; zW = zst(4.9, t); zH = zst(3.1, t); zK = zst(2.45, t); xe = xst_arm(4.2, t)
    tag = f'gs{gs:02d}'; out = {}
    Fb, Bb, gb, Mb = make_field(False)
    body_parts = {
        'UpperTorso': lambda X, Y, Z: (zW - ov) - Z,
        'LowerTorso': lambda X, Y, Z: np.maximum(Z - (zW + ov), (zH - ov) - Z),
        'UpperLegP': lambda X, Y, Z: np.maximum.reduce([Z - (zH + ov), (zK - ov) - Z, -X]),
        'UpperLegN': lambda X, Y, Z: np.maximum.reduce([Z - (zH + ov), (zK - ov) - Z, X]),
        'LowerLegP': lambda X, Y, Z: np.maximum(Z - (zK + ov), -X),
        'LowerLegN': lambda X, Y, Z: np.maximum(Z - (zK + ov), X)}
    for nm, clip in body_parts.items():
        v, f = cut(Fb, Bb, gb, clip)
        out[nm] = (v, f, paint(v, f, Fb, Bb, Mb))
    # briefs: same cuts on the briefs field (only pieces that have some)
    gx, gy, gz = gb; X, Y, Zg = np.meshgrid(gx, gy, gz, indexing='ij')
    waist = zst(5.0, t) - .1 * u * np.clip(-Y, 0, None) + .05 * u * np.clip(Y, 0, None)
    leg = zst(3.1, t) - .25 * (1 - t) + .42 * np.abs(X) * (.6 + .4 * t) + .1 * u * np.clip(Y, 0, None)
    BR = np.maximum.reduce([Fb - .05 * u, Zg - waist, leg - Zg]).astype(np.float32); del X, Y, Zg
    for nm in ('UpperTorso', 'LowerTorso', 'UpperLegP', 'UpperLegN'):
        v, f = cut(BR, Bb, gb, body_parts[nm])
        if v is not None and len(f) > 50: out[nm + '_briefs'] = (v, f, None)
    # arm (right, +x) in T-pose -> hanging
    Fa, Ba, ga, Ma = make_field(True)
    arm_raw = {'UpperArmP': lambda X, Y, Z: X - (xe + ov), 'LowerArmP': lambda X, Y, Z: (xe - ov) - X}
    al = np.radians(14 * t)                                   # giants hang a little out (lats), Blocky straight down
    Rm = np.array([[np.sin(al), 0, np.cos(al)], [0, 1, 0], [-np.cos(al), 0, np.sin(al)]])   # +x -> down/out
    Q = np.array([a0, 0, az])
    arm = {nm: cut(Fa, Ba, ga, clip) for nm, clip in arm_raw.items()}
    arm = {nm: (v, f, paint(v, f, Fa, Ba, Ma)) for nm, (v, f) in arm.items()}
    rv = {nm: (a[0] - Q) @ Rm.T + Q for nm, a in arm.items()}
    vb = out['UpperTorso'][0]; atop = max(r[:, 2].max() for r in rv.values()); ain = rv['UpperArmP'][:, 0].min()
    dx = 1.0 - ain if gs == 0 else .0
    for _ in range(4):
        # arm top = the torso's own shoulder line where the arm meets it (delt caps a little above it on giants)
        sh = vb[vb[:, 0] > ain + dx - .15 * u]
        dz = (1 - t) * (z1 - .03) + t * ((sh[:, 2].max() if len(sh) else z1) + .12 * u) - atop   # GS0 = Blocky 4.0
        ua = rv['UpperArmP'] + [dx, 0, dz]
        zlo, zhi = ua[:, 2].min(), ua[:, 2].max(); need = -9
        for zb in np.linspace(zlo + .15 * (zhi - zlo), zlo + .6 * (zhi - zlo), 8):
            bm = vb[np.abs(vb[:, 2] - zb) < VOX * 2]; am = ua[np.abs(ua[:, 2] - zb) < VOX * 2]
            if len(bm) and len(am): need = max(need, bm[:, 0].max() + (.01 + .04 * t) - am[:, 0].min())
        dx = (1.0 - ain) if gs == 0 else dx + need
    T = np.array([dx, 0, dz])
    for nm, (v, f, c) in arm.items(): out[nm] = ((v - Q) @ Rm.T + Q + T, f, c)
    for nm in ('UpperArmP', 'LowerArmP'):
        v, f, c = out[nm]; out[nm.replace('P', 'N')] = (v * [-1, 1, 1], f[:, ::-1].copy(), c)
    os.makedirs('sdf/r15', exist_ok=True)
    tris = 0
    for nm, (v, f, c) in out.items():
        with open(f'sdf/r15/{tag}_{nm}.obj', 'w') as fo:
            fo.write(''.join(f'v {a:.4f} {b:.4f} {c_:.4f}\n' for a, b, c_ in v))
            fo.write(''.join(f'f {a} {c_} {b}\n' for a, b, c_ in f + 1))
        if c is not None: np.save(f'sdf/r15/{tag}_{nm}.npy', c)
        tris += len(f)
    def tr(p): return ((np.asarray(p, float) - Q) @ Rm.T + Q + T).tolist()
    def lerp(a, b): return [(1 - t) * p + t * q for p, q in zip(a, b)]
    joints = {'Neck': [0, 0, z1], 'Waist': [0, 0, zW], 'HipP': [lx, 0, zH], 'KneeP': [lx, 0, zK], 'AnkleP': [lx, 0, l0],
              'ShoulderP': tr([a0 + .5 * (1 + .2 * t), 0, az]), 'ElbowP': tr([xe, 0, az]), 'WristP': tr([a1, 0, az])}
    pieces = {'head': (lerp((0, 0, 4.59), (0, -.12 * GS, 10.31 * GS)), lerp((1.159, 1.161, 1.182), (1.4 * GS, 1.4 * GS, 1.42 * GS))),
              'hand': (lerp((2.81, 0, 3.5), (5.5 * GS, 0, 7.9 * GS)), lerp((.316, 1.028, .984), (1.12 * GS, 1.0 * GS, 1.3 * GS))),
              'foot': (lerp((.5, 0, .156), (1.33 * GS, -.1 * GS, .275 * GS)), lerp((1.009, 1.001, .312), (1.82 * GS, 2.3 * GS, .55 * GS)))}
    json.dump(dict(gs=gs, t=t, g=g, height=H_total, joints=joints, pieces=pieces, arm_R=Rm.tolist(), arm_Q=Q.tolist(),
                   arm_T=T.tolist(), parts=sorted(out)), open(f'sdf/r15/{tag}.json', 'w'))
    print(tag, 'h %.2f tris %d dx %.3f dz %.3f' % (H_total, tris, dx, dz), flush=True)


import os
for s in STAGES: build(s)

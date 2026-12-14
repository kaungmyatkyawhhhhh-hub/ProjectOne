# GYM ARC growth stages GS0-GS25 (v9). GS25 = the approved final giant (build_paintover_v8.py, its eggs are read
# from that file), GS0 = the exact default R15 Blocky (T-pose). Every stage, in ABSOLUTE studs:
#   * skeleton/proportions lerp t = gs/25 from Blocky landmarks to the giant's (giant frame x 0.832 so its head is
#     the Blocky head size: height 5.18 -> 9.17 studs),
#   * each giant muscle egg is mapped onto that skeleton (region warp: trunk / legs / arms) and INFLATES from nothing:
#     signed distance + (1 - g_i) * size, g_i = g(gs) * SIZE[muscle stat] (uneven training -> per-stat sizes json),
#   * the Blocky boxes stay as the core underneath (GS0 = only boxes); head/hands/feet = separate pieces (json).
# Usage (from BodyMid): python sdf/build_stages_v9.py "0,2,5,...,25" [sizes.json]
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
    return 'arm' if nm.startswith(ARM) else 'leg' if nm.startswith(LEG) else 'trunk'

# ---- giant -> Blocky warp (giant frame in, Blocky studs out) ----
ZP = np.array([(0, 0), (.55, .312), (2.5, 1.4), (3.1, 2.0), (4.9, 2.4), (7.7, 3.3), (9.4, 4.055), (11.02, 5.18)]).T
TZ = [3.1, 4.5, 5.5, 6.5, 7.7, 8.8, 9.4, 10.0]
THX = [1.8, 1.85, 1.45, 1.6, 1.95, 2.0, 1.6, 1.0]           # giant trunk half width per height
THY = [1.2, 1.2, 1.05, 1.2, 1.6, 1.5, 1.2, .8]              # giant trunk half depth
XP = np.array([(2.0, .97), (4.2, 2.21), (4.95, 3.33), (6.06, 3.65)]).T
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


def build(gs):
    t = gs / 25; g = 1 - (1 - t) ** 1.6
    H_total = zst(11.02, t); sc = H_total / 11.02
    VOX = .02 + .005 * t
    masses = []
    for E in EGGS:
        for side in ((1, -1) if E['mirror'] else (1,)):
            C = np.array(E['c'], float) * [side, 1, 1]; H = np.array(E['h'], float)
            r = E['r']; R = rot((r[0], -r[1], -r[2]) if side < 0 else r)
            reg = region(E['name'])
            Cs = stage_map(C, reg, t); J = stage_jac(C, reg, t)
            # bone axis point under this muscle (stage space): growth rises OUT of the body, never pops on top
            if reg == 'trunk': A = np.array([0, 0, Cs[2]])
            elif reg == 'leg': A = np.array([np.sign(Cs[0]) * ((1 - t) * .5 + t * GS * 1.22), 0, Cs[2]])
            else: A = np.array([Cs[0], 0, (1 - t) * 3.5 + t * GS * 7.75])
            Hs = np.array([H[a] * np.linalg.norm(J * R[a]) for a in range(3)])  # scale each local axis
            gi = float(np.clip(g * np.mean([SIZE.get(i, 1.0) for i in E['ids']]), 0, 1.3))
            if gi <= 0.01: continue
            masses.append((E['name'], E['ids'], Cs, Hs, E['p'], R, E['tp'], side, E['k'] * float(J.mean()), gi, A))
    # Blocky core boxes on the stage skeleton (stay inside the giant at GS25)
    boxes = []
    z0, z1 = zst(3.3, t), zst(9.35, t)
    boxes.append(('Torso', (0, 0, (z0 + z1) / 2), (.97 * (1 + .15 * t), .5 * (1 + .6 * t), (z1 - z0) / 2)))
    lx = (1 - t) * .5 + t * GS * 1.22; l0, l1 = zst(.3, t), zst(3.4, t)
    for s in (1, -1):
        boxes.append(('Leg', (s * lx, 0, (l0 + l1) / 2), (.5 * (1 + .3 * t), .49 * (1 + .2 * t), (l1 - l0) / 2)))
        a0, a1 = xst_arm(2.0, t), xst_arm(4.95, t); az = (1 - t) * 3.5 + t * GS * 7.75
        boxes.append(('Arm', (s * (a0 + a1) / 2, 0, az), ((a1 - a0) / 2, .5 * (1 + .2 * t), .5 * (1 + .2 * t))))
    # grid
    pts = [m[2] for m in masses] + [np.array(b[1]) for b in boxes]
    ext = [m[3].max() * (1 + .6) for m in masses] + [max(b[2]) for b in boxes]
    lo = np.min([p - e for p, e in zip(pts, ext)], 0) - .1; hi = np.max([p + e for p, e in zip(pts, ext)], 0) + .1
    lo[2] = max(lo[2], zst(.28, t)); BOUND = np.stack([lo, hi], 1)
    nx, ny, nz = [int(round((b[1] - b[0]) / VOX)) + 1 for b in BOUND]
    gx, gy, gz = [BOUND[i, 0] + np.arange(n) * VOX for i, n in enumerate((nx, ny, nz))]
    FIELD = np.full((nx, ny, nz), 1.0, np.float32)

    def union(C, ext, dfun, k):
        lo_, hi_ = C - ext - k - 2 * VOX, C + ext + k + 2 * VOX
        sl = [slice(*np.clip(np.searchsorted(gg, [l, u]), 0, len(gg))) for gg, l, u in zip((gx, gy, gz), lo_, hi_)]
        X, Y, Z = np.meshgrid(gx[sl[0]] - C[0], gy[sl[1]] - C[1], gz[sl[2]] - C[2], indexing='ij')
        d = dfun(X, Y, Z).astype(np.float32); f = FIELD[sl[0], sl[1], sl[2]]
        hh = np.clip(0.5 + 0.5 * (f - d) / k, 0, 1)
        FIELD[sl[0], sl[1], sl[2]] = f * (1 - hh) + d * hh - k * hh * (1 - hh)
    for nm, C, B in boxes:
        C = np.array(C, float); B = np.array(B, float)
        union(C, B, lambda X, Y, Z, B=B: ((np.abs(X / B[0]) ** 8 + np.abs(Y / B[1]) ** 8 + np.abs(Z / B[2]) ** 8) ** (1 / 8) - 1) * B.min(),
              .02 + .1 * t)
    MASSES = []
    for nm, ids, C, Hs, p, R, tp, side, k, gi, A in masses:
        q = min(gi, 1)
        C = C + (1 - q) * .55 * (A - C)                       # sunk toward the bone when small
        Hg = Hs * (.6 + .4 * q) * max(gi, 1) ** (1 / 3)       # broad, shallow -> full size
        delta = (1 - q) ** 2 * Hg.min() * .9                   # emerges as a low dome
        k = k + (1 - q) * .35 * sc
        MASSES.append((nm, ids, C, Hg, p, R, tp, side))
        e_ = np.abs(R.T) @ (Hg * (1 + (abs(tp[2]) if tp else 0)))
        union(C, e_, lambda X, Y, Z, C=C, Hg=Hg, p=p, R=R, tp=tp, side=side, delta=delta:
              sdist(np.einsum('ij,jxyz->ixyz', R, np.stack([X, Y, Z])), Hg, p, tp, side) + delta, max(k, .01))
    F = ndimage.gaussian_filter(FIELD, 0.6)
    v, f, _, _ = measure.marching_cubes(F, 0.0, spacing=(VOX, VOX, VOX)); v = v + BOUND[:, 0]
    e = np.vstack([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]); n = len(v)
    W = sparse.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)).tocsr(); W = ((W + W.T) > 0).astype(float)
    deg = np.asarray(W.sum(1)).ravel(); deg[deg == 0] = 1
    for _ in range(4):
        for c in (.45, -.47): v = v + c * (W @ v / deg[:, None] - v)
    # ---- paint (same recipe as v8, distances scaled by sc) ----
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
        dm = np.stack([sdist(((v - C) @ R.T).T, H, p, tp, sd) for _, _, C, H, p, R, tp, sd in MASSES], 1)
        if dm.shape[1] == 1: dm = np.hstack([dm, dm + 9])
    else:
        dm = np.full((n, 2), 9.0)
    ds = np.sort(dm, 1); owner = np.argmin(dm, 1); u = sc / GS
    belly = np.clip(-ds[:, 0] / (.25 * u), 0, 1)
    fib = np.zeros(n)
    for i, (_, _, C, H, p, R, tp, sd) in enumerate(MASSES):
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
    col = np.clip(col * (1 - kk) + dark[None] * kk, 0, 1)
    tag = f'gs{gs:02d}'
    np.save(f'sdf/stages/{tag}_color.npy', col.astype(np.float32))
    with open(f'sdf/stages/{tag}_body.obj', 'w') as fo:
        fo.write(''.join(f'v {a:.4f} {b:.4f} {c:.4f}\n' for a, b, c in v))
        fo.write(''.join(f'f {a} {c} {b}\n' for a, b, c in f + 1))
    # briefs
    X, Y, Zg = np.meshgrid(gx, gy, gz, indexing='ij')
    waist = zst(5.0, t) - .1 * u * np.clip(-Y, 0, None) + .05 * u * np.clip(Y, 0, None)
    leg = zst(3.1, t) - .25 * (1 - t) + .42 * np.abs(X) * (.6 + .4 * t) + .1 * u * np.clip(Y, 0, None)
    BR = np.maximum.reduce([F - .05 * u, Zg - waist, leg - Zg]).astype(np.float32)
    bv, bf, _, _ = measure.marching_cubes(BR, 0.0, spacing=(VOX, VOX, VOX)); bv += BOUND[:, 0]
    with open(f'sdf/stages/{tag}_briefs.obj', 'w') as fo:
        fo.write(''.join(f'v {a:.4f} {b:.4f} {c:.4f}\n' for a, b, c in bv))
        fo.write(''.join(f'f {a} {c} {b}\n' for a, b, c in bf + 1))
    # head / hands / feet boxes (centre, size) for Blender: Blocky -> giant pieces x GS
    def lerp(a, b): return [(1 - t) * p + t * q for p, q in zip(a, b)]
    hx0, hx1 = xst_arm(4.95, t), None
    pieces = {'head': (lerp((0, 0, 4.59), (0, -.12 * GS, 10.31 * GS)), lerp((1.159, 1.161, 1.182), (1.4 * GS, 1.4 * GS, 1.42 * GS))),
              'hand': (lerp((3.49, 0, 3.5), (5.5 * GS, 0, 7.9 * GS)), lerp((.316, 1.028, .984), (1.12 * GS, 1.0 * GS, 1.3 * GS))),
              'foot': (lerp((.5, 0, .156), (1.33 * GS, -.1 * GS, .275 * GS)), lerp((1.009, 1.001, .312), (1.82 * GS, 2.3 * GS, .55 * GS)))}
    info = dict(gs=gs, t=t, g=g, height=H_total, masses=len(MASSES), verts=len(v), faces=len(f), pieces=pieces)
    json.dump(info, open(f'sdf/stages/{tag}.json', 'w'))
    print(tag, 'h %.2f g %.2f masses %d faces %d briefs %d' % (H_total, g, len(MASSES), len(f), len(bf)), flush=True)


import os
os.makedirs('sdf/stages', exist_ok=True)
for s in STAGES: build(s)

# v23: same as v22_to_r15 + a hip plug on each thigh (owner Play 16 Dec: gap between shorts and thigh when the leg swings)
# v22 (sdf/r22: Torso, ArmL/R, LegL/R, arms already hanging) -> R15 pieces in sdf/r15v22 in the v10 format
# (gsXX_<Part>.obj/.npy + gsXX.json) for blender_r15_bake.py. Cut planes at Blocky fractions of each box; each piece
# keeps a 0.06 stud overlap band past its cut so no seam opens. +x = 'P' (Roblox Left). Hands/feet come from the mesh.
import sys, json, os, numpy as np
STAGES = [int(x) for x in sys.argv[1].split(',')]
SRC, OUT = 'sdf/r26', 'sdf/r15v26'; os.makedirs(OUT, exist_ok=True)
OV = .06

def load(p):
    V, F = [], []
    for ln in open(p):
        if ln[0] == 'v': V.append(ln.split()[1:])
        elif ln[0] == 'f': F.append(ln.split()[1:])
    return np.array(V, float), np.array(F, int) - 1

def save(tag, nm, V, F, C, keep):
    f = F[keep]; used = np.unique(f); remap = -np.ones(len(V), int); remap[used] = np.arange(len(used))
    with open(f'{OUT}/{tag}_{nm}.obj', 'w') as fo:
        fo.write(''.join(f'v {a:.4f} {b:.4f} {c:.4f}\n' for a, b, c in V[used]))
        fo.write(''.join(f'f {a} {c} {b}\n' for a, b, c in remap[f] + 1))   # r22 meshes have negative volume (inside-out): flip
    np.save(f'{OUT}/{tag}_{nm}.npy', C[used].astype(np.float32))

for gs in STAGES:
    tag = f'gs{gs:02d}'; info = json.load(open(f'{SRC}/{tag}.json')); t = gs / 25
    M = {n: load(f'{SRC}/{tag}_{n}.obj') + (np.load(f'{SRC}/{tag}_{n}.npy'),) for n in ('Torso', 'ArmR', 'ArmL', 'LegR', 'LegL')}
    head_bottom = info['head'][0][2] - .59
    # box extents from the stage formula (same as build_v22)
    hz = (5.18 * (1 + .3 * t) - 1.18) / 4.0
    leg_top = 2 * hz; tor_bot = leg_top; tor_top = tor_bot + 2 * hz
    arm_top = tor_top; arm_bot = arm_top - 2 * hz
    zW = tor_bot + .2 * 2 * hz
    zK, zFt, zAn = .686 * 2 * hz, .156 * 2 * hz, .085 * 2 * hz
    zE, zWr, zSh = arm_bot + .476 * 2 * hz, arm_bot + .161 * 2 * hz, arm_bot + .751 * 2 * hz
    s = 1 + .3 * t
    J = {'Neck': [0, 0, tor_top + .0328 * s], 'Waist': [0, 0, zW]}
    parts = []; PLUG = {}
    V, F, C = M['Torso']; cz = V[F].mean(1)[:, 2]
    save(tag, 'UpperTorso', V, F, C, cz > zW - OV); save(tag, 'LowerTorso', V, F, C, cz < zW + OV); parts += ['UpperTorso', 'LowerTorso']
    for side, (an, ln) in (('P', ('ArmR', 'LegR')), ('N', ('ArmL', 'LegL'))):
        V, F, C = M[an]; cz = V[F].mean(1)[:, 2]; ax = float(np.median(V[:, 0][np.abs(V[:, 2] - zE) < .2]))
        ax = (V[:, 0].min() + V[:, 0].max()) / 2 if not np.isfinite(ax) else ax
        save(tag, 'UpperArm' + side, V, F, C, cz > zE - OV)
        save(tag, 'LowerArm' + side, V, F, C, (cz < zE + OV) & (cz > zWr - OV))
        save(tag, 'Hand' + side, V, F, C, cz < zWr + OV)
        cxA = (V[:, 0].min() + V[:, 0].max()) / 2
        V, F, C = M[ln]; cz = V[F].mean(1)[:, 2]; lx = (V[:, 0].min() + V[:, 0].max()) / 2
        # hip plug: the thigh's top 0.4 studs copied, raised 0.45 into the shorts and narrowed to a cone (hidden at rest)
        top = V[:, 2].max(); sel = cz > top - .4; f2 = F[sel]; u2 = np.unique(f2)
        rm = -np.ones(len(V), int); rm[u2] = np.arange(len(u2)) + len(V)
        P2 = V[u2].copy(); ctr = np.array([lx, (V[:, 1].min() + V[:, 1].max()) / 2])
        fr = np.clip((P2[:, 2] - (top - .4)) / .4, 0, 1); k = .85 - .3 * fr
        P2[:, :2] = ctr + (P2[:, :2] - ctr) * k[:, None]; P2[:, 2] += .45
        V = np.vstack([V, P2]); C = np.vstack([C, C[u2]]); F = np.vstack([F, rm[f2]]); cz = V[F].mean(1)[:, 2]
        PLUG[side] = P2
        save(tag, 'UpperLeg' + side, V, F, C, cz > zK - OV)
        sk = np.median(C[(V[:, 2] > zFt + .1) & (V[:, 2] < zK - .15)], 0); C2 = C.copy(); C2[V[:, 2] > zK - .02] = sk   # v26: hem = knee, LowerLeg overlap band stays skin
        save(tag, 'LowerLeg' + side, V, F, C2, (cz < zK + OV) & (cz > zFt - OV))
        save(tag, 'Foot' + side, V, F, C, cz < zFt + OV)
        if side == 'P':
            # arm joint x: centre of the arm's top-box column (box centre, not the lumpy bounds)
            ab = M[an][0]; core = ab[np.abs(ab[:, 2] - zSh) < .15]
            J.update({'HipP': [lx, 0, leg_top], 'KneeP': [lx, 0, zK], 'AnkleP': [lx, 0, zAn],
                      'ShoulderP': [cxA, 0, zSh], 'ElbowP': [cxA, 0, zE], 'WristP': [cxA, 0, zWr]})
        parts += [p + side for p in ('UpperArm', 'LowerArm', 'Hand', 'UpperLeg', 'LowerLeg', 'Foot')]
    Tv = M['Torso'][0]; out = 0; tot = 0
    for P2 in PLUG.values():
        for p in P2[::7]:
            sl = Tv[np.abs(Tv[:, 2] - p[2]) < .05]
            if len(sl) == 0: continue
            tot += 1; out += (abs(p[0]) > np.abs(sl[:, 0]).max() - .02) or not (sl[:, 1].min() + .02 < p[1] < sl[:, 1].max() - .02)
    print(tag, 'plug verts outside torso bbox %.1f%%' % (100 * out / max(tot, 1)))
    json.dump(dict(gs=gs, t=t, height=info['height'], joints=J, pieces={'head': info['head']},
                   arm_R=[[1, 0, 0], [0, 1, 0], [0, 0, 1]], arm_Q=[0, 0, 0], arm_T=[0, 0, 0], parts=sorted(parts)),
              open(f'{OUT}/{tag}.json', 'w'))
    print(tag, 'ok', J['ShoulderP'], flush=True)

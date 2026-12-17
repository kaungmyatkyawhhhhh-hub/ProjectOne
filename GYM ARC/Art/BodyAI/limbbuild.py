# (19 Dec, owner: "the forearms and legs look so weird") forearms were thin poles (top 0.42 wide under a 0.92 upper-arm
# end) and calves flat-topped stubs. Each LowerArm / LowerLeg hi is rebuilt from the bottom of the part above it:
# elliptic sections, an anatomical width profile along the limb, a straight axis, domed ends. Length = the original's.
import sys, os, shutil, numpy as np, trimesh
D = sys.argv[1]; N = 48
ld = lambda p: trimesh.load(p, file_type='obj', process=False, force='mesh')
def half(m, y):
    s = m.section(plane_origin=[0, y, 0], plane_normal=[0, 1, 0]); v = np.vstack(s.discrete)
    return np.array([(v[:, 0].max() - v[:, 0].min()) / 2, (v[:, 2].max() - v[:, 2].min()) / 2]), np.array([(v[:, 0].max() + v[:, 0].min()) / 2, (v[:, 2].max() + v[:, 2].min()) / 2])
# t: 0 = top joint, 1 = bottom joint; (t, width factor of the upper part's end, z shift as a share of the half depth)
PROF = {'LowerArm': [(0, .64, 0), (.1, .70, 0), (.24, .74, 0), (.5, .58, 0), (.85, .40, 0), (1, .37, 0)],  # x the upper arm's widest
        'LowerLeg': [(0, .80, 0), (.12, .84, .06), (.32, .87, .16), (.6, .68, .08), (.85, .50, 0), (1, .45, 0)]}  # x the thigh's knee end
# muscle bellies on top of the smooth limb: (t, angle deg: 0 = +X, 90 = +Z back, width deg, t spread, height as share of base)
BUMPS = {'LowerArm': [(.24, -40, 40, .16, .09), (.3, 200, 45, .2, .06)],  # brachioradialis / extensors (outer front), flexors
         'LowerLeg': [(.3, 60, 32, .17, .13), (.3, 120, 32, .17, .13), (.45, 0, 35, .25, .05), (.45, 180, 35, .25, .05)]}  # two gastrocnemius heads, soleus sides
UP = {'LowerArm': 'UpperArm', 'LowerLeg': 'UpperLeg'}
for part in ('LowerArm', 'LowerLeg'):
    for side in ('Right', 'Left'):
        p = os.path.join(D, side + part + '_hi.obj')
        if not os.path.exists(p + '.orig'): shutil.copy(p, p + '.orig')
        O = ld(p + '.orig'); cur = ld(p); U = ld(os.path.join(D, side + UP[part] + '_hi.obj'))
        ub = U.bounds
        if part == 'LowerArm':  # the biceps: widest section of the upper arm's lower 70%
            base = max((half(U, ub[0][1] + f * (ub[1][1] - ub[0][1]))[0] for f in np.linspace(.15, .7, 8)), key=lambda h: h[0] + h[1])
        else: base, _ = half(U, ub[0][1] + .1 * (ub[1][1] - ub[0][1]))
        y1, y0 = O.bounds[1][1], O.bounds[0][1]
        cb = cur.bounds; _, ct = half(cur, cb[1][1] - .04); _, cbt = half(cur, cb[0][1] + .04)  # axis ends from the clean tube
        tp = np.array([q[0] for q in PROF[part]]); wf = np.array([q[1] for q in PROF[part]]); zf = np.array([q[2] for q in PROF[part]])
        M = 44; ts = np.linspace(0, 1, M); ang = np.linspace(0, 2 * np.pi, N, endpoint=False)
        V = []
        for t in ts:
            w = np.interp(t, tp, wf); zs = np.interp(t, tp, zf)
            dome = np.sqrt(max(0.0, 1 - ((max(0, .06 - t) + max(0, t - .94)) / .06) ** 2)) * .35 + .65 if (t < .06 or t > .94) else 1
            ax, az = base * w * dome
            c = ct + (cbt - ct) * t; y = y1 - (y1 - y0) * t
            for a in ang:
                b = 1.0
                for (bt, bd, bw, bs, bh) in BUMPS[part]:
                    side_d = bd if side == 'Right' or part == 'LowerLeg' else 180 - bd  # mirror the arm's outer side
                    da = (np.degrees(a) - side_d + 180) % 360 - 180
                    b += bh * np.exp(-(da / bw) ** 2 - ((t - bt) / bs) ** 2)
                V.append([c[0] + ax * b * np.cos(a), y, c[1] + az * b * np.sin(a) + zs * base[1]])
        V = np.array(V); F = []
        for i in range(M - 1):
            for j in range(N):
                a, b = i * N + j, i * N + (j + 1) % N; F += [[a, a + N, b], [b, a + N, b + N]]
        top = len(V); c0 = V[:N].mean(0); c1 = V[-N:].mean(0); V = np.vstack([V, c0 + [0, .03, 0], c1 - [0, .03, 0]])
        for j in range(N): F.append([top, j, (j + 1) % N]); k = (M - 1) * N; F.append([top + 1, k + (j + 1) % N, k + j])
        m = trimesh.Trimesh(V, np.array(F), process=True); m.fix_normals()
        m.export(p)
        print(D, side + part, 'base %.2f,%.2f' % tuple(base * 2), 'len %.2f' % (y1 - y0), 'top w %.2f wrist w %.2f' % (base[0] * 2 * wf[0], base[0] * 2 * wf[-1]))

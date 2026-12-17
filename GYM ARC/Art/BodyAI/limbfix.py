# (19 Dec, owner: "the forearms and legs look so weird", "he look so weird") rebuilt tubes/cones lost the muscle look.
# Back to the ORIGINAL AI meshes (<part>_hi.obj.orig), changed only where they were wrong:
#  * LowerArm: the baked fist below the wrist goes: the wrist = the thinnest slice in the bottom 45%; everything below
#    is pulled up onto it and squeezed into the wrist outline (hidden by the Robloxian hand). Then a gentle taper to it.
#  * LowerLeg: the calf narrows to the ankle (radial scale 1 -> TAPER over the bottom 55%), so it no longer reads as a boot.
import sys, numpy as np, trimesh
D = sys.argv[1]; TAPER = .72
ld = lambda p: trimesh.load(p, file_type='obj', process=False, force='mesh')
def sec(m, y):
    s = m.section(plane_origin=[0, y, 0], plane_normal=[0, 1, 0])
    if s is None: return None
    v = np.vstack(s.discrete); return np.array([(v[:, 0].max() + v[:, 0].min()) / 2, (v[:, 2].max() + v[:, 2].min()) / 2]), (v[:, 0].max() - v[:, 0].min()) * (v[:, 2].max() - v[:, 2].min())
for part in ('LowerArm', 'LowerLeg'):
    for side in ('Right', 'Left'):
        p = f'{D}/{side}{part}_hi.obj'; m = ld(p + '.orig'); v = m.vertices.copy()
        y0, y1 = v[:, 1].min(), v[:, 1].max(); L = y1 - y0
        ys = np.linspace(y1 - .05 * L, y0 + .03 * L, 40); S = [(y, sec(m, y)) for y in ys]; S = [(y, s) for y, s in S if s]
        # axis: centres of the top 55% (the clean part), straight line
        top = [(y, s[0]) for y, s in S if y > y0 + .45 * L]
        A = np.array([[y, c[0], c[1]] for y, c in top]); kx = np.polyfit(A[:, 0], A[:, 1], 1); kz = np.polyfit(A[:, 0], A[:, 2], 1)
        ax = lambda y: np.stack([np.polyval(kx, y), np.polyval(kz, y)], -1)
        t = (y1 - v[:, 1]) / L
        rel = v[:, [0, 2]] - ax(v[:, 1])
        if part == 'LowerArm':
            # wrist = the narrowest slice that is followed by a regrowth (the baked fist); none = no fist (keep length)
            ar = [(y, q[1]) for y, q in S]; yw = None
            mid = [(y, a2) for y, a2 in ar if y1 - .85 * L < y < y1 - .35 * L]
            ym, am = min(mid, key=lambda q: q[1])
            if max(a2 for y, a2 in ar if y < ym) > am * 1.3: yw = ym
            if yw is None:  # (19 Dec, owner pic: hand should sit against a thick forearm end) no regrowth: cut the thin
                # tail where the arm drops below 45% of its widest slice
                amax = max(a2 for _, a2 in ar)
                thin = [y for y, a2 in ar if a2 < .45 * amax and y < y1 - .3 * L]
                yw = max(thin) if thin and max(thin) > y0 + .08 * L else y0 + .03 * L
            r_w = np.percentile(np.linalg.norm(rel[(np.abs(v[:, 1] - yw) < .03 * L)], axis=1), 90)
            below = v[:, 1] < yw
            n = np.linalg.norm(rel, axis=1, keepdims=True) + 1e-9
            rel[below] = rel[below] / n[below] * np.minimum(n[below], r_w)
            ynew0 = min(yw, y1 - .85 * L)  # stretch the real forearm (top -> wrist) to 85% of the old length
            f = (y1 - ynew0) / (y1 - yw)
            yy = v[:, 1].copy()
            v[:, 1] = np.where(below, ynew0 - (yw - yy) * .05, y1 - (y1 - yy) * f)
            t = (y1 - v[:, 1]) / (y1 - ynew0)
            k = np.clip((t - .5) / .5, 0, 1); rel *= (1 - .12 * k)[:, None]
            tw = (y1 - yw) / L
            info = 'wrist at %.0f%%, stretch x%.2f' % (tw * 100, f)
        else:
            k = np.clip((t - .45) / .55, 0, 1); rel *= (1 - (1 - TAPER) * k)[:, None]; info = 'taper'
        v[:, [0, 2]] = ax(yy if part == 'LowerArm' else v[:, 1]) + rel
        out = trimesh.Trimesh(v, m.faces, process=False); out.export(p)
        print(D, side + part, info)

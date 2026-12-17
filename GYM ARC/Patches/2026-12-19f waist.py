# 19 Dec: narrower waist (planner/owner: ~1.6 chest:waist, hips still meet thighs, abs/obliques kept).
# Reshapes the live clothed stage meshes in place: x pulled in toward the centre over the waist band only
# (LowerTorso top 65% + UpperTorso bottom 45%), smoothstep ramps, hip rows and chest untouched. UVs untouched.
# LowerTorso source = the hem-fix v2 meshes (live since v4419). GLB like hemfix.py (X and Z negated).
import numpy as np, trimesh, json
RIG = {'0.4': ((1.53, 1.82), (1.37, 0.67)), '0.6': ((2.01, 2.21), (1.74, 0.74)), '0.8': ((2.22, 2.39), (1.94, 0.81)),
       '1.0': ((2.41, 2.51), (2.11, 0.88)), '1.2': ((2.21, 2.30), (1.60, 0.81)), '1.4': ((2.64, 2.67), (1.97, 0.87))}
RATIO = 1.6
def ss(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
def rows(V, W, n):
    y = (V[:, 1] - V[:, 1].min()) / np.ptp(V[:, 1]); sx = W / np.ptp(V[:, 0])
    return [np.ptp(V[(y >= i / n) & (y <= (i + 1) / n), 0]) * sx for i in range(n)]
scene = trimesh.Scene(); rep = {}
for s, ((uw, uh), (lw, lh)) in RIG.items():
    ut = trimesh.load(f'../s{s}/UpperTorso_tpl.obj', process=False)
    lt = trimesh.load(f'../hemfix_19dec/LowerTorso_tpl_hem_s{s}.obj', process=False)
    U = ut.vertices.copy(); L = lt.vertices.copy()
    L[:, 0] *= -1; L[:, 2] *= -1  # hemfix objs were saved already turned; turn back to the source frame
    ur = rows(U, uw, 10); lr = rows(L, lw, 5)
    chest = max(ur); junction = max(ur[0], lr[-1])
    fw = min(1.0, chest / RATIO / junction)
    out = {}
    for name, V, a, b, up in (('UT', U, 0.0, 0.45, True), ('LT', L, 0.35, 1.0, False)):
        y = (V[:, 1] - V[:, 1].min()) / np.ptp(V[:, 1])
        t = (b - y) / (b - a) if up else (y - a) / (b - a)   # 1 at the junction, 0 at the untouched edge
        f = 1 - (1 - fw) * ss(t)
        cx = (V[:, 0].max() + V[:, 0].min()) / 2
        N = V.copy(); N[:, 0] = cx + (V[:, 0] - cx) * f
        out[name] = N
    nu = rows(out['UT'], uw * np.ptp(out['UT'][:, 0]) / np.ptp(U[:, 0]), 10)
    nl = rows(out['LT'], lw * np.ptp(out['LT'][:, 0]) / np.ptp(L[:, 0]), 5)
    waist = min(nu[:5] + nl[2:])
    rep[s] = dict(fw=round(fw, 3), chest=round(chest, 2), waist_before=round(min(ur[:5] + lr[2:]), 2), waist_after=round(waist, 2),
                  ratio_before=round(chest / max(ur[0], lr[-1]), 2), ratio_after=round(chest / max(nu[0], nl[-1]), 2),
                  hips_kept=[round(v, 2) for v in nl[:2]], lt_bbox_x=[round(np.ptp(L[:, 0]), 4), round(np.ptp(out['LT'][:, 0]), 4)],
                  ut_bbox_x=[round(np.ptp(U[:, 0]), 4), round(np.ptp(out['UT'][:, 0]), 4)])
    for name, src, N in (('UT', ut, out['UT']), ('LT', lt, out['LT'])):
        G = N.copy(); G[:, 0] *= -1; G[:, 2] *= -1
        m = trimesh.Trimesh(G, src.faces, visual=trimesh.visual.TextureVisuals(uv=src.visual.uv), process=False)
        m.export(f'{name}_waist_s{s}.obj')
        nm = f'{name}_{s.replace(".", "")}'
        scene.add_geometry(m, node_name=nm, geom_name=nm)
scene.export('Waist_19dec.glb')
json.dump(rep, open('waist_report.json', 'w'), indent=1)
for k, v in rep.items(): print(k, v)

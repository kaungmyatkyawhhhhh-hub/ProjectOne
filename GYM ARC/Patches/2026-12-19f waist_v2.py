# 19 Dec waist v2 (owner: "the waist-thigh looks weird"; tank hem still ragged on the UpperTorso bottom):
# UT = waist mesh, UVs clamped to v<=.575 (above the tank's ragged hem rows, the band's bottom 13%).
# LT = waist mesh + hip flare: bottom rows widened toward the thigh span (cap +20%), ramp out by 55% height, so the
#      shorts cover the thigh tops; LT UVs = the solid-shorts mapping (lt_solid.py).
import numpy as np, trimesh
SPAN = {'0.4': 1.16, '0.6': 1.09, '0.8': 1.11, '1.0': 1.18, '1.2': 1.46, '1.4': 1.74}  # rig thigh outer span / LT width
def ss(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
sc = trimesh.Scene()
for s, sp in SPAN.items():
    ut = trimesh.load(f'UT_waist_s{s}.obj', process=False) if s != '1.2' else trimesh.load('../s1.2/UpperTorso_tpl.obj', process=False)
    U = ut.vertices.copy()
    if s == '1.2': U[:, 0] *= -1; U[:, 2] *= -1
    uv = ut.visual.uv.copy(); v = 1 - uv[:, 1]; v = np.minimum(v, .575); uv[:, 1] = 1 - v
    o = trimesh.Trimesh(U, ut.faces, visual=trimesh.visual.TextureVisuals(uv=uv), process=False)
    o.export(f'UT_v2_s{s}.obj'); nm = 'UT_' + s.replace('.', ''); sc.add_geometry(o, node_name=nm, geom_name=nm)
    lt = trimesh.load(f'LT_waist_solid_s{s}.obj', process=False); L = lt.vertices.copy()
    y = (L[:, 1] - L[:, 1].min()) / np.ptp(L[:, 1]); cx = (L[:, 0].max() + L[:, 0].min()) / 2
    fl = min(1.2, sp * 0.98)
    f = 1 + (fl - 1) * (1 - ss((y - 0.25) / 0.30))
    L[:, 0] = cx + (L[:, 0] - cx) * f
    o = trimesh.Trimesh(L, lt.faces, visual=lt.visual, process=False)
    o.export(f'LT_v2_s{s}.obj'); nm = 'LT_' + s.replace('.', ''); sc.add_geometry(o, node_name=nm, geom_name=nm)
    print(s, 'flare', round(fl, 3), 'LT width', round(np.ptp(lt.vertices[:, 0]), 3), '->', round(np.ptp(L[:, 0]), 3))
sc.export('Waist_v2_19dec.glb'); print('ok')

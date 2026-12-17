# 19 Dec hem v3: the tank's own LowerTorso rows are ragged at every height (v1 bottom rows, v2 top rows both showed bits),
# so the clothed LowerTorso now samples the tank's solid lower-belly rows (UT band v .585-.610, same u columns):
# the tank covers the hips evenly and meets the shorts at the leg seam. Geometry = the waist meshes (waist.py).
import numpy as np, trimesh
NLO, NHI = .585, .610
sc = trimesh.Scene()
for s in ['0.4', '0.6', '0.8', '1.0', '1.2', '1.4']:
    m = trimesh.load(f'LT_waist_s{s}.obj', process=False)
    uv = m.visual.uv.copy(); v = 1 - uv[:, 1]
    v = NLO + (v - v.min()) / (np.ptp(v) + 1e-9) * (NHI - NLO)
    uv[:, 1] = 1 - v
    o = trimesh.Trimesh(m.vertices, m.faces, visual=trimesh.visual.TextureVisuals(uv=uv), process=False)
    o.export(f'LT_waist_solid_s{s}.obj'); nm = 'LT_' + s.replace('.', '')
    sc.add_geometry(o, node_name=nm, geom_name=nm)
sc.export('LT_solid_19dec.glb'); print('ok')

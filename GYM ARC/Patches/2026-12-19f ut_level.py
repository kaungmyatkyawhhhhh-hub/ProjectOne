# 19 Dec: UpperTorso bottom edge leveled (the sculpted oblique flaps hung down in a ragged line over the shorts).
# Bottom 25% of height: y' = .25*(y/.25)^3 (notch tops at 12% fall to ~3%), above untouched. UVs as waist_v2 (UT_v2).
import numpy as np, trimesh
sc = trimesh.Scene()
for s in ['0.4','0.6','0.8','1.0','1.2','1.4']:
    m = trimesh.load(f'UT_v2_s{s}.obj', process=False); V = m.vertices.copy()
    y0, h = V[:, 1].min(), np.ptp(V[:, 1]); y = (V[:, 1] - y0) / h
    lo = y < .25; y[lo] = .25 * (y[lo] / .25) ** 3; V[:, 1] = y0 + y * h
    o = trimesh.Trimesh(V, m.faces, visual=m.visual, process=False); o.export(f'UT_v3_s{s}.obj')
    nm = 'UT_' + s.replace('.', ''); sc.add_geometry(o, node_name=nm, geom_name=nm)
sc.export('UT_v3_19dec.glb'); print('ok')

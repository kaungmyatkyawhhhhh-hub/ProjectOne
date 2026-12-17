# 19 Dec hem fix: the clothed LowerTorso's UVs squeezed into the bottom rows of the template's LT band (the tank top paints a
# ragged hem into the band's top rows; the shorts paint all of it). Geometry untouched (same MeshSize). GLB like the elbow fix:
# trimesh, X and Z negated (180 deg about Y) to match the Blender export's orientation.
import numpy as np, trimesh, os
VLO, VHI, NLO, NHI = .626, .741, .632, .660  # v2: the band TOP rows (solid tank on every tier; bottom rows were ragged)
scene = trimesh.Scene()
for s in ['0.4', '0.6', '0.8', '1.0', '1.2', '1.4']:
    src = f'../s{s}/LowerTorso_tpl.obj'
    m = trimesh.load(src, process=False)
    uv = m.visual.uv.copy()
    v = 1 - uv[:, 1]
    v = NLO + (np.clip(v, VLO, VHI) - VLO) / (VHI - VLO) * (NHI - NLO)
    uv[:, 1] = 1 - v
    V = m.vertices.copy(); V[:, 0] *= -1; V[:, 2] *= -1
    out = trimesh.Trimesh(V, m.faces, visual=trimesh.visual.TextureVisuals(uv=uv), process=False)
    out.export(f'LowerTorso_tpl_hem_s{s}.obj')
    name = 'LT_' + s.replace('.', '')
    scene.add_geometry(out, node_name=name, geom_name=name)
    print(s, len(V), 'v now %.3f-%.3f' % (v.min(), v.max()), 'bbox', np.round(V.max(0) - V.min(0), 3))
scene.export('HemFix_LT_v2.glb')
print('GLB', os.path.getsize('HemFix_LT_v2.glb'))

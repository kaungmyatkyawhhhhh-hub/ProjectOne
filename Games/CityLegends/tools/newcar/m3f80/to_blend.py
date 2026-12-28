"""blender -b -P to_blend.py -- : car_parts.npz -> body2.blend, imports/new_cars/bnw_m3_f80.blend, car.glb (for the 3D gate)"""
import bpy, os, json, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE+'/../../..'); OUT = ROOT+'/build/new4/bnw_m3_f80/'; MAT = json.load(open(HERE+'/mats.json')); Z = np.load(OUT+'car_parts.npz')
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
for k in sorted({q[:-2] for q in Z.files}):
    P, N, A = (Z[k+'/'+c] for c in 'pna'); v, ix = np.unique(np.round(P.reshape(-1, 3).astype(float), 5), axis=0, return_inverse=True); f = ix.reshape(-1, 3); g = (f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])
    _, first = np.unique(np.sort(f, 1), axis=0, return_index=True); one = np.zeros(len(f), bool); one[first] = True; g &= one; f, N, A = f[g], N[g], A[g]
    me = bpy.data.meshes.new(k); me.from_pydata(v.tolist(), [], f.tolist()); me.polygons.foreach_set('use_smooth', [True]*len(f)); me.validate()
    m = np.abs(N).mean((1)).argmax(1); uv = np.stack([np.take_along_axis(v[f], np.array([1, 0, 0])[m][:, None, None].repeat(3, 1), 2)[..., 0], np.take_along_axis(v[f], np.array([2, 2, 1])[m][:, None, None].repeat(3, 1), 2)[..., 0]], -1)
    me.uv_layers.new(name='UVMap').data.foreach_set('uv', uv.reshape(-1).astype(np.float32)); c = me.color_attributes.new('Shade', 'BYTE_COLOR', 'CORNER'); q = np.repeat(A.reshape(-1, 1), 4, 1); q[:, 3] = 1; c.data.foreach_set('color', q.reshape(-1))
    me.use_auto_smooth = True; me.normals_split_custom_set(N.reshape(-1, 3).tolist()); r = next(x for w, x in MAT.items() if k.startswith(w)); mt = bpy.data.materials.new(k); mt.use_nodes = True; b = next(n for n in mt.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    col = [(x/255)**2.2 for x in r[:3]]+[1]; b.inputs['Base Color'].default_value = col; b.inputs['Roughness'].default_value = r[3]; b.inputs['Metallic'].default_value = r[4]; mt.diffuse_color = col; mt.roughness = r[3]; mt.metallic = r[4]
    me.materials.append(mt); sc.collection.objects.link(bpy.data.objects.new(k, me))
bpy.context.preferences.filepaths.save_version = 0; bpy.ops.wm.save_as_mainfile(filepath=OUT+'body2.blend'); os.makedirs(ROOT+'/imports/new_cars', exist_ok=True); bpy.ops.wm.save_as_mainfile(filepath=ROOT+'/imports/new_cars/bnw_m3_f80.blend', copy=True, compress=True)
os.makedirs(OUT+'gate', exist_ok=True); bpy.ops.export_scene.gltf(filepath=OUT+'gate/bnw_m3_f80.glb', export_format='GLB', export_colors=True); print('DONE', len(sc.objects), sum(len(o.data.polygons) for o in sc.objects))

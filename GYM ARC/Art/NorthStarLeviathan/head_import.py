import bpy, sys
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath='C:/Users/kaung/ai3d/out/leviathan_head.glb')
o = [o for o in bpy.context.scene.objects if o.type == 'MESH'][0]; bpy.context.view_layer.objects.active = o; o.select_set(True); bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
m = bpy.data.materials.new('g'); m.use_nodes = True; o.data.materials.clear(); o.data.materials.append(m); print('DIM', o.dimensions, len(o.data.polygons), [min(v.co[i] for v in o.data.vertices) for i in range(3)])
import os; bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('mesh/head_raw.blend'))

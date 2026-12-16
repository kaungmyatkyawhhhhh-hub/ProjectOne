# blender -b --python dec_uv.py -- partsdir : decimate each <Part>_hi_1.4.obj to its budget, smart-UV, export <Part>_topo.obj
import bpy, sys, os, bmesh, math
D = sys.argv[sys.argv.index('--') + 1]
BUDGET = {'UpperTorso': 3000, 'LowerTorso': 900, 'RightUpperArm': 900, 'LeftUpperArm': 900, 'RightLowerArm': 650, 'LeftLowerArm': 650,
          'RightHand': 300, 'LeftHand': 300, 'RightUpperLeg': 900, 'LeftUpperLeg': 900, 'RightLowerLeg': 650, 'LeftLowerLeg': 650,
          'RightFoot': 300, 'LeftFoot': 300}
tot = 0
EARLY = ('0', '0.2', '0.4')   # early stages: own topology, no normal map
jobs = [(p, b, '1.4', f'{p}_topo.obj') for p, b in BUDGET.items()] + [(p, b, G, f'{p}_g{G}.obj') for p, b in BUDGET.items() for G in EARLY]
for part, bud, G, outname in jobs:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.wm.obj_import(filepath=os.path.join(D, f'{part}_hi_{G}.obj'), forward_axis='Y', up_axis='Z')
    ob = bpy.context.selected_objects[0]; bpy.context.view_layer.objects.active = ob; me = ob.data
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4); bm.to_mesh(me); bm.free()
    m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = bud / len(me.polygons); bpy.ops.object.modifier_apply(modifier='d')
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=.01)
    bpy.ops.object.mode_set(mode='OBJECT')
    tot += len(me.polygons) if G == '1.4' else 0
    bpy.ops.wm.obj_export(filepath=os.path.join(D, outname), export_selected_objects=False, export_materials=False, export_normals=False, forward_axis='Y', up_axis='Z')
    print('PART', part, len(me.polygons))
print('TOTAL', tot)

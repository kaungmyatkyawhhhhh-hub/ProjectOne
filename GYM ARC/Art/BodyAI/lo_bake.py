# blender -b -P lo_bake.py -- STAGEDIR : <Part>_hi.obj -> <Part>_lo.obj (budget, UVs) + <Part>_n.png baked from the part's own _hi.obj
import bpy, sys, os, bmesh, math
D = sys.argv[sys.argv.index('--') + 1]
# (16 Dec, carved abs) the torso gets more triangles so the grooves survive: +600 UT, +200 LT, from the upper arms and lower legs
BUDGET = {'UpperTorso': 3600, 'LowerTorso': 1100, 'RightUpperArm': 800, 'LeftUpperArm': 800, 'RightLowerArm': 650, 'LeftLowerArm': 650,
          'RightHand': 300, 'LeftHand': 300, 'RightUpperLeg': 900, 'LeftUpperLeg': 900, 'RightLowerLeg': 600, 'LeftLowerLeg': 600,
          'RightFoot': 300, 'LeftFoot': 300}
def imp(path):
    if path.endswith('.ply'): bpy.ops.wm.ply_import(filepath=path, forward_axis='NEGATIVE_Z', up_axis='Y')
    else: bpy.ops.wm.obj_import(filepath=path, forward_axis='NEGATIVE_Z', up_axis='Y')
    o = bpy.context.selected_objects[0]
    for f in o.data.polygons: f.use_smooth = True
    return o
tot = 0
for part, bud in BUDGET.items():
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 4
    try: sc.cycles.device = 'GPU'
    except Exception: pass
    lo = imp(os.path.join(D, part + '_hi.obj')); bpy.context.view_layer.objects.active = lo
    m = lo.modifiers.new('d', 'DECIMATE'); m.ratio = bud / len(lo.data.polygons); bpy.ops.object.modifier_apply(modifier='d')
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.quads_convert_to_tris()
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=.01); bpy.ops.object.mode_set(mode='OBJECT')
    tot += len(lo.data.polygons)
    # (17 Dec, owner: "they dont match ... the definition") bake from THIS part's finished hi mesh (carved abs, leg warp,
    # arms-in, neck fix); _src.ply is the raw AI mesh before all of that, which smeared the maps
    hi = imp(os.path.join(D, part + '_hi.obj'))
    img = bpy.data.images.new('n', 1024 if part == 'UpperTorso' else 512, 1024 if part == 'UpperTorso' else 512); img.colorspace_settings.name = 'Non-Color'
    mat = bpy.data.materials.new('m'); mat.use_nodes = True; t = mat.node_tree.nodes.new('ShaderNodeTexImage'); t.image = img
    mat.node_tree.nodes.active = t; lo.data.materials.append(mat)
    bpy.ops.object.select_all(action='DESELECT'); hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo
    bpy.ops.object.bake(type='NORMAL', use_selected_to_active=True, cage_extrusion=.12, max_ray_distance=.3, margin=4)
    img.filepath_raw = os.path.join(D, part + '_n.png'); img.file_format = 'PNG'; img.save()
    bpy.data.objects.remove(hi)
    bpy.ops.wm.obj_export(filepath=os.path.join(D, part + '_lo.obj'), export_selected_objects=False, export_materials=False, forward_axis='NEGATIVE_Z', up_axis='Y')
    print('PART', part, len(lo.data.polygons))
print('TOTAL', tot)

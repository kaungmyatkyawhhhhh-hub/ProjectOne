# blender -b -P tpl_bake.py -- STAGEDIR : normal maps in the classic-clothing UV layout (reuv.py's <Part>_tpl.obj).
# Body parts that share template space can't share an image, so 5 images: torso, right arm, left arm, right leg, left leg.
import bpy, bmesh, sys, os
D = sys.argv[sys.argv.index('--') + 1]
GROUPS = {'T': ['UpperTorso', 'LowerTorso'], 'RA': ['RightUpperArm', 'RightLowerArm', 'RightHand'], 'LA': ['LeftUpperArm', 'LeftLowerArm', 'LeftHand'],
          'RL': ['RightUpperLeg', 'RightLowerLeg', 'RightFoot'], 'LL': ['LeftUpperLeg', 'LeftLowerLeg', 'LeftFoot']}
def imp(path):
    if path.endswith('.ply'): bpy.ops.wm.ply_import(filepath=path, forward_axis='NEGATIVE_Z', up_axis='Y')
    else: bpy.ops.wm.obj_import(filepath=path, forward_axis='NEGATIVE_Z', up_axis='Y')
    o = bpy.context.selected_objects[0]
    for f in o.data.polygons: f.use_smooth = True
    return o
for g, parts in GROUPS.items():
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 4
    try: sc.cycles.device = 'GPU'
    except Exception: pass
    sc.render.bake.use_clear = False
    img = bpy.data.images.new('n', 1024, 1024); img.colorspace_settings.name = 'Non-Color'; img.generated_color = (.5, .5, 1, 1)
    # (17 Dec, owner: "they dont match at all, even the definition") bake each part from ITS OWN finished hi mesh: the old
    # _src.ply is the raw AI mesh before the leg warp, arms-in and carved abs, so every difference baked in as a smear
    for part in parts:
        hi = imp(os.path.join(D, part + '_hi.obj'))
        lo = imp(os.path.join(D, part + '_tpl.obj'))
        # (17 Dec) weld the template-seam splits like export_glb does, so the bake's tangent space = the welded mesh Roblox draws
        bm = bmesh.new(); bm.from_mesh(lo.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4); bm.to_mesh(lo.data); bm.free()
        for f in lo.data.polygons: f.use_smooth = True
        mat = bpy.data.materials.new('m'); mat.use_nodes = True; t = mat.node_tree.nodes.new('ShaderNodeTexImage'); t.image = img
        mat.node_tree.nodes.active = t; lo.data.materials.append(mat)
        bpy.ops.object.select_all(action='DESELECT'); hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo
        bpy.ops.object.bake(type='NORMAL', use_selected_to_active=True, cage_extrusion=.12, max_ray_distance=.3, margin=3)
        bpy.data.objects.remove(lo); bpy.data.objects.remove(hi)
    img.filepath_raw = os.path.join(D, 'tpl_n_' + g + '.png'); img.file_format = 'PNG'; img.save()
    print('GROUP', g)

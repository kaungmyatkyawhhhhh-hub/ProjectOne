# blender -b -P export_glb.py -- STAGEDIR HEADOBJ : <stage>/r15.glb (15 MeshParts + KitRef markers, old BodyR15Builder convention:
# Blender front -Y, Roblox right = Blender -X; the Roblox importer turns 180 deg about Y) + UVs moved into the atlas cells (atlas.py)
import bpy, sys, os, json, bmesh
a = sys.argv[sys.argv.index('--') + 1:]; D, HEAD = a[0], a[1]
from math import pi
CELLS = json.load(open(os.path.join(os.path.dirname(HEAD), 'atlas_cells.json')))
J = json.load(open(os.path.join(D, 'joints.json')))
bpy.ops.wm.read_factory_settings(use_empty=True)
objs = []
for part, (u0, v0, s) in CELLS.items():
    TPL = os.environ.get('TPL') == '1'     # classic-clothing UVs from reuv.py (<part>_tpl.obj), no atlas remap
    bpy.ops.wm.obj_import(filepath=os.path.join(D, part + ('_tpl.obj' if TPL else '_lo.obj')), forward_axis='NEGATIVE_Z', up_axis='Y')
    o = bpy.context.selected_objects[0]; o.name = part; o.data.name = part
    # (16 Dec, owner: "it shouldnt be low poly like this, it shouldnt show these triangles") reuv/obj split every vertex on a
    # UV seam, so Roblox shaded each island alone = hard facets. Weld them (UVs are per corner, they stay) -> smooth normals
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4); bm.to_mesh(o.data); bm.free()
    uv = o.data.uv_layers.active.data
    if not TPL:
        for l in uv: l.uv = (u0 + l.uv[0] * s, v0 + l.uv[1] * s)
    objs.append(o)
bpy.ops.wm.obj_import(filepath=HEAD, forward_axis='NEGATIVE_Z', up_axis='Y')
h = bpy.context.selected_objects[0]; h.name = 'Head'; h.data.name = 'Head'; h.location.z += J['neck'] - .2; objs.append(h)
for o in objs:
    o.rotation_euler.z += pi                 # file front -Z lands at Blender +Y: turn to the old front -Y
    for p in o.data.polygons: p.use_smooth = True
for nm, x in (('KitRef', 0), ('KitRefX', -100)):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=.3); me = bpy.data.meshes.new(nm); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(nm, me); ob.location = (x, 0, -30); bpy.context.scene.collection.objects.link(ob); objs.append(ob)
bpy.ops.object.select_all(action='DESELECT')
for o in objs: o.select_set(True)
bpy.context.view_layer.objects.active = objs[0]
bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(D, 'r15_tpl.glb' if os.environ.get('TPL') == '1' else 'r15.glb'), export_format='GLB', use_selection=True, export_materials='NONE', export_apply=True)
print('GLB', os.path.getsize(os.path.join(D, 'r15_tpl.glb' if os.environ.get('TPL') == '1' else 'r15.glb')))

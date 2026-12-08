# headless: build v4, export the glb (only the dragon), render 4 check views
import bpy, os, math, sys
HERE = r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarDragon'
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
exec(open(os.path.join(HERE, 'build_dragon_v4.py'), encoding='utf-8').read(), {'__file__': os.path.join(HERE, 'build_dragon_v4.py'), '__name__': '__main__'})
scn = bpy.data.scenes['NorthStarDragon']
bpy.context.window_manager.windows[0].scene = scn if bpy.context.window_manager.windows else None
names = [o.name for o in scn.collection.objects]
print('objects', names)
for o in bpy.data.objects: o.select_set(o.name in names)
out = os.path.join(HERE, 'mesh', 'NorthStarDragon_v4.glb')
bpy.ops.export_scene.gltf(filepath=out, use_selection=True, export_format='GLB', export_apply=True)
print('exported', out)
# triangles for the IoU gate (world space, the straight build layout)
import json
dg = bpy.context.evaluated_depsgraph_get()
T = []
for o in scn.collection.objects:
    if o.name.endswith('_Glow'): continue
    me = o.evaluated_get(dg).to_mesh()
    me.calc_loop_triangles()
    for t in me.loop_triangles:
        T.append([list(o.matrix_world @ me.vertices[i].co) for i in t.vertices])
json.dump(T, open(os.path.join(HERE, 'gate', 'tris_v4.json'), 'w'))
print('tris dumped', len(T))
H = []
for o in scn.collection.objects:
    if o.name not in ('Head', 'Head_Glow'): continue
    me = o.evaluated_get(dg).to_mesh()
    me.calc_loop_triangles()
    for t in me.loop_triangles:
        H.append([list(o.matrix_world @ me.vertices[i].co) for i in t.vertices])
json.dump(H, open(os.path.join(HERE, 'gate', 'tris_v4_head.json'), 'w'))
# check renders: workbench, flat texture colours
bpy.context.window_manager  # noqa
scn.render.engine = 'BLENDER_WORKBENCH'
scn.display.shading.light = 'STUDIO'
scn.display.shading.color_type = 'TEXTURE'
scn.display.shading.show_cavity = False
scn.render.resolution_x, scn.render.resolution_y = 1536, 700
scn.render.film_transparent = False
scn.world = scn.world or bpy.data.worlds.new('W')
cam = bpy.data.objects.get('ChkCam') or bpy.data.objects.new('ChkCam', bpy.data.cameras.new('ChkCam'))
if cam.name not in scn.collection.objects: scn.collection.objects.link(cam)
scn.camera = cam
cam.data.type = 'ORTHO'
from mathutils import Vector
views = {'side': ((30, -6, 0.3), 16.5), 'top': ((0, -6, 30), 16.5), 'head34': ((5, 6.5, 2.5), 4.2), 'head_side': ((8, 0, 0), 4.6), 'head_back': ((3, -6, 2.5), 4.4), 'eye': ((6, 0, 0), 1.2), 'head_front': ((0, 12, 0.6), 3.6)}
for nm, (pos, sc) in views.items():
    tgt = Vector((0, -6, 0)) if nm in ('side', 'top') else Vector((0, 1.6, 0.5))
    cam.location = Vector(pos) if nm in ('side', 'top') else tgt + Vector(pos) - Vector((0, 0, 0))
    if nm == 'head_front': cam.location = Vector((0, 9, 0.6))
    if nm == 'eye': cam.location = Vector((6, 1.63, 0.41)); tgt = Vector((0, 1.63, 0.41))
    if nm == 'head_side': cam.location = Vector((9, 1.3, 0.5)); tgt = Vector((0, 1.1, 0.6))
    d = tgt - cam.location
    cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    cam.data.ortho_scale = sc
    scn.render.filepath = os.path.join(HERE, 'gate', 'v4_%s.png' % nm)
    bpy.ops.render.render(write_still=True, scene=scn.name)
print('renders done')

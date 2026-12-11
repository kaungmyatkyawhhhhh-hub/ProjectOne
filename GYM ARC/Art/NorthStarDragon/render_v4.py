# headless: build v4 then render check views (side, top, 3/4 body, head 3/4, head front) -> gate/v4/r_*.png
import bpy, os, math
from mathutils import Vector
HERE = r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarDragon'
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
exec(open(os.path.join(HERE, 'build_dragon_v4.py'), encoding='utf-8').read(), {'__file__': os.path.join(HERE, 'build_dragon_v4.py'), '__name__': '__main__'})
scn = bpy.data.scenes['NorthStarDragon']
scn.render.engine = 'BLENDER_WORKBENCH'
scn.display.shading.light = 'STUDIO'
scn.display.shading.color_type = 'TEXTURE'
scn.render.resolution_x, scn.render.resolution_y = 1536, 700
scn.world = scn.world or bpy.data.worlds.new('W')
scn.world.color = (0.12, 0.12, 0.14)
cam = bpy.data.objects.new('C', bpy.data.cameras.new('C'))
scn.collection.objects.link(cam)
scn.camera = cam
V = {  # name: (cam pos, target, ortho scale or None for persp, up)
    'side': ((30, -5.2, 0.4), (0, -5.2, 0.4), 15.5),
    'top': ((0, -5.2, 30), (0, -5.2, 0), 15.5),
    'body34': ((9, 4, 5), (0, -5, 0), None),
    'below34': ((7, 2, -5), (0, -5, 0), None),
    'head34': ((5.5, 6.0, 2.4), (0, 0.8, 0.5), None),
    'head_front': ((0, 9, 0.7), (0, 1, 0.7), 4.6),
}
for nm, (pos, tgt, sc) in V.items():
    cam.location = Vector(pos)
    d = Vector(tgt) - cam.location
    up = 'Y' if nm != 'top' else 'X'
    cam.rotation_euler = d.to_track_quat('-Z', up).to_euler()
    if nm == 'top':
        cam.rotation_euler = (0, 0, math.pi / 2)
    cam.data.type = 'ORTHO' if sc else 'PERSP'
    if sc: cam.data.ortho_scale = sc
    else: cam.data.lens = 35
    scn.render.filepath = os.path.join(HERE, 'gate', 'v4', 'r_%s.png' % nm)
    bpy.ops.render.render(write_still=True, scene=scn.name)

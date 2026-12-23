# blender -b FILE.blend --python look.py -- OUT_PREFIX view[,view] [zoomname]   quick EEVEE/Workbench-free look: Cycles 24 samples
import bpy, sys, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; S = bpy.context.scene; pre, views = __import__('os').path.abspath(a[0]), a[1].split(','); box = [float(v) for v in a[2].split(',')] if len(a) > 2 else None
ms = [o for o in S.objects if o.type == 'MESH' and not o.hide_render]; pts = [o.matrix_world @ Vector(c) for o in ms for c in o.bound_box]
lo = Vector([min(p[i] for p in pts) for i in range(3)]); hi = Vector([max(p[i] for p in pts) for i in range(3)])
if box: lo, hi = Vector(box[:3]), Vector(box[3:])
C, R = (lo + hi) / 2, (hi - lo).length / 2
S.render.engine = 'CYCLES'; S.cycles.samples = 24; S.cycles.use_denoising = True; S.render.resolution_x, S.render.resolution_y = 1100, 620; S.view_settings.view_transform = 'Standard'
w = bpy.data.worlds.new('w'); w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.32, .34, .40, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .8; S.world = w
sun = bpy.data.objects.new('sun', bpy.data.lights.new('sun', 'SUN')); sun.data.energy = 3.2; sun.data.angle = .2; S.collection.objects.link(sun)
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); cam.data.type = 'ORTHO'; S.collection.objects.link(cam); S.camera = cam
D = dict(cam=(.35, 1, .25), camback=(-.4, -1, .35), side=(1, 0, 0), front=(0, 1, 0), back=(0, -1, 0), top=(0, .001, 1), three_34=(.8, .75, .45), back34=(.7, -.8, .5), below=(.7, .6, -.5))
for v in views:
    d = Vector(D[v]).normalized(); cam.location = C + d * 40; cam.rotation_euler = d.to_track_quat('Z', 'Y').to_euler(); rt = cam.rotation_euler.to_matrix().transposed(); q = [rt @ (Vector((x, y, z)) - C) for x in (lo.x, hi.x) for y in (lo.y, hi.y) for z in (lo.z, hi.z)]
    cam.data.ortho_scale = 1.06 * max(2 * max(abs(p.x) for p in q), 2 * max(abs(p.y) for p in q) * 1100 / 620); L = (d + Vector((0, .3, 1.1))).normalized(); sun.rotation_euler = L.to_track_quat('Z', 'Y').to_euler()
    S.render.filepath = f'{pre}_{v}.png'; bpy.ops.render.render(write_still=True)

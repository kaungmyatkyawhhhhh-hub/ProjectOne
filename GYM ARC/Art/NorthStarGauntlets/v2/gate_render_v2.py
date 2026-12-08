# Gate renders of the assembled v2 RIGHT gauntlet in the sheet's views. Run: blender -b mesh/gauntlet_v2_R.blend --python gate_render_v2.py
import bpy, math, os, mathutils
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, 'gate'); os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene
for ob in list(bpy.data.objects):
    if ob.name == 'NSG_Ref': bpy.data.objects.remove(ob)
try: sc.render.engine = 'BLENDER_EEVEE'
except TypeError: pass
sc.eevee.use_bloom = True; sc.eevee.bloom_intensity = 0.02
sc.render.resolution_x = 900; sc.render.resolution_y = 900; sc.render.film_transparent = True
world = bpy.data.worlds.new('W'); sc.world = world; world.use_nodes = True
bg = next(n for n in world.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (1, 1, 1, 1); bg.inputs[1].default_value = 0.6
sc.view_settings.view_transform = 'Standard'
for name, rot, e in (('Key', (math.radians(50), 0, math.radians(40)), 3.0), ('Fill', (math.radians(60), 0, math.radians(-140)), 1.2)):
    l = bpy.data.lights.new(name, 'SUN'); l.energy = e; o = bpy.data.objects.new(name, l); sc.collection.objects.link(o); o.rotation_euler = rot
cd = bpy.data.cameras.new('Cam'); cd.type = 'ORTHO'; cam = bpy.data.objects.new('Cam', cd); sc.collection.objects.link(cam); sc.camera = cam
lo = Vector((1e9,) * 3); hi = Vector((-1e9,) * 3)
for ob in bpy.data.objects:
    if ob.type != 'MESH': continue
    for c in ob.bound_box:
        w = ob.matrix_world @ Vector(c); lo = Vector(map(min, lo, w)); hi = Vector(map(max, hi, w))
mid = (lo + hi) / 2; size = hi - lo; print('SIZE', tuple(round(x, 3) for x in size))
# OUTER: from +X, wrist/cuff (+Z) on the LEFT -> screen right = -Z, screen up = +Y (thumb). FRONT: from -Z (knuckles),
# screen up = +X (back of hand). TOP: from +Z into the cuff, screen up = +X.
d34 = Vector((0.8, 0.45, -0.4)).normalized()
views = {'outer': (Vector((1, 0, 0)), Vector((0, 1, 0)), max(size.z, size.y) * 1.06),
         'front': (Vector((0, 0, -1)), Vector((1, 0, 0)), max(size.x, size.y) * 1.2),
         'top': (Vector((0, 0, 1)), Vector((1, 0, 0)), max(size.x, size.y) * 1.2),
         'fronttilt': (Vector((0.32, 0, -0.95)).normalized(), Vector((0.95, 0, 0.32)).normalized(), max(size.x, size.y) * 1.2),
         'q34': (d34, (Vector((0, 0, -1)) - d34 * Vector((0, 0, -1)).dot(d34)).normalized() * -1, max(size.z, size.y) * 1.1)}
for name, (d, up, s) in views.items():
    cam.location = mid + d * 10
    m = mathutils.Matrix((up.cross(d).normalized(), up.normalized(), d.normalized())).transposed()
    cam.rotation_mode = 'QUATERNION'; cam.rotation_quaternion = m.to_quaternion(); cd.ortho_scale = s
    sc.render.filepath = os.path.join(OUT, 'render_%s.png' % name); bpy.ops.render.render(write_still=True)
import json
json.dump({k: v[2] for k, v in views.items()}, open(os.path.join(OUT, 'ortho.json'), 'w'))
print('GATE_OK')

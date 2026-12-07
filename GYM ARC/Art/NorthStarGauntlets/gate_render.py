# Gate renders: the assembled RIGHT gauntlet in the sheet's views (OUTER SIDE, FRONT = knuckles, TOP = into the wrist),
# ortho, flat magenta world, material colours (EEVEE + a soft key light). Then gate_compare.py puts SHEET | RENDER side
# by side and scores silhouette IoU. Run: blender -b mesh/gauntlet_R.blend --python gate_render.py
import bpy, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'gate'); os.makedirs(OUT, exist_ok=True)
CUFF_AT = Vector((0, 0, 4.0))
CUFF_LEN = 0.72   # cuff length / hand length in the sheet's OUTER SIDE view (measured, sheet/landmarks.json)
sc = bpy.context.scene
# assemble: the cuff group moves from CUFF_AT onto the wrist end of the hand, shortened to the sheet's share
HAND_FY = 0.93 * 1.08 / 1.16  # gate the hand at the sheet's height/length (in game the fit takes the real hand box)
HAND_FX = 1.0
CUFF_XY = 0.89 * 1.16 * HAND_FY   # plain cuff diameter = 0.9 x the hand height (sheet)
for ob in bpy.data.objects:
    if ob.type == 'MESH' and ob.location.z <= 2:
        ob.scale = (HAND_FX, HAND_FY, 1); ob.location.y *= HAND_FY; ob.location.x *= HAND_FX
for ob in bpy.data.objects:
    if ob.type == 'MESH' and ob.location.z > 2:
        rel = ob.location - CUFF_AT
        ob.scale = (CUFF_XY, CUFF_XY, CUFF_LEN)
        ob.location = Vector((rel.x * CUFF_XY, rel.y * CUFF_XY, 0.5 + 0.04 + (rel.z + 0.5) * CUFF_LEN))
bpy.context.view_layer.update()
try:
    sc.render.engine = 'BLENDER_EEVEE'
except TypeError:
    pass
sc.eevee.use_bloom = False; sc.eevee.bloom_intensity = 0.03
sc.render.resolution_x = 800; sc.render.resolution_y = 800
sc.render.film_transparent = True
world = bpy.data.worlds.new('W'); sc.world = world; world.use_nodes = True
bg = next(n for n in world.node_tree.nodes if n.type == 'BACKGROUND')
bg.inputs[0].default_value = (1, 1, 1, 1); bg.inputs[1].default_value = 0.55
sc.view_settings.view_transform = 'Standard'
for name, rot, energy in (('Key', (math.radians(50), 0, math.radians(40)), 3.0), ('Fill', (math.radians(60), 0, math.radians(-140)), 1.2)):
    l = bpy.data.lights.new(name, 'SUN'); l.energy = energy
    o = bpy.data.objects.new(name, l); sc.collection.objects.link(o); o.rotation_euler = rot
cam_d = bpy.data.cameras.new('Cam'); cam_d.type = 'ORTHO'
cam = bpy.data.objects.new('Cam', cam_d); sc.collection.objects.link(cam); sc.camera = cam
# frame every view on the assembled bounds
lo = Vector((1e9,) * 3); hi = Vector((-1e9,) * 3)
for ob in bpy.data.objects:
    if ob.type != 'MESH': continue
    for c in ob.bound_box:
        w = ob.matrix_world @ Vector(c); lo = Vector(map(min, lo, w)); hi = Vector(map(max, hi, w))
mid = (lo + hi) / 2; size = hi - lo
print('ASSEMBLED size', tuple(round(x, 3) for x in size))
# camera directions: OUTER SIDE looks from +X (back of the right hand) with the arm horizontal, wrist (+Z) on the LEFT;
# FRONT looks at the knuckles from -Z; TOP looks down into the wrist opening from +Z
views = {
    'outer': (Vector((1, 0, 0)), Vector((0, 1, 0)), max(size.z, size.y) * 1.08),
    'front': (Vector((0, 0, -1)), Vector((1, 0, 0)), max(size.x, size.y) * 1.25),
    'top':   (Vector((0, 0, 1)), Vector((-1, 0, 0)), max(size.x, size.y) * 1.25),
}
# the sheet's 3/4 panel: wrist down, back of the hand turned toward the viewer (a look, not an IoU gate)
_d = Vector((0.85, 0.55, -0.35)).normalized(); _u = (Vector((0, 0, -1)) - _d * Vector((0, 0, -1)).dot(_d)).normalized()
views['q34'] = (_d, -_u, max(size.z, size.y) * 1.1)
for name, (d, up, scale) in views.items():
    cam.location = mid + d * 10
    look = (-d).to_track_quat('-Z', 'Y')
    cam.rotation_mode = 'QUATERNION'
    # roll so `up` is the screen's up
    import mathutils
    m = mathutils.Matrix((up.cross(d).normalized(), up.normalized(), d.normalized())).transposed()
    cam.rotation_quaternion = m.to_quaternion()
    cam_d.ortho_scale = scale
    sc.render.filepath = os.path.join(OUT, 'render_%s.png' % name)
    bpy.ops.render.render(write_still=True)
print('ASSEMBLED_OK')

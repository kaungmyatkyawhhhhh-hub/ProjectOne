# GL-style icon for the North Star AURA: the real v3 peppermint dragon coiled round a big gold North Star (the gauntlet's star mesh).
import bpy, bmesh, math, sys
from mathutils import Vector, Matrix
D=r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarDragon\mesh\NorthStarDragon_v3.glb'
G=r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarGauntlets\v2\mesh\NSGauntletR_v2.glb'
OUT=r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarStand\icons_gl\aura_raw.png'
a = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
R0, R1, ELEV, START = (float(a[0]), float(a[1]), float(a[2]), float(a[3])) if len(a) >= 4 else (2.4, 3.0, 28, 200)
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
scn = bpy.context.scene
bpy.ops.import_scene.gltf(filepath=D)
parts = [o for o in bpy.data.objects if o.type == 'MESH']
for o in parts: o.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
bpy.ops.object.join()
drag = bpy.context.active_object; drag.name = 'Dragon'
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
drag.data.transform(Matrix.Translation((0, -2.8, 0)))  # head tip at y=0, body along -Y
drag.data.transform(Matrix.Rotation(math.pi, 4, 'Y'))  # the flat path flips the up vector: roll it back
# spiral path in the XY plane, radius R0 -> R1, one turn, starting at angle START (degrees)
cu = bpy.data.curves.new('Path', 'CURVE'); cu.dimensions = '3D'
sp = cu.splines.new('POLY'); n = 120
sp.points.add(n - 1)
L = 0
pts = []
for i in range(n):
    t = i / (n - 1)
    ang = math.radians(START) - t * 2 * math.pi * 1.0
    r = R0 + (R1 - R0) * t
    pts.append(Vector((r * math.cos(ang), r * math.sin(ang), 0.35 * math.sin(t * math.pi * 2))))
for i, p in enumerate(pts): sp.points[i].co = (p.x, p.y, p.z, 1)
path = bpy.data.objects.new('Path', cu); scn.collection.objects.link(path)
m = drag.modifiers.new('Coil', 'CURVE'); m.object = path; m.deform_axis = 'NEG_Y'
# the star: the gauntlet's gold star, big, facing the camera
before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=G)
new = [o for o in bpy.data.objects if o not in before]
star = next(o for o in new if o.name.startswith('NSG_Star'))
ruby = next(o for o in new if o.name.startswith('NSG_Ruby'))
for o in new:
    if o not in (star, ruby): bpy.data.objects.remove(o, do_unlink=True)
for o in (star, ruby):
    o.parent = None
    mw = o.matrix_world.copy(); o.matrix_world = mw
piv = bpy.data.objects.new('StarPivot', None); scn.collection.objects.link(piv)
c = star.matrix_world.translation.copy()
for o in (star, ruby): o.location -= c; o.parent = piv
piv.scale = (5.3, 5.3, 5.3)
piv.rotation_euler = (math.radians(ELEV - 90) * 0 , 0, math.radians(-90))  # star normal (+X) -> -Y (camera)
piv.location = (0, 0, 0.5)
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); scn.collection.objects.link(cam); scn.camera = cam
cam.data.lens = 95
d = 22
cam.location = (0, -d * math.cos(math.radians(ELEV)), d * math.sin(math.radians(ELEV)) + 0.6)
cam.rotation_euler = (Vector((0, 0, 0.6)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
piv.rotation_euler = (math.radians(-ELEV) * 0.6, 0, math.radians(-90))
def light(name, loc, energy, col, size=2):
    l = bpy.data.objects.new(name, bpy.data.lights.new(name, 'AREA')); scn.collection.objects.link(l)
    l.location = loc; l.data.energy = energy; l.data.color = col; l.data.size = size
    l.rotation_euler = (Vector((0,0,0)) - Vector(loc)).to_track_quat('-Z','Y').to_euler()
light('Key', (-6, -9, 9), 2600, (1, 0.97, 0.92), 6)
light('Fill', (8, -7, 2), 900, (1, 0.9, 0.85), 5)
light('RimL', (-8, 7, 4), 2600, (1, 0.25, 0.28), 4)
light('RimR', (8, 7, 4), 2600, (1, 0.25, 0.28), 4)
pl = bpy.data.objects.new('StarGlow', bpy.data.lights.new('StarGlow', 'POINT')); scn.collection.objects.link(pl)
pl.location = (0, -1.5, 1.0); pl.data.energy = 600; pl.data.color = (1, 0.8, 0.4)
scn.render.engine = 'BLENDER_EEVEE'
scn.eevee.taa_render_samples = 64
scn.render.film_transparent = True
scn.render.resolution_x = scn.render.resolution_y = 1024
scn.view_settings.view_transform = 'Standard'
scn.render.filepath = OUT
bpy.ops.render.render(write_still=True)
print('wrote', OUT)

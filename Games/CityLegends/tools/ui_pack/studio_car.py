"""studio_car.py: the product photos of our cars (owner, 24 Dec 2026: "these cars pictures could look way better").
A car studio in Cycles: a long soft box over the car (the light line on roof and shoulders), strip lights at the sides, two
rim lights behind, a black room (so paint shows light AND dark), a low camera, a contact shadow; see-through background.
  blender -b --factory-startup --python tools/ui_pack/studio_car.py -- <car.fbx|glb[#root name]> out.png <azimuth> [key=value ...]
  keys: paint=<part of a material name|...>:r,g,b   hide=<part of an object or material name|...>   lens=50  high=0.95  look=0.62
        size=1400x800  samples=96  exp=0 (stops)  h=<side,up,ahead> lit headlamps
        plate=<png>@<up>  a number plate on the end that faces the camera   sign=TAXI  the word on the roof sign"""
import bpy, sys, math
from mathutils import Vector, Matrix

A = sys.argv[sys.argv.index('--') + 1:]
src, out, az = A[0], A[1], float(A[2])
K = dict(a.split('=', 1) for a in A[3:])
f, _, root = src.partition('#')
bpy.ops.wm.read_factory_settings(use_empty=True)
(bpy.ops.import_scene.fbx if f.lower().endswith('.fbx') else bpy.ops.import_scene.gltf)(filepath=f)
sc = bpy.context.scene


def under(o):
    while o:
        if o.name.split('.')[0] == root:
            return True
        o = o.parent
    return False


if root:
    for o in [o for o in bpy.data.objects if not under(o)]:
        bpy.data.objects.remove(o)
bpy.context.view_layer.update()
hide = [h for h in (K.get('hide', '') + '|badge|lampfx|mark_').lower().split('|') if h]
ms = []
for o in [o for o in bpy.data.objects if o.type == 'MESH']:
    names = [o.name.lower()] + [s.material.name.lower() for s in o.material_slots if s.material]
    if any(h in n for h in hide for n in names):
        o.hide_render = True
        print('HID', o.name)
    else:
        ms.append(o)


def box():
    p = [o.matrix_world @ Vector(c) for o in ms for c in o.bound_box]
    return Vector([min(q[i] for q in p) for i in range(3)]), Vector([max(q[i] for q in p) for i in range(3)])


lo, hi = box()
F = 4.4 / max(hi.x - lo.x, hi.y - lo.y)
for o in [o for o in bpy.data.objects if o.parent is None]:
    o.matrix_world = Matrix.Scale(F, 4) @ o.matrix_world
bpy.context.view_layer.update()
lo, hi = box()
c = (lo + hi) / 2
print('BOX', hi - lo, len(ms))
paint = [(k.lower(), [float(v) for v in rgb.split(',')]) for part in K.get('paint', '').split(';') if part for names, rgb in [part.split(':')] for k in names.split('|')]
for m in bpy.data.materials:
    if not m.node_tree:
        continue
    n = m.name.lower()
    for b in [b for b in m.node_tree.nodes if b.type == 'BSDF_PRINCIPLED']:
        i, links = b.inputs, m.node_tree.links

        def put(k, v):
            for l in list(i[k].links):
                links.remove(l)
            i[k].default_value = v
        hit = next((rgb for k, rgb in paint if k in n), None)
        if hit:
            put('Base Color', (*hit, 1)); put('Metallic', float(K.get('metal', 0.55))); put('Roughness', 0.36); put('Clearcoat', 1.0); put('Clearcoat Roughness', 0.02); put('Alpha', 1.0)
            print('PAINT', m.name)
        elif 'glass' in n or 'window' in n or 'seethrough' in n or 'windshield' in n:
            put('Base Color', (0.012, 0.014, 0.016, 1)); put('Roughness', 0.02); put('Alpha', 0.72); put('Metallic', 0.0); put('Specular', 0.9)
        elif 'lens_clear' in n:
            put('Alpha', 0.12)
        print('M', m.name)
a = math.radians(az)
d = Vector((math.sin(a), math.cos(a), 0))  # from the car to the camera
s = Vector((d.y, -d.x, 0))
floor = bpy.ops.mesh.primitive_plane_add(size=60, location=(c.x, c.y, lo.z)); floor = bpy.context.object
floor.is_shadow_catcher = True


def lamp(v, wide, tall, watts, col=(1, 1, 1), at=None):
    l = bpy.data.lights.new('a', 'AREA'); l.shape = 'RECTANGLE'; l.size, l.size_y, l.energy, l.color = wide, tall, watts, col
    o = bpy.data.objects.new('a', l); sc.collection.objects.link(o)
    o.location = c + v
    o.rotation_euler = ((at or c) - o.location).to_track_quat('-Z', 'Y').to_euler()
    return o


Z = Vector((0, 0, 1))
d_nose = max((Vector((1, 0, 0)), Vector((-1, 0, 0)), Vector((0, 1, 0)), Vector((0, -1, 0))), key=lambda v: v.dot(d) + (10 if abs(v.x) == (hi.x - lo.x > hi.y - lo.y) else 0))
d_side = Vector((d_nose.y, -d_nose.x, 0))
longways = abs(hi.x - lo.x) > abs(hi.y - lo.y)
top = lamp(Z * 3.4 - d * 0.7, 1.5, 7.5, 520)  # the long box over the car: its light line runs front to back
top.rotation_euler = (0, 0, math.pi / 2 if longways else 0)
lamp(s * 5.5 + d * 2.2 + Z * 1.5, 0.55, 5, 150)  # a strip at each side of the camera
lamp(-s * 5.5 + d * 2.6 + Z * 1.2, 0.45, 4.5, 80)
lamp(-d * 5 + s * 3.4 + Z * 2.4, 1.2, 4, 420, (1, 0.86, 0.68))  # behind: a warm rim, a cool one
lamp(-d * 5 - s * 3.4 + Z * 2.4, 1.2, 4, 420, (0.72, 0.86, 1))
lamp(d * 7 + Z * 0.5, 5, 0.5, 40)  # low, so bumper and grille read
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (0.42, 0.46, 0.52, 1); bg.inputs[1].default_value = float(K.get('room', 0.06))
cd = bpy.data.cameras.new('c'); cd.lens = float(K.get('lens', 50))
cam = bpy.data.objects.new('c', cd); sc.collection.objects.link(cam); sc.camera = cam
target = Vector((c.x, c.y, lo.z + float(K.get('look', 0.62))))
cam.location = Vector((c.x, c.y, lo.z)) + d * 7.6 + Z * float(K.get('high', 0.95))
cam.rotation_euler = (target - cam.location).to_track_quat('-Z', 'Y').to_euler()
# headlamps lit: a small bright bulb in each lamp (h=<side,up,ahead> metres from the middle of the nose, both sides)
if 'h' in K:
    q = [float(v) for v in K['h'].split(',')]
    for k in (-1, 1):
        nose = Vector((c.x, c.y, lo.z)) + d_nose * (2.2 - q[2]) + d_side * k * q[0] + Z * q[1]
        l = bpy.data.lights.new('h', 'POINT'); l.energy = float(K.get('hw', 25)); l.shadow_soft_size = 0.05; l.color = (0.86, 0.93, 1)
        o = bpy.data.objects.new('h', l); sc.collection.objects.link(o); o.location = nose
dg = bpy.context.evaluated_depsgraph_get()


def face(up, side=0.0):
    """the first surface seen from the camera's end of the car at a height"""
    o = Vector((c.x, c.y, lo.z)) + d_nose * 6 + d_side * side + Z * up
    ok, hit, normal, _, ob, _ = sc.ray_cast(dg, o, -d_nose)
    return hit if ok else None


facing = d_nose.to_track_quat('Z', 'Y').to_euler()
if 'plate' in K:
    png, up = K['plate'].rsplit('@', 1)
    at = max((face(float(up) + dz, dx) for dz in (-0.07, 0, 0.07) for dx in (-0.15, 0, 0.15)), key=lambda v: v.dot(d_nose))
    bpy.ops.mesh.primitive_plane_add(size=1, location=Vector((c.x, c.y, lo.z + float(up))) + d_nose * (at - c).dot(d_nose) + d_nose * 0.012, rotation=facing)
    o = bpy.context.object; o.scale = (0.36, 0.18, 1)
    m = bpy.data.materials.new('plate'); m.use_nodes = True; t = m.node_tree.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(png)
    b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); m.node_tree.links.new(t.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = 0.4
    o.data.materials.append(m)
if 'sign' in K:
    at = face(hi.z - lo.z - 0.06)
    t = bpy.data.curves.new('t', 'FONT'); t.body = K['sign']; t.align_x = 'CENTER'; t.align_y = 'CENTER'; t.size = 0.105; t.extrude = 0.002
    t.font = bpy.data.fonts.load('C:/Windows/Fonts/arialbd.ttf')
    o = bpy.data.objects.new('t', t); sc.collection.objects.link(o); o.location = at + d_nose * 0.008; o.rotation_euler = facing
    m = bpy.data.materials.new('ink'); m.use_nodes = True; next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED').inputs['Base Color'].default_value = (0.01, 0.01, 0.01, 1)
    t.materials.append(m)
r = sc.render
r.engine = 'CYCLES'; r.film_transparent = True
r.resolution_x, r.resolution_y = [int(v) for v in K.get('size', '1400x800').split('x')]
r.image_settings.file_format = 'PNG'; r.image_settings.color_mode = 'RGBA'
p = bpy.context.preferences.addons['cycles'].preferences
for kind in ('OPTIX', 'CUDA'):
    try:
        p.compute_device_type = kind; p.get_devices()
        for dev in p.devices:
            dev.use = dev.type == kind
        sc.cycles.device = 'GPU'
        break
    except Exception as e:
        print(e)
cy = sc.cycles
cy.samples = int(K.get('samples', 96)); cy.use_denoising = True; cy.max_bounces = 8; cy.transparent_max_bounces = 24
sc.view_settings.view_transform = 'Filmic'; sc.view_settings.look = 'High Contrast'; sc.view_settings.exposure = float(K.get('exp', 0))
r.filepath = out
bpy.ops.render.render(write_still=True)
print('DONE')

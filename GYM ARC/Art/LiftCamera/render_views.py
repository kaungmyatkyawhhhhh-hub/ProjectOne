"""blender -b -P render_views.py -- : block-figure pictures of today's view and the new one (rack / middle / chest)."""
import bpy, math, sys, os
from mathutils import Vector
H = os.path.dirname(os.path.abspath(__file__)); bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene
V = lambda x, y, z: Vector((x, -z, y))  # bench space -> Blender
def mat(n, c):
    m = bpy.data.materials.new(n); m.diffuse_color = (*c, 1); return m
M = dict(skin=mat('s', (.8, .55, .38)), tee=mat('t', (.9, .9, .9)), shorts=mat('h', (.05, .05, .07)), hair=mat('r', (.08, .05, .04)), pad=mat('p', (.12, .12, .13)), steel=mat('m', (.5, .5, .55)), plate=mat('l', (.1, .16, .3)), floor=mat('f', (.3, .3, .32)), face=mat('e', (.05, .05, .05)))
def box(c, s, m, rot=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=V(*c)); o = bpy.context.object; o.scale = (s[0], s[2], s[1]); o.rotation_euler = (rot, 0, 0); o.data.materials.append(M[m]); return o
def rod(a, b, w, m):
    a, b = V(*a), V(*b); bpy.ops.mesh.primitive_cube_add(size=1, location=(a + b) / 2); o = bpy.context.object; o.scale = (w, w, (b - a).length); o.rotation_euler = (b - a).to_track_quat('Z', 'Y').to_euler(); o.data.materials.append(M[m]); return o
def cyl(x, y, z, r, w, m):
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=w, location=V(x, y, z), rotation=(0, math.pi / 2, 0), vertices=40); o = bpy.context.object; o.data.materials.append(M[m]); return o
box((0, -.1, 0), (60, .2, 60), 'floor')
def bench(x, y, z, r=1.15):
    o = [cyl(x, y, z, .09, 9, 'steel')] + [cyl(x + s * (3.0 + i * .28), y, z, r, .22, 'plate') for s in (-1, 1) for i in range(2)]; return o
for x in (-9, 0, 9):
    box((x, 1.64, .25), (1.5, .31, 6.4), 'pad'); box((x, .7, .25), (.4, 1.4, 5.5), 'steel')
    for s in (-1, 1): box((x + s * 1.9, 2.45, -2.3), (.36, 4.9, .36), 'steel')
    if x: bench(x, 4.4, -2.05)
R = (0, 2.35, -.9); at = lambda up, out=0, x=0: (x, R[1] + out, R[2] - up)
box(at(.2), (2, 1, 2), 'tee'); box(at(-1), (1.9, .95, .55), 'shorts'); box(at(1.75, .05), (1.15, 1.15, 1.15), 'skin'); box(at(2.2, .05), (1.25, 1.25, .5), 'hair')
for s in (-1, 1): box((s * .25, R[1] + .64, R[2] - 1.85), (.13, .02, .22), 'face'); rod((s * .5, 2.3, .3), (s * .8, 1.9, 1.5), .85, 'shorts'); rod((s * .8, 1.9, 1.5), (s * .8, .2, 1.3), .7, 'skin')
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); S.collection.objects.link(cam); S.camera = cam; cam.data.sensor_fit = 'VERTICAL'; cam.data.angle = math.radians(70)
S.render.engine = 'BLENDER_WORKBENCH'; S.display.shading.light = 'STUDIO'; S.display.shading.color_type = 'MATERIAL'; S.display.shading.show_shadows = False; S.display.shading.show_cavity = True
views = {'today': (25, 39, 10.3, 0, 0)}; views.update({'v%d' % i: tuple(float(x) for x in a.split(',')) for i, a in enumerate(sys.argv[sys.argv.index('--') + 1:])})
sh = (R[1], R[2] - .75); phases = [(sh[0] + 2.05, sh[1]), None, (R[1] + .85, R[2] - .25)]; phases[1] = tuple((a + b) / 2 for a, b in zip(phases[0], phases[2]))
for i, (y, z) in enumerate(phases):
    objs = bench(0, y, z)
    for s in (-1, 1):
        hand = (s * 1.45, y, z); k = (2 - i) / 2; el = (s * (1.4 + .5 * (1 - k)), (sh[0] + y) / 2 - .35 * (1 - k), (sh[1] + z) / 2 + .35 * (1 - k)); objs += [rod((s * 1.25, sh[0], sh[1]), el, .75, 'skin'), rod(el, hand, .65, 'skin')]
    for n, (az, elv, D, h, o) in views.items():
        f = Vector(V(0, R[1] + o, R[2] - 1.5 - h)); a, e = math.radians(az), math.radians(elv); eye = f + D * V(math.sin(a) * math.cos(e), math.sin(e), math.cos(a) * math.cos(e)); cam.location = eye; cam.rotation_euler = (f - eye).to_track_quat('-Z', 'Y').to_euler()
        for tag, w, hh in (('pc', 640, 360),):
            S.render.resolution_x, S.render.resolution_y = w, hh; S.render.filepath = os.path.join(bpy.app.tempdir, '..', f'lc_{n}_{tag}_{i}.png'); bpy.ops.render.render(write_still=True)
    for ob in objs: bpy.data.objects.remove(ob)

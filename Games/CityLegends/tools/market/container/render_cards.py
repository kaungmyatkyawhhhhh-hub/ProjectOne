"""render_cards.py: the three crate pictures of the shop cards, rendered from container.blend (run container.py first):
  blender -b --factory-startup container.blend --python render_cards.py -- <out folder>     (Cycles on the CPU, about 20 s a picture)"""
import bpy, sys, math
from mathutils import Vector
out = sys.argv[sys.argv.index('--') + 1]
hx = lambda s: tuple(((int(s[i:i+2], 16) / 255) ** 2.2) for i in (1, 3, 5)) + (1,)
# walls + doors, frame, how much light (MarketKit.CRATE has the same paints)
PAINT = dict(Basic=('#5f88ad', '#527899', 1.), Premium=('#2c303c', '#e0a02a', 1.25), Skyfreight=('#ff8424', '#e05c0c', .95))
sc = bpy.context.scene; bpy.data.objects['Ground'].hide_render = True; tint = {}
for o in bpy.data.objects:
    if o.type != 'MESH' or o.name == 'Ground': continue
    nt = o.data.materials[0].node_tree; bs = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); vc = next(n for n in nt.nodes if n.type == 'VERTEX_COLOR')
    m = nt.nodes.new('ShaderNodeMixRGB'); m.blend_type = 'MULTIPLY'; m.inputs[0].default_value = 1; m.inputs[2].default_value = (1, 1, 1, 1)
    nt.links.new(vc.outputs[0], m.inputs[1]); nt.links.new(m.outputs[0], bs.inputs['Base Color'])
    if o.name.startswith('Steel'): bs.inputs['Metallic'].default_value = .55; bs.inputs['Roughness'].default_value = .38
    else: bs.inputs['Roughness'].default_value = .42; bs.inputs['Specular'].default_value = .5
    tint[o.name] = m.inputs[2]
bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0)); bpy.context.object.is_shadow_catcher = True
def lamp(p, size, e, col, at=(0, 6, 4)):
    l = bpy.data.lights.new('l', 'AREA'); l.energy = e; l.size = size; l.color = col; o = bpy.data.objects.new('l', l); sc.collection.objects.link(o)
    o.location = p; o.rotation_euler = (Vector(at) - Vector(p)).to_track_quat('-Z', 'Y').to_euler(); return l
L = [lamp((-9, -24, 20), 9, 15000, (1, .96, .9)), lamp((30, 2, 14), 12, 9000, (.75, .86, 1)), lamp((4, 40, 22), 8, 9000, (1, .8, .55)), lamp((2, -26, 3), 10, 2600, (1, 1, 1))]
E = [l.energy for l in L]
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.5, .56, .68, 1); bg.inputs[1].default_value = .35
cd = bpy.data.cameras.new('c'); cd.lens = 62; cam = bpy.data.objects.new('c', cd); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (23.5, -33, 12.4); cam.rotation_euler = (Vector((1.35, 7.3, 3.55)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
r = sc.render; r.engine = 'CYCLES'; sc.cycles.samples = 48; sc.cycles.use_denoising = True; r.film_transparent = True; r.resolution_x, r.resolution_y = 1024, 664
r.image_settings.file_format = 'PNG'; r.image_settings.color_mode = 'RGBA'; sc.view_settings.view_transform = 'Standard'
for n, (a, b, k) in PAINT.items():
    for o in ('Walls', 'DoorL', 'DoorR'): tint[o].default_value = hx(a)
    tint['Frame'].default_value = hx(b)
    for l, e in zip(L, E): l.energy = e * k
    r.filepath = out + '/' + n + '.png'; bpy.ops.render.render(write_still=True); print('DONE', n)

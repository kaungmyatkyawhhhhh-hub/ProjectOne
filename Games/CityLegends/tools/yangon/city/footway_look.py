"""footway_look.py (28 Dec 2026): renders of the footway groups on a pavement in front of a plain wall.
sh tools/swarm/slot.sh blender.exe -b -P tools/yangon/city/footway_look.py [-- street|views]  -> build/dress28/footway/"""
import bpy, math, os, sys
from mathutils import Vector
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..')); IM = os.path.join(ROOT, 'imports', 'sync', 'dress28'); OUT = os.path.join(ROOT, 'build', 'dress28', 'footway')
what = sys.argv[-1] if '--' in sys.argv else 'street'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(IM, 'footway.glb'))
sc = bpy.context.scene; obs = sorted((o for o in sc.objects if o.type == 'MESH'), key=lambda o: o.location.x)
m = bpy.data.materials.new('f'); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links
b = next(q for q in n if q.type == 'BSDF_PRINCIPLED'); im = lambda s, c: (lambda t: (setattr(t, 'image', bpy.data.images.load(os.path.join(IM, 'footway_%s.png' % s))), setattr(t.image.colorspace_settings, 'name', c), t)[-1])(n.new('ShaderNodeTexImage'))
c, nm, r = im('c', 'sRGB'), im('n', 'Non-Color'), im('r', 'Non-Color')
v = n.new('ShaderNodeVertexColor'); v.layer_name = obs[0].data.color_attributes[0].name
mx = n.new('ShaderNodeMixRGB'); mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1; l.new(c.outputs[0], mx.inputs[1]); l.new(v.outputs[0], mx.inputs[2]); l.new(mx.outputs[0], b.inputs['Base Color'])
l.new(c.outputs[1], b.inputs['Alpha']); l.new(r.outputs[0], b.inputs['Roughness']); k = n.new('ShaderNodeNormalMap'); l.new(nm.outputs[0], k.inputs['Color']); l.new(k.outputs[0], b.inputs['Normal']); b.inputs['Specular'].default_value = .3
# back sides are not drawn, as in the game
g = n.new('ShaderNodeNewGeometry'); tr = n.new('ShaderNodeBsdfTransparent'); ms = n.new('ShaderNodeMixShader'); o = next(q for q in n if q.type == 'OUTPUT_MATERIAL')
l.new(g.outputs['Backfacing'], ms.inputs[0]); l.new(b.outputs[0], ms.inputs[1]); l.new(tr.outputs[0], ms.inputs[2]); l.new(ms.outputs[0], o.inputs[0])
def plain(col, sc_=.6):
    q = bpy.data.materials.new('p'); q.use_nodes = True; N, L = q.node_tree.nodes, q.node_tree.links; B = next(x for x in N if x.type == 'BSDF_PRINCIPLED'); t = N.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value = sc_; t.inputs['Detail'].default_value = 9
    cr = N.new('ShaderNodeValToRGB'); cr.color_ramp.elements[0].color = (*[x * .55 for x in col], 1); cr.color_ramp.elements[1].color = (*col, 1); cr.color_ramp.elements[0].position = .3; cr.color_ramp.elements[1].position = .62
    co = N.new('ShaderNodeTexCoord'); L.new(co.outputs['Object'], t.inputs[0]); L.new(t.outputs[0], cr.inputs[0]); L.new(cr.outputs[0], B.inputs['Base Color']); B.inputs['Roughness'].default_value = .9; return q
def slab(a, c_, mat):
    me = bpy.data.meshes.new('s'); (x0, y0, z0), (x1, y1, z1) = a, c_; me.from_pydata([(x, y, z) for z in (z0, z1) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))], [], [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]); me.materials.append(mat); q = bpy.data.objects.new('s', me); sc.collection.objects.link(q)
for q in obs:
    q.data.materials.clear(); q.data.materials.append(m)
sc.render.engine = 'CYCLES'; sc.cycles.samples = 48; sc.cycles.use_denoising = True; sc.cycles.transparent_max_bounces = 32; sc.render.threads_mode = 'FIXED'; sc.render.threads = 6
wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes['Background'].inputs[0].default_value = (.62, .74, .92, 1); wd.node_tree.nodes['Background'].inputs[1].default_value = .85
li = bpy.data.lights.new('s', 'SUN'); li.energy = 3.2; li.angle = .01; li.color = (1, .95, .86); lo = bpy.data.objects.new('s', li); sc.collection.objects.link(lo)
lo.rotation_euler = Vector((-.62, -.62, -1.0)).to_track_quat('-Z', 'Y').to_euler()       # (the viewer looks to -y: his left is +x)
cam = bpy.data.cameras.new('c'); cam.sensor_width = 36; cam.lens = 38; co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
sc.view_settings.view_transform = 'Standard'
def look(eye, at, name, w=960, h=720):
    co.location = eye; co.rotation_euler = (Vector(at) - Vector(eye)).to_track_quat('-Z', 'Y').to_euler(); sc.render.resolution_x, sc.render.resolution_y = w, h; sc.render.filepath = os.path.join(OUT, name); bpy.ops.render.render(write_still=True)
slab((-60, -1, -3), (160, 0, 12), plain((.42, .52, .44), .25)); slab((-60, 0, -3), (160, 6.2, 0), plain((.38, .33, .28), .8)); slab((-60, 6.2, -3), (160, 60, -.5), plain((.40, .37, .33), .8))
if what != 'views':
    for q in [q for q in obs if what == 'street' or q.name == what]:
        x = q.location.x; look((x + 3.0, 21.5, 4.8), (x, 2, 3.3), 'street_' + q.name + '.png')
else:
    c0 = 42; cam.lens = 60
    for s, e in dict(front=(42, 150, 14), back=(42, -150, 22), side=(170, 30, 20), threequarter=(130, 110, 45)).items():
        sc.objects['s.001'].hide_render = s == 'back'                             # (the wall away, to see the backs)
        look(e, (c0, 2, 3), '%s.png' % s, 1600, 500)

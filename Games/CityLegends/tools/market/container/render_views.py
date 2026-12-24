"""front, back, side and three-quarter pictures of a .glb, as Roblox shows it (vertex colours, back faces hidden)
blender -b --factory-startup --python render_views.py -- in.glb outdir name"""
import bpy, sys
from mathutils import Vector
src, out, name = sys.argv[sys.argv.index('--') + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=src)
sc = bpy.context.scene; obs = [o for o in sc.objects if o.type == 'MESH']; print('PARTS', sorted((o.name, len(o.data.polygons)) for o in obs))
P = [o.matrix_world @ Vector(c) for o in obs if not o.name.startswith('Ground') for c in o.bound_box]
lo = Vector(map(min, zip(*P))); hi = Vector(map(max, zip(*P))); mid = (lo + hi) / 2; d = hi - lo; print('BOX', lo, hi)
PAINT = dict(Walls=(.115, .191, .303), DoorL=(.115, .191, .303), DoorR=(.115, .191, .303), Frame=(.084, .191, .319))
for o in obs:
    m = bpy.data.materials.new(o.name); m.use_nodes = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); to = next(n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL')
    v = nt.nodes.new('ShaderNodeVertexColor'); v.layer_name = o.data.vertex_colors[0].name
    x = nt.nodes.new('ShaderNodeMixRGB'); x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 1; x.inputs[2].default_value = (*PAINT.get(o.name.split('_')[0].split('.')[0], (1, 1, 1)), 1)
    nt.links.new(v.outputs[0], x.inputs[1]); nt.links.new(x.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .6
    t = nt.nodes.new('ShaderNodeBsdfTransparent'); g = nt.nodes.new('ShaderNodeNewGeometry'); s = nt.nodes.new('ShaderNodeMixShader')
    nt.links.new(g.outputs['Backfacing'], s.inputs[0]); nt.links.new(b.outputs[0], s.inputs[1]); nt.links.new(t.outputs[0], s.inputs[2]); nt.links.new(s.outputs[0], to.inputs[0])
    o.data.materials.clear(); o.data.materials.append(m)
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.62, .66, .74, 1); bg.inputs[1].default_value = .8
l = bpy.data.lights.new('s', 'SUN'); l.energy = 3; l.angle = .1; sun = bpy.data.objects.new('s', l); sc.collection.objects.link(sun)
cd = bpy.data.cameras.new('c'); cam = bpy.data.objects.new('c', cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 60
r = sc.render; r.engine = 'CYCLES'; sc.cycles.samples = 32; sc.cycles.use_denoising = True; r.resolution_x, r.resolution_y = 1000, 700; r.image_settings.file_format = 'PNG'; sc.view_settings.view_transform = 'Standard'
R = d.length
for view, way in dict(front=(0, -1, .12), back=(0, 1, .12), side=(1, 0, .12), threequarter=(.62, -.8, .38)).items():
    k = Vector(way).normalized(); far = R * (1.25 if view in ('front', 'back') else 1.75)
    cam.location = mid + k * (far + d.y * .5 * abs(way[1])); cam.rotation_euler = (mid - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sun.rotation_euler = (-(k + Vector((.5, .1, 1.1)))).to_track_quat('-Z', 'Y').to_euler()
    r.filepath = f'{out}/{name}_{view}.png'; bpy.ops.render.render(write_still=True); print('DONE', view)

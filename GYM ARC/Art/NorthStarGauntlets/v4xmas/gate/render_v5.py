import bpy, sys, math, os
from mathutils import Vector
src, out = sys.argv[sys.argv.index('--') + 1:][:2]; bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=src); S = bpy.context.scene
P = [o.matrix_world @ Vector(c) for o in S.objects if o.type == 'MESH' for c in o.bound_box]; lo = Vector([min(p[i] for p in P) for i in range(3)]); hi = Vector([max(p[i] for p in P) for i in range(3)]); c = (lo + hi) / 2; r = (hi - lo).length / 2
S.render.engine = 'BLENDER_EEVEE'; S.eevee.taa_render_samples = 16; S.render.resolution_x, S.render.resolution_y = 630, 780; S.view_settings.view_transform = 'Standard'
w = bpy.data.worlds.new('w'); S.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.256, .275, .324, 1)
for d, e in (((1, -1, .4), 3.2), ((.3, 1, .6), 1.4), ((-1, 0, -.6), 1.2)): l = bpy.data.lights.new('l', 'SUN'); l.energy = e; o = bpy.data.objects.new('l', l); o.rotation_euler = Vector(d).to_track_quat('Z', 'Y').to_euler(); S.collection.objects.link(o)
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); S.collection.objects.link(cam); S.camera = cam; cam.data.type = 'ORTHO'; cam.data.ortho_scale = r * 2.05
for n, d in (('front', (1, 0, -.05)), ('q34', (1, .8, -.35)), ('thumb', (0, 1, -.05)), ('palm', (-1, .1, -.05)), ('top', (.35, .1, -1))):
    v = Vector(d).normalized(); cam.location = c + v * r * 4; cam.matrix_world = (-v).to_track_quat('-Z', 'Y').to_matrix().to_4x4(); up = Vector((0, 0, -1)); z = v; x = up.cross(z).normalized(); y = z.cross(x); from mathutils import Matrix; cam.matrix_world = Matrix.Translation(c + v * r * 4) @ Matrix((x, y, z)).transposed().to_4x4(); S.render.filepath = f'{out}_{n}.png'; bpy.ops.render.render(write_still=True)

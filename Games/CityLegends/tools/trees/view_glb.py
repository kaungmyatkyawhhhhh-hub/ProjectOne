"""Pictures of small glb files: front, side, back, three-quarter; faces seen from behind are magenta (Roblox draws one side only).
blender -b --factory-startup --python tools/trees/view_glb.py -- out_dir a.glb [b.glb ...]"""
import bpy, sys, math, os
a = sys.argv[sys.argv.index('--') + 1:]; out, files = a[0], a[1:]
sc = bpy.context.scene
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
sun = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sun.data.energy = 3.2; sun.rotation_euler = (.8, .2, .6); sc.collection.objects.link(sun)
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.55, .65, .8, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .6
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); cam.data.type = 'ORTHO'; sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = 'BLENDER_EEVEE'; sc.view_settings.view_transform = 'Standard'; sc.render.resolution_x, sc.render.resolution_y = 420, 900
for f in files:
    bpy.ops.import_scene.gltf(filepath=os.path.abspath(f)); obs = [o for o in bpy.context.selected_objects if o.type == 'MESH']
    big = max(max(o.dimensions) for o in obs)
    if big < 8: sc.render.resolution_x, sc.render.resolution_y = 700, 420
    cam.data.ortho_scale = big * 1.08
    for m in {s.material for o in obs for s in o.material_slots if s.material} or [None]:
        if m is None:
            m = bpy.data.materials.new('v'); m.use_nodes = True
            for o in obs: o.data.materials.append(m)
        t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'); ot = next(n for n in t.nodes if n.type == 'OUTPUT_MATERIAL')
        if obs[0].data.color_attributes and not b.inputs['Base Color'].links:
            c = t.nodes.new('ShaderNodeVertexColor'); c.layer_name = obs[0].data.color_attributes[0].name; t.links.new(c.outputs[0], b.inputs['Base Color'])
        e = t.nodes.new('ShaderNodeEmission'); e.inputs[0].default_value = (1, 0, 1, 1); g = t.nodes.new('ShaderNodeNewGeometry'); x = t.nodes.new('ShaderNodeMixShader')
        t.links.new(g.outputs['Backfacing'], x.inputs[0]); t.links.new(b.outputs[0], x.inputs[1]); t.links.new(e.outputs[0], x.inputs[2]); t.links.new(x.outputs[0], ot.inputs[0]); m.use_backface_culling = False
    n = os.path.basename(f)[:-4]
    for name, yaw, el in (('front', 0, 4), ('side', 90, 4), ('back', 180, 4), ('three_34', 40, 28)):
        y, p = math.radians(yaw), math.radians(el); d = 60
        cam.location = (d * math.sin(y) * math.cos(p), -d * math.cos(y) * math.cos(p), d * math.sin(p)); cam.rotation_euler = (math.pi / 2 - p, 0, y)
        sc.render.filepath = os.path.abspath(os.path.join(out, n + '_' + name + '.png')); bpy.ops.render.render(write_still=True)
    for o in obs: bpy.data.objects.remove(o)

import bpy, sys, os, mathutils
a = sys.argv[sys.argv.index('--') + 1:]; D, out = a[0], a[1]
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
bpy.ops.import_scene.gltf(filepath=os.path.join(D, 'r15.glb'))
m = bpy.data.materials.new('m'); m.use_nodes = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
b.inputs['Base Color'].default_value = (.8, .66, .55, 1)
t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(os.path.join(D, 'normal_atlas.png')); t.image.colorspace_settings.name = 'Non-Color'
nm = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(t.outputs[0], nm.inputs['Color']); nt.links.new(nm.outputs[0], b.inputs['Normal'])
for o in sc.objects:
    if o.type == 'MESH':
        if o.name.startswith('Kit'): o.hide_render = True; continue
        o.data.materials.clear(); o.data.materials.append(m)
        for p in o.data.polygons: p.use_smooth = True
eng = [i.identifier for i in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items]
sc.render.engine = 'BLENDER_EEVEE' if 'BLENDER_EEVEE' in eng else eng[0]; sc.render.resolution_x, sc.render.resolution_y = 500, 640
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.2, .2, .23, 1)
l = bpy.data.lights.new('l', 'SUN'); l.energy = 3; lo = bpy.data.objects.new('l', l); sc.collection.objects.link(lo); lo.rotation_euler = mathutils.Vector((-1, -1, 2)).to_track_quat('Z', 'Y').to_euler()
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; cam.type = 'ORTHO'; cam.ortho_scale = 7.5
rh = bpy.data.objects.get('RightHand'); print('RightHand x', rh.matrix_world.translation.x if rh else None, [o.name for o in sc.objects][:20])
for name, d in (('front', (0, -1, .05)), ('back', (0, 1, .05))):
    v = mathutils.Vector(d).normalized(); co.location = mathutils.Vector((0, 0, 3.2)) + v * 30; co.rotation_euler = (-v).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + '_' + name + '.png'; bpy.ops.render.render(write_still=True)

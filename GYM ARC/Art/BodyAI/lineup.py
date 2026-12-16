# blender -b -P lineup.py -- BODYAI_DIR OUT_PREFIX : all stages side by side (low-poly + normal maps + stock head)
import bpy, sys, os, json, mathutils
R = sys.argv[sys.argv.index('--') + 1]; out = sys.argv[sys.argv.index('--') + 2]
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
skin = (.80, .66, .55, 1)
def mat_for(npng=None):
    m = bpy.data.materials.new('m'); m.use_nodes = True; nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = skin; b.inputs['Roughness'].default_value = .55
    if npng:
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(npng); t.image.colorspace_settings.name = 'Non-Color'
        nm = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(t.outputs[0], nm.inputs['Color']); nt.links.new(nm.outputs[0], b.inputs['Normal'])
    return m
def imp(p, dx, dy=0, npng=None):
    bpy.ops.wm.obj_import(filepath=p, forward_axis='NEGATIVE_Z', up_axis='Y'); o = bpy.context.selected_objects[0]
    o.location.x += dx; o.location.z += dy; o.data.materials.clear(); o.data.materials.append(mat_for(npng))
    for f in o.data.polygons: f.use_smooth = True
    return o
stages = [s for s in ('0.2', '0.4', '0.6', '0.8', '1.0', '1.2', '1.4') if os.path.isdir(os.path.join(R, 'out', 's' + s))]
x = 0
for s in stages:
    d = os.path.join(R, 'out', 's' + s); J = json.load(open(os.path.join(d, 'joints.json')))
    w = 2.6 + 1.4 * (float(s))
    x += w / 2
    for f in os.listdir(d):
        if f.endswith('_lo.obj'): imp(os.path.join(d, f), x, 0, os.path.join(d, f.replace('_lo.obj', '_n.png')))
    imp(os.path.join(R, 'head.obj'), x, J['neck'] - .2)   # head sinks into the traps (no neck ring)
    x += w / 2
eng = [i.identifier for i in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items]
sc.render.engine = 'BLENDER_EEVEE' if 'BLENDER_EEVEE' in eng else eng[0]
sc.render.resolution_x, sc.render.resolution_y = 2400, 900
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.2, .2, .23, 1)
for d, e in (((-1, -1, 2), 3), ((1, -.5, 1), 1.5), ((0, 1, 1), 2)):
    l = bpy.data.lights.new('l', 'SUN'); l.energy = e; lo = bpy.data.objects.new('l', l); sc.collection.objects.link(lo)
    lo.rotation_euler = mathutils.Vector(d).to_track_quat('Z', 'Y').to_euler()
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
cam.type = 'ORTHO'; cam.ortho_scale = x * 1.04; c = mathutils.Vector((x / 2, 0, 3.4))
for name, d in (('front', (0, 1, .05)), ('back', (0, -1, .05))):
    v = mathutils.Vector(d).normalized(); co.location = c + v * 40; co.rotation_euler = (-v).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + '_' + name + '.png'; bpy.ops.render.render(write_still=True)

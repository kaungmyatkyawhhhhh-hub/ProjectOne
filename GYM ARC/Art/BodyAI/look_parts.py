# blender -b -P look_parts.py -- DIR OUTPREFIX [suffix]   (colours each <Part><suffix>.obj, renders front/side/back)
import bpy, sys, os, mathutils, colorsys
a = sys.argv[sys.argv.index('--') + 1:]; D, out = a[0], a[1]; suf = a[2] if len(a) > 2 else '_hi.obj'
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
fs = sorted(f for f in os.listdir(D) if f.endswith(suf))
for i, f in enumerate(fs):
    bpy.ops.wm.obj_import(filepath=os.path.join(D, f), forward_axis='NEGATIVE_Z', up_axis='Y'); o = bpy.context.selected_objects[0]
    mat = bpy.data.materials.new(f); mat.use_nodes = True
    b = next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value = (*colorsys.hsv_to_rgb((i * .37) % 1, .25 if 'col' in out else 0, .8), 1) if False else (*colorsys.hsv_to_rgb((i * .37) % 1, .35, .85), 1)
    b.inputs['Roughness'].default_value = .6; o.data.materials.append(mat)
    npng = os.path.join(D, f.replace(suf, '_n.png'))
    if suf == '_lo.obj' and os.path.exists(npng):
        b.inputs['Base Color'].default_value = (.78, .74, .72, 1)
        nt = mat.node_tree; ti = nt.nodes.new('ShaderNodeTexImage'); ti.image = bpy.data.images.load(npng); ti.image.colorspace_settings.name = 'Non-Color'
        nm = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(ti.outputs[0], nm.inputs['Color']); nt.links.new(nm.outputs[0], b.inputs['Normal'])
    for p in o.data.polygons: p.use_smooth = True
obs = [o for o in sc.objects if o.type == 'MESH']
pts = [o.matrix_world @ v.co for o in obs for v in list(o.data.vertices)[::50]]
mn = mathutils.Vector([min(p[i] for p in pts) for i in range(3)]); mx = mathutils.Vector([max(p[i] for p in pts) for i in range(3)])
c = (mn + mx) / 2; r = (mx - mn).length / 2
eng = [i.identifier for i in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items]
sc.render.engine = 'BLENDER_EEVEE' if 'BLENDER_EEVEE' in eng else eng[0]
sc.render.resolution_x, sc.render.resolution_y = 500, 640
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.25, .25, .28, 1)
for d, e in (((-1, -1, 2), 3), ((1, -.5, 1), 1.5), ((0, 1, 1), 2)):
    l = bpy.data.lights.new('l', 'SUN'); l.energy = e; lo = bpy.data.objects.new('l', l); sc.collection.objects.link(lo)
    lo.rotation_euler = mathutils.Vector(d).to_track_quat('Z', 'Y').to_euler()
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
cam.type = 'ORTHO'; cam.ortho_scale = r * 2.05
for name, d in (('front', (0, -1, .05)), ('q34', (.8, -1, .15)), ('side', (1, 0, .05)), ('back', (0, 1, .05))):
    v = mathutils.Vector(d).normalized(); co.location = c + v * r * 4
    co.rotation_euler = (-v).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + '_' + name + '.png'; bpy.ops.render.render(write_still=True)

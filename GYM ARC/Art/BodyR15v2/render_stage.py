# blender -b --python render_stage.py -- partsdir out.png g [head.obj] : all parts at stage g with their normal maps, front/back/3-4
import bpy, sys, os, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; D, OUT, G = a[0], a[1], a[2]; HEAD = a[3] if len(a) > 3 else None
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
parts = sorted({f[:-9] for f in os.listdir(D) if f.endswith('_topo.obj')})
def skin(nimg):
    m = bpy.data.materials.new('s'); m.use_nodes = True; nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (.80, .55, .40, 1); b.inputs['Roughness'].default_value = .55
    if nimg:
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(nimg); t.image.colorspace_settings.name = 'Non-Color'
        nm = nt.nodes.new('ShaderNodeNormalMap'); nm.inputs['Strength'].default_value = float(os.environ.get('NS', '1'))
        nt.links.new(t.outputs['Color'], nm.inputs['Color']); nt.links.new(nm.outputs['Normal'], b.inputs['Normal'])
    return m
for p in parts + (['HEAD'] if HEAD else []):
    f = HEAD if p == 'HEAD' else os.path.join(D, f'{p}_g{G}.obj')
    bpy.ops.wm.obj_import(filepath=f, forward_axis='Y', up_axis='Z'); o = bpy.context.selected_objects[0]
    o.rotation_euler = (math.radians(90), 0, 0)    # roblox Y up -> blender Z up, -Z front -> -Y front
    o.scale = (1, 1, -1) if False else (1, 1, 1)
    for q in o.data.polygons: q.use_smooth = True
    o.data.materials.clear(); o.data.materials.append(skin(None if p == 'HEAD' else os.path.join(D, f'{p}_n_' + os.environ.get('NT', 'mid') + '.png')))
bpy.context.view_layer.update()
pts = [o.matrix_world @ Vector(c) for o in sc.objects for c in o.bound_box]
lo_ = Vector([min(p[i] for p in pts) for i in range(3)]); hi_ = Vector([max(p[i] for p in pts) for i in range(3)]); ctr = (lo_ + hi_) / 2
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.12, .12, .13, 1)
for rot, e in (((50, 0, -35), 3.0), ((60, 0, 150), 1.6), ((75, 0, 60), 1.0)):
    l = bpy.data.objects.new('L', bpy.data.lights.new('L', 'SUN')); l.data.energy = e; l.rotation_euler = [math.radians(r) for r in rot]; sc.collection.objects.link(l)
cam = bpy.data.objects.new('C', bpy.data.cameras.new('C')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = (hi_.z - lo_.z) * 1.08
try: sc.render.engine = 'BLENDER_EEVEE_NEXT'
except TypeError: sc.render.engine = 'BLENDER_EEVEE'
sc.render.resolution_x = 900; sc.render.resolution_y = 1000
for nm, d in (('front', (0, 1, .05)), ('back', (0, -1, .05)), ('q34', (.8, 1, .15))):
    cam.location = ctr + Vector(d).normalized() * 30; cam.rotation_euler = (ctr - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = OUT.replace('.png', f'_{nm}.png'); bpy.ops.render.render(write_still=True)

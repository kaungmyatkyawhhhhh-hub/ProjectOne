# Backface render: every face's BACK side drawn MAGENTA, 6 angles -> gate/backface_<view>.png (+ a 2x3 sheet).
import bpy, os, sys, math
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
SRC = sys.argv[sys.argv.index('--') + 1] if '--' in sys.argv else os.path.join(HERE, 'mesh', 'NorthStarDragon_v5.glb')
TAG = sys.argv[sys.argv.index('--') + 2] if '--' in sys.argv and len(sys.argv) > sys.argv.index('--') + 2 else 'v5'
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
bpy.ops.import_scene.gltf(filepath=SRC)
for ob in sc.objects:
    if ob.type != 'MESH': continue
    for slot in ob.material_slots:
        m = slot.material
        if not m or not m.use_nodes: continue
        nt = m.node_tree
        bsdf = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
        out = next(n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL')
        geo = nt.nodes.new('ShaderNodeNewGeometry'); emi = nt.nodes.new('ShaderNodeEmission'); mix = nt.nodes.new('ShaderNodeMixShader')
        emi.inputs[0].default_value = (1, 0, 1, 1); emi.inputs[1].default_value = 1.5
        nt.links.new(geo.outputs['Backfacing'], mix.inputs[0]); nt.links.new(bsdf.outputs[0], mix.inputs[1]); nt.links.new(emi.outputs[0], mix.inputs[2])
        nt.links.new(mix.outputs[0], out.inputs[0])
        m.use_backface_culling = False
        m.blend_method = 'OPAQUE'
try: sc.render.engine = 'BLENDER_EEVEE'
except TypeError: pass
sc.render.resolution_x, sc.render.resolution_y = 520, 400
w = bpy.data.worlds.new('W'); sc.world = w; w.use_nodes = True
w.node_tree.nodes['Background'].inputs[0].default_value = (0.12, 0.12, 0.14, 1)
l = bpy.data.objects.new('L', bpy.data.lights.new('L', 'SUN')); sc.collection.objects.link(l); l.rotation_euler = (0.8, 0.2, -0.6); l.data.energy = 3
pts = [v.co @ o.matrix_world.transposed()[:3][:3] if False else o.matrix_world @ v.co for o in sc.objects if o.type == 'MESH' for v in o.data.vertices]
lo = Vector([min(p[i] for p in pts) for i in range(3)]); hi = Vector([max(p[i] for p in pts) for i in range(3)])
c = (lo + hi) / 2; R = (hi - lo).length * 0.55
cam = bpy.data.objects.new('C', bpy.data.cameras.new('C')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = R * 2.1
VIEWS = {'front': (0, -1, 0.05), 'back': (0, 1, 0.05), 'left': (-1, 0, 0.05), 'right': (1, 0, 0.05), 'top': (0.001, 0, 1), 'bottom': (0.001, 0, -1)}
G = os.path.join(HERE, 'gate', 'backface'); os.makedirs(G, exist_ok=True)
for k, d in VIEWS.items():
    d = Vector(d).normalized(); cam.location = c + d * R * 3
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(G, '%s_%s.png' % (TAG, k)); bpy.ops.render.render(write_still=True)
print('DONE')

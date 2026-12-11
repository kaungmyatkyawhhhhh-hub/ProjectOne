# check render: the exported NSGauntletFX_<side>.glb imported over the real v2 gauntlet (attached pieces only)
import bpy, math, os, sys
from mathutils import Vector, Matrix
SIDE = sys.argv[sys.argv.index('--') + 1]
HERE = os.path.dirname(os.path.abspath(__file__))
before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, 'mesh', 'NSGauntletFX_%s.glb' % SIDE))
new = [o for o in bpy.data.objects if o not in before]
for o in new:
    if o.type != 'MESH': continue
    if o.name.startswith('NSG_') or o.name.split('.')[0] in ('NSGV_Flash', 'NSGV_Streak', 'NSGV_Shock', 'NSGV_Shock2', 'NSGV_Shard', 'NSGV_Dust'):
        o.hide_render = True; continue
    m = bpy.data.materials.new('e'); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial'); em = nt.nodes.new('ShaderNodeEmission')
    gold = 'Halo' in o.name or 'WispB' in o.name
    em.inputs[0].default_value = (1, 0.83, 0.42, 1) if gold else (0.92, 0.97, 1, 1); em.inputs[1].default_value = 1.2
    nt.links.new(em.outputs[0], out.inputs[0]); o.data.materials.clear(); o.data.materials.append(m)
for o in bpy.data.objects:
    if o.name == 'NSG_Ref': o.hide_render = True
sc = bpy.context.scene
try: sc.render.engine = 'BLENDER_EEVEE'
except TypeError: pass
sc.eevee.use_bloom = True; sc.render.resolution_x = sc.render.resolution_y = 600; sc.view_settings.view_transform = 'Standard'
w = bpy.data.worlds.new('W'); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (0.012, 0.018, 0.05, 1)
l = bpy.data.lights.new('K', 'SUN'); l.energy = 3; lo = bpy.data.objects.new('K', l); sc.collection.objects.link(lo); lo.rotation_euler = (0.9, 0, 0.6)
cd = bpy.data.cameras.new('C'); cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
T = Vector((0.1, 0, 0.3)); cam.location = T + Vector((0.55, 1.0, -0.38)).normalized() * 6.0
f = (T - cam.location).normalized(); up = (Vector((1, 0, 0)) - f * f.x).normalized()
cam.rotation_euler = Matrix((f.cross(up), up, -f)).transposed().to_euler()
sc.render.filepath = os.path.join(HERE, 'gate', 'check_glb_%s.png' % SIDE); bpy.ops.render.render(write_still=True)
print('CHECK_OK', [o.name for o in new if o.type == 'MESH'])

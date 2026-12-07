# Gate: render the halo ortho FRONT / SIDE / TOP at the turnaround's pixel scale (191 px = 1 unit), silhouette on black,
# then gate_compare.py scores IoU vs sheet/mask_*.png. Run: blender -b gate/../mesh/halo.blend --python gate_render.py
import bpy, os, math
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__)); G = os.path.join(HERE, 'gate'); os.makedirs(G, exist_ok=True)
sc = bpy.context.scene
sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = 800; sc.render.resolution_y = 800
sc.render.film_transparent = False
sc.world = bpy.data.worlds.new('W'); sc.world.use_nodes = True
sc.world.node_tree.nodes['Background'].inputs[0].default_value = (0, 0, 0, 1)
white = bpy.data.materials.new('Sil'); white.use_nodes = True
nt = white.node_tree; nt.nodes.clear()
em = nt.nodes.new('ShaderNodeEmission'); em.inputs[1].default_value = 1; out = nt.nodes.new('ShaderNodeOutputMaterial')
nt.links.new(em.outputs[0], out.inputs[0])
for o in sc.objects:
    if o.type == 'MESH':
        if o.name.startswith('AZH_Chip'): o.hide_render = True
        o.data.materials.clear(); o.data.materials.append(white)
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = 800 / 191.0
views = {'front': ((0, -10, 0), (math.radians(90), 0, 0)), 'side': ((10, 0, 0), (math.radians(90), 0, math.radians(90))),
         'top': ((0, 0, 10), (0, 0, 0))}
for name, (loc, rot) in views.items():
    cam.location = loc; cam.rotation_euler = rot
    sc.render.filepath = os.path.join(G, 'render_%s.png' % name)
    bpy.ops.render.render(write_still=True)
print('RENDERED')

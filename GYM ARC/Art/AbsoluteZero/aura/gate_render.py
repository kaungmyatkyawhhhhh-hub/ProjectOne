# Gate render for the AZ aura: silhouettes (white on black, ortho) of ShellA front/side and Sigil top, + a beauty shot.
# Run: blender -b mesh/aura.blend --python gate_render.py ; then python gate_compare.py
import bpy, os, math
HERE = os.path.dirname(os.path.abspath(__file__)); G = os.path.join(HERE, 'gate')
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = sc.render.resolution_y = 600
sc.world = bpy.data.worlds.new('W'); sc.world.use_nodes = True
sc.world.node_tree.nodes['Background'].inputs[0].default_value = (0, 0, 0, 1)
sil = bpy.data.materials.new('Sil'); sil.use_nodes = True; nt = sil.node_tree; nt.nodes.clear()
em = nt.nodes.new('ShaderNodeEmission'); out = nt.nodes.new('ShaderNodeOutputMaterial'); nt.links.new(em.outputs[0], out.inputs[0])
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera = cam
orig = {o.name: list(o.data.materials) for o in sc.objects if o.type == 'MESH'}
def shoot(show, loc, rot, scale, name, silhouette=True, ortho=True):
    for o in sc.objects:
        if o.type != 'MESH': continue
        o.hide_render = o.name not in show
        o.data.materials.clear()
        for m in ([sil] if silhouette else orig[o.name]): o.data.materials.append(m)
    cam.data.type = 'ORTHO' if ortho else 'PERSP'; cam.data.ortho_scale = scale; cam.location = loc; cam.rotation_euler = rot
    sc.render.filepath = os.path.join(G, name); bpy.ops.render.render(write_still=True)
shoot({'AZ_ShellA'}, (0, -20, 0.2), (math.radians(90), 0, 0), 9, 'render_shell_front.png')
shoot({'AZ_ShellA'}, (20, 0.8, 0.2), (math.radians(90), 0, math.radians(90)), 9, 'render_shell_side.png')
shoot({'AZ_Sigil'}, (0, 0, 20), (0, 0, 0), 6, 'render_sigil_top.png')
# beauty: everything placed like in game, 3/4 view, bloom
sc.eevee.use_bloom = True; sc.render.resolution_x = 900; sc.render.resolution_y = 900
sc.world.node_tree.nodes['Background'].inputs[0].default_value = (0.02, 0.03, 0.06, 1)
for o in sc.objects:
    if o.name.startswith('AZ_Shard'):
        i = 'LMS'.index(o.name[8]); a = i * 2.1 + (0.4 if o.name.endswith('Core') else 0) * 0
        o.location = (math.cos(a) * 2.2, math.sin(a) * 2.2, -0.2 + i * 0.9)
    if o.name.startswith('AZ_Sigil'): o.location = (0, 0, -3)
    if o.name == 'AZ_PulseRing': o.scale = (2.2, 2.2, 2.2); o.location = (0, 0, 0.5)
body = bpy.data.objects.new('Body', bpy.data.meshes.new('B')); sc.collection.objects.link(body)
import bmesh; bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); bm.to_mesh(body.data); body.scale = (2, 1, 5); body.location = (0, 0, -0.5)
orig['Body'] = []
cam.data.type = 'PERSP'; cam.data.lens = 40
tgt = bpy.data.objects.new('T', None); sc.collection.objects.link(tgt); tgt.location = (0, 0, 0)
con = cam.constraints.new('TRACK_TO'); con.target = tgt; con.track_axis = 'TRACK_NEGATIVE_Z'; con.up_axis = 'UP_Y'
shoot(set(orig), (7, -11, 2.5), (math.radians(84), 0, math.radians(32)), 1, 'beauty.png', silhouette=False, ortho=False)
print('RENDERED')

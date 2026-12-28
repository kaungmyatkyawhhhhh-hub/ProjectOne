"""hang_render.py (28 Dec 2026): blender -b -P hang_render.py -- scene|pieces . Pictures -> build/dress28/fronts/"""
import bpy, sys, os, json, math
import numpy as np
from mathutils import Vector
B = os.path.abspath('build/dress28/fronts') + '/'; T = os.path.abspath('imports/sync/dress28') + '/'; what = sys.argv[-1]
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 40; sc.cycles.use_denoising = False; sc.cycles.transparent_max_bounces = 40; sc.view_settings.view_transform = 'Standard'
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.62, .75, .95, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .75
s = bpy.data.lights.new('s', 'SUN'); s.energy = 3.4; s.angle = .01; s.color = (1, .95, .86); so = bpy.data.objects.new('s', s); sc.collection.objects.link(so); so.rotation_euler = Vector((.62, .62, -.72)).to_track_quat('-Z', 'Y').to_euler()
def mat(tex):
    m = bpy.data.materials.new('m'); m.use_nodes = True; t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Roughness'].default_value = .85; b.inputs['Specular'].default_value = .25
    if tex:
        def im(f, cs): n = t.nodes.new('ShaderNodeTexImage'); n.image = bpy.data.images.load(T + f); n.image.colorspace_settings.name = cs; return n
        c = im('fronts_c.png', 'sRGB'); t.links.new(c.outputs[0], b.inputs['Base Color']); t.links.new(c.outputs[1], b.inputs['Alpha']); n = im('fronts_n.png', 'Non-Color'); k = t.nodes.new('ShaderNodeNormalMap'); t.links.new(n.outputs[0], k.inputs[1]); t.links.new(k.outputs[0], b.inputs['Normal']); r = im('fronts_r.png', 'Non-Color'); t.links.new(r.outputs[0], b.inputs['Roughness'])
    else: a = t.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'c'; t.links.new(a.outputs[0], b.inputs['Base Color'])
    m.use_backface_culling = True; return m
def mesh(P, name, uv=None, col=None):
    P = P.reshape(-1, 3); V = np.stack([P[:, 0], -P[:, 2], P[:, 1]], 1); m = bpy.data.meshes.new(name); m.from_pydata(V.tolist(), [], np.arange(len(V)).reshape(-1, 3).tolist())
    if uv is not None: u = uv.reshape(-1, 2).copy(); u[:, 1] = 1 - u[:, 1]; m.uv_layers.new().data.foreach_set('uv', u.astype('f4').ravel())
    if col is not None: c = m.color_attributes.new('c', 'FLOAT_COLOR', 'CORNER'); q = np.ones((len(V), 4), 'f4'); q[:, :3] = col.reshape(-1, 3) ** 2.2; c.data.foreach_set('color', q.ravel())
    m.materials.append(mat(uv is not None)); o = bpy.data.objects.new(name, m); sc.collection.objects.link(o); return o
def cam(eye, at, lens, name, size=(1600, 900)):
    c = bpy.data.cameras.new('c'); c.lens = lens; o = bpy.data.objects.new('c', c); sc.collection.objects.link(o); o.location = (eye[0], -eye[2], eye[1]); d = Vector((at[0], -at[2], at[1])) - o.location; o.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler(); sc.camera = o; sc.render.resolution_x, sc.render.resolution_y = size; sc.render.image_settings.file_format = 'JPEG'; sc.render.filepath = B + name; bpy.ops.render.render(write_still=True)
grey = lambda x0, x1, y0, y1, z, c: (np.array([[(x0, y0, z), (x1, y0, z), (x1, y1, z)], [(x0, y0, z), (x1, y1, z), (x0, y1, z)]], float), np.tile(np.array(c, float), (2, 3, 1)))
if what == 'scene':
    d = np.load(B + 'scene.npz'); mesh(d['pp'], 'p', col=d['pc']); mesh(d['pos'], 'h', uv=d['uv']); g = np.array([[(-20, 0, 40), (60, 0, 40), (60, 0, -1)], [(-20, 0, 40), (60, 0, -1), (-20, 0, -1)]], float); mesh(g, 'g', col=np.full((2, 3, 3), .62))
    cam((2, 1.6, 6), (13, 5.2, 0), 22, 'fronts_threequarter_street.jpg'); cam((7, 1.6, 6), (7, 6., 0), 24, 'fronts_front_walkup.jpg'); cam((15.5, 1.6, 6), (15.5, 6., 0), 24, 'fronts_front_colonial.jpg'); cam((24, 1.6, 6), (24, 6., 0), 24, 'fronts_front_township.jpg'); cam((34, 1.6, 5.5), (20, 5.5, .5), 24, 'fronts_side_street.jpg')
else:
    bpy.ops.import_scene.gltf(filepath=T + 'fronts.glb'); obs = [o for o in sc.objects if o.type == 'MESH']; W = mat(True)
    for o in obs: o.data.materials.clear(); o.data.materials.append(W)
    names = ['HNG_f%d' % k for k in range(1, 7)] + ['HNG_eave1', 'HNG_eave2', 'HNG_coil', 'HNG_mould1', 'HNG_mould2', 'HNG_foot', 'HNG_cable']; by = {o.name: o for o in obs}
    for k, n in enumerate(names):                                                         # file front is -Z = Blender +Y: turn half round, studs to metres, two rows on a wall
        o = by[n]; o.rotation_mode = 'XYZ'; o.rotation_euler = (math.pi / 2, 0, math.pi) if abs(o.rotation_euler.x) > .1 else (0, 0, math.pi); o.scale = (1 / 3,) * 3; o.location = ((k % 6) * 3.4 if k < 12 else 3, 0, (3.7 if k < 6 else .1 if k < 12 else 7.6))
    p, c = grey(-1, 21, -1, 10, 0, (.74, .84, .77)); mesh(p, 'w', col=c)
    cam((10, 4.4, 30), (10, 4.4, 0), 50, 'fronts_front_pieces.jpg', (2000, 1000)); cam((3, 1.6, 8), (3.4, 5.2, 0), 30, 'fronts_front_close1.jpg'); cam((13.5, 1.6, 8), (13.5, 5.2, 0), 30, 'fronts_front_close2.jpg')
    for o in list(sc.objects):
        if o.name.startswith('w'): bpy.data.objects.remove(o)
    cam((10, 4.4, -30), (10, 4.4, 0), 50, 'fronts_back.jpg', (2000, 1000))

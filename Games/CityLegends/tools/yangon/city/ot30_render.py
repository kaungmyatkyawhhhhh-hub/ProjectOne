"""blender -b -P ot30_render.py -- <place folder> <glb> <round> <view,view..> [night]   draws the model from the photos' own cameras (work/cams.json)
or from work/views.json {name: {eye, at, f, size, sun}} (u y v, studs). work/look.json: {mesh: [picture, kind]} kind: plain, cut, night; ground: [[4 points], colour]"""
import bpy, sys, json, math, os
from mathutils import Matrix, Vector
a = sys.argv[sys.argv.index('--') + 1:]; B, GLB, rnd, views = a[:4]; night = 'night' in a; T = B + '/tex/'; W = B + '/work/'
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=GLB); sc = bpy.context.scene
pl = json.load(open(B + '/place.json')); O = pl['origin']; O = (O[0], 0, O[-1]); A = math.radians(pl['yaw_deg']); C = {p['n']: p for p in pl['new']}; LK = json.load(open(W + 'look.json')); lin = lambda c: [(v / 255) ** 2.2 for v in c] + [1]
for ob in [o for o in sc.objects if o.type == 'MESH']:
    p = C[ob.name.split('.')[0]]; c = p['c']; me = ob.data; ob.parent = None; ob.matrix_world = Matrix.Identity(4); pic, kind = LK['mesh'][p['k']]
    if kind == 'night' and not night: ob.hide_render = True; continue
    for v in me.vertices: x, y, z = -v.co.x + c[0] - O[0], v.co.z + c[1], v.co.y + c[2] - O[2]; v.co = (x * math.cos(A) + z * math.sin(A), -(-x * math.sin(A) + z * math.cos(A)), y)
    me.free_normals_split()
    for f in me.polygons: f.use_smooth = False
    m = bpy.data.materials.new(p['k']); m.use_nodes = True; N, L = m.node_tree.nodes, m.node_tree.links; b = [q for q in N if q.type == 'BSDF_PRINCIPLED'][0]; b.inputs['Roughness'].default_value = .85; b.inputs['Specular'].default_value = .2
    t = N.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(T + pic + '.png', check_existing=True); mx = N.new('ShaderNodeMixRGB'); mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1; vc = N.new('ShaderNodeVertexColor'); vc.layer_name = me.vertex_colors[0].name; ga = N.new('ShaderNodeGamma'); ga.inputs[1].default_value = 2.2
    L.new(t.outputs[0], mx.inputs[1]); L.new(vc.outputs[0], ga.inputs[0]); L.new(ga.outputs[0], mx.inputs[2]); L.new(mx.outputs[0], b.inputs['Base Color']); ou = [q for q in N if q.type == 'OUTPUT_MATERIAL'][0]; tr = N.new('ShaderNodeBsdfTransparent'); ms = N.new('ShaderNodeMixShader'); L.new(ms.outputs[0], ou.inputs[0])
    if kind == 'night': L.new(t.outputs[0], b.inputs['Emission']); b.inputs['Emission Strength'].default_value = 1.4
    if kind == 'cut': gt = N.new('ShaderNodeMath'); gt.operation = 'GREATER_THAN'; gt.inputs[1].default_value = .4; L.new(t.outputs[1], gt.inputs[0]); L.new(gt.outputs[0], ms.inputs[0]); L.new(tr.outputs[0], ms.inputs[1]); L.new(b.outputs[0], ms.inputs[2])
    else: g = N.new('ShaderNodeNewGeometry'); L.new(g.outputs['Backfacing'], ms.inputs[0]); L.new(b.outputs[0], ms.inputs[1]); L.new(tr.outputs[0], ms.inputs[2])      # a face seen from behind is a hole, as in the game
    me.materials.clear(); me.materials.append(m)
def add(n, d, loc=(0, 0, 0), rot=(0, 0, 0)): o = bpy.data.objects.new(n, d); o.location = loc; o.rotation_euler = rot; sc.collection.objects.link(o); return o
for i, (P, col) in enumerate(LK['ground']):
    g = bpy.data.meshes.new('g%d' % i); g.from_pydata([(p[0], -p[2], p[1]) for p in P], [], [tuple(range(len(P)))]); add('g', g); gm = bpy.data.materials.new('g'); gm.use_nodes = True; q = [z for z in gm.node_tree.nodes if z.type == 'BSDF_PRINCIPLED'][0]; q.inputs['Base Color'].default_value = lin(col); q.inputs['Roughness'].default_value = .95; g.materials.append(gm)
q = bpy.data.cameras.new('c'); q.sensor_fit = 'HORIZONTAL'; q.sensor_width = 36; q.clip_end = 6000; q.clip_start = .5; co = add('c', q); sc.camera = co; w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = w.node_tree.nodes['Background']; bg.inputs[0].default_value = (.36, .47, .66, 1) if not night else (.012, .015, .026, 1); bg.inputs[1].default_value = .85
s = bpy.data.lights.new('s', 'SUN'); s.energy = 3.0 if not night else 0; s.angle = .009; s.color = (1, .95, .87); so = add('s', s); J = json.load(open(W + 'cams.json')) if os.path.exists(W + 'cams.json') else dict(C={}); V = json.load(open(W + 'views.json'))
for l in LK.get('lamps', []) if night else []: d = bpy.data.lights.new('l', 'POINT'); d.energy = l[3]; d.color = (1, .8, .55); d.shadow_soft_size = 1; add('l', d, (l[0], -l[2], l[1]))
sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 3; sc.cycles.transparent_max_bounces = 24; sc.cycles.device = 'CPU'; sc.render.threads_mode = 'FIXED'; sc.render.threads = 6; sc.view_settings.view_transform = 'Standard'; sc.render.image_settings.file_format = 'JPEG'
for n in views.split(','):
    v = V.get(n, {}); az, el = map(math.radians, v.get('sun', (215, 45))); d = Vector((math.sin(az) * math.cos(el), math.cos(az) * math.cos(el), math.sin(el))); so.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    if n in J['C']:
        X, Y = J['S'][n]; u, y, z, ya, pi_, ro, f = J['C'][n]; ca, sa, cb, sb, cc, s3 = math.cos(ya), math.sin(ya), math.cos(pi_), math.sin(pi_), math.cos(ro), math.sin(ro)
        Mx = Matrix(((ca, 0, sa), (0, 1, 0), (-sa, 0, ca))) @ Matrix(((1, 0, 0), (0, cb, -sb), (0, sb, cb))) @ Matrix(((cc, -s3, 0), (s3, cc, 0), (0, 0, 1))); P = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0))); co.matrix_world = Matrix.Translation(P @ Vector((u, y, z))) @ (P @ Mx).to_4x4(); q.lens = f * 36 / X; q.shift_x = q.shift_y = 0
    else: X, Y = v['size']; e, t = [Vector((k[0], -k[2], k[1])) for k in (v['eye'], v['at'])]; co.matrix_world = Matrix.Translation(e) @ (t - e).to_track_quat('-Z', 'Y').to_matrix().to_4x4(); q.lens = v['f'] * 36 / X; q.shift_x, q.shift_y = v.get('shift', (0, 0))
    sc.render.resolution_x, sc.render.resolution_y = X, Y; sc.render.resolution_percentage = min(100, int(100000 / X)); sc.render.filepath = f'{W}r_{n}_{rnd}.jpg'; bpy.ops.render.render(write_still=True)

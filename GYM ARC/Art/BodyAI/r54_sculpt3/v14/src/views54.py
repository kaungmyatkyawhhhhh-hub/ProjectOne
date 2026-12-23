# blender -b -P views54.py -- <letters> <out prefix> <mode grey|col|black> <pose> "yaw[:elev[:x,z,width]];..."  (body axes: x = right side, z up, front = -y, neck = 5.3)
import bpy, sys, os, math, json, numpy as np; from mathutils import Vector, Matrix
H = os.path.dirname(os.path.abspath(__file__)); a = sys.argv[sys.argv.index('--') + 1:]; sys.path.insert(0, H); import rig30; U = 5.3; bpy.ops.wm.read_factory_settings(use_empty=True); BJ = json.load(open(f'{H}/blocks.json'))
SK, SH, ST = tuple(map(float, os.environ.get('SKIN', '.93,.72,.47').split(','))), (.93, .92, .90), (.20, .20, .23); GM = a[2] == 'game'; TX = a[2] in ('tex', 'texg'); g_ = 'col' if GM or a[2] == 'tex' else 'grey' if TX else a[2]; BR = dict(np.load(f'{H}/bare_{a[0]}.npz')) if TX else {}; NM = os.environ.get('NM', '1') == '1'; LS = a[0].split(',')
if GM and 'SKIN' not in os.environ: SK, SH, ST = (.957, .773, .512), (.945, .878, .788), (.150, .135, .145)      # measured off the 22 Dec Play close-up: the gym washes the baked shade out a little
POSE = dict(down={}, idle=dict(T=(4, 0), UA=(-2, 6), LA=(34, 0)), bench=dict(UA=(75, 12), LA=(70, 0)), over=dict(UA=(165, 12), LA=(12, 0)), squat=dict(UL=(85, 10), LL=(-95, 0), UA=(60, 25), LA=(95, 0), T=(-24, 0)), lean=dict(T=(10, 0), UA=(20, 8), LA=(60, 0)), curl=dict(UA=(12, 4), LA=(115, 0)), lift=dict(UA=(15, 26), LA=(42, 0)))[a[3]]      # (forward swing, out to the side) in degrees
def rot(p, f, o, s): return Matrix.Translation(p) @ Matrix.Rotation(math.radians(o) * -s, 4, 'Y') @ Matrix.Rotation(math.radians(-f), 4, 'X') @ Matrix.Translation(-p)
RT = []; MT = {}
def mat(k):      # lit skin / cloth with the baked relief
    if k in MT: return MT[k]
    m = bpy.data.materials.new(k); m.use_nodes = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); v = nt.nodes.new('ShaderNodeVertexColor'); v.layer_name = 'VC'; nt.links.new(v.outputs['Color'], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .62; m.use_backface_culling = True
    if NM and os.path.exists(f'{H}/micro/{k}_n.png') and k + '_UV' in BR:
        for f_, sk in (('n', None), ('r', 'Roughness')):
            t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(f'{H}/micro/{k}_{f_}.png'); t.image.colorspace_settings.name = 'Non-Color'
            if sk: nt.links.new(t.outputs['Color'], b.inputs[sk])
            else: q = nt.nodes.new('ShaderNodeNormalMap'); q.uv_map = 'UV'; q.inputs['Strength'].default_value = 1; nt.links.new(t.outputs['Color'], q.inputs['Color']); nt.links.new(q.outputs['Normal'], b.inputs['Normal'])
    if k == 'UpperTorso' and os.path.exists(f'{H}/micro/UpperTorso_c.png') and k + '_UV' in BR:      # the real tank picture on skin, times the soft shade
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(f'{H}/micro/UpperTorso_c.png'); mx = nt.nodes.new('ShaderNodeMixRGB'); mx.inputs[1].default_value = tuple(((c + .055) / 1.055) ** 2.4 for c in SK) + (1,); nt.links.new(t.outputs['Alpha'], mx.inputs[0]); nt.links.new(t.outputs['Color'], mx.inputs[2]); mu = nt.nodes.new('ShaderNodeMixRGB'); mu.blend_type = 'MULTIPLY'; mu.inputs[0].default_value = 1; nt.links.new(mx.outputs[0], mu.inputs[1]); nt.links.new(v.outputs['Color'], mu.inputs[2]); nt.links.new(mu.outputs[0], b.inputs['Base Color'])
    MT[k] = m; return m
def add(n, V, F, N, C, M, R):
    me = bpy.data.meshes.new(n); V = np.asarray(V, np.float32); F = np.asarray(F, np.int32); me.vertices.add(len(V)); me.vertices.foreach_set('co', V.ravel()); me.loops.add(F.size); me.loops.foreach_set('vertex_index', F.ravel()); me.polygons.add(len(F)); me.polygons.foreach_set('loop_start', np.arange(0, F.size, F.shape[1])); me.polygons.foreach_set('use_smooth', [True] * len(F)); me.update()
    if N is not None: me.normals_split_custom_set_from_vertices([tuple(map(float, x)) for x in N])
    if GM and N is not None: C = np.clip(np.broadcast_to(C, (len(V), 3)) * (.93 + .10 * np.clip(np.asarray(N) @ np.array([-.35, -.45, .82]), -.3, 1))[:, None] * 1.02, 0, 1)      # 'game' = the gym's bright even light: nearly only the baked shade shows
    q = me.color_attributes.new('VC', 'FLOAT_COLOR', 'POINT'); q.data.foreach_set('color_srgb', np.c_[np.broadcast_to(C, (len(V), 3)), np.ones(len(V))].astype(np.float32).ravel()); o = bpy.data.objects.new(n, me); bpy.context.collection.objects.link(o); o.parent = R; o.matrix_local = M
    if TX: k = n.replace('Right', '').replace('Left', ''); me.materials.append(mat(k)); u = BR.get(k + '_UV'); u = u[:, ::-1] if u is not None and n.startswith('Left') else u; (me.uv_layers.new(name='UV').data.foreach_set('uv', u.astype(np.float32).ravel()) if u is not None and len(u) == len(F) and F.shape[1] == 3 else None)
    return o
for li, L in enumerate(LS):
    G = rig30.stage(L); B = np.load(f'{H}/body_{L}.npz'); R = bpy.data.objects.new('r' + L, None); bpy.context.collection.objects.link(R); R.location.x = (li - (len(LS) - 1) / 2) * 8.2; RT.append(R); J = {k: Vector((v[0], -v[2], v[1])) for k, v in json.loads(str(B['J'])).items()}; col = {}
    if g_ == 'col':
        import struct; g0 = bpy.data.objects[:]; bpy.ops.import_scene.gltf(filepath=f'{H}/Body30{L}.glb')
        for o in [o for o in bpy.data.objects if o not in g0]:
            if o.type == 'MESH':
                me = o.data; c = me.color_attributes[0]; v = np.empty(len(c.data) * 4, np.float32); c.data.foreach_get('color_srgb', v); v = v.reshape(-1, 4)[:, :3]
                if c.domain == 'CORNER': i = np.empty(len(me.loops), np.int32); me.loops.foreach_get('vertex_index', i); w = np.zeros((len(me.vertices), 3), np.float32); w[i] = v; v = w
                p = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', p); col[o.name.split('.')[0].split('_', 1)[1]] = v
            bpy.data.objects.remove(o)
    I = Matrix.Identity(4); T = rot(J['Waist'], POSE.get('T', (0, 0))[0], 0, 1)
    for n in ('UpperTorso', 'LowerTorso') + tuple(s + k for s in ('Right', 'Left') for k in ('UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg', 'Hand', 'Foot')):
        s = 1 if n.startswith('Left') else -1; k = n.replace('Right', '').replace('Left', ''); j = lambda q: Vector((J[q].x * s, J[q].y, J[q].z)); P = lambda q: POSE.get(q, (0, 0)); ua = T @ rot(j('Shoulder'), *P('UA'), s); la = ua @ rot(j('Elbow'), P('LA')[0], 0, s); ul = rot(j('Hip'), *P('UL'), s); ll = ul @ rot(j('Knee'), P('LL')[0], 0, s); M = dict(UpperTorso=T, LowerTorso=I, UpperArm=ua, LowerArm=la, Hand=la, UpperLeg=ul, LowerLeg=ll, Foot=ll)[k]
        if k in ('Hand', 'Foot'):
            VV, FF = rig30.standin('Right' + k); q = (rig30.hs(G) if k == 'Hand' else rig30.fs(G)) / 4.264 * U; z, w = rig30.STOCK[k]; c = J['Wrist' if k == 'Hand' else 'Ankle']; V = [(s * (c.x + (x * z[0] - w[0]) * q), c.y - (-zz * z[2] + w[2]) * q, c.z + (y * z[1] - w[1]) * q) for x, y, zz in VV]; add(n, V, [f if s > 0 else f[::-1] for f in FF if len(f) in (3, 4)], None, SK if g_ == 'col' else (.66,) * 3, M, R); continue
        V, N, F = B[n + '_V'], B[n + '_N'], B[n + '_F']; X = np.c_[V[:, 0], -V[:, 2], V[:, 1]]; Nn = np.c_[N[:, 0], -N[:, 2], N[:, 1]]; base = np.array((1, 1, 1) if TX and k == 'UpperTorso' else SH if k == 'UpperTorso' else ST if k in ('LowerTorso', 'UpperLeg') else SK)
        add(n, X, F, Nn, base * col[n] ** (.85 if GM else 1) if g_ == 'col' and n in col and len(col[n]) == len(X) else base if g_ == 'col' else (.66,) * 3, M, R)
    hw, hh = BJ[str(G)]['Head']; hl = [l.split() for l in open(f'{H}/../../../head.obj')]; hv = np.array([[float(x) for x in l[1:4]] for l in hl if l and l[0] == 'v']); hf = [[int(x.split('/')[0]) - 1 for x in l[1:4]] for l in hl if l and l[0] == 'f']; hv = (hv - (hv.max(0) + hv.min(0)) / 2) / np.ptp(hv, axis=0) * [2 * hw * U, hh * U, 2 * hw * U]; me = bpy.data.meshes.new('Head'); me.from_pydata([(-x, z, y) for x, y, z in hv.tolist()], [], hf); me.update(); [setattr(p_, 'use_smooth', True) for p_ in me.polygons]; o = bpy.data.objects.new('Head', me); bpy.context.collection.objects.link(o); q = o.data.color_attributes.new('VC', 'FLOAT_COLOR', 'POINT'); [setattr(w, 'color_srgb', (*(SK if g_ == 'col' else (.66,) * 3), 1)) for w in q.data]; o.parent = R; o.matrix_local = T @ Matrix.Translation((0, 0, (rig30.nk(G) + hh / 2) * U))
if TX:
    o.data.materials.append(mat('Head')); w = bpy.data.worlds.new('w'); bpy.context.scene.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.42, .45, .50, 1); bg.inputs[1].default_value = .55
    for e_, rx, rz, c_ in ((2.5, 40, -38, (1, .95, .88)), (.7, 65, 60, (.85, .92, 1)), (1.0, 60, 165, (1, 1, 1))): l_ = bpy.data.lights.new('l', 'SUN'); l_.energy = e_; l_.angle = .15; l_.color = c_; lo = bpy.data.objects.new('l', l_); bpy.context.collection.objects.link(lo); lo.rotation_euler = (math.radians(rx), 0, math.radians(rz))
sc = bpy.context.scene; cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = 'ORTHO'; sc.render.engine = 'BLENDER_WORKBENCH'; S = sc.display.shading; S.light = 'FLAT' if g_ == 'black' or GM else 'STUDIO'; S.color_type = 'SINGLE' if g_ == 'black' else 'VERTEX'; S.single_color = (0, 0, 0); S.background_type = 'VIEWPORT'; S.background_color = (.93, .93, .93); S.show_backface_culling = True; S.show_specular_highlight = g_ != 'col'; sc.view_settings.view_transform = 'Standard'; sc.display.render_aa = '8'; sc.render.resolution_y = 900; sc.render.resolution_x = 900 if len(LS) == 1 else min(2400, 900 * len(LS))
if TX:
    sc.render.engine = next(e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items if 'EEVEE' in e.identifier) if any('EEVEE' in e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items) else 'BLENDER_EEVEE'; sc.eevee.taa_render_samples = 16
for i, w in enumerate(a[4].split(';')):
    p = w.split(':'); e = math.radians(float(p[1]) if len(p) > 1 and p[1] else 0); x, z, wd = [float(q) for q in p[2].split(',')] if len(p) > 2 else (0, 3.4, 7.7); d = Vector((0, math.cos(e), -math.sin(e)))
    for R in RT: R.rotation_euler = (0, 0, math.radians(float(p[0])))
    cam.data.ortho_scale = wd * sc.render.resolution_x / 900; cam.location = Vector((x, 0, z)) - d * 30; cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler(); sc.render.filepath = f'{a[1]}_{i}.png'; bpy.ops.render.render(write_still=True)

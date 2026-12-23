# pic54.py : OFFLINE picture of the bodies lit the way Roblox lights them (flat ambient + one sun with shadow + the shade baked in the body), no uploads, no Studio. CPU only, light on memory.
# blender -b -P r54/pic54.py -- <out prefix> <pose> "<letters>:<yaw>:<width px>x<height px>:<camera distance studs>:<fit studs high>;..."   env RELIEF=1 = fine layer on arms and shins (needs bare_<L>.npz + micro/)
import bpy, sys, os, math, json, struct, numpy as np; from mathutils import Vector; from bpy_extras.object_utils import world_to_camera_view as w2c
H = os.path.dirname(os.path.abspath(__file__)); a = sys.argv[sys.argv.index('--') + 1:]; OUT, PS, JOBS = a[:3]; RL = os.environ.get('RELIEF') == '1'; SKIN = (.93, .79, .555); SHORT = (.135, .127, .137); LIGHT = (1, .85, .66); STUD = 4.264; grow = lambda g: 1 + .3 * g / 25 / .785
src = open(f'{H}/views54.py', encoding='utf-8').read(); src = src[:src.index("sc = bpy.context.scene; cam =")]
def glb_uv(L):      # the clothing layout exactly as it is in the file
    b = open(f'{H}/Body30{L}.glb', 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); d = b[28 + n:]; p = next(m for m in j['meshes'] if m['name'].endswith('UpperTorso'))['primitives'][0]; c = j['accessors'][p['attributes']['TEXCOORD_0']]; v = j['bufferViews'][c['bufferView']]
    return np.frombuffer(d, np.float32, c['count'] * 2, v.get('byteOffset', 0) + c.get('byteOffset', 0)).reshape(-1, 2)
lin = lambda c: tuple(((x + .055) / 1.055) ** 2.4 if x > .04 else x / 12.92 for x in c)
def mat(kind, col, img=None, nrm=None):
    m = bpy.data.materials.new(kind); m.use_nodes = True; t = m.node_tree; N = t.nodes; N.clear(); L = t.links; new = lambda k, **kw: [n := N.new('ShaderNode' + k), [setattr(n, x, y) for x, y in kw.items()]][0]
    vc = new('VertexColor', layer_name='SH'); base = new('RGB'); base.outputs[0].default_value = (*lin(col), 1); cur = base.outputs[0]
    if img == 'tank':      # Roblox torso canvas 388 x 272 -> shirt template 585 x 559
        uv = new('UVMap', uv_map='CL'); sp = new('SeparateXYZ'); L.new(uv.outputs[0], sp.inputs[0]); M = lambda op, x, y: (q := new('Math', operation=op), [L.new(z, q.inputs[i]) if hasattr(z, 'node') else setattr(q.inputs[i], 'default_value', z) for i, z in enumerate((x, y))])[0].outputs[0]
        px = M('MULTIPLY', M('FLOORED_MODULO', sp.outputs[0], 1.), 388.); px = M('ADD', M('ADD', px, M('MULTIPLY', M('LESS_THAN', px, 129.), 388.)), 37.); cb = new('CombineXYZ'); L.new(M('DIVIDE', px, 585.), cb.inputs[0]); L.new(M('SUBTRACT', 1., M('DIVIDE', M('MULTIPLY', sp.outputs[1], 272.), 559.)), cb.inputs[1])
        im = new('TexImage'); im.image = bpy.data.images.load(f'{H}/../../../clothing/tank_tpl_17424992648.png'); L.new(cb.outputs[0], im.inputs[0]); mx = new('MixRGB'); L.new(im.outputs['Alpha'], mx.inputs[0]); L.new(cur, mx.inputs[1]); L.new(im.outputs['Color'], mx.inputs[2]); cur = mx.outputs[0]
    if img == 'face':
        uv = new('UVMap', uv_map='FC'); im = new('TexImage'); im.image = bpy.data.images.load(os.environ['FACE']); im.extension = 'CLIP'; L.new(uv.outputs[0], im.inputs[0]); mx = new('MixRGB'); L.new(im.outputs['Alpha'], mx.inputs[0]); L.new(cur, mx.inputs[1]); L.new(im.outputs['Color'], mx.inputs[2]); cur = mx.outputs[0]
    mu = new('MixRGB', blend_type='MULTIPLY'); mu.inputs[0].default_value = 1; L.new(cur, mu.inputs[1]); L.new(vc.outputs[0], mu.inputs[2]); cur = mu.outputs[0]
    df = new('BsdfDiffuse'); L.new(cur, df.inputs[0]); nn = None
    if nrm: tx = new('TexImage'); tx.image = bpy.data.images.load(nrm); tx.image.colorspace_settings.name = 'Non-Color'; uv = new('UVMap', uv_map='FN'); L.new(uv.outputs[0], tx.inputs[0]); nm = new('NormalMap', uv_map='FN'); L.new(tx.outputs[0], nm.inputs[1]); L.new(nm.outputs[0], df.inputs['Normal']); nn = nm.outputs[0]
    ge = new('NewGeometry'); s2 = new('SeparateXYZ'); L.new(nn or ge.outputs['Normal'], s2.inputs[0]); am = new('MapRange'); L.new(s2.outputs[2], am.inputs[0]); [setattr(am.inputs[i], 'default_value', v) for i, v in ((1, -1.), (2, 1.), (3, .50), (4, .74))]; em = new('Emission'); wl = new('MixRGB', blend_type='MULTIPLY'); wl.inputs[0].default_value = 1; L.new(cur, wl.inputs[1]); wl.inputs[2].default_value = (*LIGHT, 1); L.new(wl.outputs[0], em.inputs[0]); L.new(am.outputs[0], em.inputs[1]); ad = new('AddShader'); L.new(df.outputs[0], ad.inputs[0]); L.new(em.outputs[0], ad.inputs[1]); o = new('OutputMaterial'); L.new(ad.outputs[0], o.inputs[0]); return m
meta = {}
for ji, job in enumerate(JOBS.split(';')):
    LS_, yaw, wh, dist, fit = job.split(':'); W_, H_ = map(int, wh.split('x')); dist, fit = float(dist), float(fit); sys.argv = ['x', '--', ','.join(LS_), OUT, 'col', PS, '0']; os.environ['SKIN'] = '1,1,1'; ns = dict(__file__=f'{H}/views54.py', __name__='v'); exec(compile(src, 'views54', 'exec'), ns); RT = ns['RT']; bpy.context.view_layer.update(); X = 0; foot = {}
    mats = dict(skin=mat('skin', SKIN), short=mat('short', SHORT), tank=mat('tank', SKIN, 'tank'), head=mat('head', SKIN, 'face') if os.environ.get('FACE') else mat('head', SKIN)); rel = {}
    gs = [ns['rig30'].stage(l) for l in LS_]; k_ = [STUD * grow(g) / 5.3 for g in gs]; wid = [ns['W'][i] if 'W' in ns else 7.4 * k_[i] for i in range(len(gs))]; xs = np.cumsum([0] + [(wid[i] + wid[i + 1]) / 2 * .93 for i in range(len(gs) - 1)]); xs = xs - (xs[0] + xs[-1]) / 2
    for i, R in enumerate(RT):
        L = LS_[i]; R.scale = (k_[i],) * 3; R.location = (float(xs[i]), 0, 0); R.rotation_euler = (0, 0, math.radians(float(yaw))); B = np.load(f'{H}/body_{L}.npz'); cu = glb_uv(L); hd = [o for o in R.children if o.name.startswith('Head')][0]
        for o in R.children:
            n = o.name.split('.')[0]; k = n.replace('Right', '').replace('Left', ''); me = o.data; c = me.color_attributes['VC']; v = np.empty(len(c.data) * 4, np.float32); c.data.foreach_get('color', v); v = v.reshape(-1, 4)[:, :3]
            if k == 'UpperTorso': v = v / np.array(lin((.93, .92, .90)))      # the baked shade alone: take the cloth / skin colour out again
            if k in ('LowerTorso', 'UpperLeg'): v = v / np.array(lin((.20, .20, .23)))
            q = me.color_attributes.new('SH', 'FLOAT_COLOR', 'POINT'); q.data.foreach_set('color', np.c_[np.clip(v, 0, 1), np.ones(len(v))].astype(np.float32).ravel()); me.materials.clear(); lp = np.empty(len(me.loops), np.int32); me.loops.foreach_get('vertex_index', lp)
            if k == 'UpperTorso': me.uv_layers.new(name='CL').data.foreach_set('uv', cu[lp].astype(np.float32).ravel()); me.materials.append(mats['tank'])
            elif k in ('LowerTorso', 'UpperLeg'): me.materials.append(mats['short'])
            elif k == 'Head':
                p = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', p); p = p.reshape(-1, 3); w_ = np.ptp(p[:, 0]); h_ = np.ptp(p[:, 2]); f_ = np.c_[p[:, 0] / w_ / .95 + .5, p[:, 2] / h_ / .95 + .5]; f_[p[:, 1] > -.05 * w_] = 5; me.uv_layers.new(name='FC').data.foreach_set('uv', f_[lp].astype(np.float32).ravel()); me.materials.append(mats['head'])
            elif RL and k in ('UpperArm', 'LowerArm', 'LowerLeg') and os.path.exists(f'{H}/bare_{L}.npz'):
                u = np.load(f'{H}/bare_{L}.npz')[k + '_UV']; u = u[:, ::-1] if n.startswith('Left') else u; me.uv_layers.new(name='FN').data.foreach_set('uv', u.astype(np.float32).ravel()); rel.setdefault(k, mat(k, SKIN, None, f'{H}/micro/{k}_n.png')); me.materials.append(rel[k])
            else: me.materials.append(mats['skin'])
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; cy = sc.cycles; cy.device = 'CPU'; cy.samples = 24; cy.max_bounces = 1; cy.diffuse_bounces = 0; cy.use_denoising = False; sc.render.threads_mode = 'FIXED'; sc.render.threads = 6; sc.view_settings.view_transform = 'Standard'; w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND').inputs[1].default_value = 0
    for nm, loc, rot, sz, col in (('floor', (0, 0, 0), (0, 0, 0), 60, (.24, .235, .24)), ('wall', (0, 9, 0), (math.pi / 2, 0, 0), 60, (.36, .355, .36))): bpy.ops.mesh.primitive_plane_add(size=sz, location=loc, rotation=rot); o = bpy.context.object; o.data.color_attributes.new('SH', 'FLOAT_COLOR', 'POINT').data.foreach_set('color', [1.] * 16); o.data.materials.append(mat(nm, col))
    l_ = bpy.data.lights.new('sun', 'SUN'); l_.energy = 1.9; l_.angle = .10; l_.color = LIGHT; lo = bpy.data.objects.new('sun', l_); sc.collection.objects.link(lo); lo.rotation_euler = (math.radians(42), 0, math.radians(-32))
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; mid = Vector((0, 0, fit * .47)); cam.location = (0, -dist, fit * .47 + dist * .10); cam.rotation_euler = (mid - cam.location).to_track_quat('-Z', 'Y').to_euler(); cam.data.sensor_fit = 'VERTICAL'; cam.data.angle = 2 * math.atan(fit / 2 / dist); sc.render.resolution_x, sc.render.resolution_y = W_, H_; sc.render.filepath = f'{OUT}_{ji}.png'; bpy.context.view_layer.update()
    for i, R in enumerate(RT): meta[f'{ji}_{LS_[i]}'] = [[round(float(q.x) * W_, 1), round((1 - float(q.y)) * H_, 1)] for q in (w2c(sc, cam, R.matrix_world @ Vector((0, 0, z))) for z in (0, 5.3 * ns['rig30'].nk(gs[i])))]
    bpy.ops.render.render(write_still=True)
json.dump(meta, open(OUT + '.json', 'w')); print('Body pictures done', meta)

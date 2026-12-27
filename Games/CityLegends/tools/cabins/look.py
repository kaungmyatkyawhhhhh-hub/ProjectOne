"""Pictures of a cabin.  blender -b --factory-startup --python look.py -- <scene.npz> <out prefix> <view,view..> [w h]
scene.npz (build.py writes it): per mesh p (m, X right, Y up, Z back, 0 = the car's root), n, uv, c (screen colours) and kind.
kind = "flat|r=.5|m=0|e=0|two" or "tex|c=colour.png|n=bumps.png|r=shine.png|t=tile size in m". Views come from views.json next to the scene.
Light like the game's: even sky, one hard sun. ENV: SUN, SKY, EXP (exposure), AZ/EL (sun), CLAY=1."""
import bpy, numpy as np, sys, math, os, json
from mathutils import Vector as V
a = sys.argv[sys.argv.index('--')+1:]; Z = np.load(a[0], allow_pickle=True); out = os.path.abspath(a[1]); views = a[2].split(','); W, H = (int(a[3]), int(a[4])) if len(a) > 4 else (1280, 760)
E = lambda k, d: float(os.environ.get(k, d))
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
lin = lambda c: np.where(np.asarray(c) <= .04045, np.asarray(c)/12.92, ((np.asarray(c)+.055)/1.055)**2.4)
def material(kind):
    m = bpy.data.materials.new(kind[:60]); m.use_nodes = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); N = nt.nodes.new; L = nt.links.new
    f = kind.split('|'); o = dict((x.split('=') if '=' in x else (x, '1')) for x in f[1:]); vc = N('ShaderNodeVertexColor'); vc.layer_name = 'Col'
    def tex(p, non=False):
        t = N('ShaderNodeTexImage'); t.image = bpy.data.images.load(p, check_existing=True)
        if non: t.image.colorspace_settings.name = 'Non-Color'
        return t
    col = vc.outputs[0]
    if 'c' in o:
        c = tex(o['c']); mx = N('ShaderNodeMixRGB'); mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1; L(vc.outputs[0], mx.inputs[1]); L(c.outputs[0], mx.inputs[2]); col = mx.outputs[0]
        if 'e' in o: L(c.outputs[0], b.inputs['Emission']); b.inputs['Emission Strength'].default_value = float(o['e'])
    if 'n' in o: n = tex(o['n'], True); nm = N('ShaderNodeNormalMap'); nm.inputs[0].default_value = float(o.get('ns', 1)); L(n.outputs[0], nm.inputs[1]); L(nm.outputs[0], b.inputs['Normal'])
    r = o.get('r', '.6')
    if r.replace('.', '').isdigit(): b.inputs['Roughness'].default_value = float(r)
    else: t = tex(r, True); L(t.outputs[0], b.inputs['Roughness'])
    if 'mm' in o: t = tex(o['mm'], True); L(t.outputs[0], b.inputs['Metallic'])
    else: b.inputs['Metallic'].default_value = float(o.get('m', 0))
    L(col, b.inputs['Base Color'])
    if 'alpha' in o:
        b.inputs['Alpha'].default_value = float(o['alpha']); m.blend_method = 'BLEND'; m.shadow_method = 'NONE'
    m.use_backface_culling = 'two' not in o; return m
mats = {}
for name in Z['names']:
    kind = str(Z[name+'/kind']); p = Z[name+'/p'].astype(float); n = Z[name+'/n'].astype(float); uv = Z[name+'/uv'].astype(float); c = Z[name+'/c'].astype(float); k = len(p)
    if not k: continue
    q = p.reshape(-1, 3)[:, [0, 2, 1]]*[1, -1, 1]*3; nn = n.reshape(-1, 3)[:, [0, 2, 1]]*[1, -1, 1]
    me = bpy.data.meshes.new(name); me.vertices.add(3*k); me.vertices.foreach_set('co', q.ravel()); me.loops.add(3*k); me.loops.foreach_set('vertex_index', np.arange(3*k)); me.polygons.add(k); me.polygons.foreach_set('loop_start', np.arange(0, 3*k, 3)); me.polygons.foreach_set('loop_total', np.full(k, 3)); me.update()
    u = me.uv_layers.new(name='UV'); u.data.foreach_set('uv', uv.reshape(-1, 2).ravel()); ca = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER'); cc = c.reshape(-1, 3)
    if os.environ.get('CLAY'): cc = np.full_like(cc, .62)
    ca.data.foreach_set('color', np.concatenate([lin(cc), np.ones((3*k, 1))], 1).ravel())
    me.polygons.foreach_set('use_smooth', np.ones(k, bool)); me.use_auto_smooth = True; me.normals_split_custom_set(nn.tolist())
    if os.environ.get('CLAY'): kind = 'flat|r=.6'
    if kind not in mats: mats[kind] = material(kind)
    me.materials.append(mats[kind]); o = bpy.data.objects.new(name, me); sc.collection.objects.link(o)
B = lambda p: V((p[0]*3, -p[2]*3, p[1]*3))
VJ = os.path.join(os.path.dirname(a[0]), 'views.json'); VIEWS = json.load(open(VJ)); VIEWS.update(json.loads(os.environ.get('XVIEWS', '{}')))
cd = bpy.data.cameras.new('c'); cam = bpy.data.objects.new('c', cd); sc.collection.objects.link(cam); sc.camera = cam; cd.clip_start = .02; cd.sensor_fit = 'VERTICAL'
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; nt = w.node_tree; bg = next(n for n in nt.nodes if n.type == 'BACKGROUND')
tc, sx, rp, mr = [nt.nodes.new('ShaderNode'+k) for k in ('TexCoord', 'SeparateXYZ', 'ValToRGB', 'MapRange')]; mr.inputs[1].default_value = -1
for x, y in ((tc.outputs['Generated'], sx.inputs[0]), (sx.outputs[2], mr.inputs[0]), (mr.outputs[0], rp.inputs[0]), (rp.outputs[0], bg.inputs[0])): nt.links.new(x, y)
e = rp.color_ramp.elements; e[0].position = .47; e[0].color = (.16, .16, .15, 1); e[1].position = .5; e[1].color = (.85, .88, .9, 1); x = e.new(1.); x.color = (.34, .5, .8, 1); bg.inputs[1].default_value = E('SKY', 1)
l = bpy.data.lights.new('s', 'SUN'); l.energy = E('SUN', 3); l.angle = .01; l.color = (1, .96, .9); o = bpy.data.objects.new('s', l); sc.collection.objects.link(o)
az, el = math.radians(E('AZ', 150)), math.radians(E('EL', 50)); d = -V((math.sin(az)*math.cos(el), math.cos(az)*math.cos(el), math.sin(el))); o.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()   # AZ 0 = sun straight ahead, 90 = from the right
sc.render.engine = 'BLENDER_EEVEE'; ee = sc.eevee; ee.taa_render_samples = 48; ee.shadow_cascade_size = '4096'; ee.use_soft_shadows = True; ee.use_gtao = False; ee.use_ssr = False; l.shadow_cascade_max_distance = 12; l.use_contact_shadow = False; l.shadow_buffer_bias = .02
sc.render.resolution_x, sc.render.resolution_y = W, H; sc.view_settings.view_transform = 'Standard'; sc.view_settings.exposure = E('EXP', 0); sc.render.image_settings.file_format = 'PNG'
for v in views:
    q = VIEWS[v]; ey = q['eye']; cam.location = B(ey)
    t = q.get('at')
    if t is None: dn, yw = math.radians(q.get('down', 0)), math.radians(q.get('yaw', 0)); t = (ey[0]+math.sin(yw)*math.cos(dn), ey[1]-math.sin(dn), ey[2]-math.cos(yw)*math.cos(dn))
    cam.rotation_euler = (B(t)-B(ey)).to_track_quat('-Z', 'Y').to_euler(); cd.angle = math.radians(q.get('fov', 60)); hide = q.get('hide', [])
    for ob in bpy.data.objects:
        if ob.type == 'MESH': ob.hide_render = any(h in ob.name for h in hide)
    sc.render.filepath = out+'_'+v+'.png'; bpy.ops.render.render(write_still=True); print('WROTE', v)

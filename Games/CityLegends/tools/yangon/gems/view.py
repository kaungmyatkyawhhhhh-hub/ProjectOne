"""blender -b --factory-startup --python view.py -- <out folder> [names]   pictures of the finished hall (EEVEE, back faces hidden as in Roblox), scene.pkl from build.py"""
import bpy, math, os, sys, pickle
from mathutils import Vector as V, Matrix
D = os.path.dirname(os.path.abspath(__file__)); IMP = os.path.normpath(os.path.join(D, '..', '..', '..', 'imports', 'gems')); a = sys.argv[sys.argv.index('--') + 1:]; OUT = a[0]; WANT = a[1:]
os.makedirs(OUT, exist_ok=True); meshes, scene = pickle.load(open(os.path.join(os.environ.get('GEMS_TMP', D), 'scene.pkl'), 'rb')); B = lambda p: V((p[0], -p[2], p[1])); BM = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
def lin(c): return tuple(((x / 255 + .055) / 1.055) ** 2.4 if x > 10 else x / 255 / 12.92 for x in c)
sc = bpy.context.scene
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
MAT = {}
def img(n): return bpy.data.images.load(os.path.join(IMP, n + '.png'), check_existing=True)
def mat(tex):
    if tex in MAT: return MAT[tex]
    m = bpy.data.materials.new(tex); m.use_nodes = True; m.use_backface_culling = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); vc = nt.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Col'; b.inputs['Roughness'].default_value = .55; b.inputs['Specular'].default_value = .3; src = vc.outputs[0]
    f = dict(atlas='gems_atlas', ceiling='gems_ceiling', terrazzo='gems_terrazzo', granite='gems_granite').get(tex)
    if f:
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = img(f); mx = nt.nodes.new('ShaderNodeMixRGB'); mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1; nt.links.new(t.outputs[0], mx.inputs[1]); nt.links.new(vc.outputs[0], mx.inputs[2]); src = mx.outputs[0]
    if tex in ('terrazzo', 'granite'): b.inputs['Roughness'].default_value = .22; b.inputs['Specular'].default_value = .45
    if tex == 'glow': nt.links.new(src, b.inputs['Emission']); b.inputs['Emission Strength'].default_value = 1.0; b.inputs['Base Color'].default_value = (0, 0, 0, 1)
    else: nt.links.new(src, b.inputs['Base Color'])
    if tex == 'glass': b.inputs['Alpha'].default_value = .16; b.inputs['Roughness'].default_value = .05; m.blend_method = 'BLEND'; m.shadow_method = 'NONE'
    MAT[tex] = m; return m
ME = {}
for n, tex, T in meshes:
    me = bpy.data.meshes.new(n); v = [B(p) for t in T for p in t[0]]; me.from_pydata(v, [], [(i, i + 1, i + 2) for i in range(0, len(v), 3)]); uv = me.uv_layers.new(name='UV'); c = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER'); i = 0; N = []; w = (928 / 1024, 678 / 1024)
    k = dict(terrazzo=3., granite=6.).get(tex); uv = me.uv_layers['UV']; c = me.color_attributes['Col']
    for t in T:
        for j in range(3):
            u = (t[0][j][0] / k, t[0][j][2] / k) if k else (t[3][j] if t[3] else w); uv.data[i].uv = (u[0], 1 - u[1]); c.data[i].color = (*lin(t[2][j]), 1); N.append(B(t[1][j])); i += 1
    me.use_auto_smooth = True; me.normals_split_custom_set(N)
    for p in me.polygons: p.use_smooth = True
    me.materials.append(mat(tex)); ME[n] = me
for i, (n, w) in enumerate(scene):
    o = bpy.data.objects.new('%s_%d' % (n, i), ME[n]); sc.collection.objects.link(o); o.matrix_world = BM @ Matrix(w) @ BM.inverted()
KITX = {}; x_ = 400.
for n, w_ in (('Stall', 13), ('StallB', 13), ('Column', 4), ('MosaicColumn', 4), ('Statue', 3), ('Tree', 4), ('Stool', 2.5), ('HeartGem', 2.5)):
    x_ += w_ / 2; KITX[n] = x_
    for q in {'Stall': ('StallBody', 'SideGlass', 'CaseGlass', 'Tubes', 'StonesA'), 'StallB': ('StallBody', 'SideGlass', 'CaseGlass', 'Tubes', 'StonesB')}.get(n, (n,)): o = bpy.data.objects.new('Kit%s_0' % q, ME[q]); sc.collection.objects.link(o); o.location = B((x_, 1.5 if n == 'HeartGem' else 0, 0))
    x_ += w_ / 2 + 1.2
KM = (400 + x_) / 2; KW = x_ - 400
def point(p, e, col, r=1.2):
    l = bpy.data.lights.new('p', 'POINT'); l.energy = e; l.color = col; l.shadow_soft_size = r; l.use_shadow = False; o = bpy.data.objects.new('p', l); sc.collection.objects.link(o); o.location = B(p)
for x, z in ((-27, 7), (27, 7), (-27, 38), (27, 38), (0, 19), (0, 50)): point((x, 7.6, z), 900, (1, .985, .95))
for x, z in ((21.2, -25), (24, -35)): point((x, 8.4, z), 900, (1, .95, .86))
for dx in (-22, 0, 22):
    for z in (-14, 14): point((KM + dx, 14, z), 2600, (1, 1, 1))
sc.render.engine = 'BLENDER_EEVEE'; sc.eevee.taa_render_samples = 16; sc.view_settings.view_transform = 'Standard'; sc.eevee.use_ssr = True; sc.eevee.use_ssr_refraction = False
wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; bg = next(n for n in wd.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.93, .96, 1, 1); bg.inputs[1].default_value = .66
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; cam.clip_start = .05; cam.clip_end = 400
VIEWS = dict(owner=((14, 6.0, -11.5), (-6, 4.6, 34), 70, (1280, 720)), lobbyA=((17.4, 5.2, -36.5), (17.9, 4.9, -15), 62, (1280, 720)), lobbyB=((24.5, 5.0, -33.5), (20.5, 5.2, -15), 66, (1280, 720)), stall=((23.2, 5.0, 14.6), (35.4, 4.0, 18.6), 60, (1280, 720)), aisle=((14.4, 5.2, -9), (14.0, 5.0, 40), 66, (1280, 720)),
             heart=((7, 6.0, 41), (-1, 3.6, 55), 66, (1280, 720)), phone=((26.5, 8.2, -9.5), (30.6, 3.2, 14), 70, (1624, 750)), back=((-14, 6.5, 58), (8, 4, 0), 72, (1280, 720)), counter=((29.6, 4.8, 21.5), (34.2, 2.4, 19.8), 60, (1280, 720)), top=((2, 62, 10.0), (2, 0, 10.02), 80, (1200, 1200)), entrance=((24, 5.5, -46), (22, 5.4, -15), 60, (1280, 720)), wall=((8, 6, 8), (42, 5, 9), 72, (1280, 720)))
k = KW + 2; ks = (1800, 620)
VIEWS.update(kit_front=((KM, 6, -60), (KM, 6, 0), -k, ks), kit_back=((KM, 6, 60), (KM, 6, 0), -k, ks), kit_side=((400 - 40, 6, -.01), (400, 6, 0), -16, (1000, 850)), kit_threequarter=((KM - 26, 22, -44), (KM, 4.4, 0), 50, ks),
             stall_front=((KITX['Stall'], 4.2, -40), (KITX['Stall'], 4.2, 0), -14, (1400, 900)), stall_side=((KITX['Stall'] - 40, 4.2, 0), (KITX['Stall'], 4.2, 0), -14, (1400, 900)), stall_top=((KITX['Stall'], 40, .01), (KITX['Stall'], 0, 0), -14, (1400, 900)),
             col_front=((KITX['Column'], 6.4, -40), (KITX['Column'], 6.4, 0), -13.4, (600, 1300)), mos_front=((KITX['MosaicColumn'], 6.6, -40), (KITX['MosaicColumn'], 6.6, 0), -14, (600, 1300)),
             mural_wall=((21.2, 6.6, -26.2), (21.2, 6.6, -15), -43.5, (2000, 660)), room_front=((24, 6, -39), (22, 5.2, -15), 76, (1280, 720)), room_back=((-34, 9.5, 60), (6, 2, 10), 74, (1280, 720)), room_side=((-39.5, 7, 28), (0, 3.4, 28), 76, (1280, 720)), room_threequarter=((-62, 62, -62), (0, 0, 10), 50, (1400, 1000)), section=((0, 6, -12.9), (0, 6, 0), -86, (2000, 330)))
for n, (e, t, fov, size) in VIEWS.items():
    if WANT and n not in WANT: continue
    sc.render.resolution_x, sc.render.resolution_y = size; co.location = B(e); co.rotation_euler = (B(t) - B(e)).to_track_quat('-Z', 'Y').to_euler(); cam.type = 'ORTHO' if fov < 0 else 'PERSP'; cam.ortho_scale = -fov if fov < 0 else 1; cam.angle = math.radians(max(fov, 10)); cam.clip_start = 12 if n in ('kit_side',) else .05; hide = ('Ceiling', 'Boards', 'Panels', 'PanelFrames', 'Signs') if n in ('top', 'room_threequarter') else ()
    for o in sc.objects: o.hide_render = o.name.rsplit('_', 1)[0] in hide
    sc.render.image_settings.file_format = 'PNG'; sc.render.filepath = os.path.join(OUT, n + '.png'); bpy.ops.render.render(write_still=True); print('SHOT', n)

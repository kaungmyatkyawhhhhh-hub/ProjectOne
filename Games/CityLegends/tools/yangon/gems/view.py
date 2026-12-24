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
    k = dict(terrazzo=4., granite=6.).get(tex); uv = me.uv_layers['UV']; c = me.color_attributes['Col']
    for t in T:
        for j in range(3):
            u = (t[0][j][0] / k, t[0][j][2] / k) if k else (t[3][j] if t[3] else w); uv.data[i].uv = (u[0], 1 - u[1]); c.data[i].color = (*lin(t[2][j]), 1); N.append(B(t[1][j])); i += 1
    me.use_auto_smooth = True; me.normals_split_custom_set(N)
    for p in me.polygons: p.use_smooth = True
    me.materials.append(mat(tex)); ME[n] = me
for i, (n, w) in enumerate(scene):
    o = bpy.data.objects.new('%s_%d' % (n, i), ME[n]); sc.collection.objects.link(o); o.matrix_world = BM @ Matrix(w) @ BM.inverted()
def point(p, e, col, r=1.2):
    l = bpy.data.lights.new('p', 'POINT'); l.energy = e; l.color = col; l.shadow_soft_size = r; l.use_shadow = False; o = bpy.data.objects.new('p', l); sc.collection.objects.link(o); o.location = B(p)
for x, z in ((-27, 7), (27, 7), (-27, 38), (27, 38), (0, 19), (0, 50)): point((x, 10.3, z), 1500, (1, .985, .95))
for x, z in ((21.2, -25), (24, -35)): point((x, 11.2, z), 700, (1, .95, .86))
sc.render.engine = 'BLENDER_EEVEE'; sc.eevee.taa_render_samples = 16; sc.view_settings.view_transform = 'Standard'; sc.eevee.use_ssr = True; sc.eevee.use_ssr_refraction = False
wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; bg = next(n for n in wd.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.93, .96, 1, 1); bg.inputs[1].default_value = .5
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; cam.clip_start = .05; cam.clip_end = 400
VIEWS = dict(owner=((14, 6.0, -11.5), (-6, 4.6, 34), 70, (1280, 720)), lobbyA=((17.4, 5.2, -36.5), (17.9, 4.9, -15), 62, (1280, 720)), lobbyB=((24.5, 5.0, -33.5), (20.5, 5.2, -15), 66, (1280, 720)), stall=((23.2, 5.0, 14.6), (35.4, 4.0, 18.6), 60, (1280, 720)), aisle=((14.4, 5.2, -9), (14.0, 5.0, 40), 66, (1280, 720)),
             heart=((7, 6.0, 41), (-1, 3.6, 55), 66, (1280, 720)), phone=((26.5, 8.2, -9.5), (30.6, 3.2, 14), 70, (1624, 750)), back=((-14, 6.5, 58), (8, 4, 0), 72, (1280, 720)), counter=((29.6, 4.8, 21.5), (34.2, 2.4, 19.8), 60, (1280, 720)), top=((2, 62, 10.0), (2, 0, 10.02), 80, (1200, 1200)), entrance=((24, 5.5, -46), (22, 5.4, -15), 60, (1280, 720)), wall=((8, 6, 8), (42, 5, 9), 72, (1280, 720)))
for n, (e, t, fov, size) in VIEWS.items():
    if WANT and n not in WANT: continue
    sc.render.resolution_x, sc.render.resolution_y = size; co.location = B(e); co.rotation_euler = (B(t) - B(e)).to_track_quat('-Z', 'Y').to_euler(); cam.angle = math.radians(fov); hide = ('Ceiling', 'Boards', 'Panels', 'PanelFrames', 'Signs') if n == 'top' else ()
    for o in sc.objects: o.hide_render = o.name.rsplit('_', 1)[0] in hide
    sc.render.image_settings.file_format = 'PNG'; sc.render.filepath = os.path.join(OUT, n + '.png'); bpy.ops.render.render(write_still=True); print('SHOT', n)

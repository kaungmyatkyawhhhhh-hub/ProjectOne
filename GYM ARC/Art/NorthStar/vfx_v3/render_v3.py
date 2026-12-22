# Same camera, light and body for v2 and v3: gate views (front, back, side, three quarter), the play pose on a back, close-ups, grey.
import bpy, math, sys, os
from mathutils import Vector, Matrix, Quaternion
H = os.path.dirname(os.path.abspath(__file__)); rad = math.radians
SRC = {'v2': H + '/../vfx_v2/mesh/PolarisCompass.glb', 'v3': H + '/mesh/PolarisCompass_v3.glb'}
only = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['v2', 'v3']
def run(ver, grey=False):
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 48; sc.cycles.use_denoising = True; sc.view_settings.view_transform = 'Standard'
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = w.node_tree.nodes['Background']; bg.inputs[0].default_value = (.30, .29, .28, 1); bg.inputs[1].default_value = 1.0
    bpy.ops.import_scene.gltf(filepath=SRC[ver]); obs = {o.name.split('.')[0]: o for o in sc.objects if o.type == 'MESH'}
    for n, o in obs.items():
        o.rotation_mode = 'QUATERNION'; me = o.data; glow = any(k in n for k in ('Glow', 'ShardCore', 'Sigil'))
        m = me.materials[0]; b = next(q for q in m.node_tree.nodes if q.type == 'BSDF_PRINCIPLED'); c = tuple(b.inputs['Base Color'].default_value)
        L = dict(StarMain='FFC94D', StarLight='FFF3C4', Core='A6DBF7', CoreGlow='FFFFFF', RingA='FFC94D', RingANotch='FFF3C4', RingB='FFC94D', RingBNotch='A81E2E', Shard='FFC94D', ShardCore='FFFFFF', Sigil='FFC94D', SigilN='FFFFFF')[n[4:]]
        if ver == 'v3': c = (*[(int(L[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)], 1)
        for l in list(b.inputs['Base Color'].links): m.node_tree.links.remove(l)
        b.inputs['Roughness'].default_value = .38; b.inputs['Metallic'].default_value = 0
        if grey: c = (.45, .45, .45, 1)
        if glow and not grey: b.inputs['Emission Color'].default_value = c; b.inputs['Emission Strength'].default_value = 1.2
        elif me.color_attributes and not grey:  # corner colours multiply the part's Color, as in Roblox
            t = m.node_tree; a = t.nodes.new('ShaderNodeVertexColor'); a.layer_name = me.color_attributes[0].name; g = t.nodes.new('ShaderNodeGamma'); g.inputs[1].default_value = 2.2
            x = t.nodes.new('ShaderNodeVectorMath'); x.operation = 'MULTIPLY'; x.inputs[1].default_value = c[:3]
            t.links.new(a.outputs[0], g.inputs[0]); t.links.new(g.outputs[0], x.inputs[0]); t.links.new(x.outputs[0], b.inputs['Base Color'])
        b.inputs['Base Color'].default_value = c
    for n, e, loc in (('key', 900, (-6, -9, 9)), ('fill', 260, (9, -7, 2)), ('rim', 500, (3, 8, 7))):
        l = bpy.data.lights.new(n, 'AREA'); l.energy = e; l.size = 5; o = bpy.data.objects.new(n, l); sc.collection.objects.link(o); o.location = loc; o.rotation_euler = (-Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam
    tilt = {'v2': (58, 58), 'v3': (4, 34)}[ver]; back = {'v2': (0, .3), 'v3': (.34, 0)}[ver]; size = {'v2': 1.0, 'v3': 1.3}[ver]  # v3: same overall width on the back as v2
    def pose(a, b):
        for n, o in obs.items():
            hide = 'Shard' in n or 'Sigil' in n; o.hide_render = hide
            if 'RingA' in n: o.rotation_quaternion = Quaternion(Vector((-1, 0, 1)).normalized(), rad(a)) @ Quaternion((1, 0, 0, 0))
            if 'RingA' in n: o.location = (0, back[0], 0)
            if 'RingB' in n: o.rotation_quaternion = Quaternion(Vector((1, 0, 1)).normalized(), rad(b)); o.location = (0, back[1], 0)
    def shot(name, loc, at=(0, 0, 0), ortho=None, res=(640, 640), lens=50):
        cam.data.type = 'ORTHO' if ortho else 'PERSP'; cam.data.lens = lens
        if ortho: cam.data.ortho_scale = ortho
        cam.location = loc; cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); sc.render.resolution_x, sc.render.resolution_y = res
        sc.render.filepath = name; bpy.ops.render.render(write_still=True)
    G = H + '/gate/'; pose(*tilt)
    if grey: shot(G + 'grey_three_quarter.png', (-6, -9, 4), ortho=6.4); return
    if ver == 'v3':
        for n, l in (('front', (0, -12, 0)), ('back', (0, 12, 0)), ('side', (12, 0, 0)), ('three_quarter', (-6, -9, 4))): shot(f'{H}/mesh/polaris_v3_{n}.png', l, ortho=6.4)
        shot(G + 'close_hub.png', (-1.2, -5, 1.2), ortho=2.2); shot(G + 'close_ring.png', (-3.2, -5, 3.2), (-1.7, 0, 1.7), ortho=1.9)
        for n, o in obs.items(): o.hide_render = 'Shard' not in n
        shot(G + 'close_shard.png', (-1.5, -5, .8), ortho=1.7); pose(*tilt)
    # play pose: behind a 5'0" to 6'6" sized grey body, the compass 1.9 off the back
    k = .36 * size
    for o in obs.values(): o.scale = (k * 1.19,) * 3; o.location = Vector(o.location) * k * 1.19
    gm = bpy.data.materials.new('body'); gm.use_nodes = True; gm.node_tree.nodes['Principled BSDF'].inputs[0].default_value = (.16, .16, .17, 1)
    def box(c, s): bpy.ops.mesh.primitive_cube_add(size=1, location=c); q = bpy.context.object; q.scale = s; q.data.materials.append(gm)
    box((0, 2.0, .25), (2, 1, 2)); box((-1.5, 2.0, .25), (1, 1, 2)); box((1.5, 2.0, .25), (1, 1, 2)); box((-.5, 2.0, -1.75), (.98, 1, 2)); box((.5, 2.0, -1.75), (.98, 1, 2)); box((0, 2.0, 1.85), (1.2, 1.1, 1.2))
    shot(G + ver + '_play.png', (3.2, -11, 3), (0, .8, -.1), res=(640, 640), lens=62); shot(G + ver + '_phone.png', (3.2, -17, 4.5), (0, .8, -.1), res=(180, 180), lens=50)
    shot(G + ver + '_near.png', (-1.8, -5.5, 1.4), (0, 0, 0), res=(640, 640), lens=62)
for v in only: run(v)
if 'v3' in only: run('v3', True)

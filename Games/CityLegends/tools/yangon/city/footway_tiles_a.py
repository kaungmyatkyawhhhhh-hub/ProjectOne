"""footway_tiles_a.py (28 Dec 2026): helpers of footway_tiles.py: our own dense little models, seen straight from the front
(x right, y up, z to the camera, metres), rendered as colour + normal pictures for the footway sheet."""
import bpy, math, os, random
from mathutils import Vector, Matrix

R = random.Random(28)


def wipe():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def mat(col, rough=.55, var=.18, scale=9., bump=.0, trans=0., name='m'):
    """a colour that is never flat: noise in the brightness and a little in the hue"""
    m = bpy.data.materials.new(name); m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    b = next(q for q in n if q.type == 'BSDF_PRINCIPLED')
    b.inputs['Roughness'].default_value = rough
    b.inputs['Specular'].default_value = .35
    co = n.new('ShaderNodeTexCoord'); nz = n.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = scale; nz.inputs['Detail'].default_value = 5
    l.new(co.outputs['Object'], nz.inputs['Vector'])
    oi = n.new('ShaderNodeObjectInfo'); hs = n.new('ShaderNodeHueSaturation'); rm = n.new('ShaderNodeMapRange')
    ad = n.new('ShaderNodeMath'); ad.operation = 'ADD'; l.new(nz.outputs['Fac'], ad.inputs[0]); l.new(oi.outputs['Random'], ad.inputs[1])
    rm.inputs[1].default_value, rm.inputs[2].default_value = .3, 1.7
    rm.inputs[3].default_value, rm.inputs[4].default_value = 1 - var * 2, 1 + var * 1.5
    l.new(ad.outputs[0], rm.inputs[0]); l.new(rm.outputs[0], hs.inputs['Value'])
    hs.inputs['Color'].default_value = (*[c ** 2.2 for c in col], 1)
    l.new(hs.outputs[0], b.inputs['Base Color'])
    if trans:
        b.inputs['Subsurface'].default_value = 0
    if bump:
        bp = n.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump; bp.inputs['Distance'].default_value = .01
        l.new(nz.outputs['Fac'], bp.inputs['Height']); l.new(bp.outputs[0], b.inputs['Normal'])
    return m


def printed(cols, seed):
    """a snack packet's print: bands and a blob of colour, no words"""
    m = mat(cols[0], .32, .08, 14, .25)
    n, l = m.node_tree.nodes, m.node_tree.links
    hs = next(q for q in n if q.type == 'HUE_SAT')
    co = n.new('ShaderNodeTexCoord'); se = n.new('ShaderNodeSeparateXYZ'); l.new(co.outputs['Generated'], se.inputs[0])
    cr = n.new('ShaderNodeValToRGB'); cr.color_ramp.interpolation = 'CONSTANT'
    e = cr.color_ramp.elements
    lin = lambda c: (*[v ** 2.2 for v in c], 1)
    r = random.Random(seed)
    a = r.uniform(.12, .3)
    e[0].color = lin(cols[1]); e[1].position = a; e[1].color = lin(cols[0])
    for p, c in ((r.uniform(.55, .68), cols[2]), (r.uniform(.72, .8), cols[0]), (.93, cols[1])):
        q = e.new(p); q.color = lin(c)
    l.new(se.outputs['Y'], cr.inputs[0])
    gr = n.new('ShaderNodeTexNoise'); gr.noise_dimensions = '4D'; gr.inputs['Scale'].default_value = 3.1; gr.inputs['Detail'].default_value = 1.5; gr.inputs['W'].default_value = seed * 3.7
    l.new(co.outputs['Generated'], gr.inputs['Vector'])                       # (a loose picture of food: never a round disc, that reads as a flag)
    st = n.new('ShaderNodeMath'); st.operation = 'GREATER_THAN'; st.inputs[1].default_value = .57; l.new(gr.outputs['Fac'], st.inputs[0])
    mx = n.new('ShaderNodeMixRGB'); l.new(st.outputs[0], mx.inputs[0]); l.new(cr.outputs[0], mx.inputs[1]); mx.inputs[2].default_value = lin(cols[3])
    l.new(mx.outputs[0], hs.inputs['Color'])
    return m


def mesh(v, f, m, smooth=True, name='o'):
    me = bpy.data.meshes.new(name); me.from_pydata(v, [], f); me.update()
    if smooth:
        me.polygons.foreach_set('use_smooth', [True] * len(me.polygons))
    if m:
        me.materials.append(m)
    return me


def put(me, loc=(0, 0, 0), rot=(0, 0, 0), s=1., M=None):
    o = bpy.data.objects.new('o', me)
    o.matrix_world = M if M is not None else Matrix.LocRotScale(Vector(loc), __import__('mathutils').Euler(rot), Vector((s,) * 3 if not hasattr(s, '__len__') else s))
    bpy.context.scene.collection.objects.link(o)
    return o


def lathe(prof, n, m, axis='y', smooth=True):
    v = [(r * math.cos(a), y, r * math.sin(a)) for r, y in prof for a in [2 * math.pi * k / n for k in range(n)]]
    f = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(len(prof) - 1) for k in range(n)]
    f = [q[::-1] for q in f]
    return mesh(v, f, m, smooth)


def ball(a, b, c, m, dent=0., n=20):
    v, f = [], []
    for i in range(n + 1):
        t = math.pi * i / n
        for k in range(n):
            p = 2 * math.pi * k / n
            q = 1 - dent * math.exp(-(t / .35) ** 2)
            v.append((a * math.sin(t) * math.cos(p), b * math.cos(t) * q, c * math.sin(t) * math.sin(p)))
    f = [(i * n + (k + 1) % n, i * n + k, (i + 1) * n + k, (i + 1) * n + (k + 1) % n)[::-1] for i in range(n) for k in range(n)]
    return mesh(v, f, m)


def tube(pts, r, m, n=8, taper=None):
    v, f = [], []
    pts = [Vector(p) for p in pts]
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        u = d.cross(Vector((.13, .31, .94))).normalized(); w = d.cross(u)
        q = r * (taper(i / (len(pts) - 1)) if taper else 1)
        v += [tuple(p + (u * math.cos(a) + w * math.sin(a)) * q) for a in [2 * math.pi * k / n for k in range(n)]]
    f = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(len(pts) - 1) for k in range(n)]
    return mesh(v, f, m)


def leaf(L, W, m, bend=.5, fold=.25, tip=1.6, n=8):
    """a leaf along +y from its foot, bending back to -z... the picture side is +z"""
    v, f = [], []
    y = z = 0.
    for i in range(n + 1):
        t = i / n
        w = W / 2 * math.sin(math.pi * min(1, t ** (1 / tip) * .97 + .03)) ** .8 if i < n else .0004
        for s in (-1, 0, 1):
            v.append((s * w, y, z + abs(s) * w * fold))
        a = bend * t
        y += math.cos(a) * L / n; z -= math.sin(a) * L / n
    for i in range(n):
        for k in (0, 1):
            f.append((i * 3 + k, i * 3 + k + 1, i * 3 + k + 4, i * 3 + k + 3))
    return mesh(v, f, m)


def cushion(w, h, d, m, seed=0, n=12):
    """a puffed packet with crimped ends"""
    r = random.Random(seed); v, f = [], []
    k1, k2 = r.uniform(0, 6), r.uniform(0, 6)
    for j in range(n + 1):
        for i in range(n + 1):
            x, y = i / n * 2 - 1, j / n * 2 - 1
            e = max(0, 1 - abs(y / .86) ** 3) if abs(y) < .86 else 0
            z = d * (1 - abs(x) ** 3) * e * (1 + .18 * math.sin(4 * x + k1 + 2 * y)) + .0025 * math.sin(i * 2.4 + k2) * (1 - e)
            v.append((x * w / 2 * (1 - .07 * e), y * h / 2, z))
    for j in range(n):
        for i in range(n):
            q = j * (n + 1) + i
            f.append((q, q + 1, q + n + 2, q + n + 1))
    return mesh(v, f, m)


def shoot(name, w, h, px, out, sun=1.2, sky=1.0, bg=None, samples=72):
    """the piece, w x h metres round (0, 0), to <name>.png and <name>_n.png"""
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'; sc.cycles.samples = samples; sc.cycles.use_denoising = True; sc.cycles.device = 'CPU'
    sc.render.threads_mode = 'FIXED'; sc.render.threads = 6
    sc.render.film_transparent = True
    sc.render.resolution_x, sc.render.resolution_y = px, round(px * h / w)
    sc.view_settings.view_transform = 'Standard'
    wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True
    wd.node_tree.nodes['Background'].inputs[0].default_value = (1, 1, 1, 1); wd.node_tree.nodes['Background'].inputs[1].default_value = sky
    li = bpy.data.lights.new('s', 'SUN'); li.energy = sun; li.angle = .5
    lo = bpy.data.objects.new('s', li); sc.collection.objects.link(lo); lo.rotation_euler = (-.75, -.35, 0)      # from above, a little from the left
    cd = bpy.data.cameras.new('c'); cd.type = 'ORTHO'; cd.ortho_scale = max(w, h)
    co = bpy.data.objects.new('c', cd); sc.collection.objects.link(co); co.location = (0, 0, 20); sc.camera = co
    sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'
    sc.render.filepath = os.path.join(out, name + '.png'); bpy.ops.render.render(write_still=True)
    # the same view as a normal picture (the world's axes are the picture's)
    m = bpy.data.materials.new('n'); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links
    n.clear(); g = n.new('ShaderNodeNewGeometry'); a = n.new('ShaderNodeVectorMath'); a.operation = 'MULTIPLY_ADD'
    a.inputs[1].default_value = (.5,) * 3; a.inputs[2].default_value = (.5,) * 3
    e = n.new('ShaderNodeEmission'); o = n.new('ShaderNodeOutputMaterial')
    l.new(g.outputs['Normal'], a.inputs[0]); l.new(a.outputs[0], e.inputs[0]); l.new(e.outputs[0], o.inputs[0])
    sc.view_layers[0].material_override = m; sc.view_settings.view_transform = 'Raw'; sc.cycles.samples = 12; sc.cycles.use_denoising = False
    sc.render.filepath = os.path.join(out, name + '_n.png'); bpy.ops.render.render(write_still=True)

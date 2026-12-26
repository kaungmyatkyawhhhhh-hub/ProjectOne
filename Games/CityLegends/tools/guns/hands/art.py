"""Pictures for the robberies' hand games: blender -b --factory-startup --python tools/guns/hands/art.py [-- name ...]
  -> out/<name>.png, see-through: ring (stands still), wheel (turns), note1, note2, dye, bundle, cctv, cutter, bag. sheet.py puts them on one sheet."""
import bpy, math, os, sys, random
from mathutils import Vector as V, Matrix as M
D = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(D, 'out'); os.makedirs(OUT, exist_ok=True)
ask = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
def clean():
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 160; sc.cycles.use_denoising = True
    try:
        pr = bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type = 'OPTIX'; pr.get_devices(); [setattr(x, 'use', True) for x in pr.devices]; sc.cycles.device = 'GPU'
    except Exception as e: print('cpu', e)
    sc.render.film_transparent = True; sc.view_settings.view_transform = 'Standard'; sc.view_settings.look = 'None'; sc.render.image_settings.color_mode = 'RGBA'
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; nt = w.node_tree; bg = next(n for n in nt.nodes if n.type == 'BACKGROUND'); bg.inputs[1].default_value = .55
    g = nt.nodes.new('ShaderNodeTexGradient'); r = nt.nodes.new('ShaderNodeValToRGB'); m = nt.nodes.new('ShaderNodeMapping'); t = nt.nodes.new('ShaderNodeTexCoord')   # a studio: dark floor, bright top, one light strip (metal needs something to mirror)
    m.inputs['Rotation'].default_value = (0, math.radians(90), 0); m.inputs['Location'].default_value = (.5, 0, 0); m.inputs['Scale'].default_value = (.5, .5, .5); nt.links.new(t.outputs['Generated'], m.inputs[0]); nt.links.new(m.outputs[0], g.inputs[0]); nt.links.new(g.outputs[0], r.inputs[0]); nt.links.new(r.outputs[0], bg.inputs[0])
    c = r.color_ramp; c.elements[0].color = (.9, .93, 1, 1); c.elements[1].color = (.05, .055, .07, 1); e = c.elements.new(.42); e.color = (.16, .18, .22, 1); e = c.elements.new(.3); e.color = (1.5, 1.5, 1.5, 1)
    return sc
def mat(name, col, metal=0, rough=.4, img=None, emit=0, clear=0, bump=0, noise=0):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Metallic'].default_value = metal; b.inputs['Roughness'].default_value = rough; b.inputs['Clearcoat'].default_value = clear
    if emit: b.inputs['Emission'].default_value = (*col, 1); b.inputs['Emission Strength'].default_value = emit
    if img: i = nt.nodes.new('ShaderNodeTexImage'); i.image = bpy.data.images.load(os.path.join(D, img)); nt.links.new(i.outputs[0], b.inputs['Base Color'])
    if noise:
        n = nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = noise; n.inputs['Detail'].default_value = 8; mr = nt.nodes.new('ShaderNodeMapRange'); mr.inputs[3].default_value = rough - .1; mr.inputs[4].default_value = rough + .14; nt.links.new(n.outputs[0], mr.inputs[0]); nt.links.new(mr.outputs[0], b.inputs['Roughness'])
        if bump: bp = nt.nodes.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump; bp.inputs['Distance'].default_value = .02; nt.links.new(n.outputs[0], bp.inputs['Height']); nt.links.new(bp.outputs[0], b.inputs['Normal'])
    return m
def add(o, m=None, bev=0, seg=3, smooth=True):
    if m: o.data.materials.clear(); o.data.materials.append(m)
    if bev: b = o.modifiers.new('b', 'BEVEL'); b.width = bev; b.segments = seg; b.limit_method = 'ANGLE'; b.angle_limit = math.radians(35)
    if smooth and o.type == 'MESH':
        for p in o.data.polygons: p.use_smooth = True
        o.data.use_auto_smooth = True; o.data.auto_smooth_angle = math.radians(38)
    return o
def cyl(r, h, z=0, x=0, y=0, n=96, **k): bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=h, location=(x, y, z), vertices=n); return add(bpy.context.object, **k)
def box(s, at=(0, 0, 0), rot=(0, 0, 0), **k): bpy.ops.mesh.primitive_cube_add(size=1, location=at, rotation=rot); o = bpy.context.object; o.scale = s; bpy.ops.object.transform_apply(location=False, rotation=False, scale=True); return add(o, **k)
def torus(R, r, z, **k): bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, location=(0, 0, z), major_segments=120, minor_segments=24); return add(bpy.context.object, **k)
def lathe(prof, n=128, **k):       # prof = [(r, z)]
    vs, fs = [], []
    for i in range(n):
        a = 2 * math.pi * i / n; vs += [(r * math.cos(a), r * math.sin(a), z) for r, z in prof]
    L = len(prof)
    for i in range(n):
        for j in range(L - 1): a, b = i * L + j, ((i + 1) % n) * L + j; fs.append((a, b, b + 1, a + 1))
    me = bpy.data.meshes.new('l'); me.from_pydata(vs, [], fs); o = bpy.data.objects.new('l', me); bpy.context.collection.objects.link(o); bpy.context.view_layer.objects.active = o; return add(o, **k)
def text(s, size, at, rot, m, ext=.01, font='arialbd.ttf'):
    c = bpy.data.curves.new('t', 'FONT'); c.body = s; c.size = size; c.extrude = ext; c.align_x = 'CENTER'; c.align_y = 'CENTER'; f = os.path.join(os.environ.get('WINDIR', 'C:/Windows'), 'Fonts', font); c.font = bpy.data.fonts.load(f) if os.path.exists(f) else c.font
    o = bpy.data.objects.new('t', c); bpy.context.collection.objects.link(o); o.location = at; o.rotation_euler = rot; c.materials.append(m); return o
def light(at, to, size, power, col=(1, 1, 1)):
    l = bpy.data.lights.new('l', 'AREA'); l.size = size; l.energy = power; l.color = col; o = bpy.data.objects.new('l', l); bpy.context.collection.objects.link(o); o.location = at; o.rotation_euler = (V(to) - V(at)).to_track_quat('-Z', 'Y').to_euler()
def shot(sc, name, eye, at, wide, w, h, up='Y', roll=0):
    c = bpy.data.cameras.new('c'); o = bpy.data.objects.new('c', c); sc.collection.objects.link(o); sc.camera = o; c.type = 'ORTHO'; c.ortho_scale = wide; o.location = eye
    o.rotation_euler = (V(at) - V(eye)).to_track_quat('-Z', up).to_euler(); o.rotation_euler.rotate_axis('Z', math.radians(roll)); sc.render.resolution_x, sc.render.resolution_y = w, h; sc.render.filepath = os.path.join(OUT, name + '.png'); bpy.ops.render.render(write_still=True); print('done', name)
steel = lambda: mat('steel', (.34, .36, .39), 1, .34, noise=26, bump=.05)
dark = lambda: mat('dark', (.045, .05, .058), 1, .42, noise=40, bump=.08)
brass = lambda: mat('brass', (.78, .5, .17), 1, .24, noise=18)
def ring(sc):
    s, k, b = steel(), dark(), brass()
    lathe([(1.0, .0), (1.0, .14), (1.03, .2), (1.09, .23), (1.36, .23), (1.42, .2), (1.45, .13), (1.45, -.1)], m=s); lathe([(.0, .0), (1.0, .0)], m=k); lathe([(1.2, .232), (1.21, .245), (1.24, .245), (1.25, .232)], m=b)
    for i in range(12):
        a = math.radians(i * 30 + 15); x, y = 1.33 * math.cos(a), 1.33 * math.sin(a); cyl(.052, .06, .25, x, y, n=6, m=b, bev=.01, smooth=False)
    me = bpy.data.meshes.new('p'); me.from_pydata([(-.13, 1.4, .24), (.13, 1.4, .24), (0, 1.03, .24), (-.13, 1.4, .34), (.13, 1.4, .34), (0, 1.03, .3)], [], [(0, 2, 1), (3, 4, 5), (0, 1, 4, 3), (1, 2, 5, 4), (2, 0, 3, 5)]); o = bpy.data.objects.new('p', me); sc.collection.objects.link(o); add(o, mat('point', (1, .74, .2), .2, .3, emit=.5), .02, smooth=False)
    light((-3, 4, 6), (0, 0, 0), 3, 260); light((4, -2, 5), (0, 0, 0), 2, 60, (1, .8, .55)); shot(sc, 'ring', (0, 0, 8), (0, 0, 0), 3.0, 512, 512)
def wheel(sc):      # even light from all round: it turns
    s, k, b = steel(), dark(), brass(); w = mat('paint', (.95, .95, .92), 0, .5, emit=.35); r = mat('red', (.9, .16, .1), 0, .4, emit=.4)
    n = 360; pr = []
    vs, fs = [], []
    for i in range(n):
        a = 2 * math.pi * i / n; g = .965 + .022 * max(-1, min(1, 2.2 * math.cos(72 * a))); vs += [(g * math.cos(a), g * math.sin(a), .0), (g * math.cos(a), g * math.sin(a), .3), (.93 * math.cos(a), .93 * math.sin(a), .36), (.6 * math.cos(a), .6 * math.sin(a), .36), (.57 * math.cos(a), .57 * math.sin(a), .3), (0, 0, .3)]
    for i in range(n):
        for j in range(5): A, B = i * 6 + j, ((i + 1) % n) * 6 + j; fs.append((A, B, B + 1, A + 1))
    me = bpy.data.meshes.new('w'); me.from_pydata(vs, [], fs); o = bpy.data.objects.new('w', me); sc.collection.objects.link(o); me.materials.append(s); me.materials.append(k)
    for i, p in enumerate(me.polygons): p.material_index = 1 if i % 5 in (2,) else 0; p.use_smooth = i % 5 in (1, 3)
    for i in range(100):
        a = math.radians(90 - i * 3.6); big = i % 10 == 0; L = .085 if big else (.06 if i % 5 == 0 else .04); R = .915 - L / 2; box((L, .02 if big else .011, .01), (R * math.cos(a), R * math.sin(a), .365), (0, 0, a), m=r if i == 0 else w, smooth=False)
        if big: text(str(i), .125, (.745 * math.cos(a), .745 * math.sin(a), .362), (0, 0, a - math.pi / 2), r if i == 0 else w)
    lathe([(0, .62), (.1, .615), (.17, .58), (.2, .5), (.2, .3)], m=b); torus(.44, .05, .56, m=b)
    for i in range(3):
        a = math.radians(90 + i * 120); o = cyl(.042, .42, .54, .3 * math.cos(a), .3 * math.sin(a), n=32, m=b); o.rotation_euler = (0, math.pi / 2, a); bpy.ops.mesh.primitive_uv_sphere_add(radius=.095, location=(.5 * math.cos(a), .5 * math.sin(a), .58), segments=48, ring_count=24); add(bpy.context.object, mat('knob%d' % i, (.03, .03, .035), 0, .22, clear=1))
    for i in range(8): a = math.radians(i * 45); light((4 * math.cos(a), 4 * math.sin(a), 5), (0, 0, 0), 2.4, 46)
    shot(sc, 'wheel', (0, 0, 8), (0, 0, 0), 2.0, 512, 512)
def uvs(o, f):
    uv = o.data.uv_layers.new(name='u') if not o.data.uv_layers else o.data.uv_layers[0]
    for p in o.data.polygons:
        for li in p.loop_indices: uv.data[li].uv = f(o.data.vertices[o.data.loops[li].vertex_index].co, p.normal)
def note(name, bend, wide, eye, roll):
    sc = clean(); nx, ny = 48, 20; vs, fs = [], []; W, H = 2.28, 1.0
    for j in range(ny + 1):
        for i in range(nx + 1): u, v = i / nx - .5, j / ny - .5; vs.append((u * W, v * H, bend(u, v))); 
    for j in range(ny):
        for i in range(nx): a = j * (nx + 1) + i; fs.append((a, a + 1, a + nx + 2, a + nx + 1))
    me = bpy.data.meshes.new('n'); me.from_pydata(vs, [], fs); o = bpy.data.objects.new('n', me); sc.collection.objects.link(o); m = mat('n', (1, 1, 1), 0, .62, img='note.png'); add(o, m); uvs(o, lambda c, n: (c.x / W + .5, c.y / H + .5)); so = o.modifiers.new('s', 'SOLIDIFY'); so.thickness = .012
    light((-2, 3, 5), (0, 0, 0), 2, 260); light((3, -2, 3), (0, 0, 0), 2, 50, (1, .85, .6)); shot(sc, name, eye, (0, 0, .12), wide, 512, 320, roll=roll)
def brick(sc, at=(0, 0, 0), rot=0, red=False):
    W, L, H = 1.0, 2.28, .5; o = box((L, W, H), at, (0, 0, rot), bev=.035); o.data.materials.clear(); top, side = mat('top', (1, 1, 1), 0, .6, img='note.png'), mat('side', (1, 1, 1), 0, .7, img='bundle_side.png'); o.data.materials.append(top); o.data.materials.append(side)
    for p in o.data.polygons: p.material_index = 0 if abs(p.normal.z) > .5 else 1
    uvs(o, lambda c, n: (c.x / L + .5, c.y / W + .5) if abs(n.z) > .5 else ((c.x + c.y) / L + .5, c.z / H + .5)); box((.42, W + .03, H + .03), at, (0, 0, rot), m=mat('band', (.9, .87, .78) if not red else (.72, .05, .04), 0, .55), bev=.03)
def dye(sc):
    brick(sc, red=True); box((.62, .52, .2), (0, 0, .36), m=mat('case', (.02, .02, .024), 0, .35, clear=.6), bev=.05); bpy.ops.mesh.primitive_uv_sphere_add(radius=.12, location=(0, 0, .47), segments=48, ring_count=24); add(bpy.context.object, mat('lamp', (1, .04, .02), 0, .2, emit=5))
    random.seed(4); r = mat('ink', (.62, .01, .015), 0, .18, clear=1)
    for x, y, R in ((-.72, .2, .2), (-.86, -.12, .13), (.8, -.22, .18), (.66, .3, .11), (.95, .1, .08), (-.5, -.36, .08)): o = cyl(R, .03, .255, x, y, n=40, m=r, bev=.013); o.scale = (1.25, .85, 1)
    light((-2, 3, 5), (0, 0, 0), 2, 300); light((3, -2, 3), (0, 0, 0), 2, 90, (1, .5, .4)); shot(sc, 'dye', (1.0, -3.4, 5), (0, 0, .1), 2.75, 512, 320)
def bundle(sc): brick(sc); light((-2, 3, 5), (0, 0, 0), 2, 300); light((3, -2, 3), (0, 0, 0), 2, 70, (1, .85, .6)); shot(sc, 'bundle', (1.0, -3.4, 5), (0, 0, .02), 2.75, 512, 320)
def cctv(sc):
    w, k, s = mat('shell', (.78, .8, .82), 0, .32, clear=.5), mat('blk', (.02, .02, .025), 0, .25, clear=.8), steel()
    box((.92, 1.9, .74), (0, .25, 0), m=w, bev=.12, seg=6); box((1.08, 2.1, .07), (0, .12, .45), m=w, bev=.03); o = cyl(.33, .3, 0, 0, -.75, m=k, bev=.03); o.rotation_euler = (math.pi / 2, 0, 0)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.25, location=(0, -.84, 0), segments=64, ring_count=32); add(bpy.context.object, mat('lens', (.01, .015, .05), .3, .05, clear=1)); torus(.3, .028, 0, m=s); t = bpy.context.object; t.rotation_euler = (math.pi / 2, 0, 0); t.location = (0, -.91, 0)
    cyl(.09, .6, .75, 0, .5, m=s); cyl(.36, .1, 1.05, 0, .5, m=w, bev=.03); light((-3, -4, 4), (0, 0, 0), 2, 300); light((3, -3, 1), (0, 0, 0), 2, 90, (.6, .8, 1)); shot(sc, 'cctv', (2.4, -5, 1.0), (0, .1, .3), 2.45, 384, 352, up='Y')
def cutter(sc):      # a glazier's pen: brass and black, its tip at the origin
    b, k, s = brass(), mat('grip', (.03, .03, .035), 0, .5, noise=60, bump=.3), steel(); P = [(0, 0), (.03, .02), (.06, .22), (.11, .34)]; lathe(P, m=s); lathe([(.11, .34), (.15, .38), (.16, .62), (.13, .66)], m=b); lathe([(.13, .66), (.19, .74), (.2, 1.5), (.16, 1.62)], m=k)
    for z in range(6): torus(.198, .014, .84 + z * .11, m=k)
    lathe([(.16, 1.62), (.17, 1.66), (.17, 1.86), (.12, 2.0), (0, 2.04)], m=b); light((-3, -3, 4), (0, 0, 1), 2, 260); light((3, -2, 1), (0, 0, 1), 1.5, 110, (.6, .8, 1)); shot(sc, 'cutter', (0, -6, 1.02), (0, 0, 1.02), 2.2, 160, 512, up='Y')
def bag(sc):         # a holdall, open, notes showing: where the money flies to
    c, z, st = mat('cloth', (.12, .15, .2), 0, .8, noise=90, bump=.35), steel(), mat('strap', (.02, .022, .026), 0, .6)
    bpy.ops.mesh.primitive_cube_add(size=2); o = bpy.context.object; o.scale = (1.25, .62, .5); bpy.ops.object.transform_apply(scale=True)
    me = o.data; import bmesh; bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table(); top = max(bm.faces, key=lambda f: f.calc_center_median().z); r = bmesh.ops.inset_individual(bm, faces=[top], thickness=.16); bmesh.ops.translate(bm, verts=top.verts, vec=(0, 0, -.5)); bm.to_mesh(me); bm.free()
    add(o, c); sb = o.modifiers.new('s', 'SUBSURF'); sb.levels = sb.render_levels = 4
    for v in me.vertices: v.co.x *= 1.0 + .1 * (v.co.z < 0)
    for sgn in (-1, 1):
        cu = bpy.data.curves.new('h', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = .055; sp = cu.splines.new('BEZIER'); sp.bezier_points.add(2)
        for bp, p in zip(sp.bezier_points, ((-.5, sgn * .5, .05), (0, sgn * .62, .85), (.5, sgn * .5, .05))): bp.co = p; bp.handle_left_type = bp.handle_right_type = 'AUTO'
        h = bpy.data.objects.new('h', cu); sc.collection.objects.link(h); cu.materials.append(st)
    for i, (x, y, a) in enumerate(((-.55, .1, .2), (.1, -.08, -.25), (.62, .12, .35))):
        n0 = len(bpy.data.objects); brick(sc, (x, y, .32 + .05 * i), a)
        for q in list(bpy.data.objects)[-0:]: pass
    for q in [q for q in bpy.context.scene.objects if q.type == 'MESH' and q is not o]: q.scale = (.42, .5, .55)
    light((-3, -2, 5), (0, 0, 0), 2, 340); light((3, -3, 2), (0, 0, 0), 2, 120, (1, .85, .6)); light((0, -5, 1), (0, 0, 0), 3, 160, (.75, .85, 1)); shot(sc, 'bag', (1.3, -4.4, 3.4), (0, 0, .12), 2.75, 384, 320)
def gem(sc):         # a ruby (Mogok's own stone), cut as a brilliant
    import bmesh; bm = bmesh.new(); P = lambda n, r, z, o=0: [bm.verts.new((r * math.cos(2 * math.pi * (i + o) / n), r * math.sin(2 * math.pi * (i + o) / n), z)) for i in range(n)]
    P(8, .56, .36); P(8, .8, .24, .5); P(16, 1, .03); P(16, 1, -.03); P(8, .5, -.5, .5); P(1, 0, -.86); bmesh.ops.convex_hull(bm, input=bm.verts); bmesh.ops.dissolve_limit(bm, angle_limit=.03, verts=bm.verts, edges=bm.edges); me = bpy.data.meshes.new('g'); bm.to_mesh(me); o = bpy.data.objects.new('g', me); sc.collection.objects.link(o)
    random.seed(11); me.materials.clear()
    for q in range(9): me.materials.append(mat('r%d' % q, [(.16, 0, .015), (.3, 0, .03), (.45, .002, .045), (.62, .004, .06), (.8, .012, .085), (.95, .05, .13), (1, .16, .24), (1, .42, .48), (.09, 0, .01)][q], .25, .06, clear=1, emit=.12))
    n = 0
    for p in me.polygons: p.use_smooth = False; p.material_index = 4 if len(p.vertices) > 4 and p.normal.z > .9 else random.choice((0, 1, 1, 2, 2, 3, 3, 4, 5, 6, 7, 8))
    sc.cycles.max_bounces = 16; light((-2, -3, 4), (0, 0, 0), 1.2, 420); light((3, -1, 3), (0, 0, 0), 1, 260, (1, .8, .9)); light((0, 3, -3), (0, 0, 0), 2, 300, (1, .5, .6)); shot(sc, 'gem', (.3, -1.9, 4.4), (0, 0, -.1), 2.12, 384, 384)
B = {'gem': lambda: gem(clean()), 'ring': lambda: ring(clean()), 'wheel': lambda: wheel(clean()), 'note1': lambda: note('note1', lambda u, v: .22 * math.sin(u * 4.4 + .5) + .1 * v * u * 4, 2.72, (.5, -2.2, 5), 7), 'note2': lambda: note('note2', lambda u, v: .8 * (u + .12) ** 2 - .16 * math.sin(u * 7) + .4 * v * u, 3.5, (-1.6, -2.4, 4), -12),
     'dye': lambda: dye(clean()), 'bundle': lambda: bundle(clean()), 'cctv': lambda: cctv(clean()), 'cutter': lambda: cutter(clean()), 'bag': lambda: bag(clean())}
for n in ask or B: B[n]()

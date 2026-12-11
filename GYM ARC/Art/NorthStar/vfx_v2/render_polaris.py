# Review renders for the POLARIS COMPASS (before any Studio work). Rebuilds the pieces (build_polaris.py), then renders:
#   gate/r_part_<PART>_<front|side>.png   each part like the Gemini parts sheet (magenta background)
#   gate/r_<view>.png                     assembled on a blocky stand-in body with the serpent (v5 mesh) draped on the
#                                         shoulders: behind / side / front
#   gate/r_state_<STATE>.png              IDLE / LIFTING / UNLEASH / CRITICAL from behind (timing sheet)
# compose_polaris.py lays them out as GEMINI | RENDER sheets.
# Founder notes (10 Dec): star ~0.9 x torso height; rings <= ~1.3 x shoulder width; CRITICAL halo never covers the head
# from the back camera (here: 60% see-through); sigil only on UNLEASH / CRIT; flat SmoothPlastic + Neon only.
# Run: "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --python render_polaris.py
import bpy, math, os, sys
from mathutils import Vector, Matrix, Euler

HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 'build_polaris.py')).read())
G = os.path.join(HERE, 'gate')
scene = bpy.context.scene
PIECES = {o.name: o for o in scene.objects}

# ---------- render setup: EEVEE, flat look, magenta world (like the sheets) ----------
try:
    scene.render.engine = 'BLENDER_EEVEE'
except TypeError:
    pass
scene.render.resolution_x, scene.render.resolution_y = 700, 700
scene.view_settings.view_transform = 'Standard'
scene.eevee.use_bloom = True
scene.eevee.bloom_intensity = 0.04
w = bpy.data.worlds.new('W')
scene.world = w
w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND')
bg.inputs[0].default_value = (1, 0, 1, 1)
bg.inputs[1].default_value = 0.0  # magenta shows only as the backdrop (camera ray), lighting comes from the lamps
lp = w.node_tree.nodes.new('ShaderNodeLightPath')
mix = w.node_tree.nodes.new('ShaderNodeMixShader')
bgl = w.node_tree.nodes.new('ShaderNodeBackground')
bgl.inputs[0].default_value = (1, 0, 1, 1)
bgl.inputs[1].default_value = 1.0
amb = w.node_tree.nodes.new('ShaderNodeBackground')
amb.inputs[0].default_value = (0.55, 0.55, 0.6, 1)
amb.inputs[1].default_value = 0.6
out = next(n for n in w.node_tree.nodes if n.type == 'OUTPUT_WORLD')
w.node_tree.links.new(lp.outputs['Is Camera Ray'], mix.inputs[0])
w.node_tree.links.new(amb.outputs[0], mix.inputs[1])
w.node_tree.links.new(bgl.outputs[0], mix.inputs[2])
w.node_tree.links.new(mix.outputs[0], out.inputs[0])


def lamp(name, rot, energy):
    l = bpy.data.lights.new(name, 'SUN')
    l.energy = energy
    o = bpy.data.objects.new(name, l)
    scene.collection.objects.link(o)
    o.rotation_euler = Euler([math.radians(a) for a in rot])
    return o


lamp('Key', (50, 0, -35), 3.2)
lamp('Fill', (60, 0, 150), 1.2)
lamp('Back', (60, 0, 200), 1.0)

cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
scene.collection.objects.link(cam)
scene.camera = cam


def shoot(path, target, direction, ortho=None, dist=12, lens=50):
    d = Vector(direction).normalized()
    cam.location = Vector(target) + d * dist
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    if ortho:
        cam.data.type = 'ORTHO'
        cam.data.ortho_scale = ortho
    else:
        cam.data.type = 'PERSP'
        cam.data.lens = lens
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def only(names):
    for o in scene.objects:
        if o.type == 'MESH':
            o.hide_render = o.name not in names


# ---------- 1. parts, like the sheet (front = from -Y, side = from +X; sigil front = from above) ----------
PARTS = {'STAR': ['NSC_StarLight', 'NSC_StarMain'], 'CORE': ['NSC_Core', 'NSC_CoreGlow'], 'RING_A': ['NSC_RingA', 'NSC_RingANotch'],
         'RING_B': ['NSC_RingB', 'NSC_RingBNotch'], 'SHARD': ['NSC_Shard', 'NSC_ShardCore'], 'SIGIL': ['NSC_Sigil', 'NSC_SigilN']}
SZ = {'STAR': 4.9, 'CORE': 1.25, 'RING_A': 6.3, 'RING_B': 5.4, 'SHARD': 1.45, 'SIGIL': 6.9}
scene.render.resolution_x, scene.render.resolution_y = 420, 420
for k, names in PARTS.items():
    only(names)
    if k == 'SIGIL':
        shoot(os.path.join(G, 'r_part_%s_front.png' % k), (0, 0, 0), (0, 0.0001, 1), ortho=SZ[k])
        shoot(os.path.join(G, 'r_part_%s_side.png' % k), (0, 0, 0), (0, -1, 0.0001), ortho=SZ[k])
    else:
        shoot(os.path.join(G, 'r_part_%s_front.png' % k), (0, 0, 0), (0, -1, 0), ortho=SZ[k])
        shoot(os.path.join(G, 'r_part_%s_side.png' % k), (0, 0, 0), (1, 0, 0), ortho=SZ[k])

# ---------- 2. stand-in body (blocky R15 proportions, studs; faces -Y, back = +Y) ----------
def cube(name, c, s, hexc):
    bpy.ops.mesh.primitive_cube_add(size=1, location=c)
    o = bpy.context.active_object
    o.name = name
    o.scale = s
    o.data.materials.append(mat(name + '_M', hexc))
    return o


BODY = '#A3A2A5'
body = [cube('B_LegL', (0.5, 0, 1), (1, 1, 2), BODY), cube('B_LegR', (-0.5, 0, 1), (1, 1, 2), BODY),
        cube('B_Torso', (0, 0, 3), (2, 1, 2), BODY), cube('B_ArmL', (1.5, 0, 3), (1, 1, 2), BODY),
        cube('B_ArmR', (-1.5, 0, 3), (1, 1, 2), BODY), cube('B_Head', (0, 0, 4.6), (1.2, 1.2, 1.2), BODY)]
for o in body:
    bpy.ops.object.select_all(action='DESELECT')
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    m = o.modifiers.new('bev', 'BEVEL')
    m.width, m.segments = 0.08, 2

# ---------- 3. the serpent (v5 mesh), draped: head on the RIGHT shoulder looking forward, tail down the LEFT front ----------
before = set(scene.objects)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, '..', '..', 'NorthStarDragon', 'mesh', 'NorthStarDragon_v5.glb'))
drag = [o for o in scene.objects if o not in before and o.type == 'MESH']
bpy.ops.object.select_all(action='DESELECT')
for o in drag:
    o.select_set(True)
bpy.context.view_layer.objects.active = drag[0]
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
bpy.ops.object.join()
dragon = bpy.context.active_object
dragon.name = 'Serpent'
ys = [v.co.y for v in dragon.data.vertices]
zs = [v.co.z for v in dragon.data.vertices]
print('serpent y', min(ys), max(ys), 'z', min(zs), max(zs))
DS = 0.5  # serpent scale for this body (in game: sized from the head)
# the glb's spine runs along -Y from the head (y max) to the tail; move the neck to the origin, scale, then bend on a curve
y0 = max(ys)
for v in dragon.data.vertices:
    v.co = Vector((v.co.x * DS, (v.co.y - y0) * DS, (v.co.z - (min(zs) + max(zs)) / 2) * DS))
pts = [(-1.15, -0.35, 4.32), (-1.05, 0.25, 4.38), (-0.55, 0.78, 4.45), (0.0, 0.9, 4.32), (0.6, 0.78, 4.45), (1.05, 0.2, 4.36),
       (1.12, -0.62, 3.75), (1.12, -0.7, 2.4)]
cd = bpy.data.curves.new('Drape', 'CURVE')
cd.dimensions = '3D'
sp = cd.splines.new('BEZIER')
sp.bezier_points.add(len(pts) - 1)
for bp, p in zip(sp.bezier_points, pts):
    bp.co = p
    bp.handle_left_type = bp.handle_right_type = 'AUTO'
curve = bpy.data.objects.new('Drape', cd)
pts_drape, sp_drape = pts, sp
scene.collection.objects.link(curve)
dragon.location = pts[0]
mm = dragon.modifiers.new('drape', 'CURVE')
mm.object, mm.deform_axis = curve, 'NEG_Y'
dragon.location = (0, 0, 0)
# (curve modifier maps the object's -Y distance onto the curve from its start: object origin = curve origin)

# ---------- 4. the compass on the back ----------
K = 1.8 / 4.2  # star 0.9 x torso height (2 studs)
STAR_C = Vector((0, 0.5 + 1.9, 3.15))  # (founder v2) 1.9 studs off the back and 0.4 lower: the serpent drapes ABOVE / in front of the top rays
comp = {}
for n in ['NSC_StarLight', 'NSC_StarMain', 'NSC_Core', 'NSC_CoreGlow', 'NSC_RingA', 'NSC_RingANotch', 'NSC_RingB', 'NSC_RingBNotch']:
    comp[n] = PIECES[n]
shard = [PIECES['NSC_Shard'], PIECES['NSC_ShardCore']]
sigil = [PIECES['NSC_Sigil'], PIECES['NSC_SigilN']]
extra = []


def place_compass(star_k=1.0, ring_spin=0.0, halo=0.0, shard_out=None, show_sigil=False, fx=None):
    for o in extra:
        bpy.data.objects.remove(o)
    extra.clear()
    face = Matrix.Rotation(math.pi, 4, 'Z')  # the compass front (-Y) faces away from the back (+Y)
    base = Matrix.Translation(STAR_C) @ face
    for n in ['NSC_StarLight', 'NSC_StarMain', 'NSC_Core', 'NSC_CoreGlow']:
        comp[n].matrix_world = base @ Matrix.Diagonal((K * star_k, K * star_k, K * star_k, 1))
    for n, tilt, sp_, sc in (('NSC_RingA', 1, 1.0, 1.3), ('NSC_RingANotch', 1, 1.0, 1.3), ('NSC_RingB', -1, -1.3, 1.2), ('NSC_RingBNotch', -1, -1.3, 1.2)):
        # gyroscope: each ring turned ~60 deg about the vertical + 15 deg forward; CRITICAL snaps them flat into a halo
        # (render v2) tilted about the two DIAGONALS of the star's face: from behind they read as two crossing ellipses
        ax = Vector((tilt, 0, 1)).normalized()
        gyro = Matrix.Rotation(math.radians(58) * (1 - halo), 4, ax) @ Matrix.Rotation(sp_ * ring_spin, 4, 'Y')
        s = K * (1 + (sc - 1) * halo)
        comp[n].matrix_world = base @ gyro @ Matrix.Diagonal((s, s, s, 1))
        comp[n].hide_render = False
    for n in ('NSC_RingA', 'NSC_RingANotch', 'NSC_RingB', 'NSC_RingBNotch'):
        for m_ in comp[n].data.materials:
            m_.blend_method = 'BLEND' if halo > 0 else 'OPAQUE'
            b = next(x for x in m_.node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
            b.inputs['Alpha'].default_value = 0.4 if halo > 0 else 1.0  # CRITICAL halo: 60% see-through over the head
    for o in shard + sigil:
        o.hide_render = True
    if shard_out is not None:
        for i in range(8):
            a = math.radians(45 * i)
            L = (2.1 if i % 2 == 0 else 1.68) + shard_out
            for src in shard:
                c = src.copy()
                c.data = src.data
                scene.collection.objects.link(c)
                c.hide_render = False
                pos = Vector((L * math.sin(a), 0, L * math.cos(a)))
                c.matrix_world = base @ Matrix.Diagonal((K, K, K, 1)) @ Matrix.Translation(pos) @ Matrix.Rotation(a, 4, 'Y')
                extra.append(c)
    if show_sigil:
        for src in sigil:
            src.hide_render = False
            src.matrix_world = Matrix.Translation((0, 0, 0.02)) @ Matrix.Rotation(math.pi, 4, 'Z') @ Matrix.Diagonal((K, K, K, 1))
    if fx:
        layers(fx, base, star_k, ring_spin, halo)


# ---------- Blade Ball layers (02 Blade Ball study.md): glow, glints, trails, wisps, dust, burst ----------
import random
from mathutils import Vector as V3


def fx_mat(name, strength=3.0):
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    at = nt.nodes.new('ShaderNodeVertexColor'); at.layer_name = 'Col'
    em = nt.nodes.new('ShaderNodeEmission'); em.inputs[1].default_value = strength
    tr = nt.nodes.new('ShaderNodeBsdfTransparent')
    mx = nt.nodes.new('ShaderNodeMixShader')
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    nt.links.new(at.outputs['Color'], em.inputs[0])
    nt.links.new(at.outputs['Alpha'], mx.inputs[0])
    nt.links.new(tr.outputs[0], mx.inputs[1]); nt.links.new(em.outputs[0], mx.inputs[2])
    nt.links.new(mx.outputs[0], out.inputs[0])
    m.blend_method = 'BLEND'; m.shadow_method = 'NONE'; m.use_backface_culling = False
    return m


def fx_obj(name, verts, faces, cols, strength=3.0):
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    ca = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for i, c in enumerate(cols):
        ca.data[i].color = c
    o = bpy.data.objects.new(name, me)
    scene.collection.objects.link(o)
    o.data.materials.append(fx_mat('FX_%s' % strength, strength))
    extra.append(o)
    return o


def lin(c):
    return tuple((x / 255) ** 2.2 for x in c)


GOLD, ICE, WHITE, MINT, RED = lin((255, 201, 77)), lin((207, 239, 255)), (1, 1, 1), lin((150, 255, 210)), lin((224, 38, 58))


def star4(M, p, size, col, a=1.0, strength=6.0, thin=0.16):
    """a 4-point lens sparkle (white core) in the local XZ plane at p, transformed by M"""
    vs, fs, cs = [], [], []
    c0 = len(vs)
    vs.append(M @ V3(p)); cs.append((1, 1, 1, a))
    for k in range(8):
        ang = math.pi / 4 * k
        r = size if k % 2 == 0 else size * thin
        vs.append(M @ (V3(p) + V3((r * math.sin(ang), -0.01, r * math.cos(ang)))))
        cs.append((*col, a * (0.9 if k % 2 == 0 else 1)))
    for k in range(8):
        fs.append([c0, c0 + 1 + k, c0 + 1 + (k + 1) % 8])
    return fx_obj('FX_star', vs, fs, cs, strength)


def ribbon(M, pts, widths, cols, normal=(0, 1, 0), strength=3.0):
    """a flat ribbon through local pts (width across, in the plane whose normal is given), per-point colour + alpha"""
    vs, fs, cs = [], [], []
    n = V3(normal)
    for i, p in enumerate(pts):
        t = V3(pts[min(i + 1, len(pts) - 1)]) - V3(pts[max(i - 1, 0)])
        w = t.cross(n)
        w = w.normalized() * widths[i] / 2 if w.length > 1e-6 else V3((0, 0, widths[i] / 2))
        vs += [M @ (V3(p) + w), M @ (V3(p) - w)]
        cs += [cols[i], cols[i]]
    for i in range(len(pts) - 1):
        fs.append([2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2])
    return fx_obj('FX_ribbon', vs, fs, cs, strength)


def mixc(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def layers(fx, base, star_k, ring_spin, halo):
    rnd = random.Random(7)
    M = base @ Matrix.Diagonal((K * star_k, K * star_k, K * star_k, 1))  # compass local (studs of the 4.2 star)
    R = 2.1
    # 1. soft glow disc behind the star (radial: bright centre -> 0)
    vs, fs, cs = [M @ V3((0, 0.35, 0))], [], [(*mixc(WHITE, GOLD, 0.6), 0.38)]
    for k in range(32):
        ang = 2 * math.pi * k / 32
        vs.append(M @ V3((R * 1.35 * math.sin(ang), 0.35, R * 1.35 * math.cos(ang)))); cs.append((*GOLD, 0.0))
        fs.append([0, 1 + k, 1 + (k + 1) % 32])
    fx_obj('FX_glow', vs, fs, cs, 1.4)
    # 2. idle glint on the N ray tip (4-point lens sparkle)
    star4(M, (0, -0.3, R * 1.02), 0.7 if fx != 'IDLE' else 0.55, ICE, 1.0, 8.0)
    # 3. ray-tip trails while the star turns (LIFTING / UNLEASH): arcs behind the 4 long tips, white -> gold -> clear
    if fx in ('LIFTING', 'UNLEASH', 'CRITICAL'):
        for i in range(4):
            a0 = math.radians(90 * i)
            pts, wd, cl = [], [], []
            for j in range(14):
                t = j / 13
                ang = a0 - math.radians(48) * t  # trails behind (the star turns clockwise from behind)
                pts.append((R * 0.98 * math.sin(ang), -0.05, R * 0.98 * math.cos(ang)))
                wd.append(0.32 * (1 - t) + 0.02)
                cl.append((*mixc(WHITE, GOLD, min(1, t * 1.6)), 0.95 * (1 - t) ** 1.3))
            ribbon(M, pts, wd, cl, (0, 1, 0), 5.0)
    # 4. wisps: thin white-gold ribbons spiralling round ring A (along its own tilted frame)
    ax = V3((1, 0, 1)).normalized()
    RM = base @ Matrix.Rotation(math.radians(58) * (1 - halo), 4, ax) @ Matrix.Rotation(ring_spin, 4, 'Y') @ Matrix.Diagonal((K, K, K, 1))
    nw = 1 if fx == 'IDLE' else 2
    for w in range(nw):
        pts, wd, cl = [], [], []
        start = rnd.random() * 2 * math.pi
        for j in range(30):
            t = j / 29
            ang = start + math.radians(200) * t
            rr = 2.6 + 0.22 * math.sin(t * 6 * math.pi + w)
            pts.append((rr * math.sin(ang), 0.22 * math.cos(t * 6 * math.pi + w), rr * math.cos(ang)))
            wd.append(0.09 * math.sin(math.pi * t) + 0.01)
            cl.append((*mixc(WHITE, GOLD, t), 0.85 * math.sin(math.pi * t)))
        ribbon(RM, pts, wd, cl, (0, 1, 0), 4.0)
    # 5. sparkle dust (4-point stars): idle few, lifting more, unleash most
    n = {'IDLE': 8, 'LIFTING': 16, 'UNLEASH': 26, 'CRITICAL': 26}[fx]
    for _ in range(n):
        ang = rnd.random() * 2 * math.pi
        r = R * (0.8 + rnd.random() * 0.9)
        p = (r * math.sin(ang), -0.2 - rnd.random() * 0.6, r * math.cos(ang))
        star4(M, p, 0.08 + rnd.random() * 0.14, [GOLD, ICE, WHITE][rnd.randrange(3)], 0.9, 6.0)
    # 6. UNLEASH burst: ONE white 4-point flash + a horizontal lens streak + a gold shockwave ring + lingering dust
    if fx in ('UNLEASH', 'CRITICAL'):
        star4(M, (0, -0.55, 0), 1.7 if fx == 'UNLEASH' else 2.2, mixc(ICE, GOLD, 0.4), 1.0, 7.0, 0.12)
        ribbon(M, [(-4.6, -0.5, 0), (0, -0.5, 0), (4.6, -0.5, 0)], [0.0, 0.16, 0.0], [(*ICE, 0.0), (1, 1, 1, 1.0), (*ICE, 0.0)], (0, 1, 0), 8.0)
        pts, wd, cl = [], [], []
        RR = R * (2.0 if fx == 'UNLEASH' else 2.5)
        for j in range(49):
            ang = 2 * math.pi * j / 48
            pts.append((RR * math.sin(ang), -0.1, RR * math.cos(ang)))
            wd.append(0.24)
            cl.append((*mixc(WHITE, GOLD, 0.8), 0.5))
        ribbon(M, pts, wd, cl, (0, 1, 0), 3.0)
    # 7. serpent layers: sparkle dust off the head; while lifting an energy trail along the tail third
    hp = V3(pts_drape[0])
    for _ in range(3 if fx == 'IDLE' else 6):
        star4(Matrix.Translation(hp) @ Matrix.Rotation(math.pi, 4, 'Z'), (rnd.uniform(-0.5, 0.5), 0.3, rnd.uniform(-0.3, 0.6)),
              0.07 + rnd.random() * 0.1, [MINT, GOLD, WHITE][rnd.randrange(3)], 0.9, 6.0)
    if fx != 'IDLE':
        cu = sp_drape
        P = [V3(b.co) for b in cu.bezier_points]
        seg = []
        for i in range(len(P) - 1):
            a, b = P[i], P[i + 1]
            ha, hb = V3(cu.bezier_points[i].handle_right), V3(cu.bezier_points[i + 1].handle_left)
            for k in range(8):
                t = k / 8
                seg.append(((1 - t) ** 3) * a + 3 * ((1 - t) ** 2) * t * ha + 3 * (1 - t) * t * t * hb + t ** 3 * b)
        seg.append(P[-1])
        tail = seg[len(seg) // 3:]
        pts, wd, cl = [], [], []
        for j, p in enumerate(tail):
            t = j / (len(tail) - 1)
            off = (p - V3((0, 0, 3.6)))
            off = V3((off.x, off.y, 0)).normalized() * 0.42 if off.length > 1e-3 else V3()
            pts.append(p + off)
            wd.append(0.22 * (1 - t) + 0.03)
            cl.append((*mixc(GOLD, MINT, t), 0.8 * (1 - t * 0.85)))
        ribbon(Matrix.Identity(4), pts, wd, cl, (0, 0, 1), 4.0)

for o in scene.objects:
    if o.type == 'MESH':
        o.hide_render = False
scene.render.resolution_x, scene.render.resolution_y = 560, 700
place_compass(fx='IDLE')
TGT = (0, 0.3, 3.0)
shoot(os.path.join(G, 'r_behind.png'), TGT, (0, 1, 0.12), dist=13, lens=60)
shoot(os.path.join(G, 'r_side.png'), TGT, (1, 0.05, 0.12), dist=13, lens=60)
shoot(os.path.join(G, 'r_front.png'), TGT, (0, -1, 0.12), dist=13, lens=60)
shoot(os.path.join(G, 'r_three_quarter.png'), TGT, (0.8, 1, 0.35), dist=13, lens=60)
# ---------- 5. states (from behind, the game camera) ----------
STATES = {'IDLE': dict(fx='IDLE'), 'LIFTING': dict(star_k=1.15, ring_spin=0.9, fx='LIFTING'),
          'UNLEASH': dict(star_k=1.1, ring_spin=1.6, shard_out=1.8, show_sigil=True, fx='UNLEASH'),
          'CRITICAL': dict(star_k=1.35, halo=1.0, show_sigil=True, fx='CRITICAL')}
scene.eevee.bloom_intensity = 0.05
bgl.inputs[0].default_value = (0.32, 0.5, 0.78, 1)  # (state / phone renders) a game-like sky, so the glow is judged on a real backdrop
amb.inputs[0].default_value = (0.75, 0.8, 0.9, 1)
for k, kw in STATES.items():
    place_compass(**kw)
    scene.render.resolution_x, scene.render.resolution_y = 560, 700
    shoot(os.path.join(G, 'r_state_%s.png' % k), (0, 0.6, 2.9), (0, 1, 0.22), dist=14.5, lens=60)
    # phone check: the back camera at game distance, small (a 390x300 crop of an 844x390 phone)
    scene.render.resolution_x, scene.render.resolution_y = 390, 300
    shoot(os.path.join(G, 'r_phone_%s.png' % k), (0, 0, 3.2), (0.15, 1, 0.3), dist=14, lens=35)
print('RENDERS DONE')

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
scene.collection.objects.link(curve)
dragon.location = pts[0]
mm = dragon.modifiers.new('drape', 'CURVE')
mm.object, mm.deform_axis = curve, 'NEG_Y'
dragon.location = (0, 0, 0)
# (curve modifier maps the object's -Y distance onto the curve from its start: object origin = curve origin)

# ---------- 4. the compass on the back ----------
K = 1.8 / 4.2  # star 0.9 x torso height (2 studs)
STAR_C = Vector((0, 0.5 + 0.9, 3.55))  # 0.9 studs off the back, at the shoulder blades
comp = {}
for n in ['NSC_StarLight', 'NSC_StarMain', 'NSC_Core', 'NSC_CoreGlow', 'NSC_RingA', 'NSC_RingANotch', 'NSC_RingB', 'NSC_RingBNotch']:
    comp[n] = PIECES[n]
shard = [PIECES['NSC_Shard'], PIECES['NSC_ShardCore']]
sigil = [PIECES['NSC_Sigil'], PIECES['NSC_SigilN']]
extra = []


def place_compass(star_k=1.0, ring_spin=0.0, halo=0.0, shard_out=None, show_sigil=False):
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


for o in scene.objects:
    if o.type == 'MESH':
        o.hide_render = False
scene.render.resolution_x, scene.render.resolution_y = 560, 700
place_compass()
TGT = (0, 0.3, 3.0)
shoot(os.path.join(G, 'r_behind.png'), TGT, (0, 1, 0.12), dist=13, lens=60)
shoot(os.path.join(G, 'r_side.png'), TGT, (1, 0.05, 0.12), dist=13, lens=60)
shoot(os.path.join(G, 'r_front.png'), TGT, (0, -1, 0.12), dist=13, lens=60)
shoot(os.path.join(G, 'r_three_quarter.png'), TGT, (0.8, 1, 0.35), dist=13, lens=60)
# ---------- 5. states (from behind, the game camera) ----------
STATES = {'IDLE': dict(), 'LIFTING': dict(star_k=1.15, ring_spin=0.9), 'UNLEASH': dict(star_k=1.1, ring_spin=1.6, shard_out=1.2, show_sigil=True),
          'CRITICAL': dict(star_k=1.35, halo=1.0, show_sigil=True)}
for k, kw in STATES.items():
    place_compass(**kw)
    shoot(os.path.join(G, 'r_state_%s.png' % k), (0, 0.3, 2.9), (0, 1, 0.22), dist=13.5, lens=60)
# ---------- 6. phone check: the back camera at game distance, small ----------
place_compass()
scene.render.resolution_x, scene.render.resolution_y = 390, 300
shoot(os.path.join(G, 'r_phone.png'), (0, 0, 3.2), (0.15, 1, 0.3), dist=14, lens=35)
print('RENDERS DONE')

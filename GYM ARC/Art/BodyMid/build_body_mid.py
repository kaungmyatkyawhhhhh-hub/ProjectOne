# GYM ARC: Mid-stage body prototype (handoff 13-14 Dec). One faceted low-poly mesh per R15 body part.
# Run: blender --background --python build_body_mid.py -- <out_dir> [render]
# Frames: each part is built in its own Roblox part-local frame converted to Blender (rbx x,y,z -> bl x,-z,y), so +Y = the
# character's front, +Z up. Sizes and joints are read from the game's MID_5ft8 rig (ServerStorage.ThumbnailScene, 14 Dec).
# Forms: every part = one base hull (the blocky R15 shape) + a few convex muscle hulls that overlap it, so the hull
# intersections make the shallow valleys. Owner rules: blocky R15 identity, connected muscle forms, faceted flat shading,
# hands = compact blocky fists with a readable wrist (owner, 14 Dec: the stage sheet's paddle hands "look super weird").
import bpy, bmesh, math, sys, os, random
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
OUT = argv[0] if argv else os.path.dirname(os.path.abspath(__file__))
DO_RENDER = len(argv) > 1 and argv[1] == 'render'
random.seed(7)

def rb(x, y, z):  # Roblox part-local -> Blender
    return Vector((x, -z, y))

# ---- rig (Roblox part-local values) ----
SIZE = {
    'Head': (1.196, 1.203, 1.198), 'UpperTorso': (1.997, 2.083, 1.111), 'LowerTorso': (1.652, 0.567, 0.998),
    'RightUpperArm': (0.664, 1.211, 0.813), 'RightLowerArm': (0.814, 1.031, 0.862), 'RightHand': (0.763, 1.064, 0.748),
    'RightUpperLeg': (0.667, 1.493, 0.824), 'RightLowerLeg': (0.711, 1.025, 0.882), 'RightFoot': (0.791, 0.508, 1.195),
}
for k in list(SIZE):
    if k.startswith('Right'): SIZE['Left' + k[5:]] = SIZE[k]
# (parent, child, C0 pos, C1 pos) from the rig's Motor6Ds
JOINTS = [
    ('LowerTorso', 'UpperTorso', (0, .138, .048), (0, -.807, .060)),
    ('UpperTorso', 'Head', (0, 1.006, .060), (0, -.586, 0)),
    ('UpperTorso', 'RightUpperArm', (1.0, .738, .060), (-.290, .435, -.024)),
    ('RightUpperArm', 'RightLowerArm', (.210, -.390, -.024), (.061, .435, 0)),
    ('RightLowerArm', 'RightHand', (.061, -.426, 0), (.015, .139, -.006)),
    ('LowerTorso', 'RightUpperLeg', (.500, -.316, .048), (.065, .491, .029)),
    ('RightUpperLeg', 'RightLowerLeg', (.065, -.440, .029), (.065, .494, .005)),
    ('RightLowerLeg', 'RightFoot', (.065, -.556, .005), (.065, .002, .100)),
]
for p, c, c0, c1 in list(JOINTS):
    if 'Right' in c:
        m = lambda v: (-v[0], v[1], v[2])
        JOINTS.append((p.replace('Right', 'Left'), c.replace('Right', 'Left'), m(c0), m(c1)))

# ---- colours ----
COL = {'Skin': (0.80, 0.47, 0.27), 'Tank': (0.10, 0.27, 0.27), 'Shorts': (0.20, 0.15, 0.13), 'Shoe': (0.90, 0.85, 0.75),
       'Sole': (0.18, 0.36, 0.36)}
MATS = {}
def mat(name):
    if name in MATS: return MATS[name]
    m = bpy.data.materials.new(name); m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    bsdf.inputs['Base Color'].default_value = (*COL[name], 1); bsdf.inputs['Roughness'].default_value = 0.8
    MATS[name] = m; return m

# ---- point-cloud shapes (Roblox local coords in, Blender out) ----
def ell(c, r, seg=8, rings=4, jit=0.05, squash_top=1.0):
    """faceted ellipsoid points: centre c, radii r (x, y, z in Roblox local)"""
    pts = []
    for i in range(1, rings):
        t = math.pi * i / rings; y = math.cos(t); s = math.sin(t)
        off = (i % 2) * math.pi / seg  # stagger alternate rings -> triangle facets
        for j in range(seg):
            a = 2 * math.pi * j / seg + off
            k = 1 + random.uniform(-jit, jit)
            yy = y * (squash_top if y > 0 else 1)
            pts.append(rb(c[0] + r[0] * s * math.cos(a) * k, c[1] + r[1] * yy * k, c[2] + r[2] * s * math.sin(a) * k))
    pts.append(rb(c[0], c[1] + r[1] * squash_top, c[2])); pts.append(rb(c[0], c[1] - r[1], c[2]))
    return pts

def box(c, s, bev=0.06):
    """chamfered box points (blocky R15 parts): centre, full size"""
    hx, hy, hz = s[0] / 2, s[1] / 2, s[2] / 2; pts = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                pts += [rb(c[0] + sx * (hx - bev), c[1] + sy * hy, c[2] + sz * (hz - bev)),
                        rb(c[0] + sx * hx, c[1] + sy * (hy - bev), c[2] + sz * (hz - bev)),
                        rb(c[0] + sx * (hx - bev), c[1] + sy * (hy - bev), c[2] + sz * hz)]
    return pts

def ring_stack(rows):
    """loft-like hull points: rows of (y, half width x, front z, back z, centre x) octagon rings"""
    pts = []
    for y, hx, zf, zb, cx in rows:
        for a in range(8):
            ang = 2 * math.pi * a / 8 + math.pi / 8
            x = cx + hx * math.cos(ang); zr = zf if math.sin(ang) < 0 else zb
            pts.append(rb(x, y, zr * math.sin(ang)))
    return pts

# ---- mesh building ----
def hull_into(bm, pts, mi):
    tmp = bmesh.new()
    vs = [tmp.verts.new(p) for p in pts]
    bmesh.ops.convex_hull(tmp, input=vs)
    for f in list(tmp.faces):
        pass
    loose = [v for v in tmp.verts if not v.link_faces]
    bmesh.ops.delete(tmp, geom=loose, context='VERTS')
    bmesh.ops.triangulate(tmp, faces=tmp.faces[:])
    m = {}
    for v in tmp.verts: m[v] = bm.verts.new(v.co)
    for f in tmp.faces:
        try:
            nf = bm.faces.new([m[v] for v in f.verts]); nf.material_index = mi
        except ValueError:
            pass
    tmp.free()

PAINT = {}   # part -> fn(local roblox x, y, z) -> material name (colour regions by face centre = whole facet runs)
TARGET = {}  # part -> triangle target after the fuse (parts not listed keep their raw hulls: head, feet)
def make_part(name, pieces):
    """pieces: list of (points, material name). Listed parts: hulls fused by a voxel union, then decimated to TARGET."""
    me = bpy.data.meshes.new(name); ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    names = []
    for _, mn in pieces:
        if mn not in names: names.append(mn)
    if name in PAINT:
        for mn in ('Skin', 'Tank', 'Shorts', 'Shoe', 'Sole'):
            if mn not in names: names.append(mn)
    for mn in names: me.materials.append(mat(mn))
    bm = bmesh.new()
    for pts, mn in pieces: hull_into(bm, pts, names.index(mn))
    bm.normal_update(); bm.to_mesh(me); bm.free()
    if name in TARGET:
        bpy.context.view_layer.objects.active = ob
        rm = ob.modifiers.new('fuse', 'REMESH'); rm.mode = 'VOXEL'; rm.voxel_size = 0.035; rm.use_smooth_shade = False
        bpy.ops.object.modifier_apply(modifier='fuse')
        tri0 = sum(len(p.vertices) - 2 for p in me.polygons)
        dc = ob.modifiers.new('lowpoly', 'DECIMATE'); dc.ratio = min(1.0, TARGET[name] / max(1, tri0)); dc.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier='lowpoly')
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    if name in PAINT:
        fn = PAINT[name]
        for f in bm.faces:
            c = f.calc_center_median(); f.material_index = names.index(fn(c.x, c.z, -c.y))
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    return ob

S = lambda n: SIZE[n]

def upper_torso():
    w, h, d = S('UpperTorso'); hy = h / 2
    base = ring_stack([  # y, half width, front, back
        (hy, 0.50, 0.34, 0.40, 0), (hy - 0.18, 0.94, 0.58, 0.62, 0), (0.30, 0.98, 0.68, 0.66, 0),
        (-0.15, 0.76, 0.58, 0.56, 0), (-0.60, 0.60, 0.50, 0.48, 0), (-hy, 0.56, 0.47, 0.46, 0)])  # measured vs the Gemini sheet: chest depth +30%, V-taper waist
    P = [(base, 'Tank')]
    for sx in (-1, 1):
        P.append((ell((sx * 0.36, 0.36, -0.50), (0.44, 0.32, 0.24)), 'Tank'))             # pecs
        P.append((ell((sx * 0.76, 0.20, 0.16), (0.30, 0.58, 0.46), jit=.04), 'Tank'))      # lats flare (V-taper)
        P.append((ell((sx * 0.80, 0.70, 0.02), (0.34, 0.30, 0.42)), 'Skin'))              # delt root / side delt
    P.append((ell((0, 0.80, 0.18), (0.62, 0.26, 0.32), jit=.03), 'Skin'))                  # traps / upper back yoke
    P.append((ell((0, 0.10, 0.40), (0.52, 0.55, 0.20)), 'Tank'))                           # upper back mass
    P.append((box((0, 1.00, -0.02), (0.55, 0.12, 0.45), 0.08), 'Skin'))                    # neck base
    return P

def lower_torso():
    w, h, d = S('LowerTorso')
    return [(ring_stack([(h / 2, 0.58, 0.48, 0.47, 0), (0, 0.66, 0.50, 0.50, 0), (-h / 2, 0.68, 0.48, 0.50, 0)]), 'Shorts'),
            (ell((0, -0.05, 0.30), (0.62, 0.30, 0.30)), 'Shorts')]                         # glutes

def head():
    w, h, d = S('Head')
    return [(box((0, 0, 0), (w * 0.98, h * 0.98, d * 0.98), 0.10), 'Skin')]

def upper_arm(sx):
    w, h, d = S('RightUpperArm'); hy = h / 2
    base = ring_stack([(hy, 0.32, 0.40, 0.40, 0), (0.15, 0.36, 0.44, 0.44, 0), (-hy + 0.12, 0.31, 0.36, 0.36, 0),
                       (-hy - 0.06, 0.30, 0.34, 0.34, 0)])  # no step at the elbow: meets the forearm top
    return [(base, 'Skin'),
            (ell((-sx * 0.02, 0.40, 0.0), (0.48, 0.42, 0.50), jit=.04, squash_top=0.85), 'Skin'),  # delt cap, big, reaches into the torso
            (ell((0, -0.10, -0.20), (0.30, 0.38, 0.28)), 'Skin'),                               # biceps peak
            (ell((sx * 0.02, -0.02, 0.20), (0.28, 0.42, 0.24)), 'Skin'),                        # triceps
            (ell((sx * 0.16, -0.10, -0.02), (0.14, 0.30, 0.20)), 'Skin')]                      # brachialis (outer)

def lower_arm(sx):
    # owner stencil: broad outer edge all the way to the wrist, raised forms with shallow valleys, real front-back depth
    w, h, d = S('RightLowerArm'); hy = h / 2
    base = ring_stack([(hy + 0.06, 0.31, 0.35, 0.35, 0), (0.18, 0.40, 0.40, 0.38, sx * 0.04), (-0.20, 0.35, 0.34, 0.33, sx * 0.05),
                       (-hy, 0.31, 0.30, 0.30, sx * 0.04)])  # stencil: widest just under the elbow, broad to the wrist
    return [(base, 'Skin'),
            (ell((sx * 0.18, 0.02, -0.04), (0.24, 0.48, 0.28)), 'Skin'),      # brachioradialis / outer extensors: broad edge down to the wrist
            (ell((-sx * 0.10, 0.18, -0.10), (0.20, 0.30, 0.24)), 'Skin'),     # flexors (inner)
            (ell((0, 0.05, 0.16), (0.24, 0.34, 0.18)), 'Skin')]               # back of the forearm

def hand(sx):
    # compact blocky fist under a narrower wrist step; a block thumb on the front; a shallow knuckle ridge
    return [(box((0, 0.36, 0), (0.50, 0.22, 0.50), 0.05), 'Skin'),                 # wrist
            (box((0, -0.04, 0.0), (0.66, 0.62, 0.64), 0.08), 'Skin'),               # fist block
            (box((0, -0.30, -0.02), (0.68, 0.10, 0.60), 0.04), 'Skin'),             # knuckle ridge
            (box((-sx * 0.20, 0.06, -0.34), (0.22, 0.34, 0.14), 0.05), 'Skin')]     # thumb (front, inner side)

def upper_leg(sx):
    w, h, d = S('RightUpperLeg'); hy = h / 2
    base = ring_stack([(hy, 0.46, 0.54, 0.54, 0), (0.20, 0.47, 0.56, 0.54, 0), (-0.40, 0.37, 0.48, 0.45, 0),
                       (-hy, 0.31, 0.38, 0.38, 0)])  # thighs +30% (sheet)
    return [(base, 'Skin'),
            (ell((sx * 0.20, -0.08, -0.12), (0.28, 0.54, 0.34)), 'Skin'),            # outer quad sweep
            (ell((-sx * 0.16, -0.42, -0.18), (0.22, 0.26, 0.24)), 'Skin'),           # teardrop (vastus medialis)
            (ell((0, -0.02, 0.26), (0.34, 0.48, 0.28)), 'Skin')]                     # hamstrings

def lower_leg(sx):
    w, h, d = S('RightLowerLeg'); hy = h / 2
    base = ring_stack([(hy, 0.34, 0.38, 0.40, 0), (0.15, 0.40, 0.36, 0.46, 0), (-0.25, 0.30, 0.30, 0.32, 0),
                       (-hy, 0.28, 0.28, 0.28, 0)])  # calves +45% wide (sheet)
    return [(base, 'Skin'),
            (ell((sx * 0.13, 0.14, 0.24), (0.24, 0.32, 0.22)), 'Skin'),   # calf outer head
            (ell((-sx * 0.12, 0.08, 0.26), (0.23, 0.30, 0.22)), 'Skin')]  # calf inner head

def foot(sx):
    w, h, d = S('RightFoot')
    return [(box((0, 0.02, -0.10), (0.74, 0.36, 1.10), 0.10), 'Shoe'),
            (box((0, -0.19, -0.10), (0.76, 0.10, 1.12), 0.04), 'Sole'),
            (box((0, 0.22, 0.18), (0.62, 0.22, 0.52), 0.08), 'Shoe')]   # collar

def _torso_paint(x, y, z):
    ax = abs(x)
    if y > 0.88 and ax < 0.34: return 'Skin'                                  # neck
    if ax > 0.86 - max(0.0, y - 0.1) * 0.35 and y > -0.05: return 'Skin'    # arm holes / shoulders (tank straps)
    if ax > 0.62 and y > 0.62: return 'Skin'                                  # top of the traps beside the straps
    return 'Tank'
PAINT['UpperTorso'] = _torso_paint
PAINT['LowerTorso'] = lambda x, y, z: 'Shorts'
for side in ('Right', 'Left'):
    PAINT[side + 'UpperLeg'] = lambda x, y, z: 'Shorts' if y > 0.12 else 'Skin'
TARGET.update({'UpperTorso': 760, 'LowerTorso': 160})
for side in ('Right', 'Left'):
    TARGET.update({side + 'UpperArm': 280, side + 'LowerArm': 230, side + 'Hand': 130, side + 'UpperLeg': 260, side + 'LowerLeg': 190})
BLOCK = True  # v7: the default R15 Blocky (read from Studio 14 Dec: CreateHumanoidModelFromDescription, default description)
BLOCKY = {  # size, position relative to HumanoidRootPart (Roblox studs)
    'Head': ((1.159, 1.182, 1.161), (0, 1.586, 0)), 'UpperTorso': ((1.943, 1.698, 1.004), (0, 0.200, 0)),
    'LowerTorso': ((1.991, 0.401, 1.004), (0, -0.800, 0)),
    'RightUpperArm': ((1.001, 1.242, 1.002), (1.5, 0.369, 0)), 'RightLowerArm': ((1.001, 1.118, 1.002), (1.5, -0.224, 0)),
    'RightHand': ((0.984, 0.316, 1.028), (1.5, -0.850, 0)), 'RightUpperLeg': ((0.993, 1.363, 0.973), (0.5, -1.421, 0)),
    'RightLowerLeg': ((0.993, 1.301, 0.973), (0.5, -2.201, 0)), 'RightFoot': ((1.009, 0.312, 1.001), (0.5, -2.850, 0)),
}
for k in list(BLOCKY):
    if k.startswith('Right'):
        (sz, (x, y, z)) = BLOCKY[k]; BLOCKY['Left' + k[5:]] = (sz, (-x, y, z))
MUSCLE_RISE = 1.14  # muscle hulls a bit proud of the block faces so Mid reads clearly (they were swallowed in v6)

def rounded_box(c, s, r, steps=2):
    """the Blocky head: a cube with big round corners (corner arcs sampled at 'steps' facets)"""
    pts = []; hx, hy, hz = s[0] / 2 - r, s[1] / 2 - r, s[2] / 2 - r
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                for i in range(steps + 1):
                    for j in range(steps + 1):
                        a = (math.pi / 2) * i / steps; b = (math.pi / 2) * j / steps
                        nx, ny, nz = math.cos(a) * math.cos(b), math.sin(b), math.sin(a) * math.cos(b)
                        pts.append(rb(c[0] + sx * (hx + r * nx), c[1] + sy * (hy + r * ny), c[2] + sz * (hz + r * nz)))
    return pts

def blockify(name, pieces):
    if not BLOCK: return pieces
    bs, _ = BLOCKY[name]; os_ = SIZE[name]
    if name == 'Head': return [(rounded_box((0, 0, 0), bs, 0.30, 2), 'Skin')]
    if 'Hand' in name: return [(box((0, 0, 0), bs, 0.06), 'Skin')]                       # the Blocky slab hand
    if 'Foot' in name: return [(box((0, 0.02, 0), (bs[0], bs[1] * 0.9, bs[2]), 0.06), 'Shoe'),
                               (box((0, -bs[1] * 0.42, 0), (bs[0] * 1.01, bs[1] * 0.18, bs[2] * 1.01), 0.03), 'Sole')]
    # muscles keep their place relative to the part, scaled from the old part size to the Blocky box, and rise a bit
    k = Vector((bs[0] / os_[0], bs[2] / os_[2], bs[1] / os_[1]))  # blender axes (x, y=-z, z=y)
    out = [(box((0, 0, 0), bs, 0.05), pieces[0][1])]
    for pts, mn in pieces[1:]:
        out.append(([Vector((v.x * k.x * MUSCLE_RISE, v.y * k.y * MUSCLE_RISE, v.z * k.z)) for v in pts], mn))
    return out

BUILD = {'Head': head(), 'UpperTorso': upper_torso(), 'LowerTorso': lower_torso()}
for side, sx in (('Right', 1), ('Left', -1)):
    BUILD[side + 'UpperArm'] = upper_arm(sx); BUILD[side + 'LowerArm'] = lower_arm(sx); BUILD[side + 'Hand'] = hand(sx)
    BUILD[side + 'UpperLeg'] = upper_leg(sx); BUILD[side + 'LowerLeg'] = lower_leg(sx); BUILD[side + 'Foot'] = foot(sx)

# ---- scene ----
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
objs = {n: make_part(n, blockify(n, p)) for n, p in BUILD.items()}

# assemble at rest: child = parent * C0 * C1^-1 (positions only, no rotation), with the arms in a light A-pose
world = {'LowerTorso': Matrix.Translation(rb(0, 0, 0))}
APOSE = math.radians(6)
order = ['UpperTorso', 'Head', 'RightUpperArm', 'LeftUpperArm', 'RightLowerArm', 'LeftLowerArm', 'RightHand', 'LeftHand',
         'RightUpperLeg', 'LeftUpperLeg', 'RightLowerLeg', 'LeftLowerLeg', 'RightFoot', 'LeftFoot']
jd = {c: (p, c0, c1) for p, c, c0, c1 in JOINTS}
for c in order:
    p, c0, c1 = jd[c]
    rot = Matrix.Identity(4)
    if c in ('RightUpperArm', 'LeftUpperArm'):
        rot = Matrix.Rotation((1 if c.startswith('Right') else -1) * APOSE, 4, 'Y')
    world[c] = world[p] @ Matrix.Translation(rb(*c0)) @ rot @ Matrix.Translation(-rb(*c1))
for n, o in objs.items():
    o.matrix_world = Matrix.Translation(rb(*BLOCKY[n][1])) if BLOCK else world[n]

tris = {n: sum(len(p.vertices) - 2 for p in o.data.polygons) for n, o in objs.items()}
total = sum(tris.values())
print('TRIS', total, tris)
with open(os.path.join(OUT, 'body_mid_tris.txt'), 'w') as f:
    f.write(f'total {total}\n' + '\n'.join(f'{k} {v}' for k, v in sorted(tris.items())))

# ---- export one glb with every part (part-local origins kept as object origins) ----
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'body_mid_v7_blocky.glb'), use_selection=True, export_apply=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'body_mid_v7_blocky.blend'))

if DO_RENDER:
    sc = bpy.context.scene
    try: sc.render.engine = 'BLENDER_EEVEE_NEXT'
    except TypeError:
        try: sc.render.engine = 'BLENDER_EEVEE'
        except TypeError: pass
    sc.render.resolution_x, sc.render.resolution_y = 768, 1024
    w = bpy.data.worlds.new('W'); sc.world = w; w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (0.35, 0.33, 0.32, 1); bg.inputs[1].default_value = 0.6
    sc.view_settings.view_transform = 'Standard'
    for e, rot in ((3.0, (50, 0, 30)), (1.5, (60, 0, -140))):
        ld = bpy.data.lights.new('L', 'SUN'); ld.energy = e; lo = bpy.data.objects.new('L', ld)
        lo.rotation_euler = [math.radians(a) for a in rot]; sc.collection.objects.link(lo)
    cam_d = bpy.data.cameras.new('C'); cam_d.type = 'ORTHO'; cam_d.ortho_scale = 5.6 if BLOCK else 6.4
    cam = bpy.data.objects.new('C', cam_d); sc.collection.objects.link(cam); sc.camera = cam
    cz = 0.0 if BLOCK else 0.25
    for tag, pos, rot in (('front', (0, 20, cz), (90, 0, 180)), ('side', (20, 0, cz), (90, 0, 90)),
                          ('back', (0, -20, cz), (90, 0, 0)), ('three4', (14, 14, cz + 2.5), (82, 0, 135))):
        cam.location = pos; cam.rotation_euler = [math.radians(a) for a in rot]
        sc.render.filepath = os.path.join(OUT, f'render_{tag}.png'); bpy.ops.render.render(write_still=True)
print('DONE')

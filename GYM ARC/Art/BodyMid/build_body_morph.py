# GYM ARC body v8: the default R15 Blocky that GROWS SMOOTHLY (owner, 14 Dec).
# Owner: start as the blocky Roblox avatar; Silver's Gym's flaw = "it grows in blobs and not like smoothly".
# So: every part is the exact Blocky box (sizes read from Studio, default HumanoidDescription), subdivided into a coarse
# faceted grid, and muscles are smooth displacement FIELDS (wide overlapping Gaussians along the box normal) scaled by a
# growth value g: g = 0 is the plain Blocky avatar, g = 1 the Mid look, in between grows smoothly (no lumps that appear).
# Joint ends (elbow, wrist, knee, ankle, hips) stay flat so seams stay clean. Same idea as the game's MuscleRig
# (pos = base + g * disp), so the meshes can feed that system as base + per-muscle displacement.
# Run: blender --background --python build_body_morph.py -- <out_dir>
import bpy, bmesh, math, sys, os
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
OUT = argv[0] if argv else os.path.dirname(os.path.abspath(__file__))
GROWTHS = [0.0, 0.5, 1.0, 1.7]  # 1.7 = a late-game preview of the same fields
AMP = 2.3  # studs scale of every field (v8a: 1.0 was too subtle on 1-stud blocks)

def rb(x, y, z): return Vector((x, -z, y))  # Roblox part-local -> Blender (+Y = front)

BLOCKY = {  # size, position relative to HumanoidRootPart (default R15 Blocky, Studio 14 Dec)
    'Head': ((1.159, 1.182, 1.161), (0, 1.586, 0)), 'UpperTorso': ((1.943, 1.698, 1.004), (0, 0.200, 0)),
    'LowerTorso': ((1.991, 0.401, 1.004), (0, -0.800, 0)),
    'RightUpperArm': ((1.001, 1.242, 1.002), (1.5, 0.369, 0)), 'RightLowerArm': ((1.001, 1.118, 1.002), (1.5, -0.224, 0)),
    'RightHand': ((0.984, 0.316, 1.028), (1.5, -0.850, 0)), 'RightUpperLeg': ((0.993, 1.363, 0.973), (0.5, -1.421, 0)),
    'RightLowerLeg': ((0.993, 1.301, 0.973), (0.5, -2.201, 0)), 'RightFoot': ((1.009, 0.312, 1.001), (0.5, -2.850, 0)),
}
for k in list(BLOCKY):
    if k.startswith('Right'):
        sz, (x, y, z) = BLOCKY[k]; BLOCKY['Left' + k[5:]] = (sz, (-x, y, z))

# muscle fields per part (Roblox local, sx = +1 right side / -1 left; -Z = front): (centre, radii, amplitude in studs)
def fields(part, sx):
    F = []
    if part == 'UpperTorso':
        for s in (-1, 1):
            F += [((s * .45, .32, -.5), (.46, .34, .35), .15),    # pec
                  ((s * .97, .05, .15), (.22, .55, .50), .12),    # lat flare (V-taper)
                  ((s * .55, .82, .15), (.40, .22, .45), .10)]    # trap slope
        F += [((0, -.40, -.5), (.38, .40, .30), .05),             # abs
              ((0, .45, .5), (.75, .40, .30), .12),               # upper back
              ((0, -.20, .5), (.45, .45, .30), .05)]              # lower back
    elif part == 'LowerTorso':
        for s in (-1, 1): F.append(((s * 1.0, 0, 0), (.18, .30, .45), .04))  # obliques
        F.append(((0, -.10, .5), (.60, .35, .30), .08))                       # glute top
    elif part == 'UpperArm':
        F += [((sx * .30, .48, 0), (.55, .38, .65), .15),         # delt cap
              ((0, -.08, -.5), (.38, .42, .30), .13),             # biceps
              ((-sx * .05, .02, .5), (.45, .48, .30), .12),       # triceps
              ((sx * .5, -.20, -.15), (.25, .30, .35), .06)]      # brachialis (outer, under the biceps)
    elif part == 'LowerArm':
        F += [((sx * .5, .12, -.15), (.30, .55, .50), .11),       # outer forearm: broad edge to the wrist (owner stencil)
              ((-sx * .25, .25, -.5), (.38, .35, .30), .07),      # flexors
              ((0, .10, .5), (.45, .45, .30), .06)]               # back of the forearm
    elif part == 'UpperLeg':
        F += [((sx * .5, -.02, -.15), (.28, .58, .50), .11),      # outer quad sweep
              ((0, .05, -.5), (.40, .55, .30), .11),              # front quads
              ((-sx * .30, -.45, -.5), (.25, .22, .25), .07),     # teardrop (vastus medialis)
              ((0, 0, .5), (.42, .55, .30), .09),                 # hamstrings
              ((0, .55, .5), (.50, .22, .30), .08)]               # glute fold
    elif part == 'LowerLeg':
        for s in (-1, 1): F.append(((s * .22, .25, .5), (.30, .36, .30), .12))  # calf heads
        F.append(((sx * .25, .20, -.5), (.25, .42, .25), .04))                   # tibialis
    return F

HOLD_TOP = {'UpperTorso': False, 'UpperArm': False}  # parts whose top face may move (traps, delt cap)

def part_kind(name):
    for k in ('UpperTorso', 'LowerTorso', 'UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg', 'Hand', 'Foot', 'Head'):
        if name.endswith(k): return k

CUTS = {'UpperTorso': 6, 'LowerTorso': 2, 'UpperArm': 4, 'LowerArm': 3, 'UpperLeg': 4, 'LowerLeg': 3}
# owner 14 Dec: bodies are SMOOTH-shaded like Silver's Gym muscles (faceted low-poly is for props only)
SMOOTH_ANGLE = math.radians(60)  # joint-end rims (90 deg) stay crisp, muscle surfaces smooth

COL = {'Skin': (0.80, 0.50, 0.32), 'Shorts': (0.18, 0.14, 0.12), 'Tank': (0.10, 0.27, 0.27)}
MATS = {}
def mat(n):
    if n in MATS: return MATS[n]
    m = bpy.data.materials.new(n); m.use_nodes = True
    b = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value = (*COL[n], 1); b.inputs['Roughness'].default_value = 0.55
    MATS[n] = m; return m

def smooth01(t): t = max(0.0, min(1.0, t)); return t * t * (3 - 2 * t)

def build(name, g):
    kind = part_kind(name); (w, h, d), _ = BLOCKY[name]; sx = 1 if name.startswith('Right') else -1
    hx, hy, hz = w / 2, h / 2, d / 2
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co = Vector((v.co.x * w, v.co.y * d, v.co.z * h))  # blender x=w, y=depth, z=height
    if kind in CUTS:
        bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=CUTS[kind], use_grid_fill=True)
    # rounded head / soft block bevel
    if kind == 'Head':
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=0.28, segments=2, affect='EDGES', profile=0.5)
    else:
        bmesh.ops.bevel(bm, geom=bm.edges[:] if kind not in CUTS else [e for e in bm.edges if sum(
            1 for a in range(3) if abs(abs((e.verts[0].co + e.verts[1].co)[a] / 2) - (w, d, h)[a] / 2) < 1e-4) >= 2],
            offset=0.04, segments=1, affect='EDGES')
    F = fields(kind, sx) if kind in CUTS else []
    hold_top = HOLD_TOP.get(kind, True)
    for v in bm.verts:
        x, y, z = v.co.x, v.co.z, -v.co.y  # Roblox local
        # box normal from which faces the vertex lies on
        n = Vector((0, 0, 0))
        if abs(x) > hx - 0.05: n.x += math.copysign(1, x)
        if abs(z) > hz - 0.05: n.z += math.copysign(1, z)
        if abs(y) > hy - 0.05: n.y += math.copysign(1, y) * 0.5
        if n.length < 1e-6: continue
        n.normalize()
        disp = 0.0
        for (cx, cy, cz), (rx, ry, rz), A in F:
            q = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 + ((z - cz) / rz) ** 2
            disp += AMP * A * math.exp(-q)
        # joint ends stay flat and un-grown: fade to 0 within 0.14 of the bottom (and top unless allowed)
        fb = smooth01((y + hy) / 0.14)
        ft = 1.0 if not hold_top else smooth01((hy - y) / 0.14)
        disp *= g * fb * ft
        on_end = abs(y) > hy - 0.01
        if on_end: n = Vector((n.x, 0, n.z)); n = n.normalized() if n.length > 1e-6 else n
        v.co += Vector((n.x, -n.z, n.y)) * disp
    if kind == 'UpperLeg':
        geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
        bmesh.ops.bisect_plane(bm, geom=geom, plane_co=Vector((0, 0, hy - 0.45)), plane_no=Vector((0, 0, 1)))
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(f'{name}'); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    for m in ('Skin', 'Shorts', 'Tank'): me.materials.append(mat(m))
    for p in me.polygons:
        p.use_smooth = True
        c = p.center; yy = c.z
        if kind == 'LowerTorso' or (kind == 'UpperLeg' and yy > hy - 0.45 + 1e-3): p.material_index = 1
    # crisp only where the angle is sharp (joint-end rims); everything else smooth
    for e in me.edges:
        pass
    bm2 = bmesh.new(); bm2.from_mesh(me)
    for e in bm2.edges:
        if len(e.link_faces) == 2 and e.calc_face_angle(0) > SMOOTH_ANGLE: e.smooth = False
    bm2.to_mesh(me); bm2.free()
    return ob

for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
for g in GROWTHS:
    col = bpy.data.collections.new(f'g{int(g * 100):03d}'); sc.collection.children.link(col)
    for name in BLOCKY:
        ob = build(name, g); sc.collection.objects.unlink(ob); col.objects.link(ob)
        ob.name = f'{name}'
        ob.matrix_world = Matrix.Translation(rb(*BLOCKY[name][1]) + Vector((GROWTHS.index(g) * 4.2, 0, 0)))
    tris = sum(len(o.data.polygons) for o in col.objects)
    print('TRIS g', g, tris)

bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'body_morph_v8.blend'))
# export each growth as its own glb (part names = R15 names, origins at each part's centre for MeshPart import)
for col in [c for c in bpy.data.collections if c.name.startswith('g')]:
    bpy.ops.object.select_all(action='DESELECT')
    for o in col.objects: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, f'body_blocky_{col.name}.glb'), use_selection=True)

# render: front + 3/4 of the three growths side by side
try: sc.render.engine = 'BLENDER_EEVEE_NEXT'
except TypeError:
    try: sc.render.engine = 'BLENDER_EEVEE'
    except TypeError: pass
sc.render.resolution_x, sc.render.resolution_y = 1536, 768
w = bpy.data.worlds.new('W'); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (0.35, 0.33, 0.32, 1); bg.inputs[1].default_value = 0.6
sc.view_settings.view_transform = 'Standard'
for e, rot in ((3.2, (55, 0, 55)), (1.0, (60, 0, -140)), (0.8, (100, 0, 180))):
    ld = bpy.data.lights.new('L', 'SUN'); ld.energy = e; lo = bpy.data.objects.new('L', ld)
    lo.rotation_euler = [math.radians(a) for a in rot]; sc.collection.objects.link(lo)
cd = bpy.data.cameras.new('C'); cd.type = 'ORTHO'; cd.ortho_scale = 17.5
cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
for tag, pos, rot in (('front', (6.3, 30, -0.3), (90, 0, 180)), ('three4', (6.3 + 18, 18, 6), (75, 0, 135)),
                      ('back', (6.3, -30, -0.3), (90, 0, 0))):
    cam.location = pos; cam.rotation_euler = [math.radians(a) for a in rot]
    if tag == 'three4': cd.ortho_scale = 19
    sc.render.filepath = os.path.join(OUT, f'morph_{tag}.png'); bpy.ops.render.render(write_still=True)
print('DONE')

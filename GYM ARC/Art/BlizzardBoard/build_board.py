# GYM ARC BLIZZARD BOARD (Blizzard Climb step 1, 400 canes, 10 Dec 2026): a snowboard worn across the back.
# Skill: roblox-3d-model-from-sheet. Sheet: sheet_board_gemini.jpg (Gemini: as worn, side, top, base, exploded).
# Worn cosmetic = smooth premium (owner 6 Dec), not low-poly: smooth shading, rounded sections.
# One MeshPart per part, named like the sheet's labels, plain colours set in Studio (like the Blizzard Crown / Frost Scarf):
#   Board (icy blue), Edge (frosted silver rim), Snowflake (white raised inlay, never a decal), Bindings (black),
#   BindingStraps (ice blue), Snow (white crust on the lower edge), Icicles (ice), Straps (navy X harness), Buckles (silver).
# Frame (worn): 1 unit = 1 stud, Blender X = Roblox X (avatar's right... see note), Z = up, -Y = behind the avatar.
# Origin = BodyBackAttachment (centre of the upper back). Top sheet + bindings face away from the body.
# Run: "C:\Program Files\Blender Foundation\Blender 3.6\blender.exe" --background --factory-startup --python build_board.py -- <outdir>
import bpy, bmesh, math, os, sys, json, random
from mathutils import Vector, Matrix

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.path.dirname(os.path.abspath(__file__))
GATE = os.path.join(OUT, "gate"); os.makedirs(GATE, exist_ok=True)
random.seed(4)
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene

# ---- spec (sheet top view: board 456 x 118 px -> L/W 3.86; side view: tip/tail rise ~6% of L, ~0.08 thick) ----
L, W, T = 3.0, 0.82, 0.075
KICK0, KICK = 0.36, 0.20        # tip/tail start (share of half-length from the end) and rise (studs)
SIDECUT = 0.04                  # waist narrower by this (studs)
TILT = math.radians(32)         # diagonal across the back (as worn)
BACK = 0.15                     # board centre behind the back attachment

def half_w(x):
    """half width along the board, x in -L/2..L/2: rounded (super-ellipse) ends, a soft sidecut"""
    u = abs(x) / (L / 2)
    end = 0.80                  # where the rounded nose begins
    hw = W / 2 - SIDECUT * (1 - u * u)
    if u > end:
        t = (u - end) / (1 - end)
        hw *= (1 - t ** 2.6) ** (1 / 2.6)
    return max(hw, 0.0)
def lift(x):
    u = abs(x) / (L / 2)
    s = (u - (1 - KICK0)) / KICK0
    return KICK * s * s if s > 0 else 0.0

NX, NY = 72, 14
def board_surface(z_off, flip):
    pass

def mesh_obj(name, bm):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob); return ob

# ---- Board: top + bottom sheets on a grid clipped to the outline, closed by a rounded side wall ----
bm = bmesh.new()
xs = [-L / 2 + L * (0.5 - 0.5 * math.cos(math.pi * i / NX)) for i in range(NX + 1)]   # denser at the ends
xs[0] += 1e-3; xs[-1] -= 1e-3
top, bot = [], []
for x in xs:
    hw = max(half_w(x), 0.01); z = lift(x)
    rt, rb = [], []
    for j in range(NY + 1):
        y = -hw + 2 * hw * j / NY
        rt.append(bm.verts.new((x, y, z + T / 2))); rb.append(bm.verts.new((x, y, z - T / 2)))
    top.append(rt); bot.append(rb)
for i in range(NX):
    for j in range(NY):
        bm.faces.new((top[i][j], top[i + 1][j], top[i + 1][j + 1], top[i][j + 1]))
        bm.faces.new((bot[i][j + 1], bot[i + 1][j + 1], bot[i + 1][j], bot[i][j]))
# side walls (long sides + the two ends)
def wall(a, b):
    for k in range(len(a) - 1): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
wall([r[0] for r in bot], [r[0] for r in top])
wall([r[-1] for r in top], [r[-1] for r in bot])
wall(top[0], bot[0]); wall(bot[-1], top[-1])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
board = mesh_obj("Board", bm)

def outline(inset=0.0, n=160):
    """points round the board outline (top view), inset inward"""
    pts = []
    for k in range(n):
        a = 2 * math.pi * k / n
        x = (L / 2 - inset) * math.cos(a)
        hw = max(half_w(x) - inset, 0)
        y = hw * (1 if math.sin(a) >= 0 else -1) * min(1, abs(math.sin(a)) * 3)
        pts.append((x, y))
    return pts

def tube(name, path, radius, sides=10, closed=True, rfun=None):
    bm = bmesh.new(); rings = []
    n = len(path)
    for k, p in enumerate(path):
        p = Vector(p)
        a, b = Vector(path[(k - 1) % n] if closed or k > 0 else path[0]), Vector(path[(k + 1) % n] if closed or k < n - 1 else path[-1])
        t = (b - a).normalized()
        up = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((1, 0, 0))
        nx = t.cross(up).normalized(); ny = nx.cross(t).normalized()
        r = rfun(k / max(n - 1, 1)) if rfun else radius
        rings.append([bm.verts.new(p + (nx * math.cos(2 * math.pi * s / sides) + ny * math.sin(2 * math.pi * s / sides)) * r) for s in range(sides)])
    for k in range(n if closed else n - 1):
        r0, r1 = rings[k], rings[(k + 1) % n]
        for s in range(sides): bm.faces.new((r0[s], r0[(s + 1) % sides], r1[(s + 1) % sides], r1[s]))
    if not closed:
        bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return mesh_obj(name, bm)

# ---- Edge: a frosted silver rim round the outline, half sunk into the board's side ----
edge_path = [(x, y, lift(x)) for x, y in outline(0.0)]
edge = tube("Edge", edge_path, T * 0.5, sides=8)

# ---- Snowflake: a raised 6-arm inlay in the middle of the top sheet (built from convex bars + a hex hub) ----
bm = bmesh.new()
def bar(p0, p1, w, h=0.018):
    p0, p1 = Vector(p0), Vector(p1); d = (p1 - p0); n = Vector((-d.y, d.x, 0)).normalized() * w / 2
    z0, z1 = T / 2 - 0.004, T / 2 + h
    vs = [bm.verts.new((*(q.xy), z)) for z in (z0, z1) for q in (p0 - n, p1 - n, p1 + n, p0 + n)]
    for f in ((0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)):
        bm.faces.new([vs[i] for i in f])
R = W * 0.40
for k in range(6):
    a = math.pi / 6 + k * math.pi / 3
    d = Vector((math.cos(a), math.sin(a), 0))
    bar((0, 0, 0), d * R, 0.055)
    for s, f in ((0.45, 0.32), (0.72, 0.22)):
        base = d * R * s
        for sgn in (1, -1):
            b = a + sgn * math.radians(55)
            bar(base, base + Vector((math.cos(b), math.sin(b), 0)) * R * f, 0.04)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
flake = mesh_obj("Snowflake", bm)
for p in flake.data.polygons: p.use_smooth = False

# ---- Bindings: base plate + high back + two arched straps each, at the sheet's stance (x = +-0.27 L) ----
def rounded_box(bm, c, sx, sy, sz, r=0.4):
    ret = bmesh.ops.create_cube(bm, size=1.0)
    vs = ret["verts"]
    for v in vs: v.co = Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz)) + Vector(c)
    return vs
bmB = bmesh.new(); bmS = bmesh.new()
for sx_ in (-1, 1):
    cx = sx_ * 0.27 * L
    rounded_box(bmB, (cx, 0, T / 2 + 0.03), 0.30, 0.66, 0.06)                 # base plate
    hb = rounded_box(bmB, (cx + sx_ * 0.13, 0, T / 2 + 0.20), 0.06, 0.58, 0.34)  # high back (toward the board's end)
    for v in hb:
        if v.co.z > T / 2 + 0.2: v.co.x += sx_ * 0.06
    for yy in (-0.16, 0.16):                                                  # ankle + toe straps (arched)
        path = [(cx - 0.17 + 0.34 * t / 8 + 0 * yy, yy * (1 if True else 1), T / 2 + 0.05 + 0.16 * math.sin(math.pi * t / 8)) for t in range(9)]
        path = [(cx + yy * 1.2 * sx_, -0.30 + 0.60 * t / 8, T / 2 + 0.05 + 0.15 * math.sin(math.pi * t / 8)) for t in range(9)]
        tmp = tube("tmp", path, 0.045, sides=8, closed=False)
        bmS.from_mesh(tmp.data); bpy.data.objects.remove(tmp, do_unlink=True)
bmesh.ops.recalc_face_normals(bmB, faces=bmB.faces)
bind = mesh_obj("Bindings", bmB)
bstr = mesh_obj("BindingStraps", bmS)
bevel = bind.modifiers.new("b", "BEVEL"); bevel.width = 0.025; bevel.segments = 3
bpy.context.view_layer.objects.active = bind; bpy.ops.object.modifier_apply(modifier="b")
for p in bind.data.polygons: p.use_smooth = True

# ---- Snow crust + icicles along the lower long edge (y = -W/2) ----
snow_path = []
for k in range(41):
    x = -L / 2 * 0.86 + L * 0.86 * k / 40
    snow_path.append((x, -half_w(x) + 0.03, lift(x) + T / 2 + 0.01))
snow = tube("Snow", snow_path, 0.06, sides=10, closed=False, rfun=lambda t: 0.035 + 0.045 * (0.5 + 0.5 * math.sin(t * 37)) * math.sin(math.pi * t) ** 0.4)
bmI = bmesh.new()
for k in range(9):
    x = -L * 0.36 + L * 0.72 * k / 8 + random.uniform(-0.05, 0.05)
    y0 = -half_w(x) - 0.01; z0 = lift(x)
    ln = random.uniform(0.12, 0.26)
    ret = bmesh.ops.create_cone(bmI, cap_ends=True, cap_tris=True, segments=8, radius1=0.045, radius2=0.0, depth=ln)
    for v in ret["verts"]:
        v.co = Matrix.Rotation(math.radians(90), 3, "X") @ v.co
        v.co += Vector((x, y0 - ln / 2, z0))
bmesh.ops.recalc_face_normals(bmI, faces=bmI.faces)
icic = mesh_obj("Icicles", bmI)

board_parts = [board, edge, flake, bind, bstr, snow, icic]

# ---- worn placement: board-local -> behind the back, diagonal, top facing away (-Y) ----
M = Matrix.Translation((0, -BACK, 0)) @ Matrix.Rotation(TILT, 4, "Y") @ Matrix.Rotation(math.radians(90), 4, "X")
for o in board_parts:
    o.data.transform(M)

# ---- Straps: the X harness: from the board's two upper corners to the opposite shoulders, flat padded bands ----
def band(name_bm, p0, p1, p2, w=0.16, t=0.05, n=16):
    """a flat strap along a quadratic curve p0 -> p2 (via p1), its width across +-X-ish, thickness toward the body"""
    pts = [(1 - s) ** 2 * Vector(p0) + 2 * (1 - s) * s * Vector(p1) + s * s * Vector(p2) for s in [k / n for k in range(n + 1)]]
    rings = []
    for k, p in enumerate(pts):
        tdir = (pts[min(k + 1, n)] - pts[max(k - 1, 0)]).normalized()
        nrm = Vector((0, 1, 0)); side = tdir.cross(nrm).normalized()
        rings.append([name_bm.verts.new(p + side * sx * w / 2 + nrm * sy * t / 2) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    for k in range(n):
        for s in range(4): name_bm.faces.new((rings[k][s], rings[k][(s + 1) % 4], rings[k + 1][(s + 1) % 4], rings[k + 1][s]))
    name_bm.faces.new(list(reversed(rings[0]))); name_bm.faces.new(rings[-1])
    return pts
bmT = bmesh.new(); bmK = bmesh.new()
corner = lambda xb, yb: M @ Vector((xb, yb, 0.0))
for sgn in (-1, 1):
    a = corner(sgn * L * 0.30, W * 0.38)          # on the board near its end
    shoulder = Vector((-sgn * 0.62, 0.02, 1.02))   # over the opposite shoulder top
    mid = (a + shoulder) / 2 + Vector((0, -0.10, 0))
    pts = band(bmT, a + Vector((0, 0.05, 0)), mid, shoulder)
    # a silver buckle a third of the way up
    c = pts[len(pts) // 3]
    ret = bmesh.ops.create_cube(bmK, size=1.0)
    for v in ret["verts"]: v.co = Vector((v.co.x * 0.22, v.co.y * 0.08, v.co.z * 0.16)) + c + Vector((0, -0.04, 0))
bmesh.ops.recalc_face_normals(bmT, faces=bmT.faces)
straps = mesh_obj("Straps", bmT)
buck = mesh_obj("Buckles", bmK)
bv = buck.modifiers.new("b", "BEVEL"); bv.width = 0.02; bv.segments = 2
bpy.context.view_layer.objects.active = buck; bpy.ops.object.modifier_apply(modifier="b")
for p in buck.data.polygons: p.use_smooth = True

parts = board_parts + [straps, buck]
COL = {"Board": (0.35, 0.65, 0.92), "Edge": (0.78, 0.84, 0.9), "Snowflake": (0.97, 0.99, 1.0), "Bindings": (0.08, 0.09, 0.12),
       "BindingStraps": (0.45, 0.78, 0.98), "Snow": (0.96, 0.98, 1.0), "Icicles": (0.7, 0.9, 1.0), "Straps": (0.1, 0.14, 0.32), "Buckles": (0.8, 0.82, 0.86)}
for o in parts:
    m = bpy.data.materials.new(o.name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*COL[o.name], 1); b.inputs["Roughness"].default_value = 0.35
    o.data.materials.append(m)

tris = {}
for o in parts:
    o.data.calc_loop_triangles(); tris[o.name] = len(o.data.loop_triangles)

# ---- previews: behind (as worn), side, top of the board ----
sc.view_settings.view_transform = "Standard"
sc.render.engine = "BLENDER_EEVEE"; sc.render.film_transparent = False
sc.world = bpy.data.worlds.new("w"); sc.world.use_nodes = True
sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.8, 0, 0.8, 1); sc.world.node_tree.nodes["Background"].inputs[1].default_value = 0.22
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun); sun.rotation_euler = (0.9, 0.2, -0.6); sun.data.energy = 3
# a stand-in torso (preview only, not exported) so the fit reads
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0.45, 0.1)); torso = bpy.context.active_object; torso.name = "Torso_preview"
torso.scale = (1.9, 0.9, 2.2)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.resolution_x, sc.render.resolution_y = 800, 800
def shot(name, loc, target=(0, 0, 0.1), lens=40):
    cam.data.lens = lens; cam.location = loc
    cam.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(GATE, name); bpy.ops.render.render(write_still=True)
shot("worn_back.png", (0, -9, 0.6))
shot("worn_34.png", (-6, -6.5, 2.5))
shot("worn_side.png", (9, 0.2, 0.6))
bpy.data.objects.remove(torso, do_unlink=True)

# ---- export ----
bpy.ops.object.select_all(action="DESELECT")
for o in parts: o.select_set(True)
glb = os.path.join(OUT, "BlizzardBoard.glb")
bpy.ops.export_scene.gltf(filepath=glb, use_selection=True, export_format="GLB", export_yup=True, export_apply=True, export_materials="NONE")
rep = {"tris": tris, "total": sum(tris.values()), "dims": {o.name: [round(v, 3) for v in o.dimensions] for o in parts}}
json.dump(rep, open(os.path.join(OUT, "build_report.json"), "w"), indent=1)
print("REPORT", rep)

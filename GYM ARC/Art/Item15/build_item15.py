# GYM ARC item 15 kit (15 Dec 2026): ALL SERVERS board frame, poster snap frame, fire-exit door, alley foreground props.
# Local Roblox coords per piece (front = +z, floor y=0); helpers copied from ArmTable/build_armtable.py. ATBAKE=1 bakes a colour+AO atlas per group.
import bpy, bmesh, math, os
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene
PAL = {"Welt": "#E8541A", "Grip": "#1A1B1D", "Bolt": "#7A828E", "Badge": "#16181C", "Top": "#141415", "Trim": "#0B0B0C", "Accent": "#FF5A12", "Pad": "#202123", "Piping": "#3A3C40", "Stitch": "#6E7177",
       "Frame": "#18191B", "Steel": "#5A5D62", "Rubber": "#0D0E0F", "Plate": "#A0A4AB", "Seat": "#1F2022",
       "Mat": "#1B1C1E", "MatEdge": "#FF5A12", "Shade": "#141416", "Glow": "#FFE2B8", "LampSteel": "#3A3C40", "RailPost": "#18191B", "RailBar": "#5A5D62"}
BMS = {}; PRE = "T"; OX = 0.0

def bmk(key):
    k = PRE + "_" + key
    if k not in BMS: BMS[k] = bmesh.new()
    return BMS[k]

def B(p): return Vector((p[0] + OX, -p[2], p[1]))

def hull(key, pts):
    bm = bmk(key); vs = [bm.verts.new(B(p)) for p in pts]
    res = bmesh.ops.convex_hull(bm, input=vs)
    bmesh.ops.delete(bm, geom=[v for v in res["geom_interior"] if isinstance(v, bmesh.types.BMVert)], context="VERTS")

def cbox_pts(hx, hy, hz, c):
    """r5: ROUNDED bevel (3 segments, smooth-shaded by the 38 deg split) so every edge catches a highlight;
    the r1-r4 single 45 deg chamfer split flat and read as 'harsh 90 degree Roblox primitives' (blind reviews)."""
    c = min(c, hx * 0.45, hy * 0.45, hz * 0.45); pts = []
    A = [0, math.pi / 4, math.pi / 2]
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                for a in A:
                    for b in A:
                        d = (math.cos(a) * math.cos(b), math.sin(a), math.cos(a) * math.sin(b))
                        pts.append((sx * (hx - c + c * d[0]), sy * (hy - c + c * d[1]), sz * (hz - c + c * d[2])))
    return pts

def xf(pts, center, rot=Matrix.Identity(3)):
    c = Vector(center); return [c + rot @ Vector(p) for p in pts]

def box(key, center, size, c=0.02, rot=Matrix.Identity(3)):
    hull(key, xf(cbox_pts(size[0] / 2, size[1] / 2, size[2] / 2, c), center, rot))

def frame_of(d):
    d = d.normalized(); up = Vector((0, 1, 0)) if abs(d.y) < 0.9 else Vector((1, 0, 0))
    x = up.cross(d).normalized(); y = d.cross(x)
    return Matrix((x, y, d)).transposed()

def tube(key, a, b, w, c=0.02, h=None):
    a, b = Vector(a), Vector(b); d = b - a
    box(key, (a + b) / 2, (w, h or w, d.length), c, frame_of(d))

def cyl(key, a, b, r, n=16):
    a, b = Vector(a), Vector(b); R = frame_of(b - a); pts = []
    for e in (a, b):
        for k in range(n):
            t = 2 * math.pi * k / n; pts.append(e + R @ Vector((r * math.cos(t), r * math.sin(t), 0)))
    hull(key, pts)

def rrect(hw, hl, r, n=4):
    r = max(0.001, min(r, hw * 0.95, hl * 0.95)); out = []
    for cx, cz, a0 in ((hw - r, hl - r, 0), (-(hw - r), hl - r, 90), (-(hw - r), -(hl - r), 180), (hw - r, -(hl - r), 270)):
        for k in range(n + 1):
            t = math.radians(a0 + 90 * k / n); out.append((cx + r * math.cos(t), cz + r * math.sin(t)))
    return out

def loop_tube(key, path, yv, rp, m=6, close=True):
    """small round tube along a closed xz path at height yv (piping welts, rings)"""
    bm = bmk(key); n = len(path); rings = []
    for i, (x, z) in enumerate(path):
        x0, z0 = path[i - 1]; x1, z1 = path[(i + 1) % n]; tx, tz = x1 - x0, z1 - z0; L = math.hypot(tx, tz) or 1; nx, nz = tz / L, -tx / L
        rings.append([bm.verts.new(B((x + nx * rp * math.cos(2 * math.pi * k / m), yv + rp * math.sin(2 * math.pi * k / m), z + nz * rp * math.cos(2 * math.pi * k / m)))) for k in range(m)])
    for i in range(n if close else n - 1):
        A, C = rings[i], rings[(i + 1) % n]
        for k in range(m): bm.faces.new((A[k], A[(k + 1) % m], C[(k + 1) % m], C[k]))

def ribbon(key, path, yv, w=0.012):
    loop_tube(key, path, yv, max(w, 0.008), 4)       # closed thin welt (no one-sided strips)

def cushion(key, cx, cz, hw, hl, y0, t, r, crown=0.03):
    """stitched vinyl pad: rounded, crowned body + piping welt + top stitch (pad sits on y0, thickness t)"""
    rings = [(y0, 0.02), (y0 + 0.02, 0.0), (y0 + t * 0.62, 0.0), (y0 + t * 0.78, 0.01), (y0 + t * 0.9, 0.03), (y0 + t - crown * 0.5, 0.06), (y0 + t, 0.12)]
    pts = []
    for (y, ins) in rings:
        for (x, z) in rrect(hw - ins, hl - ins, max(0.02, r - ins), 4): pts.append((cx + x, y, cz + z))
    hull(key, pts)
    loop_tube("Piping", [(cx + x, cz + z) for (x, z) in rrect(hw + 0.002, hl + 0.002, r, 6)], y0 + t * 0.78, 0.009, 6)
    ribbon("Stitch", [(cx + x, cz + z) for (x, z) in rrect(hw - 0.07, hl - 0.07, max(0.02, r - 0.06), 3)], y0 + t - crown * 0.4 + 0.003, 0.006)

def lathe(key, prof, n=24, cx=0.0, cz=0.0):
    bm = bmk(key); rings = []
    for (r, y) in prof:
        rings.append([bm.verts.new(B((cx + r * math.cos(2 * math.pi * k / n), y, cz + r * math.sin(2 * math.pi * k / n)))) for k in range(n)] if r > 1e-4 else [bm.verts.new(B((cx, y, cz)))])
    for i in range(len(rings) - 1):
        A, C = rings[i], rings[i + 1]
        if len(A) == 1: [bm.faces.new((A[0], C[(k + 1) % n], C[k])) for k in range(n)]
        elif len(C) == 1: [bm.faces.new((A[k], A[(k + 1) % n], C[0])) for k in range(n)]
        else: [bm.faces.new((A[k], A[(k + 1) % n], C[(k + 1) % n], C[k])) for k in range(n)]


PAL = {}
def prism(key, poly, z0, z1, bev=0.03, oy=0.0):
    """convex xy polygon extruded z0..z1 with a small bevel on both faces"""
    cx = sum(p[0] for p in poly) / len(poly); cy = sum(p[1] for p in poly) / len(poly); pts = []
    for (z, ins) in ((z0, bev), (z0 + bev, 0), (z1 - bev, 0), (z1, bev)):
        for (x, y) in poly:
            dx, dy = x - cx, y - cy; L = math.hypot(dx, dy) or 1
            pts.append((x - dx / L * ins, y - dy / L * ins + oy, z))
    hull(key, pts)
def clipped_rect(w, h, k, y0=0.0):
    return [(-w / 2, y0), (w / 2, y0), (w / 2, y0 + h - k), (w / 2 - k, y0 + h), (-w / 2, y0 + h)]
def rotY(deg): return Matrix.Rotation(math.radians(deg), 3, "Y")

# ============================================================ BOARD (ALL SERVERS leaderboard frame), front +z, bottom y=0
# panel 3.2 x 5.0 (cloned StarterGym LeaderboardWall panel) sits at y 0.35..5.35, z = 0.125; header band y 5.5..6.3
PRE = "Bd"
SW, SH, K = 3.62, 6.55, 0.5
prism("Slab", clipped_rect(SW, SH, K), -0.11, 0.11, 0.035)
for (x0, y0, x1, y1) in ((-1.66, 0.26, 1.66, 0.33), (-1.66, 5.37, 1.66, 5.44), (-1.66, 0.26, -1.59, 5.44), (1.59, 0.26, 1.66, 5.44)):
    box("Bezel", ((x0 + x1) / 2, (y0 + y1) / 2, 0.135), (x1 - x0, y1 - y0, 0.05), 0.012)
box("Accent", (0, 5.49, 0.125), (3.32, 0.045, 0.03), 0.01)
prism("Accent", [(SW / 2 - K + 0.06, SH - 0.02), (SW / 2 - 0.02, SH - K + 0.06), (SW / 2 - 0.02, SH - K + 0.14), (SW / 2 - K + 0.14, SH - 0.02)], 0.09, 0.13, 0.008)
for (x, y) in ((-1.6, 0.13), (1.6, 0.13), (-1.6, 6.4), (1.25, 6.4)):
    cyl("Bolt", (x, y, 0.1), (x, y, 0.15), 0.045, 12)
for y in (1.2, 5.2):
    box("Steel", (0, y, -0.24), (1.1, 0.32, 0.28), 0.02)
for x in (-1.35, 1.35):
    box("Steel", (x, 6.75, 0.08), (0.08, 0.08, 0.4), 0.01)
box("Lamp", (0, 6.82, 0.28), (3.3, 0.13, 0.34), 0.03)
box("Glow", (0, 6.745, 0.3), (3.1, 0.02, 0.2), 0.005)

# ============================================================ POSTER snap frame (art 4 x 6), front +z, bottom y=0
PRE = "Po"
AW, AH, FW = 4.0, 6.0, 0.16
box("Back", (0, AH / 2 + FW, -0.03), (AW + 0.1, AH + 0.1, 0.04), 0.01)
for (cx, cy, sx, sy) in ((0, FW / 2, AW + 2 * FW, FW), (0, AH + 1.5 * FW, AW + 2 * FW, FW), (-(AW + FW) / 2, AH / 2 + FW, FW, AH), ((AW + FW) / 2, AH / 2 + FW, FW, AH)):
    box("Frame", (cx, cy, 0.02), (sx, sy, 0.12), 0.04)
for (x, y) in ((-(AW + FW) / 2, FW / 2), ((AW + FW) / 2, FW / 2), (-(AW + FW) / 2, AH + 1.5 * FW), ((AW + FW) / 2, AH + 1.5 * FW)):
    cyl("Bolt", (x, y, 0.07), (x, y, 0.1), 0.035, 10)

# ============================================================ DOOR: fire exit, opening 6 x 9 in the wall plane z=0 (gym side +z, wall 1.5 thick)
PRE = "Dr"
OW, OH, JD = 6.0, 9.0, 1.6
for s in (-1, 1):
    box("Frame", (s * (OW / 2 + 0.175), (OH + 0.35) / 2, -0.75), (0.35, OH + 0.35, JD), 0.03)
    box("Frame", (s * (OW / 2 + 0.47), (OH + 0.6) / 2, 0.06), (0.24, OH + 0.6, 0.12), 0.03)            # gym-side casing
box("Frame", (0, OH + 0.175, -0.75), (OW + 0.7, 0.35, JD), 0.03)
box("Frame", (0, OH + 0.47, 0.06), (OW + 1.18, 0.24, 0.12), 0.03)
box("Steel", (0, 0.02, -0.75), (OW, 0.05, JD), 0.01)                                                  # threshold
LW, LH, LT = 2.95, 8.9, 0.16
for s, ang in ((-1, 82), (1, 98)):                                                                    # both leaves swung out into the alley
    R = rotY(ang); hx, hz = s * (OW / 2 - 0.03), -1.55
    def P(u, y, v): return Vector((hx, 0, hz)) + R @ Vector((u, y, v)) if s < 0 else Vector((hx, 0, hz)) + R @ Vector((u, y, -v))
    def lbox(key, u, y, v, su, sy, sv, c=0.02): box(key, tuple(P(u, y, v)), (su, sy, sv), c, R)
    lbox("Leaf", LW / 2, 0.08 + LH / 2, 0, LW, LH, LT, 0.03)
    lbox("Steel", LW / 2, 0.55, 0.09, LW - 0.2, 0.85, 0.02, 0.008)                                    # kick plate
    lbox("Glass", LW / 2 + 0.3, 6.3, 0.0, 0.5, 2.6, LT + 0.02, 0.01)                                  # vision strip
    lbox("Trim", LW / 2 + 0.3, 6.3, 0.0, 0.66, 2.76, LT + 0.01, 0.01)
    for v in (0.12, -0.12):
        lbox("Bar", LW / 2, 3.6, v * 2.2, LW - 0.5, 0.12, 0.12, 0.04)                                 # push bar both faces
        for u in (0.35, LW - 0.35): lbox("Steel", u, 3.6, v * 1.3, 0.16, 0.3, 0.2, 0.02)
    for y in (1.2, 4.5, 7.8): lbox("Steel", 0.03, y, 0, 0.09, 0.5, LT + 0.06, 0.02)                    # hinges
box("Sign", (0, OH + 1.15, 0.2), (1.5, 0.56, 0.28), 0.04)
box("SignFace", (0, OH + 1.15, 0.345), (1.32, 0.4, 0.012), 0.004)
box("Steel", (0, OH + 0.72, 0.2), (0.1, 0.32, 0.1), 0.01)
box("Landing", (0, -0.2, -2.3), (7.4, 0.4, 1.5), 0.05)                                                 # concrete step outside
box("Steel", (0, 0.0, -1.58), (7.4, 0.04, 0.1), 0.01)

# ============================================================ ALLEY foreground props (door gym face = z 0, alley ground top y = -0.35)
PRE = "Al"
G = -0.35
def cone(cx, cz, rot=0):
    box("ConeBase", (cx, G + 0.03, cz), (0.62, 0.06, 0.62), 0.03, rotY(rot))
    lathe("Cone", [(0, G + 0.06), (0.27, G + 0.06), (0.24, G + 0.2), (0.06, G + 1.0), (0.045, G + 1.03), (0, G + 1.035)], 20, cx, cz)
    for (y, r) in ((G + 0.55, 0.15), (G + 0.75, 0.115)):
        lathe("Band", [(0, y - 0.06), (r + 0.012, y - 0.06), (r - 0.002, y + 0.06), (0, y + 0.06)], 20, cx, cz)
def bag(cx, cz, s=1.0, seed=0):
    import random; rnd = random.Random(seed); prof = []
    for k, (r, y) in enumerate([(0.0, 0.0), (0.42, 0.02), (0.55, 0.18), (0.58, 0.38), (0.5, 0.6), (0.32, 0.78), (0.12, 0.88), (0.06, 0.98), (0.09, 1.06), (0, 1.08)]):
        prof.append((r * s, G + y * s))
    lathe("Bag", prof, 14, cx, cz)
    bm = BMS[PRE + "_Bag"]
    for v in bm.verts[-(14 * 9 + 2):]:
        if v.co.z > G + 0.05: v.co.x += rnd.uniform(-0.05, 0.05) * s; v.co.y += rnd.uniform(-0.05, 0.05) * s
cone(2.4, -3.9); cone(3.1, -5.1, 20)
bag(-3.2, -3.3, 1.0, 1); bag(-2.4, -3.8, 0.8, 2); bag(3.6, -2.9, 0.75, 3)
for (cx, cz, rx, rz) in ((0.6, -4.2, 1.3, 0.7), (-1.4, -5.6, 0.9, 0.5), (1.8, -2.6, 0.6, 0.35)):
    pts = []
    for k in range(18):
        t = 2 * math.pi * k / 18; w = 1 + 0.18 * math.sin(3 * t + cx)
        for y in (G + 0.004, G + 0.012): pts.append((cx + rx * w * math.cos(t), y, cz + rz * w * math.sin(t)))
    hull("Puddle", pts)
cyl("Pipe", (4.2, G, -2.2), (4.2, 15.0, -2.2), 0.13, 14)
for y in (2.5, 7.0, 11.5): box("Steel", (4.38, y, -2.2), (0.12, 0.1, 0.36), 0.01)
lathe("Pipe", [(0, G + 0.5), (0.13, G + 0.5), (0.13, G + 0.25), (0.2, G + 0.05), (0.2, G + 0.0), (0, G + 0.0)], 14, 4.2, -2.2)

# KitRef markers
PRE = "Ref"
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    bpy.ops.mesh.primitive_cube_add(size=0.3, location=(x, -30, 0.15)); bpy.context.active_object.name = nm

GROUP = {"Bd": ("Board_", (0, 0, 0)), "Po": ("Poster_", (10, 0, 0)), "Dr": ("Door_", (20, 0, 0)), "Al": ("Alley_", (40, 0, 0))}
BAKECOL = {"Board_": {"Slab": "#1A1B1E", "Bezel": "#2A2C31", "Accent": "#B8781C", "Bolt": "#4E535B", "Steel": "#2E3136", "Lamp": "#1E2024", "Glow": "#FFE6C2"},
           "Poster_": {"Back": "#121315", "Frame": "#3C3F45", "Bolt": "#55595F"},
           "Door_": {"Frame": "#2A2C30", "Steel": "#4A4E55", "Leaf": "#26282C", "Glass": "#0C0E12", "Trim": "#1A1B1E", "Bar": "#70757D", "Sign": "#1C1D20", "SignFace": "#22C55E", "Landing": "#4A4945"},
           "Alley_": {"ConeBase": "#151515", "Cone": "#E0621A", "Band": "#D8D8D2", "Bag": "#101113", "Puddle": "#07080A", "Pipe": "#2E3034", "Steel": "#3A3C40"}}
mats = {}; tris = {}
for k, bm in BMS.items():
    if len(bm.verts) == 0: continue
    pre, key = k.split("_", 1)
    gname, off = GROUP[pre]
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.edges.ensure_lookup_table()
    sharp = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(50)]
    bmesh.ops.split_edges(bm, edges=sharp)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.translate(bm, verts=bm.verts, vec=Vector(off))
    nm = gname + key
    me = bpy.data.meshes.new(nm); bm.to_mesh(me); bm.free()
    me.uv_layers.new(name="UVMap")
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(nm, me); sc.collection.objects.link(ob)
    h = BAKECOL[gname].get(key, "#808080"); rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
    mt = bpy.data.materials.new("I15_" + nm); mt.use_nodes = True
    bs = next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); bs.inputs["Base Color"].default_value = rgba; mt.diffuse_color = rgba
    me.materials.append(mt); tris[nm] = len(me.polygons)
print("tris", tris); [print(g, sum(v for k, v in tris.items() if k.startswith(g))) for g, _ in GROUP.values()]
def lin(h): return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
for gname, _ in GROUP.values():                                   # atlas UVs always (the bake writes the atlas only with ATBAKE=1)
    objs = [o for o in sc.objects if o.name.startswith(gname)]
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.004, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")
if os.environ.get("ATBAKE") == "1":
    sc.render.engine = "CYCLES"; sc.cycles.samples = 24; sc.cycles.device = "CPU"
    w = bpy.data.worlds.new("W"); w.use_nodes = True; sc.world = w
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (1, 1, 1, 1); bg.inputs[1].default_value = 1.0
    os.makedirs(os.path.join(HERE, "tex"), exist_ok=True)
    for gname, _ in GROUP.values():
        objs = [o for o in sc.objects if o.name.startswith(gname)]
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs: o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        img = bpy.data.images.new("atlas_" + gname, 1024, 1024); img.colorspace_settings.name = "sRGB"
        for o in objs:
            mt = o.data.materials[0]; tn = mt.node_tree.nodes.new("ShaderNodeTexImage"); tn.image = img; mt.node_tree.nodes.active = tn
        bpy.ops.object.bake(type="DIFFUSE", pass_filter={"DIRECT", "INDIRECT", "COLOR"}, margin=6, use_clear=True)
        img.filepath_raw = os.path.join(HERE, "tex", "atlas_" + gname.rstrip("_").lower() + ".png"); img.file_format = "PNG"; img.save()
        for o in objs:
            mt = o.data.materials[0]; [mt.node_tree.nodes.remove(n) for n in list(mt.node_tree.nodes) if n.type == "TEX_IMAGE"]
        print("baked", gname, len(objs))
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "Item15Kit.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "Item15Kit.glb")))

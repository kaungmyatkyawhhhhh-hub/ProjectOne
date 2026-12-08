# North Star stand v7 (8 Dec 2026): the Gym League LAYOUT pieces the v6 kit doesn't have (owner: "whys our one not same
# as gym league"; refs GYM ARC/Research/gymleague_limited_stand_2026-12-07/gymleague_astral_stand_a/_b.webp).
# Same style as v6/build_v6.py (dark glass, thin neon tubes, smooth bevels). 1 unit = 1 stud, Z up, front = -Y.
# Every object is centred on its own bounding box (install_v7.luau places it by its centre).
#   TriGlass / TriNeon   the A-frame behind the body: dark glass triangle 8.4 wide x 7.4 tall + one neon tube on its front
#   StepBody / StepNeon  the raised front step: glass box, low front 0.95 / high back 1.35 (BUY screen on the slope,
#                        pack name on the front face), neon round the slope, the base and up the two front corners
#   Post / PostNeon      the board post: rounded square 0.34 x 2.4 + a neon strip down its front
# Run inside Blender: exec(open(path).read()). Builds in its own scene "NorthStarV7" (never wipes the open file).
import bpy, bmesh, math, os
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in dir() else r"D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarStand\v7"
scn = bpy.data.scenes.get("NorthStarV7") or bpy.data.scenes.new("NorthStarV7")
for o in list(scn.collection.objects): bpy.data.objects.remove(o)
bpy.context.window.scene = scn
OBJ = []

def finish(name, bm, smooth=True, angle=40):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me)
    scn.collection.objects.link(ob)
    for p in me.polygons: p.use_smooth = smooth
    me.use_auto_smooth = True
    me.auto_smooth_angle = math.radians(angle)
    OBJ.append(ob)
    return ob

def apply_mods(ob):
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.selected_objects: o.select_set(False)
    ob.select_set(True)
    for m in list(ob.modifiers):
        bpy.ops.object.modifier_apply(modifier=m.name)

def rrect(w, d, r, seg=12):
    pts = []
    cs = [(w / 2 - r, d / 2 - r, 0), (-w / 2 + r, d / 2 - r, 90), (-w / 2 + r, -d / 2 + r, 180), (w / 2 - r, -d / 2 + r, 270)]
    for cx, cy, a0 in cs:
        for i in range(seg + 1):
            a = math.radians(a0 + 90 * i / seg)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts

def prism(name, pts, depth, bevel, angle=35):
    """extrude a closed X/Z outline along Y (front face at -depth/2)"""
    bm = bmesh.new()
    f = [bm.verts.new((x, -depth / 2, z)) for x, z in pts]
    b = [bm.verts.new((x, depth / 2, z)) for x, z in pts]
    bm.faces.new(list(reversed(f))); bm.faces.new(b)
    n = len(pts)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((f[i], f[j], b[j], b[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    ob = finish(name, bm, angle=angle)
    if bevel > 0:
        m = ob.modifiers.new("b", "BEVEL"); m.width = bevel; m.segments = 3; m.limit_method = "ANGLE"; m.angle_limit = math.radians(50)
        apply_mods(ob)
    return ob

def tube(name, path, r, sides=10, closed=True):
    bm = bmesh.new()
    n = len(path)
    rings = []
    for i, p in enumerate(path):
        a = path[(i - 1) % n] if (closed or i > 0) else path[i]
        b = path[(i + 1) % n] if (closed or i < n - 1) else path[i]
        t = (b - a).normalized()
        up = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((0, 1, 0))
        u = t.cross(up).normalized(); v = t.cross(u).normalized()
        rings.append([bm.verts.new(p + (u * math.cos(2 * math.pi * k / sides) + v * math.sin(2 * math.pi * k / sides)) * r) for k in range(sides)])
    for i in range(n if closed else n - 1):
        A, B = rings[i], rings[(i + 1) % n]
        for k in range(sides):
            bm.faces.new((A[k], A[(k + 1) % sides], B[(k + 1) % sides], B[k]))
    if not closed:
        bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])
    return finish(name, bm, angle=80)

def join(name, obs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    ob.name = name; ob.data.name = name
    for o in obs[1:]:
        if o in OBJ: OBJ.remove(o)
    return ob

def rounded_poly(corners, r, seg=8):
    """polygon (X/Z) with each corner rounded by radius r"""
    out = []
    n = len(corners)
    for i in range(n):
        p0, p1, p2 = Vector(corners[i - 1]), Vector(corners[i]), Vector(corners[(i + 1) % n])
        d0, d1 = (p0 - p1).normalized(), (p2 - p1).normalized()
        half = math.acos(max(-1, min(1, d0.dot(d1)))) / 2
        dist = r / math.tan(half)
        c = p1 + (d0 + d1).normalized() * (r / math.sin(half))
        a0, a1 = p1 + d0 * dist, p1 + d1 * dist
        v0, v1 = (a0 - c), (a1 - c)
        ang0, ang1 = math.atan2(v0.y, v0.x), math.atan2(v1.y, v1.x)
        da = (ang1 - ang0 + math.pi) % (2 * math.pi) - math.pi
        for k in range(seg + 1):
            a = ang0 + da * k / seg
            out.append((c.x + r * math.cos(a), c.y + r * math.sin(a)))
    return out

# ---------------- A-frame (X/Z plane, front = -Y)
W, H = 8.4, 7.4
tri = rounded_poly([(-W / 2, 0), (W / 2, 0), (0, H)], 0.35)
prism("TriGlass", tri, 0.12, 0.03)
inset = rounded_poly([(-W / 2 + 0.22, 0.14), (W / 2 - 0.22, 0.14), (0, H - 0.3)], 0.3)
tube("TriNeon", [Vector((x, -0.09, z)) for x, z in inset], 0.07, 10)

# ---------------- front step: profile in Y/Z (front low, back high), extruded along X
SW, SD, HF, HB = 4.8, 2.4, 0.95, 1.35
prof = [(-SD / 2, 0), (SD / 2, 0), (SD / 2, HB), (-SD / 2, HF)]
bm = bmesh.new()
L = [bm.verts.new((-SW / 2, y, z)) for y, z in prof]
R = [bm.verts.new((SW / 2, y, z)) for y, z in prof]
bm.faces.new(L); bm.faces.new(list(reversed(R)))
for i in range(4):
    j = (i + 1) % 4
    bm.faces.new((L[j], L[i], R[i], R[j]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
step = finish("StepBody", bm, angle=35)
m = step.modifiers.new("b", "BEVEL"); m.width = 0.07; m.segments = 4; m.limit_method = "ANGLE"
apply_mods(step)
slope = Vector((0, SD, HB - HF)).normalized(); nrm = Vector((0, -(HB - HF), SD)).normalized()
mid = Vector((0, 0, (HF + HB) / 2)) + nrm * 0.03
top = tube("StepNeonTop", [mid + Vector((x, 0, 0)) + slope * s for x, s in rrect(SW - 0.2, math.hypot(SD, HB - HF) - 0.2, 0.12, 10)], 0.05, 10)
base = tube("StepNeonBase", [Vector((x, y, 0.06)) for x, y in rrect(SW + 0.03, SD + 0.03, 0.1, 6)], 0.045, 8)
c1 = tube("StepNeonC1", [Vector((-SW / 2 + 0.02, -SD / 2 - 0.02, 0.06)), Vector((-SW / 2 + 0.02, -SD / 2 - 0.02, HF - 0.04))], 0.045, 8, closed=False)
c2 = tube("StepNeonC2", [Vector((SW / 2 - 0.02, -SD / 2 - 0.02, 0.06)), Vector((SW / 2 - 0.02, -SD / 2 - 0.02, HF - 0.04))], 0.045, 8, closed=False)
join("StepNeon", [top, base, c1, c2])

# ---------------- board post
PH = 2.4
bm = bmesh.new()
pts = rrect(0.34, 0.34, 0.08, 4)
b0 = [bm.verts.new((x, y, 0)) for x, y in pts]
t0 = [bm.verts.new((x, y, PH)) for x, y in pts]
bm.faces.new(t0); bm.faces.new(list(reversed(b0)))
for i in range(len(pts)):
    j = (i + 1) % len(pts)
    bm.faces.new((b0[i], b0[j], t0[j], t0[i]))
finish("Post", bm, angle=35)
tube("PostNeon", [Vector((0, -0.19, 0.05)), Vector((0, -0.19, PH - 0.05))], 0.04, 8, closed=False)

# ---------------- centre every object on its own bounds, export
for ob in OBJ:
    bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.origin_set(type="ORIGIN_GEOMETRY", center="BOUNDS")
    ob.location = (0, 0, 0)
tris = {}
for ob in OBJ:
    ob.data.calc_loop_triangles()
    tris[ob.name] = (len(ob.data.loop_triangles), [round(v, 3) for v in ob.dimensions])
print("TRIS", sum(t[0] for t in tris.values()), tris)
bpy.ops.object.select_all(action="DESELECT")
for ob in OBJ: ob.select_set(True)
# use_active_scene: without it the exporter also writes objects selected in the file's OTHER scenes
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "NorthStarStand_v7.glb"), use_selection=True, use_active_scene=True, export_format="GLB", export_yup=True, export_materials="NONE")

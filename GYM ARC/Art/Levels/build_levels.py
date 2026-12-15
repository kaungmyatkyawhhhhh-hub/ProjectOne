# GYM ARC multi-level gym kit (15 Dec 2026): pit stair, mezzanine stair, pit rail, glass rail, column, deadlift platform.
# Local Roblox coords (x, y up, z); Blender (x, y, z) = (x, -z, y). Each group sits at its own x offset (OFF) in the file.
import bpy, bmesh, math, os
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__))
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene
PAL = {}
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

def lathe(key, prof, n=24, cx=0.0, cz=0.0):
    bm = bmk(key); rings = []
    for (r, y) in prof:
        rings.append([bm.verts.new(B((cx + r * math.cos(2 * math.pi * k / n), y, cz + r * math.sin(2 * math.pi * k / n)))) for k in range(n)] if r > 1e-4 else [bm.verts.new(B((cx, y, cz)))])
    for i in range(len(rings) - 1):
        A, C = rings[i], rings[i + 1]
        if len(A) == 1: [bm.faces.new((A[0], C[(k + 1) % n], C[k])) for k in range(n)]
        elif len(C) == 1: [bm.faces.new((A[k], A[(k + 1) % n], C[0])) for k in range(n)]
        else: [bm.faces.new((A[k], A[(k + 1) % n], C[(k + 1) % n], C[k])) for k in range(n)]


# ============================================================ PIT STAIR (top edge x=0 y=0, descends +x to x=15 y=-9, 12 wide z -6..6)
PRE, OX = "Pit", 0.0
N, RUN, DROP, HW = 14, 15.0 / 14, 9.0 / 14, 6.0
for k in range(1, N + 1):
    x0, x1, yt = (k - 1) * RUN, k * RUN, -k * DROP
    box("Step", ((x0 + x1) / 2, (yt - 9.6) / 2, 0), (RUN + 0.02, yt + 9.6, 2 * HW - 0.02), 0.03)
    box("Tread", ((x0 + x1) / 2 - 0.12, yt + 0.02, 0), (RUN - 0.45, 0.06, 2 * HW - 0.9), 0.015)          # ribbed rubber insert
for k in range(0, N):
    x = k * RUN
    box("Nosing", (x + 0.16, -k * DROP + 0.025, 0), (0.3, 0.07, 2 * HW - 0.5), 0.012)                 # yellow safety nosing
for sz in (-1, 1):
    z = sz * (HW + 0.3)
    hull("Cheek", [(x, y, z + dz) for dz in (-0.3, 0.3) for (x, y) in ((0, 0.5), (15, -8.5), (15, -9.6), (0, -9.6))])
    for i in range(5):
        x = 0.6 + i * 3.45; yb = 0.5 - 9.0 * x / 15
        box("Rail", (x, yb + 1.5, z), (0.16, 3.0, 0.16), 0.03)
    tube("Rail", (0.6, 0.5 + 3.0 - 9.0 * 0.6 / 15, z), (14.4, 0.5 + 3.0 - 9.0 * 14.4 / 15, z), 0.17, 0.05)
    tube("Rail", (0.6, 0.5 + 1.5 - 9.0 * 0.6 / 15, z), (14.4, 0.5 + 1.5 - 9.0 * 14.4 / 15, z), 0.1, 0.03)

# ============================================================ MEZZANINE STAIR (foot x=0 y=0, rises +x to x=16 y=10, 10 wide)
PRE, OX = "Mez", 30.0
N, RISE, HW = 16, 10.0 / 16, 5.0
for k in range(1, N + 1):
    box("Tread", (k - 0.5, k * RISE - 0.14, 0), (1.06, 0.28, 2 * HW - 0.6), 0.04)                    # oak tread
    box("Nosing", (k - 0.92, k * RISE + 0.005, 0), (0.18, 0.04, 2 * HW - 0.9), 0.01)                  # amber strip
for sz in (-1, 1):
    z = sz * (HW - 0.15)
    hull("Stringer", [(x, y + dy, z + dz) for dz in (-0.2, 0.2) for (x, y) in ((0, 0), (16, 10)) for dy in (0.35, -1.1)])
    for i in range(5):
        x = 0.8 + i * 3.6; yb = x * RISE + 0.35
        box("Rail", (x, yb + 1.55, z), (0.14, 3.1, 0.14), 0.03)
    hull("Glass", [(x, x * RISE + dy, z + dz) for dz in (-0.04, 0.04) for x in (0.9, 15.2) for dy in (0.6, 3.0)])
    tube("Rail", (0.8, 0.8 * RISE + 3.45, z), (15.6, 15.6 * RISE + 3.45, z), 0.18, 0.06)
box("Landing", (0.0, 0.03, 0), (1.2, 0.06, 2 * HW), 0.01)

# ============================================================ PIT RAIL segment (4 long along x, floor y=0): black steel + yellow kick plate
PRE, OX = "PR", 60.0
for x in (-2.0, 2.0): box("Rail", (x, 1.65, 0), (0.18, 3.3, 0.18), 0.03)
tube("Rail", (-2.0, 3.3, 0), (2.0, 3.3, 0), 0.18, 0.06)
tube("Rail", (-2.0, 1.75, 0), (2.0, 1.75, 0), 0.1, 0.03)
box("Kick", (0, 0.2, 0), (4.0, 0.4, 0.08), 0.015)

# ============================================================ GLASS RAIL segment (4 long along x)
PRE, OX = "GR", 70.0
for x in (-2.0, 2.0): box("Rail", (x, 1.7, 0), (0.16, 3.4, 0.16), 0.03)
box("Shoe", (0, 0.18, 0), (4.0, 0.36, 0.22), 0.02)
box("Glass", (0, 1.8, 0), (3.7, 2.8, 0.08), 0.01)
tube("Rail", (-2.08, 3.45, 0), (2.08, 3.45, 0), 0.2, 0.07)

# ============================================================ COLUMN (y 0..10) under the mezzanine deck
PRE, OX = "Col", 80.0
box("Steel", (0, 5, 0), (1.1, 10, 1.1), 0.06)
box("Plate", (0, 0.08, 0), (1.8, 0.16, 1.8), 0.03)
box("Plate", (0, 9.85, 0), (1.6, 0.3, 1.6), 0.03)

# ============================================================ DEADLIFT PLATFORM 8 x 8 (bar along x): oak centre, rubber plate-landing sides, steel edge
PRE, OX = "Plat", 90.0
box("Edge", (0, 0.12, 0), (8.0, 0.24, 8.0), 0.04)
box("Wood", (0, 0.26, 0), (3.6, 0.06, 7.6), 0.01)
for sx in (-1, 1): box("Rubber", (sx * 2.85, 0.26, 0), (1.9, 0.06, 7.6), 0.01)

PRE = "Ref"
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    bpy.ops.mesh.primitive_cube_add(size=0.3, location=(x, -30, 0.15)); bpy.context.active_object.name = nm

PAL.update({"Step": "#3A3B3E", "Tread": "#1A1B1D", "Nosing": "#E2A92A", "Cheek": "#2E2F32", "Rail": "#1E2024", "Stringer": "#1E2024",
            "Glass": "#9FB4C0", "Landing": "#E2A92A", "Kick": "#E2A92A", "Shoe": "#1E2024", "Steel": "#25282D", "Plate": "#25282D",
            "Edge": "#1E2024", "Wood": "#7A5634", "Rubber": "#141516"})
OFF = {"Pit": 0, "Mez": 30, "PR": 60, "GR": 70, "Col": 80, "Plat": 90}
NAME = {"Pit": "Pit_", "Mez": "Mez_", "PR": "PRail_", "GR": "GRail_", "Col": "Col_", "Plat": "Plat_"}
mats = {}; tris = {}
for k, bm in BMS.items():
    if len(bm.verts) == 0: continue
    pre, key = k.split("_", 1)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.edges.ensure_lookup_table()
    bmesh.ops.split_edges(bm, edges=[e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(50)])
    bmesh.ops.triangulate(bm, faces=bm.faces)
    nm = NAME[pre] + key
    me = bpy.data.meshes.new(nm); bm.to_mesh(me); bm.free()
    uv = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        n = poly.normal; ax = max(range(3), key=lambda i: abs(n[i]))
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            a, b2 = [(co.y, co.z), (co.x, co.z), (co.x, co.y)][ax]; uv.data[li].uv = (a / 4, b2 / 4)
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(nm, me); sc.collection.objects.link(ob)
    if key not in mats:
        mt = bpy.data.materials.new("LV_" + key); mt.use_nodes = True; h = PAL.get(key, "#808080")
        rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
        bs = next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); bs.inputs["Base Color"].default_value = rgba; mats[key] = mt
    me.materials.append(mats[key]); tris[nm] = len(me.polygons)
print("tris", tris, sum(tris.values()))
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "LevelsKit.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "LevelsKit.glb")))

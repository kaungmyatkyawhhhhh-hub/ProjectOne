# GYM ARC Stretch & Recovery kit (15 Dec 2026): stretch mat, plyo boxes, foam roller, wall bars. Same helpers as build_levels.py.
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

# ============================================================ STRETCH MAT 2.4 x 6, rubber with a thin raised border
PRE, OX = "Mat", 0.0
box("Mat", (0, 0.05, 0), (2.4, 0.1, 6.0), 0.04)
loop_tube("MatEdge", rrect(1.17, 2.97, 0.08), 0.1, 0.03, 4)
# ============================================================ PLYO BOXES: 30 / 24 / 18 inch, birch ply, black rubber tops, routed handholds
PRE, OX = "Plyo", 10.0
for (x, h, w, d) in ((0.0, 2.5, 3.0, 2.4), (3.4, 2.0, 2.6, 2.2), (6.4, 1.5, 2.2, 2.0)):
    box("Ply", (x, h / 2, 0), (w, h, d), 0.07)
    box("PlyTop", (x, h + 0.02, 0), (w - 0.25, 0.05, d - 0.25), 0.015)
    for sz in (-1, 1): box("Hole", (x, h * 0.72, sz * (d / 2 + 0.005)), (w * 0.32, 0.28, 0.03), 0.012)
# ============================================================ FOAM ROLLER 3 long, dimpled bands
PRE, OX = "Roll", 20.0
cyl("Foam", (-1.5, 0.3, 0), (1.5, 0.3, 0), 0.3, 18)
for k in range(5):
    cyl("Band", (-1.25 + k * 0.62, 0.3, 0), (-1.13 + k * 0.62, 0.3, 0), 0.315, 18)
# ============================================================ WALL BARS 3.4 wide x 8 tall (stall bars), oak rails + rungs
PRE, OX = "Bars", 30.0
for sx in (-1, 1): box("Oak", (sx * 1.6, 4.0, 0), (0.28, 8.0, 0.32), 0.04)
for k in range(15): cyl("Rung", (-1.48, 0.6 + k * 0.5, 0), (1.48, 0.6 + k * 0.5, 0), 0.075, 10)
for sx in (-1, 1):
    for y in (1.0, 7.0): box("Bracket", (sx * 1.6, y, -0.3), (0.2, 0.3, 0.35), 0.02)

PRE = "Ref"
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    bpy.ops.mesh.primitive_cube_add(size=0.3, location=(x, -30, 0.15)); bpy.context.active_object.name = nm
PAL.update({"Mat": "#1C1D20", "MatEdge": "#2C2E33", "Ply": "#B08A5C", "PlyTop": "#1A1B1D", "Hole": "#3B2A1C",
            "Foam": "#24262A", "Band": "#B8862A", "Oak": "#8A6A44", "Rung": "#8A6A44", "Bracket": "#25282D"})
NAME = {"Mat": "Mat_", "Plyo": "Plyo_", "Roll": "Roll_", "Bars": "Bars_"}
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
        mt = bpy.data.materials.new("RC_" + key); mt.use_nodes = True; h = PAL.get(key, "#808080")
        rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
        bs = next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); bs.inputs["Base Color"].default_value = rgba; mats[key] = mt
    me.materials.append(mats[key]); tris[nm] = len(me.polygons)
print("tris", tris, sum(tris.values()))
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "RecoveryKit.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "RecoveryKit.glb")))

# Fix a Bot - Bot Tester (replaces the black slab on the workbench).
# Built from sheet_turnaround_v1.jpeg + sheet_exploded_v1.jpeg, numbers in build_spec.json.
# Run: blender -b -P build_tester.py -- <outdir>
# Axes: written in Roblox units (X right, Y up, Z toward the screen side); converted to Blender
# with B = (X, -Z, Y). Low-poly prop: chamfered boxes, 12-16 sided round parts, flat shading.
import bpy, bmesh, json, math, os, sys
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else HERE
S = json.load(open(os.path.join(HERE, "build_spec.json")))

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def B(x, y, z):
    return Vector((x, -z, y))


def hexcol(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [((v + 0.055) / 1.055) ** 2.4 if v > 0.04045 else v / 12.92 for v in c] + [1]


MATS = {}


def mat(name, h):
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = hexcol(h)
    bsdf.inputs["Roughness"].default_value = 0.8
    m.diffuse_color = hexcol(h)
    m["hex"] = h
    MATS[name] = m
    return m


def finish(obj, name, h):
    obj.name = name
    obj.data.name = name
    obj.data.materials.clear()
    obj.data.materials.append(mat(name + "_m", h))
    for p in obj.data.polygons:
        p.use_smooth = False
    return obj


def box(name, size, centre, h, chamfer=0.0):
    """size/centre in Roblox units (X, Y, Z)."""
    sx, sy, sz = size
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector((sx, sz, sy)), verts=bm.verts)
    if chamfer > 0:
        bmesh.ops.bevel(bm, geom=bm.verts[:] + bm.edges[:], offset=chamfer, segments=1, affect="EDGES")
    bmesh.ops.translate(bm, vec=B(*centre), verts=bm.verts)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    scene.collection.objects.link(obj)
    return finish(obj, name, h)


def cyl(name, r, length, centre, axis, h, sides=14, r2=None):
    """axis: 'z' (out of the front), 'y' (up) or 'x'. r2 = radius at the far end (taper)."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=sides, radius1=r, radius2=r2 if r2 is not None else r, depth=length)
    # cone is along Blender Z (= Roblox Y)
    if axis == "z":
        bmesh.ops.rotate(bm, verts=bm.verts, cent=Vector(), matrix=Matrix.Rotation(math.radians(90), 3, "X"))
        bmesh.ops.scale(bm, vec=Vector((1, -1, 1)), verts=bm.verts)  # +Roblox Z = -Blender Y
    elif axis == "x":
        bmesh.ops.rotate(bm, verts=bm.verts, cent=Vector(), matrix=Matrix.Rotation(math.radians(90), 3, "Y"))
    bmesh.ops.translate(bm, vec=B(*centre), verts=bm.verts)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    bmesh_fix(me)
    obj = bpy.data.objects.new(name, me)
    scene.collection.objects.link(obj)
    return finish(obj, name, h)


def bmesh_fix(me):
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)  # weld curve caps to the tube
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()


def tube(name, pts, radius, h, sides=8):
    """A faceted tube along a list of Roblox-space points (closed caps)."""
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = radius
    cu.bevel_resolution = max(0, sides // 4 - 1)
    cu.use_fill_caps = True
    sp = cu.splines.new("POLY")
    sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        v = B(*p)
        sp.points[i].co = (v.x, v.y, v.z, 1)
    obj = bpy.data.objects.new(name, cu)
    scene.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    for o in scene.objects:
        o.select_set(o == obj)
    bpy.ops.object.convert(target="MESH")
    obj = bpy.context.view_layer.objects.active
    bmesh_fix(obj.data)
    return finish(obj, name, h)


def join(name, objs):
    for o in scene.objects:
        o.select_set(o in objs)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    o.name = name
    o.data.name = name
    return o


W, H, D = S["cabinet"]["size"]
FRONT = D / 2

# --- cabinet + back plate --------------------------------------------------
box("Cabinet", (W, H, D), (0, H / 2, 0), S["cabinet"]["color"], S["cabinet"]["chamfer"])
bp = S["back_plate"]
box("BackPlate", bp["size"], bp["centre"], bp["color"], 0.04)

# --- front bezel: outer frame (4 chamfered bars) + inner lip + screen ------
bz = S["bezel"]
cx, cy = bz["centre"]
ow, oh = bz["outer"]
iw, ih = bz["inner"]
proud = bz["proud"]
zc = FRONT + proud / 2 - 0.02
tb, sb = (oh - ih) / 2, (ow - iw) / 2
bars = [
    box("bz_t", (ow, tb, proud), (cx, cy + oh / 2 - tb / 2, zc), bz["color"], 0.05),
    box("bz_b", (ow, tb, proud), (cx, cy - oh / 2 + tb / 2, zc), bz["color"], 0.05),
    box("bz_l", (sb, ih + 0.02, proud), (cx - ow / 2 + sb / 2, cy, zc), bz["color"], 0.05),
    box("bz_r", (sb, ih + 0.02, proud), (cx + ow / 2 - sb / 2, cy, zc), bz["color"], 0.05),
]
join("Bezel", bars)
# inner dark lip (a step down toward the glass)
sc = S["screen"]
lw, lh = iw - 0.02, ih - 0.02
lip_t = (lh - sc["size"][1]) / 2
lip_s = (lw - sc["size"][0]) / 2
lz = FRONT + 0.04
lips = [
    box("lp_t", (lw, lip_t, 0.1), (cx, cy + lh / 2 - lip_t / 2, lz), "#34505A", 0.02),
    box("lp_b", (lw, lip_t, 0.1), (cx, cy - lh / 2 + lip_t / 2, lz), "#34505A", 0.02),
    box("lp_l", (lip_s, sc["size"][1], 0.1), (cx - lw / 2 + lip_s / 2, cy, lz), "#34505A", 0.02),
    box("lp_r", (lip_s, sc["size"][1], 0.1), (cx + lw / 2 - lip_s / 2, cy, lz), "#34505A", 0.02),
]
join("BezelLip", lips)
SCREEN_Z = FRONT + 0.03  # glass just proud of the cabinet face; the bezel (0.17) and lip give the recess
box("Screen", (sc["size"][0], sc["size"][1], 0.06), (cx, cy, SCREEN_Z - 0.03), sc["color"])

# --- test button + lamps ---------------------------------------------------
bt = S["button"]
bx, by = bt["centre"]
cyl("ButtonRing", bt["ring_radius"], bt["ring_proud"] + 0.04, (bx, by, FRONT + bt["ring_proud"] / 2 - 0.02), "z", bt["ring_color"], 16)
cyl("TestButton", bt["radius"], bt["proud"] + 0.04, (bx, by, FRONT + bt["proud"] / 2 - 0.02), "z", bt["color"], 16, r2=bt["radius"] * 0.88)
for i, lp in enumerate(S["lamps"]):
    lx, ly = lp["centre"]
    cyl("LampRing%d" % (i + 1), S["lamp_ring_radius"], 0.08, (lx, ly, FRONT + 0.02), "z", "#818B8D", 12)
    cyl("Lamp%d" % (i + 1), S["lamp_radius"], 0.12, (lx, ly, FRONT + 0.05), "z", lp["color"], 12, r2=S["lamp_radius"] * 0.8)

# --- handle on top ---------------------------------------------------------
hd = S["handle"]
mt = S["handle_mounts"]
top = H
for i, mx in enumerate(mt["x"]):
    box("HandleMount%d" % (i + 1), mt["size"], (mx, top + mt["size"][1] / 2 - 0.01, hd["z"]), mt["color"], 0.04)
half = hd["span"] / 2 - hd["bar"] / 2
ytop = top + hd["top_above_cabinet"] - hd["bar"] / 2
ybase = top + mt["size"][1] - 0.02
legs_in = 0.28
pts = [(-half + 0.05, ybase, hd["z"]), (-half + legs_in, ytop, hd["z"]), (half - legs_in, ytop, hd["z"]), (half - 0.05, ybase, hd["z"])]
tube("Handle", pts, hd["bar"] / 2 + 0.02, hd["color"], sides=8)

# --- feet and top screw caps -----------------------------------------------
ft = S["feet"]
feet = [cyl("f%d" % i, ft["radius"], ft["height"] + 0.04, (sx * ft["x"], -ft["height"] / 2 + 0.02, sz * ft["z"]), "y", ft["color"], 12, r2=ft["radius"] * 1.06)
        for i, (sx, sz) in enumerate([(-1, -1), (1, -1), (-1, 1), (1, 1)])]
join("Feet", feet)
sw = S["screws_top"]
caps = [cyl("s%d" % i, sw["r"], 0.08, (sx * sw["x"], H + 0.01, sz * sw["z"]), "y", sw["color"], 8)
        for i, (sx, sz) in enumerate([(-1, -1), (1, -1), (-1, 1), (1, 1)])]
join("TopScrews", caps)

# --- side vents (recessed dark slots on both sides) ------------------------
vt = S["vents"]
slots = []
for side in (-1, 1):
    for gz in vt["groups_z"]:
        for ry in vt["rows_y"]:
            slots.append(box("v", (0.06, vt["slot"][1], vt["slot"][0]), (side * (W / 2 - 0.01), ry, gz), vt["color"], 0.0))
join("Vents", slots)

# --- hooks, cable coils, clamps (red lead left, black lead right) ----------
hk = S["hooks"]
co = S["coils"]
cl = S["clamps"]
for side, lead, sleeve_col in ((-1, "Red", cl["red"]), (1, "Black", cl["black"])):
    sx = side
    # J hook: out from the side wall, then up
    x0, x1 = sx * (W / 2 - 0.02), sx * (W / 2 + 0.2)
    tube("Hook" + ("L" if side < 0 else "R"),
         [(x0, hk["y"][0], hk["z"]), (x1, hk["y"][0], hk["z"]), (x1, hk["y"][1], hk["z"])], 0.06, hk["color"], 8)
    # coil: loops hanging from the hook (top of each loop on the hook)
    loops = []
    cxx = sx * (W / 2 + 0.2)
    ytop = hk["y"][0] + 0.03
    for t in range(co["turns"]):
        off = sx * (t - (co["turns"] - 1) / 2) * 0.17
        ry = co["ry"] - t * 0.03
        rz = co["rz"] - t * 0.04
        yc = ytop - ry
        pts = []
        for k in range(15):
            a = 2 * math.pi * k / 14
            pts.append((cxx + off, yc + ry * math.cos(a), hk["z"] + rz * math.sin(a)))
        loops.append(tube("c%d" % t, pts, co["cable_r"], co["color"], 6))
    # the lead's free end drops from the coil bottom to the clamp, toward the front
    yb = ytop - 2 * co["ry"]
    end = (cxx + sx * 0.12, 1.12, hk["z"] + 0.62)
    loops.append(tube("lead", [(cxx, yb + 0.04, hk["z"] + 0.1), (cxx + sx * 0.12, yb + 0.25, hk["z"] + 0.5), (cxx + sx * 0.25, 1.0, hk["z"] + 0.65), (end[0], end[1] + 0.06, end[2])], co["cable_r"], co["color"], 6))
    join("Coil" + lead, loops)
    # clamp hanging from the lead end: sleeve (insulated grip) then two steel jaws
    ex, ey, ez = end
    sl = cl["sleeve_len"]
    cyl(lead + "ClampSleeve", cl["sleeve_r"], sl, (ex, ey - sl / 2, ez), "y", sleeve_col, 8, r2=cl["sleeve_r"] * 1.25)
    jl = cl["length"] - sl
    jaws = []
    for j in (-1, 1):
        jaws.append(box("jaw", (0.09, jl, 0.14), (ex + j * 0.08, ey - sl - jl / 2 + 0.03, ez), cl["jaw"], 0.02))
        # little teeth tips bent inward
        jaws.append(box("tip", (0.12, 0.1, 0.14), (ex + j * 0.05, ey - sl - jl + 0.08, ez), cl["jaw"], 0.02))
    jo = join(lead + "ClampJaws", jaws)
    # tilt the whole clamp outward about the lead end, like the sheet (about 25 deg)
    sleeve = bpy.data.objects[lead + "ClampSleeve"]
    piv = B(ex, ey, ez)
    R = Matrix.Translation(piv) @ Matrix.Rotation(math.radians(12 * sx), 4, Vector((0, -1, 0))) @ Matrix.Translation(-piv)
    for ob in (sleeve, jo):
        ob.data.transform(R)

# --- import markers (KitRef / KitRefX give the import turn in Studio) -------
box("KitRef", (0.3, 0.3, 0.3), (0, -30, 0), "#FFFFFF")
box("KitRefX", (0.3, 0.3, 0.3), (100, -30, 0), "#FFFFFF")

tris = 0
report = {}
for o in scene.objects:
    if o.type != "MESH":
        continue
    o.data.calc_loop_triangles()
    n = len(o.data.loop_triangles)
    report[o.name] = n
    if not o.name.startswith("KitRef"):
        tris += n
print("TRIS", tris)
json.dump({"tris": tris, "parts": report, "colors": {o.name: o.data.materials[0]["hex"] for o in scene.objects if o.type == "MESH"}},
          open(os.path.join(OUT, "build_report.json"), "w"), indent=1)

bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "tester.blend"))
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "tester.glb"), export_format="GLB", use_selection=False)
print("DONE")

"""ABSOLUTE ZERO frost lift kit (8 Dec 2026, worker lift-fx). roblox-3d-model-from-sheet: sheet/sheet_chatgpt.png +
sheet/build_spec.json (ChatGPT read its own sheet; Gemini image service was down) -> HD ice pieces, each in ONE shared frame
(Roblox keeps the relative layout of a Model upload):
  AZS_Shell / AZS_Core   ICE SPIKE: tall bevelled hex crystal + 2 small leaning base crystals; dim core in the main crystal
  AZR_Shell / AZR_Core   FROST RING: hex-section band + 12 crystal teeth leaning out; a thin inner glow band
  AZH_Shell / AZH_Core   SHARD: double-pointed hex shard (hangs, then shatters)
  AZC1 / AZC2 / AZC3     CHIPS: three broken ice chips (the shatter)
No crack slabs (founder 7 Dec: they read as flat white paper squares).
Out: mesh/AbsoluteZero.glb, gate/az_<PIECE>_<view>.png (silhouettes), gate/az_look.png, gate/az_report.json
usage: "C:\\Program Files\\Blender Foundation\\Blender 3.6\\blender.exe" -b --factory-startup --python build_az.py"""
import bpy, bmesh, math, os, json, random
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))["pieces"]
bpy.ops.wm.read_factory_settings(use_empty=True)
scn = bpy.context.scene
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
os.makedirs(os.path.join(HERE, "mesh"), exist_ok=True)
rnd = random.Random(19)


def crystal(bm, h, rx, ry, sides, tip, taper=1.0, sections=3, M=Matrix(), double=False, low_tip=0.0, widest=0.5):
    """an n-side crystal: base ring (tapered) -> body rings -> pyramid tip; double = a tip at both ends"""
    def ring(z, s, k):
        out = []
        for i in range(sides):
            a = 2 * math.pi * i / sides
            w = 1 + 0.045 * math.sin(i * 2.3 + k * 1.7)  # natural facet widths
            out.append(bm.verts.new(M @ Vector((rx * s * w * math.cos(a), ry * s * w * math.sin(a), z))))
        return out
    if double:
        z0, z1 = h * low_tip, h * (1 - tip)
        zs = [z0, h * widest - (z1 - z0) * 0.07, h * widest + (z1 - z0) * 0.07, z1]
        rings = [ring(zs[0], 0.78, 0), ring(zs[1], 1.0, 1), ring(zs[2], 1.0, 2), ring(zs[3], 0.8, 3)]
    else:
        body = h * (1 - tip)
        rings = [ring(body * j / sections, taper + (1 - taper) * (j / sections) ** 0.6, j) for j in range(sections + 1)]
    for a, b in zip(rings, rings[1:]):
        for i in range(sides):
            bm.faces.new((a[i], a[(i + 1) % sides], b[(i + 1) % sides], b[i]))
    top = bm.verts.new(M @ Vector((rx * 0.05, -ry * 0.04, h)))
    for i in range(sides):
        bm.faces.new((rings[-1][i], rings[-1][(i + 1) % sides], top))
    bot = bm.verts.new(M @ Vector((-rx * 0.04, ry * 0.03, 0 if double else -0.01)))
    for i in range(sides):
        bm.faces.new((rings[0][(i + 1) % sides], rings[0][i], bot))


def obj(name, bm, bevel=None, smooth=True):
    me = bpy.data.meshes.new(name); bm.normal_update(); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); scn.collection.objects.link(o)
    if bevel:
        b = o.modifiers.new("bevel", "BEVEL"); b.width = bevel; b.segments = 2; b.limit_method = "ANGLE"
        b.angle_limit = math.radians(25); b.harden_normals = True
        bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier="bevel")
    o.data.use_auto_smooth = True; o.data.auto_smooth_angle = math.radians(40)
    for p in o.data.polygons: p.use_smooth = smooth
    return o


def spike():
    sp = SPEC["ICE_SPIKE"]; mc = sp["main_crystal"]
    shell, core = bmesh.new(), bmesh.new()
    rx, ry = mc["W"] / 2, mc["D"] / 2
    crystal(shell, mc["H"], rx, ry, 6, mc["tip_length_fraction"], mc["body_taper_ratio"], 3)
    crystal(core, mc["H"] * 0.55, rx * 0.3, ry * 0.3, 6, 0.35, 1.0, 2, M=Matrix.Translation((0, 0, mc["H"] * 0.1)))  # thin + dim: never a tube light
    for bc in sp["base_crystals"]:
        o = bc["offset_from_centre"]; side = 1 if o["X"] > 0 else -1
        # base crystals lean out and sink into the main one's foot (no gap, no floating)
        # (gate 1) the sheet's top view puts them at the front corners and its side view shows them leaning wider than the spec
        M = Matrix.Translation((side * 0.85, -0.55, -0.05)) @ Matrix.Rotation(math.radians(30) * side, 4, "Y")
        crystal(shell, bc["H"], bc["W"] / 2, bc["D"] / 2, 6, bc["tip_length_fraction"], 0.9, 2, M=M)
    return [obj("AZS_Shell", shell, bevel=mc["bevel_width"]), obj("AZS_Core", core, bevel=mc["bevel_width"] * 0.5)]


def ring():
    sp = SPEC["FROST_RING"]; seg = 30
    shell, core = bmesh.new(), bmesh.new()
    # (gate 1) the sheet's ring is chunkier than the spec's numbers: band ~0.9 wide x 0.6 thick, teeth ~1.3 long (sheet wins)
    bw, bt = 0.45, 0.3
    rmid = sp["band_outer_radius"] - bw

    def torus(bm, rm, w, t, z0=0.0):
        sec = [(w, 0), (w * 0.5, t), (-w * 0.5, t), (-w, 0), (-w * 0.5, -t), (w * 0.5, -t)]  # hex cross-section
        rows = []
        for i in range(seg):
            a = 2 * math.pi * i / seg
            rows.append([bm.verts.new(((rm + dx) * math.cos(a), (rm + dx) * math.sin(a), z0 + dz)) for dx, dz in sec])
        for i in range(seg):
            A, B = rows[i], rows[(i + 1) % seg]
            for j in range(6):
                bm.faces.new((A[j], B[j], B[(j + 1) % 6], A[(j + 1) % 6]))
    torus(shell, rmid, bw, bt)
    torus(core, rmid - bw * 0.55, bw * 0.3, bt * 0.45)
    tg = sp["tooth_geometry"]; n = sp["tooth_count"]
    lean = math.radians(48)  # sheet: teeth stand up in the side view and stick out ~0.65 past the band in the top view
    for i in range(n):
        a = 2 * math.pi * i / n
        M = Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((rmid + bw * 0.4, 0, bt * 0.3)) @ Matrix.Rotation(lean, 4, "Y")
        crystal(shell, 1.35, 0.55, 0.42, 4, 0.6, 1.0, 1, M=M)
    return [obj("AZR_Shell", shell, bevel=sp["bevel_width"]), obj("AZR_Core", core)]


def shard():
    sp = SPEC["SHARD"]; s = sp["overall_size"]
    shell, core = bmesh.new(), bmesh.new()
    crystal(shell, s["H"], s["W"] / 2, s["D"] / 2, 6, sp["tip_length_fraction"]["upper"], double=True,
            low_tip=sp["tip_length_fraction"]["lower"], widest=sp["widest_point_height_fraction"])
    crystal(core, s["H"] * 0.6, s["W"] / 2 * 0.45, s["D"] / 2 * 0.45, 6, 0.4, double=True, low_tip=0.4, widest=0.5,
            M=Matrix.Translation((0, 0, s["H"] * 0.2)))
    return [obj("AZH_Shell", shell, bevel=sp["bevel_width"]), obj("AZH_Core", core)]


def chips():
    """(gate 1) traced from the sheet's side view (sheet/chips_trace.json): each outline is a 3-layer prism, the front and
    back faces shrunk toward the middle so every chip reads as a bevelled broken wedge"""
    out = []
    for k, c in enumerate(json.load(open(os.path.join(HERE, "sheet", "chips_trace.json")))):
        bm = bmesh.new()
        pts = [Vector((x, 0, z)) for x, z in c["pts"]]
        ctr = sum(pts, Vector()) / len(pts)
        layers = []
        for y, sc in ((-c["D"] / 2, 0.72), (0, 1.0), (c["D"] / 2, 0.72)):
            layers.append([bm.verts.new(ctr + (p - ctr) * sc + Vector((0, y, 0))) for p in pts])
        n = len(pts)
        for A, B in zip(layers, layers[1:]):
            for i in range(n):
                bm.faces.new((A[i], A[(i + 1) % n], B[(i + 1) % n], B[i]))
        bm.faces.new(layers[0]); bm.faces.new(list(reversed(layers[-1])))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.transform(Matrix.Translation(-Vector((ctr.x, 0, 0))))
        out.append(obj("AZC%d" % (k + 1), bm, bevel=SPEC["CHIPS"]["chips"][k]["bevel_width"]))
    return out


MAT = {}
def mat(name, col, emit=0.0, alpha=1.0, trans=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    c = tuple((int(col[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
    b.inputs["Base Color"].default_value = c; b.inputs["Roughness"].default_value = 0.06
    if emit: b.inputs["Emission"].default_value = c; b.inputs["Emission Strength"].default_value = emit
    if trans: b.inputs["Transmission"].default_value = trans; b.inputs["IOR"].default_value = 1.31
    if alpha < 1: b.inputs["Alpha"].default_value = alpha; m.blend_method = "BLEND"; m.use_screen_refraction = True
    return m

MS, MC = mat("Shell", "#6FD3F7", alpha=0.55, trans=0.85), mat("Core", "#35C9F5", emit=1.4)
groups = {"ICE_SPIKE": spike(), "FROST_RING": ring(), "SHARD": shard(), "CHIPS": chips()}
xs = {"ICE_SPIKE": 0, "FROST_RING": 10, "SHARD": 20, "CHIPS": 26}
report = {}
for key, objs in groups.items():
    for o in objs:
        o.data.materials.append(MC if o.name.endswith("_Core") else MS)
    tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs)
    report[key] = {"tris": tris, "dims": {o.name: [round(v, 3) for v in o.dimensions] for o in objs}}
# chips side by side like the sheet (CHIPS is gated as one row)
for i, o in enumerate(groups["CHIPS"]): o.location.x = [0, 1.15, 2.0][i]  # the sheet row spacing

# gate silhouettes (white on black, flat, ortho): side = from -Y, top = from +Z; SHARD "top" on the sheet is its face view (from +X)
scn.render.engine = "BLENDER_WORKBENCH"; scn.display.shading.light = "FLAT"; scn.display.shading.color_type = "SINGLE"
scn.display.shading.single_color = (1, 1, 1); scn.world = bpy.data.worlds.new("w"); scn.world.color = (0, 0, 0)
scn.render.resolution_x = scn.render.resolution_y = 512
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
cam.data.type = "ORTHO"
for key, objs in groups.items():
    shells = [o for o in objs if not o.name.endswith("_Core")]
    for o in scn.objects:
        if o.type == "MESH": o.hide_render = o not in shells
    bb = [o.matrix_world @ Vector(c) for o in shells for c in o.bound_box]
    lo = Vector([min(v[k] for v in bb) for k in range(3)]); hi = Vector([max(v[k] for v in bb) for k in range(3)])
    ctr = (lo + hi) / 2; cam.data.ortho_scale = max(hi - lo) * 1.1
    views = (("side", ctr + Vector((0, -30, 0)), (math.pi / 2, 0, 0)),
             ("top", ctr + Vector((30, 0, 0)), (math.pi / 2, 0, math.pi / 2)) if key == "SHARD" else ("top", ctr + Vector((0, 0, 30)), (0, 0, 0)))
    for view, loc, rot in views:
        cam.location = loc; cam.rotation_euler = rot
        scn.render.filepath = os.path.join(HERE, "gate", "az_%s_%s.png" % (key, view)); bpy.ops.render.render(write_still=True)

# look render (EEVEE): the pieces on a dark floor under cool light
for o in scn.objects:
    if o.type == "MESH": o.hide_render = False
groups["FROST_RING"][0].location.x = groups["FROST_RING"][1].location.x = 10
for o in groups["SHARD"]: o.location = (19, 0, 1.5)
for o in groups["CHIPS"]: o.location.x += 22
w = scn.world; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.03, 0.05, 0.12, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 1
bpy.ops.mesh.primitive_plane_add(size=80, location=(12, 0, -0.02)); fl = bpy.context.active_object
fm = bpy.data.materials.new("fl"); fm.use_nodes = True
next(n for n in fm.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0.02, 0.03, 0.06, 1); fl.data.materials.append(fm)
for loc, e, col in (((14, -14, 12), 4000, (1, 0.97, 0.92)), ((2, 10, 6), 2000, (0.5, 0.8, 1)), ((24, 8, 3), 1500, (0.6, 0.9, 1))):
    L = bpy.data.objects.new("L", bpy.data.lights.new("L", "AREA")); scn.collection.objects.link(L)
    L.location = loc; L.data.energy = e; L.data.color = col; L.data.size = 6
    L.rotation_euler = (Vector((12, 0, 1)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
cam.data.type = "PERSP"; cam.data.lens = 30; cam.location = (12, -26, 9)
cam.rotation_euler = (Vector((12, 0, 2)) - cam.location).to_track_quat("-Z", "Y").to_euler()
scn.render.engine = "BLENDER_EEVEE"; e = scn.eevee; e.use_ssr = e.use_ssr_refraction = e.use_bloom = True; e.bloom_intensity = 0.06
scn.render.resolution_x, scn.render.resolution_y = 1600, 700; scn.view_settings.view_transform = "Filmic"
scn.render.filepath = os.path.join(HERE, "gate", "az_look.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(fl)

# export: every group back at the origin (each group = one shared frame), chips keep their row
for key, objs in groups.items():
    for o in objs:
        if key != "CHIPS": o.location = (0, 0, 0)
for i, o in enumerate(groups["CHIPS"]): o.location = (0, 0, 0)
for o in scn.objects: o.select_set(o.type == "MESH")
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "mesh", "AbsoluteZero.glb"), use_selection=True, export_apply=True, export_yup=True)
json.dump(report, open(os.path.join(HERE, "gate", "az_report.json"), "w"), indent=1)
print("AZREPORT", json.dumps(report))

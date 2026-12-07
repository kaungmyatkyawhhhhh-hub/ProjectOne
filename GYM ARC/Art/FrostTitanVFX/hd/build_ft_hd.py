"""Frost Titan HD ice (7 Dec 2026, owner rule: skins are NOT low-poly). roblox-3d-model-from-sheet: sheet_hd_gemini.jpg +
build_spec_hd.json (Gemini) -> 3 pieces, each 3 meshes in ONE shared frame (so Roblox keeps their relative layout):
  HDS_* shard, HDT_* twin (double pointed), HDC_* cluster (1 tall + 5 leaning, no slab)
  *_Shell clear ice (bevelled, smooth-shaded with hard bevel edges), *_Core a thin dim inner glow, *_Crack thin fracture slabs
Out: ../mesh/FrostTitanHD.glb, gate/hd_*.png (side/top silhouettes), gate/hd_look.png, gate/hd_report.json
usage: "C:\\Program Files\\Blender Foundation\\Blender 3.6\\blender.exe" -b --factory-startup --python build_ft_hd.py"""
import bpy, bmesh, math, os, json
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__))
SP = json.load(open(os.path.join(HERE, "build_spec_hd.json")))
bpy.ops.wm.read_factory_settings(use_empty=True)
scn = bpy.context.scene
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)


def crystal_bm(bm, h, r, sides, tip, taper, twist=0.0, double=False, M=Matrix()):
    """a hex (or n-side) crystal into bm: base ring (tapered) -> body rings -> pyramid tip (double: a tip at both ends)"""
    def ring(z, s, k):
        out = []
        for i in range(sides):
            a = 2 * math.pi * i / sides + twist
            rr = r * s * (1 + 0.05 * math.sin(i * 2.3 + k * 1.7))  # natural facet widths (not noise)
            out.append(bm.verts.new(M @ Vector((rr * math.cos(a), rr * math.sin(a), z))))
        return out
    body = h * (1 - tip * (2 if double else 1))
    z0 = h * tip if double else 0.0
    rings = [ring(z0, 0.98 if double else taper, 0), ring(z0 + body * 0.5, 1.0, 1), ring(z0 + body, 0.97, 2)]
    for a, b in zip(rings, rings[1:]):
        for i in range(sides):
            bm.faces.new((a[i], a[(i + 1) % sides], b[(i + 1) % sides], b[i]))
    top = bm.verts.new(M @ Vector((r * 0.06, -r * 0.04, h)))
    for i in range(sides):
        bm.faces.new((rings[-1][i], rings[-1][(i + 1) % sides], top))
    if double:
        bot = bm.verts.new(M @ Vector((-r * 0.05, r * 0.03, 0)))
    else:
        bot = bm.verts.new(M @ Vector((0, 0, -0.01)))
    for i in range(sides):
        bm.faces.new((rings[0][(i + 1) % sides], rings[0][i], bot))


def slab_bm(bm, w, h, t, M):
    """a thin fracture slab (a box, so it shows from both sides in Roblox)"""
    vs = [bm.verts.new(M @ Vector((x * w / 2, y * t / 2, z * h / 2))) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    for f in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)):
        bm.faces.new([vs[i] for i in f])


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


def piece(key, sp, at):
    """shell + core + cracks for one spec piece; returns the 3 objects (shared frame), translated to `at`"""
    shell, core, crack = bmesh.new(), bmesh.new(), bmesh.new()
    tip, taper = sp["tip"], sp.get("taper", 1.0)
    cw, ch = sp["core"]
    if key == "HD_CLUSTER":
        Hmax = sp["H"]
        for j, (hf, off, lean, turn) in enumerate(sp["crystals"]):
            h = Hmax * hf * (0.95 if j else 1.0)
            r = (0.3 if j == 0 else 0.21) * (1 if j == 0 else 0.9 + 0.2 * hf)
            sides = sp["sides"] if j == 0 else sp["small_sides"]
            t = math.radians(turn)
            M = Matrix.Translation((math.cos(t) * off * sp["W"], math.sin(t) * off * sp["W"] * 0.38, 0)) @ \
                Matrix.Rotation(t, 4, "Z") @ Matrix.Rotation(math.radians(lean), 4, "Y") @ Matrix.Translation((0, 0, -0.05))
            crystal_bm(shell, h, r, sides, tip, taper, twist=j * 0.4, M=M)
            crystal_bm(core, h * ch, r * cw, sides, tip * 1.4, 1.0, twist=j * 0.4, M=M @ Matrix.Translation((0, 0, h * 0.12)))
            if j < 3:  # one crack in the 3 biggest
                slab_bm(crack, r * 0.7, h * 0.3, 0.008, M @ Matrix.Translation((0, 0, h * 0.45)) @ Matrix.Rotation(math.radians(70), 4, "X") @ Matrix.Rotation(j, 4, "Z"))
        bev = 0.15 * sp["bevel"] * 2.2
    else:
        double = sp.get("double", False)
        h = sp["H"] if not double else sp["W"] * 1.25
        r = (sp["W"] / 2) if not double else sp["D"] / 2
        crystal_bm(shell, h, r, sp["sides"], tip, taper, double=double)
        crystal_bm(core, h * ch, r * cw, sp["sides"], tip * 1.3, 1.0, double=True, M=Matrix.Translation((0, 0, h * (1 - ch) / 2)))
        for j in range(sp["cracks"]):
            slab_bm(crack, r * 0.85, h * 0.28, 0.01, Matrix.Translation((0, 0, h * (0.36 + 0.24 * j))) @ Matrix.Rotation(math.radians(64 + 22 * j), 4, "X") @ Matrix.Rotation(math.radians(25 - 50 * j), 4, "Y"))
        bev = r * sp["bevel"] * 1.8
    pre = {"HD_SHARD": "HDS", "HD_TWIN": "HDT", "HD_CLUSTER": "HDC"}[key]
    out = [obj(pre + "_Shell", shell, bevel=bev), obj(pre + "_Core", core, bevel=bev * 0.5), obj(pre + "_Crack", crack, smooth=False)]
    if key == "HD_TWIN":  # the twin lies along its long axis on the sheet: build upright, turn it to horizontal X
        for o in out: o.data.transform(Matrix.Rotation(math.radians(90), 4, "Y"))
    for o in out: o.location = at
    return out


MAT = {}
def mat(name, col, emit=0.0, alpha=1.0, trans=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    c = tuple(int(col[i:i + 2], 16) / 255 for i in (1, 3, 5))
    c = tuple(x ** 2.2 for x in c) + (1,)
    b.inputs["Base Color"].default_value = c; b.inputs["Roughness"].default_value = 0.06
    if emit: b.inputs["Emission"].default_value = c; b.inputs["Emission Strength"].default_value = emit
    if trans: b.inputs["Transmission"].default_value = trans; b.inputs["IOR"].default_value = 1.31
    if alpha < 1: b.inputs["Alpha"].default_value = alpha; m.blend_method = "BLEND"; m.use_screen_refraction = True
    return m

C = SP["colours"]
MS, MC, MK = mat("Shell", C["ice"], alpha=0.55, trans=0.85), mat("Core", C["glow"], emit=1.2), mat("Crack", C["edge"], emit=0.4)
built, report = {}, {}
for i, key in enumerate(("HD_SHARD", "HD_TWIN", "HD_CLUSTER")):
    objs = piece(key, SP[key], (i * 3.0, 0, 0))
    for o, m in zip(objs, (MS, MC, MK)): o.data.materials.append(m)
    built[key] = objs
    tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs)
    report[key] = {"tris": tris, "budget": SP[key]["tris"], "shell_dims": [round(v, 3) for v in objs[0].dimensions]}

# gate: side + top silhouettes of each shell (white on black) to compare with the sheet crops
scn.render.engine = "BLENDER_WORKBENCH"; scn.display.shading.light = "FLAT"; scn.display.shading.color_type = "SINGLE"
scn.display.shading.single_color = (1, 1, 1); scn.world = bpy.data.worlds.new("w"); scn.world.color = (0, 0, 0)
scn.render.resolution_x = scn.render.resolution_y = 512
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
cam.data.type = "ORTHO"
for key, objs in built.items():
    for o in scn.objects:
        if o.type == "MESH": o.hide_render = o is not objs[0]
    sh = objs[0]
    bb = [sh.matrix_world @ Vector(c) for c in sh.bound_box]
    ctr = sum(bb, Vector()) / 8; ext = max((max(v[k] for v in bb) - min(v[k] for v in bb)) for k in range(3))
    cam.data.ortho_scale = ext * 1.1
    for view, loc, rot in (("side", ctr + Vector((0, -10, 0)), (math.pi / 2, 0, 0)), ("top", ctr + Vector((0, 0, 10)), (0, 0, 0))):
        cam.location = loc; cam.rotation_euler = rot
        scn.render.filepath = os.path.join(HERE, "gate", "hd_%s_%s.png" % (key, view)); bpy.ops.render.render(write_still=True)

# look render (EEVEE, the test_hd_ice lighting)
for o in scn.objects:
    if o.type == "MESH": o.hide_render = False
w = scn.world; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.25, 0.35, 0.5, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.8
bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, -0.02)); fl = bpy.context.active_object
fm = bpy.data.materials.new("fl"); fm.use_nodes = True
next(n for n in fm.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0.06, 0.08, 0.11, 1); fl.data.materials.append(fm)
for loc, e, col in (((6, -6, 6), 900, (1, 0.97, 0.92)), ((-3, 5, 3), 500, (0.5, 0.8, 1)), ((3, 6, 1.5), 300, (0.6, 0.9, 1))):
    L = bpy.data.objects.new("L", bpy.data.lights.new("L", "AREA")); scn.collection.objects.link(L)
    L.location = loc; L.data.energy = e; L.data.color = col; L.data.size = 3
    L.rotation_euler = (Vector((3, 0, 0.6)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
cam.data.type = "PERSP"; cam.data.lens = 35; cam.location = (3, -9.5, 2.6)
cam.rotation_euler = (Vector((3, 0, 0.7)) - cam.location).to_track_quat("-Z", "Y").to_euler()
scn.render.engine = "BLENDER_EEVEE"; e = scn.eevee; e.use_ssr = e.use_ssr_refraction = e.use_bloom = True; e.bloom_intensity = 0.05
scn.render.resolution_x, scn.render.resolution_y = 1600, 800; scn.view_settings.view_transform = "Filmic"
scn.render.filepath = os.path.join(HERE, "gate", "hd_look.png"); bpy.ops.render.render(write_still=True)
fl.select_set(False); bpy.data.objects.remove(fl)

# export: the 9 meshes, each piece group in its own shared frame at x = 0 / 3 / 6
for o in scn.objects: o.select_set(o.type == "MESH")
os.makedirs(os.path.join(HERE, "..", "mesh"), exist_ok=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "..", "mesh", "FrostTitanHD.glb"), use_selection=True, export_apply=True, export_yup=True)
json.dump(report, open(os.path.join(HERE, "gate", "hd_report.json"), "w"), indent=1)
print("HDREPORT", json.dumps(report))

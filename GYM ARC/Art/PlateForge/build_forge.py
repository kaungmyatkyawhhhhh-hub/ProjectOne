# Plate forge moment meshes (8 Dec 2026, worker lift-fx), roblox-3d-model-from-sheet: Gemini sheet (sheet/sheet_gemini.jpg)
# + Gemini build spec (sheet/build_spec.json) + traced outlines (sheet/trace.json).
#   PF_Anvil   visual hull of the side / top / front outlines (extruded, intersected), spec size 8 x 4.4 x 3.4,
#              faceted: worn light face #5A606B on top, dark steel #2E3138 / #434852 facets
#   PF_Hammer  octagonal chamfered steel head (spec 1.6 x 2.6 x 1.5) + 8-sided tapered wooden handle (4.8, d 0.65)
#              with a dark grip wrap (1.7) and a ferrule; pivot = the handle's end (it swings from the grip)
#   PF_Spark   4-sided spark streak 5.5 x 0.7, widest 18% from the tip (white-hot tip -> orange tail by vertex colour)
#   PF_Chip1-3 angular ember chips (spec sizes)
# Blender: Z up; export Y up (glb). Run: blender -b --factory-startup --python build_forge.py
import bpy, bmesh, json, os, math, random
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__))
spec = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))
tr = json.load(open(os.path.join(HERE, "sheet", "trace.json")))
random.seed(5)
bpy.ops.wm.read_factory_settings(use_empty=True)
C = lambda h: tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)) + (1,)

def prism(poly, W, H, sx, sy, depth, axis):
    """extrude a traced outline (pixels, y down) to a prism. axis: 'side' = X/Z plane extruded on Y,
    'top' = X/Y plane extruded on Z, 'front' = Y/Z plane extruded on X"""
    bm = bmesh.new()
    pts = [((x / W - 0.5) * sx, (1 - y / H) * sy) for x, y in poly]
    if axis == "top": pts = [((x / W - 0.5) * sx, ((y / H) - 0.5) * sy) for x, y in poly]
    if axis == "front": pts = [((x / W - 0.5) * sx, (1 - y / H) * sy) for x, y in poly]
    vs = []
    for a, b in pts:
        if axis == "side": vs.append(bm.verts.new((a, -depth / 2, b)))
        elif axis == "top": vs.append(bm.verts.new((a, -b, -1)))
        else: vs.append(bm.verts.new((-depth / 2, a, b)))
    f = bm.faces.new(vs)
    vec = {"side": (0, depth, 0), "top": (0, 0, depth), "front": (depth, 0, 0)}[axis]
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    bmesh.ops.translate(bm, verts=[v for v in r["geom"] if isinstance(v, bmesh.types.BMVert)], vec=vec)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("p"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("p_" + axis, me); bpy.context.collection.objects.link(o)
    return o

def boolean(a, b):
    m = a.modifiers.new("b", "BOOLEAN"); m.operation = "INTERSECT"; m.object = b; m.solver = "EXACT"
    bpy.context.view_layer.objects.active = a; bpy.ops.object.modifier_apply(modifier="b")
    bpy.data.objects.remove(b)

def mat(name, col, emit=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = col; bsdf.inputs["Roughness"].default_value = 0.6
    if emit:
        bsdf.inputs["Emission"].default_value = col; bsdf.inputs["Emission Strength"].default_value = emit
    return m

def vcolor(o, fn):
    me = o.data
    if not me.color_attributes: me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    ca = me.color_attributes[0]
    for poly in me.polygons:
        c = fn(poly)
        for li in poly.loop_indices: ca.data[li].color = c
    # a vertex-colour material (glb exports COLOR_0; Roblox shows it on MeshParts with no texture)
    m = bpy.data.materials.new(o.name + "_vc"); m.use_nodes = True
    nt = m.node_tree; bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    a = nt.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Col"; nt.links.new(a.outputs["Color"], bsdf.inputs["Base Color"])
    o.data.materials.clear(); o.data.materials.append(m)

REGIONS = {}  # object name -> hex colour (for the game)
def split(o, fn, names):
    """split o into one object per region: fn(poly) -> region key; names[key] = (object name, hex). The parts share
    one frame (every piece's origin = the group origin), faces are only divided, never duplicated (no z-fight)."""
    o.name = "_split_tmp"; o.data.name = "_split_tmp"
    keys = {}
    for p in o.data.polygons: keys.setdefault(fn(p), []).append(p.index)
    made = []
    for key, idx in keys.items():
        nm, hx = names[key]
        bm = bmesh.new(); bm.from_mesh(o.data)
        bm.faces.ensure_lookup_table()
        keep = set(idx)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.index not in keep], context="FACES")
        me = bpy.data.meshes.new(nm); bm.to_mesh(me); bm.free()
        n = bpy.data.objects.new(nm, me); bpy.context.collection.objects.link(n); flat(n)
        n.data.materials.append(mat(nm + "_m", C(hx)))
        REGIONS[nm] = hx; made.append(n)
    bpy.data.objects.remove(o)
    return made

def flat(o):
    for p in o.data.polygons: p.use_smooth = False

# ------------------------------------------------------------------ ANVIL (visual hull)
A = spec["anvil"]["overall"]; L, Hh, Wd = A["length_studs"], A["height_studs"], A["width_studs"]
s = tr["ANVIL_side"]; t = tr["ANVIL_top"]; f = tr["ANVIL_front"]
anvil = prism(s["polys"][0], s["w"], s["h"], L, Hh, Wd * 1.6, "side")
top = prism(t["polys"][0], t["w"], t["h"], L, Wd, Hh * 3, "top")
front = prism(f["polys"][0], f["w"], f["h"], Wd, Hh, L * 1.6, "front")
boolean(anvil, top); boolean(anvil, front)
anvil.name = "PF_Anvil"
bpy.context.view_layer.objects.active = anvil
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=0.02); bpy.ops.mesh.dissolve_limited(angle_limit=math.radians(3))
bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
# small seeded jitter so the facets catch the light differently (low-poly rule, ~2% of the width)
for v in anvil.data.vertices: v.co += Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-1, 1))) * 0.035
flat(anvil)
LIGHT, DARK, MID = C("#5A606B"), C("#2E3138"), C("#434852")
def anvil_col(p):
    if p.normal.z > 0.75 and p.center.z > Hh * 0.62: return LIGHT  # the worn working face (horn + face + heel tops)
    if p.normal.z > 0.4: return MID
    return DARK if (p.index * 7) % 5 else MID
def anvil_reg(p):
    if p.normal.z > 0.75 and p.center.z > Hh * 0.62: return "face"
    return "body"
anvils = split(anvil, anvil_reg, {"face": ("PF_AnvilFace", "#5A606B"), "body": ("PF_Anvil", "#2E3138")})
anvil = next(o for o in anvils if o.name == "PF_Anvil")

# ------------------------------------------------------------------ HAMMER
Hm = spec["hammer"]; hl, hh, hw = Hm["head"]["length_studs"], Hm["head"]["height_studs"], Hm["head"]["width_studs"]
HL, HD, WR = Hm["handle"]["length_studs"], Hm["handle"]["diameter_studs"], Hm["grip_wrap_length_studs"]
bm = bmesh.new()
# head: an octagonal (chamfered) prism along Z (its height), striking faces on +/- Z, slightly domed; handle along +X
def oct_ring(z, rx, ry, k=0.3):
    pts = []
    for i in range(8):
        a = math.pi / 8 + i * math.pi / 4
        pts.append(bm.verts.new((math.copysign(rx, math.cos(a)) * (1 - k * (abs(math.sin(a)) > 0.7)) if abs(math.cos(a)) > 0.5 else math.cos(a) * rx * 1.25,
                                 math.copysign(ry, math.sin(a)) * (1 - k * (abs(math.cos(a)) > 0.7)) if abs(math.sin(a)) > 0.5 else math.sin(a) * ry * 1.25, z)))
    return pts
rings = [oct_ring(z, hl / 2 * sc, hw / 2 * sc) for z, sc in [(-hh / 2, 0.82), (-hh / 2 + 0.18, 1.0), (hh / 2 - 0.18, 1.0), (hh / 2, 0.82)]]
for a, b in zip(rings, rings[1:]):
    for i in range(8): bm.faces.new((a[i], a[(i + 1) % 8], b[(i + 1) % 8], b[i]))
for ring, dz in ((rings[0], -0.12), (rings[-1], 0.12)):  # domed striking faces
    c = bm.verts.new((0, 0, ring[0].co.z + dz))
    for i in range(8): bm.faces.new((ring[i], ring[(i + 1) % 8], c) if dz > 0 else (ring[(i + 1) % 8], ring[i], c))
head_faces = list(bm.faces)
# handle: 8 sides along +X from the head centre, tapering, wrap + ferrule rings
def hring(x, r):
    return [bm.verts.new((x, math.cos(i * math.pi / 4) * r, math.sin(i * math.pi / 4) * r)) for i in range(8)]
E = HL + hl / 2 - 0.2  # handle end (overall length = spec 6.2)
xs = [(hl / 2 - 0.2, HD / 2 * 1.15), (hl / 2 + 0.25, HD / 2 * 1.15), (hl / 2 + 0.3, HD / 2 * 0.92), (E - WR, HD / 2 * 0.95),
      (E - WR + 0.05, HD / 2 * 1.1), (E - 0.15, HD / 2 * 1.12), (E, HD / 2 * 1.0)]
hr = [hring(x, r) for x, r in xs]
for a, b in zip(hr, hr[1:]):
    for i in range(8): bm.faces.new((a[i], b[i], b[(i + 1) % 8], a[(i + 1) % 8]))
for ring, x in ((hr[0], -1), (hr[-1], 1)):
    bm.faces.new(ring if x > 0 else list(reversed(ring)))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("PF_Hammer"); bm.to_mesh(me); bm.free()
hammer = bpy.data.objects.new("PF_Hammer", me); bpy.context.collection.objects.link(hammer)
bmesh.ops.triangulate
flat(hammer)
STEEL, STEEL_L, WOOD, WRAP = C("#4A4F5A"), C("#6B717C"), C("#8A5A32"), C("#3B2A20")
def ham_col(p):
    c = p.center
    if abs(c.x) < hl / 2 + 0.05 and abs(c.z) > 0.1: return STEEL_L if p.normal.z * c.z > 0.5 or (p.index % 3 == 0) else STEEL
    if c.x < hl / 2 + 0.28: return STEEL
    if c.x > E - WR: return WRAP
    return WOOD
# pivot at the grip end (it swings from the hand)
hammer.data.transform(Matrix.Translation((-E, 0, 0))); hammer.location = (0, 0, 0)
def ham_reg(p):
    c = p.center + Vector((E, 0, 0))
    if abs(c.x) < hl / 2 + 0.05 and abs(c.z) > 0.1: return "head"
    if c.x < hl / 2 + 0.28: return "head"
    if c.x > E - WR: return "wrap"
    return "wood"
hams = split(hammer, ham_reg, {"head": ("PF_HammerHead", "#5B616C"), "wood": ("PF_HammerHandle", "#8A5A32"), "wrap": ("PF_HammerWrap", "#3B2A20")})
hammer = hams[0]

# ------------------------------------------------------------------ SPARK STREAK (the sheet's flame outline, as a cross)
# two thin prisms of the traced outline (one upright, one turned 90 deg about the length) joined: the jagged flame reads
# from every angle while it flies; widest near the tip like the sheet (spec 18%)
S = spec["spark_streak"]; SL, SW = S["length_studs"], S["max_width_studs"]
sp = tr["SPARK_side"]
cross = []
for k in range(2):
    o = prism(sp["polys"][0], sp["w"], sp["h"], SL, SW, 0.12, "side")
    o.data.transform(Matrix.Translation((0, 0, -SW / 2)))
    if k: o.data.transform(Matrix.Rotation(math.pi / 2, 4, "X"))
    cross.append(o)
bpy.ops.object.select_all(action="DESELECT")
for o in cross: o.select_set(True)
bpy.context.view_layer.objects.active = cross[0]; bpy.ops.object.join()
spark = cross[0]; spark.name = "PF_Spark"; spark.data.name = "PF_Spark"
# the sheet's tip points LEFT (-X): keep it (the game flies it tip first along -X)
flat(spark)
spark.data.materials.append(mat("spark_m", C("#FFB347"), 3)); REGIONS["PF_Spark"] = "#FFB347"

# ------------------------------------------------------------------ CHIPS (angular convex hulls)
chips = []
for ch in spec["spark_chip"]["chips"]:
    bm = bmesh.new()
    for _ in range(9):
        bm.verts.new((random.uniform(-0.5, 0.5) * ch["length_studs"], random.uniform(-0.5, 0.5) * ch["width_studs"], random.uniform(-0.5, 0.5) * ch["height_studs"]))
    bmesh.ops.convex_hull(bm, input=bm.verts)
    lo = Vector([min(v.co[i] for v in bm.verts) for i in range(3)]); hi = Vector([max(v.co[i] for v in bm.verts) for i in range(3)])
    want = (ch["length_studs"], ch["width_studs"], ch["height_studs"])
    for v in bm.verts: v.co = Vector([(v.co[i] - (lo[i] + hi[i]) / 2) / (hi[i] - lo[i]) * want[i] for i in range(3)])
    me = bpy.data.meshes.new("PF_Chip%d" % ch["id"]); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("PF_Chip%d" % ch["id"], me); bpy.context.collection.objects.link(o); flat(o)
    o.data.materials.append(mat("chip_m", C("#FF9A2E"), 2)); REGIONS[o.name] = "#FF9A2E"
    chips.append(o)

# ------------------------------------------------------------------ report + gate renders + export
for o in bpy.data.objects:
    o.data.calc_loop_triangles()
rep = {"colors": REGIONS}
rep.update({o.name: {"tris": len(o.data.loop_triangles), "dims": [round(d, 3) for d in o.dimensions]} for o in bpy.data.objects})
json.dump(rep, open(os.path.join(HERE, "gate", "report.json"), "w"), indent=1)
print(rep)

scn = bpy.context.scene
scn.render.engine = "BLENDER_EEVEE"; scn.render.film_transparent = True
scn.render.resolution_x = scn.render.resolution_y = 600
world = bpy.data.worlds.new("w"); scn.world = world; world.use_nodes = True
world.node_tree.nodes["Background"].inputs[1].default_value = 0.35
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
cam.data.type = "ORTHO"
def shoot(objs, view, name):
    for o in bpy.data.objects:
        if o.type == "MESH": o.hide_render = o not in objs
    lo = Vector((min(min((o.matrix_world @ Vector(c))[i] for c in o.bound_box) for o in objs) for i in range(3)))
    hi = Vector((max(max((o.matrix_world @ Vector(c))[i] for c in o.bound_box) for o in objs) for i in range(3)))
    ctr = (lo + hi) / 2; size = hi - lo
    d = {"side": Vector((0, -1, 0)), "top": Vector((0, 0, 1)), "front": Vector((-1, 0, 0))}[view]
    cam.location = ctr - d * -20 if view == "top" else ctr + d * 20
    cam.location = ctr + (Vector((0, -20, 0)) if view == "side" else Vector((0, 0, 20)) if view == "top" else Vector((-20, 0, 0)))
    cam.rotation_euler = {"side": (math.pi / 2, 0, 0), "top": (0, 0, 0), "front": (math.pi / 2, 0, -math.pi / 2)}[view]
    cam.data.ortho_scale = max(size) * 1.1
    scn.render.filepath = os.path.join(HERE, "gate", name + ".png"); bpy.ops.render.render(write_still=True)
shoot(anvils, "side", "ANVIL_side"); shoot(anvils, "top", "ANVIL_top"); shoot(anvils, "front", "ANVIL_front")
shoot(hams, "side", "HAMMER_side"); shoot([spark], "side", "SPARK_side")
# a look render: three-quarter
for o in bpy.data.objects:
    if o.type == "MESH": o.hide_render = o not in anvils + hams
for h in hams: h.location = (5.2, -0.4, 6.4); h.rotation_euler = (0, math.radians(-25), 0)
cam.data.type = "PERSP"; cam.location = (-6, -12, 7); cam.rotation_euler = (math.radians(65), 0, math.radians(-27))
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); scn.collection.objects.link(sun); sun.rotation_euler = (0.7, 0.3, 0.4); sun.data.energy = 3
scn.render.filepath = os.path.join(HERE, "gate", "look.png"); bpy.ops.render.render(write_still=True)
for h in hams: h.location = (0, 0, 0); h.rotation_euler = (0, 0, 0)
# export: Y up glb, every piece at the origin
bpy.ops.object.select_all(action="DESELECT")
for o in anvils + hams + [spark] + chips: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "mesh", "PlateForge.glb"), use_selection=True, export_apply=True, export_yup=True)
print("done")

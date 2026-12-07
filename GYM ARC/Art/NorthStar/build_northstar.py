# GYM ARC NORTH STAR aura (7 Dec 2026, worker north-star). Skill: roblox-3d-model-from-sheet (owner rule: every Blender
# build, VFX included). Contract:
#   sheet       sheet/northstar_vfx_sheet_gemini.jpg (Gemini, exploded VFX sheet + 4-frame starburst strip)
#   build spec  sheet/build_spec.json (Gemini's numbers) + sheet/landmarks.json (measured from the sheet: the sheet wins)
# Builds (1 unit = 1 stud, Blender X right, Z up, -Y = the front):
#   Crown_IceL/M/D   the 8-point icy star (4 long points r 0.84, 4 short r 0.71 = 0.85 x long, measured), ridged facets
#   Crown_GoldL/M/D  the faceted gold 4-point core gem (tips 0.42 = 0.5 x long), proud of the ice everywhere (BVH gate)
#   Halo_Ring        thin ring r 1.05, tube 0.03, 6-sided x 40
#   Halo_Stars       8 small 4-point stars (0.22 wide) on the ring, every 45 deg
# Faces go into a light / mid / dark tone object by their normal (the Gem Mine kit method): flat colours, no texture.
# Headless: "C:\Program Files\Blender Foundation\Blender 3.6\blender.exe" -b --factory-startup --python build_northstar.py
#   -> gate renders (gate/*.png), NorthStarVFX.glb, open-edge + tri counts + proud-core check printed.
import bpy, bmesh, math, json, os, sys
from mathutils import Vector
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))
LM = json.load(open(os.path.join(HERE, "sheet", "landmarks.json")))["star_crown_front"]
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)

sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)

CROWN = SPEC["parts"]["STAR_CROWN"]
R_LONG = CROWN["dimensions_studs"]["height"] / 2               # 0.84
R_SHORT = R_LONG * LM["short_over_long"]                       # 0.71 (sheet; the spec's 0.56 disagrees with its own sheet)
R_VALLEY = float(os.environ.get("NS_VALLEY", "0.42"))  # (gate sweep vs the sheet, see gate_iou.py)
DEPTH = CROWN["dimensions_studs"]["depth"] / 2                 # 0.22 front / back apex
CORE_TIP = R_LONG * 0.55   # (sheet: the gold 4-point gem reaches ~0.55 of the long point)
CORE_VALLEY = 0.24  # (sheet: a fat gem body, not a thin cross)

LIGHT = Vector((-0.45, -0.75, 0.5)).normalized()               # key light from front-left-top (the sheet's highlights)

def tone(n):
    d = n.dot(LIGHT)
    return "L" if d > 0.45 else ("M" if d > -0.05 else "D")

parts = {}  # name -> list of triangles (3 Vectors)
def add_tri(prefix, a, b, c):
    n = (b - a).cross(c - a)
    if n.length < 1e-9:
        return
    parts.setdefault(prefix + tone(n.normalized()), []).append((a, b, c))

def star_outline(n_points, radii, valley, start=90.0, ys=None):
    pts = []
    for i in range(n_points * 2):
        ang = math.radians(start + i * 180.0 / n_points)
        r = radii[(i // 2) % len(radii)] if i % 2 == 0 else valley
        y = 0.0 if ys is None else ys[i % 2]
        pts.append(Vector((math.cos(ang) * r, y, math.sin(ang) * r)))
    return pts

# ---------- the icy 8-point star: tips on the y = 0 plane, ridges to the front / back apex ----------
ice = star_outline(8, [R_LONG, R_SHORT], R_VALLEY)
front, back = Vector((0, -DEPTH, 0)), Vector((0, DEPTH, 0))
for i in range(len(ice)):
    a, b = ice[i], ice[(i + 1) % len(ice)]
    add_tri("Crown_Ice", front, b, a)   # facing -Y (front)
    add_tri("Crown_Ice", back, a, b)

# ---------- the gold core: a 4-point gem proud of the ice: tips at y -0.14 (ice ridge there -0.11), valleys at -0.20 ----------
def core_side(sign):
    out = []
    for i in range(8):
        ang = math.radians(90 + i * 45)
        tip = i % 2 == 0
        r = CORE_TIP if tip else CORE_VALLEY
        out.append(Vector((math.cos(ang) * r, sign * (0.14 if tip else 0.20), math.sin(ang) * r)))
    return out
cf, cb = core_side(-1), core_side(1)
apf, apb = Vector((0, -0.36, 0)), Vector((0, 0.36, 0))
for i in range(8):
    j = (i + 1) % 8
    add_tri("Crown_Gold", apf, cf[j], cf[i])
    add_tri("Crown_Gold", apb, cb[i], cb[j])
    # side band joining front and back outlines (hidden inside the ice, closes the gem)
    add_tri("Crown_Gold", cf[i], cf[j], cb[j])
    add_tri("Crown_Gold", cf[i], cb[j], cb[i])

# ---------- halo ring + 8 stars ----------
HALO = SPEC["parts"]["HALO_RING"]["proportions"]
RR, TR, SEG, SIDES = HALO["ring_major_radius_studs"], 0.04, 40, 6  # (tube 0.04: the sheet ring reads a bit thicker than the spec)
ring = []
for s in range(SEG):
    a = 2 * math.pi * s / SEG
    c = Vector((math.cos(a) * RR, math.sin(a) * RR, 0))
    radial = Vector((math.cos(a), math.sin(a), 0))
    ring.append([c + radial * math.cos(2 * math.pi * k / SIDES) * TR + Vector((0, 0, math.sin(2 * math.pi * k / SIDES) * TR)) for k in range(SIDES)])
for s in range(SEG):
    A, B = ring[s], ring[(s + 1) % SEG]
    for k in range(SIDES):
        k2 = (k + 1) % SIDES
        parts.setdefault("Halo_Ring", []).extend([(A[k], B[k], B[k2]), (A[k], B[k2], A[k2])])
# (sheet: stars ~0.13 of the ring diameter = 0.30 wide; the spec says 0.22)
SW, ST = 0.30 / 2, SPEC["parts"]["HALO_RING"]["dimensions_studs"]["star_ornament_thickness"] / 2
for s in range(HALO["orbiting_star_count"]):
    a = 2 * math.pi * s / HALO["orbiting_star_count"]
    centre = Vector((math.cos(a) * RR, math.sin(a) * RR, 0))
    out_dir = Vector((math.cos(a), math.sin(a), 0))       # the star faces outward from the ring
    side = Vector((-math.sin(a), math.cos(a), 0))
    up = Vector((0, 0, 1))
    pts = []
    for i in range(8):
        ang = math.radians(90 + i * 45)
        r = SW if i % 2 == 0 else SW * 0.32
        pts.append(centre + side * math.cos(ang) * r + up * math.sin(ang) * r)
    fa, ba = centre + out_dir * ST, centre - out_dir * ST
    for i in range(8):
        j = (i + 1) % 8
        parts.setdefault("Halo_Stars", []).extend([(fa, pts[i], pts[j]), (ba, pts[j], pts[i])])

# ---------- build objects (welded, triangles only) ----------
objs = {}
for name, tris in sorted(parts.items()):
    bm = bmesh.new()
    vmap = {}
    def v(p):
        key = (round(p.x, 5), round(p.y, 5), round(p.z, 5))
        if key not in vmap:
            vmap[key] = bm.verts.new(p)
        return vmap[key]
    for a, b, c in tris:
        try:
            bm.faces.new((v(a), v(b), v(c)))
        except ValueError:
            pass
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me)
    sc.collection.objects.link(ob)
    objs[name] = ob

# halo lives 0.40 under the crown centre (spec: crown +0.95, halo +0.55 over the head top)
for n in ("Halo_Ring", "Halo_Stars"):
    objs[n].location.z = -0.40

COL = {"Crown_IceL": "#F2FBFF", "Crown_IceM": "#BFE6F7", "Crown_IceD": "#7CB8E0",
       "Crown_GoldL": "#FFF3A8", "Crown_GoldM": "#FFCC33", "Crown_GoldD": "#D98A14",
       "Halo_Ring": "#FFF1C2", "Halo_Stars": "#FFD86B"}
def hexrgb(h): return tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))
for name, ob in objs.items():
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    r, g, b = hexrgb(COL.get(name, "#FFFFFF"))
    lin = [c ** 2.2 for c in (r, g, b)]
    bsdf.inputs["Base Color"].default_value = (*lin, 1)
    for key in ("Emission Color", "Emission"):
        if key in bsdf.inputs:
            bsdf.inputs[key].default_value = (*lin, 1)
    if "Emission Strength" in bsdf.inputs:
        bsdf.inputs["Emission Strength"].default_value = 1.0
    ob.data.materials.append(m)

# ---------- gates: open edges, triangles, core proud of the ice ----------
report = {}
for name, ob in objs.items():
    bm = bmesh.new(); bm.from_mesh(ob.data)
    report[name] = {"tris": len(bm.faces), "open_edges": sum(1 for e in bm.edges if not e.is_manifold)}
    bm.free()
ice_bm = bmesh.new()
for n in ("Crown_IceL", "Crown_IceM", "Crown_IceD"):
    ice_bm.from_mesh(objs[n].data)
gold_bm = bmesh.new()
for n in ("Crown_GoldL", "Crown_GoldM", "Crown_GoldD"):
    gold_bm.from_mesh(objs[n].data)
ice_t, gold_t = BVHTree.FromBMesh(ice_bm), BVHTree.FromBMesh(gold_bm)
behind = 0; samples = 0
for ix in range(-40, 41):
    for iz in range(-40, 41):
        p = Vector((ix / 40 * CORE_TIP, -2, iz / 40 * CORE_TIP))
        hg = gold_t.ray_cast(p, Vector((0, 1, 0)))
        if hg[0] is None: continue
        hi = ice_t.ray_cast(p, Vector((0, 1, 0)))
        samples += 1
        if hi[0] is not None and hi[0].y < hg[0].y - 1e-4: behind += 1
report["core_proud_check"] = {"samples": samples, "ice_in_front_of_gold": behind}
report["total_tris"] = sum(v["tris"] for k, v in report.items() if isinstance(v, dict) and "tris" in v)
print("NSREPORT", json.dumps(report))
json.dump(report, open(os.path.join(HERE, "gate", "mesh_report.json"), "w"), indent=1)

# ---------- gate renders on magenta, sheet framing (front + side of the crown, top + side of the halo) ----------
for eng in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
    try: sc.render.engine = eng; break
    except TypeError: pass
sc.render.resolution_x = sc.render.resolution_y = 600
sc.render.film_transparent = False
sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("Mag"); sc.world = w; w.use_nodes = True
bgn = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
bgn.inputs[0].default_value = (1.0, 0.0, 1.0, 1); bgn.inputs[1].default_value = 1.0
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); sc.collection.objects.link(sun)
sun.data.energy = 3.0
sun.rotation_euler = (-LIGHT).to_track_quat("-Z", "Y").to_euler()
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"
def shot(name, loc, target, scale, show):
    for n, ob in objs.items(): ob.hide_render = not any(n.startswith(s) for s in show)
    cam.location = Vector(loc); cam.data.ortho_scale = scale
    cam.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(HERE, "gate", name + ".png")
    bpy.ops.render.render(write_still=True)
shot("crown_front", (0, -6, 0), (0, 0, 0), 2.0, ["Crown"])
shot("crown_side", (6, 0, 0), (0, 0, 0), 2.0, ["Crown"])
shot("halo_side", (0, -6, -0.40), (0, 0, -0.40), 2.6, ["Halo"])
shot("halo_top", (0, -4.5, 2.2), (0, 0, -0.40), 2.6, ["Halo"])
shot("crown_halo_34", (3.5, -4.5, 1.6), (0, 0, -0.2), 2.8, ["Crown", "Halo"])
for ob in objs.values(): ob.hide_render = False

# ---------- export: one glb, one mesh per object, Y-up for Roblox ----------
for o in sc.objects: o.select_set(o.name in objs)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "NorthStarVFX.glb"), use_selection=True, export_format="GLB",
                          export_yup=True, export_apply=True)
print("NSGLB", os.path.getsize(os.path.join(HERE, "NorthStarVFX.glb")))

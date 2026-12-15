# GYM ARC cable tower frame (15 Dec 2026, ChatGPT map review: the "cable machine close-up 4.3" looked like a black cupboard).
# Sheet: sheet_gemini.png (Gemini exploded view). The machine's moving and scripted parts stay Roblox Parts (StackBlock1-12,
# TopPlate, Bar, Cable, HandleCable, rope handle, SelectorRod, GuideRods, invisible TowerPost/"Post" raycast parts). This mesh
# replaces only the static frame, fitted to those positions.
# Frame: Blender X = machine local x, Blender Y = machine local z - 2.8 (tower centre), Blender Z = machine local y (up).
# The user stands at machine local -z, so the FRONT is Blender -Y. Materials -> one MeshPart each in Roblox:
#   Frame (graphite powder coat), Steel (satin), Rubber, Hole (black), Perf (perforated shroud), Brass (logo plate).
import bpy, bmesh, math, os, json
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene
PAL = {"Frame": "#25292E", "Steel": "#9DA3AA", "Rubber": "#1D2023", "Hole": "#0B0C0E", "Perf": "#30343A", "Brass": "#C49A48", "Ref": "#FF0000"}
OBJS = {k: [] for k in PAL}

def box(mat, lo, hi, bevel=0.03, seg=2):
    lo, hi = Vector(lo), Vector(hi); c = (lo + hi) / 2; s = hi - lo
    bpy.ops.mesh.primitive_cube_add(size=1, location=c); ob = bpy.context.active_object; ob.scale = s
    bpy.ops.object.transform_apply(scale=True)
    if bevel > 0:
        m = ob.modifiers.new("b", "BEVEL"); m.width = min(bevel, min(s) * 0.45); m.segments = seg; m.limit_method = "ANGLE"
        bpy.ops.object.modifier_apply(modifier="b")
    OBJS[mat].append(ob); return ob

def cyl(mat, a, b, r, n=16, bevel=0.0):
    a, b = Vector(a), Vector(b); d = b - a
    bpy.ops.mesh.primitive_cylinder_add(vertices=n, radius=r, depth=d.length, location=(a + b) / 2)
    ob = bpy.context.active_object; ob.rotation_mode = "QUATERNION"; ob.rotation_quaternion = d.normalized().to_track_quat("Z", "Y")
    bpy.ops.object.transform_apply(rotation=True)
    if bevel > 0:
        m = ob.modifiers.new("b", "BEVEL"); m.width = bevel; m.segments = 2; m.limit_method = "ANGLE"; bpy.ops.object.modifier_apply(modifier="b")
    OBJS[mat].append(ob); return ob

def hexbolt(c, axis, r=0.045, h=0.035):
    c = Vector(c); ax = Vector(axis).normalized(); cyl("Steel", c, c + ax * h, r, 6)

def pulley(c, r=0.25, w=0.13, n=28):
    """grooved sheave, axis along X: lathe profile (radius, x)"""
    prof = [(0.05, -w / 2), (r, -w / 2), (r, -w / 2 + 0.025), (r * 0.72, 0), (r, w / 2 - 0.025), (r, w / 2), (0.05, w / 2)]
    bm = bmesh.new(); rings = []
    for (rr, x) in prof:
        rings.append([bm.verts.new((c[0] + x, c[1] + rr * math.cos(2 * math.pi * k / n), c[2] + rr * math.sin(2 * math.pi * k / n))) for k in range(n)])
    for i in range(len(rings) - 1):
        for k in range(n):
            bm.faces.new((rings[i][k], rings[i][(k + 1) % n], rings[i + 1][(k + 1) % n], rings[i + 1][k]))
    for ring, flip in ((rings[0], True), (rings[-1], False)):
        f = bm.faces.new(ring if not flip else list(reversed(ring)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("pulley"); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new("pulley", me); sc.collection.objects.link(ob)
    for p in me.polygons: p.use_smooth = True
    OBJS["Steel"].append(ob)
    cyl("Steel", (c[0] - w / 2 - 0.06, c[1], c[2]), (c[0] + w / 2 + 0.06, c[1], c[2]), 0.035, 8)   # axle

T = 0.34          # tube size
UX = 1.15         # upright centre x
TOP = 8.0         # crossmember underside
# uprights
for sx in (-1, 1):
    box("Frame", (sx * UX - T / 2, -T / 2, 0.28), (sx * UX + T / 2, T / 2, TOP))
    # adjustment holes on the front face
    for i in range(19):
        z = 1.6 + i * 0.3
        box("Hole", (sx * UX - 0.05, -T / 2 - 0.012, z - 0.075), (sx * UX + 0.05, -T / 2 + 0.004, z + 0.075), bevel=0)
# top crossmember + end caps + logo plate + bolts
box("Frame", (-UX - T / 2 - 0.02, -T / 2, TOP), (UX + T / 2 + 0.02, T / 2, TOP + T))
for sx in (-1, 1):
    box("Rubber", (sx * (UX + T / 2 + 0.02) - (0.03 if sx > 0 else 0), -T / 2 + 0.03, TOP + 0.03), (sx * (UX + T / 2 + 0.02) + (0.03 if sx < 0 else 0) + (0.0), T / 2 - 0.03, TOP + T - 0.03), bevel=0.012) if False else None
    for dz in (0.08, T - 0.08):
        hexbolt((sx * UX, -T / 2, TOP + dz), (0, -1, 0))
box("Brass", (-0.42, -T / 2 - 0.02, TOP + 0.09), (0.42, -T / 2 + 0.005, TOP + T - 0.09), bevel=0.012)
# gussets where uprights meet the crossmember
for sx in (-1, 1):
    for y in (-T / 2 + 0.01, T / 2 - 0.03):
        bm_pts = None
        box("Frame", (sx * UX - sx * 0.17 - (0.22 if sx > 0 else 0), y, TOP - 0.22), (sx * UX - sx * 0.17 + (0.22 if sx < 0 else 0), y + 0.02, TOP), bevel=0.005)
# base: two feet along Y with rubber caps and floor bolts, two cross tubes, stack bumper plate
for sx in (-1, 1):
    box("Frame", (sx * UX - T / 2, -1.45, 0.0), (sx * UX + T / 2, 1.45, 0.28))
    for sy in (-1, 1):
        box("Rubber", (sx * UX - T / 2 - 0.02, sy * 1.45 - (0.1 if sy > 0 else 0) - (0.0), 0.0), (sx * UX + T / 2 + 0.02, sy * 1.45 + (0.1 if sy < 0 else 0), 0.3), bevel=0.03)
        hexbolt((sx * UX, sy * 1.1, 0.28), (0, 0, 1))
        box("Steel", (sx * UX - 0.1, sy * 1.1 - 0.1, 0.0), (sx * UX + 0.1, sy * 1.1 + 0.1, 0.02), bevel=0.0)
box("Frame", (-UX, 0.55, 0.0), (UX, 0.55 + T, 0.26))
box("Frame", (-UX, -0.55 - T, 0.0), (UX, -0.55, 0.26))
box("Frame", (-0.85, -0.5, 0.2), (0.85, 0.5, 0.27), bevel=0.02)
for sx in (-0.55, 0.55):
    cyl("Rubber", (sx, 0, 0.27), (sx, 0, 0.36), 0.12, 16)
# guide rod mounts (top and bottom) - the rods themselves stay Roblox Parts at x +-0.55
for sx in (-0.55, 0.55):
    cyl("Steel", (sx, 0, TOP - 0.12), (sx, 0, TOP), 0.08, 12)
# perforated shroud: back panel + two side wings (front stays open, the stack shows)
box("Perf", (-0.86, 0.46, 0.36), (0.86, 0.5, 3.95), bevel=0.01)
for sx in (-1, 1):
    box("Perf", (sx * 0.86 - (0.04 if sx > 0 else 0), -0.12, 0.36), (sx * 0.86 + (0.04 if sx < 0 else 0), 0.5, 3.95), bevel=0.01)
    box("Frame", (sx * 0.86 - 0.05, -0.14, 3.95), (sx * 0.86 + 0.05, 0.52, 4.03), bevel=0.01)
# pulleys: top (over the stack) and front (handle side), each in a two-plate housing with bolts
for (py, pz) in ((-0.05, TOP + T + 0.24), (-0.72, TOP - 0.25)):
    pulley((0, py, pz))
    for sx in (-1, 1):
        box("Frame", (sx * 0.11 - 0.018, py - 0.3, pz - 0.3), (sx * 0.11 + 0.018, py + 0.3, pz + 0.3), bevel=0.012)
        hexbolt((sx * 0.13, py, pz), (sx, 0, 0), r=0.05, h=0.03)
box("Frame", (-0.15, -0.72 - 0.1, TOP - 0.02), (0.15, -0.17, TOP + 0.06), bevel=0.01)       # front pulley arm
box("Frame", (-0.15, -0.3, TOP + T), (0.15, 0.2, TOP + T + 0.06), bevel=0.01)              # top pulley saddle
# sliding carriage with pop-pin on the right upright (decor), at shoulder height
box("Frame", (UX - 0.26, -0.26, 4.6), (UX + 0.26, 0.26, 5.15), bevel=0.03)
cyl("Steel", (UX, -0.26, 4.88), (UX, -0.46, 4.88), 0.05, 12)
cyl("Rubber", (UX, -0.46, 4.88), (UX, -0.56, 4.88), 0.08, 16, bevel=0.02)

# markers for the kit conversion (same convention as Art/ArmRoom): KitRef at (0, -30, 0.15), KitRefX at (100, -30, 0.15)
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    o = box("Ref", (x - 0.15, -30.15, 0.0), (x + 0.15, -29.85, 0.3), bevel=0); o.name = nm

# join per material, materials, smooth by angle
mats = {}; tris = {}
for k, obs in OBJS.items():
    if not obs: continue
    if k == "Ref":
        for o in obs: o.data.materials.clear()
        continue
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.join(); ob = bpy.context.active_object
    ob.name = "CableTower_" + k; ob.data.name = ob.name
    bpy.ops.object.shade_auto_smooth(angle=math.radians(35)) if hasattr(bpy.ops.object, "shade_auto_smooth") else None
    m = bpy.data.materials.new("CT_" + k); m.use_nodes = True; h = PAL[k]
    rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); bsdf.inputs["Base Color"].default_value = rgba
    bsdf.inputs["Metallic"].default_value = 1.0 if k in ("Steel", "Brass") else 0.2
    bsdf.inputs["Roughness"].default_value = {"Steel": 0.35, "Brass": 0.4, "Frame": 0.55, "Rubber": 0.9, "Hole": 0.9, "Perf": 0.6}[k]
    m.diffuse_color = rgba; ob.data.materials.clear(); ob.data.materials.append(m)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
    tris[k] = len(ob.data.polygons)
print("tris", tris, "total", sum(tris.values()))
assert sum(tris.values()) < 12000
json.dump({"tris": tris, "palette": PAL, "frame": "X=x, Y=z-2.8, Z=y; front -Y"}, open(os.path.join(HERE, "CableTower.json"), "w"), indent=1)

# gate renders: front / side / 3-4 (Eevee-free: workbench studio, material colours)
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
for nm in ("KitRef", "KitRefX"): bpy.data.objects[nm].hide_render = True
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "MATERIAL"
sh.show_cavity = True; sh.cavity_type = "BOTH"; sh.background_type = "VIEWPORT"; sh.background_color = (1, 0, 1)
sc.render.film_transparent = False; sc.view_settings.view_transform = "Standard"
cam.data.type = "ORTHO"; sc.render.resolution_x = 560; sc.render.resolution_y = 760
c = Vector((0, 0, 4.4))
for nm, d in (("front", Vector((0, -1, 0))), ("side", Vector((1, 0, 0))), ("iso", Vector((0.75, -1, 0.45)).normalized())):
    cam.location = c + d * 40; cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler(); cam.data.ortho_scale = 9.6
    sc.render.filepath = os.path.join(HERE, "gate", f"ct_{nm}.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
for nm in ("KitRef", "KitRefX"): bpy.data.objects[nm].hide_render = False
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "CableTower.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "CableTower.glb")))

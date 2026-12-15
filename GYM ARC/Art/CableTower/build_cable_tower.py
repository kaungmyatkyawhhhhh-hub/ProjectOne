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
PAL = {"Frame": "#303236", "Steel": "#A8B0BA", "Rubber": "#141619", "Hole": "#0B0C0E", "Perf": "#30343A", "Brass": "#C49A48", "Housing": "#454B53", "Accent": "#D6AA42", "Label": "#C9CCD0", "Rail": "#777D83", "Ref": "#FF0000"}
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

T = 0.36          # tube width (x)
TD = 0.44         # tube depth (y)
UX = 1.15         # upright centre x
TOP = 8.0         # crossmember underside
TT = 0.40         # crossmember height (20% up)

def gusset(mat, x0, z0, dx, dz, y, th=0.025):
    """right-triangle plate in the XZ plane: corner (x0,z0), legs dx, dz"""
    pts = [Vector((x0, y, z0)), Vector((x0 + dx, y, z0)), Vector((x0, y, z0 + dz))]
    bm = bmesh.new(); vs = [bm.verts.new(p) for p in pts] + [bm.verts.new(p + Vector((0, th, 0))) for p in pts]
    bmesh.ops.convex_hull(bm, input=vs)
    me = bpy.data.meshes.new("g"); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new("g", me); sc.collection.objects.link(ob); OBJS[mat].append(ob)

# uprights (0.32 x 0.40), adjustment holes only on the +X adjustment upright, numbered tick plates beside them
for sx in (-1, 1):
    box("Frame", (sx * UX - T / 2, -TD / 2, 0.28), (sx * UX + T / 2, TD / 2, TOP), bevel=0.035)
box("Rail", (UX - 0.13, -TD / 2 - 0.02, 1.35), (UX + 0.13, -TD / 2 + 0.005, 7.4), bevel=0.012)
for i in range(19):
    z = 1.6 + i * 0.3
    box("Hole", (UX - 0.05, -TD / 2 - 0.03, z - 0.075), (UX + 0.05, -TD / 2 - 0.01, z + 0.075), bevel=0)
    if i % 2 == 0:
        box("Label", (UX + 0.075, -TD / 2 - 0.028, z - 0.025), (UX + 0.115, -TD / 2 - 0.015, z + 0.025), bevel=0)
# top crossmember, rubber end caps, logo plaque, bolts
box("Frame", (-UX - T / 2 - 0.02, -TD / 2, TOP), (UX + T / 2 + 0.02, TD / 2, TOP + TT), bevel=0.035)
for sx in (-1, 1):
    xe = sx * (UX + T / 2 + 0.02)
    box("Rubber", (min(xe, xe + sx * 0.05), -TD / 2 + 0.02, TOP + 0.02), (max(xe, xe + sx * 0.05), TD / 2 - 0.02, TOP + TT - 0.02), bevel=0.02)
    for dz in (0.09, TT - 0.09):
        hexbolt((sx * UX, -TD / 2, TOP + dz), (0, -1, 0))
box("Brass", (-0.42, -TD / 2 - 0.02, TOP + 0.1), (0.42, -TD / 2 + 0.005, TOP + TT - 0.1), bevel=0.012)
# triangular gussets: upright-to-crossmember (inner corners) and upright-to-foot (front and back), both faces
for sx in (-1, 1):
    for y in (-TD / 2 - 0.025, TD / 2):
        gusset("Frame", sx * (UX - T / 2), TOP, -sx * 0.4, -0.4, y)
for sx in (-1, 1):
    for sy in (-1, 1):
        for x in (sx * UX - T / 2 - 0.025, sx * UX + T / 2):
            gusset("Frame", 0, 0, 0, 0, 0) if False else None
        # foot gussets lie in the YZ plane
        y0 = sy * TD / 2
        pts = [Vector((0, y0, 0.28)), Vector((0, y0 + sy * 0.4, 0.28)), Vector((0, y0, 0.68))]
        for xo in (sx * UX - 0.02, sx * UX + 0.005):
            bm = bmesh.new(); vs = [bm.verts.new(p + Vector((xo, 0, 0))) for p in pts] + [bm.verts.new(p + Vector((xo + 0.015, 0, 0))) for p in pts]
            bmesh.ops.convex_hull(bm, input=vs); me = bpy.data.meshes.new("fg"); bm.to_mesh(me); bm.free()
            ob = bpy.data.objects.new("fg", me); sc.collection.objects.link(ob); OBJS["Frame"].append(ob)
# base: two feet along Y with rubber caps and floor bolts, two cross tubes, stack bumper plate with rubber bump stops
for sx in (-1, 1):
    box("Frame", (sx * UX - T / 2, -1.7, 0.0), (sx * UX + T / 2, 1.7, 0.28), bevel=0.035)
    for sy in (-1, 1):
        box("Rubber", (sx * UX - T / 2 - 0.02, min(sy * 1.7, sy * 1.78), 0.0), (sx * UX + T / 2 + 0.02, max(sy * 1.7, sy * 1.78), 0.3), bevel=0.03)
        box("Housing", (sx * UX - 0.15, sy * 1.35 - 0.175, 0.0), (sx * UX + 0.15, sy * 1.35 + 0.175, 0.06), bevel=0.015)
        hexbolt((sx * UX, sy * 1.35, 0.28), (0, 0, 1))
        for bx in (-0.1, 0.1):
            hexbolt((sx * UX + bx, sy * 1.35 + sy * 0.12, 0.06), (0, 0, 1), r=0.03, h=0.02)
box("Frame", (-UX, 0.55, 0.0), (UX, 0.55 + T, 0.26))
box("Frame", (-UX, -0.55 - T, 0.0), (UX, -0.55, 0.26))
box("Housing", (-0.85, -0.5, 0.2), (0.85, 0.5, 0.27), bevel=0.02)
for sx in (-0.55, 0.55):
    cyl("Rubber", (sx, 0, 0.27), (sx, 0, 0.38), 0.13, 16)
# guide rod mounts (top and bottom) - the rods themselves stay Roblox Parts at x +-0.55
for sx in (-0.55, 0.55):
    cyl("Steel", (sx, 0, TOP - 0.12), (sx, 0, TOP), 0.08, 12)
# perforated shroud: back panel + two side wings (front stays open, the stack shows), capped
SH = 6.2
box("Perf", (-0.86, 0.46, 0.36), (0.86, 0.5, SH), bevel=0.01)
for sx in (-1, 1):
    box("Perf", (min(sx * 0.86, sx * 0.9), -0.12, 0.36), (max(sx * 0.86, sx * 0.9), 0.5, SH), bevel=0.01)
    box("Housing", (min(sx * 0.86, sx * 0.8), -0.16, 0.36), (max(sx * 0.86, sx * 0.8), -0.12, SH), bevel=0.008)   # folded front lip
    box("Housing", (sx * 0.88 - 0.05, -0.16, SH), (sx * 0.88 + 0.05, 0.52, SH + 0.08), bevel=0.01)
# instruction placard on the -X wing (outer face) and a small amber warning sticker on the +X wing front edge
box("Label", (-0.92, -0.05, 1.6), (-0.905, 0.45, 2.45), bevel=0)
box("Hole", (-0.925, 0.0, 2.25), (-0.918, 0.4, 2.38), bevel=0)
box("Accent", (0.8, -0.175, 3.7), (0.86, -0.165, 3.82), bevel=0)
# upper pulley housing: compact enclosed box on top of the beam, pulley rim showing at the front/back slots
HW, HY0, HY1 = 0.30, -0.45, 0.40
cz0, cz1, ch = TOP + TT, TOP + TT + 0.5, 0.14
bm = bmesh.new()
vs = [bm.verts.new((x, y, z)) for x in (-HW, HW) for y in (HY0, HY1) for z in (cz0,)] + \
     [bm.verts.new((x, y, cz1 - ch)) for x in (-HW, HW) for y in (HY0, HY1)] + \
     [bm.verts.new((x, y, cz1)) for x in (-HW + ch, HW - ch) for y in (HY0 + ch, HY1 - ch)]
bmesh.ops.convex_hull(bm, input=vs); me = bpy.data.meshes.new("cov"); bm.to_mesh(me); bm.free()
ob = bpy.data.objects.new("cov", me); sc.collection.objects.link(ob); OBJS["Housing"].append(ob)
box("Brass", (-0.16, HY0 - 0.012, cz0 + 0.14), (0.16, HY0 + 0.002, cz0 + 0.24), bevel=0.008)
pulley((0, -0.05, TOP + TT + 0.25), r=0.26)
for sx in (-1, 1):
    for yy in (-0.25, 0.2):
        hexbolt((sx * HW, yy, TOP + TT + 0.25), (sx, 0, 0), r=0.045, h=0.03)
box("Rubber", (-0.2, HY0 - 0.01, TOP + TT + 0.05), (0.2, HY0 + 0.01, TOP + TT + 0.12), bevel=0)
# front pulley: arm off the beam + two-cheek housing (cheeks #454B53), axle bolts, rubber cable stopper below
box("Housing", (-0.13, -0.85, TOP - 0.02), (0.13, -TD / 2 + 0.01, TOP + 0.1), bevel=0.02)
pulley((0, -0.72, TOP - 0.25), r=0.24)
for sx in (-1, 1):
    box("Housing", (sx * 0.11 - 0.02, -0.98, TOP - 0.55), (sx * 0.11 + 0.02, -0.46, TOP + 0.05), bevel=0.02)
    hexbolt((sx * 0.13, -0.72, TOP - 0.25), (sx, 0, 0), r=0.05, h=0.03)
cyl("Rubber", (0, -0.72 - 0.24, TOP - 0.52), (0, -0.72 - 0.24, TOP - 0.62), 0.07, 14)
# adjustable swivel carriage on the +X upright: wrap-around sleeve, swivel neck, two cheeks + pulley, amber knob
CZ = 4.85
box("Housing", (UX - 0.25, -0.3, CZ - 0.28), (UX + 0.25, 0.3, CZ + 0.28), bevel=0.05)
cyl("Steel", (UX, -0.3, CZ - 0.12), (UX, -0.4, CZ - 0.12), 0.08, 16)
cyl("Steel", (UX, -0.4, CZ - 0.12), (UX, -0.43, CZ - 0.12), 0.11, 16)
for sx in (-1, 1):
    bm = bmesh.new(); xo = UX + sx * 0.095
    pts = [(-0.43, -0.02), (-0.43, -0.2), (-0.56, -0.42), (-0.74, -0.42), (-0.78, -0.2), (-0.6, -0.02)]
    vs = [bm.verts.new((xo + dx, y, CZ + z)) for (y, z) in pts for dx in (-0.025, 0.025)]
    bmesh.ops.convex_hull(bm, input=vs); me = bpy.data.meshes.new("ch"); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new("ch", me); sc.collection.objects.link(ob); OBJS["Housing"].append(ob)
    hexbolt((UX + sx * 0.12, -0.6, CZ - 0.24), (sx, 0, 0), r=0.045, h=0.025)
    cyl("Steel", (UX + sx * 0.12, -0.6, CZ - 0.24), (UX + sx * 0.15, -0.6, CZ - 0.24), 0.06, 12)
pulley((UX, -0.6, CZ - 0.24), r=0.19, w=0.12)
cyl("Steel", (UX + 0.25, 0.0, CZ + 0.1), (UX + 0.36, 0.0, CZ + 0.1), 0.035, 10)
cyl("Accent", (UX + 0.36, 0.0, CZ + 0.1), (UX + 0.44, 0.0, CZ + 0.1), 0.075, 16, bevel=0.015)

cyl("Steel", (-UX - T / 2, 0, 5.2), (-UX - T / 2 - 0.22, 0, 5.2), 0.04, 10)
cyl("Steel", (-UX - T / 2 - 0.22, 0, 5.2), (-UX - T / 2 - 0.22, 0, 5.36), 0.04, 10)
cyl("Rubber", (-UX - T / 2 - 0.22, 0, 5.36), (-UX - T / 2 - 0.22, 0, 5.42), 0.055, 12)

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
    bsdf.inputs["Metallic"].default_value = 1.0 if k in ("Steel", "Brass", "Rail") else 0.2
    bsdf.inputs["Roughness"].default_value = {"Steel": 0.35, "Brass": 0.4, "Frame": 0.55, "Rubber": 0.9, "Hole": 0.9, "Perf": 0.6, "Housing": 0.5, "Accent": 0.5, "Label": 0.7, "Rail": 0.4}[k]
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

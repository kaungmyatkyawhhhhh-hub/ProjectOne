# GYM ARC 2-tier dumbbell rack frame (15 Dec 2026). Sheet: sheet_gemini.png (right half).
# Fitted to the live rack layout (rack-local coords measured in Studio): dumbbells lie front-to-back, heads at
#   lower tier: front z -0.80 (head bottoms y 1.69), back z 0.02 (bottoms y 1.51)
#   upper tier: front z  0.13 (bottoms y 2.69), back z 0.95 (bottoms y 2.51)
# Frame: Blender (x, y, z) = rack-local (x, -z, y). Two variants side by side: R14 at x 0 (12 per tier), R12 at x 40 (10 per tier).
# Materials: Frame (powder coat), Rubber (saddle liners, feet), Steel (bolts), Label (front label strips).
import bpy, bmesh, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene
PAL = {"Frame": "#303338", "Rubber": "#1E2023", "Steel": "#B5BBC2", "Label": "#4A4F57", "Ref": "#FF0000"}
OBJS = {}

def P(x, z_local, y_up): return Vector((x, -z_local, y_up))   # rack-local -> blender

def hull(key, pts):
    bm = bmesh.new(); vs = [bm.verts.new(p) for p in pts]; bmesh.ops.convex_hull(bm, input=vs)
    me = bpy.data.meshes.new(key); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(key, me); sc.collection.objects.link(ob); OBJS.setdefault(key, []).append(ob); return ob

def box(key, lo, hi, bevel=0.02):
    lo, hi = Vector(lo), Vector(hi); c = (lo + hi) / 2; s = hi - lo
    bpy.ops.mesh.primitive_cube_add(size=1, location=c); ob = bpy.context.active_object; ob.scale = s
    bpy.ops.object.transform_apply(scale=True)
    if bevel > 0:
        m = ob.modifiers.new("b", "BEVEL"); m.width = min(bevel, min(s) * 0.45); m.segments = 2; m.limit_method = "ANGLE"
        bpy.ops.object.modifier_apply(modifier="b")
    OBJS.setdefault(key, []).append(ob); return ob

def tube(key, a, b, w, bevel=0.02):
    """square tube from a to b (blender coords), w x w section"""
    a, b = Vector(a), Vector(b); d = (b - a); L = d.length
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0)); ob = bpy.context.active_object
    ob.scale = (w, w, L); ob.rotation_mode = "QUATERNION"; ob.rotation_quaternion = d.normalized().to_track_quat("Z", "Y")
    ob.location = (a + b) / 2; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    m = ob.modifiers.new("b", "BEVEL"); m.width = bevel; m.segments = 2; m.limit_method = "ANGLE"; bpy.ops.object.modifier_apply(modifier="b")
    OBJS.setdefault(key, []).append(ob); return ob

def cyl(key, a, b, r, n=10):
    a, b = Vector(a), Vector(b); d = b - a
    bpy.ops.mesh.primitive_cylinder_add(vertices=n, radius=r, depth=d.length, location=(a + b) / 2)
    ob = bpy.context.active_object; ob.rotation_mode = "QUATERNION"; ob.rotation_quaternion = d.normalized().to_track_quat("Z", "Y")
    bpy.ops.object.transform_apply(rotation=True); OBJS.setdefault(key, []).append(ob); return ob

# rails: (z_local, top_y) per rail; tiers = (front rail, back rail)
TIERS = [((-0.80, 1.69), (0.02, 1.51)), ((0.13, 2.69), (0.95, 2.51))]
W = 0.18   # rail tube

def rack(ox, half, xs, posts):
    for (zf, yf), (zb, yb) in TIERS:
        for (z, y) in ((zf, yf), (zb, yb)):
            tube("Frame", P(ox - half, z, y - 0.1 - W / 2), P(ox + half, z, y - 0.1 - W / 2), W)
            for sx in (-1, 1):   # rubber end caps on the rail tubes
                box("Rubber", P(ox + sx * half - (0.03 if sx > 0 else -0.0), z + W / 2 + 0.005, y - 0.1 - W - 0.005) if False else
                    (ox + sx * half + (0 if sx > 0 else -0.03), -(z) - W / 2 - 0.005, y - 0.1 - W - 0.005),
                    (ox + sx * half + (0.03 if sx > 0 else 0), -(z) + W / 2 + 0.005, y - 0.1 + 0.005), bevel=0.01)
        box("Frame", (ox - half, -zf + W / 2, yf - 0.1), (ox + half, -zf + W / 2 + 0.03, yf + 0.06), bevel=0.01)   # retaining lip
        # label strip on the front face of the front rail
        box("Label", (ox - half + 0.25, -zf + W / 2 - 0.004, yf - 0.1 - W + 0.02), (ox + half - 0.25, -zf + W / 2 + 0.012, yf - 0.1 - 0.02), bevel=0.0)
        # V saddles: two plates + a rubber liner under every head, on both rails
        for x in xs:
            for (z, y) in ((zf, yf), (zb, yb)):
                for s in (-1, 1):
                    hull("Frame", [P(ox + x + dx, z + s * dz, y + dy) for dx in (-0.11, 0.11) for (dz, dy) in ((0.03, -0.1), (0.2, 0.06), (0.19, 0.075), (0.02, -0.085))])
                hull("Rubber", [P(ox + x + dx, z + dz, y + dy) for dx in (-0.08, 0.08) for (dz, dy) in ((-0.16, 0.055), (0.0, -0.075), (0.16, 0.055), (0.0, -0.06))])
                cyl("Steel", P(ox + x, z, y - 0.1 - W / 2 - 0.08), P(ox + x, z, y - 0.1 - W / 2 + 0.07), 0.025, 6)
    # A-frames
    for px in posts:
        x = ox + px
        box("Frame", (x - 0.16, -1.2, 0.0), (x + 0.16, 1.1, 0.16), bevel=0.03)          # base foot (wide)
        for z in (-1.05, 1.15):
            box("Rubber", (x - 0.18, -z - 0.1, 0.0), (x + 0.18, -z + 0.1, 0.06), bevel=0.02)
            cyl("Steel", P(x, z * 0.8, 0.15), P(x, z * 0.8, 0.2), 0.04, 6)
        tube("Frame", P(x, -0.80, 0.1), P(x, -0.80, 1.69 - 0.1 - W), 0.24)            # front post to lower front rail
        tube("Frame", P(x, 0.95, 0.1), P(x, 0.95, 2.51 - 0.1 - W), 0.24)              # back post to upper back rail
        tube("Frame", P(x, 0.075, 0.1), P(x, 0.075, 2.69 - 0.1 - W), 0.24)            # centre post
        for (zf, yf), (zb, yb) in TIERS:                                               # tier arms
            tube("Frame", P(x, zf, yf - 0.1 - W / 2), P(x, zb, yb - 0.1 - W / 2), 0.16)
            for zz in (zf, zb):   # angled support bracket under each rail
                tube("Frame", P(x, zz, (yf if zz == zf else yb) - 0.1 - W), P(x, (zz + 0.075) / 2 if False else zz * 0.5 + 0.0375, (yf if zz == zf else yb) - 0.55), 0.09)
        tube("Frame", P(x, -0.80, 0.55), P(x, 0.075, 1.2), 0.08)                      # braces
        tube("Frame", P(x, 0.95, 0.55), P(x, 0.075, 1.2), 0.08)
        for (z, y) in ((-0.80, 1.69), (0.95, 2.51)):
            cyl("Steel", P(x - 0.09, z, y - 0.1 - W / 2), P(x + 0.09, z, y - 0.1 - W / 2), 0.035, 6)
    # gussets: thick triangles at the foot-post joints (side view)
    for px in posts:
        for z in (-0.80, 0.95, 0.075):
            for sg in (-1, 1):
                hull("Frame", [P(ox + px + dx, z, 0.16) for dx in (-0.04, 0.04)] + [P(ox + px + dx, z + sg * 0.42, 0.16) for dx in (-0.04, 0.04)] + [P(ox + px + dx, z, 0.6) for dx in (-0.04, 0.04)])
    # front-facing gusset plates where each rail meets a post, with hex bolts + washers (read from the aisle)
    def hexbolt(cx, z, y, face):   # face = +1 bolt points to rack front (-z local), -1 to back
        zz = z - face * (W / 2 + 0.035)
        cyl("Steel", P(cx, zz + face * 0.0, y), P(cx, zz - face * 0.012, y), 0.062, 12)        # washer
        cyl("Steel", P(cx, zz - face * 0.012, y), P(cx, zz - face * 0.05, y), 0.045, 6)        # hex head
    for px in posts:
        x = ox + px
        for (zf, yf), (zb, yb) in TIERS:
            for (z, y) in ((zf, yf), (zb, yb)):
                face = 1 if z < 0.5 and (z, y) == (zf, yf) else -1
                ry = y - 0.1 - W / 2
                for zs in (z - W / 2 - 0.035, z + W / 2):            # plates on both faces of the rail
                    for sxg in (-1, 1):
                        if abs(px + sxg * 0.4) > (7.0 if half == 7.0 else 6.0): continue
                        hull("Frame", [P(x + sxg * dxp, zs + dz, yy) for dz in (0.0, 0.035) for (dxp, yy) in ((0.1, ry + W / 2), (0.42, ry + W / 2), (0.1, ry - 0.36))])
                hexbolt(x - 0.2, z, ry, face); hexbolt(x + 0.2, z, ry, face)
                hexbolt(x, z, ry - 0.22, face)
        for zb_ in (-0.8, 0.95, 0.075):   # foot bolts
            for sx in (-0.09, 0.09):
                cyl("Steel", P(x + sx, zb_ + 0.2, 0.16), P(x + sx, zb_ + 0.2, 0.2), 0.05, 6)

XS14 = [-6.45 + 1.1 * i for i in range(12)]
XS12 = [-5.45 + 1.1 * i for i in range(10)]
rack(0, 7.0, XS14, (-6.8, 0.0, 6.8))
rack(40, 6.0, XS12, (-5.8, 0.0, 5.8))

for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    bpy.ops.mesh.primitive_cube_add(size=0.3, location=(x, -30, 0.15)); bpy.context.active_object.name = nm

mats = {}; tris = {}
for k, obs in OBJS.items():
    # split each material by variant (x < 20 -> R14, else R12)
    left = [o for o in obs if max((o.matrix_world @ v.co).x for v in o.data.vertices) < 20]
    right = [o for o in obs if o not in left]
    for var, group in (("R14", left), ("R12", right)):
        if not group: continue
        bpy.ops.object.select_all(action="DESELECT")
        for o in group: o.select_set(True)
        bpy.context.view_layer.objects.active = group[0]
        if len(group) > 1: bpy.ops.object.join()
        ob = bpy.context.active_object; ob.name = f"DBRack{var}_{k}"; ob.data.name = ob.name
        if k not in mats:
            mt = bpy.data.materials.new("RK_" + k); mt.use_nodes = True; h = PAL[k]
            rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
            next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = rgba; mt.diffuse_color = rgba; mats[k] = mt
        ob.data.materials.clear(); ob.data.materials.append(mats[k])
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
        tris[ob.name] = len(ob.data.polygons)
print("tris", tris, "total", sum(tris.values()))

os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "MATERIAL"
sh.show_cavity = True; sh.cavity_type = "BOTH"; sh.background_type = "VIEWPORT"; sh.background_color = (1, 0, 1)
sc.view_settings.view_transform = "Standard"; cam.data.type = "ORTHO"; sc.render.resolution_x = 900; sc.render.resolution_y = 500
c = Vector((0, 0, 1.5))
for nm, d, os_ in (("side", Vector((1, 0, 0.0)), 4.2), ("iso", Vector((0.55, -1, 0.55)).normalized(), 9.5)):
    cam.location = c + d * 40; cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler(); cam.data.ortho_scale = os_
    sc.render.filepath = os.path.join(HERE, "gate", f"rack_{nm}.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "DumbbellRack.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "DumbbellRack.glb")))

# GYM ARC hex dumbbell (15 Dec 2026, owner: "the dumbbells and benches look plain too"). Sheet: sheet_gemini.png.
# Two normalised pieces, each exported at the glb origin (MachineService scales them per weight):
#   DB_Head : hex rubber head along +X (inner face at x=0, outer at x=1), across-flats 1.0, one FLAT facing -Z (sits on it).
#             Rubber shell + raised number panel on two flats; Steel: inner collar ring, outer end cap disc + bolt head.
#   DB_Handle: length 1.0 along X centred at 0, radius 0.5 (scaled to the old Handle size). Chrome ends, two Knurl bands,
#             smooth centre, small shoulder rings.
# Each material = its own object -> one MeshPart in Roblox: DB_Head_Rubber, DB_Head_Steel, DB_Handle_Chrome, DB_Handle_Knurl.
import bpy, bmesh, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene
PAL = {"Rubber": "#1C1D20", "Steel": "#B9BEC6", "Chrome": "#C9CDD3", "Knurl": "#8E939A"}
PARTS = {}

def lathe(key, prof, n=32, axis_x0=0.0):
    """profile [(x, r)] revolved about X"""
    bm = bmesh.new(); rings = []
    for (x, r) in prof:
        if r <= 1e-5:
            rings.append([bm.verts.new((x, 0, 0))]); continue
        rings.append([bm.verts.new((x, r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n))) for k in range(n)])
    for a, b in zip(rings, rings[1:]):
        if len(a) == 1 and len(b) == 1: continue
        if len(a) == 1:
            for k in range(n): bm.faces.new((a[0], b[k], b[(k + 1) % n]))
        elif len(b) == 1:
            for k in range(n): bm.faces.new((a[(k + 1) % n], a[k], b[0]))
        else:
            for k in range(n): bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(key); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(key, me); sc.collection.objects.link(ob)
    PARTS.setdefault(key, []).append(ob); return ob

# ---- head: hex prism along X, bevelled edges, flat facing -Z
R_FLAT = 0.5; R_CORNER = R_FLAT / math.cos(math.pi / 6)
def hexprism(r, depth, cx):
    bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=r, depth=depth, location=(cx, 0, 0))
    o = bpy.context.active_object; o.rotation_mode = "XYZ"
    o.rotation_euler = (0, math.pi / 2, 0); bpy.ops.object.transform_apply(rotation=True)
    o.rotation_euler = (0, 0, 0)   # after Ry90 the flats already face +-Z
    return o
hexo = hexprism(R_CORNER, 0.94, 0.5)
m = hexo.modifiers.new("b", "BEVEL"); m.width = 0.06; m.segments = 3; m.limit_method = "ANGLE"; bpy.ops.object.modifier_apply(modifier="b")
hexo.name = "DB_Head_Rubber"; PARTS.setdefault("DB_Head_Rubber", []).append(hexo)
# rubber lips at both ends (slightly smaller hex, gives the moulded end chamfer)
for x0, x1 in ((0.0, 0.03), (0.97, 1.0)):
    l = hexprism(R_CORNER * 0.965, x1 - x0, (x0 + x1) / 2)
    m = l.modifiers.new("b", "BEVEL"); m.width = 0.015; m.segments = 2; m.limit_method = "ANGLE"; bpy.ops.object.modifier_apply(modifier="b")
    PARTS["DB_Head_Rubber"].append(l)
# moulded rubber rim around the end badge (badge reads recessed)
lathe("DB_Head_Rubber", [(0.995, 0.226), (1.016, 0.229), (1.024, 0.25), (1.016, 0.272), (0.995, 0.276), (0.995, 0.226)], 32)
# steel: inner collar ring (sits against the handle), outer end cap disc + hex bolt head
lathe("DB_Head_Steel", [(-0.05, 0.0), (-0.05, 0.16), (-0.025, 0.185), (0.02, 0.185), (0.02, 0.0)], 32)
lathe("DB_Head_Steel", [(0.99, 0.0), (0.99, 0.225), (1.006, 0.225), (1.012, 0.21), (1.012, 0.0)], 32)
bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.045, depth=0.01, location=(1.012, 0, 0), rotation=(0, math.pi / 2, 0))
PARTS["DB_Head_Steel"].append(bpy.context.active_object)

# ---- handle: length 1 along X, radius 0.5 -> chrome shoulders/centre, knurl bands
H = 0.5
lathe("DB_Handle_Chrome", [(-0.5, 0.0), (-0.5, 0.6), (-0.47, 0.6), (-0.44, 0.5), (-0.36, 0.47), (-0.34, 0.0)], 32)
lathe("DB_Handle_Chrome", [(0.34, 0.0), (0.36, 0.47), (0.44, 0.5), (0.47, 0.6), (0.5, 0.6), (0.5, 0.0)], 32)
lathe("DB_Handle_Chrome", [(-0.06, 0.0), (-0.06, 0.53), (0.06, 0.53), (0.06, 0.0)], 32)
for a, b in ((-0.34, -0.06), (0.06, 0.34)):
    m = 1 if a < 0 else -1
    lathe("DB_Handle_Knurl", [(a, 0.0), (a, 0.48), (a + (b - a) * 0.5, 0.51 if True else 0.5), (b, 0.525), (b, 0.0)] if a < 0 else [(a, 0.0), (a, 0.525), (a + (b - a) * 0.5, 0.51), (b, 0.48), (b, 0.0)], 32)

mats = {}
out = {}
for key, obs in PARTS.items():
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    if len(obs) > 1: bpy.ops.object.join()
    ob = bpy.context.active_object; ob.name = key; ob.data.name = key
    for p in ob.data.polygons: p.use_smooth = True
    try: bpy.ops.object.shade_auto_smooth(angle=math.radians(40))
    except Exception: pass
    k = key.split("_")[-1]
    if k not in mats:
        mt = bpy.data.materials.new("DB_" + k); mt.use_nodes = True; h = PAL[k]
        rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
        bs = next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); bs.inputs["Base Color"].default_value = rgba
        bs.inputs["Metallic"].default_value = 0.0 if k == "Rubber" else 1.0
        bs.inputs["Roughness"].default_value = {"Rubber": 0.85, "Steel": 0.3, "Chrome": 0.12, "Knurl": 0.45}[k]
        mt.diffuse_color = rgba; mats[k] = mt
    ob.data.materials.clear(); ob.data.materials.append(mats[k])
    # UVs: handle pieces cylindrical about X (knurl ~2 tiles round, 3 along), heads box-projected (grain 2 tiles a unit)
    me = ob.data; uv = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        n = poly.normal
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            if key.startswith("DB_Handle"):
                ang = math.atan2(co.z, co.y) / (2 * math.pi)
                uv.data[li].uv = (co.x * 3.0, ang * 2.0)
            else:
                ax = max(range(3), key=lambda i: abs(n[i]))
                a, b = [(co.y, co.z), (co.x, co.z), (co.x, co.y)][ax]
                uv.data[li].uv = (a * 2.0, b * 2.0)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
    out[key] = len(ob.data.polygons)
print("tris", out, "total", sum(out.values()))

# preview: an assembled 0.62-handle dumbbell (head length 0.38, across 0.7) like a mid tier, three views
prev = []
def inst(name, loc, scl, rot=(0, 0, 0)):
    o = bpy.data.objects[name].copy(); o.data = bpy.data.objects[name].data; sc.collection.objects.link(o)
    o.location = loc; o.scale = scl; o.rotation_euler = rot; prev.append(o); return o
grip, hl, hd = 0.62, 0.38, 0.7
for nm in ("DB_Handle_Chrome", "DB_Handle_Knurl"): inst(nm, (0, 0, 0), (grip, 0.13, 0.13))
for side in (1, -1):
    for nm in ("DB_Head_Rubber", "DB_Head_Steel"):
        inst(nm, (side * grip / 2, 0, 0), (hl, hd, hd), (0, 0, 0) if side > 0 else (0, 0, math.pi))
for nm in out: bpy.data.objects[nm].hide_render = True
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "MATERIAL"
sh.show_cavity = True; sh.cavity_type = "BOTH"; sh.background_type = "VIEWPORT"; sh.background_color = (1, 0, 1)
sc.view_settings.view_transform = "Standard"; cam.data.type = "ORTHO"; sc.render.resolution_x = 640; sc.render.resolution_y = 420
for nm, d in (("front", Vector((0, -1, 0))), ("end", Vector((1, 0, 0))), ("iso", Vector((0.7, -1, 0.5)).normalized())):
    cam.location = d * 20; cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler(); cam.data.ortho_scale = 1.9
    sc.render.filepath = os.path.join(HERE, "gate", f"db_{nm}.png"); bpy.ops.render.render(write_still=True)
for o in prev + [cam]: bpy.data.objects.remove(o, do_unlink=True)
for nm in out: bpy.data.objects[nm].hide_render = False
# KitRef markers (same convention as the other kits)
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    bpy.ops.mesh.primitive_cube_add(size=0.3, location=(x, -30, 0.15)); bpy.context.active_object.name = nm
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "Dumbbell.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "Dumbbell.glb")))

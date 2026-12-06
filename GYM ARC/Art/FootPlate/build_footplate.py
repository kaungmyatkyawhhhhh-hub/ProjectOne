# GYM ARC incline FOOT PLATE (6 Dec 2026, owner: "Yes, add foot plates"). Sheet: sheet_v1.png (Gemini), numbers:
# build_spec.json. Placed across the three tall (2.42 seat) inclines, UNDER the seated lifter's feet (they land beside
# the seat, ~2.7 apart, knees out), resting on the bench's own centre rail: tread bottom 0.52, top 0.62 over the floor
# (spec said 0.50; raised so it sits on the rail, not through it).
# Low-poly, flat colours, one object per colour: FP_Black (floor rail, bevelled end feet, posts), FP_Bolt, FP_Tread,
# FP_Diamond (9 raised flat diamonds), FP_Red (front + side edge strips, as the sheet's top view).
# Frame: 1 unit = 1 stud, origin = floor, centre of the floor rail. Blender Z = Roblox Y, Blender -Y = Roblox +Z (front).
# Run: blender --background --factory-startup --python build_footplate.py -- <outdir>
import bpy, bmesh, math, os, sys, json
from mathutils import Vector, Matrix
OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.path.dirname(os.path.abspath(__file__))
os.makedirs(os.path.join(OUT, "gate"), exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
COL = {"FP_Black": "#1B1D1F", "FP_Bolt": "#141618", "FP_Tread": "#3B3E42", "FP_Diamond": "#4E5257", "FP_Red": "#B8252A"}
def lin(h): return tuple((int(h[i:i+2], 16) / 255.0) ** 2.2 for i in (1, 3, 5)) + (1.0,)
bms = {k: bmesh.new() for k in COL}

def box(name, cx, cy_front, z0, sx, sz_depth, h, bevel=0.0):
    """cx = Roblox X, cy_front = Roblox Z (front +), z0 = bottom height, sizes X / depth / height."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector((sx, sz_depth, h)), verts=bm.verts)
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=1, affect="EDGES")
    bmesh.ops.translate(bm, vec=Vector((cx, -cy_front, z0 + h / 2)), verts=bm.verts)
    me = bpy.data.meshes.new("tmp"); bm.to_mesh(me); bm.free()
    bms[name].from_mesh(me); bpy.data.meshes.remove(me)

def prism(name, cx, cy_front, z0, r, h, sides=8, rot=0.0):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=sides, radius1=r, radius2=r * 0.85, depth=h)
    bmesh.ops.rotate(bm, verts=bm.verts, cent=Vector(), matrix=Matrix.Rotation(rot, 3, "Z"))
    bmesh.ops.translate(bm, vec=Vector((cx, -cy_front, z0 + h / 2)), verts=bm.verts)
    me = bpy.data.meshes.new("tmp"); bm.to_mesh(me); bm.free()
    bms[name].from_mesh(me); bpy.data.meshes.remove(me)

# floor rail + bevelled end feet (front view: flared feet at both ends)
box("FP_Black", 0, 0, 0.0, 3.2, 0.25, 0.14, bevel=0.015)
for x in (-1.71, 1.71):
    box("FP_Black", x, 0, 0.0, 0.22, 0.32, 0.18, bevel=0.04)
# posts from the rail top to under the tread
TB, TT = 0.52, 0.62
for x in (-1.05, 1.05):
    box("FP_Black", x, 0, 0.14, 0.25, 0.25, TB - 0.14, bevel=0.01)
# bolt caps on the rail (octagons)
for x in (-0.55, 0.55):
    prism("FP_Bolt", x, 0, 0.14, 0.07, 0.06, sides=8, rot=math.pi / 8)
# tread (centred on the rail, depth 0.9) with a small chamfer
box("FP_Tread", 0, 0, TB, 3.6, 0.9, TT - TB, bevel=0.015)
# red edge strips: front + both short sides, flush outside the tread, a hair under its top
box("FP_Red", 0, 0.45 + 0.03, TB + 0.01, 3.66, 0.06, TT - TB - 0.01)
for x in (-1.8 - 0.03, 1.8 + 0.03):
    box("FP_Red", x, 0, TB + 0.01, 0.06, 0.9, TT - TB - 0.01)
# 9 raised flat diamonds (4 / 3 / 2 rows like the sheet), 45 deg, sitting ON the tread (no z-fighting: 0.02 proud)
rows = [(0.25, (-1.25, -0.42, 0.42, 1.25)), (0.0, (-0.84, 0.0, 0.84)), (-0.25, (-0.42, 0.42))]
for zf, xs in rows:
    for x in xs:
        prism("FP_Diamond", x, zf, TT, 0.2, 0.02, sides=4, rot=0.0)

objs = []
for name, bm in bms.items():
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    m = bpy.data.materials.new(name); m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = lin(COL[name]); bsdf.inputs["Roughness"].default_value = 0.7
    me.materials.append(m); objs.append(ob)
# import-yaw markers (skill 4c)
for nm, loc in (("KitRef", (0, 30, 0)), ("KitRefX", (100, 30, 0))):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=0.3); bmesh.ops.translate(bm, vec=Vector(loc) + Vector((0, 0, 0.15)), verts=bm.verts)
    me = bpy.data.meshes.new(nm); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(nm, me); bpy.context.scene.collection.objects.link(ob); objs.append(ob)

tris = 0
rep = {}
for ob in objs:
    me = ob.data; me.calc_loop_triangles(); n = len(me.loop_triangles); tris += n if not ob.name.startswith("KitRef") else 0
    bb = [ob.matrix_world @ Vector(c) for c in ob.bound_box]
    rep[ob.name] = {"tris": n, "min": [round(min(v[i] for v in bb), 3) for i in range(3)], "max": [round(max(v[i] for v in bb), 3) for i in range(3)]}
rep["total_tris"] = tris
json.dump(rep, open(os.path.join(OUT, "build_report.json"), "w"), indent=1)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "FootPlate.glb"), export_format="GLB", use_selection=False, export_apply=True)
# gate renders: ortho side / front / top on magenta, like the sheet
sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 16; sc.render.resolution_x, sc.render.resolution_y = 900, 500
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs["Color"].default_value = (1, 0, 1, 1)
sc.view_settings.view_transform = "Standard"
for ob in objs:
    if ob.name.startswith("KitRef"): ob.hide_render = True
bpy.ops.object.light_add(type="SUN", location=(3, -4, 6)); bpy.context.object.data.energy = 3; bpy.context.object.rotation_euler = (0.7, 0.2, 0.5)
cam_d = bpy.data.cameras.new("C"); cam_d.type = "ORTHO"; cam_d.ortho_scale = 4.4
cam = bpy.data.objects.new("C", cam_d); sc.collection.objects.link(cam); sc.camera = cam
for view, loc, rot in (("front", (0, -10, 0.35), (math.pi / 2, 0, 0)), ("side", (10, 0, 0.35), (math.pi / 2, 0, math.pi / 2)),
                       ("top", (0, 0, 10), (0, 0, 0)), ("persp", (4, -5, 3), None)):
    cam.location = loc
    if rot: cam.rotation_euler = rot
    else:
        d = Vector((0, 0, 0.3)) - Vector(loc); cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(OUT, "gate", view + ".png"); bpy.ops.render.render(write_still=True)
print("DONE tris", tris)

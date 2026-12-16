# GYM ARC rack dumbbells merged (16 Dec 2026, owner: "how is there so many parts" -> "Yes, merge them").
# Every DumbbellRack held 144 hex pieces (48 rubber heads, 48 steel caps, 24 chrome ends, 24 knurl grips) as separate
# MeshParts. The steel caps stay separate (each carries its WeightNum SurfaceGui); the rubber, chrome and knurl pieces of
# one rack are merged here into 6 meshes in RACK-LOCAL Roblox space (all 9 racks share one layout, read from Studio):
#   DB_Rack_Rubber_TL / _TR / _LL / _LR (12 heads each: shelf top/low x left/right; one rack's 48 heads = 45k tris,
#   over the 20k mesh cap), DB_Rack_Chrome, DB_Rack_Knurl.
# Geometry = build_dumbbell.py's pieces (same UVs, so GA_Chrome / GA_RubberGrain / KnurlSA look the same).
# Roblox MeshPart rule: mesh bbox centred on the part and stretched to Size. Template Blender (x,y,z) -> Roblox (-x,z,y)
# (glTF Y-up + Studio's 180 deg turn about Y). Each merged mesh's bbox centre (rack-local) is printed for placement.
import bpy, math, os, json
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, "build_dumbbell.py"), encoding="utf-8").read()
src = src.split("# preview:")[0]
exec(compile(src, "build_dumbbell_pieces", "exec"))

RA = (0, 0, 1, 0.2079, 0.9782, 0, -0.9782, 0.2079, 0)
RB = (0, 0, -1, -0.2079, 0.9782, 0, 0.9782, 0.2079, 0)
XPAIRS = [(-5.35, -6.45), (-3.15, -4.25), (-0.95, -2.05), (0.15, 1.25), (2.35, 3.45), (4.55, 5.65)]
TOP = [(0.43, (2.7311, 0.9208), (2.9069, 0.0935)), (0.48, (2.7555, 0.926), (2.9314, 0.0987)), (0.53, (2.78, 0.9312), (2.9558, 0.1039)),
       (0.58, (2.8044, 0.9364), (2.9803, 0.1091)), (0.63, (2.8289, 0.9416), (3.0047, 0.1143)), (0.68, (2.8533, 0.9468), (3.0292, 0.1195))]
LOW = [(0.73, (1.8778, 0.052), (2.0536, -0.7753)), (0.78, (1.9022, 0.0572), (2.0781, -0.7701)), (0.83, (1.9267, 0.0624), (2.1025, -0.7649)),
       (0.88, (1.9512, 0.0676), (2.127, -0.7597)), (0.93, (1.9756, 0.0728), (2.1515, -0.7545)), (0.98, (2.0001, 0.078), (2.1759, -0.7493))]
HANDLES = {(-0.95, -2.05): ((2.0146, -0.3512), (2.8679, 0.5176)), (-3.15, -4.25): ((1.9902, -0.3564), (2.8434, 0.5124)),
           (-5.35, -6.45): ((1.9657, -0.3616), (2.819, 0.5072)), (0.15, 1.25): ((2.0391, -0.346), (2.8924, 0.5228)),
           (2.35, 3.45): ((2.0635, -0.3408), (2.9168, 0.528)), (4.55, 5.65): ((2.088, -0.3356), (2.9413, 0.5332))}
# the XPAIRS order matches TOP/LOW rows (head size grows along the rack)
pieces = {}  # name -> list of (pos, rot, size)
for shelf, rows in (("T", TOP), ("L", LOW)):
    for (xs, (sy, a, b)) in zip(XPAIRS, rows):
        for x in xs:
            half = "L" if x < -0.4 else "R"
            key = f"DB_Rack_Rubber_{shelf}{half}"
            S = (0.2458, sy, round(sy * 1.12, 4))
            pieces.setdefault(key, []).append(((x, a[0], a[1]), RA, S))
            pieces.setdefault(key, []).append(((x, b[0], b[1]), RB, S))
for xs, (low, top) in HANDLES.items():
    for x in xs:
        for (y, z) in (low, top):
            pieces.setdefault("DB_Rack_Knurl", []).append(((x, y, z), RB, (0.408, 0.126, 0.126)))
            pieces.setdefault("DB_Rack_Chrome", []).append(((x, y, z), RB, (0.6, 0.144, 0.144)))
TEMPLATE = {"Rubber": "DB_Head_Rubber", "Knurl": "DB_Handle_Knurl", "Chrome": "DB_Handle_Chrome"}

def tmpl_roblox(ob):
    """template verts in Roblox axes, its bbox centre + size"""
    vs = [Vector((-v.co.x, v.co.z, v.co.y)) for v in ob.data.vertices]
    lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    return vs, (lo + hi) / 2, hi - lo

report = {}
built = []
for key, lst in pieces.items():
    t = bpy.data.objects[TEMPLATE[key.split("_")[2]]]
    vs, c, m = tmpl_roblox(t)
    me_t = t.data
    uvl = me_t.uv_layers.active
    verts, faces, uvs = [], [], []
    for (pos, R, S) in lst:
        base = len(verts)
        for v in vs:
            l = Vector(((v.x - c.x) / m.x * S[0], (v.y - c.y) / m.y * S[1], (v.z - c.z) / m.z * S[2]))
            w = Vector((R[0] * l.x + R[1] * l.y + R[2] * l.z + pos[0],
                        R[3] * l.x + R[4] * l.y + R[5] * l.z + pos[1],
                        R[6] * l.x + R[7] * l.y + R[8] * l.z + pos[2]))
            verts.append((-w.x, w.z, w.y))  # Roblox -> Blender
        for p in me_t.polygons:
            faces.append(tuple(base + i for i in p.vertices))
            uvs.append([tuple(uvl.data[li].uv) for li in p.loop_indices])
    me = bpy.data.meshes.new(key); me.from_pydata(verts, [], faces); me.update()
    uv = me.uv_layers.new(name="UVMap")
    li = 0
    for p, fu in zip(me.polygons, uvs):
        for k, idx in enumerate(p.loop_indices): uv.data[idx].uv = fu[k]
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(key, me); bpy.context.scene.collection.objects.link(ob)
    ob.data.materials.append(t.data.materials[0])
    bpy.context.view_layer.objects.active = ob
    try:
        bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True); bpy.ops.object.shade_auto_smooth(angle=math.radians(40))
    except Exception: pass
    xs = [v[0] for v in verts]; ys = [v[1] for v in verts]; zs = [v[2] for v in verts]
    # bbox centre back in Roblox rack-local axes: X=-bx, Y=bz, Z=by
    cb = ((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, (min(zs) + max(zs)) / 2)
    report[key] = {"centre": [round(-cb[0], 5), round(cb[2], 5), round(cb[1], 5)], "tris": len(faces), "pieces": len(lst)}
    built.append(ob)

for o in list(bpy.data.objects):
    if o not in built: bpy.data.objects.remove(o, do_unlink=True)
out = os.path.join(HERE, "RackMerged.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True, export_apply=True)
json.dump(report, open(os.path.join(HERE, "rack_merged_centres.json"), "w"), indent=1)
print("REPORT", json.dumps(report))

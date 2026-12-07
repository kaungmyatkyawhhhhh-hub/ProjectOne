"""Frost Titan VFX step 3 (roblox-3d-model-from-sheet): build the 6 pieces FROM THE SHEET, with the LIFT FX v4 builder
(visual hull of TOP ∩ SIDE ∩ SIDE-turned-90 for solids, flat / upright prisms for the ring and the flake), sizes from
sheet/build_spec.json, shapes from sheet/trace_ft.json. Out: mesh/FrostTitanVFX.glb, gate/<piece>_top/_side.png, gate/report.json.
usage: blender -b --factory-startup --python build_ft_vfx.py"""
import os, json
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, "..", "LiftFX", "build_liftfx_v4.py"), encoding="utf-8").read()
exec(src[:src.index("\ndef main(")])  # the builder's functions only (prism, intersect, finish, build_piece, render_views)
import bpy
clear()
tr = json.load(open(os.path.join(HERE, "sheet", "trace_ft.json")))
spec = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
import math, bmesh


def union(parts, name):
    a = parts[0]
    for b in parts[1:]:
        m = a.modifiers.new("u", "BOOLEAN")
        m.operation, m.object, m.solver = "UNION", b, "EXACT"
        bpy.context.view_layer.objects.active = a
        bpy.ops.object.modifier_apply(modifier="u")
        bpy.data.objects.remove(b)
    a.name = a.data.name = name
    return a


def ico(r, at, sub=2):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub, radius=r, location=at)
    o = bpy.context.active_object
    for v in o.data.vertices:  # (low-poly house style) small seeded jitter so facets catch the light differently
        k = 1 + 0.06 * math.sin(v.index * 12.9898) 
        v.co *= k
    return o


def compose(name, views, sp, shard):
    """(look check 7 Dec) the hull made the cluster and the mist blocky stubs: build them from their sheet parts.
    Lobe / crystal centres = k-means of the traced TOP and SIDE silhouettes (Mist 3 lobes, Cluster centre + 4)."""
    W, D, H = sp["W"], sp["D"], sp["H"]
    if name == "FT_Mist":  # back lobe tall (side x 0.51), two front lobes low (side x 0.25 / 0.75)
        parts = [ico(0.40, (0, 0.23 * D, 0.50 * H)), ico(0.31, (-0.24 * W, -0.19 * D, 0.30 * H)), ico(0.31, (0.24 * W, -0.19 * D, 0.30 * H))]
        return union(parts, name)
    # Cluster: centre crystal to the top, 4 side crystals on the top view's lobes leaning out, a low hexagon base
    parts = []
    def crystal(h, w, x, y, lean, turn):
        o = shard.copy(); o.data = shard.data.copy(); bpy.context.scene.collection.objects.link(o)
        dz = max(v.co.z for v in o.data.vertices) - min(v.co.z for v in o.data.vertices)
        for v in o.data.vertices:
            v.co.x *= w / 0.78; v.co.y *= w / 0.78; v.co.z = (v.co.z / dz) * h + h / 2 * 0.9
        o.rotation_euler = (lean, 0, turn); o.location = (x, y, 0.05)
        bpy.context.view_layer.objects.active = o; o.select_set(True)
        bpy.ops.object.transform_apply(location=True, rotation=True); o.select_set(False)
        return o
    parts.append(crystal(1.25, 0.55, 0, 0, 0, 0))
    for i, (x, y, h) in enumerate(((0.29, 0, 0.88), (0, 0.29, 0.7), (-0.29, 0, 0.82), (0, -0.29, 0.62))):
        a = math.atan2(y, x)
        parts.append(crystal(h, 0.46, x * W * 1.0, y * D * 1.0, math.radians(28), a - math.pi / 2))
    bpy.ops.mesh.primitive_cylinder_add(vertices=7, radius=0.72, depth=0.14, location=(0, 0, 0.07))
    base = bpy.context.active_object
    for v in base.data.vertices:
        if v.co.z > 0: v.co.x *= 0.82; v.co.y *= 0.82
    parts.append(base)
    return union(parts, name)


report, built = {}, []
shard_src = None
for name, views in tr.items():
    sp = spec[name]
    UPRIGHT[name] = sp.get("build") == "upright"
    if sp.get("build") == "compose":
        ob = compose(name, views, sp, shard_src)
        tris, size = finish(ob, name)
    else:
        ob, (tris, size) = build_piece("FT", name[3:], views, sp)
    if name == "FT_Shard":
        shard_src = ob
    report[ob.name] = {"tris": tris, "size": size}
    built.append(ob)
    ob.location = (0, 0, 0)
    g = os.path.join(HERE, "gate", name)
    render_views(ob, g + "_top.png", g + "_side.png")
for o in bpy.context.scene.objects:
    o.hide_render = False
    o.select_set(o.type == "MESH")
for i, ob in enumerate(built):
    ob.location = (i * 3, 0, 0)
os.makedirs(os.path.join(HERE, "mesh"), exist_ok=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "mesh", "FrostTitanVFX.glb"), use_selection=True, export_apply=True, export_yup=True)
json.dump(report, open(os.path.join(HERE, "gate", "report.json"), "w"), indent=1)
print("FT", json.dumps(report), "total", sum(v["tris"] for v in report.values()))

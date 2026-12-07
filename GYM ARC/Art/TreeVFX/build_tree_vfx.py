"""Tree VFX step 3 (roblox-3d-model-from-sheet): build the 6 pieces FROM THE SHEET with the LIFT FX v4 builder
(upright prisms for the face pieces, a flat prism for the ground ring), sizes from sheet/build_spec.json, shapes from
sheet/trace_tx.json. The bulb glow = a faceted icosphere (the sheet draws a 20-face ball). Out: mesh/TreeVFX.glb,
gate/<piece>_top/_side.png, gate/report.json.  usage: blender -b --factory-startup --python build_tree_vfx.py"""
import os, json, math
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, "..", "LiftFX", "build_liftfx_v4.py"), encoding="utf-8").read()
exec(src[:src.index("\ndef main(")])
import bpy
clear()
tr = json.load(open(os.path.join(HERE, "sheet", "trace_tx.json")))
spec = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)


def bulb(name, sp):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=sp["W"] / 2, location=(0, 0, sp["H"] / 2))
    o = bpy.context.active_object
    for v in o.data.vertices:  # small seeded jitter (house low-poly style)
        v.co = (v.co - o.location.__class__((0, 0, 0))) * (1 + 0.05 * math.sin(v.index * 12.9898))
    o.name = o.data.name = name
    return o


report, built = {}, []
for name, views in tr.items():
    sp = spec[name]
    UPRIGHT[name] = sp.get("build") == "upright"
    if sp.get("build") == "compose":
        ob = bulb(name, sp)
        tris, size = finish(ob, name)
    else:
        ob, (tris, size) = build_piece("TX", name[3:], views, sp)
    report[ob.name] = {"tris": tris, "size": size}
    built.append(ob)
    ob.location = (0, 0, 0)
    g = os.path.join(HERE, "gate", name)
    render_views(ob, g + "_top.png", g + "_side.png")
for o in bpy.context.scene.objects:
    o.hide_render = False
    o.select_set(o.type == "MESH")
for i, ob in enumerate(built):
    ob.location = (i * 16, 0, 0)
os.makedirs(os.path.join(HERE, "mesh"), exist_ok=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "mesh", "TreeVFX.glb"), use_selection=True, export_apply=True, export_yup=True)
json.dump(report, open(os.path.join(HERE, "gate", "report.json"), "w"), indent=1)
print("TX", json.dumps(report), "total", sum(v["tris"] for v in report.values()))

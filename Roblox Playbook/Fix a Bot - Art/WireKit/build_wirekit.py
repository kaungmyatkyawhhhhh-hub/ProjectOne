# Wire kit for Fix a Bot (owner, 14 Dec: "for wires i think u need to model in blender cuz the wire
# cables rn look very bad and undetailed"). Low-poly, flat-shaded except the cable.
# Blender Z = Roblox Y (up). Units = studs. One object per tintable part, so each MeshPart can take
# its own Color in Roblox (coloured boot / collar, metal pin / nut, dark hole).
#   PlugBoot  : coloured rubber boot, grip rings, strain relief (cable enters at +Z, pin at -Z)
#   PlugPin   : metal collar + pin + tip
#   JackMetal : washer + hex nut (panel side at Z=0, faces +Z)
#   JackCollar: coloured collar ring
#   JackHole  : dark hole disk
#   CableSeg  : 12-sided smooth tube along X, length 1, diameter 1 (scaled by Size in Roblox)
import bpy, bmesh, math, os, json
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)


def cyl(name, r, h, z0, sides=16, r2=None, axis="z"):
    """cylinder from z0 to z0+h (radius r at the bottom, r2 at the top)"""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=sides,
                          radius1=r, radius2=r if r2 is None else r2, depth=h)
    bmesh.ops.translate(bm, verts=bm.verts, vec=Vector((0, 0, z0 + h / 2)))
    if axis == "x":
        bmesh.ops.rotate(bm, verts=bm.verts, cent=Vector(), matrix=Matrix.Rotation(math.pi / 2, 3, "Y"))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    return ob


def join(name, obs, smooth=False):
    for o in bpy.context.selected_objects:
        o.select_set(False)
    for o in obs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    if len(obs) > 1:
        bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    ob.name = name
    ob.data.name = name
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.smooth = smooth
    bm.to_mesh(ob.data)
    bm.free()
    return ob


# ---------------- plug (total ~0.42 tall)
boot = [
    cyl("relief", 0.034, 0.09, 0.30, 12, r2=0.026),        # strain relief, tapers into the cable
    cyl("relief_base", 0.05, 0.03, 0.27, 16, r2=0.036),
    cyl("body", 0.07, 0.19, 0.08, 16),                      # boot
    cyl("bottom_lip", 0.078, 0.025, 0.06, 16),               # lip above the metal
]
for i in range(3):                                           # grip rings
    boot.append(cyl("grip%d" % i, 0.078, 0.018, 0.15 + i * 0.04, 16))
plug_boot = join("PlugBoot", boot)

pin = [
    cyl("collar", 0.05, 0.035, 0.025, 16),
    cyl("pin", 0.022, 0.09, -0.065, 12),
    cyl("tip", 0.024, 0.03, -0.095, 12, r2=0.008),
    cyl("pin_ring", 0.028, 0.012, -0.03, 12),                # banana-plug spring band
]
plug_pin = join("PlugPin", pin)

# ---------------- jack (sits on the panel, faces +Z)
jack_metal = join("JackMetal", [
    cyl("washer", 0.16, 0.018, 0.0, 20),
    cyl("nut", 0.135, 0.05, 0.018, 6),                       # hex nut
])
jack_collar = join("JackCollar", [
    cyl("collar", 0.105, 0.07, 0.068, 20),
    cyl("collar_top", 0.095, 0.02, 0.138, 20, r2=0.08),      # bevelled top edge
])
jack_hole = join("JackHole", [cyl("hole", 0.045, 0.01, 0.155, 12)])

# ---------------- cable segment
cable = cyl("CableSeg", 0.5, 1.0, -0.5, 12, axis="x")
cable = join("CableSeg", [cable], smooth=True)

# space them out so the import is readable; positions are reset in Studio
for i, ob in enumerate([plug_boot, plug_pin, jack_metal, jack_collar, jack_hole, cable]):
    ob.location.x += i * 1.5

report = {}
for ob in bpy.context.scene.objects:
    report[ob.name] = {"tris": sum(len(p.vertices) - 2 for p in ob.data.polygons),
                       "dims": [round(d, 3) for d in ob.dimensions]}
json.dump(report, open(os.path.join(HERE, "build_report.json"), "w"), indent=1)
print("REPORT", json.dumps(report))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "wirekit.blend"))
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "wirekit.glb"), export_format="GLB", export_apply=True)
print("DONE")

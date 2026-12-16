# Gate render for build_town_buildings.py: building TAG front + side ortho on magenta, coloured by group (sheet colours).
# Run: blender -b --factory-startup --python render_gate.py -- B05
import bpy, sys, os, math
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
TAG = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "B05"
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "gate", "GateBuilding.glb") if TAG == "B90" else os.path.join(HERE, "TownBuildings.glb"))
COL = {"Plaster": "#9E9789", "Stone": "#D6C9B6", "Metal": "#2E3133", "Glass": "#3A454B", "Awning": "#2F6247", "Roof": "#6E6A64"}
def lin(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c] + [1]
mats = {}
for g, h in COL.items():
    m = bpy.data.materials.new(g); m.use_nodes = True
    bs = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bs.inputs["Base Color"].default_value = lin(h); bs.inputs["Roughness"].default_value = 0.8
    mats[g] = m
keep = []
for o in list(bpy.data.objects):
    if o.type == "MESH" and o.name.startswith(TAG + "_"):
        o.data.materials.clear(); o.data.materials.append(mats[o.name.split("_")[1]]); keep.append(o)
    elif o.type == "MESH": bpy.data.objects.remove(o)
lo = Vector((1e9,) * 3); hi = Vector((-1e9,) * 3)
for o in keep:
    for v in o.data.vertices:
        w = o.matrix_world @ v.co; lo = Vector(map(min, lo, w)); hi = Vector(map(max, hi, w))
c = (lo + hi) / 2; ext = hi - lo
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in [i.identifier for i in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE_NEXT"
sc.render.resolution_x, sc.render.resolution_y = 800, 1000
sc.world = bpy.data.worlds.new("w"); sc.world.use_nodes = True
bg = next(n for n in sc.world.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (0.55, 0.55, 0.58, 1); bg.inputs[1].default_value = 0.9
sc.render.film_transparent = True
sc.view_settings.view_transform = "Standard"
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun)
sun.rotation_euler = (math.radians(50), 0, math.radians(-30)); sun.data.energy = 3.0
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = max(ext.z, ext.x, ext.y) * 1.08
for view, loc, rot in (("front", (c.x, c.y - 200, c.z), (math.radians(90), 0, 0)), ("side", (c.x - 200, c.y, c.z), (math.radians(90), 0, math.radians(-90))), ("persp", None, None)):
    if view == "persp":
        cam.data.type = "PERSP"; cam.data.lens = 35
        d = max(ext) * 1.9
        cam.location = (c.x + d * 0.55, c.y - d * 0.8, c.z + d * 0.15)
        dirv = Vector(c) - cam.location; cam.rotation_euler = dirv.to_track_quat("-Z", "Y").to_euler()
    else:
        cam.location = loc; cam.rotation_euler = rot
    sc.render.filepath = os.path.join(HERE, "gate", "%s_%s.png" % (TAG, view))
    bpy.ops.render.render(write_still=True)
print("GATE done", TAG, tuple(round(x, 2) for x in ext))

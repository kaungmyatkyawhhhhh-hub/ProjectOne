# 3/4 + side checks of the installed stand (plinth glb + sign v3 glb), player-eye height, ~14 studs out.
import bpy, math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); tag = sys.argv[-1] if "--" in sys.argv else "before"
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, ("NorthStarSign_v4.glb" if tag != "before" else "NorthStarSign_v3.glb")))
sc = bpy.context.scene
signset = {o.name.split(".")[0] for o in sc.objects}
before = set(sc.objects)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "NorthStarStand.glb"))
for o in [o for o in sc.objects if o not in before]:
    if o.name.split(".")[0] in signset or o.name.split(".")[0] == "SignPosts": bpy.data.objects.remove(o, do_unlink=True)
names = sorted({o.name.split(".")[0] for o in sc.objects if o.type == "MESH"})
print("OBJ", names)
# the sign glb also holds nothing of the plinth; drop old sign parts from the stand glb if both carry them
seen = {}
for o in [o for o in sc.objects if o.type == "MESH"]:
    b = o.name.split(".")[0]
    if b in seen and b.startswith("Sign") or (b in ("StarCrest", "PineCorners", "Berries") and b in seen):
        pass
    seen.setdefault(b, []).append(o)
cols = {"navy": (0.03, 0.06, 0.14), "gold": (1, 0.72, 0.15), "green": (0.05, 0.3, 0.12), "red": (0.6, 0.02, 0.06), "snow": (0.9, 0.95, 1)}
def guess(n):
    n = n.lower()
    for k, c in (("trim", "gold"), ("gold", "gold"), ("post", "gold"), ("frame", "gold"), ("crest", "gold"), ("letter", "gold"), ("berr", "red"), ("red", "red"), ("pine", "green"), ("green", "green"), ("snow", "snow"), ("disc", "snow"), ("ring", "gold")):
        if k in n: return cols[c]
    return cols["navy"]
for o in sc.objects:
    if o.type != "MESH": continue
    m = bpy.data.materials.new(o.name); m.use_nodes = True; m.use_backface_culling = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); bsdf.inputs["Base Color"].default_value = (*guess(o.name), 1)
    o.data.materials.clear(); o.data.materials.append(m)
L = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN")); sc.collection.objects.link(L); L.rotation_euler = (0.9, 0.3, 0.6); L.data.energy = 3.5
world = bpy.data.worlds.new("w"); sc.world = world; world.use_nodes = True; world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.5, 0.48, 1)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 24
sc.render.resolution_x, sc.render.resolution_y = 900, 900
try: sc.render.engine = "BLENDER_EEVEE"
except TypeError: pass
import mathutils
# glTF import: Roblox/Blender front. The stand front faces -Y in Blender (sheet front). Eye height 5, look at z 6.
for name, ang in (("34L", -45), ("34R", 45), ("sideL", -90), ("sideR", 90), ("back34", 150)):
    a = math.radians(ang); d = 14
    cam.location = (math.sin(a) * d, -math.cos(a) * d, 5.0)
    direction = mathutils.Vector((0, 0, 6.5)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(HERE, "gate", f"q_{tag}_{name}.png"); bpy.ops.render.render(write_still=True)
print("done")

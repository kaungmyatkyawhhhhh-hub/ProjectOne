# gate renders of mesh/NorthStarClaw.glb: side (ortho, the sheet's view) and 3/4 (perspective), dark bg, emissive look
import bpy, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "mesh", "NorthStarClaw.glb"))
COL = {"crimson": ((0.35, 0.04, 0.07), 0.0), "gold": ((0.78, 0.59, 0.16), 0.0), "dkgold": ((0.42, 0.29, 0.07), 0.0),
       "white": ((1, 1, 1), 6.0), "rim": ((0.69, 0.48, 0.06), 1.5)}
BLADE = ((1.0, 0.83, 0.35), 2.5)
for o in bpy.context.scene.objects:
    if o.type != "MESH": continue
    key = o.name.split("_")[-1].split(".")[0]
    c, e = BLADE if o.name.startswith("NSC_Blade") else COL.get(key, ((1, 0, 1), 0))
    m = bpy.data.materials.new(o.name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*c, 1)
    b.inputs["Emission"].default_value = (*c, 1); b.inputs["Emission Strength"].default_value = e
    b.inputs["Roughness"].default_value = 0.6
    o.data.materials.clear(); o.data.materials.append(m)
sc = bpy.context.scene
try: sc.render.engine = "BLENDER_EEVEE"
except TypeError: pass
sc.eevee.use_bloom = True; sc.eevee.bloom_intensity = 0.04
sc.render.resolution_x, sc.render.resolution_y = 1400, 800
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.08, 0.09, 0.12, 1)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun)
sun.rotation_euler = (math.radians(50), math.radians(20), math.radians(30)); sun.data.energy = 3
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
# glb Y-up imports as Blender Z-up: claw in X/Z plane, thickness on Y
cx, cz = 1.95, 0.0
for name, loc, rot, ortho in [("side", (cx, -10, cz), (math.radians(90), 0, 0), True),
                              ("q34", (cx + 3.2, -5.2, 1.8), (math.radians(75), 0, math.radians(32)), False),
                              ("tip", (3.9, -2.2, -0.7), (math.radians(88), 0, math.radians(8)), False)]:
    cam.location = loc; cam.rotation_euler = rot
    cam.data.type = "ORTHO" if ortho else "PERSP"; cam.data.ortho_scale = 5.2; cam.data.lens = 40
    sc.render.filepath = os.path.join(HERE, "gate", f"r_{name}.png"); bpy.ops.render.render(write_still=True)

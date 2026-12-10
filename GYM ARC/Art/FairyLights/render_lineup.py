# Renders FairyBulb.glb in the four sheet colours side by side (gate/lineup.png) for the sheet-vs-render review.
# Run: blender --background --factory-startup --python render_lineup.py -- <dir>
import bpy, os, sys, math
from mathutils import Vector
D = sys.argv[sys.argv.index("--") + 1]
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
COL = {"Red": (0.9, 0.05, 0.04), "Green": (0.03, 0.62, 0.18), "Gold": (1.0, 0.62, 0.08), "White": (1.0, 0.9, 0.7)}
def mat(name, col, emit, rough=0.2, alpha=1.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = rough
    b.inputs["Emission"].default_value = (*col, 1); b.inputs["Emission Strength"].default_value = emit
    if alpha < 1:
        b.inputs["Alpha"].default_value = alpha; m.blend_method = "BLEND"
    return m
gold = mat("gold", (0.8, 0.58, 0.22), 0.0, 0.35)
gold.node_tree.nodes["Principled BSDF"].inputs["Metallic"].default_value = 0.9
for k, (name, col) in enumerate(COL.items()):
    bpy.ops.import_scene.gltf(filepath=os.path.join(D, "FairyBulb.glb"))
    for o in bpy.context.selected_objects:
        o.location.x += (k - 1.5) * 1.5
        if o.type != "MESH": continue
        o.data.materials.clear()
        if o.name.startswith("Shell"): o.data.materials.append(mat("g" + name, tuple(c * 0.75 for c in col), 0.35, 0.08, 0.78))
        elif o.name.startswith("Core"): o.data.materials.append(mat("c" + name, tuple(min(1, c * 0.7 + 0.3) for c in col), 5.0))
        else: o.data.materials.append(gold)
sc.view_settings.view_transform = "Standard"; sc.render.engine = "BLENDER_EEVEE"; sc.eevee.use_bloom = True; sc.eevee.bloom_intensity = 0.08
sc.world = bpy.data.worlds.new("w"); sc.world.use_nodes = True
sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.8, 0.0, 0.8, 1); sc.world.node_tree.nodes["Background"].inputs[1].default_value = 0.35
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun); sun.rotation_euler = (0.7, 0.2, 0.6); sun.data.energy = 3
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 6.9; cam.location = (0, -10, 0.0); cam.rotation_euler = (math.pi / 2, 0, 0)
sc.render.resolution_x, sc.render.resolution_y = 1248, 420
sc.render.filepath = os.path.join(D, "gate", "lineup.png"); bpy.ops.render.render(write_still=True)
print("done")

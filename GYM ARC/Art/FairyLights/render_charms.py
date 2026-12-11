# Renders each bulb alone on a transparent background (card/bulb_<Colour>.png, 300x300) at a slight tilt, for the
# Saturday card + aura icon composite (compose_card.py). Run: blender --background --factory-startup --python render_charms.py -- <dir>
import bpy, os, sys, math
D = sys.argv[sys.argv.index("--") + 1]
D = sys.argv[sys.argv.index("--") + 1]
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
COL = {"Red": (0.9, 0.05, 0.04), "Green": (0.03, 0.62, 0.18), "Gold": (1.0, 0.62, 0.08), "White": (1.0, 0.9, 0.7)}
def mat(name, col, emit, rough=0.2, alpha=1.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = rough
    b.inputs["Emission"].default_value = (*col, 1); b.inputs["Emission Strength"].default_value = emit
    if alpha < 1: b.inputs["Alpha"].default_value = alpha; m.blend_method = "BLEND"
    return m
gold = mat("gold", (0.8, 0.58, 0.22), 0.0, 0.35)
next(n for n in gold.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Metallic"].default_value = 0.9
sc.view_settings.view_transform = "Standard"; sc.render.engine = "BLENDER_EEVEE"; sc.eevee.use_bloom = True; sc.eevee.bloom_intensity = 0.05
sc.render.film_transparent = True
sc.world = bpy.data.worlds.new("w"); sc.world.use_nodes = True
sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.3, 0.2, 0.12, 1); sc.world.node_tree.nodes["Background"].inputs[1].default_value = 0.4
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun); sun.rotation_euler = (0.7, 0.2, 0.6); sun.data.energy = 3
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 2.6; cam.location = (0, -10, 0.15); cam.rotation_euler = (math.pi / 2, 0, 0)
sc.render.resolution_x = sc.render.resolution_y = 300
for name, col in COL.items():
    for o in list(bpy.data.objects):
        if o.type == "MESH" or o.type == "EMPTY": bpy.data.objects.remove(o, do_unlink=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(D, "FairyBulb.glb"))
    for o in bpy.context.selected_objects:
        if o.parent is None: o.rotation_euler = (math.radians(90), math.radians(-18), 0)  # gltf root keeps its y-up fix on X
        if o.type != "MESH": continue
        o.data.materials.clear()
        if o.name.startswith("Shell"): o.data.materials.append(mat("g" + name, tuple(c * 0.75 for c in col), 0.35, 0.08, 0.78))
        elif o.name.startswith("Core"): o.data.materials.append(mat("c" + name, tuple(min(1, c * 0.7 + 0.3) for c in col), 5.0))
        else: o.data.materials.append(gold)
    sc.render.filepath = os.path.join(D, "card", f"bulb_{name}.png"); bpy.ops.render.render(write_still=True)
print("done")

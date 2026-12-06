import bpy, math, os, sys
from mathutils import Vector
OUT = sys.argv[sys.argv.index("--") + 1]
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, "FrostScarf.glb"))
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE"
for ob in sc.objects:
    if ob.type != "MESH": continue
    for m in ob.data.materials:
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        b.inputs["Roughness"].default_value = 0.8
        if ob.name.startswith("PinRim"):
            b.inputs["Metallic"].default_value = 0.6; b.inputs["Roughness"].default_value = 0.3
        if ob.name.startswith("PinGem"):
            b.inputs["Emission"].default_value = (0.6, 0.9, 1, 1); b.inputs["Emission Strength"].default_value = 1.2
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.75, 0.8, 0.9, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.7
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); sc.collection.objects.link(sun); sun.data.energy = 3.5
sun.rotation_euler = (math.radians(40), 0, math.radians(30))
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 58
sc.render.film_transparent = True
sc.render.resolution_x = 768; sc.render.resolution_y = 768
sc.view_settings.view_transform = "Standard"
cam.location = Vector((1.3, 4.4, 1.3)); d = Vector((0, 0.3, -0.42)) - cam.location
cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
sc.render.filepath = os.path.join(OUT, "gate", "card.png"); bpy.ops.render.render(write_still=True)

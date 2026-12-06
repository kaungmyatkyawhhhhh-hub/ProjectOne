import bpy, math, os, sys
from mathutils import Vector
OUT = sys.argv[sys.argv.index("--") + 1]
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, "BlizzardCrown.glb"))
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE"
sc.eevee.use_bloom = True
for ob in sc.objects:
    if ob.type != "MESH": continue
    m = ob.active_material
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    if ob.name.startswith("Band") or "Bezel" in ob.name or "Rings" in ob.name:
        b.inputs["Metallic"].default_value = 0.55; b.inputs["Roughness"].default_value = 0.35
    if ob.name.startswith("Cores"):
        b.inputs["Emission"].default_value = (0.29, 0.66, 0.91, 1); b.inputs["Emission Strength"].default_value = 2.4
    if ob.name.startswith("Spikes"):
        b.inputs["Roughness"].default_value = 0.1; b.inputs["Alpha"].default_value = 0.5; b.inputs["Base Color"].default_value = (0.55, 0.85, 1.0, 1); m.blend_method = "BLEND"
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.62, 0.75, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 1.0
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); sc.collection.objects.link(sun); sun.data.energy = 4
sun.rotation_euler = (math.radians(45), 0, math.radians(150))
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 58
sc.render.resolution_x = 900; sc.render.resolution_y = 900
sc.render.film_transparent = True
sc.render.resolution_x = 768; sc.render.resolution_y = 768
sc.view_settings.view_transform = "Standard"
for name, pos in (("card", (1.7, 3.5, 1.15)),):
    # glTF import: Blender +Y front became -Y? look at the centre from pos
    cam.location = Vector(pos); d = Vector((0, 0, 0.42)) - cam.location
    cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(OUT, "gate", name + ".png"); bpy.ops.render.render(write_still=True)

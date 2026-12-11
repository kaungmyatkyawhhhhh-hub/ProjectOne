# Blizzard Board item card (blizzardboard_card.png, 512, transparent): the board alone (no harness), its top toward the
# camera, the same clean look as Art/FrostScarf/frostscarf_card.png. Run: blender --background --factory-startup --python render_icon.py -- <dir>
import bpy, os, sys, math
from mathutils import Vector
D = sys.argv[sys.argv.index("--") + 1]
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
bpy.ops.import_scene.gltf(filepath=os.path.join(D, "BlizzardBoard.glb"))
COL = {"Board": (0.35, 0.65, 0.92), "Edge": (0.8, 0.85, 0.91), "Snowflake": (0.97, 0.99, 1.0), "Bindings": (0.09, 0.1, 0.13),
       "BindingStraps": (0.45, 0.78, 0.98), "Snow": (0.96, 0.98, 1.0), "Icicles": (0.72, 0.91, 1.0)}
for o in list(bpy.data.objects):
    if o.type != "MESH": continue
    key = next((k for k in COL if o.name.startswith(k)), None)
    if key is None or o.name.startswith("BindingStraps") and False: pass
    if o.name.startswith("Straps") or o.name.startswith("Buckles"): bpy.data.objects.remove(o, do_unlink=True); continue
    key = "BindingStraps" if o.name.startswith("BindingStraps") else key
    m = bpy.data.materials.new(o.name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*COL[key], 1); b.inputs["Roughness"].default_value = 0.4
    o.data.materials.clear(); o.data.materials.append(m)
sc.view_settings.view_transform = "Standard"; sc.render.engine = "BLENDER_EEVEE"; sc.render.film_transparent = True
sc.eevee.use_gtao = True
sc.world = bpy.data.worlds.new("w"); sc.world.use_nodes = True
sc.world.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1); sc.world.node_tree.nodes["Background"].inputs[1].default_value = 0.55
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun); sun.rotation_euler = (math.radians(-60), math.radians(20), math.radians(-20)); sun.data.energy = 2.2
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 3.25
# glTF import: the board's top faces +Y in Blender here (the import mirrors the build's -Y); look at it from the top side, a bit from below-left
tgt = Vector((0, -0.25, 0.0)); loc = tgt + Vector((2.0, -9, 2.2))
for o in bpy.data.objects:
    if o.type == "MESH":
        pass
cam.location = loc; cam.rotation_euler = (tgt - loc).to_track_quat("-Z", "Y").to_euler()
sc.render.resolution_x = sc.render.resolution_y = 512
sc.render.filepath = os.path.join(D, "blizzardboard_card.png"); bpy.ops.render.render(write_still=True)
print("done")

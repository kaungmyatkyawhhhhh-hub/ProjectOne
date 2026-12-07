"""LIFT FX v4 look check: each piece shaded (EEVEE, set colour, flat facets) at a 3/4 angle, next to its sheet panel.
blender -b --factory-startup --python look_v4.py  -> gate/v4/look_<set>.png"""
import bpy, os, math
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
COL = {"Frost": "7FC6F0", "Inferno": "FF6A1A", "Thunder": "7FE6FF", "Galaxy": "A77BFF", "Gold": "FFC94D"}
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "mesh", "LiftFXSets_v4.glb"))
scn = bpy.context.scene
scn.render.engine = "BLENDER_EEVEE"
scn.render.resolution_x = scn.render.resolution_y = 300
scn.world = bpy.data.worlds.new("w"); scn.world.color = (0.08, 0.08, 0.1)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 4
sun.rotation_euler = (math.radians(50), 0, math.radians(30)); scn.collection.objects.link(sun)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 3.4
meshes = [o for o in scn.objects if o.type == "MESH"]
for o in meshes:
    h = COL[o.name.split("_")[0]]
    m = bpy.data.materials.new(o.name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)) + (1,)
    b.inputs["Roughness"].default_value = 0.5
    o.data.materials.clear(); o.data.materials.append(m)
for o in meshes:
    for p in meshes: p.hide_render = p != o
    c = sum((o.matrix_world @ Vector(v) for v in o.bound_box), Vector()) / 8
    cam.location = c + Vector((4, -4, 2.2)); cam.rotation_euler = (Vector((0, 0, 0)) - Vector((4, -4, 2.2))).to_track_quat("-Z", "Y").to_euler()
    scn.render.filepath = os.path.join(HERE, "gate", "v4", f"look_{o.name}.png")
    bpy.ops.render.render(write_still=True)

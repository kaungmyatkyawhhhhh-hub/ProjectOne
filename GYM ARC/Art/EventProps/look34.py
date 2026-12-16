# look34.py: one studio-lit 3/4 view of the three props side by side (review image)
import bpy, math
from mathutils import Vector
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"
sc.display.shading.color_type = "OBJECT"
sc.display.shading.show_cavity = True
sc.display.shading.show_shadows = True
sc.render.resolution_x, sc.render.resolution_y = 1200, 600
cols = {"Tire": (0.03, 0.03, 0.035, 1), "AtlasStone": (0.27, 0.28, 0.29, 1), "AtlasChalk": (0.85, 0.86, 0.88, 1),
        "PlatformBase": (0.37, 0.37, 0.38, 1), "PlatformMat": (0.02, 0.02, 0.025, 1)}
for o in sc.objects:
    if o.name in cols: o.color = cols[o.name]
sc.objects["Tire"].location = (-5, 0, 1.5)
for n in ("AtlasStone", "AtlasChalk"): sc.objects[n].location = (2.2, 0, 1.7 + 1.1)
for n in ("PlatformBase", "PlatformMat"): sc.objects[n].location = (2.2, 0, 0)
cam_d = bpy.data.cameras.new("C"); cam = bpy.data.objects.new("C", cam_d); sc.collection.objects.link(cam); sc.camera = cam
cam_d.lens = 50
cam.location = (-1.2, -17, 9)
cam.rotation_euler = (math.radians(62), 0, 0)
sc.render.filepath = r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\EventProps\gate\review_34.png"
bpy.ops.render.render(write_still=True)

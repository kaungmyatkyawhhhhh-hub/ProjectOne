# Render tester.blend ortho at the sheet's pixel scale on magenta: front and right side.
# blender -b tester.blend -P render_gate.py
import bpy, math, os
from mathutils import Vector

HERE = os.path.dirname(bpy.data.filepath)
scene = bpy.context.scene
for n in ("KitRef", "KitRefX"):
    if n in bpy.data.objects:
        bpy.data.objects[n].hide_render = True
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.light = "STUDIO"
scene.display.shading.color_type = "MATERIAL"
scene.display.shading.show_shadows = False
scene.display.shading.show_cavity = False
scene.render.resolution_x, scene.render.resolution_y = 1248, 832
scene.render.film_transparent = False
scene.world = bpy.data.worlds.new("w") if not scene.world else scene.world
scene.display.shading.background_type = "VIEWPORT"
scene.display.shading.background_color = (1, 0, 1)
scene.view_settings.view_transform = "Standard"

cam_data = bpy.data.cameras.new("cam")
cam_data.type = "ORTHO"
cam = bpy.data.objects.new("cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam

# front: sheet px -> Roblox X = (px-625)*s, Y = (399-py)*s
s = 4.2 / 510
cam_data.ortho_scale = 1248 * s
cx, cy = (624 - 625) * s, (399 - 416) * s
cam.location = Vector((cx, -20, cy))
cam.rotation_euler = (math.radians(90), 0, 0)
scene.render.filepath = os.path.join(HERE, "gate", "render_front.png")
bpy.ops.render.render(write_still=True)

# right side: Z(px) = 1.0 - (px-884)*s2, Y = (771-py)*s2
s2 = 2.32 / 266
cam_data.ortho_scale = 1248 * s2
z = 1.0 - (624 - 884) * s2
y = (771 - 416) * s2
cam.location = Vector((20, -z, y))
cam.rotation_euler = (math.radians(90), 0, math.radians(90))
scene.render.filepath = os.path.join(HERE, "gate", "render_side.png")
bpy.ops.render.render(write_still=True)

# 3/4 look (for the eye)
cam_data.ortho_scale = 7.5
cam.location = Vector((9, -12, 7))
d = Vector((0, 0, 1.1)) - cam.location
cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
scene.render.filepath = os.path.join(HERE, "gate", "render_34.png")
bpy.ops.render.render(write_still=True)
print("RENDERED")

# render_gate.py: headless renders of the built props for the gate (blender -b -P build_event_props.py -P render_gate.py)
# Ortho, flat white objects on black, the same views as sheet_gemini.png: tire TOP (axis toward camera), tire SIDE (tread
# facing, standing), stone FRONT, platform FRONT. gate.py compares silhouettes with the sheet.
import bpy, os, math
from mathutils import Vector
HERE = r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\EventProps"
OUT = os.path.join(HERE, "gate")
os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "FLAT"
sc.display.shading.color_type = "SINGLE"
sc.display.shading.single_color = (1, 1, 1)
sc.world = sc.world or bpy.data.worlds.new("W")
sc.display.shading.background_type = "VIEWPORT" if hasattr(sc.display.shading, "background_type") else None
sc.render.film_transparent = True
sc.render.resolution_x = sc.render.resolution_y = 512
cam_data = bpy.data.cameras.new("GateCam")
cam_data.type = "ORTHO"
cam = bpy.data.objects.new("GateCam", cam_data)
sc.collection.objects.link(cam)
sc.camera = cam


def shot(names, direction, up, file, pad=1.06):
    for o in sc.objects:
        if o.type == "MESH":
            o.hide_render = o.name not in names
    pts = [o.matrix_world @ Vector(c) for o in sc.objects if o.name in names for c in o.bound_box]
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    centre = (mn + mx) / 2
    size = (mx - mn).length
    d = Vector(direction).normalized()
    cam.location = centre + d * size * 3
    cam.rotation_mode = "QUATERNION"
    cam.rotation_quaternion = (-d).to_track_quat("-Z", up)
    # ortho scale = the larger extent across the view
    right = (-d).cross(Vector((0, 0, 1)) if up == "Y" else Vector((0, 1, 0)))
    ext = max((mx - mn).x, (mx - mn).y, (mx - mn).z)
    cam_data.ortho_scale = ext * pad
    sc.render.filepath = os.path.join(OUT, file)
    bpy.ops.render.render(write_still=True)


shot(["Tire"], (0, 0, 1), "Y", "tire_top.png")
shot(["Tire"], (1, 0, 0), "Y", "tire_side.png")
shot(["AtlasStone", "AtlasChalk"], (0, -1, 0), "Y", "stone_front.png")
shot(["PlatformBase", "PlatformMat"], (0, -1, 0.0), "Y", "platform_front.png")
print("gate renders done")

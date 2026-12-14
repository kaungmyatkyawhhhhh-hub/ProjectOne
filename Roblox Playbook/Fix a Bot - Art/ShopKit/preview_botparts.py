import bpy, os, math, sys
HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.open_mainfile(filepath=os.path.join(HERE, "botparts.blend"))
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "TEXTURE"
sc.display.shading.show_shadows = False
sc.render.resolution_x, sc.render.resolution_y = 420, 420
sc.world = bpy.data.worlds.new("w"); sc.world.color = (1, 0, 1)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"
obs = [o for o in sc.objects if o.type == "MESH"]
views = {"RightWheel": [(1, -0.35, 0.3)], "LeftWheel": [(-1, -0.35, 0.3)], "SpentBattery": [(-1, -0.6, 0.6), (0.6, 0.8, 0.7)],
         "ServiceHatch": [(-1, -0.3, 0.3)], "Carriage": [(0.4, -1, 0.8)]}
for o in obs: o.hide_render = True
for o in obs:
    o.hide_render = False
    o.location = (0, 0, 0)
    for k, d in enumerate(views[o.name]):
        dim = max(o.dimensions)
        cam.data.ortho_scale = dim * 1.25
        v = [d[0], -d[2] * 0, 0]
        # blender coords from roblox dir (x, y_up, z): (x, -z, y)
        bd = (d[0], -d[2], d[1]); n = math.sqrt(sum(c * c for c in bd)); bd = [c / n * 10 for c in bd]
        cam.location = bd
        import mathutils
        cam.rotation_euler = (mathutils.Vector(bd) * -1).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(HERE, "gate", "prev_%s_%d.png" % (o.name, k))
        bpy.ops.render.render(write_still=True)
    o.hide_render = True

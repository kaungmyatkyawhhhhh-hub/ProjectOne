import bpy, sys, os, math
argv = sys.argv[sys.argv.index("--") + 1:]
objs, tex, out = argv[0].split(";"), argv[1], argv[2]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE"
sc.render.resolution_x, sc.render.resolution_y = 1200, 600
mat = bpy.data.materials.new("chk"); mat.use_nodes = True
nt = mat.node_tree; bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
ti = nt.nodes.new("ShaderNodeTexImage"); ti.image = bpy.data.images.load(tex)
nt.links.new(ti.outputs["Color"], bsdf.inputs["Base Color"])
x = 0
for p in objs:
    bpy.ops.import_scene.obj(filepath=p, axis_forward="-Z", axis_up="Y")
    for o in bpy.context.selected_objects:
        o.data.materials.clear(); o.data.materials.append(mat)
        o.location.x = x; x += 1.3
w = bpy.data.worlds.new("w"); sc.world = w; w.color = (0.6, 0.6, 0.6)
L = bpy.data.lights.new("sun", "SUN"); L.energy = 3; lo = bpy.data.objects.new("sun", L); sc.collection.objects.link(lo); lo.rotation_euler = (0.8, 0.2, 0.5)
cam = bpy.data.cameras.new("c"); cam.type = "ORTHO"; cam.ortho_scale = max(1.4 * len(objs), 1.5)
co = bpy.data.objects.new("c", cam); sc.collection.objects.link(co); sc.camera = co
views = {"front": ((0, -5, 0), (math.pi/2, 0, 0)), "back": ((0, 5, 0), (math.pi/2, 0, math.pi)), "inner": ((-5, 0, 0), (math.pi/2, 0, -math.pi/2))}
cx = (x - 1.3) / 2
for nm, (loc, rot) in views.items():
    co.location = (cx + loc[0], loc[1], loc[2]); co.rotation_euler = rot
    sc.render.filepath = out + "_" + nm + ".png"; bpy.ops.render.render(write_still=True)

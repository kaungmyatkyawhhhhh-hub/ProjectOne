# Ortho renders of one collection on flat magenta, for side-by-side checks against the Gemini sheet.
# Set COLL_NAME, OUT (folder), SCALE (ortho scale), VIEWS before exec. Front = Blender -Y.
import bpy, math, os
from mathutils import Vector
scn = bpy.data.scenes["GYM ARC"]; bpy.context.window.scene = scn
for o in list(scn.collection.objects):
    if o.name.startswith("RV_"): bpy.data.objects.remove(o, do_unlink=True)
# only the wanted collection renders
for c in scn.collection.children:
    c.hide_render = (c.name != COLL_NAME)
w = scn.world or bpy.data.worlds.new("RV_World"); scn.world = w; w.use_nodes = True
nt = w.node_tree
for n in list(nt.nodes): nt.nodes.remove(n)
# camera rays see flat magenta, lighting gets a neutral grey (no magenta tint on the model)
outn = nt.nodes.new("ShaderNodeOutputWorld"); mix = nt.nodes.new("ShaderNodeMixShader"); lp = nt.nodes.new("ShaderNodeLightPath")
b1 = nt.nodes.new("ShaderNodeBackground"); b1.inputs[0].default_value = (0.5, 0.5, 0.55, 1); b1.inputs[1].default_value = 0.45
b2 = nt.nodes.new("ShaderNodeBackground"); b2.inputs[0].default_value = (1, 0, 1, 1); b2.inputs[1].default_value = 1.0
nt.links.new(lp.outputs["Is Camera Ray"], mix.inputs[0]); nt.links.new(b1.outputs[0], mix.inputs[1]); nt.links.new(b2.outputs[0], mix.inputs[2])
nt.links.new(mix.outputs[0], outn.inputs[0])
try: scn.render.engine = "BLENDER_EEVEE_NEXT"
except TypeError:
    try: scn.render.engine = "BLENDER_EEVEE"
    except TypeError: pass
scn.render.resolution_x, scn.render.resolution_y = 800, 560
scn.render.film_transparent = False
scn.view_settings.view_transform = "Standard"
sun = bpy.data.objects.new("RV_Sun", bpy.data.lights.new("RV_Sun", "SUN")); scn.collection.objects.link(sun)
sun.data.energy = 3.2; sun.rotation_euler = (math.radians(50), math.radians(10), math.radians(-35))
fill = bpy.data.objects.new("RV_Fill", bpy.data.lights.new("RV_Fill", "SUN")); scn.collection.objects.link(fill)
fill.data.energy = 1.2; fill.rotation_euler = (math.radians(70), 0, math.radians(150))
cam = bpy.data.objects.new("RV_Cam", bpy.data.cameras.new("RV_Cam")); scn.collection.objects.link(cam)
cam.data.type = "ORTHO"; cam.data.ortho_scale = SCALE; scn.camera = cam
DIRS = {"front": Vector((0, -1, 0)), "side": Vector((-1, 0, 0)), "top": Vector((0, 0, 1)),
        "three_quarter": Vector((-0.7, -1, 0.45)), "back": Vector((0, 1, 0))}
os.makedirs(OUT, exist_ok=True)
target = Vector(CENTER) if "CENTER" in globals() else Vector((0, 0, 0))
for v in VIEWS:
    d = DIRS[v].normalized(); cam.location = target + d * 10
    up = Vector((0, 1, 0)) if v == "top" else Vector((0, 0, 1))  # top view: front at the bottom
    z = (cam.location - target).normalized(); x = up.cross(z).normalized(); y = z.cross(x)
    from mathutils import Matrix
    cam.matrix_world = Matrix(((x.x, y.x, z.x, cam.location.x), (x.y, y.y, z.y, cam.location.y), (x.z, y.z, z.z, cam.location.z), (0, 0, 0, 1)))
    scn.render.filepath = os.path.join(OUT, v + ".png")
    bpy.ops.render.render(write_still=True, scene=scn.name)
for c in scn.collection.children: c.hide_render = False
print("rendered", VIEWS, "to", OUT)

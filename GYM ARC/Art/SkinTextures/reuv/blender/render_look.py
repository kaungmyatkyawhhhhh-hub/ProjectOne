"""Headless Blender 3.6: render re-UV'd meshes with a look's PBR maps (color, normal OpenGL, roughness) under a
studio light, 3 angles. args: obj1;obj2 color normal rough out tint_hex"""
import bpy, sys, math
a = sys.argv[sys.argv.index("--") + 1:]
objs, col, nor, rou, out, tint = a[0].split(";"), a[1], a[2], a[3], a[4], a[5]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene; sc.render.engine = "BLENDER_EEVEE"; sc.render.resolution_x, sc.render.resolution_y = 1400, 700
sc.view_settings.view_transform = "Standard"
mat = bpy.data.materials.new("look"); mat.use_nodes = True; nt = mat.node_tree
b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
def img(p, non_color):
    t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(p)
    if non_color: t.image.colorspace_settings.name = "Non-Color"
    return t
c = img(col, False); n = img(nor, True); r = img(rou, True)
mix = nt.nodes.new("ShaderNodeMixRGB"); mix.blend_type = "MULTIPLY"; mix.inputs[0].default_value = 1
tc = tuple(int(tint[i:i+2], 16) / 255 for i in (0, 2, 4))
mix.inputs[2].default_value = (tc[0] ** 2.2, tc[1] ** 2.2, tc[2] ** 2.2, 1)
nt.links.new(c.outputs[0], mix.inputs[1]); nt.links.new(mix.outputs[0], b.inputs["Base Color"])
nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(n.outputs[0], nm.inputs["Color"]); nt.links.new(nm.outputs[0], b.inputs["Normal"])
nt.links.new(r.outputs[0], b.inputs["Roughness"])
x = 0
for p in objs:
    bpy.ops.import_scene.obj(filepath=p, axis_forward="-Z", axis_up="Y")
    for o in bpy.context.selected_objects:
        o.data.materials.clear(); o.data.materials.append(mat); o.location.x = x
        bpy.context.view_layer.objects.active = o; bpy.ops.object.shade_smooth()
    x += 1.3
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.05, 0.07, 0.12, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 1.0
for nm_, rot, e in [("key", (0.9, 0.3, -0.6), 4), ("rim", (1.2, 0, 2.6), 3)]:
    L = bpy.data.lights.new(nm_, "SUN"); L.energy = e; lo = bpy.data.objects.new(nm_, L); sc.collection.objects.link(lo); lo.rotation_euler = rot
cam = bpy.data.cameras.new("c"); cam.type = "ORTHO"; cam.ortho_scale = max(1.35 * len(objs), 1.5)
co = bpy.data.objects.new("c", cam); sc.collection.objects.link(co); sc.camera = co
cx = (x - 1.3) / 2
for nmv, (loc, rot) in {"front": ((0, -5, 0.3), (math.pi/2 - 0.06, 0, 0)), "side": ((5, -2, 0.3), (math.pi/2 - 0.06, 0, 1.19))}.items():
    co.location = (cx + loc[0], loc[1], loc[2]); co.rotation_euler = rot
    sc.render.filepath = out + "_" + nmv + ".png"; bpy.ops.render.render(write_still=True)

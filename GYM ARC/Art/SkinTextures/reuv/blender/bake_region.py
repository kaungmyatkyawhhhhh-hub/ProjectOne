"""Headless Blender 3.6: bake AO and curvature (pointiness) of one re-UV'd mesh into a 1024 atlas image.
args: obj_path out_prefix [samples]"""
import bpy, sys
argv = sys.argv[sys.argv.index("--") + 1:]
src, out = argv[0], argv[1]; samples = int(argv[2]) if len(argv) > 2 else 64
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = samples; sc.cycles.device = "CPU"
bpy.ops.import_scene.obj(filepath=src, axis_forward="-Z", axis_up="Y")
o = bpy.context.selected_objects[0]; bpy.context.view_layer.objects.active = o
bpy.ops.object.shade_smooth()
mat = bpy.data.materials.new("bake"); mat.use_nodes = True; o.data.materials.clear(); o.data.materials.append(mat)
nt = mat.node_tree
def bake_to(name, kind, setup=None):
    img = bpy.data.images.new(name, 1024, 1024, alpha=False, float_buffer=True)
    for n in list(nt.nodes):
        if n.type == "TEX_IMAGE": nt.nodes.remove(n)
    ti = nt.nodes.new("ShaderNodeTexImage"); ti.image = img; nt.nodes.active = ti; ti.select = True
    if setup: setup()
    sc.render.bake.margin = 12
    bpy.ops.object.bake(type=kind)
    img.filepath_raw = out + "_" + name + ".exr"; img.file_format = "OPEN_EXR"; img.save()
    print("baked", name)
# AO (distance relative to the mesh size)
w = bpy.data.worlds.new("w"); sc.world = w
sc.world.light_settings.distance = 0.25
bake_to("ao", "AO")
# curvature: pointiness -> emission
def curv():
    out = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
    for n in list(nt.nodes):
        if n.type == "BSDF_PRINCIPLED": nt.nodes.remove(n)
    geo = nt.nodes.new("ShaderNodeNewGeometry"); em = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(geo.outputs["Pointiness"], em.inputs["Color"]); nt.links.new(em.outputs[0], out.inputs[0])
bake_to("curv", "EMIT", curv)

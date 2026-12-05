import bpy, sys, os, math
argv = sys.argv[sys.argv.index("--") + 1:]
D = argv[0]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine = "CYCLES"; sc.cycles.samples = 64; sc.cycles.use_denoising = True
sc.render.resolution_x, sc.render.resolution_y = 1200, 600
sc.view_settings.view_transform = "Filmic"; sc.view_settings.look = "High Contrast"
def lin(h):
    h = h.lstrip("#"); c = [int(h[i:i+2], 16)/255 for i in (0, 2, 4)]
    return [((x+0.055)/1.055)**2.4 if x > 0.04045 else x/12.92 for x in c] + [1]
def place(fbx, kind, colhex, loc, size):
    bpy.ops.import_scene.fbx(filepath=os.path.join(D, "mesh", fbx))
    ob = bpy.context.selected_objects[0]
    bpy.context.view_layer.objects.active = ob; bpy.ops.object.transform_apply(location=False, rotation=True, scale=True); ob.dimensions = (size[0], size[1], size[1]); ob.location = loc; print("DIM", ob.dimensions)
    m = bpy.data.materials.new(kind); m.use_nodes = True; nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    def tex(name, non_color):
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(D, "tex", name))
        if non_color: t.image.colorspace_settings.name = "Non-Color"
        return t
    c = tex(kind + "_color.png", False)
    mix = nt.nodes.new("ShaderNodeMixRGB"); mix.inputs[1].default_value = lin(colhex)
    nt.links.new(c.outputs["Alpha"], mix.inputs[0]); nt.links.new(c.outputs["Color"], mix.inputs[2])
    nt.links.new(mix.outputs[0], b.inputs["Base Color"])
    nt.links.new(tex(kind + "_rough.png", True).outputs[0], b.inputs["Roughness"])
    nt.links.new(tex(kind + "_metal.png", True).outputs[0], b.inputs["Metallic"])
    ob.data.materials.clear(); ob.data.materials.append(m)
# a real bar's worth: 45, 25, 10, 5 + a gold grip plate, sizes from PlateTiers.Sizes (thickness, diameter)
x = 0
for fbx, kind, colhex, t, d in [("GymArcPlate.fbx", "bumper", "#1F5FBF", 0.3, 2.3), ("GymArcPlate.fbx", "bumper", "#E8C21C", 0.22, 1.6),
                                ("GymArcPlate.fbx", "bumper", "#2E9E4F", 0.2, 1.3), ("GymArcPlate.fbx", "bumper", "#C9CDD3", 0.16, 0.95),
                                ("GymArcPlateGrip.fbx", "grip", "#E8A814", 0.3, 2.42)]:
    place(fbx, kind, colhex, (0, x, d / 2), (t, d)); x += d * 0.62 + 0.5
bpy.ops.object.camera_add(location=(7.5, 2.6, 2.4), rotation=(math.radians(80), 0, math.radians(96)))
cam = bpy.context.object; cam.data.lens = 40; sc.camera = cam
tgt = bpy.data.objects.new("T", None); sc.collection.objects.link(tgt); tgt.location = (0, 3.2, 0.9)
tr = cam.constraints.new("TRACK_TO"); tr.target = tgt; tr.track_axis = "TRACK_NEGATIVE_Z"; tr.up_axis = "UP_Y"
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.35, 0.38, 0.45, 1)
bpy.ops.object.light_add(type="AREA", location=(5, -2, 6)); l = bpy.context.object; l.data.size = 5; l.data.energy = 1500
bpy.ops.mesh.primitive_plane_add(size=40); 
sc.render.filepath = os.path.join(D, "mesh", "_preview.png")
bpy.ops.render.render(write_still=True)

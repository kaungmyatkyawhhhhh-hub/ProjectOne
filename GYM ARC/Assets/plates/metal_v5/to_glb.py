import bpy, os
here = os.path.dirname(os.path.abspath(__file__)) if "__file__" in dir() else os.getcwd()
here = r"C:/ObsidianOne/Claude+Obsidian/GYM ARC/Assets/plates/metal_v5"
bpy.ops.wm.read_factory_settings(use_empty=True)
for name in ("plate_inner.obj", "plate_outer.obj"):
    bpy.ops.wm.obj_import(filepath=os.path.join(here, name), forward_axis='Y', up_axis='Z')
for o in bpy.context.scene.objects:
    for p in o.data.polygons: p.use_smooth = False
    print(o.name, len(o.data.polygons), o.dimensions[:])
bpy.ops.export_scene.gltf(filepath=os.path.join(here, "plates_v5.glb"), export_format='GLB', use_selection=False)

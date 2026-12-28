"""Take the pictures out of finished car files, to check them before an upload:
blender -b --factory-startup --python tools/newcar/pics.py -- <id> <id> ...   -> build/new4/<id>/pics/*.png + mats.txt"""
import bpy, os, sys
R = os.path.abspath("."); 
for i in sys.argv[sys.argv.index("--") + 1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=f"{R}/imports/new_cars/{i}.fbx")
    out = f"{R}/build/new4/{i}/pics"; os.makedirs(out, exist_ok=True)
    for im in bpy.data.images:
        if im.size[0] < 8: continue
        im.pixels[0]; im.filepath_raw = f"{out}/{bpy.path.clean_name(im.name)}.png"; im.file_format = "PNG"; im.save()
    with open(f"{out}/mats.txt", "w") as f:
        for o in sorted(bpy.data.objects, key=lambda o: o.name):
            if o.type != "MESH": f.write(f"{o.type} {o.name} parent={o.parent and o.parent.name}\n"); continue
            t = sum(len(p.vertices) - 2 for p in o.data.polygons)
            for m in o.data.materials:
                b = m and m.node_tree and next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
                pic = [n.image.name for n in m.node_tree.nodes if n.type == "TEX_IMAGE" and n.image] if b else []
                f.write(f"{o.name} tris={t} mat={m and m.name} col={[round(x, 2) for x in b.inputs['Base Color'].default_value[:3]] if b else None} metal={b and round(b.inputs['Metallic'].default_value, 2)} rough={b and round(b.inputs['Roughness'].default_value, 2)} pics={pic}\n")
    print(i, len(os.listdir(out)))

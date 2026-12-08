# Blender: dump the flat fill triangles of each text (raw font units) -> letters/raw_<key>.json
import bpy, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
TEXTS = {"title": ("COACH DEX", "C:/Users/kaung/AppData/Local/Roblox/Versions/version-11f155f3450f4c8e/content/fonts/LuckiestGuy-Regular.ttf"),
         "sub": ("PLATES \u00b7 SUPPLEMENTS \u00b7 GEAR", "C:/Windows/Fonts/ariblk.ttf")}
for key, (body, font) in TEXTS.items():
    cu = bpy.data.curves.new("T", "FONT"); cu.body = body; cu.font = bpy.data.fonts.load(font, check_existing=True)
    cu.align_x = "CENTER"; cu.align_y = "CENTER"; cu.resolution_u = 4; cu.fill_mode = "BOTH"
    ob = bpy.data.objects.new("T", cu); bpy.context.scene.collection.objects.link(ob)
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    me.calc_loop_triangles()
    tris = [[list(me.vertices[i].co[:2]) for i in t.vertices] for t in me.loop_triangles]
    json.dump(tris, open(os.path.join(HERE, "raw_%s.json" % key), "w"))
    print(key, len(tris))

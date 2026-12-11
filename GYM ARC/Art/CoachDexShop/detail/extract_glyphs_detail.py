import bpy, json, os
HERE = os.path.dirname(os.path.abspath(__file__))
F = "C:/Users/kaung/AppData/Local/Roblox/Versions/version-11f155f3450f4c8e/content/fonts/LuckiestGuy-Regular.ttf"
TEXTS = {"GYMARC": "GYM ARC", "COLD": "COLD DRINKS", "W25": "25 LB", "W10": "10 LB", "W35": "35 LB", "W5": "5 LB"}
out = {}
for key, body in TEXTS.items():
    cu = bpy.data.curves.new("T", "FONT"); cu.body = body; cu.font = bpy.data.fonts.load(F, check_existing=True)
    cu.align_x = "CENTER"; cu.align_y = "CENTER"; cu.resolution_u = 3
    ob = bpy.data.objects.new("T", cu); bpy.context.scene.collection.objects.link(ob)
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg)); me.calc_loop_triangles()
    out[key] = [[list(me.vertices[i].co[:2]) for i in t.vertices] for t in me.loop_triangles]
json.dump(out, open(os.path.join(HERE, "raw_detail.json"), "w"))
print("OK", {k: len(v) for k, v in out.items()})

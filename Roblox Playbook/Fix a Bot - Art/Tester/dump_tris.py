import bpy, json, os
out = {}
for o in bpy.data.objects:
    if o.type != "MESH" or o.name.startswith("KitRef"): continue
    me = o.data; me.calc_loop_triangles()
    mw = o.matrix_world
    V = [list(mw @ v.co) for v in me.vertices]
    out[o.name] = {"hex": me.materials[0]["hex"], "v": [[round(c,4) for c in p] for p in V], "t": [list(t.vertices) for t in me.loop_triangles]}
json.dump(out, open(os.path.join(os.path.dirname(bpy.data.filepath), "tris.json"), "w"))
print("DUMPED")

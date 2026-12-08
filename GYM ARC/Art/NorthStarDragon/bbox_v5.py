import bpy, os, json
from mathutils import Vector
HERE = r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarDragon'
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
exec(open(os.path.join(HERE, 'build_dragon_v5.py'), encoding='utf-8').read(), {'__file__': os.path.join(HERE, 'build_dragon_v5.py'), '__name__': '__main__'})
scn = bpy.data.scenes['NorthStarDragon']
out = {}
for o in scn.collection.objects:
    ws = [o.matrix_world @ v.co for v in o.data.vertices]
    mn = Vector((min(p.x for p in ws), min(p.y for p in ws), min(p.z for p in ws)))
    mx = Vector((max(p.x for p in ws), max(p.y for p in ws), max(p.z for p in ws)))
    out[o.name] = {'origin': list(o.location), 'min': list(mn), 'max': list(mx), 'centre': list((mn + mx) / 2), 'tris': len(o.data.polygons)}
json.dump(out, open(os.path.join(HERE, 'gate', 'bbox_v5.json'), 'w'), indent=1)
print('bbox ok')

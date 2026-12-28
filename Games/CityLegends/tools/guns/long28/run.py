"""blender -b --factory-startup --python run.py -- padauk [clay] [far] [out=folder]
clay: only the shapes, quick grey pictures. Else: bakes, writes <gun>.glb, _far.glb, points.json and the pictures into build/guns28/<gun>/."""
import sys, os, json, importlib
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); R = os.path.abspath(os.path.join(D, '..', '..', '..'))
import bpy, geo, bake, shots
a = sys.argv[sys.argv.index('--') + 1:]; name = a[0]; OUT = os.path.join(R, 'build', 'guns28', name); os.makedirs(OUT, exist_ok=True)
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
G = importlib.import_module(name); g = G.build(); n = {}
for o, m, p, mir in g.parts: n[p] = n.get(p, 0) + len(o.data.polygons) * (2 if mir else 1)
print('TRIS', n, sum(n.values()))
if 'parts' in a:
    for o, m, p, mir in g.parts: print('  %5d %s %s %s' % (len(o.data.polygons) * (2 if mir else 1), m, p, [round(x, 1) for x in o.data.vertices[0].co]))
W = bake.whole(g)
if 'clay' in a: shots.clay(W, OUT); sys.exit()
bake.unwrap(W); bake.pictures(W, OUT, name); objs, info = bake.export(W, OUT, name, g.body)
j = lambda p: [round(p[2] / 150, 3), round(-p[1] / 150, 3), round(p[0] / 150, 3)]
for k, v in G.MOVES.items(): info[k].update({**v, 'pivot': j(v['pivot'])})
json.dump(dict(model=G.NAME, units='studs from the hand, x right, y up, muzzle to -z', points={k: j(v) for k, v in G.POINTS.items()}, parts=info), open(os.path.join(OUT, 'points.json'), 'w'), indent=1); print(info)
shots.finished(OUT, name); shots.finished(OUT, name + '_far', ('left', 'threequarter')); shots.apart(OUT, name)

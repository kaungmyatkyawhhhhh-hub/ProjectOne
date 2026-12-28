"""blender -b -P run.py -- <kite|stungun|cuffs> [shape|all]   shape = build and take pictures only (a minute); all = pictures, glb, light version, points."""
import sys, os, json, math, time; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, importlib, shape, bake, shoot
name, mode = sys.argv[sys.argv.index('--') + 1:][:2]; HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..')); WORK = f'{ROOT}/build/guns28/{name}'; OUT = f'{ROOT}/imports/sync/guns28'; os.makedirs(WORK, exist_ok=True); os.makedirs(OUT, exist_ok=True)
t = time.time()
if mode == 'photo':
    bpy.ops.wm.open_mainfile(filepath=f'{WORK}/{name}.blend'); T = importlib.import_module(name); L = [o for o in bpy.data.objects if o.type == 'MESH']
    for i in bpy.data.images:      # deliver.py gives two of the pictures a longer name
        for u, w in (('_metal.png', '_metalness.png'), ('_rough.png', '_roughness.png')):
            if i.filepath.endswith(u) and not os.path.exists(bpy.path.abspath(i.filepath)): i.filepath = i.filepath[:-len(u)] + w
        if i.filepath: i.reload()
    shoot.table(L, WORK, T, samples=128); shoot.icon(L, WORK, name, T); shoot.views(L, WORK, name); print('done'); sys.exit()
shape.reset(); T = importlib.import_module(name); L = T.build()
[bake.clean(o) for o in L]; bake.unseen(L, T.MOVED)
for o in L: bake.slim(o, T.BUDGET.get(o.name, 1e9)); print('PART', o.name, bake.tris([o]), 'tris')
print('ALL', bake.tris(L), 'tris', round(time.time() - t), 's')
if mode == 'shape': shoot.clay(L, WORK); sys.exit()
if mode == 'uv': bake.unwrap(L); print('done'); sys.exit()
bake.unwrap(L); bake.bake(L, f'{OUT}/{name}'); print('baked', round(time.time() - t), 's'); m = bake.baked(f'{OUT}/{name}'); bake.dress(L, m); bake.export(L, f'{OUT}/{name}.glb'); F = bake.far(L); print('FAR', bake.tris(F), 'tris'); bake.export(F, f'{OUT}/{name}_far.glb')
v = lambda p: [round(c * .1, 4) for c in p]; P = {}
for o in L:
    c = [p for p in o.bound_box]; lo = [min(p[k] for p in c) for k in range(3)]; hi = [max(p[k] for p in c) for k in range(3)]; P[o.name] = dict(centre=v(((lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2, -(lo[1] + hi[1]) / 2)), size=v((hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1])), tris=bake.tris([o]))
    k = o.name.split('.')[0]; P[k] = P.pop(o.name); q = T.PARTS.get(k)
    if q:
        q = dict(q); q['pivot'] = v(q['pivot'])
        if 'travel' in q: q['travel'] = round(q['travel'] * .1, 4)
        if 'along' in q: a = shape.V(q['along']).normalized(); q['along'] = [round(x, 4) for x in a]
        P[k].update(q)
json.dump(dict(units='studs from where the hand holds it, muzzle to -Z, up +Y, right +X', points={k: v(p) for k, p in T.POINTS.items()}, parts=P, tris=bake.tris(L), far_tris=bake.tris(F)), open(f'{WORK}/points.json', 'w'), indent=1)
for o in F: bpy.data.objects.remove(o)
bpy.ops.wm.save_as_mainfile(filepath=f'{WORK}/{name}.blend'); shoot.table(L, WORK, T); shoot.icon(L, WORK, name, T); shoot.views(L, WORK, name); print('done', round(time.time() - t), 's')

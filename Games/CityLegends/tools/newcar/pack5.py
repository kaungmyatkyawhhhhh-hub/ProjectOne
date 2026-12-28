"""One upload file per new car: body, body without doors, and the doors, lamps already cut and named for the game.
  blender -b --factory-startup --python tools/newcar/pack5.py -- <car id> <mats.json>      -> imports/sync/new5/<id>.fbx + <id>.json
Every mesh gets a short own name (N001 ..); the json says for each: name in the game, set (body / open / both / door), door, box (metres, file axes), look.
tools/newcar/CarBuild.luau builds CarModels.<id> and <id>@doors from it, placing each part by its box."""
import bpy, bmesh, json, os, re, sys
A = sys.argv[sys.argv.index('--') + 1:]; ID = A[0]; H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, '..', '..')
MATS = json.load(open(A[1])); RULES = json.load(open(H + '/lamp_names.json'))['cars'][ID]['rename']; OUT = os.path.join(R, 'imports/sync/new5', ID)
REP = json.load(open(f'{R}/imports/new_cars/{ID}_doors.fbx.json')); rows = []
def fresh(f):
    was = set(bpy.data.objects); bpy.ops.import_scene.fbx(filepath=f, axis_forward='-Z', axis_up='Y'); new = [o for o in bpy.data.objects if o not in was]
    ms = [o for o in new if o.type == 'MESH']
    for o in ms:
        w = o.matrix_world.copy(); o.parent = None; o.matrix_world = w
    bpy.ops.object.select_all(action='DESELECT')
    for o in ms: o.select_set(True)
    bpy.context.view_layer.objects.active = ms[0]; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for o in new:
        if o.type != 'MESH': bpy.data.objects.remove(o)
    return ms
def srgb(c): return [round(255 * (12.92 * v if v <= .0031308 else 1.055 * v ** (1 / 2.4) - .055)) for v in c]
def look(o, base):
    for m in [s.material.name if s.material else '' for s in o.material_slots] + [base]:
        for k in (m, re.sub(r'\.\d+$', '', m), base):
            if k in MATS: v = MATS[k]; return dict(rgb=srgb(v['col']), metal=v['metal'], rough=v['rough'])
    if base.startswith('Body_JambCover'): return dict(rgb=[5, 5, 5], metal=0, rough=.9)
    raise SystemExit(f'no colour for {o.name}')
def half(o, ax, plus):
    n = o.copy(); n.data = o.data.copy(); bpy.context.collection.objects.link(n); b = bmesh.new(); b.from_mesh(n.data)
    i = 'xy'.index(ax); bmesh.ops.delete(b, geom=[f for f in b.faces if (f.calc_center_median()[i] >= 0) != plus], context='FACES'); b.to_mesh(n.data); b.free(); return n
def add(o, base, st, door=None, cover=False):
    pre = f'D{door}__' if door else ''; rule = next((r for r in RULES if r['old'] == base and (r.get('only') == pre if 'only' in r else True)), None); L = look(o, base); todo = [(o, base)]
    if rule and 'new' in rule: todo = [(o, rule['new'])]
    elif rule: todo = [(half(o, rule['split'], True), rule['plus']), (half(o, rule['split'], False), rule['minus'])]; bpy.data.objects.remove(o)
    for q, name in todo:
        if not q.data.polygons: bpy.data.objects.remove(q); continue
        P = [v.co for v in q.data.vertices]; box = [[round(f(p[i] for p in P), 5) for i in range(3)] for f in (min, max)]; k = f'N{len(rows) + 1:03d}'; q.name = 'tmp' + k
        tri = sum(len(f.vertices) - 2 for f in q.data.polygons); rows.append((q, dict(key=k, name=re.sub(r'\.\d+$', '', name), set=st, door=door, box=box, tris=tri, look=L)))
bpy.ops.wm.read_factory_settings(use_empty=True)
body = fresh(f'{R}/imports/new_cars/{ID}.fbx'); names = {o: o.name for o in body}
for o in body: o.name = 'B__' + names[o]
doors = {o.name: o for o in fresh(f'{R}/imports/new_cars/{ID}_doors.fbx')}
for o, n in names.items(): add(o, n, 'body' if n in REP['parts'] else 'both')
used = set()
for n, r in REP['parts'].items():
    if r.get('after'): used.add(n); add(doors[n], n, 'open')
for n in REP.get('covers') or {}:
    if n not in used and n in doors: used.add(n); add(doors[n], re.sub(r'\.\d+$', '', n), 'open')
for s, d in REP['doors'].items():
    for k, r in d['parts'].items():
        if k not in doors: print('MISSING', k); continue
        used.add(k); add(doors[k], r['part'], 'door', s)
print('NOT USED', set(doors) - used)
for q, r in rows:
    q.name = r['key']; q.data.name = r['key']; q.data.materials.clear()
kw = dict(filepath=OUT + '.fbx', use_selection=False, object_types={'MESH'}, axis_forward='-Z', axis_up='Y', mesh_smooth_type='FACE', path_mode='STRIP')
bpy.ops.export_scene.fbx(**kw)
json.dump(dict(id=ID, parts=[r for _, r in rows], doors={s: dict(hinge=d['hinge'], axis=d['axis'], open=d['open']) for s, d in REP['doors'].items()}), open(OUT + '.json', 'w'))
T = lambda *s: sum(r['tris'] for _, r in rows if r['set'] in s)
print(f"PACK {ID}: {len(rows)} meshes, body {T('body', 'both')} tris, with doors {T('open', 'both', 'door')}, biggest {max(r['tris'] for _, r in rows)}, {os.path.getsize(OUT + '.fbx') / 1e6:.1f} MB")

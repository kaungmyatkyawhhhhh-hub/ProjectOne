"""python tools/guns/small28/deliver.py <kite|stungun|cuffs>: puts the finished files under the names the other guns use, and mends points.json (part names, how each part moves)."""
import ast, json, math, os, re, shutil, sys
n = sys.argv[1]; H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H + '/../../..'); O = R + '/imports/sync/guns28/'; W = f'{R}/build/guns28/{n}/'
for a, b in (('metal', 'metalness'), ('rough', 'roughness')):
    if os.path.exists(f'{O}{n}_{a}.png'): os.replace(f'{O}{n}_{a}.png', f'{O}{n}_{b}.png')
if os.path.exists(f'{O}{n}_raw.npz'): os.replace(f'{O}{n}_raw.npz', f'{W}{n}_raw.npz')      # 30 MB, only for a rebake: not for the sync folder
src = open(f'{H}/{n}.py', encoding='utf8').read(); env = {'math': math, 'dict': dict}
for t in ast.parse(src).body:      # only the plain numbers and small helpers, without starting Blender
    if isinstance(t, (ast.Assign, ast.FunctionDef)):
        try: exec(compile(ast.Module([t], []), n, 'exec'), env)
        except Exception: pass
P = json.load(open(W + 'points.json')); parts = {re.sub(r'\.\d+$', '', k): v for k, v in P['parts'].items()}
for k, q in env.get('PARTS', {}).items():
    q = dict(q); q['pivot'] = [round(c * .1, 4) for c in q['pivot']]
    if 'travel' in q: q['travel'] = round(q['travel'] * .1, 4) if not isinstance(q['travel'], (list, tuple)) else [round(c * .1, 4) for c in q['travel']]
    if 'along' in q: l = math.hypot(*q['along']); q['along'] = [round(c / l, 4) for c in q['along']]
    assert k in parts, k; parts[k].update(q)
assert any('pivot' in v for v in parts.values()), 'no moves in points.json'
P['parts'] = parts; json.dump(P, open(W + 'points.json', 'w'), indent=1); shutil.copy(W + 'points.json', f'{O}{n}_points.json'); shutil.copy(f'{W}{n}_icon.png', f'{O}icon_{n}.png'); shutil.copy2(f'{O}{n}.glb', f'{W}{n}.glb')
print(n, P['tris'], P['far_tris'], P['points'], {k: {a: b for a, b in v.items() if a not in ('centre', 'size')} for k, v in parts.items()})

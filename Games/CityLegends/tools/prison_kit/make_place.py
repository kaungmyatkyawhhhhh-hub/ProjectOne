"""make_place.py: PrisonPlace.src.luau + the solid boxes and marks of plan_*.json -> PrisonPlace.luau (what Studio runs), and packs it
for the upload: python tools/prison_kit/make_place.py   -> imports/sync/prison_pack.rbxmx (ids.json "Tools")"""
import json, os, subprocess, sys
D = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(D, '..', '..')
B, M = [], []
f = lambda x: ('%.2f' % x).rstrip('0').rstrip('.')
for w in ('cells', 'walls', 'rooms', 'yard'):
    p = os.path.join(D, 'plan_%s.json' % w)
    if not os.path.exists(p): print('missing', w); continue
    j = json.load(open(p))
    for s in j['solid']:
        k = 'c' if s.get('clear') or s.get('glass') else 'r' if s.get('ramp') else 'g' if s.get('ground') else 'w' if s.get('wall', True) and s['hi'][1] - s['lo'][1] > 3 and not s.get('thing') else 's'
        B.append('\t{"%s","%s",%s%s},' % (s['n'], k, ','.join(f(x) for x in s['lo'] + s['hi']), ',"%s"' % s['rise'] if k == 'r' else ''))
    for n, m in j['mark'].items(): M.append('\t["%s"] = { at = v(%s), look = %s, from = "%s" },' % (n, ','.join(f(x) for x in m['p']), 'v(%s)' % ','.join(f(x) for x in m['look']) if m.get('look') else 'nil', w))
t = open(os.path.join(D, 'PrisonPlace.src.luau'), encoding='utf-8').read().replace('--@BOXES', '\n'.join(B)).replace('--@MARKS', '\n'.join(M))
sys.path.insert(0, D); off = json.load(open(os.path.join(D, 'off.json'))) if os.path.exists(os.path.join(D, 'off.json')) else {}   # (run.py writes it)
t = t.replace('--@OFF', '\n'.join('\t%s = v(%s),' % (n, ','.join(f(x) for x in q)) for n, q in off.items())).replace('--@NET', str(json.load(open(os.path.join(D, 'ids.json'))).get('NetPicture', 0)))
o = os.path.join(D, 'PrisonPlace.luau'); open(o, 'w', encoding='utf-8', newline='\n').write(t)
print(len(B), 'boxes', len(M), 'marks', len(t), 'characters')
subprocess.check_call([sys.executable, os.path.join(R, 'tools/jail_kit/pack.py'), os.path.join(R, 'imports/sync/prison_pack.rbxmx'), 'PrisonPlace=' + o])

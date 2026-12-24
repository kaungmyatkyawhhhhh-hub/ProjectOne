"""blender -b --factory-startup --python run.py -- lightbar|lockup [noview]     builds, checks, writes the .glb and the preview pictures"""
import sys, os, importlib, json
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D)
import kitlib; from kitlib import *
what = sys.argv[sys.argv.index('--') + 1]; opt = sys.argv[sys.argv.index('--') + 2:]
mod = importlib.import_module('build_' + what); parts = mod.build(); GLOW = getattr(mod, 'GLOW', ())
G = {'lightbar': 'LightBar', 'lockup': 'Lockup'}[what]
imp = os.path.normpath(os.path.join(D, '..', '..', 'imports', 'crime_kit')); os.makedirs(imp, exist_ok=True)
for p in (os.path.join(D, G + '.glb'), os.path.join(imp, G + '.glb')): info = write_glb(p, parts, glow=GLOW)
tot = 0
for m in parts: i = info[m.name]; tot += i['tris']; print('PART %-10s %5d tris  size %s  centre %s' % (m.name, i['tris'], i['size'], i['centre']))
print('TOTAL', tot); json.dump(info, open(os.path.join(D, G + '.info.json'), 'w'), indent=1)
bad = flicker(parts); print('FLICKER pairs', len(bad))
for k, v in sorted(bad.items(), key=lambda q: -q[1][0])[:25]: print('  ', k, v)
for m in parts:
    o = open_edges(m, getattr(mod, 'SHEETS', ()));
    if o: print('OPEN', m.name, o)
    vol = {}
    for pts, _, _, tag in m.T: vol[tag] = vol.get(tag, 0) + pts[0].dot(pts[1].cross(pts[2])) / 6
    neg = {k: round(v, 4) for k, v in vol.items() if v < 0 and k not in getattr(mod, 'SHEETS', ())}
    if neg: print('INSIDE OUT?', m.name, neg)
if 'noview' not in opt:
    import preview; preview.shots(G, parts, mod, D, opt)

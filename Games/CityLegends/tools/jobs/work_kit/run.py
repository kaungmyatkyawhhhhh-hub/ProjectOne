"""sh tools/swarm/slot.sh blender -b --factory-startup --python tools/jobs/work_kit/run.py    builds, checks, writes WorkKit.glb, WorkKit.info.json, pics/"""
import sys, os, json
D = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [D, os.path.join(D, '..', '..', 'crime_kit')]
two = os.environ.get('KIT2'); NAME = 'WorkKit2' if two else 'WorkKit'   # KIT2=1: build2.py -> WorkKit2.glb
import importlib; B = importlib.import_module('build2' if two else 'build'); from kitlib import *; import preview
parts = B.build(); bad = {}
for m in parts:
    for k, v in flicker([m]).items(): bad[(m.name, k)] = v
print('FLICKER', len(bad))
for k, v in sorted(bad.items(), key=lambda q: -q[1][0])[:24]: print('  ', k, v)
def lights(area, point):
    area((6, 9, -9), (0, 1, 0), 5, 700); area((-8, 6, -7), (0, 1, 0), 6, 300, (.8, .9, 1)); area((0, 10, 9), (0, 1, 0), 5, 400, (1, .9, .75))
class Mod: WORLD = ((.6, .62, .65), .6); LOOK = {}
Mod.lights = staticmethod(lights)
only = os.environ.get('ONLY')
for cur in parts:
    if only and cur.name not in only.split(','): continue
    k = 1.0
    P = [p for t in cur.T for p in t[0]]; lo = [min(p[k] for p in P) for k in range(3)]; hi = [max(p[k] for p in P) for k in range(3)]; c = V([(a + b) / 2 for a, b in zip(lo, hi)]); r = (V(hi) - V(lo)).length * .62
    Mod.VIEWS = [(n, tuple(c + V(d).normalized() * r * 1.9), tuple(c), 40, 0, (), (300, 300)) for n, d in (('front', (0, .15, -1)), ('side', (1, .15, 0)), ('back', (0, .3, 1)), ('threequarter', (.5, .45, -1)))]
    os.makedirs(D + ('/pics2' if two else '/pics'), exist_ok=True); preview.shots(cur.name, [cur], Mod, D + ('/pics2' if two else '/pics'), [])
for i, m in enumerate(parts):
    for t in m.T: t[0][:] = [p + V((i * B.SLOT, 0, 0)) for p in t[0]]
info = write_glb(os.path.join(D, NAME + '.glb'), parts); T = 0
for i, m in enumerate(parts): q = info[m.name]; q['centre'][0] -= i * B.SLOT; q['slot'] = i; T += q['tris']; print('PART %-14s %5d %s %s' % (m.name, q['tris'], q['size'], q['centre']))
print('TOTAL', T); json.dump(info, open(D + '/' + NAME + '.info.json', 'w'), indent=1)

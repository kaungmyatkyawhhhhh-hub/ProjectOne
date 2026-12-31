"""blender -b --factory-startup --python run.py    builds, checks, writes BaseKit.glb, BaseKit.info.json and the pictures"""
import sys, os, json
D = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [D, os.path.join(D, '..', 'crime_kit')]
import build_base as B; from kitlib import *; import preview
parts = B.build(); bad = {}
for m in parts:
    for k, v in flicker([m]).items(): bad[k] = v
print('FLICKER', len(bad))
for k, v in sorted(bad.items(), key=lambda q: -q[1][0])[:30]: print('  ', k, v)
W = 0
def lights(area, point):
    x = parts.index(cur) * 0
    area((6, 9, -9), (0, 2, 0), 5, 700); area((-8, 6, -7), (0, 2, 0), 6, 300, (.8, .9, 1)); area((0, 10, 9), (0, 2, 0), 5, 400, (1, .9, .75))
class Mod: WORLD = ((.5, .52, .55), .5); LOOK = {}
Mod.lights = staticmethod(lights)
for cur in parts:
    P = [p for t in cur.T for p in t[0]]; lo = [min(p[k] for p in P) for k in range(3)]; hi = [max(p[k] for p in P) for k in range(3)]; c = V([(a + b) / 2 for a, b in zip(lo, hi)]); r = max((V(hi) - V(lo)).length * .62, 1)
    Mod.COLOR = {cur.name: (206, 138, 84)} if cur.name.startswith('Trophy') else {}
    Mod.VIEWS = [(n, tuple(c + V(d).normalized() * r * 1.9), tuple(c), 40, 0, (), (420, 420)) for n, d in (('front', (0, .12, -1)), ('side', (1, .12, 0)), ('threequarter', (.7, .5, -1)), ('back', (0, .3, 1)))]
    os.makedirs(D + '/pics', exist_ok=True); preview.shots('BaseKit_' + cur.name, [cur], Mod, D + '/pics', [])
for i, m in enumerate(parts):
    for t in m.T: t[0][:] = [p + V((i * B.SLOT, 0, 0)) for p in t[0]]
info = write_glb(os.path.join(D, 'BaseKit.glb'), parts); T = 0
for i, m in enumerate(parts): q = info[m.name]; q['centre'][0] -= i * B.SLOT; q['slot'] = i; T += q['tris']; print('PART %-14s %5d %s %s' % (m.name, q['tris'], q['size'], q['centre']))
print('TOTAL', T); json.dump(info, open(D + '/BaseKit.info.json', 'w'), indent=1)

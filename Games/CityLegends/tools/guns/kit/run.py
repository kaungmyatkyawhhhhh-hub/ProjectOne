"""blender -b --factory-startup --python tools/guns/kit/run.py -- [kite monsoon crate bag shutter flash] [noview]
Builds each model, checks it, writes <Name>.glb and its pictures here, and GunKit.glb (all of them side by side) to upload."""
import sys, os, json
D = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [D, os.path.join(D, '..', '..', 'crime_kit')]
from kitlib import *
import build_guns as K, preview
a = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []; which = [x for x in a if x in K.ALL] or list(K.ALL); allp = []
for i, w in enumerate(which):
    P = K.build(w); G = K.NAMES[w]; info = write_glb(os.path.join(D, G + '.glb'), P, markers=False, glow=K.GLOW)[G]
    bad = flicker(P); print('PART %-8s %5d tris  size %s  centre %s  flicker %d  open %s' % (G, info['tris'], info['size'], info['centre'], len(bad), open_edges(P[0])))
    for k, v in sorted(bad.items(), key=lambda q: -q[1][0])[:8]: print('  ', k, v)
    if 'noview' not in a: K.VIEWS = K.views(P); preview.shots(G, P, K, D, [])
    allp += P
if len(which) == len(K.ALL):
    info = write_glb(os.path.join(D, 'GunKit.glb'), allp, glow=K.GLOW); json.dump(info, open(os.path.join(D, 'GunKit.info.json'), 'w'), indent=1); print('TOTAL', sum(i['tris'] for n, i in info.items() if 'KitRef' not in n))

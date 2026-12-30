"""python places_feet.py <batch> <old work> <new work> <feet.json> nr,nr,...   writes upload/<batch>_places.luau for Places29.luau (31 Dec 2026)
Only ground squares (no plants), and only where road or pavement is drawn now and nothing was before. Number = 100 + foot."""
import json, os, sys
import numpy as np
import shapely
from kit import ROOT
from ring_boxes import top, ROAD, UP
from places import squares

name, old, new, feet, nrs = sys.argv[1:6]
F = json.load(open(feet))
t = ['-- batch %s: ground squares for tools/road_surface/Places29.luau (made by r29/places_feet.py)' % name, 'return { name = "%s", places = {' % name]
for nr in map(int, nrs.split(',')):
    x, z = F[nr]['x'], F[nr]['z']
    g = np.stack(np.meshgrid(np.arange(x - 95, x + 95), np.arange(z - 95, z + 95)), -1).reshape(-1, 2) + .013
    D = shapely.box(*g.min(0), *g.max(0))
    a, b = (top(w, D, g, ROAD + UP) for w in (old, new))
    fresh = g[np.isnan(a) & ~np.isnan(b)]
    c = [q for q in squares(new, x, z, 95) if ((np.abs(fresh - q[:2]) < q[2] / 2).all(1)).sum() >= 6]
    if c:
        t.append('{ nr = %d, x = %d, z = %d, plants = {},\ncut = { -- x, z, side, highest the ground may be\n%s } },' % (100 + nr, x, z, '\n'.join('{%d,%d,%d,%.1f},' % q for q in c)))
    print(nr, 'new ground covered', len(fresh), 'squares', len(c))
f = os.path.join(ROOT, 'build', 'roads29', 'upload', name + '_places.luau')
open(f, 'w', encoding='utf-8', newline='\n').write('\n'.join(t) + '\n} }\n')
print(f, os.path.getsize(f))

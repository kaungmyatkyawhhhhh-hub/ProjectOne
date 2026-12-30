"""python places.py <batch> <work> nr:radius ...   writes upload/<batch>_places.luau for tools/road_surface/Places29.luau (30 Dec 2026)
plants = points for real trees and hedges (from ring_<nr>.json); cut = squares where the ground may not stand higher than y (drawn top - 0.6),
16 studs inside, 8 at the rim and only where more than 60 % of the square is drawn on, so no ditch opens in the lawn beside the pavement."""
import json, os, sys
import numpy as np
import shapely
from kit import ROOT
from ring_boxes import top, ROAD, UP

RBS = {int(r[0]): r[1:] for r in json.load(open(os.path.join(ROOT, 'build', 'roads29', 'c', 'rbs.json')))}


def squares(work, x, z, r):
    x0, z0 = (x - r) // 16 * 16, (z - r) // 16 * 16
    n = int(2 * r // 16 + 2) * 8
    a = np.arange(n) * 2 + 1.0
    g = np.stack(np.meshgrid(x0 + a, z0 + a, indexing='ij'), -1).reshape(-1, 2)
    y = top(work, shapely.Point(x, z).buffer(r), g, ROAD + UP).reshape(n, n)
    out = []
    for i in range(0, n, 8):
        for k in range(0, n, 8):
            q = y[i:i + 8, k:k + 8]
            if np.isnan(q).mean() < .05:
                out.append((x0 + i * 2 + 8, z0 + k * 2 + 8, 16, np.nanmin(q) - .6))
                continue
            for u in (0, 4):
                for v in (0, 4):
                    p = q[u:u + 4, v:v + 4]
                    if np.isnan(p).mean() < .4:
                        out.append((x0 + (i + u) * 2 + 4, z0 + (k + v) * 2 + 4, 8, np.nanmin(p) - .6))
    return out


if __name__ == '__main__':
    name, work = sys.argv[1:3]
    t = ['-- batch %s: places for tools/road_surface/Places29.luau (made by r29/places.py)' % name, 'return { name = "%s", places = {' % name]
    for s in sys.argv[3:]:
        nr, r = s.split(':')
        x, z, ri, ro, _ = RBS[int(nr)]
        d = json.load(open(os.path.join(work, 'ring_%s.json' % nr)))
        c = squares(work, x, z, float(r))
        t.append('{ nr = %s, x = %s, z = %s,\nplants = { -- x, y, z, kind, yaw\n%s },\ncut = { -- x, z, side, highest the ground may be\n%s } },' % (
            nr, x, z, '\n'.join('{%s,%s,%s,"%s",%s},' % (p['x'], p['y'], p['z'], p['kind'], p.get('yaw', 0)) for p in d['plants']), '\n'.join('{%d,%d,%d,%.1f},' % q for q in c)))
        print(nr, 'plants', len(d['plants']), 'squares', len(c), 'lowest', round(min(q[3] for q in c), 1))
    f = os.path.join(ROOT, 'build', 'roads29', 'upload', name + '_places.luau')
    open(f, 'w', encoding='utf-8', newline='\n').write('\n'.join(t) + '\n} }\n')
    print(f, os.path.getsize(f))

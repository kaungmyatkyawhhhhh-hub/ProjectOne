"""(26 Dec 2026, owner: "2 buildings inside each other") the plain boxes that fill the ordinary buildings are rectangles laid
over the real outline (shells.collision): on an L / U / bent house they reach over the house next door. The outlines
themselves do not overlap (within a district). This finds every box that stands in somebody else's outline, cuts it to its own
building, and writes what to swap in Studio.
  python tools/yangon/city/shell_overlap.py        -> build/city_1to1/shellfix_26dec/fix.json + a count
Input: build/city_1to1/buildings_P*/ (plots.json = the outlines, Shell_*.txt = the boxes as placed)."""
import json, math, os, sys, time
from collections import Counter, defaultdict
from shapely.geometry import Polygon
from shapely.strtree import STRtree
from shapely.ops import unary_union

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..', '..', 'build', 'city_1to1')
OUT = os.path.join(ROOT, 'shellfix_26dec')
TAGS = ['P%d' % k for k in range(1, 13)]
DEEP = 25.0   # sq studs of somebody else's outline under a box that count


def rect(x, z, sx, sz, yw):
    c, s = math.cos(yw), math.sin(yw)
    return Polygon([(x + c * u + s * v, z - s * u + c * v) for u, v in ((-sx / 2, -sz / 2), (sx / 2, -sz / 2), (sx / 2, sz / 2), (-sx / 2, sz / 2))])


def load():
    plots, boxes = [], []
    for t in TAGS:
        d = os.path.join(ROOT, 'buildings_' + t)
        for r in json.load(open(os.path.join(d, 'plots.json'))):
            g = Polygon(r['poly']).buffer(0)
            if g.geom_type == 'MultiPolygon':
                g = max(g.geoms, key=lambda q: q.area)
            plots.append(dict(id=r['id'], t=t, wall=r['wall'], base=r['base'], floors=r['floors'], arch=r['arch'], g=g))
        for f in sorted(os.listdir(d)):
            if f.startswith('Shell_'):
                for l in open(os.path.join(d, f)):
                    a = l.split()
                    if a and a[0] == 'S':
                        x, y, z, sx, sy, sz, yw = map(float, a[2:9])
                        boxes.append(dict(t=t, tile=a[1], x=x, y=y, z=z, sx=sx, sy=sy, sz=sz, yw=yw, wall=a[9], flat=a[10], g=rect(x, z, sx, sz, yw)))
    return plots, boxes


def owners(plots, boxes):
    """the building a box belongs to: same district, same wall, the outline it covers most of"""
    tree = STRtree([p['g'] for p in plots])
    lost = 0
    for b in boxes:
        best = None
        for j in tree.query(b['g'], predicate='intersects'):
            p = plots[j]
            if p['t'] != b['t'] or p['wall'] != b['wall']:
                continue
            a = p['g'].intersection(b['g']).area
            # (its foot = the base - 1, a step of 0.04 down for each box)
            foot = abs((b['y'] - b['sy'] / 2) - (p['base'] - 1.0))
            s = a - 1000 * max(0.0, foot - 1.0)
            if best is None or s > best[0]:
                best = (s, j)
        b['own'] = best[1] if best else None
        lost += best is None
    return tree, lost


if __name__ == '__main__':
    t0 = time.time()
    plots, boxes = load()
    tree, lost = owners(plots, boxes)
    print('%d outlines, %d boxes, %d without an owner, %.0f s' % (len(plots), len(boxes), lost, time.time() - t0))
    # outlines against outlines
    pp = Counter(); worst = []
    for i, p in enumerate(plots):
        for j in tree.query(p['g'], predicate='intersects'):
            if j > i:
                a = p['g'].intersection(plots[j]['g']).area
                if a > DEEP:
                    f = a / min(p['g'].area, plots[j]['g'].area)
                    pp[('same ' if p['t'] == plots[j]['t'] else 'two districts ') + ('>60%' if f > .6 else '>30%' if f > .3 else '>10%' if f > .1 else 'less')] += 1
                    worst.append((round(f, 2), round(a), p['t'], plots[j]['t'], p['id'], plots[j]['id'], [round(v) for v in plots[j]['g'].centroid.coords[0]]))
    print('outlines in outlines', dict(pp)); worst.sort(reverse=True)
    for w in worst[:12]: print('  ', w)
    # boxes in somebody else's outline
    c = Counter(); bad = set()
    for k, b in enumerate(boxes):
        for j in tree.query(b['g'], predicate='intersects'):
            if j != b['own']:
                a = b['g'].intersection(plots[j]['g']).area
                if a > DEEP:
                    f = a / plots[j]['g'].area
                    c['>60%' if f > .6 else '>30%' if f > .3 else '>10%' if f > .1 else 'less'] += 1
                    bad.add(k)
    print('boxes in a neighbour: %d; share of the neighbour covered: %s; buildings to redo %d' % (len(bad), dict(c), len({boxes[k]['own'] for k in bad})))
    print('%.0f s' % (time.time() - t0))

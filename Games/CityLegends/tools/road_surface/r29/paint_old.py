"""python paint_old.py <out.pkl> [new]   the marking tool of November once more, with its zones (junction boxes, zebra zones, mouths) and names per piece,
for paint_map.py. Same data: build/city_1to1/roads05_LP1to12/roads.json"""
import json, os, pickle, sys, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
Y = os.path.join(ROOT, 'tools', 'yangon', 'city')
sys.path.insert(0, Y)
os.chdir(Y)
src = open(os.path.join(Y, 'roads05_paint.py'), encoding='utf-8').read().split("if __name__ == '__main__':")[0]
a = "    # roundabouts\n    for g in rings:"
assert a in src
src = src.replace(a, "    P.zones = dict(box=box_u, no=no_paint, ring=ring_disks, zebra=zz, sig=sorted(sig_box), boxes=polys_of(box_u), raw=raw,\n"
                     "        arms=[dict(box=q['box'], road=q['r']['name'], k=q['k'], step=q['step'], D=q['D'], line=q['line'], kind=q['r']['kind']) for q in arms])\n" + a, 1)
NEW = len(sys.argv) > 2
if NEW:                                                      # the rules of 29 Dec (HANDOVER.md, table of lines)
    b = "                        sp = sp.difference(Point(*C).buffer(g['r_out'] + 0.5, 96))\n                        hatch(P, sp, o['name'])"
    assert b in src
    src = src.replace(b, "                        SPLIT.append((sp.difference(Point(*C).buffer(g['r_out'] + 0.5, 96)), tuple(C), o['name']))")
    b = """                            ds = [d for d in dashes(seg, DASH_ON, DASH_OFF, ph) if d.length >= MIN_PIECE]
                            if len(ds) < 2:
                                continue
                            for d in ds:"""
    assert b in src
    src = src.replace(b, """                            for d in lane_paint(P, seg, ph, sg, ring_disks):""")
    for b, c in (("for d in dashes(ln, DASH_ON, DASH_OFF):\n                P.line('LW', d, LINE_W, 'ring lane'", "for d in dashes(ln, 5.0, 5.0):\n                P.line('LW', d, LINE_W, 'ring lane'"),
                 ("        centre_line(P, offset_line(s, lambda q: 0.0, rng), 'deck centre', d['name'], None, deck=True)", """        for sg in (-1, 1):                                   # a flyover: double solid white, yellow along both walls
            P.line('LW', offset_line(s, lambda q, sg=sg: sg * 0.5, rng), CENTRE_W, 'deck centre', d['name'], None, deck=True)
            P.line('LY', offset_line(s, lambda q, sg=sg: sg * (q[6] - 1.1), rng), YELLOW_W, 'edge', d['name'], None, deck=True)""")):
        assert b in src, b
        src = src.replace(b, c)
    src += open(os.path.join(HERE, 'paint_rules.py'), encoding='utf-8').read()
m = {'__name__': 'paint_old', '__file__': os.path.join(Y, 'roads05_paint.py')}
exec(compile(src, 'roads05_paint', 'exec'), m)
t = time.time()
data = json.load(open(os.path.join(ROOT, 'build', 'city_1to1', 'roads05_LP1to12', 'roads.json'), encoding='utf-8'))
P = m['build'](data)
print('build', round(time.time() - t), P.stats, flush=True)
if NEW:
    P.items = [i for i in P.items if i['w'] != 'giveway' and (i['w'] != 'edge' or i.get('deck') or any(a in i.get('r', '') for a in m['AVENUES']))]
    P.zones['split'] = m['SPLIT']
items, st = m['tidy'](data, P.items)
print('tidy', round(time.time() - t), st, flush=True)
from paint_straight import straighten
print('straight', straighten(items))
pickle.dump(dict(items=items, zones=P.zones), open(sys.argv[1], 'wb'))
print(len(items), round(time.time() - t))

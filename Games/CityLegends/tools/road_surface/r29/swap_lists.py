"""python swap_lists.py   puts the lists of build/roads29 (pieces, road boxes, median boxes) into ../RoadSwap29.luau"""
import json, math, os, re, sys
from kit import ROOT
import glb_join
B = os.path.join(ROOT, 'build', 'roads29')
F = os.path.join(ROOT, 'tools', 'road_surface', 'RoadSwap29.luau')
row = lambda b: '\t{ %s, %s, %s, %s, %s, %s, %s },' % (b['x'], b['top'], b['z'], b['sx'], b['sz'], b['slopeX'], b['slopeZ'])
road = [b for b in json.load(open(os.path.join(B, 'boxes_road.json'))) if not b['why'].startswith('height -')]    # lower than the old picture: the box there is right already
med = []
for b in json.load(open(os.path.join(B, 'boxes_foot.json'))):
    p = math.radians(b['pitch'])
    med.append(dict(x=b['x'], z=b['z'], top=round(b['y'] + .5, 2), sx=b['sx'], sz=round(b['sz'] * math.cos(p), 1), slopeX=0, slopeZ=round(-math.tan(p), 4)))
n = len(glb_join.read(os.path.join(B, 'upload', 'road29_1.glb'))[0]['meshes'])
s = open(F, encoding='utf-8').read()
s = re.sub(r'X\.LIST = \[\[\n.*?\n\]\]', lambda m: 'X.LIST = [[\n%s\n]]' % open(os.path.join(B, 'upload', 'road29_swap.txt')).read().strip(), s, flags=re.S)
s = re.sub(r'X\.ROAD = \{\n.*?\n\}', lambda m: 'X.ROAD = {\n%s\n}' % '\n'.join(map(row, road)), s, flags=re.S)
s = re.sub(r'X\.MEDIAN = \{\n.*?\n\}', lambda m: 'X.MEDIAN = {\n%s\n}' % '\n'.join(map(row, med)), s, flags=re.S)
s = re.sub(r'if n ~= \d+ then', 'if n ~= %d then' % n, s)
s = re.sub(r'pieces, not \d+:', 'pieces, not %d:' % n, s)
open(F, 'w', encoding='utf-8', newline='\n').write(s)
print('pieces', n, 'road boxes', len(road), 'median boxes', len(med))

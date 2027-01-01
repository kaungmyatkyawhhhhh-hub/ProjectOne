"""Traffic lanes that ran through a barrier, moved a little inwards (1 Jan 2027; found by LaneWalls33.luau, solved in Studio).
python tools/road_surface/lane_shift33.py     again after the lanes are generated anew: a point that is not where it was is left alone"""
import json, os, re
here = os.path.dirname(os.path.abspath(__file__))
data = json.load(open(here + '/lane_shift33.json'))
src = here + '/../../src/shared/YangonLanes1to1_%s.lua'
done = same = odd = 0
for mod in sorted({k.split('/')[0] for k in data}, key=int):
    text = open(src % mod, encoding='utf-8', newline='').read()
    spans = list(re.finditer(r'pts = \{([^}]*)\}', text))
    for key in sorted((k for k in data if k.split('/')[0] == mod), key=lambda k: -int(k.split('/')[1])):
        m = spans[int(key.split('/')[1]) - 1]
        a = [s.strip() for s in m.group(1).strip().rstrip(',').split(',')]
        for i, x, z, *_ in data[key]:
            j = (i - 1) * 3
            d = ((float(a[j]) - x) ** 2 + (float(a[j + 2]) - z) ** 2) ** .5
            if d < .02: same += 1
            elif d > 9: odd += 1
            else:
                a[j], a[j + 2] = '%.2f' % x, '%.2f' % z
                done += 1
        text = text[:m.start(1)] + ' ' + ','.join(a) + ' ' + text[m.end(1):]
    open(src % mod, 'w', encoding='utf-8', newline='').write(text)
print('moved', done, 'already there', same, 'not where they were', odd)

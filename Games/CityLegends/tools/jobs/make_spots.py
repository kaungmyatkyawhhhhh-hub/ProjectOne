"""make_spots.py: where the electrician's boxes and the fires are -> src/shared/WorkSpots.lua.
Only things that already stand on the pavements (YangonStreetLifeFootway1): the grey power boxes, stalls, baskets, bottles.
  python tools/jobs/make_spots.py"""
import math, os, re
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
t = open(ROOT + '/src/shared/YangonStreetLifeFootway1.lua', encoding='utf8').read()
I = [(27900 + int(a) / 10, int(c) / 10, -6500 + int(b) / 10, int(y) / 10, k) for a, b, c, y, k in re.findall(r'^G (\S+) (\S+) (\S+) (\S+) (\w)', t, re.M)]
def pick(mid, lo, hi, kinds, gap, most):
    out = []
    for s in sorted((s for s in I if s[4] in kinds), key=lambda s: math.hypot(s[0] - mid[0], s[2] - mid[1])):
        d = math.hypot(s[0] - mid[0], s[2] - mid[1])
        if lo < d < hi and all(math.hypot(s[0] - o[0], s[2] - o[2]) > gap for o in out): out.append(s)
    return out[:: max(1, len(out) // most)][:most]
DEPOT, STATION = (35344, 27635), (35925, 44577)
boxes = pick(DEPOT, 250, 1900, 'E', 90, 44)
fires = [(x, y, z, {'E': 'cable', 'S': 'oil'}.get(k, 'bin')) for K in ('E', 'S', 'BW') for x, y, z, w, k in pick(STATION, 260, 1700, K, 150, 16)]
L = ['-- made by tools/jobs/make_spots.py from YangonStreetLifeFootway1 (OpenStreetMap contributors, ODbL): do not edit',
     '-- x, y (ground), z of things that stand on the pavement: Boxes = power boxes (with the way they look, degrees), Fires = what burns there', 'return {', '\tBoxes = {']
L += ['\t\t{ %.1f, %.1f, %.1f, %.0f },' % b[:4] for b in boxes] + ['\t},', '\tFires = {']
L += ['\t\t{ %.1f, %.1f, %.1f, "%s" },' % f for f in fires] + ['\t},', '}', '']
open(ROOT + '/src/shared/WorkSpots.lua', 'w', encoding='utf8', newline='\n').write('\n'.join(L))
print(len(boxes), 'boxes', len(fires), 'fires')

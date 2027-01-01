"""make_spots.py: where the electrician's boxes and the fires are -> src/shared/WorkSpots.lua.
Only things that already stand on the pavements (YangonStreetLifeFootway1): the grey power boxes, stalls, baskets, bottles.
  python tools/jobs/make_spots.py"""
import json, math, os, re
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
L += ['\t\t{ %.1f, %.1f, %.1f, "%s" },' % f for f in fires] + ['\t},']
# the cafe of The Central, x y z: from the builder of the room when his file is there, else the terrace as it was. A table = its middle, then
# the seat (x y z on the floor) and how high the seat is over the floor (0 = he stands)
CAFE = ROOT + '/build/swarm34/central_in/cafe_spots.json'
TERRACE = dict(gate=(34951.6, 45.35, 25424.6), mid=(34951.6, 45.35, 25424.6), work=(34951.6, 45.35, 25424.6), look=(34944, 45.35, 25423.7), bench=(34948.2, 48.81, 25424.2), guest=(34944, 45.35, 25423.7), door=(34936, 45.35, 25412), out=(34930, 45.35, 25398), ice=(34953, 45.35, 25434),
    tables=[(34942.9, 45.35, 25434.6), (34942.4, 45.35, 25439.8), (34941.8, 45.35, 25444.9), (34941.3, 45.35, 25450.1), (34940.7, 45.35, 25455.3), (34940.2, 45.35, 25460.4), (34963, 45.56, 25493), (34973, 45.6, 25495), (34984, 45.48, 25489)])
def cafe():
    if not os.path.exists(CAFE): return TERRACE, 'the old terrace'
    j = json.load(open(CAFE, encoding='utf8')); f = j['floor_y']
    # the bar is a ring: he works between the machine and the till (the free piece of worktop, 217 degrees of cafe34.rim), way in = the opening in the east
    assert math.dist(j['worker_stand'], (34969.56, 46.05, 25457.34)) < .1, 'the bar has moved: work, look, bench, gate, mid, ice anew'
    d = dict(work=(34967.96, f, 25457.98), look=(34963.27, f, 25452.78), bench=(34966.6, j['counter']['top_y'], 25456.48), gate=j['worker_way_in'][0], mid=(34972.93, f, 25460.91), ice=(34961.16, f, 25441.96),
        guest=j['guest_stand'], door=j['door']['inside'], out=(34938, 45.35, 25441.3))
    seat = lambda s: list(s['pos'][:1]) + [f] + [s['pos'][2], s['pos'][1] - f]
    d['tables'] = [t['table'] + seat(t['seats'][1]) for t in j['tables']] + [[34974.23, f, 25454.42] + seat(j['bar_stools'][0])]   # (the stools; the last one sits at the bar)
    return d, CAFE
c, where = cafe(); row = lambda t: '{ ' + ', '.join('%g' % round(x, 2) for x in t) + ' }'
L += ['\t-- the cafe of The Central (%s)' % os.path.basename(where), '\tCafe = {'] + ['\t\t%s = %s,' % (k, row(c[k])) for k in TERRACE if k != 'tables'] + ['\t\ttables = {'] + ['\t\t\t%s,' % row(t) for t in c['tables']] + ['\t\t},', '\t},', '}', '']
open(ROOT + '/src/shared/WorkSpots.lua', 'w', encoding='utf8', newline='\n').write('\n'.join(L))
print(len(boxes), 'boxes', len(fires), 'fires')

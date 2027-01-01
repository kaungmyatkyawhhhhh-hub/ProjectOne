"""No parked car in an entrance (owner, 1 Jan 2027: "make it so that npc cars cant park on places' entrances"). Takes C lines out of
src/shared/YangonStreetLife*.lua where the car stands
  mouth  across a driveway or service lane (OpenStreetMap highway=service, not an alley, not along it)
  front  in the 36 studs before the door side of a hotel, mall, bank, school, hospital, pagoda, police, fire, fuel, showroom ...
  ours   within 12 studs of a lot we built ourselves (KeepOut boxes: build/swarm31/keepout.txt, name,x,z,sx,sz,yaw;...)
  drive  standing in a driveway itself, along it (1 Jan, second message: "i cant go out of sedona entrance and exit")
  lot    on the grounds of a hotel, mall, hospital, petrol station ... (the bays there are drawn by the place itself)
  stop   within 30 studs of a place's arrival spot (tools/yangon/city/arrivals.txt)
    python -X utf8 tools/yangon/city/parked_entrances.py [--write]     (without --write it only counts)"""
import collections, glob, math, os, re, sys
os.environ['YANGON_SCALE'] = '1to1'
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import json, numpy as np, shapely
from shapely import STRtree
from shapely.geometry import LineString, Point, Polygon, box
from shapely.affinity import rotate, translate
from shapely.ops import nearest_points
import geo
OSM = 'build/osm_ygn/%s.json'
def load(n): return json.load(open(OSM % n, encoding='utf-8'))[n]
roads = [(r['t'], LineString([geo.world(*q) for q in r['p']])) for r in load('roads') if len(r['p']) > 1]
KINDS = {'amenity': 'bank school kindergarten college university hospital clinic police fire_station fuel place_of_worship marketplace cinema theatre townhall courthouse embassy car_wash car_rental bus_station community_centre restaurant fast_food nightclub'.split(),
         'tourism': 'hotel guest_house hostel museum attraction zoo'.split(), 'shop': 'mall supermarket department_store car car_repair electronics motorcycle tyres'.split(),
         'office': 'government diplomatic'.split(), 'leisure': 'stadium sports_centre fitness_centre'.split(), 'healthcare': 'hospital clinic'.split()}
SMALL = {'restaurant', 'fast_food', 'electronics', 'motorcycle', 'clinic', 'guest_house', 'hostel', 'fitness_centre', 'place_of_worship'}
zones = []
for t, l in roads:
    if t.get('highway') == 'service' and t.get('service') != 'alley':
        zones.append(('mouth', l.buffer(8, cap_style=2), l))
        zones.append(('drive', l.buffer(4, cap_style=2), None))
big = [l for t, l in roads if t.get('highway') in ('primary', 'secondary', 'tertiary', 'residential', 'unclassified', 'living_street', 'trunk', 'primary_link', 'secondary_link')]
BT = STRtree(big)
def front(shape, small):
    i = BT.nearest(shape)
    a, b = nearest_points(shape, big[i])
    if a.distance(b) > (70 if small else 130): return
    c = shape.centroid                       # the door is taken as the middle of the side that looks at the road
    m = nearest_points(c, big[i])[1]
    if m.distance(b) > 60: m = b
    zones.append(('front', m.buffer(12 if small else 18).union(LineString([m, nearest_points(m, shape)[1]]).buffer(12 if small else 18, cap_style=2)) if m.distance(shape) > .1 else m.buffer(18), None))
for n in ('buildings', 'areas'):
    for a in load(n):
        t = a.get('t') or {}
        k = next((t[k] for k, vs in KINDS.items() if t.get(k) in vs), None)
        if k and len(a['p']) > 3:
            g = Polygon([geo.world(*q) for q in a['p']]).buffer(0)
            if not g.is_empty:
                front(g, k in SMALL)
                if n == 'areas' and k not in SMALL and g.area < 4e6: zones.append(('lot', g, None))
for a in load('points'):
    if a.get('v') in KINDS.get(a.get('k'), ()): front(Point(geo.world(*a['p'])), a['v'] in SMALL)
zones.append(('lot', box(34738, 26440, 34830, 27010), None))   # Sedona's forecourt (ours, not in the map data)
for w in open('build/swarm31/keepout.txt').read().strip().split(';'):
    n, x, z, sx, sz, y = w.split(',')
    if re.match('kabaraye_lake|optima_area|park_|pad_lot|lot_y1|JudgeFix|.*tree30', n): continue
    x, z, sx, sz, y = map(float, (x, z, sx, sz, y))
    zones.append(('ours', translate(rotate(box(-sx / 2, -sz / 2, sx / 2, sz / 2), -math.degrees(y), (0, 0)), x, z).buffer(12, join_style=2), None))
for w in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'arrivals.txt')).read().split('\n'):
    if w.strip():
        n, x, z = w.split(); zones.append(('stop', Point(float(x), float(z)).buffer(30), None))
ZT = STRtree([z[1] for z in zones])
count, total, write, left = collections.Counter(), 0, '--write' in sys.argv, collections.Counter()
for f in sorted(glob.glob('src/shared/YangonStreetLife*.lua')):
    if re.search('Cars|Meet|Rank|Mall', f): continue          # (the car jobs' street, the meet's show cars, the taxi rank: put there by hand)
    s = open(f, encoding='utf-8', newline='').read(); L = s.split('\n'); keep = []; idx = []; cars = []; head = []
    for i, l in enumerate(L):
        if l.startswith('C '):
            b = l.split(); x, z, y = int(b[1]) / 10 + 27900, int(b[2]) / 10 - 6500, math.radians(int(b[4]) / 10)
            fx, fz = -math.sin(y), -math.cos(y)                # (CFrame.Angles(0, yaw, 0): looks along -Z)
            r, q = (fz, -fx), 8.0
            cars.append(Polygon([(x + fx * q * i + r[0] * 3 * j, z + fz * q * i + r[1] * 3 * j) for i, j in ((1, 1), (1, -1), (-1, -1), (-1, 1))])); head.append((x, z, fx, fz)); idx.append(i)
    if not cars: continue
    total += len(cars); drop = set(); cars = np.array(cars, object); shapely.prepare(cars)
    ci, zi = ZT.query(cars, predicate='intersects')
    for c, z in zip(ci, zi):
        kind, g, line = zones[z]
        if kind == 'mouth':
            x, zz, fx, fz = head[c]; d = line.project(Point(x, zz)); a, b = line.interpolate(max(0, d - 6)), line.interpolate(min(line.length, d + 6))
            n = math.hypot(b.x - a.x, b.y - a.y) or 1
            if abs((b.x - a.x) * fx + (b.y - a.y) * fz) / n > .8: continue   # (stands along the lane itself)
        if idx[c] not in drop: drop.add(idx[c]); count[kind] += 1
    if write and drop:
        open(f, 'w', encoding='utf-8', newline='').write('\n'.join(l for i, l in enumerate(L) if i not in drop))
print('zones', collections.Counter(z[0] for z in zones)); print('cars', total, 'in an entrance', sum(count.values()), dict(count), 'WRITTEN' if write else '')

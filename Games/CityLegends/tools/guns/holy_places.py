"""Religious places of the map, all faiths, as circles: guns stay put away there (owner's brief, 26 Dec 2026).
Reads build/osm_ygn (OpenStreetMap contributors, ODbL) and build/pagodas; prints the HOLY rows for shared/GunData.lua.
  python tools/guns/holy_places.py            prints rows and how close each robbery is to one"""
import json, os, sys, math, re
os.environ['YANGON_SCALE'] = '1to1'
sys.path.insert(0, 'tools/yangon/city')
import geo
sys.stdout.reconfigure(encoding='utf8')
WORDS = re.compile(r'pagoda|zedi|stupa|\bpaya\b|monaster|kyaung|church|cathedral|mosque|masjid|temple|synagogue|convent|seminary|dhamma', re.I)
rows = []

def add(ring, x, z, why):
    r = 0
    if ring:
        pts = [geo.world(q[0], q[1]) for q in ring]
        x0, x1 = min(p[0] for p in pts), max(p[0] for p in pts)
        z0, z1 = min(p[1] for p in pts), max(p[1] for p in pts)
        x, z, r = (x0 + x1) / 2, (z0 + z1) / 2, math.hypot(x1 - x0, z1 - z0) / 2
    rows.append([x, z, min(r, 900) + 30 if ring else 70, why])

n = {}
for f in ('points', 'areas', 'buildings'):
    for o in json.load(open(f'build/osm_ygn/{f}.json', encoding='utf8'))[f]:
        t = dict(o.get('t') or {})
        if o.get('k'): t[o['k']] = o.get('v')
        name = o.get('name') or t.get('name:en') or t.get('name') or ''
        if t.get('amenity') in ('place_of_worship', 'monastery') or t.get('landuse') == 'religious' or t.get('man_made') == 'stupa' or t.get('historic') in ('stupa', 'pagoda') or t.get('building') in ('pagoda', 'temple', 'church', 'mosque', 'monastery', 'cathedral', 'shrine', 'stupa', 'chapel', 'synagogue') or WORDS.search(name):
            if WORDS.search(name) and re.search(r'road|street|bus|school|hotel|hospital|bank|market|station|mart|store|clinic|quarter|ward', name, re.I): continue
            n[f] = n.get(f, 0) + 1
            p = o['p']
            if isinstance(p[0], list):
                if isinstance(p[0][0], list): p = p[0]
                add(p, 0, 0, name)
            else:
                add(None, *geo.world(p[0], p[1]), name)
print(n, len(rows), file=sys.stderr)
for l in open('build/pagodas/PagodaData.txt', encoding='utf8'):
    a = l.split('|')
    rows.append([float(a[2]), float(a[3]), float(a[5]) / 2 + 40, a[1]])
# one circle inside another goes
rows.sort(key=lambda r: -r[2]); keep = []
for r in rows:
    if not any(math.hypot(r[0]-k[0], r[1]-k[1]) + r[2] <= k[2] + 25 for k in keep): keep.append(r)
print(len(keep), 'circles', file=sys.stderr)
P = {'atm1': (34614,27660),'atm2':(34634,27506),'atm3':(34871,25178),'atm4':(26854,27882),'atm5':(26326,31431),'atm6':(27780,30700),'atm7':(29289,35340),'atm8':(34600,43473),'atm9':(35993,44114),'atm10':(30792,41383),'drop':(35660,27508),'bank':(38843,45133),'gems':(35247,18346)}
for n_, (x, z) in P.items():
    b = min(keep, key=lambda k: math.hypot(k[0]-x, k[1]-z) - k[2])
    print(n_, 'clear by', round(math.hypot(b[0]-x, b[1]-z) - b[2]), b[3][:40], file=sys.stderr)
print(','.join(f'{round(r[0])},{round(r[1])},{round(r[2])}' for r in sorted(keep, key=lambda r: r[0])))

"""The landmarks and malls on the map (owner, 1 Jan 2027): names and spots from OpenStreetMap. Prints name;kind;big;sign x,z;road x,z
(the road point a waypoint leads to), and draws their signs (imports/sync/map_signs.png, 128 px each: pagoda bridge hall park)."""
import json, math, os, sys
os.environ['YANGON_SCALE'] = '1to1'; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import geo
from shapely import STRtree
from shapely.geometry import LineString, Point
from shapely.ops import nearest_points
P = [ # name, kind, 1 = its name shows first, x, z (centre)
 ('Shwedagon Pagoda','pagoda',1,33063,37181),('Sule Pagoda','pagoda',1,35996,45120),('Botataung Pagoda','pagoda',1,40188,47220),('Kaba Aye Pagoda','pagoda',1,35000,17300),
 ('Chaukhtatgyi Pagoda','pagoda',1,37639,32748),('Dala Bridge','bridge',1,31290,46700),('City Hall','hall',1,36330,44950),('Secretariat','hall',1,38250,44740),
 ('Central Station','hall',1,36800,42700),('Strand Hotel','hall',0,37260,46680),('Independence Monument','hall',0,36225,45552),('National Museum','hall',0,30695,40367),
 ('Martyrs\' Mausoleum','hall',0,32427,35820),('Yangon University','hall',0,28190,27750),('Karaweik','hall',1,38935,38217),('Central Fire Station','hall',0,35908,44576),
 ('Waziya Cinema','hall',0,36310,43588),('Bogyoke Aung San Stadium','hall',0,36560,42002),('Thuwunna Stadium','hall',0,44949,29547),
 ('Yangon Zoo','park',0,36177,39142),('People\'s Park','park',0,31500,37500),
 ('Lotte Hotel','hotel',0,29135,21880),('Melia','hotel',0,34690,27740),('Central Boulevard','mall',0,35100,25250),
 ('Junction City','mall',1,34487,43593),('Sule Square','mall',1,35877,44119),('Junction Square','mall',1,27075,30931),('Hledan Center','mall',1,26850,27927),
 ('Times City','mall',1,26400,31150),('Dagon Centre','mall',0,29354,35266),('Taw Win Centre','mall',0,30608,41617),('City Mall St John','mall',0,31372,42291),
 ('Ocean Tamwe','mall',0,39741,32890),('Tamwe Plaza','mall',0,41306,32965),('Gamone Pwint','mall',0,38136,45950),('Yuzana Plaza','mall',0,41466,38666),
 ('United Living Mall','mall',0,40572,37336),('Inno City','mall',0,38754,18703),('Junction Zawana','mall',0,45405,27456),('Waizayantar Center','mall',0,43213,28544),
 ('AKK Shopping Center','mall',0,46479,26916),('City Mall Thingangyun','mall',0,48856,17168),('Culture Valley','mall',0,31660,37157),
]
big = [LineString([geo.world(*q) for q in r['p']]) for r in json.load(open('build/osm_ygn/roads.json', encoding='utf-8'))['roads'] if r['t'].get('highway') in ('primary','secondary','tertiary','residential','unclassified','trunk') and len(r['p']) > 1]
T = STRtree(big)
for n, k, b, x, z in P:
    q = nearest_points(Point(x, z), big[T.nearest(Point(x, z))])[1]
    if k == 'bridge': q = Point(31500, 45690)
    print('%s;%s;%d;%d;%d;%.0f;%.0f' % (n, k, b, x, z, q.x, q.y))
from PIL import Image, ImageDraw
S = 8; W = Image.new('RGBA', (512 * S, 128 * S)); d = ImageDraw.Draw(W); U = 128 / 24 * S
def sh(i, pts):                      # white shape with the kit's dark outline (24-unit drawing)
    p = [((i * 24 + x) * U, y * U) for x, y in pts]
    return p
shapes = [
 [[(12,2),(12.7,6),(13.6,8),(15.2,11),(17.6,13.6),(18.2,15.4),(19.4,15.4),(19.4,17.2),(21,17.2),(21,19),(22.4,19),(22.4,21.4),(1.6,21.4),(1.6,19),(3,19),(3,17.2),(4.6,17.2),(4.6,15.4),(5.8,15.4),(6.4,13.6),(8.8,11),(10.4,8),(11.3,6)]],
 [[(6.6,3),(8.2,3),(8.2,14.6),(15.8,14.6),(15.8,3),(17.4,3),(17.4,14.6),(22.5,14.6),(22.5,17),(17.4,17),(17.4,21.5),(15.8,21.5),(15.8,17),(8.2,17),(8.2,21.5),(6.6,21.5),(6.6,17),(1.5,17),(1.5,14.6),(6.6,14.6)],
  [(7.4,4),(8.6,4),(14.2,14.8),(12.9,14.8)],[(7.4,4),(6.4,4),(1.5,14),(2.8,14.8)],[(16.6,4),(15.4,4),(9.8,14.8),(11.1,14.8)],[(16.6,4),(17.6,4),(22.5,14),(21.2,14.8)]],
 [[(12,2.5),(22,8),(22,10),(2,10),(2,8)],[(3.4,11.2),(6.2,11.2),(6.2,18),(3.4,18)],[(8,11.2),(10.8,11.2),(10.8,18),(8,18)],[(13.2,11.2),(16,11.2),(16,18),(13.2,18)],[(17.8,11.2),(20.6,11.2),(20.6,18),(17.8,18)],[(2,19),(22,19),(22,21.5),(2,21.5)]],
 [[(12 + 8.6 * math.cos(a / 30 * math.pi) * (1 + .07 * math.cos(a / 30 * math.pi * 7)), 9.6 + 7 * math.sin(a / 30 * math.pi) * (1 + .07 * math.cos(a / 30 * math.pi * 7))) for a in range(60)], [(10.6,15),(13.4,15),(13.8,21.8),(10.2,21.8)]],
]
for i, g in enumerate(shapes):
    for pts in g: d.line(sh(i, pts) + sh(i, pts)[:2], fill=(14, 17, 23, 255), width=int(1.7 * U), joint='curve')
for i, g in enumerate(shapes):
    for pts in g: d.polygon(sh(i, pts), fill=(255, 255, 255, 255))
W.resize((512, 128), Image.LANCZOS).save('imports/sync/map_signs.png')
v = Image.new('RGB', (1024, 256), (120, 84, 40)); v.paste(W.resize((1024, 256), Image.LANCZOS), (0, 0), W.resize((1024, 256), Image.LANCZOS)); v.save(os.path.join(os.environ['TEMP'], 'signs.png'))

"""The township of Dala on the drawn map (houses, lanes, ponds, the roads that go on): run after minimap_dala.py and dala_town33*.py.
    python tools/yangon/city/minimap_dala_town.py  ->  imports/sync/minimap_1to1/dala/town_*.png (four)"""
import json, math, os, pickle, sys
sys.path[:0] = ['build/swarm31/dalatown']
from PIL import Image, ImageDraw
D = pickle.load(open('build/swarm31/dalatown/work/plan.pkl', 'rb')); H = pickle.load(open('build/swarm31/dalatown/work/out.pkl', 'rb'))['H']
RD = json.load(open('build/swarm31/dalatown/work/osm_roads.json')); R = 'imports/sync/minimap_1to1/dala/'
HOUSE, WATER, LANE, ROAD = (60, 68, 84), (14, 36, 64), (74, 84, 90), (156, 164, 180)
geoms = lambda g: getattr(g, 'geoms', [g])
def town(name, spp, x0, z0):
    old = Image.open(R + name if os.path.exists(R + name) else R[:-5] + name).convert('RGB'); SS = 4; k = SS / spp
    im = old.resize((1024 * SS, 512 * SS), Image.LANCZOS); d = ImageDraw.Draw(im); P = lambda pts: [((p[0] - x0) * k, (p[1] - z0) * k) for p in pts]
    for g in geoms(D['pond_u']):
        if g.area > 1500: d.polygon(P(g.exterior.coords), fill=WATER)
    if spp < 8:
        for r in RD:
            if max(p[0] for p in r['p']) > 29000 and min(p[0] for p in r['p']) > 27800: d.line(P(r['p']), fill=LANE, width=round(9 * k), joint='curve')
    for h in H:
        if spp > 8 and h['l'] * h['w'] < 700: continue
        c, s = math.cos(h['t']), math.sin(h['t']); l, w = h['l'] / 2, h['w'] / 2
        d.polygon(P([(h['x'] + c * a - s * b, h['z'] + s * a + c * b) for a, b in ((-l, -w), (l, -w), (l, w), (-l, w))]), fill=HOUSE)
    for g in geoms(D['NEW']): d.polygon(P(g.exterior.coords), fill=ROAD)
    im = im.resize((1024, 512), Image.LANCZOS)
    a, b = im.load(), old.load() # the big road, the toll and the station lie on top
    for y in range(512):
        for x in range(1024):
            if b[x, y][0] > 120: a[x, y] = b[x, y]
    im.save(R + 'town_' + name)
town('d_2_13.png', 5, 16273 + 2 * 5120, 15108 + 13 * 2560)
town('d_3_13.png', 5, 16273 + 3 * 5120, 15108 + 13 * 2560)
town('o_1_4.png', 16, 16273 + 16384, 15108 + 4 * 8192)
town('o_0_4.png', 16, 16273, 15108 + 4 * 8192)

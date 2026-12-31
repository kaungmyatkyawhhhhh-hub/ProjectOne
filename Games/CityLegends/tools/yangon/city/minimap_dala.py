"""The Dala side on the drawn map (1 Jan 2027, owner: "there is no map at the dala side"). minimap_1to1.py stops at the last district
(z 48704); the bridge road, the toll plaza and the petrol station lie south of it. This paints them on the pictures that already reach
there (d_2_13, o_0_4), from the road boxes of the game itself (build/swarm31/dala/map_boxes.txt: x,z,width,length,yaw).
    python tools/yangon/city/minimap_dala.py   -> imports/sync/minimap_1to1/dala/*.png"""
import math, os
from PIL import Image, ImageDraw
D = 'imports/sync/minimap_1to1/'
ROUTE, STREET, EDGE, PAVE = (222, 184, 98), (156, 164, 180), (12, 14, 18), (64, 68, 80)
B, BE = (60, 68, 84), (92, 102, 122)
GREEN, GREEN_EDGE = (36, 60, 44), (44, 72, 52)
boxes = [tuple(map(float, b.split(','))) for b in open('build/swarm31/dala/map_boxes.txt').read().strip().split(';')]
roads = [b for b in boxes if b[1] > 48560 or (abs(b[0] - 30845) < 40 and b[2] > 55)]
SS = 4
def corners(x, z, w, l, a, g=0):
    s, c = math.sin(a), math.cos(a)
    return [(x + u * c + v * s, z - u * s + v * c) for u, v in ((-w/2-g, -l/2-g), (w/2+g, -l/2-g), (w/2+g, l/2+g), (-w/2-g, l/2+g))]
def paint(src, spp, x0, z0):
    im = Image.open(D + src).convert('RGB').resize((1024 * SS, 512 * SS), Image.LANCZOS)
    d = ImageDraw.Draw(im); k = SS / spp
    P = lambda pts: [((x - x0) * k, (z - z0) * k) for x, z in pts]
    more = 1 if spp < 8 else 2.2  # (a road stays visible on the overview)
    for g, col in ((16 * more, EDGE), (13 * more, PAVE), (3 * more, ROUTE)):
        for x, z, w, l, a in roads:
            d.polygon(P(corners(x, z, w, l, a, g if col != ROUTE else 0)), fill=EDGE if col == EDGE else (PAVE if col == PAVE else ROUTE))
    for x, z, w, l in ((30795, 50405, 126, 30), (30874, 50701, 60, 50)):  # the toll roof, the station's roof
        d.polygon(P(corners(x, z, w, l, -.18)), fill=BE); d.polygon(P(corners(x, z, w - 6, l - 6, -.18)), fill=B)
    im = im.resize((1024, 512), Image.LANCZOS); im.save(D + 'dala/' + src); return im
a = paint('d_2_13.png', 5, 16273 + 2 * 5120, 15108 + 13 * 2560)
b = paint('o_0_4.png', 16, 16273, 15108 + 4 * 8192)
W = Image.new('RGB', (1024, 1044)); W.paste(a, (0, 0)); W.paste(b, (0, 532)); W.save(os.path.join(os.environ.get('TEMP', '.'), 'dala_map.png'))

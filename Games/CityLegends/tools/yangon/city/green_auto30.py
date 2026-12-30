"""green_auto30.py (31 Dec 2026): Green Auto Car Sale Center, 115/B University Avenue Road, from its photos.
    sh tools/swarm/slot.sh python tools/yangon/city/green_auto30.py
-> imports/sync/landmarks/ga30/new.glb + build/famous30/cars/green_auto/place.json (world studs)"""
import json, os, re
from ga30_kit import *
from ga30_shed import shed_steel, roof, net, lamps
from glb import write_glb, check_glb
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
H0, HF, HC = 8.75, 3.97, .95                # under the sign, the sign's panels, the sloped strip on top (measured in panels)


def fascia(k):
    e = UL + WID
    k.box((UL + .05, H0 + .05, -1.2), (e - .05, H0 + HF + .5, -.1), 'dark', (255, 255, 255), skip='lr')   # what shows in the joints
    k.quad((UL, H0, -1.25), (UL, H0, 0), (UL, H0 + HF, 0), (UL, H0 + HF, -1.25), 'panel'); k.quad((e, H0, 0), (e, H0, -1.25), (e, H0 + HF, -1.25), (e, H0 + HF, 0), 'panel')
    for i in range(11):
        a, b = UL + i * P + .022, min(UL + (i + 1) * P, e) - .022; f = (i * 5 % 11) / 11 * .5; r = (f, 0, f + .5, 1) if i % 2 else (f + .5, 0, f, 1); tone = 255 - i * 7 % 5 * 2
        k.box((a, H0, -.1), (b, H0 + HF, 0), 'panel', (tone,) * 3, skip='kt', r=r)
        y0, y1, out = H0 + HF + .01, H0 + HF + HC, .42                          # the strip: stands out below, leans back to the top
        k.quad((a, y0, out), (b, y0, out), (b, y1, .05), (a, y1, .05), 'panel', (r[0], .0, r[2], .3), (tone,) * 3)
        k.quad((a, y0, 0), (b, y0, 0), (b, y0, out), (a, y0, out), 'panel', (r[0], .3, r[2], .4), (205, 208, 212))
        k.quad((a, y1, .05), (b, y1, .05), (b, y1, -1.3), (a, y1, -1.3), 'panel', (r[0], .0, r[2], .4), (225, 225, 225))
    for x, s in ((UL, -1), (e, 1)):
        q = [(x, H0 + HF, .42), (x, H0 + HF, -1.3), (x, H0 + HF + HC, -1.3), (x, H0 + HF + HC, .05)]
        k.quad(*(q if s > 0 else [q[1], q[0], q[3], q[2]]), 'panel', (0, 0, .4, .3))
    k.quad((e, H0 + HF, -1.3), (UL, H0 + HF, -1.3), (UL, H0 + HF + HC, -1.3), (e, H0 + HF + HC, -1.3), 'panel', (0, 0, 1, .3), (190, 192, 195))
    k.quad((UL, H0 - .02, -1.25), (e, H0 - .02, -1.25), (e, H0 - .02, -.02), (UL, H0 - .02, -.02), 'steel', (0, 0, .5, 1), (120, 122, 125))


def gate_post(k):
    """white fluted post with a stepped cap at the right end (photo 1), a bit of wall behind it"""
    x, z, y0 = 32.9, -1.4, ground(33) - 3
    k.box((x - 1.0, y0, z - 1.0), (x + 1.0, 7.1, z + 1.0), 'white', skip='tb')
    for i in range(4):
        a = x - .86 + i * .46; k.box((a, 1.0, z + 1.0), (a + .34, 6.6, z + 1.1), 'white', (246, 246, 246), skip='k')
    for w, a, b in ((1.18, 7.1, 7.4), (1.4, 7.4, 7.75), (1.62, 7.75, 8.15)): k.box((x - w, a, z - w), (x + w, b, z + w), 'white')
    k.box((x - .45, y0, z - 9), (x + .45, 6.2, z - 1.0), 'white', (214, 212, 206), skip='bf'); k.box((x - .62, 6.2, z - 9.1), (x + .62, 6.5, z - 1.0), 'coping', skip='f')


def floors(k):
    n, m = 6, 7; da, dd = WID / n, DEPTH / m                                    # shed floor: worn concrete, red tiles in the right bay at the back
    for i in range(n):
        for j in range(m):
            c = 'red' if i >= 4 and j >= 4 else 'conc'; q = [shed(i * da, 0, (j + 1) * dd), shed((i + 1) * da, 0, (j + 1) * dd), shed((i + 1) * da, 0, j * dd), shed(i * da, 0, j * dd)]
            q = [(p[0], ground(p[0]) + .03, p[2]) for p in (q[3], q[2], q[1], q[0])]
            r = (0, 0, 1, 1) if (i + j) % 2 or c == 'red' else (1, 1, 0, 0); k.quad(*q, c, r)
    for a, e in ((.12, 0), (WID, 1)):                                          # the floor's sides go down into the ground
        p, q = shed(a, 0, 0), shed(a, 0, DEPTH + .3); p, q = (p, q) if e else (q, p); h = lambda z, y: (z[0], ground(z[0]) + y, z[2]); k.quad(h(p, -4), h(q, -4), h(q, .03), h(p, .03), 'coping')
    for j in range(8):                                                       # the red-brown drain grate across the shed's mouth
        a, b = .4 + j * (WID - .8) / 8, .4 + (j + 1) * (WID - .8) / 8; g = lambda a, d: (lambda p: (p[0], ground(p[0]) + .09, p[2]))(shed(a, 0, d))
        k.raw(g(a, 3.6), g(b, 3.6), g(b, 2.6), g(a, 2.6), [uv('drain', 1, 0), uv('drain', 1, 1), uv('drain', 0, 1), uv('drain', 0, 0)])


def forecourt(k):
    left = shed(0, 0, 19)[0]
    poly = shapely.Polygon([(-43.9, -19), (1.55, 24.9), (8.6, 28.95), (13.7, 30.75), (17.9, 31.55), (36, 31.5), (36, 0), (UL, 0), (left, -19)])
    k.flat(poly, lambda u, v: ground(u), 12.0)
    c = list(shapely.orient_polygons(poly).exterior.coords)
    for (a, b), (d, e) in zip(c, c[1:]):                                      # its edge goes down into the ground
        k.raw((a, ground(a) - 5, b), (d, ground(d) - 5, e), (d, ground(d), e), (a, ground(a), b), [(0, .4), (1, .4), (1, 0), (0, 0)], (150, 146, 138))


def letters(k):
    from matplotlib.textpath import TextPath
    from matplotlib.font_manager import FontProperties
    tp = TextPath((0, 0), 'GREEN AUTO CAR SALE CENTER', size=100, prop=FontProperties(fname='C:/Windows/Fonts/arialbd.ttf')); tp.interpolation_steps = 1
    g = shapely.Polygon()
    for q in tp.to_polygons(closed_only=True): g = g.symmetric_difference(shapely.Polygon(q).buffer(0))
    g = g.simplify(1.6); x0, y0, x1, y1 = g.bounds; u0, u1, b, h = UL + 2.35 * P, UL + 7.85 * P, H0 + .47 * HF, .215 * HF
    T = lambda x, y: (u0 + (x - x0) / (x1 - x0) * (u1 - u0), b + (y - y0) / (y1 - y0) * h); print('letters stretched x/y', round((u1 - u0) / (x1 - x0) / (h / (y1 - y0)), 2))
    z0, z1 = .02, .24; lg = [(.25, .5)] * 4
    for t in shapely.get_parts(shapely.constrained_delaunay_triangles(g)):
        c = [T(*p) for p in list(shapely.orient_polygons(t).exterior.coords)[:3]]; a = (c[1][0] - c[0][0]) * (c[2][1] - c[0][1]) - (c[1][1] - c[0][1]) * (c[2][0] - c[0][0])
        if a < 0: c = [c[0], c[2], c[1]]
        k.m.tri(*[W((x, y, z1)) for x, y in c], *lg[:3], WHITE)
    for p in shapely.get_parts(g):
        p = shapely.orient_polygons(p)
        for r in [p.exterior, *p.interiors]:
            r = [T(*q) for q in r.coords]
            for (a, y), (c, z) in zip(r, r[1:]): k.raw((a, y, z0), (c, z, z0), (c, z, z1), (a, y, z1), lg, (150, 150, 150))


# the four show cars that stand there now: (which: 1 = the farthest to the right today ... 4), place u v, nose turned from 'to the road' (degrees, + = to the right)
CARS = [('Traffic_F_toyoka_lc200', 3, 24.6, .3, 6), ('Traffic_E_toyoka_crown', 2, 13.2, -.8, -7), ('Traffic_F_toyoka_lc300', 1, 1.0, -27, 24), ('Traffic_B_toyoka_alfard', 4, -24.4, -13.5, -90)]


def main():
    K = {n: Kit() for n in ('BDY', 'ROF', 'CLR', 'NET', 'PAV', 'LIT')}
    fascia(K['BDY']); gate_post(K['BDY']); floors(K['BDY']); shed_steel(K['BDY']); roof(K['ROF'], K['CLR'], K['BDY']); net(K['NET'], K['BDY']); forecourt(K['PAV']); letters(K['LIT']); lamps(K['LIT'], K['BDY'])
    out = os.path.join(ROOT, 'imports', 'sync', 'landmarks', 'ga30'); os.makedirs(out, exist_ok=True)
    info = write_glb(os.path.join(out, 'new.glb'), [('GA30_' + n, k.m) for n, k in K.items()]); print(check_glb(os.path.join(out, 'new.glb'), info))
    json.dump(dict(origin=[O[0], YB, O[1]], yaw_deg=27, cars=CARS, new=[dict(n=n, c=[round(x, 3) for x in i['centre']], s=[round(x, 3) for x in i['size']], tris=i['tris']) for n, i in info.items()]),
              open(os.path.join(ROOT, 'build', 'famous30', 'cars', 'green_auto', 'place.json'), 'w'), indent=1)
    lua = os.path.join(ROOT, 'tools', 'yangon', 'GreenAuto30.luau'); t = open(lua, encoding='utf-8').read(); f = lambda v: '{' + ','.join('%.3f' % x for x in v) + '}'
    new = '{' + ','.join('%s={%s,%s}' % (n[5:], f(i['centre']), f(i['size'])) for n, i in info.items()) + '}'
    open(lua, 'w', encoding='utf-8', newline='\n').write(re.sub(r'(--\[\[NEW\]\] ).*', lambda m: m.group(1) + new, t, count=1))
    for n, i in info.items(): print(n, i['tris'], [round(x, 1) for x in i['size']])
    print('total', sum(i['tris'] for i in info.values()))


if __name__ == '__main__': main()

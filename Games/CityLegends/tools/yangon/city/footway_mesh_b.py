"""footway_mesh_b.py (28 Dec 2026): the second half of footway_mesh.py: plants, baskets, bottles, board and bicycle, power box; writes the glb."""
from footway_mesh import *


def cards(k, x, y, z, w, h, cell, n=3, a0=0., lean=.10):
    """crossed cut-out cards, each leaning a little its own way; both sides"""
    for i in range(n):
        M = k.M; k.M = M @ turn(a0 + math.pi * i / n, at=(x, y, z)) @ turn(x=lean * (1 if i % 2 else -1))
        up = [(.25 * s, .55, -.8) for s in (1, 1, -1, -1)]
        k.quad((w / 2, h, 0), (-w / 2, h, 0), (-w / 2, 0, 0), (w / 2, 0, 0), cell, two=.004, nm=[up[0], up[1], up[2], up[3]], leaf=True); k.M = M


def pot(k, x, z, r, h, cell, n=9):
    k.lathe([(r * .90, h), (r, h), (r * 1.02, h * .82), (r * .90, h * .78), (r * .70, 0)], n, cell, (x, 0, z), wrap=2, v=[.02, .06, .19, .24, 1]); k.cap(r * .91, h - .03, n, 'soil', (x, 0, z))


def plants():
    k = Kit()
    for x, z, r, h, c, cell, w, t, n in ((-.86, -.30, .19, .32, 'pot1', 'p_palm', 1.02, 1.30, 4), (-.33, -.26, .16, .27, 'pot2', 'p_croton', .72, .96, 3), (.20, -.30, .19, .33, 'pot1', 'p_croton', .92, 1.16, 4),
                                          (-.60, -.80, .14, .22, 'pot3', 'p_snake', .56, .72, 3), (-.10, -.82, .13, .20, 'pot1', 'p_flower', .60, .70, 3)):
        pot(k, x, z, r, h, c); cards(k, x, h - .05, z, w, t, cell, n, R.uniform(0, 1))
    k.box((.44, 0, -.86), (1.06, .27, -.46), 'white', 'tb'); k.quad((1.04, .25, -.48), (.46, .25, -.48), (.46, .25, -.84), (1.04, .25, -.84), 'soil')    # a foam box as a planter
    for a, b, c, d in ((.44, -.86, 1.06, -.835), (.44, -.485, 1.06, -.46), (.44, -.835, .465, -.485), (1.035, -.835, 1.06, -.485)):
        k.quad((c, .27, d), (a, .27, d), (a, .27, b), (c, .27, b), 'white', (.1, .1, .9, .3))
    cards(k, .62, .22, -.66, .62, .74, 'p_flower', 3, .4); cards(k, .90, .22, -.64, .58, .66, 'p_snake', 3, .9)
    pot(k, .80, -.20, .13, .24, 'pot2', 8); cards(k, .80, .19, -.20, .56, .72, 'p_croton', 3, .2)
    return k


def baskets():
    k = Kit()
    def tub(x, y, z, r, h, wall, fill, up=.07, n=9):
        k.lathe([(r, h), (r * .78, 0)], n, wall, (x, y, z), wrap=1); k.lathe([(r * 1.05, h + .012), (r, h - .025)], n, wall, (x, y, z), v=[0, .12])
        k.lathe([(r * .94, h - .03), (r * 1.05, h + .012)], n, wall, (x, y, z), v=[.12, 0], sharp=True)
        k.cap(r * .96, h - .03, n, fill, (x, y, z), up)
    for x, c in ((-.78, 'r'), (-.18, 'g')):
        k.stool(x, -.28, .1, .40, c)
    k.crate(.52, -.27, .56, .36, .34, 'crate1'); k.box((.20, .34 + G, -.47), (.84, .385, -.07), 'plank', 'b')
    tub(-.78, .415, -.28, .25, .15, 'tubb', 'mango', .09); tub(-.18, .415, -.28, .25, .15, 'tubr', 'lime', .08); tub(.52, .388, -.27, .24, .18, 'basket', 'banana', .09)
    tub(-.88, 0, -.92, .28, .24, 'basket', 'tomato', .09); tub(-.30, 0, -.94, .26, .22, 'basket', 'aubergine', .08); tub(.27, 0, -.95, .25, .22, 'tubb', 'onion', .08); tub(.82, 0, -.92, .27, .24, 'basket', 'greens', .12)
    k.crate(1.02, -.33, .30, .34, .28, 'crate2', a=.1); k.cap(.17, .25, 6, 'chilli', (1.02, 0, -.33), .04)
    return k


def bottles():
    k = Kit()
    prof = [(.027, .490), (.029, .445), (.040, .43), (.118, .375), (.135, .335), (.135, .02), (.118, 0)]
    def jar(x, y, z, a):
        M = k.M; k.M = M @ turn(a, at=(x, y, z)); k.lathe(prof, 7, 'bottle', v=[1 - q / .49 * .985 for _, q in prof]); k.cap(.027, .49, 5, 'white'); k.M = M
    for x in (-.86, -.545, -.23): jar(x, .13, -.27, x * 7)
    for x in (-.80, -.40): jar(x, .755, -.27, x * 5)
    jar(-.55, 0, -.72, .4)
    for x in (-1.04, -.05):                                                            # the angle-iron rack
        for z in (-.44, -.10):
            k.box((x - .016, 0, z - .016), (x + .016, .80, z + .016), 'pipe', 'tb', r=(0, 0, .2, 1))
    for y in (.095, .72):
        k.box((-1.055, y, -.455), (-.035, y + .03, -.085), 'steel')
    # a white plastic chair
    M = k.M; k.M = M @ turn(.35, at=(.62, 0, -.62)); w = .22
    k.quad((w, .44, .20), (-w, .44, .20), (-w, .42, -.22), (w, .42, -.22), 'white', two=.03)
    for s in (1, -1):
        for z, e in ((-.21, -.05), (.19, .06)):
            k.tube((s * (w - .01), .43, z), (s * (w + .035), 0, z + e), .022, 'white', 4, .017)
        k.tube((s * (w + .015), .43, -.20), (s * (w + .03), .66, -.17), .018, 'white', 4); k.quad((s * w + .05, .675, .25), (s * w - .02, .675, .25), (s * w - .01, .665, -.21), (s * w + .06, .665, -.21), 'white', (0, 0, .3, 1), two=.02)
        k.quad((s * (w + .005), .42, .18 * s), (s * (w + .005), .42, -.2 * s), (s * (w + .005), .36, -.2 * s), (s * (w + .005), .36, .18 * s), 'white', (0, .4, 1, .8), two=G)
    k.quad((w, .42, -.222), (-w, .42, -.222), (-w, .35, -.222), (w, .35, -.222), 'white', (0, .4, 1, .8), two=G)
    X = [(.27, .22), (.10, .275), (-.10, .275), (-.27, .22)]
    for i in range(3):
        (a, za), (b, zb) = X[i], X[i + 1]
        k.quad((a, .88, za + .07), (b, .88, zb + .07), (b * .85, .43, zb - .03), (a * .85, .43, za - .03), 'chair', (i / 3, 0, (i + 1) / 3, 1), two=G)
    k.M = M
    return k


def bicycle(k):
    """along the wall, leaning on it; the front wheel to -x (the viewer's right)"""
    T = lambda a, b, r=.014, c='bike', n=4: k.tube((-a[0], a[1], a[2] if len(a) > 2 else 0), (-b[0], b[1], b[2] if len(b) > 2 else 0), r, c, n)
    for x in (.53, -.52):
        r = .335
        k.quad((r - x, 2 * r, -.014), (-r - x, 2 * r, -.014), (-r - x, 0, -.014), (r - x, 0, -.014), 'wheel', two=.028)
        n = 12; p = [(-x + math.cos(2 * math.pi * i / n + .26) * r * .955, r + math.sin(2 * math.pi * i / n + .26) * r * .955) for i in range(n + 1)]
        for i in range(n):
            (a, b), (c, d) = p[i], p[i + 1]; k.quad((c, d, .014), (a, b, .014), (a, b, -.014), (c, d, -.014), 'black', (0, 0, .4, .4))
        q = [(-x + math.cos(t) * .365, r + math.sin(t) * .365) for t in np.linspace(.35, 2.6, 5)]
        for i in range(4):
            (a, b), (c, d) = q[i], q[i + 1]; k.quad((c, d, .03), (a, b, .03), (a, b, -.03), (c, d, -.03), 'bike', two=G)
    bb, st, hd, hb, rh, fh = (-.06, .29), (-.20, .78), (.32, .86), (.35, .72), (-.52, .335), (.53, .335)
    T(bb, st, .017); T(st, (.325, .82), .016); T(hb, bb, .018); T(hd, hb, .02, n=5)
    for z in (-.05, .05):
        T((*st, 0), (*rh, z), .009, n=3); T((*bb, 0), (*rh, z), .010, n=3); T((*hb, 0), (*fh, z), .012, n=3)
    T(st, (-.225, .88), .013, 'steel'); T(hd, (.30, .99), .013, 'steel'); T((.30, .99, -.27), (.30, .99, .27), .012, 'steel'); T((.30, .99, -.27), (.17, .97, -.29), .017, 'black'); T((.30, .99, .27), (.17, .97, .29), .017, 'black')
    k.box((.09, .88, -.07), (.33, .93, .07), 'black'); k.box((.36, .73, -.075), (.82, .745, .075), 'steel')
    k.quad((.52, .40, -.055), (.02, .39, -.055), (.02, .25, -.055), (.52, .29, -.055), 'bike', two=G); T((-.06, .29, -.10), (.05, .17, -.10), .010, 'steel', 3); k.box((-.10, .155, -.19), (.0, .175, -.10), 'black')
    k.box((-.71, .70, -.16), (-.40, .92, .10), 'basket', 'tb'); k.quad((-.41, .73, .09), (-.70, .73, .09), (-.70, .73, -.15), (-.41, .73, -.15), 'card')
    k.quad((-.41, .91, .09), (-.70, .91, .09), (-.70, .73, .09), (-.41, .73, .09), 'basket'); T((.38, .71), (.68, .71), .012, 'steel', 3)
    for z in (-.06, .06):                                                          # stays: basket and carrier stand on the hubs
        T((.62, .70, z), (*fh, z), .007, 'steel', 3); T((-.74, .735, z), (*rh, z), .007, 'steel', 3)
    T((-.36, .74), (-.22, .72), .009, 'steel', 3)


def sign():
    k = Kit(); M = k.M
    k.M = M @ turn(.0, at=(.62, 0, -.44)) @ turn(x=.16); bicycle(k)
    B = M @ turn(-.22, at=(-.98, 0, -.78))
    for s, cell in ((1, 'bd1'), (-1, 'bd2')):
        k.M = B @ turn(0 if s > 0 else math.pi) @ turn(x=-.17 * -1, at=(0, 0, -.235))
        k.box((-.30, .06, -.012), (.30, 1.26, .012), 'leg', 'fk'); k.quad((.30, 1.26, -.012), (-.30, 1.26, -.012), (-.30, .06, -.012), (.30, .06, -.012), cell)
        k.quad((-.30, 1.26, .012), (.30, 1.26, .012), (.30, .06, .012), (-.30, .06, .012), 'wood')
        for x in (-.27, .27): k.box((x - .018, 0, -.010), (x + .018, .06, .010), 'leg', 't')
    k.M = M
    return k


def powerbox():
    k = Kit()
    k.box((-.58, 0, -.66), (.58, .16, -.08), 'conc', 'b'); k.box((-.50, .16 + G, -.58), (.50, 1.44, -.14), 'pows', 'bt', front='powf')
    a, b = (.56, -.64), (-.56, -.08)                                                    # a roof that falls to the street
    k.quad((a[0], 1.55, b[1]), (b[0], 1.55, b[1]), (b[0], 1.49, a[1]), (a[0], 1.49, a[1]), 'pipe', (0, 0, 1, 1)); k.quad((a[0], 1.49, a[1]), (b[0], 1.49, a[1]), (b[0], 1.44, a[1]), (a[0], 1.44, a[1]), 'pipe', (0, .3, 1, .5))
    k.quad((a[0], 1.55, b[1]), (a[0], 1.49, a[1]), (a[0], 1.44, a[1]), (a[0], 1.44, b[1]), 'pipe', (0, .3, 1, .5)); k.quad((b[0], 1.49, a[1]), (b[0], 1.55, b[1]), (b[0], 1.44, b[1]), (b[0], 1.44, a[1]), 'pipe', (0, .3, 1, .5))
    k.quad((a[0], 1.44, a[1]), (b[0], 1.44, a[1]), (b[0], 1.44, b[1]), (a[0], 1.44, b[1]), 'pipe', (0, .3, 1, .5))
    k.box((-.065, .74, -.61), (-.035, .90, -.585), 'steel', 'k')
    for z in (-.40,):                                                                 # a small meter box on its side
        k.box((.50 + G, .72, -.52), (.72, 1.16, -.24), 'steel', '', front='pows', r=(0, 0, 1, 1)); k.box((.50 + G, 1.16 + .001, -.545), (.745, 1.19, -.22), 'pipe')
    for x, r in ((-.62, .032), (-.70, .024)):
        k.tube((x, 0, -.13), (x, 2.55, -.13), r, 'pipe', 6); k.tube((x, 2.55, -.13), (x - .02, 2.68, -.01), r, 'pipe', 6)
    k.tube((.61, 0, -.38), (.61, .72, -.38), .024, 'pipe', 6)
    for y in (.6, 1.7): k.box((-.75, y, -.17), (-.57, y + .035, -.075), 'steel', 'k')
    k.tube((.44, 1.47, -.13), (.52, 2.40, -.02), .011, 'black', 3); k.tube((.40, 1.47, -.13), (.36, 2.45, -.02), .009, 'black', 3)
    return k


if __name__ == '__main__':
    L = [('FTW_tea', tea()), ('FTW_snack', snack()), ('FTW_cart', cart()), ('FTW_plants', plants()), ('FTW_baskets', baskets()), ('FTW_bottles', bottles()), ('FTW_board', sign()), ('FTW_power', powerbox())]
    info = {}
    for n, k in L:
        k.v = [np.array((q[0], q[1], min(q[2], -.004 - .0001 * (i % 7)))) for i, q in enumerate(k.v)]        # nothing stands in the wall (leaf tips, a stool's foot)
        V = np.array(k.v) * S; lo, hi = V.min(0), V.max(0); info[n] = dict(tris=len(k.f), lo=lo.round(3).tolist(), hi=hi.round(3).tolist())
        print('%-12s %4d triangles  w %.2f  h %.2f  z %.2f to %.2f m%s' % (n, len(k.f), (hi - lo)[0] / 3, hi[1] / 3, lo[2] / 3, hi[2] / 3, '' if len(k.f) <= 700 else '  TOO MANY'))
    json.dump(info, open(os.path.join(ROOT, 'build', 'dress28', 'footway', 'size.json'), 'w'), indent=1)
    write(L, os.path.join(ROOT, 'imports', 'sync', 'dress28', 'footway.glb'))

"""Kite, the small pistol: our own design. Parts: Kite (frame, barrel, grips), KiteSlide, KiteTrigger, KiteHammer, KiteMag."""
from shape import *
import look
AXIS = 5.6                       # height of the barrel
G0, G1 = (-.35, 3.2), (.62, -5.1)      # the middle line of the grip, top and bottom (z, y)
SLOPE = (G1[0] - G0[0]) / (G1[1] - G0[1])
gz = lambda y, d=0.: G0[0] + (y - G0[1]) * SLOPE + d
TRAVEL = 2.7


def materials():
    B = (.094, .094, .097); W = (.46, .45, .43)
    look.make('steel', look.metal(B, W, (.29, .44), .74, .27, .4, seed=1))                       # the frame: blued, handled a lot
    look.make('slide', look.metal((.081, .081, .085), W, (.23, .36), .76, .25, .5, seed=4, brush=(14, .5, 14), rub=(-12.6, -16.2, .16)))   # the slide: polished along its length
    look.make('matt', look.metal((.045, .046, .049), (.30, .29, .28), (.48, .6), .38, .33, .15, grain=.0022, seed=7))          # blasted top, sights, serrations
    look.make('bare', look.metal((.43, .42, .405), (.62, .61, .59), (.24, .36), .45, .2, .7, tint=(.30, .27, .235), seed=3, brush=(10, 10, 10)))   # barrel, trigger, hammer sides
    look.make('screw', look.metal((.15, .15, .155), (.5, .49, .47), (.28, .4), .62, .26, .5, seed=9))
    look.make('brass', look.metal((.62, .40, .145), (.86, .66, .33), (.27, .42), .5, .22, .7, tint=(.30, .19, .085), seed=5))
    look.make('teak', look.wood((.135, .050, .020), (.30, .125, .048), line=SLOPE)); look.make('check', look.wood((.125, .046, .018), (.27, .110, .042), check=.185, line=SLOPE))
    look.make('poly', look.plastic((.022, .022, .024), light=(.10, .10, .10)))
    look.make('dot', look.flat((.75, .74, .68), .45)); look.make('red', look.flat((.62, .03, .02), .4)); look.make('inner', look.flat((.016, .016, .018), .55, .6))


def frame():
    f = slab([(-15.35, 3.95, 1), (1.75, 3.95, 1), (2.35, 3.93), (2.98, 3.72), (3.02, 3.5), (2.55, 3.36), (1.95, 2.9), (1.55, 2.2), (1.3, 1.9, 1), (-3.0, 1.55, 1), (-3.7, 2.55), (-4.3, 2.82, 1), (-9.7, 2.86, 1), (-10.6, 2.72), (-11.2, 2.8, 1), (-15.15, 3.0, 1), (-15.4, 3.2, 1)], -1.02, 1.02, .14, res=1, n=3)
    rear = slab([(-10.3, 3.95, 1), (1.7, 3.95, 1), (2.0, 3.5), (1.7, 2.6), (1.5, 2.1, 1), (-3.1, 1.8, 1), (-3.9, 2.78), (-4.6, 2.98, 1), (-9.2, 3.0, 1), (-10.0, 3.3)], -1.17, 1.17, .1, n=4)
    guard = slab([(-10.75, 2.95, 1), (-9.95, 2.3), (-9.72, 1.5), (-9.42, .72), (-8.4, .28), (-6.6, .16), (-4.6, .32), (-3.4, .66), (-2.2, .7, 1), (-2.2, 3.2, 1), (-10.75, 3.2, 1)], -.62, .62, .13, res=1, n=4,
                 holes=[[(-9.15, 2.0), (-8.75, 2.72), (-7.6, 2.87), (-5.6, 2.86), (-4.55, 2.6), (-4.02, 1.75), (-4.35, .98), (-5.4, .68), (-7.2, .60), (-8.6, .85)]])
    grip = slab([(-3.5, 2.6), (-3.05, 1.5), (-2.62, .6), (-2.38, -.6), (-2.1, -2.2), (-1.72, -4.0), (-1.55, -4.95), (-1.42, -6.2, 1), (2.9, -6.2, 1), (2.86, -4.9), (2.72, -3.6), (2.45, -2.0), (2.02, -.4), (1.66, 1.0), (1.55, 2.2), (1.9, 3.1), (1.2, 3.6), (-2.6, 3.5)], -1.12, 1.12, .52, res=3, n=3)
    f = weld(f, rear, guard, grip); T = math.degrees(math.atan(-SLOPE))
    well = box(-.86, .86, -8.5, .75, gz(-1.5, -1.60), gz(-1.5, 1.46), 'inner'); k = Matrix.Translation(b(0, -1.5, gz(-1.5))) @ Matrix.Rotation(math.atan(SLOPE), 4, 'X') @ Matrix.Translation(-b(0, -1.5, gz(-1.5))); well.data.transform(k)
    f = cut(f, [box(-3, 3, -9, -5.09, -5, 5, 'steel'), well, box(-.42, .42, 2.95, 4.5, .75, 3.4, 'inner'), box(-.36, .36, 2.2, 3.4, -6.7, -4.7, 'inner')])      # magazine well, hammer slot, trigger slot
    # ribs in the front of the grip and of the guard, a flat on the dust cover with one cross slot
    f = cut(f, join([box(-.45, .45, y - .055, y + .055, gz(y, -2.95 - .02 * y), gz(y, -2.12), 'matt') for y in [-.9 - i * .31 for i in range(11)]]))
    f = cut(f, join([box(-2, 2, 2.3, 3.12, -13.62, -13.28, 'steel')]))
    f = join([f, *[box(*sorted((q * .56, q * .70)), 3.85, 4.24, -14.7, .72, 'steel') for q in (-1, 1)]])
    # pins, all with a gap round them
    pins = []
    for z, y, r in ((-5.75, 3.42, .20), (.55, 3.3, .17), (-1.5, 3.25, .13)):
        f = cut(f, [lathe((s * 1.0, y, z), (s, 0, 0), [(r + .035, 0), (r + .035, .4)], 'inner', 10) for s in (-1, 1)])
        for s in (-1, 1): pins.append(lathe((s * .95, y, z), (s, 0, 0), [(r, 0), (r, .19), (r - .04, .225), (r * .45, .225), (r * .38, .17), (0, .17)], 'screw', 12))
    return f, pins


PANEL = [(-1.62, 2.55, 1), (.95, 2.75), (1.28, 2.2), (1.12, 1.5), (1.32, .4), (1.78, -1.2), (2.2, -2.9), (2.32, -4.45, 1), (2.2, -4.72, 1), (-.95, -4.72, 1), (-1.15, -4.5, 1), (-1.5, -2.6), (-1.82, -.7), (-2.2, .9), (-2.35, 1.9)]
INNER = [(-1.55, 2.02), (.35, 2.1), (.78, 1.6), (.72, .9), (.95, .1), (1.38, -1.3), (1.78, -2.9), (1.88, -4.05), (1.72, -4.3), (-.62, -4.3), (-.8, -4.05), (-1.12, -2.4), (-1.42, -.7), (-1.8, .9)]


def shrink(L, d):
    c = V((sum(p[0] for p in L) / len(L), sum(p[1] for p in L) / len(L))); return [(p[0] + (c.x - p[0]) * d / 1.6, p[1] + (c.y - p[1]) * d / 3.2, *p[2:]) for p in L]


def grips():
    out = []; D = [(-.95, 0), (0, 1.25), (.95, 0), (0, -1.25)]; c = (gz(-2.05), -2.05)
    dia = lambda k: [(c[0] + (u * k) - SLOPE * 0 + v * k * SLOPE, c[1] + v * k, 1) for u, v in D]
    for s in (-1, 1):
        X = lambda a, e: (a, e) if s > 0 else (-e, -a)
        p = slab(PANEL, *X(1.06, 1.60), .16, 'teak', res=1, n=4); pocket = slab(INNER, *X(1.50, 2.2), .01, 'teak', res=0, n=4); q = slab(shrink(INNER, .06), *X(1.40, 1.585), .035, 'check', res=0, n=4)
        for o in (p, pocket, q): dome(o, G0, G1, 2.0, .20)
        p = cut(p, pocket)
        hole = slab(dia(.50), *X(1.46, 2.2), .005, 'teak', res=0, n=1); rim = slab(dia(.485), *X(1.40, 1.60), .03, 'brass', res=1, n=1); q = cut(q, hole)      # the kite, in brass
        # two screws, each in its own round seat
        for z, y in ((gz(1.25, -.25), 1.25), (gz(-3.72, .1), -3.72)):
            for o in (q,): cut(o, lathe((s * 1.40, y, z), (s, 0, 0), [(.33, 0), (.33, .8)], 'teak', 12))
            ring = lathe((s * 1.40, y, z), (s, 0, 0), [(.32, 0), (.32, .13), (.27, .165), (.235, .13), (.235, 0)], 'brass', 12); sc = lathe((s * 1.40, y, z), (s, 0, 0), [(.225, 0), (.225, .10), (.17, .145), (0, .16)], 'screw', 12); a = .5 + y * .3
            slot = box(-.3, .3, -.035, .035, -.4, .4, 'inner'); slot.data.transform(Matrix.Translation(b(s * 1.75, y, z)) @ Matrix.Rotation(a, 4, 'X')); out += [ring, cut(sc, slot)]
        out += [p, q, rim]
    return out


def small_parts():
    """Left side: slide stop, safety, the magazine button and the take-down pin; barrel and its rod."""
    L = []
    st = slab([(-6.75, 3.55), (-6.35, 3.85), (-4.6, 3.88), (-3.9, 3.86), (-3.15, 3.88, 1), (-3.05, 3.35), (-3.6, 3.12), (-4.3, 3.36), (-5.6, 3.42), (-6.4, 3.2)], -1.36, -1.20, .035, res=0, n=3); pad = slab([(-4.0, 3.88, 1), (-3.08, 3.88, 1), (-3.02, 3.42, 1), (-3.22, 3.22, 1), (-3.9, 3.22, 1), (-4.05, 3.36, 1)], -1.60, -1.34, .06, n=2)
    L.append(cut(weld(st, pad), join([box(-1.7, -1.55, 3.0, 4.0, z - .035, z + .035, 'matt', turn=12) for z in (-3.86, -3.7, -3.54, -3.38, -3.22)])))
    sf = slab([(-.45, 3.62), (-.2, 3.86), (.75, 3.88), (1.25, 3.7), (1.2, 3.35), (.6, 3.0), (-.1, 3.1)], -1.37, -1.20, .04, res=0, n=3); pd = slab([(-.44, 3.70, 1), (-.28, 3.86, 1), (.40, 3.86, 1), (.44, 3.36, 1), (-.24, 3.30, 1), (-.42, 3.42, 1)], -1.66, -1.35, .07, n=2); L.append(cut(weld(sf, pd), join([box(-1.8, -1.6, 3.2, 4.0, z - .035, z + .035, 'matt') for z in (-.24, -.08, .08, .24)])))
    L.append(lathe((-1.15, 3.6, -.98), (-1, 0, 0), [(.11, 0), (.11, .035), (0, .035)], 'red', 10))
    bt = lathe((-1.05, 1.75, -2.45), (-1, 0, 0), [(.33, 0), (.33, .30), (.28, .36), (0, .37)], 'steel', 12); L.append(cut(bt, join([box(-1.6, -1.36, 1.3, 2.2, z - .03, z + .03, 'matt', turn=20) for z in (-2.69, -2.57, -2.45, -2.33, -2.21)])))
    for s in (-1, 1): L.append(lathe((s * 1.1, 3.5, -8.35), (s, 0, 0), [(.23, 0), (.23, .16), (.19, .20), (.08, .20), (.06, .15), (0, .15)], 'screw', 12))
    ba = lathe((0, AXIS, -16.42), (0, 0, 1), [(.47, 3.2), (.47, .10), (.53, .02), (.60, 0), (.66, .06), (.67, .2), (.67, 9.2)], 'bare', 24); ba.data.materials[0]; hood = slab([(-.70, 4.9, 1), (.70, 4.9, 1), (.70, 6.35, 1), (.50, 6.66, 1), (-.50, 6.66, 1), (-.70, 6.35, 1)], -8.55, -4.75, .05, 'bare', axis='z', res=1, n=1)
    L += [ba, lathe((0, AXIS, -13.4), (0, 0, -1), [(.47, 0), (0, 0.001)], 'inner', 24), hood, lathe((0, 4.44, -16.18), (0, 0, 1), [(0, 0), (.10, 0), (.13, .03), (.22, .03), (.235, .06), (.235, 9)], 'bare', 16)]
    return L


def slide():
    W, T = 1.27, 6.88
    s = slab([(-1.22, 3.99, 1), (1.22, 3.99, 1), (W, 4.07, 1), (W, 5.92, 1), (1.23, 6.08, 1), (1.12, 6.26, 1), (.78, T - .09, 1), (.60, T, 1), (-.60, T, 1), (-.78, T - .09, 1), (-1.12, 6.26, 1), (-1.23, 6.08, 1), (-W, 5.92, 1), (-W, 4.1, 1)], -16.2, 1.62, .05, 'slide', axis='z', res=1, n=1)
    side = lambda s_: slab([(s_ * 1.10, -17, 1), (s_ * 1.10, -13.15, 1), (s_ * 1.32, -12.55, 1), (s_ * 2, -12.55, 1), (s_ * 2, -17, 1)], 3.5, 5.28, .02, 'slide', axis='y', res=0, n=1)
    nose = slab([(-17, 6.36, 1), (-16.0, 6.36, 1), (-15.75, 6.60, 1), (-15.4, 6.78, 1), (-14.9, 6.90, 1), (-14.9, 8, 1), (-17, 8, 1)], -2, 2, .01, 'slide', res=0, n=1)
    tail = slab([(1.05, 7.3, 1), (1.75, 5.7, 1), (3, 5.7, 1), (3, 8, 1), (1.05, 8, 1)], -2, 2, .01, 'slide', res=0, n=1)
    s = cut(s, [side(1), side(-1), nose, tail])
    s = cut(s, [lathe((0, AXIS, -17), (0, 0, 1), [(.72, 0), (.72, 9)], 'inner', 24), lathe((0, 4.44, -17), (0, 0, 1), [(.27, 0), (.27, 2.2)], 'inner', 16)])
    s = cut(s, [box(-.74, .74, 3.5, 5.3, -14.9, 1.0, 'inner'), box(-.74, .74, 4.5, 6.6, -8.72, -1.5, 'inner'), box(-.05, 2, 5.42, 8, -8.68, -4.66, 'slide', bev=.06)])
    # grip cuts at the back and three at the front, a little slanted
    cuts = lambda zs, y0, y1, deep: join([box(*(sorted((q * (W - deep), q * 2))), y0, y1, z - .075, z + .075, 'matt', turn=-9) for z in zs for q in (-1, 1)])
    s = cut(s, cuts([-2.55 + i * .30 for i in range(12)], 4.3, 6.1, .085)); s = cut(s, cuts([-15.3 + i * .30 for i in range(6)], 5.42, 6.05, .07))
    # the matt strip on top: two lines and the flat between them; the kite cut into the left side
    s = cut(s, join([box(x - .03, x + .03, T - .035, T + 1, -14.3, .7, 'matt') for x in (-.42, .42)]))
    k = lambda r, d=0.: [(-10.6 - .60 * r, 5.02, 1), (-10.6, 5.02 + .78 * r, 1), (-10.6 + .60 * r, 5.02, 1), (-10.6, 5.02 - .78 * r, 1)]; s = cut(s, slab(k(1.0), -1.6, -W + .035, .003, 'matt', holes=[k(.74)], res=0, n=1)); s = cut(s, slab(k(.42), -1.6, -W + .035, .003, 'matt', res=0, n=1))
    # extractor in its slot on the right, firing pin plate at the back
    s = cut(s, slab([(-4.62, 5.12, 1), (-4.62, 5.68, 1), (-2.95, 5.62, 1), (-2.95, 5.18, 1)], W - .12, 1.6, .01, 'inner', res=0, n=1)); ex = slab([(-4.60, 5.17, 1), (-4.60, 5.63, 1), (-2.99, 5.57, 1), (-2.99, 5.23, 1)], W - .2, W + .03, .03, 'screw', res=1, n=1)
    s = cut(s, lathe((0, 5.2, 1.4), (0, 0, 1), [(.40, 0), (.40, .6)], 'inner', 18)); fp = lathe((0, 5.2, 1.3), (0, 0, 1), [(.37, 0), (.37, .25), (.33, .28), (.12, .28), (.11, .22), (0, .22)], 'screw', 18)
    # sights: front blade with a white dot, rear notch with two
    fs = slab([(-14.9, 6.70, 1), (-13.5, 6.70, 1), (-13.5, 7.36, 1), (-13.7, 7.39, 1), (-14.5, 7.02, 1)], -.16, .16, .03, 'matt'); fd = lathe((0, 7.18, -13.53), (0, 0, 1), [(.09, 0), (.09, .045), (0, .045)], 'dot', 10)
    rs = slab([(-.86, 6.70, 1), (.86, 6.70, 1), (.80, 7.22, 1), (.62, 7.40, 1), (.17, 7.40, 1), (.16, 7.12, 1), (-.16, 7.12, 1), (-.17, 7.40, 1), (-.62, 7.40, 1), (-.80, 7.22, 1)], -1.35, .15, .04, 'matt', axis='z', res=1, n=1); rs = cut(rs, slab([(-2, 6.94, 1), (-1.4, 6.94, 1), (-.7, 7.45, 1), (-.7, 8.5, 1), (-2, 8.5, 1)], -2, 2, .01, 'matt', res=0, n=1))
    dots = [lathe((x, 7.17, .12), (0, 0, 1), [(.085, 0), (.085, .05), (0, .05)], 'dot', 10) for x in (-.42, .42)]
    return join([s, ex, fp, fs, fd, rs, *dots], 'KiteSlide')


def rest():
    t = slab([(-6.15, 3.4), (-5.4, 3.45), (-5.32, 2.9), (-5.45, 2.3), (-5.85, 1.75), (-6.45, 1.35), (-6.62, 1.42), (-6.45, 1.72), (-6.12, 2.15), (-6.02, 2.7)], -.33, .33, .10, 'bare', res=1, n=4); t = join([t], 'KiteTrigger')
    h = slab([(1.05, 3.35), (1.3, 3.05), (1.62, 3.2), (1.86, 3.9), (2.05, 4.6), (2.35, 5.0), (2.88, 5.25), (3.0, 5.75), (2.72, 6.18), (2.2, 6.22), (1.78, 5.85, 1), (1.70, 4.9, 1), (1.32, 4.1)], -.36, .36, .06, 'steel', holes=[[(2.42, 5.42), (2.68, 5.62), (2.6, 5.9), (2.3, 5.95), (2.08, 5.72), (2.15, 5.45)]], res=1, n=3); h = join([h], 'KiteHammer')
    a = math.atan(SLOPE); M = Matrix.Translation(b(0, -1.5, gz(-1.5))) @ Matrix.Rotation(a, 4, 'X')
    body = slab([(-.78, -1.05, 1), (-.45, -1.36, 1), (.45, -1.36, 1), (.78, -1.05, 1), (.78, 1.44, 1), (.70, 1.51, 1), (-.70, 1.51, 1), (-.78, 1.44, 1)], -3.72, 3.45, .06, 'steel', axis='y', res=1, n=1); body = cut(body, slab([(-.56, -1.18, 1), (.56, -1.18, 1), (.56, 1.36, 1), (-.56, 1.36, 1)], 3.0, 5, .01, 'inner', axis='y', res=0, n=1))
    body = cut(body, slab([(-2.5, 4.4, 1), (-2.5, 2.9, 1), (-.9, 2.95, 1), (-.2, 3.3, 1), (-.2, 4.4, 1)], -2, 2, .01, 'steel', res=0, n=1)); body = cut(body, join([lathe((-2, y, 1.1), (1, 0, 0), [(.13, 0), (.13, 1.6)], 'inner', 10) for y in (-2.0, -.9, .2, 1.3)]))
    case = lathe((0, 3.28, 1.24), (0, .05, -1), [(0, 0), (.40, 0), (.44, .03), (.44, .10), (.38, .14), (.44, .22), (.43, 1.85), (.40, 1.9), (.36, 2.2), (.24, 2.55), (.1, 2.72), (0, 2.75)], 'brass', 14); foll = box(-.5, .5, 2.4, 2.75, -1.05, 1.25, 'poly', .05)
    for o in (body, case, foll): o.data.transform(M)
    base = slab([(-1.66, -5.13, 1), (2.80, -5.13, 1), (2.86, -5.62, 1), (2.70, -5.76, 1), (-1.72, -5.66, 1), (-1.92, -5.50, 1), (-1.86, -5.22, 1)], -1.13, 1.13, .10, 'poly', res=1, n=4)
    return [t, h, join([body, case, foll, base], 'KiteMag')]


def build():
    materials(); f, pins = frame(); g = grips(); q = small_parts()
    body = join([f, *pins, *g, *q], 'Kite'); return [body, slide(), *rest()]


BUDGET = dict()
MOVED = dict(KiteSlide=(0, 0, TRAVEL), KiteMag=(0, -40, 0))
POINTS = dict(Grip=(0, 0, 0), OffHand=(0, -.6, -1.4), Muzzle=(0, AXIS, -16.42), Shell=(1.2, 6.1, -6.7))
PARTS = dict(KiteSlide=dict(pivot=(0, AXIS, -6), move='slides back along +Z', travel=TRAVEL), KiteTrigger=dict(pivot=(0, 3.42, -5.75), move='turn about X, the finger end goes back (+Z)', turn_deg=14),
             KiteHammer=dict(pivot=(0, 3.3, 1.45), move='turn about X, back and down, before the slide passes over it', turn_deg=52), KiteMag=dict(pivot=(0, 1.8, gz(1.8)), move='slides out along `along`', travel=9., along=(0, G1[1] - G0[1], G1[0] - G0[0])))
VIEW = dict(dist=25., flash=3400, window=8000, room=.35, tall=13.5, long=20.)

"""StunGun, the police's yellow and black stun gun: our own design. Parts: StunGun, StunCell (the lit charge bars), StunDoorTop, StunDoorLow (they flap open), StunTrigger."""
from shape import *
import look
TOP, LOW, FRONT = 6.53, 4.67, -11.5      # the two darts, the front
SL = -.10
gz = lambda y, d=0.: .35 + (y - 2.) * SL + d


def materials():
    Y = (.80, .585, .014)
    look.make('shell', look.plastic(Y, (.30, .44), .0022, .42, (.88, .74, .20), 26, .55, .6, seam=True)); look.make('rough', look.plastic(Y, (.48, .62), .0075, .36, (.86, .71, .16), 15, .75, .3))      # smooth shell, grippy shell
    look.make('black', look.plastic((.030, .030, .032), (.42, .58), .0035, .5, (.12, .12, .12), 24, .45, .5)); look.make('rubber', look.plastic((.024, .024, .025), (.62, .78), .006, .45, (.075, .075, .075), 13, .7, .2))
    look.make('screw', look.metal((.13, .13, .135), (.5, .49, .47), (.3, .42), .62, .26, .5, seed=9)); look.make('bare', look.metal((.50, .49, .47), (.68, .67, .65), (.24, .36), .45, .2, .7, tint=(.32, .28, .23), seed=3)); look.make('brass', look.metal((.66, .43, .16), (.86, .66, .33), (.27, .42), .5, .22, .7, tint=(.32, .2, .09), seed=5))
    look.make('lens', look.flat((.05, .055, .065), .12, 0.)); look.make('lamp', look.flat((.72, .74, .74), .15, .7)); look.make('red', look.flat((.55, .02, .015), .2)); look.make('dot', look.flat((.75, .74, .68), .45)); look.make('inner', look.flat((.016, .016, .018), .6, 0.)); look.make('glow', look.flat((.62, .90, 1.), .3))


def shell():
    up = slab([(-10.35, 7.35, 1), (-9.7, 7.62, 1), (.4, 7.62, 1), (2.1, 6.9, 1), (2.75, 5.7), (2.72, 4.9), (2.3, 4.0, 1), (1.9, 3.2, 1), (-2.6, 2.7, 1), (-3.3, 3.2, 1), (-4.0, 3.42, 1), (-8.1, 3.42, 1), (-8.8, 3.2, 1), (-10.35, 3.45, 1)], -1.62, 1.62, .40, 'shell', res=3, n=5)
    grip = slab([(-3.0, 4.6, 1), (-2.72, 2.6), (-2.5, 1.8), (-2.3, .9), (-2.1, -.4), (-1.86, -2.0), (-1.75, -3.55, 1), (-1.7, -5.2, 1), (2.75, -5.2, 1), (2.7, -3.55, 1), (2.45, -1.8), (2.12, -.2), (1.9, 1.2), (2.0, 2.6), (2.35, 4.6, 1)], -1.42, 1.42, .46, 'rough', res=3, n=4)
    guard = slab([(-9.5, 3.8, 1), (-9.0, 2.9), (-8.6, 1.6), (-7.9, .72), (-6.6, .42), (-4.4, .48), (-2.9, .75), (-1.6, .6, 1), (-1.6, 3.8, 1)], -.86, .86, .20, 'shell', res=2, n=6, holes=[[(-7.95, 2.7), (-7.3, 3.2), (-5.6, 3.26), (-3.9, 3.15), (-3.05, 2.5), (-3.1, 1.5), (-4.1, 1.05), (-6.0, .98), (-7.3, 1.2)]])
    s = weld(up, grip, guard); s = cut(s, box(-3, 3, -9, -3.6, -6, 6, 'rough'))
    # the raised cheek on both sides, two long steps in it, the window for the charge bars
    for q in (-1, 1):
        X = lambda a, e: (a, e) if q > 0 else (-e, -a)
        s = weld(s, slab([(-9.2, 6.95, 1), (-1.2, 6.95, 1), (.35, 6.1, 1), (-.4, 4.95, 1), (-2.3, 4.72, 1), (-3.5, 4.12, 1), (-8.3, 4.12, 1), (-9.2, 4.85, 1)], *X(1.2, 1.80), .10, 'shell', res=1, n=1))
        s = cut(s, slab([(-5.75, 5.18, 1), (-2.35, 5.18, 1), (-2.15, 5.38, 1), (-2.15, 5.82, 1), (-2.35, 6.02, 1), (-5.75, 6.02, 1), (-5.95, 5.82, 1), (-5.95, 5.38, 1)], *X(1.46, 2.2), .01, 'black', res=0, n=1))
        s = cut(s, join([box(*X(1.66, 2.2), 4.5, 6.6, z - .10, z + .10, 'inner', turn=-24) for z in (-8.35, -7.85, -7.35)]))
        s = cut(s, slab([(-1.9, 6.0, 1), (1.55, 6.0, 1), (1.95, 5.2, 1), (1.2, 4.35, 1), (-.9, 4.35, 1)], *X(1.50, 2.2), .01, 'shell', res=0, n=1)) if False else s
        # soft grip patch, sunk in
        P = [(-1.75, 2.1, 1), (.9, 2.3, 1), (1.35, 1.5), (1.4, .2), (1.72, -1.4), (1.95, -2.9, 1), (1.7, -3.15, 1), (-1.05, -3.15, 1), (-1.25, -2.9, 1), (-1.42, -1.2), (-1.68, .6)]
        s = cut(s, slab(P, *X(1.33, 2.2), .01, 'inner', res=0, n=5))
    s = cut(s, [box(-1.25, 1.25, 3.95, 7.15, -12, -9.0, 'inner'), box(-.42, .42, 2.6, 4.2, -5.9, -3.7, 'inner'), box(-.06, .06, 7.50, 9, -9.0, -.6, 'black')])
    return cut(s, [lathe((1.9, y, z), (-1, 0, 0), [(.27, 0), (.27, .42)], 'inner', 12) for z, y in ((-9.0, 3.72), (-2.05, 3.62), (1.2, 7.02))])


def fittings():
    L = []
    for q in (-1, 1):
        X = lambda a, e: (a, e) if q > 0 else (-e, -a); P = [(-1.69, 2.04, 1), (.86, 2.24, 1), (1.29, 1.48), (1.34, .2), (1.66, -1.4), (1.88, -2.86, 1), (1.66, -3.09, 1), (-1.01, -3.09, 1), (-1.19, -2.86, 1), (-1.36, -1.2), (-1.62, .6)]
        g = slab(P, *X(1.30, 1.50), .05, 'rubber', res=1, n=5); L.append(cut(g, join([box(*X(1.445, 2), y - .055, y + .055, -4, 4, 'rubber', turn=t) for t in (32,) for y in [-4.4 + .42 * i for i in range(19)]])))
        # the safety lever with its red dot, on both sides
        L.append(lathe((q * 1.55, 5.05, .95), (q, 0, 0), [(.36, 0), (.36, .30), (.30, .36), (0, .36)], 'black', 14)); lv = slab([(.82, 5.36, 1), (1.15, 5.30, 1), (1.12, 4.75, 1), (.6, 4.62, 1), (-.55, 4.42, 1), (-.72, 4.60, 1), (-.66, 4.86, 1), (.3, 5.12, 1)], *X(1.80, 2.02), .05, 'black', res=1, n=1); L.append(cut(lv, join([box(*X(1.98, 2.3), 4.2, 5.2, z - .03, z + .03, 'black') for z in (-.52, -.38, -.24)])))
    # nose: a black frame round the cartridge, metal studs at its corners
    n = slab([(-1.62, 3.72, 1), (1.62, 3.72, 1), (1.76, 3.9, 1), (1.76, 7.32, 1), (1.45, 7.66, 1), (-1.45, 7.66, 1), (-1.76, 7.32, 1), (-1.76, 3.9, 1)], -11.45, -10.2, .10, 'black', axis='z', res=1, n=1); n = cut(n, [box(-1.22, 1.22, 4.0, 7.2, -13, -9, 'inner'), join([box(-3, 3, y - .05, y + .05, -10.72, -10.52, 'inner') for y in (4.4, 6.8)])]); L.append(n)
    for x in (-1.49, 1.49):
        for y in (4.25, 6.95): L.append(lathe((x, y, -11.40), (0, 0, -1), [(.15, 0), (.15, .18), (.11, .26), (0, .28)], 'bare', 10))
    c = box(-1.18, 1.18, 4.05, 7.15, -11.12, -9.2, 'black', .05); c = cut(c, [lathe((0, y, -11.5), (0, 0, 1), [(.40, 0), (.40, 1.3)], 'inner', 18) for y in (TOP, LOW)] + [box(-2, 2, 5.55, 5.65, -11.2, -11.0, 'inner')]); L.append(c)
    for y in (TOP, LOW): L += [lathe((0, y, -10.3), (0, 0, -1), [(.33, 0), (.33, .55), (.28, .6), (.12, .6), (.10, .66), (.02, 1.05)], 'brass', 12)]
    # the lamp pod under the nose
    pod = slab([(-10.7, 3.66, 1), (-10.7, 2.72, 1), (-10.45, 2.5, 1), (-9.3, 2.5, 1), (-8.55, 3.0, 1), (-8.55, 3.66, 1)], -.86, .86, .10, 'black', res=1, n=1); L += [cut(pod, [lathe((-.32, 3.08, -10.9), (0, 0, 1), [(.40, 0), (.40, .35)], 'inner', 18), lathe((.48, 3.08, -10.9), (0, 0, 1), [(.17, 0), (.17, .35)], 'inner', 12)]), lathe((-.32, 3.08, -10.56), (0, 0, -1), [(.38, 0), (.30, .05), (.16, .09), (0, .10)], 'lamp', 18), lathe((.48, 3.08, -10.55), (0, 0, -1), [(.15, 0), (0, .03)], 'red', 10)]
    # sights, the rear cap with its little dark screen, screws
    L += [slab([(-9.5, 7.5, 1), (-8.4, 7.5, 1), (-8.4, 8.02, 1), (-8.6, 8.05, 1)], -.17, .17, .03, 'black', res=1, n=1)]
    r = slab([(-.75, 7.5, 1), (.75, 7.5, 1), (.68, 8.05, 1), (.20, 8.05, 1), (.17, 7.78, 1), (-.17, 7.78, 1), (-.20, 8.05, 1), (-.68, 8.05, 1)], -1.7, -.7, .03, 'black', axis='z', res=1, n=1); L += [r, *[lathe((x, 7.88, -.72), (0, 0, 1), [(.08, 0), (.08, .045), (0, .045)], 'dot', 10) for x in (-.43, .43)], lathe((0, 7.86, -8.42), (0, 0, 1), [(.08, 0), (.08, .045), (0, .045)], 'dot', 10)]
    cap = slab([(1.55, 7.02, 1), (2.13, 6.98, 1), (2.90, 5.75, 1), (2.90, 4.95, 1), (2.45, 4.35, 1), (1.6, 4.35, 1)], -1.12, 1.12, .12, 'black', res=1, n=1); a = -math.atan2(.77, 1.23)
    M = Matrix.Translation(b(0, 6.36, 2.515)) @ Matrix.Rotation(a, 4, 'X'); w = box(-.78, .78, -.46, .46, -.06, .3, 'inner'); w.data.transform(M); g = box(-.75, .75, -.43, .43, -.12, -.02, 'lens'); g.data.transform(M); L += [cut(cap, w), g]
    for z, y in ((-9.0, 3.72), (-2.05, 3.62), (1.2, 7.02)):
        sc = lathe((1.42, y, z), (1, 0, 0), [(.24, 0), (.24, .08), (.18, .13), (0, .13)], 'screw', 12); L.append(cut(sc, lathe((1.50, y, z), (1, 0, 0), [(.095, 0), (.095, .3)], 'inner', 6)))
    base = slab([(-1.86, -3.64, 1), (2.78, -3.64, 1), (2.92, -3.9, 1), (2.88, -4.62, 1), (2.6, -4.85, 1), (-1.7, -4.72, 1), (-1.96, -4.5, 1)], -1.46, 1.46, .22, 'black', res=2, n=1); L.append(cut(base, join([box(*sorted((q * 1.40, q * 2)), y - .05, y + .05, -1.2, 2.2, 'inner') for q in (-1, 1) for y in (-4.05, -4.3)])))
    return L


def bolt(q):
    """The black lightning mark on the cheek: ours, no word on it."""
    X = (1.77, 1.835) if q > 0 else (-1.835, -1.77); k = [(.35, 1.0), (-.45, -.08), (-.04, -.08), (-.32, -1.0), (.48, .16), (.06, .16)]; return slab([(-.95 + u * .62, 5.72 + v * .78, 1) for u, v in k], *X, .012, 'black', res=0, n=1)


def build():
    materials(); body = join([shell(), *fittings(), bolt(-1), bolt(1)], 'StunGun'); bars = []
    for q in (-1, 1):
        X = lambda a, e: (a, e) if q > 0 else (-e, -a); bars += [slab([(z, 5.34, 1), (z + .46, 5.34, 1), (z + .46, 5.86, 1), (z, 5.86, 1)], *X(1.40, 1.62), .03, 'glow', res=0, n=1) for z in (-5.72, -5.06, -4.40, -3.74, -3.08)] + [slab([(-5.90, 5.24, 1), (-2.20, 5.24, 1), (-2.20, 5.96, 1), (-5.90, 5.96, 1)], *X(1.40, 1.50), .01, 'inner', res=0, n=1)]
    doors = []
    for nm, y0, y1 in (('StunDoorTop', 5.64, 7.15), ('StunDoorLow', 4.05, 5.56)):
        d = slab([(-1.14, y0, 1), (1.14, y0, 1), (1.14, y1, 1), (-1.14, y1, 1)], -11.36, -11.16, .04, 'shell', axis='z', res=1, n=1); m = (y0 + y1) / 2
        ribs = join([slab([(s * -.92, m - .52, 1), (s * -.80, m - .60, 1), (s * .92, m + .52, 1), (s * .80, m + .60, 1)], -11.44, -11.30, .025, 'shell', axis='z', res=0, n=1) for s in (-1, 1)][:1] + [box(-.9, .9, m - .05, m + .05, -11.43, -11.30, 'shell')]); doors.append(join([d, ribs], nm))
    t = slab([(-5.3, 3.75), (-4.2, 3.7), (-4.15, 2.9), (-4.35, 2.2), (-4.75, 1.6), (-5.25, 1.36), (-5.4, 1.5), (-5.15, 1.95), (-4.98, 2.6), (-5.05, 3.2)], -.38, .38, .10, 'black', res=2, n=5)
    return [body, join(bars, 'StunCell'), *doors, join([t], 'StunTrigger')]


BUDGET = {}
MOVED = dict(StunDoorTop=(0, 60, 0), StunDoorLow=(0, -60, 0))
POINTS = dict(Grip=(0, 0, 0), OffHand=(0, 2., -2.), Muzzle=(0, 5.6, -11.73), ContactTop=(0, TOP, -11.67), ContactLow=(0, LOW, -11.67))
PARTS = dict(StunCell=dict(pivot=(0, 5.6, -4.0), move='glows (both sides, five bars)'), StunDoorTop=dict(pivot=(0, 7.15, -11.26), move='flaps up about X when it fires', turn_deg=115), StunDoorLow=dict(pivot=(0, 4.05, -11.26), move='flaps down about X when it fires', turn_deg=-115), StunTrigger=dict(pivot=(0, 3.6, -4.7), move='turn about X, the finger end goes back (+Z)', turn_deg=12))
VIEW = dict(side=1, roll=-56, px=(884, 1130), dist=30., lens=42, desk=(.016, .016, .019), weave=34., flash=60, window=62000, room=.55, look='Medium Contrast')

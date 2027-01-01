"""build2.py (1 Jan 2027, second round of the jobs): what a worker wears, pushes and opens. Our own meshes, studs, base at y 0, front = -Z,
each one's box lies round x 0 / z 0. Hats: made for a head 1.2 wide, the rim at y 0. Cabinet: the open front of the grey power box."""
import math
from kitlib import *
from build import STEEL, DARK, BLACK, WHITE, RED, TEAK, CREAM, BRASS
SLOT = 14
GREY = (150, 156, 158)

def dome(m, r, h, col, n=24, z=1.12, y=0, cols=None):
    """half an egg, longer from front to back; open below with an inside skin"""
    k = 7; P = [(r * math.cos(i / k * math.pi / 2), h * math.sin(i / k * math.pi / 2)) for i in range(k + 1)]; P[-1] = (0, h)
    old = m.M; m.M = old @ Matrix.Diagonal((1, 1, z, 1)); m.lathe((0, y, 0), P, n, cols or col, sharp=80)
    m.lathe((0, y, 0), [(0, h * .9), (r * .93, 0), (r, 0)], n, mul(col, .45)); m.M = old

def case(m, lo, hi, col):
    """a suitcase lying flat: body with a taken-off edge, two straps, handle, corners"""
    x0, y0, z0 = lo; x1, y1, z1 = hi; c = .06
    m.prism([(y0, z0 + c), (y0 + c, z0), (y1 - c, z0), (y1, z0 + c), (y1, z1 - c), (y1 - c, z1), (y0 + c, z1), (y0, z1 - c)], 0, x0, x1, col, cols=[mul(col, .8), col, mul(col, 1.12), mul(col, 1.08), mul(col, 1.12), col, mul(col, .8), mul(col, .7)])
    for t in (.24, .76):
        x = x0 + (x1 - x0) * t; m.box((x - .07, y0 + .08, z0 - .055), (x + .07, y1 - .08, z0 - .0), mul(col, .45), skip='+z'); m.box((x - .05, y0 + (y1 - y0) * .6, z0 - .085), (x + .05, y0 + (y1 - y0) * .75, z0 - .056), BRASS)
    xm = (x0 + x1) / 2; ym = (y0 + y1) / 2
    m.cyl((xm - .22, ym, z0 - .16), (xm + .22, ym, z0 - .16), .035, 8, BLACK, caps='-+')
    for s in (-1, 1): m.cyl((xm + s * .2, ym, z0 - .001), (xm + s * .2, ym, z0 - .16), .03, 6, BRASS)

def build():
    P = []
    def new(name): m = Mesh(name); P.append(m); return m
    # ---- the power box, open: 2.9 wide, 3.56 high. Back sheet, frame, rail for six fuses, two rows of clamps, two leaves swung out
    m = new('Cabinet'); H = 3.56; B, F = .6, .28       # back z, mouth z (the leaves reach to -.6)
    m.face([(-1.4, .06, B - .06), (-1.4, H - .06, B - .06), (1.4, H - .06, B - .06), (1.4, .06, B - .06)], (92, 98, 100))
    for lo, hi in (((-1.45, 0, F), (-1.3, H, B)), ((1.3, 0, F), (1.45, H, B)), ((-1.3, 0, F), (1.3, .14, B)), ((-1.3, H - .14, F), (1.3, H, B))): m.box(lo, hi, GREY, skip='+z')
    m.box((-1.24, 2.02, .42), (.5, 2.16, .535), STEEL, skip='+z')                         # the rail under the fuses
    for i in range(6):                                                                   # number plates over the fuses
        x = -1.08 + i * .29; m.box((x - .09, 2.84, .505), (x + .09, 2.98, .535), CREAM, skip='+z')
    for y in (1.42, .5):                                                                 # clamps for the wires, above and below
        m.box((-1.22, y, .36), (.46, y + .3, .535), (52, 56, 60), skip='+z')
        for i in range(4):
            x = -1.0 + i * .41; m.cyl((x, y + .15, .359), (x, y + .15, .33), .085, 12, BRASS, caps='+')
    m.box((.6, .9, .38), (1.22, 2.9, .535), (42, 46, 50), skip='+z'); m.box((.66, .98, .345), (1.16, 2.82, .379), (196, 60, 46), skip='+z') # the main switch's own plate
    for y, c in ((2.56, (70, 170, 90)), (1.06, (30, 32, 36))): m.box((.76, y, .31), (1.06, y + .16, .344), c, skip='+z')
    for s in (-1, 1):                                                                    # the leaves
        a = math.radians(62); d = V((s * math.cos(a), 0, -math.sin(a))); o = V((s * 1.46, 0, F + .02)); n = V((d.z, 0, -d.x)) * .035; L = .98
        q = [o + n, o + d * L + n, o + d * L - n, o - n]; q = [(p.x, p.z) for p in q]
        m.prism(q, 1, .05, H - .05, GREY, cols=[mul(GREY, .82), GREY, GREY, mul(GREY, .9)])
        p0 = o + d * (L * .84) - n * 2; m.cyl((p0.x, 1.6, p0.z), (p0.x, 2.0, p0.z), .03, 8, STEEL, caps='-+')
    # ---- the lever of the main switch: its axle at the middle of the foot, it points up
    m = new('Lever')
    m.cyl((-.16, .12, 0), (.16, .12, 0), .12, 14, DARK, caps='-+'); m.box((-.07, .12, -.07), (.07, .78, .07), STEEL, skip='-y'); m.lathe((0, .7, 0), [(.0, 0), (.15, .02), (.17, .14), (.17, .4), (.12, .52), (0, .55)], 14, (206, 38, 30), sharp=70)
    m = new('Wire')     # a stub with a shiny end; white: the game gives it its colour
    m.cyl((0, 0, 0), (0, .5, 0), .09, 10, (255, 255, 255), caps='-'); m.cyl((0, .5, 0), (0, .64, 0), .05, 10, (255, 206, 150), caps='+')
    m = new('Meter')    # a yellow hand meter: case, screen, dial, two sockets
    m.prism([(-.3, .06), (-.24, 0), (.24, 0), (.3, .06), (.3, 1.0), (.24, 1.06), (-.24, 1.06), (-.3, 1.0)], 2, -.12, .12, (236, 184, 40), cols=[mul((236, 184, 40), .8)] * 8)
    m.box((-.22, .64, -.145), (.22, .96, -.121), (52, 60, 52), skip='+z'); m.box((-.18, .69, -.16), (.18, .91, -.146), (176, 206, 168), skip='+z'); m.cyl((0, .38, -.121), (0, .38, -.17), .16, 18, BLACK, caps='+'); m.box((-.015, .38, -.19), (.015, .52, -.171), WHITE, skip='+z')
    for s, c in ((-1, RED), (1, BLACK)): m.cyl((s * .14, .12, -.121), (s * .14, .12, -.16), .05, 10, c, caps='+')
    # ---- hats
    m = new('Cap'); G = (34, 92, 66)                                                      # a barista's cap
    dome(m, .68, .52, G, z=1.1); m.lathe((0, .5, 0), [(.07, 0), (.06, .045), (0, .06)], 10, mul(G, 1.3), sharp=80)
    k = 9; E = [(.56 * math.cos(math.pi + math.pi * i / k) * 1.05, -.52 + .62 * math.sin(math.pi + math.pi * i / k)) for i in range(k + 1)]
    m.prism(E, 1, .0, .05, mul(G, .8))
    m = new('HardHat'); Y = (244, 196, 44)
    dome(m, .7, .58, Y, z=1.14); m.M = Matrix.Diagonal((1, 1, 1.14, 1)); m.lathe((0, -.045, 0), [(.68, .0), (.86, .0), (.86, .04), (.7, .07)], 26, [mul(Y, .6), mul(Y, .9), Y], sharp=70); m.M = Matrix.Identity(4)
    for x, h in ((-.2, .565), (0, .6), (.2, .565)):                                     # three ribs over the crown
        last = None
        for i in range(9):
            a = math.pi * (.14 + .72 * i / 8); w = math.sqrt(max(0, 1 - (x / .7) ** 2)); p = V((x, h * math.sin(a) + .005, .8 * w * math.cos(a)))
            if last: m.cyl(last, p, .035 + .001 * (i % 2), 6, mul(Y, 1.06))
            last = p
    m = new('FireHelmet'); R = (196, 34, 28)
    dome(m, .71, .62, R, z=1.14); m.M = Matrix.Diagonal((1, 1, 1.14, 1)); m.lathe((0, -.06, .0), [(.69, 0), (.94, -.06), (.95, -.02), (.72, .1)], 26, [mul(R, .5), mul(R, .8), R], sharp=70); m.M = Matrix.Identity(4)
    m.box((-.055, .1, -.83), (.055, .6, -.72), (238, 206, 70)); m.prism([(-.2, .12), (0, .04), (.2, .12), (.2, .4), (0, .5), (-.2, .4)], 2, -.875, -.831, (240, 236, 226)); m.prism([(-.12, .17), (0, .12), (.12, .17), (.12, .35), (0, .42), (-.12, .35)], 2, -.9, -.876, R)
    m.cyl((-.72, .06, -.35), (-.72, .06, .35), .03, 6, (238, 206, 70), caps='-+'); m.cyl((.72, .06, -.35), (.72, .06, .35), .03, 6, (238, 206, 70), caps='-+')
    m = new('BellCap'); N = (126, 24, 34)                                               # a hotel porter's round cap
    m.lathe((0, 0, 0), [(.46, 0), (.48, .0), (.5, .46), (.46, .5), (0, .5)], 24, [mul(N, .5), N, mul(N, 1.15), mul(N, 1.2)], sharp=60)
    for y in (.06, .43): m.ring((0, y, 0), (0, 1, 0), .5, .025, 24, 6, (226, 180, 84))
    m.lathe((0, .5, 0), [(.07, 0), (.07, .05), (0, .1)], 10, (226, 180, 84), sharp=80)
    # ---- the hotel
    m = new('Trolley'); O = (212, 166, 78)                                               # brass luggage trolley, 2.6 long, 4.9 high; pushed from +z
    m.plank((-.95, .5, -1.25), (.95, .66, 1.25), 2, '+y', (92, 24, 32), .05)
    for x in (-.9, .9):
        for z in (-1.18, 1.18): m.cyl((x, .66, z), (x, 3.9, z), .06, 12, O); m.lathe((x, .0, z), [(0, 0), (.17, .06), (.2, .2), (.17, .34), (0, .4)], 12, BLACK, axis=(0, 1, 0), sharp=70); m.cyl((x, .38, z), (x, .5, z), .05, 8, STEEL)
    for z in (-1.18, 1.18):
        last = None
        for i in range(11):
            a = math.pi * i / 10; p = V((-.9 * math.cos(a), 3.9 + .9 * math.sin(a), z))
            if last: m.cyl(last - (p - last) * .1, p, .06 - .001 * (i % 2), 10, O)
            last = p
    m.cyl((0, 4.8, -1.18), (0, 4.8, 1.18), .058, 10, O)
    case(m, (-.8, .67, -1.05), (.8, 1.4, .1), (70, 84, 108)); case(m, (-.7, 1.41, -.95), (.75, 1.98, .05), (150, 96, 54)); case(m, (-.75, .67, .28), (.72, 1.72, 1.02), (44, 46, 52))
    m = new('Suitcase'); case(m, (-.7, 0, -.4), (.7, 1.0, .4), (150, 96, 54))
    m = new('KeyTag')   # a car key on a brass tag
    m.prism([(-.16, -.5), (.16, -.5), (.16, -.05), (.06, .06), (-.06, .06), (-.16, -.05)], 1, 0, .05, O); m.ring((0, .03, .16), (0, 1, 0), .1, .018, 14, 5, STEEL)
    m.prism([(-.11, .26), (.11, .26), (.13, .5), (.08, .62), (-.08, .62), (-.13, .5)], 1, 0, .11, BLACK); m.box((-.035, .03, .62), (.035, .075, .98), STEEL)
    # ---- a sack of ice, a gas bottle
    m = new('IceBag')
    m.lathe((0, 0, 0), [(0, 0), (.42, .03), (.52, .28), (.5, .7), (.36, .98), (.12, 1.1), (.1, 1.2), (.2, 1.34), (0, 1.3)], 16, [(150, 186, 206), (190, 220, 234), (206, 232, 242), (196, 224, 236), (176, 208, 224), (60, 110, 170), (200, 226, 238), (160, 190, 208)], sharp=70)
    for i in range(7):
        a = i * .9; m.M = Matrix.Translation(V((.47 * math.cos(a), .24 + .08 * (i % 4), .47 * math.sin(a)))) @ Matrix.Rotation(a * 1.7, 4, 'Y') @ Matrix.Rotation(.5, 4, 'X'); m.box((-.09, -.09, -.09), (.09, .09, .09), (226, 242, 248)); m.M = Matrix.Identity(4)
    m = new('Bottle'); C = (52, 110, 172)                                                # white here and there: it turns red with the heat (Color)
    m.lathe((0, 0, 0), [(.5, 0), (.56, .02), (.56, .2), (.5, .22)], 20, mul(C, .7)); m.lathe((0, .14, 0), [(.5, 0), (.66, .16), (.68, .4), (.68, 1.2), (.62, 1.5), (.4, 1.72), (.16, 1.8), (0, 1.8)], 22, [C, C, C, mul(C, 1.05), mul(C, 1.1), mul(C, 1.1), C], sharp=70)
    m.cyl((0, 1.94, 0), (0, 2.14, 0), .1, 12, BRASS, caps='+'); m.cyl((0, 2.06, 0), (.24, 2.06, 0), .05, 8, BRASS, caps='+')
    for i in range(3): a = i * 2.094 + .5; m.cyl((.34 * math.cos(a), 1.74, .34 * math.sin(a)), (.34 * math.cos(a), 2.22, .34 * math.sin(a)), .035, 8, mul(C, .8))
    m.ring((0, 2.22, 0), (0, 1, 0), .34, .04, 20, 6, mul(C, .8))
    return P

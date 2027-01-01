"""build.py (1 Jan 2027): the things of the hands-on jobs, our own meshes: cafe counter, the six things in a glass, fuse, hose
nozzle, powder extinguisher, mop, bin, litter, gum, spill, scraper. Studs, base at y 0, front = -Z. Colours sit in the corners (no picture).
Used by client/WorkWorld (in the world, in the hand) and client/WorkPad (the same mesh as a picture on the plate)."""
import math
from kitlib import *
STEEL, DARK, BLACK, WHITE = (176, 180, 184), (70, 74, 80), (34, 36, 40), (236, 234, 228)
RED, TEAK, CREAM, BRASS = (190, 40, 34), (128, 86, 54), (232, 216, 186), (196, 160, 92)
SLOT = 14

def glass(m, c, r, h, drink, top=None, n=16):
    """a tumbler: thick foot, the drink up to `top`, the rim over it"""
    x, y, z = c; t = h * .82 if top is None else top
    m.lathe(c, [(0, 0), (r * .78, 0), (r * .8, h * .07)], n, (206, 222, 226))
    m.lathe(c, [(r * .8, h * .07), (r * .8 + (r * .2) * t / h, t), (0, t)], n, [drink, mul(drink, 1.16)])
    m.lathe(c, [(r * .8 + r * .2 * t / h, t), (r, h), (r * .9, h), (r * .78 + r * .2 * t / h, t + .002)], n, [(214, 228, 232), (244, 250, 250), (190, 206, 212)])

def cup(m, c, r, h, col, drink, n=16):
    m.lathe(c, [(0, h * .06), (r * 1.5, h * .1), (r * 1.55, h * .16), (r * .6, h * .1)], n, [mul(col, .8), col, mul(col, .95)])
    m.lathe(c, [(r * .55, h * .12), (r * .92, h * .5), (r, h), (r * .9, h), (r * .86, h * .86), (0, h * .86)], n, [col, col, mul(col, 1.1), mul(col, .85), drink])
    x, y, z = c
    m.ring((x + r * 1.12, y + h * .58, z), (0, 0, 1), h * .24, h * .055, 14, 6, col)

def build():
    P = []
    def new(name): m = Mesh(name); P.append(m); return m
    # ---- the counter, 9 x 2.6 x 3.4: upright boards between two end posts, a plinth, a foot rail
    m = new('CounterBody')
    m.box((-4.35, 0, -1.02), (4.35, .32, 1.1), mul(TEAK, .45), skip='-y')
    n = 12; w = 8.1 / n
    for i in range(n):
        x = -4.05 + i * w; k = (1, .93, 1.06, .97)[i % 4]
        m.plank((x + .03, .32, -1.2), (x + w - .03, 3.12, -1.0), 1, '-z', mul(TEAK, k), .05, caps='')
    m.box((-4.06, .32, -1.05), (4.06, 3.12, 1.05), mul(TEAK, .55), skip='-y+y')
    for s in (-1, 1):
        x0, x1 = sorted((s * 4.08, s * 4.42)); m.plank((x0, 0, -1.26), (x1, 3.12, 1.12), 1, '-z', mul(TEAK, .8), .06, caps='')
    for s in (-1, 0, 1): m.cyl((s * 3.2, .62, -1.2), (s * 3.2, .62, -1.5), .05, 8, BRASS)
    m.cyl((-4.1, .62, -1.52), (4.1, .62, -1.52), .075, 10, BRASS, caps='-+')
    m = new('CounterTop')
    m.prism([(3.14, -1.42), (3.14, 1.24), (3.42, 1.24), (3.46, 1.2), (3.46, -1.38), (3.42, -1.46), (3.2, -1.46)], 0, -4.6, 4.6, (224, 222, 216))
    # ---- what stands on it. The top lies at 3.46
    m = new('CounterGear'); T = 3.51
    # espresso machine, its back to the guests: body, cup shelf, two groups, drip tray
    m.prism([(T + .12, -.78), (T + .12, .1), (T + .62, .1), (T + 1.06, .42), (T + 1.4, .42), (T + 1.4, -.78)], 0, -.95, .95, STEEL, cols=[DARK, DARK, DARK, STEEL, mul(STEEL, 1.1), STEEL])
    m.box((-.9, T, -.74), (.9, T + .1, .6), BLACK, skip='-y')
    m.box((-.86, T + .15, .15), (.86, T + .2, .62), mul(STEEL, .8))
    for x in (-.45, .45):
        m.cyl((x, T + 1.0, .3), (x, T + .78, .3), .17, 12, mul(STEEL, .9), caps='+'); m.cyl((x, T + .84, .48), (x, T + .8, .92), .05, 8, BLACK, caps='+')
    for i in range(5): cup(m, (-.68 + i * .34, T + 1.45, -.2), .11, .2, WHITE, mul(WHITE, .7), 10)
    # glass jars: tea, sugar; a bowl of limes; a cake under its bell; the till
    for x, c in ((-3.9, (126, 62, 28)), (-3.3, (230, 222, 206))):
        m.lathe((x, T, .2), [(0, 0), (.24, 0), (.26, .05), (.26, .62), (.18, .72)], 14, [c, c, c, mul(c, .8)]); m.lathe((x, T + .74, .2), [(0, 0), (.2, 0), (.2, .1), (0, .14)], 14, mul(TEAK, .9))
    m.lathe((-2.35, T, .15), [(0, 0), (.2, 0), (.46, .3), (.42, .3), (.2, .08), (0, .08)], 16, [WHITE, WHITE, WHITE, mul(WHITE, .8), mul(WHITE, .8)])
    for x, z in ((-2.5, .05), (-2.2, .05), (-2.35, .33), (-2.34, .14)): m.lathe((x, T + (.16 if z != .14 else .32), z), [(0, 0), (.1, .03), (.135, .12), (.1, .21), (0, .25)], 10, (112, 170, 58), sharp=80)
    m.lathe((2.1, T, -.1), [(0, 0), (.3, 0), (.14, .06), (.1, .3), (.56, .36), (.56, .41), (0, .41)], 20, WHITE)
    m.lathe((2.1, T + .46, -.1), [(.42, 0), (.42, .3), (.36, .35), (0, .35)], 18, [(150, 86, 48), (246, 224, 196), (246, 224, 196)]); 
    for i in range(6):
        a = i * math.pi / 3; m.lathe((2.1 + .26 * math.cos(a), T + .86, -.1 + .26 * math.sin(a)), [(.06, 0), (.05, .07), (0, .1)], 7, (196, 44, 40))
    m.prism([(T, -.5), (T, .55), (T + .3, .55), (T + .42, -.5)], 0, 3.15, 4.15, BLACK); m.prism([(T + .47, -.12), (T + .47, -.02), (T + 1.12, -.3), (T + 1.12, -.4)], 0, 3.2, 4.1, mul(BLACK, 1.3), cols=[BLACK, (96, 150, 176), BLACK, BLACK])
    # ---- one of each, for the hand and for the plate
    glass(new('Glass'), (0, 0, 0), .34, .95, (196, 134, 82), .76)
    m = new('Tea'); glass(m, (0, 0, 0), .34, .8, (178, 88, 32), .62)
    for i in range(3): m.M = Matrix.Translation(V((.42, .0, -.1 + i * .16))) @ Matrix.Rotation(i * .5, 4, 'Y'); m.prism([(-.16, 0), (0, -.07), (.16, 0), (0, .07)], 1, 0, .03, (86, 132, 56)); m.M = Matrix.Identity(4)
    cup(new('Coffee'), (0, 0, 0), .36, .6, WHITE, (74, 42, 24))
    m = new('Milk')    # a tin of sweet milk with its two holes and a label
    m.lathe((0, 0, 0), [(0, 0), (.34, 0), (.34, .05), (.32, .07), (.32, .14), (.325, .14), (.325, .26), (.325, .56), (.325, .68), (.32, .68), (.32, .75), (.34, .77), (.34, .82), (.3, .82), (.3, .78), (0, .78)], 22, [STEEL] * 5 + [(64, 120, 190), CREAM, (64, 120, 190)] + [STEEL] * 7)
    for s in (-1, 1): m.cyl((s * .17, .78, 0), (s * .17, .8, 0), .05, 8, BLACK, caps='+')
    m = new('Ice')
    for i, (x, y, z, a, k) in enumerate(((-.24, 0, -.1, .3, 1), (.2, 0, .06, .9, .92), (-.02, .36, 0, .5, 1.05))):
        m.M = Matrix.Translation(V((x, y, z))) @ Matrix.Rotation(a, 4, 'Y'); c = mul((196, 224, 238), k)
        m.plank((-.17, .005, -.17), (.17, .35, .17), 0, '+y', c, .05, worn=1.1); m.M = Matrix.Identity(4)
    m = new('Lime')    # a lime and a cut half
    m.lathe((-.2, .0, .1), [(0, 0), (.16, .05), (.25, .2), (.25, .32), (.16, .46), (.05, .52), (0, .54)], 16, (104, 164, 52), sharp=80)
    m.M = Matrix.Translation(V((.24, .24, -.14))) @ Matrix.Rotation(-.35, 4, 'Y') @ Matrix.Rotation(-math.pi / 2, 4, 'X')
    m.lathe((0, 0, 0), [(0, -.22), (.17, -.16), (.24, 0), (.2, 0)], 16, [(104, 164, 52), (104, 164, 52), (236, 242, 206)], sharp=80)
    for i in range(8):
        a, b = i * math.pi / 4 + .06, (i + 1) * math.pi / 4 - .06; f = [(.03 * math.cos((a + b) / 2), .0, -.03 * math.sin((a + b) / 2))] + [(.19 * math.cos(t), .0, -.19 * math.sin(t)) for t in (a, (a + b) / 2, b)]
        m.face(f, (176, 212, 96))
    m.lathe((0, -.002, 0), [(.2, 0), (0, 0)], 16, (236, 242, 206)); m.M = Matrix.Identity(4)
    m = new('Cake')    # a slice on a plate: sponge, cream, sponge, cream, a cherry
    m.lathe((0, 0, 0), [(0, 0), (.3, 0), (.5, .07), (.46, .07), (.3, .03), (0, .03)], 24, WHITE); y = .08
    for h, g, c in ((.16, 1, (176, 106, 60)), (.06, 1, (250, 236, 214)), (.16, 1, (176, 106, 60)), (.07, 1, (250, 236, 214))):
        m.prism([(-.3, -.2), (.34, 0), (-.3, .2)], 1, y, y + h, c, caps='+'); y += h
    m.lathe((-.16, y, 0), [(.05, .0), (.09, .07), (.05, .14), (0, .15)], 12, (206, 36, 40), sharp=80)
    # ---- electrician: a grey cartridge fuse in its clips
    m = new('Fuse')
    m.box((-.42, 0, -.16), (.42, .1, .16), (60, 62, 66), skip='-y')
    for s in (-1, 1):
        m.cyl((s * .2, .32, 0), (s * .4, .32, 0), .17, 16, (188, 128, 72), caps='-+'); x0, x1 = sorted((s * .24, s * .36)); m.box((x0, .11, -.2), (x1, .32, -.175), BRASS); m.box((x0, .11, .175), (x1, .32, .2), BRASS)
    m.cyl((-.2, .32, 0), (.2, .32, 0), .135, 16, (226, 220, 206)); m.cyl((-.08, .32, 0), (.08, .32, 0), .139, 16, (60, 130, 90))
    # ---- firefighter: nozzle with its piece of hose, powder extinguisher
    m = new('Nozzle')   # points to -Z
    m.cyl((0, .3, .1), (0, .3, -.5), .1, 14, (200, 44, 36)); m.lathe((0, .3, -.5), [(.1, 0), (.17, .36), (.12, .36), (.09, .2), (0, .2)], 14, [STEEL, STEEL, BLACK, BLACK], axis=(0, 0, -1))
    m.cyl((0, .3, .1), (0, .3, .34), .15, 14, BRASS, caps='-+'); m.cyl((0, .2, -.2), (0, -.12, -.1), .06, 10, BLACK, caps='+')
    last = None
    for i in range(9):
        a = i / 8 * 1.5; p = V((0, .3 - .9 * (1 - math.cos(a)), .34 + .9 * math.sin(a)))
        if last: m.cyl(last - (p - last) * .18, p, .12 - .002 * (i % 2), 12, (206, 178, 120))
        last = p
    m = new('Powder')
    m.lathe((0, 0, 0), [(0, 0), (.3, 0), (.32, .06), (.32, .42), (.32, .78), (.32, 1.02), (.26, 1.16), (.1, 1.22), (.1, 1.3), (0, 1.3)], 20, [BLACK, BLACK, RED, WHITE, RED, RED, RED, STEEL, STEEL])
    m.box((-.05, 1.31, -.1), (.05, 1.4, .1), BLACK); m.box((-.05, 1.4, -.42), (.05, 1.46, .16), BLACK); m.box((-.035, 1.47, .06), (.035, 1.53, .14), BLACK, skip='-y'); m.prism([(1.6, -.38), (1.65, -.38), (1.585, .16), (1.535, .16)], 0, -.05, .05, RED)
    last = None
    for i in range(8):
        a = i / 7; p = V((.1 + .34 * math.sin(a * 2.2), 1.34 - a * .95, -.06)); 
        if last: m.cyl(last - (p - last) * .25, p, .04 - .001 * (i % 2), 8, BLACK, caps='+' if i == 7 else '')
        last = p
    # ---- cleaner
    m = new('Mop')
    m.cyl((0, .36, 0), (0, 4.2, 0), .055, 10, (70, 130, 190), caps='+'); m.box((-.42, .26, -.12), (.42, .36, .12), (60, 62, 66))
    for i in range(21):
        x = -.39 + i * .039; z = (.16, -.16, .05)[i % 3]; m.cyl((x, .27, z * .3), (x * 1.25, .01, z * 1.5), .045, 6, mul((214, 212, 204), 1 - (i % 3) * .05), caps='+')
    m = new('Bin')      # round steel bin with a slot ring, 2.6 high
    m.lathe((0, 0, 0), [(.62, 0), (.66, .05), (.66, .9), (.66, 1.24), (.66, 1.95), (.7, 1.98), (.7, 2.1), (.62, 2.16), (.42, 2.16), (.42, 1.9), (0, 1.5)], 24, [BLACK, mul(STEEL, .85), (54, 124, 84), mul(STEEL, .85), mul(STEEL, 1.05), DARK, DARK, DARK, BLACK, BLACK])
    m = new('Litter1')  # a crushed paper cup with its lid beside it
    m.M = Matrix.Translation(V((0, .22, 0))) @ Matrix.Rotation(1.35, 4, 'Z'); m.lathe((0, -.3, 0), [(0, 0), (.17, 0), (.2, .22), (.17, .3), (.24, .55), (.21, .55), (.14, .3), (0, .1)], 12, [CREAM, (176, 62, 48), CREAM, CREAM, mul(CREAM, 1.05), mul(CREAM, .7), mul(CREAM, .5)]); m.M = Matrix.Identity(4)
    m.lathe((-.1, 0, -.42), [(.24, 0), (.25, .03), (.2, .06), (0, .05)], 14, WHITE)
    m = new('Litter2')  # a ball of paper
    rnd = random.Random(4); R = [[.24 * (1 + rnd.uniform(-.22, .16)) for _ in range(9)] for _ in range(7)]
    def pt(i, j):
        t = math.pi * i / 6; a = 2 * math.pi * (j % 9) / 9; r = .24 if i in (0, 6) else R[i][j % 9]; return (r * math.sin(t) * math.cos(a), .25 - r * math.cos(t), r * math.sin(t) * math.sin(a))
    F = [[pt(i, j), pt(i + 1, j), pt(i + 1, j + 1)] for i in range(6) for j in range(9)] + [[pt(i, j), pt(i + 1, j + 1), pt(i, j + 1)] for i in range(6) for j in range(9)]
    F = [f for f in F if (V(f[1]) - V(f[0])).cross(V(f[2]) - V(f[0])).length > 1e-5]; m.solid(F, (0, .25, 0), [mul((228, 226, 216), rnd.uniform(.82, 1.04)) for _ in F])
    m = new('Litter3')  # a banana skin
    for k in range(4):
        a = k * 1.57 + .3; d = V((math.cos(a), 0, math.sin(a))); s = V((-d.z, 0, d.x)); last = None
        for r, y, w in ((.04, .3, .07), (.2, .3, .1), (.36, .14, .1), (.56, .03, .02)):
            L = (d * r + V((0, y, 0)) - s * w, d * r + V((0, y, 0)) + s * w)
            if last:
                m.face([last[0], last[1], L[1], L[0]] if (last[1] - last[0]).cross(L[1] - last[0]).y > 0 else [L[0], L[1], last[1], last[0]], (232, 196, 62))
                q = [p - V((0, .05, 0)) for p in (last[0], last[1], L[1], L[0])]; m.face(q if (q[1] - q[0]).cross(q[2] - q[0]).y < 0 else q[::-1], (240, 224, 170))
            last = L
    m.cyl((0, .27, 0), (0, .46, 0), .045, 8, (120, 92, 40), caps='-+')
    m = new('Gum'); m.lathe((0, 0, 0), [(.3, 0), (.26, .05), (.12, .09), (0, .08)], 12, (226, 128, 158), sharp=80); m.lathe((.3, 0, .16), [(.12, 0), (.09, .04), (0, .05)], 9, (216, 118, 150), sharp=80)
    m = new('Spill')    # a puddle with a soft edge; seen a little through (the place tool)
    n = 36; R = [1.6 + .3 * math.sin(4 * math.pi * i / n + .6) + .2 * math.sin(6 * math.pi * i / n + 2) + .1 * math.sin(10 * math.pi * i / n) for i in range(n)]
    def e(i, k, y): a = 2 * math.pi * i / n; r = R[i % n] * k; return (r * math.cos(a), y, -r * math.sin(a) * .8)
    for i in range(n):
        m.face([(0, .045, 0), e(i, .9, .045), e(i + 1, .9, .045)], (122, 78, 46)); m.face([e(i, .9, .045), e(i, 1, .0), e(i + 1, 1, .0), e(i + 1, .9, .045)], (150, 104, 66))
    m = new('Bowl')     # noodles in a deep bowl, two sticks
    m.lathe((0, 0, 0), [(0, .0), (.22, 0), (.24, .07), (.44, .3), (.5, .46), (.46, .46), (.42, .38), (0, .38)], 20, [WHITE, WHITE, (44, 92, 140), WHITE, mul(WHITE, 1.05), mul(WHITE, .85), (206, 140, 62)])
    for i in range(5): m.ring((-.14 + .07 * i, .39, .06 * (-1) ** i), (0, 1, 0), .15, .028, 12, 5, (238, 212, 140))
    m.lathe((.18, .39, -.12), [(.11, 0), (.09, .07), (0, .09)], 10, (250, 248, 240)); m.lathe((.18, .46, -.12), [(.05, 0), (.03, .04), (0, .05)], 8, (240, 168, 50))
    for s in (0, 1): m.cyl((-.5, .5, .1 + s * .09), (.62, .5, -.18 + s * .13), .022, 6, TEAK, caps='-+')
    m = new('Box')      # an open paper box with something golden in it
    m.prism([(-.34, -.26), (.34, -.26), (.34, .26), (-.34, .26)], 1, 0, .34, CREAM, caps='-'); m.box((-.3, .2, -.22), (.3, .28, .22), (150, 96, 50), skip='-y')
    m.face([(-.34, .34, .26), (.34, .34, .26), (.34, .8, .42), (-.34, .8, .42)], (190, 50, 42)); m.face([(-.34, .8, .46), (.34, .8, .46), (.34, .34, .3), (-.34, .34, .3)], CREAM)
    for x, z, r in ((-.16, -.05, .14), (.12, .06, .15), (.02, -.12, .12), (.2, -.1, .1)): m.lathe((x, .26, z), [(r, 0), (r * 1.05, r * .6), (r * .6, r * 1.2), (0, r * 1.35)], 9, mul((214, 146, 62), 1 + x * .3), sharp=80)
    m = new('Cone')     # two scoops
    m.lathe((0, 0, 0), [(.01, 0), (.2, .62), (.23, .64), (.23, .7), (0, .7)], 14, [(206, 152, 84), (222, 172, 104), (222, 172, 104), (190, 136, 72)])
    m.lathe((0, .7, 0), [(.2, 0), (.27, .1), (.25, .25), (.14, .36), (0, .4)], 14, (246, 224, 190), sharp=80); m.lathe((.03, 1.0, 0), [(.18, 0), (.23, .1), (.2, .24), (.1, .33), (0, .35)], 14, (150, 188, 110), sharp=80)
    m = new('Scraper')
    m.cyl((0, .1, .25), (0, .1, 1.0), .08, 10, (210, 130, 40), caps='-+'); m.cyl((0, .1, .1), (0, .1, .25), .05, 8, STEEL); m.prism([(-.1, .1), (-.32, -.3), (.32, -.3), (.1, .1)], 1, .08, .12, STEEL)
    return P

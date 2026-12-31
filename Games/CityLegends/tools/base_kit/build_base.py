"""BaseKit: the loose things of the criminal base (1 Jan 2027). Our own plain design; sizes of the real things (3 studs = 1 m).
Every piece stands with its foot at y 0 in a slot of its own, SLOT studs apart along X; the tool sets them down by name.
  sh tools/swarm/slot.sh blender -b --factory-startup --python tools/base_kit/run.py"""
import math, random, sys, os
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(D, '..', 'crime_kit'))
from kitlib import *
SLOT = 60
STEEL = (74, 78, 80); RUST = (112, 74, 52); IRON = (92, 94, 96); RUB = (38, 38, 40); TEAK = (128, 92, 62); PALE = (232, 232, 232)
rnd = random.Random(7)


def beam(M, a, b, r, col, caps=''):
    M.cyl(a, b, r, 4, col, caps, phase=math.pi / 4)


def truss():        # along X, bottom chord at y 0; the roof's underside passes just over it
    M = Mesh('Truss'); W = 21.3; top = lambda x: 7.0 - .331 * abs(x); c = mul(STEEL, .9)
    beam(M, (-W, 0, 0), (W, 0, 0), .26, c, '-+')
    for s in (-1, 1):
        beam(M, (s * W, top(W) - .1, 0), (0, top(0), 0), .28, c)
        X = [W, 14.2, 7.1, 0]
        for i, x in enumerate(X[1:]):
            if x: beam(M, (s * x, 0, 0), (s * x, top(x), 0), .16, mul(c, 1.12))
            beam(M, (s * x, 0, 0), (s * X[i], top(X[i]) - .05, 0) if i else (s * (W + x) / 2, top((W + x) / 2), 0), .16, mul(c, 1.12))
        for x in (14.2, 7.1): M.box((s * x - .6, -.5, -.33), (s * x + .6, .5, .33), mul(RUST, .95))
    beam(M, (0, 0, 0), (0, top(0), 0), .18, mul(c, 1.12)); M.box((-.8, 5.9, -.34), (.8, 7.0, .34), mul(RUST, .95))
    return M


def lamp():         # enamelled workshop shade on a rod; foot = the bulb's height
    M = Mesh('Lamp'); g = (62, 92, 78)
    M.cyl((0, 1.3, 0), (0, 4.2, 0), .07, 6, IRON); M.lathe((0, 0, 0), [(.25, 1.5), (.25, 1.25), (.5, 1.1), (1.55, .25), (1.62, .12)][::-1], 14, g)
    M.lathe((0, 0, 0), [(.2, 1.12), (.45, 1.02), (1.5, .2), (1.62, .12)], 14, (226, 224, 214)); M.lathe((0, 0, 0), [(.25, 1.5), (0, 1.52)], 14, g)
    return M


def vent():         # the round ventilators of a Yangon godown's ridge
    M = Mesh('Vent'); z = (150, 154, 152)
    M.lathe((0, 0, 0), [(1.15, 0), (1.0, .9), (1.0, 1.5)], 14, mul(z, .8)); n = 14; M.tag = 'fin'
    pr = [(1.0, 1.5), (1.55, 1.9), (1.75, 2.5), (1.5, 3.1), (.7, 3.5)]
    for i in range(n):
        a, b = 2 * math.pi * i / n, 2 * math.pi * (i + 1.25) / n
        for p, q in zip(pr, pr[1:]):
            P = lambda r, t, y, k: (math.cos(t) * r * k, y, math.sin(t) * r * k)
            f = [P(p[0], a, p[1], 1), P(p[0], b, p[1], .86), P(q[0], b, q[1], .86), P(q[0], a, q[1], 1)]
            k = mul(z, 1 if i % 2 else .88); M.face(f, k); M.face(f[::-1], mul(k, .6))
    M.tag = ''; M.lathe((0, 0, 0), [(.85, 3.46), (.6, 3.66), (0, 3.75)], 14, z)
    return M


def rack():         # steel shelves with a workshop's things; its front looks to -Z
    M = Mesh('Rack'); W, H, B = 4.2, 7.6, 1.15
    for x in (-W, W):
        for z in (-B, B): M.box((x - .1, 0, z - .1), (x + .1, H, z + .1), STEEL, '-y')
    Y = (.5, 2.7, 4.9, 7.1)
    for y in Y: M.box((-W + .15, y, -B + .02), (W - .15, y + .14, B - .02), mul(STEEL, 1.15))
    M.box((-W + .15, 1, B - .06), (W - .15, 1.18, B), STEEL)
    tin = [(176, 60, 48), (212, 168, 70), (72, 108, 142), (196, 196, 190)]
    for i, y in enumerate(Y[:3]):
        x = -W + .9
        while x < W - .8:
            k = rnd.random(); y0 = y + .14
            if k < .5:
                r = .38 + .16 * rnd.random(); h = .9 + .5 * rnd.random(); c = mul(rnd.choice(tin), .85)
                M.lathe((x, y0, -.2 + .5 * rnd.random()), [(r, 0), (r, h), (r * .9, h + .05), (0, h + .05)], 10, [c, IRON, IRON]); x += r * 2 + .25
            elif k < .75:                    # a jerry can lying on its foot, its neck slanted
                c = rnd.choice([(60, 82, 62), (170, 52, 44)]); x += .35
                M.prism([(x - .55, y0), (x + .55, y0), (x + .55, y0 + 1.1), (x + .2, y0 + 1.5), (x - .55, y0 + 1.5)], 2, -.45, .25, c); M.cyl((x + .4, y0 + 1.28, -.1), (x + .62, y0 + 1.55, -.1), .12, 6, IRON, '+'); x += 1.1
            else:                            # a coil of hose
                x += .45; M.ring((x, y0 + .16, 0), (0, 1, 0), .62, .15, 12, 5, (44, 62, 92)); M.ring((x, y0 + .44, 0), (0, 1, 0), .58, .15, 12, 5, (50, 70, 102)); x += 1.2
    for x in (-2.6, 0, 2.4): M.ring((x, 7.24 + .2, 0), (0, 1, 0), .85, .2, 12, 5, RUB)
    return M


def tyre(M, c, ax, R=1.05, w=.68, col=RUB):
    M.lathe(c, [(R * .62, 0), (R * .74, .02), (R * .95, .06), (R, .16), (R, w - .16), (R * .95, w - .06), (R * .74, w - .02), (R * .62, w), (R * .58, w / 2), (R * .62, 0)], 18, [col, col, mul(col, .8), mul(col, 1.2), mul(col, .8), col, col, mul(col, .5), mul(col, .5)], axis=ax)


def tyres():
    M = Mesh('Tyres')
    for x, n in ((-1.2, 5), (1.15, 3)):
        for i in range(n): tyre(M, (x + .08 * math.sin(i * 2.1 + x), i * .672, .07 * math.cos(i * 1.7)), (0, 1, 0))
    tyre(M, (1.2, 1.02, -1.55), (0, .28, 1))
    return M


def drums():
    M = Mesh('Drums')
    for (x, z), c in zip(((-1.05, .1), (.95, .35), (0, -1.55)), ((52, 88, 128), (124, 66, 44), (72, 92, 78))):
        p = [(.86, 0), (.86, .12), (.8, .16), (.8, .92), (.85, 1.0), (.8, 1.08), (.8, 1.76), (.85, 1.84), (.8, 1.92), (.8, 2.62), (.86, 2.66), (.86, 2.78), (.78, 2.78), (.78, 2.7), (0, 2.7)]
        M.lathe((x, 0, z), p, 16, [mul(c, .8)] + [c, c, mul(c, 1.1), mul(c, .9)] * 2 + [c, c, mul(c, .8), mul(c, .8), mul(c, .6), mul(c, .92)]); M.cyl((x + .45, 2.7, z), (x + .45, 2.84, z), .12, 8, IRON, '+')
    return M


def bench():        # wooden bench with a vice, spanners on a board behind it; front to -Z
    M = Mesh('Bench'); W = 4.6
    for i in range(3): M.plank((-W, 2.75, -1.3 + i * .88), (W, 3.0, -1.3 + i * .88 + .82), 0, '+y', mul(TEAK, (.95, 1.05, .9)[i]))
    for x in (-W + .3, W - .7):
        for z in (-1.1, .9): M.box((x, 0, z), (x + .4, 2.75, z + .3), mul(TEAK, .75), '-y+y')
    M.box((-W + .5, .8, -.9), (W - .5, .95, 1.05), mul(TEAK, .7))
    M.box((-W, 3.6, 1.42), (W, 6.6, 1.55), mul(TEAK, .82))
    for x in (-W + .1, W - .3): M.box((x, 3.0, 1.42), (x + .2, 3.6, 1.55), mul(TEAK, .7))
    for i in range(9):                       # open spanners, small to big
        x = -3.9 + i * .52; l = .7 + i * .13; c = (168, 172, 176); M.box((x - .07, 5.9 - l, 1.32), (x + .07, 5.9, 1.37), c); M.ring((x, 6.05, 1.345), (0, 0, 1), .15 + i * .008, .05, 8, 4, c); M.box((x - .17, 5.7 - l, 1.26), (x - .05, 5.98 - l, 1.42), c); M.box((x + .05, 5.7 - l, 1.26), (x + .17, 5.98 - l, 1.42), c)
    for x, c in ((1.6, (176, 58, 46)), (2.6, (60, 96, 140)), (3.6, (52, 54, 56))):      # hammer, saw handle, adjustable
        M.box((x - .09, 4.3, 1.3), (x + .09, 5.9, 1.38), c); M.box((x - .42, 5.9, 1.22), (x + .3, 6.2, 1.38), (120, 124, 128))
    v = (58, 84, 112); M.box((-3.5, 3.0, -1.2), (-2.3, 3.2, -.2), mul(v, .8)); M.box((-3.25, 3.2, -1.0), (-2.55, 3.95, -.55), v); M.box((-3.25, 3.35, -1.62), (-2.55, 3.95, -1.25), v); M.cyl((-2.9, 3.5, -1.0), (-2.9, 3.5, -2.0), .1, 6, IRON, '+'); M.cyl((-3.4, 3.5, -1.92), (-2.4, 3.5, -1.92), .05, 5, (170, 172, 174), '-+')
    M.lathe((3.2, 3.0, -.3), [(.42, 0), (.46, .8), (.4, .8), (.38, .1), (0, .1)], 10, (150, 60, 46)); return M


def tea():          # a teashop corner: low table, three small stools, a flask and cups
    M = Mesh('Tea'); T = (150, 104, 66)
    M.plank((-1.35, 1.55, -1.35), (1.35, 1.7, 1.35), 0, '+y', T)
    for x in (-1.15, 1.0):
        for z in (-1.15, 1.0): M.box((x, 0, z), (x + .15, 1.55, z + .15), mul(T, .7), '-y+y')
    for x, z, c in ((-2.4, .3, (178, 50, 44)), (.4, -2.5, (52, 92, 158)), (2.5, .2, (178, 50, 44))):
        s, t, h = .62, .48, 1.05
        for a in range(4):
            q = Matrix.Rotation(a * math.pi / 2, 3, 'Y'); P = lambda p: tuple(q @ V(p) + V((x, 0, z)))
            for e in (-1, 1): M.face([P((e * s, 0, -s)), P((e * s * .55, 0, -s)), P((e * t * .55, h * .72, -t * 1.04)), P((e * t, h, -t))][::(1 if e > 0 else -1)], c); M.face([P((e * s, 0, -s)), P((e * s * .55, 0, -s)), P((e * t * .55, h * .72, -t * 1.04)), P((e * t, h, -t))][::(-1 if e > 0 else 1)], mul(c, .6))
            M.face([P((-t, h, -t)), P((t, h, -t)), P((t * .55, h * .72, -t * 1.04)), P((-t * .55, h * .72, -t * 1.04))], c)
        M.face([(x - t, h, z - t), (x - t, h, z + t), (x + t, h, z + t), (x + t, h, z - t)], mul(c, 1.12))
    M.lathe((-.5, 1.7, .5), [(.3, 0), (.32, .95), (.2, 1.15), (.2, 1.35), (0, 1.38)], 12, [(64, 120, 96), IRON, (226, 226, 220), (226, 226, 220)])
    M.lathe((.55, 1.7, .25), [(.42, 0), (.46, .3), (.3, .52), (.08, .56), (.08, .66), (0, .67)], 12, (196, 198, 200)); M.cyl((.93, 1.9, .25), (1.25, 2.2, .25), .06, 6, (190, 192, 194), '+')
    for x, z in ((-.7, -.6), (.2, -.8), (.85, -.55)): M.lathe((x, 1.7, z), [(.26, 0), (.28, .04), (.1, .05)], 10, PALE); M.lathe((x, 1.75, z), [(.1, 0), (.17, .22), (.14, .22), (.08, .06), (0, .06)], 10, [PALE, PALE, (120, 72, 40), (120, 72, 40)])
    return M


def hand():         # where the bag goes: steel table, a market's dial scale, canvas bags; front to -Z
    M = Mesh('HandIn'); W = 3.6
    M.box((-W, 2.7, -1.3), (W, 2.88, 1.3), (118, 124, 126))
    for x in (-W + .1, W - .3):
        for z in (-1.2, 1.0): M.box((x, 0, z), (x + .2, 2.7, z + .2), STEEL, '-y+y')
    M.box((-W + .4, .7, -1.0), (W - .4, .84, 1.0), mul(STEEL, 1.1))
    g = (54, 104, 82); M.prism([(-.75, 2.88), (.75, 2.88), (.55, 3.3), (.32, 4.9), (-.32, 4.9), (-.55, 3.3)], 2, -.35, .45, g)
    M.cyl((0, 4.75, -.25), (0, 4.75, .4), .82, 18, g, '+'); M.cyl((0, 4.75, -.46), (0, 4.75, -.25), .82, 18, (196, 170, 96)); M.face([(.82 * math.cos(2 * math.pi * i / 18), 4.75 + .82 * math.sin(2 * math.pi * i / 18), -.46) for i in range(18)][::-1], (236, 234, 224))
    for i in range(12):
        a = 2 * math.pi * i / 12; P = lambda q, w: (q * math.cos(a) - w * math.sin(a), 4.75 + q * math.sin(a) + w * math.cos(a), -.52); M.face([P(.6, -.025), P(.6, .025), P(.74, .025), P(.74, -.025)], (60, 60, 60))
    M.face([(-.12, 4.72, -.58), (.36, 5.2, -.58), (.4, 5.16, -.58), (-.02, 4.62, -.58)], (190, 44, 38)); M.box((-.12, 5.5, -.05), (.12, 5.75, .2), IRON); M.lathe((0, 5.75, .08), [(.2, 0), (1.05, .28), (1.0, .32), (0, .1)], 14, (200, 202, 204))
    for x, s, t in ((-2.3, 1, .2), (2.2, .85, -.4), (2.75, .7, .55)):        # tied canvas bags
        c = (168, 150, 112); M.lathe((x, 2.88, t * .6), [(.42 * s, 0), (.72 * s, .22 * s), (.78 * s, .6 * s), (.6 * s, 1.02 * s), (.16 * s, 1.24 * s), (.2 * s, 1.3 * s), (.34 * s, 1.55 * s), (0, 1.46 * s)], 11, [c, c, c, mul(c, .92), (92, 60, 40), c, mul(c, .8)])
    for i in range(5): M.box((-1.55 + .04 * (i % 2), 2.88 + i * .1, -.95), (-.95 + .04 * (i % 2), 2.96 + i * .1, .3), (124, 158, 118) if i % 2 else (150, 176, 138))
    return M


# ---- trophies: welded from scrap; pale, the game tints them. Each about 2.7 high on a plate
def plate(M): M.box((-.9, 0, -.55), (.9, .16, .55), mul(PALE, .8), '-y'); M.box((-.12, .16, -.1), (.12, .5, .1), mul(PALE, .7), '-y+y')


def t_bank():       # the wheel of a vault
    M = Mesh('Trophy_bank'); plate(M); c = (0, 1.65, 0)
    M.cyl((0, .4, 0), (0, .72, 0), .14, 8, mul(PALE, .8)); M.ring(c, (0, 0, 1), .98, .12, 20, 6, PALE); M.cyl((0, 1.65, -.2), (0, 1.65, .16), .3, 12, mul(PALE, .95), '-+')
    for i in range(5):
        a = math.pi / 2 + 2 * math.pi * i / 5; d = V((math.cos(a), math.sin(a), 0)); M.cyl(V(c) + d * .28, V(c) + d * .92, .075, 6, mul(PALE, .9)); M.cyl(V(c) + d * 1.08, V(c) + d * 1.36, .11, 7, PALE, '+')
    return M


def t_gems():       # a cut stone held by three spanners
    M = Mesh('Trophy_gems'); plate(M); n = 8
    P = lambda r, y, k=0: [(r * math.cos(2 * math.pi * (i + k) / n), y, r * math.sin(2 * math.pi * (i + k) / n)) for i in range(n)]
    a, b, d = P(.5, 2.65, .5), P(.88, 2.25), (0, 1.15, 0)
    F = [a]; C = [PALE]
    for i in range(n):
        j = (i + 1) % n; F += [[b[i], b[j], a[i]], [a[i], a[(i + 1) % n], b[j]], [b[i], b[j], d]]; C += [mul(PALE, .98), mul(PALE, .86), mul(PALE, .7 + .2 * (i % 2))]
    M.solid(F, (0, 2, 0), C)
    for i in range(3):
        t = 2 * math.pi * i / 3 + .5; D = lambda r, y: (r * math.cos(t), y, r * math.sin(t)); M.cyl(D(.12, .4), D(.65, 1.26), .1, 6, mul(PALE, .85)); M.cyl(D(.62, 1.2), D(1.0, 2.18), .09, 6, mul(PALE, .85)); M.cyl(D(.98, 2.12), D(.8, 2.4), .08, 5, mul(PALE, .8), '+')
    return M


def t_sedona():     # a hook and its rope
    M = Mesh('Trophy_sedona'); plate(M); r = .13
    M.cyl((0, .4, 0), (0, .75, 0), .16, 8, mul(PALE, .85)); Q = [(0, .7), (-.02, 1.0)] + [(.62 * math.sin(a), 1.42 - .52 * math.cos(a)) for a in [i * math.pi / 7 for i in range(1, 9)]]
    J = [(.05, .72)] + [(-.55 * math.sin(a) * 1.05, 1.5 - .75 * math.cos(a)) for a in [i * math.pi * 1.55 / 11 for i in range(1, 12)]]
    for p, q in zip(J, J[1:]): M.cyl((p[0], p[1], 0), (q[0], q[1], 0), r, 7, PALE, '+')
    M.cyl((J[-1][0], J[-1][1], 0), (J[-1][0] + .16, J[-1][1] - .5, 0), r * .8, 7, PALE, '+', r1=.02); M.ring((-.08, 2.5, 0), (0, 0, 1), .22, .08, 12, 5, PALE)
    for i in range(4): M.ring((0, .24 + i * .14, 0), (0, 1, 0), .5 - .055 * (i % 2), .075, 14, 5, mul(PALE, .72 + .1 * (i % 2)))
    return M


def t_truck():      # a little cash truck
    M = Mesh('Trophy_truck'); plate(M); c = PALE
    M.box((-1.1, .75, -.48), (.5, 2.1, .48), c); M.box((-1.0, 2.1, -.4), (.4, 2.18, .4), mul(c, .85)); M.prism([(.54, .75), (1.32, .75), (1.32, 1.25), (1.0, 1.85), (.54, 1.9)], 2, -.46, .46, mul(c, .94))
    M.box((-1.1, .52, -.36), (1.3, .75, .36), mul(c, .6))
    for x in (-.65, .85):
        for z in (-.5, .5): M.cyl((x, .5, z - .11), (x, .5, z + .11), .34, 12, mul(c, .72), '-+')
    for z in (-1, 1): M.box((-.75, 1.25, z * .53 - .03), (.15, 1.7, z * .53 + .03), mul(c, .7)); M.box((.68, 1.35, z * .5 - .02), (1.0, 1.72, z * .5 + .02), mul(c, .5))
    return M


def t_atm():        # the mouth of a cash machine, its notes in a fan
    M = Mesh('Trophy_atm'); plate(M); c = PALE
    M.prism([(.4, -.42), (.4, .42), (1.55, .42), (1.55, -.1), (1.2, -.42)], 0, -.85, .85, mul(c, .9)); M.box((-.7, 1.5, .02), (.7, 1.63, .36), mul(c, .5), '-y'); M.box((-.3, .75, -.47), (.3, 1.05, -.42), mul(c, .6))
    for i in range(5):
        a = math.radians(-34 + 17 * i); M.M = Matrix.Translation((0, 1.6, .17 - i * .11)) @ Matrix.Rotation(a, 4, 'Z'); M.box((-.27, .02, -.02), (.27, 1.12, .02), mul(c, .8 + .05 * i)); M.box((-.13, .4, -.075), (.13, .75, -.021), mul(c, .6), '+z')
    M.M = Matrix.Identity(4); return M


PIECES = [truss, lamp, vent, rack, tyres, drums, bench, tea, hand, t_bank, t_gems, t_sedona, t_truck, t_atm]


def build():
    out = []
    for f in PIECES:
        M = f(); m = M.name; fl = Mesh('floor'); 
        if m not in ('Truss', 'Lamp', 'Vent'): fl.box((-9, -.2, -6), (9, -.001, 6), PALE)
        bake([M], [M, fl], 1.0 if m.startswith('Trophy') else 1.6, k=.75, cap=.55, rays=48, weak=dict(fin=.35))
        out.append(M)
    return out

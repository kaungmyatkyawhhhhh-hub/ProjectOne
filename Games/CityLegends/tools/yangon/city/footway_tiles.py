"""footway_tiles.py (28 Dec 2026): renders the goods, plants and the cart's glass of the footway sheet from our own dense models.
sh tools/swarm/slot.sh "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b -P tools/yangon/city/footway_tiles.py [-- name name]
-> build/dress28/footway/tiles/<name>.png, <name>_n.png; footway_sheet.py puts them on the sheet."""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, Matrix, Euler
from footway_tiles_a import *

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'build', 'dress28', 'footway', 'tiles')
OUT = os.path.normpath(OUT)
rx = lambda a: Matrix.Rotation(a, 4, 'X'); ry = lambda a: Matrix.Rotation(a, 4, 'Y'); rz = lambda a: Matrix.Rotation(a, 4, 'Z'); T = Matrix.Translation


def heap(items, step, flat=False, tilt=1.2, w=.5, up=.12, layers=2):
    """things lying on a heap that is highest in the middle, seen from above; fills the whole square"""
    put(mesh([(-1, -1, -.03), (1, -1, -.03), (1, 1, -.03), (-1, 1, -.03)], [(0, 1, 2, 3)], mat((.16, .13, .10))))
    for la in range(layers):
        n = int(w / step) + 2
        for i in range(-n, n + 1):
            for j in range(-n, n + 1):
                x = (i + .5 * (j % 2) + la * .5 + R.uniform(-.22, .22)) * step
                y = (j * .87 + la * .4 + R.uniform(-.22, .22)) * step
                z = up * max(0, 1 - (x * x + y * y) / (w * w / 2)) + la * step * .42
                rot = Euler((R.uniform(-tilt, tilt), R.uniform(-tilt, tilt) if not flat else R.uniform(-.3, .3), R.uniform(0, 6.3)))
                put(R.choice(items), M=T((x, y, z)) @ rot.to_matrix().to_4x4())


def fruit(k):
    if k == 'tomato':
        ms = [mat(c, .28, .12, 6) for c in ((.72, .16, .09), (.78, .27, .11), (.66, .12, .08))]
        g = mat((.25, .38, .14)); star = tube([(0, .028, 0), (0, .04, .0)], .004, g)
        I = [ball(.036, .029, .035, m, .25) for m in ms]
        heap(I, .066)
    if k == 'lime':
        heap([ball(.024, .029, .024, mat(c, .4, .16, 8, .3)) for c in ((.38, .50, .13), (.47, .55, .17), (.30, .43, .12))], .048)
    if k == 'mango':
        heap([ball(.04, .058, .034, mat(c, .4, .15, 5)) for c in ((.82, .60, .16), (.77, .66, .22), (.68, .62, .22))], .078)
    if k == 'onion':
        heap([ball(.031, .029, .031, mat(c, .4, .22, 11), -.35) for c in ((.55, .24, .30), (.62, .33, .34), (.66, .43, .36))], .058)
    if k == 'aubergine':
        m = [mat(c, .22, .15, 5) for c in ((.27, .12, .27), (.35, .15, .32))]
        I = [tube([(math.sin(t * 1.3) * .02, (t - .5) * .2, 0) for t in [i / 12 for i in range(13)]], .021, q, 14, lambda t: math.sin(math.pi * (.06 + .9 * t)) ** .45 * (.75 + .35 * t)) for q in m]
        heap(I, .062, tilt=.35)
    if k == 'chilli':
        m = [mat(c, .25, .15, 5) for c in ((.70, .10, .07), (.62, .09, .06), (.32, .45, .12))]
        I = [tube([(math.sin(t * 2 + s) * .008, (t - .5) * .075, 0) for t in [i / 8 for i in range(9)]], .0065, q, 8, lambda t: (1 - t) ** .5 + .08) for s, q in enumerate(m)]
        heap(I, .021, tilt=.4, layers=3)
    if k == 'greens':
        m = [mat(c, .5, .22, 12, .3) for c in ((.22, .40, .12), (.32, .50, .16), (.16, .31, .10))]
        st = mat((.62, .70, .42))
        heap([leaf(.13, .06, q, R.uniform(.5, 1.4), .3) for q in m for _ in (0, 1)] + [tube([(0, 0, 0), (.004, .1, 0)], .005, st)], .042, tilt=.5, layers=3)
    if k == 'banana':
        m = [mat(c, .45, .2, 9) for c in ((.83, .68, .20), (.78, .66, .25), (.66, .62, .22))]
        def hand(q):
            out = []
            for i in range(6):
                a = (i - 2.5) * .2
                out.append(tube([(math.sin(a) * .1 * t + a * .05, -.13 * t + .035 * t * t, .035 * math.sin(3 * t)) for t in [j / 8 for j in range(9)]], .016, q, 8, lambda t: math.sin(math.pi * (.1 + .84 * t)) ** .4))
            return out
        H = [hand(q) for q in m]
        put(mesh([(-1, -1, -.02), (1, -1, -.02), (1, 1, -.02), (-1, 1, -.02)], [(0, 1, 2, 3)], mat((.16, .13, .10))))
        for j in range(-3, 5):
            for i in range(-3, 4):
                M = T((i * .13 + (j % 2) * .065, j * .085, .02 + R.uniform(0, .02))) @ rz(R.uniform(-.35, .35)) @ rx(-.25)
                for q in H[(i * 2 + j) % 3]:
                    put(q, M=M)
    if k == 'fried':
        m = [mat(c, .5, .3, 25, .8) for c in ((.72, .46, .18), (.62, .36, .12), (.78, .55, .25))]
        I = [tube([((t - .5) * .02, (t - .5) * .13, 0) for t in [i / 10 for i in range(11)]], .017, q, 10, lambda t: .8 + .25 * math.sin(t * 9)) for q in m] + [ball(.032, .02, .03, m[2])]
        heap(I, .046, tilt=.4)
    shoot(k, .46, .46, 224, OUT, sun=1.6, sky=.8)


SNACK = [((.74, .15, .12), (.86, .70, .20), (.90, .88, .82), (.88, .74, .30)), ((.16, .30, .55), (.80, .82, .84), (.78, .25, .18), (.86, .80, .55)),
         ((.84, .66, .16), (.70, .18, .12), (.30, .45, .20), (.86, .84, .76)), ((.24, .48, .26), (.86, .80, .40), (.86, .86, .80), (.75, .30, .15)),
         ((.80, .42, .14), (.88, .84, .70), (.55, .16, .12), (.90, .80, .40)), ((.62, .28, .45), (.88, .82, .80), (.35, .20, .42), (.88, .70, .75)),
         ((.82, .80, .76), (.20, .38, .55), (.75, .20, .16), (.25, .50, .60))]


def packs(w, h, d, seeds=3):
    return [cushion(w * R.uniform(.92, 1.08), h * R.uniform(.92, 1.08), d, printed(c, 10 * i + s), 10 * i + s) for i, c in enumerate(SNACK) for s in range(seeds)]


def hang():
    I, S = packs(.13, .185, .028), packs(.075, .1, .016)
    rope, bag = mat((.45, .42, .36)), mat((.80, .76, .66), .3)
    put(tube([(-.8, .46, 0), (-.3, .445, 0), (.2, .447, 0), (.8, .46, 0)], .005, rope))
    x = -.72
    while x < .74:
        big = R.random() < .62
        n = R.choice((3, 4)) if big else R.choice((6, 7, 8))
        it = R.choice(I if big else S); st = .165 if big else .092
        L = n * st
        put(tube([(x, .45, .0), (x, .45 - L, .0)], .003, rope))
        for i in range(n):
            q = it if R.random() < .75 else R.choice(I if big else S)
            put(q, M=T((x + R.uniform(-.012, .012), .45 - .05 - st * (i + .45), .02 + .012 * (n - i) + R.uniform(0, .03))) @ rz(R.uniform(-.14, .14)) @ ry(R.uniform(-.4, .4)) @ rx(-.12))
        x += R.uniform(.115, .14) if big else R.uniform(.075, .095)
    shoot('hang', 1.6, .96, 640, OUT, sun=1.5, sky=.85)


def tray():
    """the table's goods from above: eight open cartons with rows of packets"""
    I = packs(.105, .15, .02, 2)
    ca = mat((.55, .42, .28), .9, .15, 20)
    put(mesh([(-1, -1, -.02), (1, -1, -.02), (1, 1, -.02), (-1, 1, -.02)], [(0, 1, 2, 3)], mat((.2, .16, .12))))
    for cx in range(4):
        for cy in range(2):
            x0, y0 = -.8 + cx * .4, -.5 + cy * .5
            for a, b, c, d in ((x0, y0, .4, .012), (x0, y0 + .488, .4, .012), (x0, y0, .012, .5), (x0 + .388, y0, .012, .5)):
                v = [(a + i * c, b + j * d, z) for z in (0, .1) for i, j in ((0, 0), (1, 0), (1, 1), (0, 1))]
                put(mesh(v, [(4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], ca, False))
            k = R.sample(I, 2)
            for j in range(7):
                for i in range(3):
                    put(k[i % 2 if cx % 2 else 0], M=T((x0 + .08 + i * .12 + R.uniform(-.01, .01), y0 + .43 - j * .058, .05 + R.uniform(0, .025))) @ rz(R.uniform(-.12, .12)) @ rx(.62))
    shoot('tray', 1.6, 1.0, 512, OUT, sun=1.4, sky=.9)


def aim(d, roll=0., twist=0.):
    """y axis along d"""
    d = Vector(d).normalized()
    q = Vector((0, 1, 0)).rotation_difference(d).to_matrix().to_4x4()
    return q @ ry(roll)


def plant(k):
    """cards 0.9 wide and 1.2 high, the foot of the plant at the bottom middle"""
    stem = mat((.30, .27, .16), .8)
    B = Vector((0, -.6, 0))
    if k == 'p_croton':
        m = [mat(c, .4, .25, 14) for c in ((.20, .36, .10), (.30, .44, .13), (.16, .28, .09), (.62, .56, .18), (.55, .22, .12))]
        lv = [leaf(.21, .062, q, .9, .2) for q in m]
        for s in range(11):
            a, lean = R.uniform(0, 6.3), R.uniform(.05, .62)
            L = R.uniform(.62, 1.0) * (1 - .3 * lean)
            d = Vector((math.cos(a) * lean, 1, math.sin(a) * lean * .6)).normalized()
            put(tube([B, B + d * L], .007, stem, 6))
            for i in range(26):
                t = .22 + .78 * i / 26
                p = B + d * L * t; b = i * 2.4
                put(R.choice(lv[:3] if t < .7 else lv), M=T(p) @ aim((math.cos(b), .75 + .5 * t, math.sin(b)), R.uniform(-.4, .4)))
    if k == 'p_snake':
        m = [mat(c, .42, .28, 22) for c in ((.22, .33, .16), (.28, .40, .20))]
        e = mat((.68, .66, .30), .45, .12)
        for s in range(30):
            a, r = R.uniform(0, 6.3), R.uniform(0, .13)
            L, W = R.uniform(.55, 1.08), R.uniform(.05, .07)
            d = (math.cos(a) * r * 2.0, 1, math.sin(a) * r * 1.5)
            M = T(B + Vector((math.cos(a) * r, 0, math.sin(a) * r))) @ aim(d, R.uniform(-.9, .9))
            put(leaf(L, W, e, R.uniform(-.1, .25), .3, 1.1), M=M)
            put(leaf(L * .985, W * .74, R.choice(m), R.uniform(-.1, .2), .3, 1.1), M=M @ T((0, .002, .004)))
    if k == 'p_palm':
        m = [mat(c, .45, .2, 6) for c in ((.28, .42, .13), (.36, .50, .16), (.44, .50, .17))]
        for s in range(15):
            a, L = R.uniform(0, 6.3), R.uniform(.7, 1.15)
            sp = R.uniform(.25, .75)
            P = [B + Vector((math.cos(a) * sp * L * t ** 1.7, L * t * (1 - .28 * t * sp), math.sin(a) * sp * L * .6 * t ** 1.7)) for t in [i / 16 for i in range(17)]]
            put(tube(P, .0055, R.choice(m), 6, lambda t: 1.2 - t))
            for i in range(5, 17):
                d = (P[i] - P[i - 1]).normalized()
                for sd in (-1, 1):
                    n = d.cross(Vector((0, 0, 1))).normalized() * sd
                    put(leaf(.22 * (1 - .5 * abs(i / 16 - .55)), .019, m[(s + i) % 3], .8, .2), M=T(P[i]) @ aim(d * .8 + n + Vector((0, -.1, .25)), 0))
    if k == 'p_flower':
        m = [mat(c, .5, .25, 14) for c in ((.20, .34, .11), (.30, .42, .15), (.24, .38, .15))]
        f = [mat(c, .6, .15, 9) for c in ((.72, .22, .38), (.78, .36, .48))]
        lv, fl = [leaf(.062, .036, q, .7, .2, n=4) for q in m], [leaf(.034, .028, q, .6, .3, n=4) for q in f]
        for s in range(34):
            a, lean = R.uniform(0, 6.3), R.uniform(.05, .95)
            L = R.uniform(.55, .98) * (1 - .32 * lean)
            d = Vector((math.cos(a) * lean, 1, math.sin(a) * lean * .6)).normalized()
            P = [B + d * L * t + Vector((0, -.2 * lean * t * t, 0)) for t in [i / 8 for i in range(9)]]
            put(tube(P, .0045, stem, 5))
            for i in range(34):
                t = .2 + .8 * i / 34; j = min(int(t * 8), 7); p = P[j].lerp(P[j + 1], t * 8 - j)
                b = R.uniform(0, 6.3)
                put(R.choice(lv), M=T(p) @ aim((math.cos(b), .5, math.sin(b)), R.uniform(-.6, .6)))
            if s % 3 == 0:
                for i in range(12):
                    p = P[-1] + Vector([R.uniform(-.045, .045) for _ in '123']); b = R.uniform(0, 6.3)
                    put(R.choice(fl), M=T(p) @ aim((math.cos(b), .3, math.sin(b)), R.uniform(-1, 1)))
    shoot(k, .9, 1.2, 312, OUT, sun=1.7, sky=.75)


def wheel():
    ty, rim, sp = mat((.10, .10, .10), .8), mat((.60, .60, .58), .35), mat((.50, .50, .50), .4)
    ring = lambda r, q, m: put(tube([(math.cos(a) * r, math.sin(a) * r, 0) for a in [2 * math.pi * i / 64 for i in range(65)]], q, m, 10))
    ring(.325, .018, ty); ring(.300, .011, rim)
    put(tube([(0, 0, -.04), (0, 0, .04)], .02, rim, 14)); put(ball(.02, .02, .02, rim), (0, 0, .03))
    for i in range(20):
        a = 2 * math.pi * i / 20; b = a + (.5 if i % 2 else -.5)
        put(tube([(math.cos(b) * .018, math.sin(b) * .018, .02 * (1 if i % 4 < 2 else -1)), (math.cos(a) * .3, math.sin(a) * .3, 0)], .0030, sp, 6))
    shoot('wheel', .7, .7, 320, OUT, sun=1.2, sky=.9)


def glass():
    """the cart's glass case from the street: two shelves of fried food, bowls and tins behind the pane"""
    steel, dark, white = mat((.62, .63, .62), .35, .1, 5), mat((.30, .29, .27), .7), mat((.84, .82, .76), .3, .06)
    fr = [mat(c, .5, .3, 25, .8) for c in ((.70, .45, .18), (.60, .35, .12), (.76, .54, .25))]
    rods = [tube([(0, (t - .5) * .12, 0) for t in [i / 8 for i in range(9)]], .015, q, 10, lambda t: .8 + .25 * math.sin(t * 9)) for q in fr]
    balls = [ball(.027, .021, .027, q) for q in fr]; reds = [ball(.026, .022, .026, mat((.62, .15, .09), .3))]; gr = [leaf(.09, .05, mat((.24, .40, .13)), .8)]
    nood = [tube([(math.cos(a) * (.05 + .01 * math.sin(3 * a + s)), .008 * math.sin(5 * a + s), math.sin(a) * .05) for a in [i / 20 * 6.3 for i in range(21)]], .004, mat((.84, .74, .46), .5), 6) for s in range(4)]
    v = [(-.62, -.4, -.5), (.62, -.4, -.5), (.62, .4, -.5), (-.62, .4, -.5)]
    put(mesh(v, [(0, 1, 2, 3)], dark))
    for y in (-.36, -.02):
        put(mesh([(-.62, y, -.5), (.62, y, -.5), (.62, y, .04), (-.62, y, .04), (-.62, y - .018, .04), (.62, y - .018, .04)], [(3, 2, 1, 0), (4, 5, 2, 3)], steel, False))
    for x, y, k in ((-.42, -.36, 0), (-.13, -.36, 1), (.16, -.36, 2), (.45, -.36, 3), (-.45, -.02, 3), (-.2, -.02, 4), (.06, -.02, 0), (.40, -.02, 1)):
        put(lathe([(.001, .0), (.1, .0), (.125, .055), (.12, .055), (.1, .01)], 28, white if k > 2 else steel), (x, y + .005, -.17))
        L = (rods, balls, reds + gr, nood, gr + balls)[k]
        for i in range(34):
            a, r = R.uniform(0, 6.3), .10 * R.random() ** .5
            put(R.choice(L), M=T((x + math.cos(a) * r, y + .05 + .07 * (1 - r / .1) + R.uniform(0, .015), -.17 + math.sin(a) * r)) @ rz(R.uniform(-1.5, 1.5) if k != 3 else 0) @ rx(R.uniform(-.7, .7)))
    for i in range(4):
        put(lathe([(.03, 0), (.03, .11), (.018, .13), (.018, .16), (.001, .16)], 16, mat(R.choice(((.60, .20, .10), (.75, .62, .25), (.35, .22, .12))), .3)), (.2 + i * .062 - .02, .0, -.36))
    shoot('glass', 1.2, .75, 512, OUT, sun=.9, sky=.8)


JOBS = dict(hang=hang, tray=tray, wheel=wheel, glass=glass, **{k: (lambda k=k: fruit(k)) for k in ('tomato', 'lime', 'mango', 'onion', 'aubergine', 'chilli', 'greens', 'banana', 'fried')},
            **{k: (lambda k=k: plant(k)) for k in ('p_croton', 'p_snake', 'p_palm', 'p_flower')})
want = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else list(JOBS)
for k in want:
    wipe(); R.seed(k); JOBS[k](); print('TILE', k, flush=True)

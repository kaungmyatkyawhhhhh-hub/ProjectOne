"""The moving pieces of the big prison, each round its own origin, seen from -Z (sheet/cellhouse_sheet.jpg doors, rooms_sheet.jpg handle, pulley, lid).
CellDoor, Gate, MainGate, FenceGate, WaterGate: middle of the foot at 0. Grate: lies flat, origin = middle of its hinge edge, the lid reaches from
Z 0 to Z -6 (it opens by turning about X). FuseHandle: origin = its pivot, points up. CableHandle: the cable runs along Z through the origin, the
wheel sits on it, the two-hand bar (along X) hangs 2.6 under it. CamHead / LampHead: the turning point at 0, looks to -Z. Beacon: foot at 0.
Truck: middle of the ground under the box at 0, drives to -Z, doors at +Z; TruckDoorL / R: the hinge's foot at 0, goes to (+-3.6, 2.1, 7.06).
OFF = where each piece lies in the file (run.py writes it to off.json)."""
from base import *
import base
from build_yard import smooth, tube, stain, rusty, ballish, Sun, TEAL, RUST, CHECK
GROUP = 'PrisonBits'
R = random.Random(28)
GLOW = ('LampGlass', 'CamEye', 'BeaconGlass'); THIN = ('FenceGateNet',)
LOOKS = dict(Truck=(.4, .05), TruckDoorL=(.4, .05), TruckDoorR=(.4, .05), MainGate=(.55, .1), Grate=(.6, .3), WaterGate=(.7, .2))
DOOR, DOORL, DOORD = (34, 78, 78), (46, 98, 96), (24, 56, 58)              # dark teal: bars, edges, shade
GATE, GATEL, GATED = (50, 118, 114), (66, 138, 132), (34, 84, 84)
BARE, CREAMW, GREY, TDARK, IRON, IRONL = (164, 142, 116), (238, 230, 208), (150, 156, 156), (50, 54, 58), (92, 84, 78), (126, 112, 100)


def blob(cx, cy, rx, ry, n=7):
    return [(cx + rx * R.uniform(.55, 1.1) * math.cos(2 * math.pi * i / n), cy + ry * R.uniform(.55, 1.1) * math.sin(2 * math.pi * i / n)) for i in range(n)]


def drip(cx, top, w, l):
    """A run of rust: broad under the rail, thin at its end."""
    return [(cx - w, top), (cx + w * .85, top), (cx + w * .55, top - l * R.uniform(.25, .4)), (cx + w * .2, top - l), (cx - w * .15, top - l * .92), (cx - w * .6, top - l * R.uniform(.3, .5))]


def sheet(m, x0, x1, y0, y1, z, side, col, spots=(), spotcol=BARE, tag=None, pts=(), foot=None):
    """A steel sheet with flaked spots (the bare or rusty metal under the paint). foot = (height, colour): a ragged rusty foot."""
    w, h = x1 - x0, y1 - y0; o, u = ((x1, y0, z), (-1, 0, 0)) if side < 0 else ((x0, y0, z), (1, 0, 0)); f = (lambda x: x1 - x) if side < 0 else (lambda x: x - x0)
    S = [[(f(min(max(a, x0 + .03), x1 - .03)), min(max(b, y0 + .03), y1 - .03) - y0) for a, b in s] for s in spots]; L = [s + s[:1] for s in S]
    if foot:
        n = max(3, round(w / .9)); edge = [(w * i / n, foot[0] * R.uniform(.35, 1.25)) for i in range(n + 1)]; L.append(edge)
        at = lambda x: next(a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0]) for a, b in zip(edge, edge[1:]) if x <= b[0] + 1e-6)
    m.panel(o, u, UP, (w, h), lambda x, y: spotcol if any(inside(s, x, y) for s in S) else foot[1] if foot and y < at(min(x, w)) else col, L, [(f(a), b - y0) for a, b in pts], tag)


def bars(m, x0, x1, n, y0, y1, r, col, sides=6, cuts=None):
    for i in range(1, n): q = x0 + (x1 - x0) * i / n; m.cyl((q, y0, 0), (q, y1, 0), r, sides, col, phase=.15, cuts=cuts)


def frame(m, w, h, t, d, col, foot=0., top=None):
    x = w / 2
    for s in (-1, 1): m.box((min(s * x, s * (x - t)), foot, -d), (max(s * x, s * (x - t)), h, d), col, cuts=[1.4, h * .6], axis=1)
    m.box((-x + t, foot, -d + .02), (x - t, foot + t, d - .02), col, '-x+x'); m.box((-x + t, h - t, -d + .02), (x - t, h, d - .02), top or col, '-x+x')


def lockplate(m, x0, x1, y0, y1, d, col, hole):
    """The solid belt with the lock: paint flaked off where hands and keys hit it."""
    for s in (-1, 1):
        sp = [blob(R.uniform(x0 + .5, x1 - .5), R.choice((y0 + .22, y1 - .2, (y0 + y1) / 2)), R.uniform(.3, .75), R.uniform(.12, .26)) for _ in range(3)]; sheet(m, x0, x1, y0, y1, s * d, s, col, sp, BARE, 'plate')
        m.box((hole - .28, (y0 + y1) / 2 - .34, min(s * d, s * (d + .08))), (hole + .28, (y0 + y1) / 2 + .34, max(s * d, s * (d + .08))), (112, 114, 112), '+z' if s < 0 else '-z')
        k = s * (d + .081 + .05); quad(m, [(hole - .06, (y0 + y1) / 2 - .16, k), (hole + .06, (y0 + y1) / 2 - .16, k), (hole + .06, (y0 + y1) / 2 + .1, k), (hole - .06, (y0 + y1) / 2 + .1, k)], (0, 0, s), (24, 24, 26))
    quad(m, [(x0, y1, -d), (x1, y1, -d), (x1, y1, d), (x0, y1, d)], UP, mul(col, 1.15)); quad(m, [(x0, y0, -d), (x1, y0, -d), (x1, y0, d), (x0, y0, d)], -UP, mul(col, .8))


def celldoor():
    m = ME('CellDoor', 'bar'); w, h = 5.3, 8.7; bars(m, -2.35, 2.35, 7, .3, h - .3, .1, DOOR); m.tag = 'frame'; n0 = len(m.T); frame(m, w, h - .02, .34, .16, DOORL)
    for y in (1.9, 6.5): m.box((-2.31, y, -.13), (2.31, y + .22, .13), DOORL, '-x+x')
    lockplate(m, -2.31, 2.31, 3.35, 4.55, .19, DOOR, 1.75); m.tag = 'lock'
    for s in (-1, 1): m.box((-2.2, 3.72, min(s * .19, s * .38)), (-1.98, 4.18, max(s * .19, s * .38)), (120, 122, 120), '+z' if s < 0 else '-z')       # the pull
    m.box((2.65, 3.75, -.09), (2.78, 4.1, .09), (150, 150, 146), '-x')                                                                                          # the bolt
    for x in (-1.9, 1.9):                                                  # hangers: two plates with the cell house's rail (Y 9.05 .. 9.4, .4 deep) between them
        for s in (-1, 1): m.box((x - .16, h - .62, min(s * .26, s * .33)), (x + .16, h + .72, max(s * .26, s * .33)), DOORD); m.lathe((x, h + .5, s * .33), [(.13, 0), (.13, .05), (0, .06)], 7, (120, 122, 122), axis=(0, 0, s))
    stain(m, n0, lambda p, c: mix(c, RUST, .35 * math.exp(-max(p.y, 0) / .5)))


def gate():
    m = ME('Gate', 'bar'); w, h = 9.2, 9.6; bars(m, -4.2, 4.2, 11, .5, h - .3, .115, DOOR); m.tag = 'frame'; n0 = len(m.T); frame(m, w, h, .4, .18, DOORL, foot=.22)
    for y in (2.35, 7.): m.box((-4.2, y, -.14), (4.2, y + .24, .14), DOORL, '-x+x')
    lockplate(m, -4.2, 4.2, 3.9, 5.1, .21, DOOR, 3.55); m.tag = 'lock'
    for s in (-1, 1): m.box((2.55, 4.24, min(s * .21, s * .5)), (2.8, 4.8, max(s * .21, s * .5)), (120, 122, 120), '+z' if s < 0 else '-z')
    m.box((4.6, 4.3, -.1), (4.74, 4.7, .1), (150, 150, 146), '-x')
    for x in (-3.3, 3.3):                                                  # wheels on the floor rail
        for s in (-1, 1): m.lathe((x, .27, 0), [(.27, .0), (.27, .22), (.12, .24), (0, .24)], 10, [(66, 68, 70), (118, 120, 120), (84, 86, 88)], axis=(0, 0, s))
        m.box((x - .5, .3, -.36), (x + .5, .76, -.2), DOORD); m.box((x - .5, .3, .2), (x + .5, .76, .36), DOORD)
    stain(m, n0, lambda p, c: mix(c, RUST, .4 * math.exp(-max(p.y - .2, 0) / .5)))


def maingate():
    """22 x 13: a steel frame, five bays of ribbed sheet, a small door in the second bay (its line, hinges, latch and look-hole), rust from the foot up."""
    m = ME('MainGate', 'frame'); X, H, F = 11., 13., .42; n0 = len(m.T); posts = [-X, -6.7, -2.3, 2.3, 6.7, X]; RU = (140, 86, 58)
    for x, s in ((-X, 1), (X, -1)): m.box((min(x, x + s * .5), F, -.3), (max(x, x + s * .5), H, .3), GATEL, cuts=[1.8, 7.], axis=1)
    for y0, y1, c in ((F, F + .5, GATED), (H - .5, H, GATEL)): m.box((-X + .5, y0, -.27), (X - .5, y1, .27), c, '-x+x', [-6., 0, 6.], 0)
    m.box((-X + .5, 7.7, -.26), (X - .5, 8.1, .26), GATEL, '-x+x', [-6., 0, 6.], 0)
    for x in posts[1:-1]: m.box((x - .2, F + .5, -.2), (x + .2, 7.7, .2), GATEL, '-y+y', [2.2], 1); m.box((x - .2, 8.1, -.2), (x + .2, H - .5, .2), GATEL, '-y+y')
    door = 3                                                              # bay 2.3..6.7 holds the small door
    for i, (a, b) in enumerate(zip(posts, posts[1:])):
        a, b = a + (.5 if i == 0 else .2), b - (.5 if i == 4 else .2)
        for y0, y1 in ((F + .5, 7.7), (8.1, H - .5)):
            low = y0 < 3; g = (b - a) / 4; sp = [drip(a + g * (k + .5) + R.uniform(-.1, .1), y1 - .04, R.uniform(.14, .27), R.uniform(.8, 2.3)) for k in R.sample((0, 1, 2, 3), 2)] if not (low and i == door) else []
            for s in (-1, 1): sheet(m, a, b, y0, y1, s * .06, s, mul(GATE, (1., .96, 1.03, .98, 1.01)[i]), sp if s < 0 else sp[:1], mix(GATE, RU, .62), 'ext', [((a + b) / 2, 4.2)] if low and i == door else (), (.75, RU) if low else None)
            m.tag = 'rib'; n = 4
            for k in range(1, n):                                         # pressed ribs, open at the back
                x = a + (b - a) * k / n
                for s in (-1, 1):
                    if low and i == door: continue
                    y2 = y1 - .15; y3 = y0 + (.15 if not low else .1); c = mul(GATEL, .97); z0, z1 = s * .06, s * .17
                    quad(m, [(x - .1, y3, z1), (x + .1, y3, z1), (x + .1, y2, z1), (x - .1, y2, z1)], (0, 0, s), c, [mix(c, RU, .55)] * 2 + [c] * 2 if low else None)
                    for q in (-1, 1): quad(m, [(x + q * .1, y3, z1), (x + q * .2, y3, z0), (x + q * .2, y2, z0), (x + q * .1, y2, z1)], (q, 0, s * .5), c, [mix(c, RU, .5)] * 2 + [c] * 2 if low else None)
            m.tag = 'frame'
    a, b, y0, y1 = 2.72, 6.28, F + .62, 7.45                               # the small door: a raised frame, a gap line round it, hinges, latch, look-hole
    for s in (-1, 1):
        z = lambda d: s * d; bx = lambda lo, hi, c, sk='', cut=None, ax=0: m.box((lo[0], lo[1], min(z(lo[2]), z(hi[2]))), (hi[0], hi[1], max(z(lo[2]), z(hi[2]))), c, ('+z' if s < 0 else '-z') + sk, cut, ax); n = (0, 0, s)
        for q0, q1, r0, r1 in ((a - .13, a, y0, y1), (b, b + .13, y0, y1), (a, b, y1, y1 + .13)): quad(m, [(q0, r0, z(.115)), (q1, r0, z(.115)), (q1, r1, z(.115)), (q0, r1, z(.115))], n, (22, 40, 42))
        bx((a, y0, .06), (a + .26, y1, .2), GATEL, '', [2.2], 1); bx((b - .26, y0, .06), (b, y1, .2), GATEL, '', [2.2], 1); bx((a + .26, y1 - .26, .06), (b - .26, y1, .19), GATEL, '-x+x'); bx((a + .26, y0, .06), (b - .26, y0 + .3, .19), GATED, '-x+x'); bx((a + .26, 3.5, .06), (b - .26, 3.72, .17), GATEL, '-x+x')
        bx((4.02, 5.35, .06), (4.98, 5.95, .2), GATED); quad(m, [(4.14, 5.47, z(.255)), (4.86, 5.47, z(.255)), (4.86, 5.83, z(.255)), (4.14, 5.83, z(.255))], n, (26, 32, 34))
        bx((a + .3, 3.95, .06), (a + .72, 4.75, .24), (112, 114, 112)); m.cyl((a + .5, 4.2, z(.24)), (a + .5, 4.2, z(.42)), .07, 5, STEEL); m.cyl((a + .5, 4.2, z(.42)), (a + 1., 4.2, z(.42)), .08, 5, STEEL, '-+')
        if s < 0:
            for y in (1.7, 3.9, 6.3): m.cyl((b + .06, y, -.27), (b + .06, y + .55, -.27), .1, 6, (108, 110, 108), '-+')
    for x in (-9., -3.2, 3.2, 9.):                                         # wheels and their forks
        for s in (-1, 1): m.lathe((x, .42, 0), [(.42, 0), (.42, .16), (.2, .2), (0, .2)], 10, [(62, 64, 66), (112, 114, 114), (80, 82, 84)], axis=(0, 0, s))
        for s in (-1, 1): m.box((x - .3, .3, min(s * .24, s * .34)), (x + .3, 1.1, max(s * .24, s * .34)), GATED)
    for i in range(12): x = -10.2 + i * 20.4 / 11; m.cyl((x, H, 0), (x, H + .75, 0), .13, 4, GATED, r1=.01)          # short points on top
    stain(m, n0, lambda p, c: mix(c, RU, .5 * math.exp(-max(p.y - .5, 0) / .7) + .16 * max(0, noise.noise(p * .55))))


def fencegate():
    m = ME('FenceGate', 'pipe'); w, h = 8., 9.; x = w / 2 - .17; n0 = len(m.T); c = (134, 144, 144)
    for s in (-1, 1): m.cyl((s * x, .3, 0), (s * x, h, 0), .17, 7, c, '+', [.15])
    for y in (.47, 4.3, h - .17): m.cyl((-x, y, 0), (x, y, 0), .13 if y == 4.3 else .15, 7, c)
    m.cyl((-x + .1, .8, 0), (x - .1, 4.05, 0), .08, 5, c); m.cyl((-x + .1, 4.6, 0), (x - .1, h - .45, 0), .08, 5, c)
    m.box((x - .45, 4.0, -.3), (x + .17, 4.95, .3), DOORL); m.box((x - .22, 4.3, -.37), (x - .02, 4.7, -.3), (200, 176, 104), '+z'); m.box((x - .22, 4.3, .3), (x - .02, 4.7, .37), (200, 176, 104), '-z')
    for q in (-x + .9, x - .9):
        for s in (-1, 1): m.lathe((q, .3, 0), [(.3, 0), (.3, .21), (0, .25)], 9, [(62, 64, 66), (112, 114, 114)], axis=(0, 0, s))
    for i in range(9): q = -x + .4 + i * (2 * x - .8) / 8; m.cyl((q, h - .05, 0), (q, h + .32, 0), .05, 3, c, r1=.01)
    stain(m, n0, rusty(.55, .8)); g = ME('FenceGateNet', 'net')
    for s in (-1, 1): quad(g, [(-x, .47, s * .02), (x, .47, s * .02), (x, h - .17, s * .02), (-x, h - .17, s * .02)], (0, 0, s), (176, 180, 180))


def grate():
    """The drain's iron lid: rim, crossed raised bars, a grip at the far edge, ribs under it, two hinge eyes."""
    m = ME('Grate', 'lid'); a, t = 3., .2; c, l, d = IRON, IRONL, mul(IRON, .7)
    flat('Grate', 'lid', -a + .3, a - .3, -5.7, -.3, t, 1, c, step=1.8); flat('Grate', 'lid', -a, a, -6., 0., 0., -1, d, step=3.)
    for lo, hi, sk in (((-a, 0, -6.), (-a + .3, t + .12, 0), '-y'), ((a - .3, 0, -6.), (a, t + .12, 0), '-y'), ((-a + .3, 0, -6.), (a - .3, t + .12, -5.7), '-y-x+x'), ((-a + .3, 0, -.3), (a - .3, t + .12, 0), '-y-x+x')): m.box(lo, hi, l, sk)
    for i in range(6):                                                    # tread: short raised bars, turned one way and the other
        for j in range(6):
            x, z = -2.25 + i * .9, -5.25 + j * .9
            if i in (2, 3) and j == 0: continue
            s = 1 if (i + j) % 2 else -1; u, v = V((.3, 0, .3 * s)), V((-.075 * s, 0, .075)); o = V((x, t, z)); p = V((0, .07, 0)); q = [o - u - v, o + u - v, o + u + v, o - u + v]; k = [o - u * .8 + p, o + u * .8 + p]
            quad(m, [q[0], q[1], k[1], k[0]], UP - v * 8, l); quad(m, [q[3], q[2], k[1], k[0]], UP + v * 8, l)
    m.box((-.7, t, -5.55), (-.5, t + .4, -5.3), l, '-y'); m.box((.5, t, -5.55), (.7, t + .4, -5.3), l, '-y'); m.box((-.7, t + .4, -5.58), (.7, t + .58, -5.27), (150, 138, 124))
    for x in (-1.8, 1.8): m.box((x - .12, -.22, -5.6), (x + .12, 0, -.4), d, '+y')
    for x in (-1.9, 1.9): m.cyl((x - .4, .12, .1), (x + .4, .12, .1), .17, 7, (110, 104, 98), '-+')


def watergate():
    m = ME('WaterGate', 'bar'); w, h, n = 9., 8., 11; r = .15; wet = (74, 88, 70)
    for i in range(n):
        x = -4.27 + 8.54 * i / (n - 1); m.box((x - r, .75, -r), (x + r, h - .2, r), IRON, '-y+y', [2.4], 1)
        for q in ((-1, 0), (1, 0), (0, -1), (0, 1)): e = (q[1] * r, q[0] * r); quad(m, [(x + q[0] * r - e[0], .75, q[1] * r - e[1]), (x + q[0] * r + e[0], .75, q[1] * r + e[1]), (x, 0, 0)], (q[0], -.2, q[1]), IRONL)
    m.tag = 'strap'
    for y in (1.5, 4.3, 7.05):
        for s in (-1, 1):
            m.box((-w / 2, y, min(s * .15, s * .27)), (w / 2, y + .5, max(s * .15, s * .27)), IRONL)
            for i in range(0, n, 2): x = -4.27 + 8.54 * i / (n - 1); m.lathe((x, y + .25, s * .27), [(.12, 0), (0, .08)], 5, (150, 132, 116), axis=(0, 0, s))
    m.box((-w / 2, h - .3, -.21), (w / 2, h, .21), IRON)
    for x in (-1.6, 1.6): m.ring((x, h + .2, 0), (0, 0, 1), .27, .08, 8, 4, IRONL)
    stain(m, 0, lambda p, c: mix(mix(c, RUST, .55 * max(0, noise.noise(p * .8) + .25)), wet, .75 * math.exp(-max(p.y - .3, 0) / 1.)))


def fuse():
    """A knife switch's handle: hub, two copper blades, a red grip across the top."""
    m = ME('FuseHandle', 'handle'); cu, cul = (190, 128, 72), (218, 160, 98)
    m.cyl((-.34, 0, 0), (.34, 0, 0), .17, 8, (150, 112, 70), '-+'); m.cyl((-.42, 0, 0), (.42, 0, 0), .08, 6, STEELD, '-+')
    for s in (-1, 1): x = s * .2; m.prism([(0., -.15), (0., .15), (1.3, .1), (1.3, -.1)], 0, x - .05, x + .05, cu, '-+', [cu, cul, cu, cul])
    m.box((-.34, 1.16, -.17), (.34, 1.38, .17), (70, 62, 56))
    m.lathe((-.8, 1.52, 0), [(0, 0), (.15, .03), (.2, .12), (.18, .5), (.18, 1.1), (.2, 1.48), (.15, 1.57), (0, 1.6)], 9, [(170, 34, 30), (206, 48, 40), (206, 48, 40), (188, 40, 34), (206, 48, 40), (206, 48, 40), (170, 34, 30)], axis=(1, 0, 0), sharp=70)


def cable():
    """The wheel stands on the cable (the cable is the line x = 0, y = 0 along Z); two plates hold it, a rod and a bar for two hands."""
    m = ME('CableHandle', 'wheel'); c = .1 + .42; g, gl, k = (84, 88, 92), (132, 136, 138), (40, 42, 44)
    for s in (-1, 1): m.lathe((0, c, 0), [(.42, 0), (.62, .16), (.62, .24), (.46, .17), (.16, .17), (.16, .27), (0, .27)], 11, [k, gl, gl, mul(g, .75), gl, gl], axis=(s, 0, 0), sharp=40)
    m.tag = 'plate'
    for s in (-1, 1):
        m.prism([(c + .24, -.2), (c + .24, .2), (-.75, .16), (-.75, -.16)], 0, min(s * .3, s * .4), max(s * .3, s * .4), DOORL); m.cyl((s * .4, c, 0), (s * .5, c, 0), .13, 6, gl, '-+')
    m.box((-.4, -1., -.17), (.4, -.75, .17), DOORL); m.cyl((0, -2.5, 0), (0, -1., 0), .1, 7, gl); m.cyl((0, -1.2, 0), (0, -1., 0), .17, 7, g, '-')
    m.cyl((-1.55, -2.6, 0), (1.55, -2.6, 0), .11, 7, gl, '-+'); m.box((-.24, -2.8, -.17), (.24, -2.4, .17), DOORL)
    for s in (-1, 1): m.lathe((s * .42, -2.6, 0), [(.11, 0), (.18, .02), (.17, .5), (.17, .55), (.18, 1.02), (.11, 1.05)], 8, [(150, 54, 44), (164, 60, 48), (130, 46, 38), (164, 60, 48), (150, 54, 44)], axis=(s, 0, 0), sharp=30)


def beacon():
    m = ME('Beacon', 'foot'); d, l = (58, 62, 66), (128, 132, 132)
    m.lathe((0, 0, 0), [(.78, 0), (.78, .14), (.62, .24), (.56, .24), (.56, .5), (.62, .54), (.62, .66), (0, .66)], 12, [d, l, l, d, l, d, d])
    m.lathe((0, 1.62, 0), [(.3, 0), (.34, .1), (.12, .2), (0, .22)], 10, [d, l, l], sharp=60)
    for i in range(4): a = math.pi / 4 + i * math.pi / 2; u = V((math.cos(a), 0, math.sin(a))); tube(m, [u * .6 + V((0, .6, 0)), u * .62 + V((0, 1.3, 0)), u * .27 + V((0, 1.7, 0))], .045, 4, l, V((-u.z, 0, u.x)))
    g = ME('BeaconGlass', 'glass'); r, q = (232, 44, 34), (255, 120, 90); g.lathe((0, .66, 0), [(.48, 0), (.5, .3), (.48, .62), (.36, .88), (.2, .98)], 12, [mul(r, .9), r, q, r], sharp=60)


def camera():
    a = ME('CamArm', 'arm'); w, d = (222, 224, 220), (120, 126, 128)
    a.box((-.5, -.8, 1.34), (.5, .7, 1.5), w); [a.lathe((x, y, 1.34), [(.07, 0), (0, .05)], 5, d, axis=(0, 0, -1)) for x in (-.36, .36) for y in (-.62, .52)]
    a.prism([(-.42, 1.34), (.05, 1.34), (-.12, .12), (-.36, .12)], 0, -.15, .15, w, cuts=[]); a.cyl((0, -.36, 0), (0, -.04, 0), .19, 8, d, '-+'); tube(a, [(.24, .3, 1.36), (.24, .1, 1.), (.24, -.25, .62), (.17, -.28, .4)], .04, 4, (40, 42, 44), (1, 0, 0))
    m = ME('CamHead', 'head'); m.prism([(-.4, 0.), (.4, 0.), (.44, .1), (.44, .68), (0, .9), (-.44, .68), (-.44, .1)], 2, -1.45, .8, w, cols=[mul(w, .86), w, w, w, w, w, w])
    for s in (-1, 1): m.solid([[(0, .95, -1.95), (0, .95, .6), (s * .58, .68, .6), (s * .58, .68, -1.95)], [(0, 1.03, -1.95), (0, 1.03, .6), (s * .58, .76, .6), (s * .58, .76, -1.95)], [(s * .58, .68, -1.95), (s * .58, .68, .6), (s * .58, .76, .6), (s * .58, .76, -1.95)], [(0, .95, -1.95), (0, 1.03, -1.95), (s * .58, .76, -1.95), (s * .58, .68, -1.95)], [(0, .95, .6), (0, 1.03, .6), (s * .58, .76, .6), (s * .58, .68, .6)]], (s * .29, .86, -.7), TEAL)
    m.lathe((0, .38, -1.45), [(.37, 0), (.37, .16), (.29, .17), (.24, .05), (0, .1)], 12, [(52, 54, 58), (96, 100, 104), (30, 32, 36), (26, 34, 52)], axis=(0, 0, -1)); m.cyl((0, .38, .8), (0, .38, .95), .12, 6, d, '+')
    e = ME('CamEye', 'eye'); e.box((.26, .56, -1.52), (.4, .7, -1.45), (255, 60, 50), '+z')


def lamp():
    """1.5 times the old one: drum with cooling fins, ring with clamps, yoke. The glass is its own piece."""
    k = 1.5; m = ME('LampHead', 'lamp'); d, dd, l = (62, 72, 74), (40, 46, 48), (138, 144, 144)
    m.lathe((0, 0, .9 * k), [(0, 0), (.62 * k, .06), (.74 * k, .2), (.74 * k, .34), (1.0 * k, .75 * k), (1.14 * k, 1.62 * k), (1.24 * k, 1.64 * k), (1.24 * k, 1.95 * k), (1.08 * k, 1.95 * k), (1.03 * k, 1.72 * k), (0, 1.66 * k)], 15, [dd, dd, d, d, d, l, l, l, (208, 210, 204), (190, 190, 180)], axis=(0, 0, -1), sharp=40)
    for q in (.46, .72): r = (.87 + (q - .42) * .42) * k; m.lathe((0, 0, (.9 - q - .2) * k), [(r * .9, .1), (r + .17, .1), (r + .17, 0), (r * .9, 0)], 12, [dd, l, dd], axis=(0, 0, 1))
    for i in range(4): a = math.pi / 4 + i * math.pi / 2; put_at(m, (0, 0, 0)); m.M = Matrix.Rotation(a, 4, 'Z'); m.box((1.2 * k, -.16, -1.12 * k), (1.32 * k, .16, -.66 * k), dd, '-x')
    home(m)
    for s in (-1, 1): m.box((min(s * 2.02, s * 2.2), -2.05, -.3), (max(s * 2.02, s * 2.2), .35, .3), TEAL, '-y'); m.cyl((s * 1.45, 0, 0), (s * 2.02, 0, 0), .16, 6, dd); m.lathe((s * 2.2, 0, 0), [(.3, 0), (.3, .14), (0, .2)], 7, l, axis=(s, 0, 0))
    m.box((-2.2, -2.27, -.36), (2.2, -2.05, .36), TEAL, '', [0], 0); m.lathe((0, -2.27, 0), [(.5, 0), (.5, .22), (0, .22)], 10, dd, axis=(0, -1, 0))
    g = ME('LampGlass', 'glow'); g.lathe((0, 0, -.82 * k), [(1.0 * k, 0), (.6 * k, .13), (0, .2)], 15, (255, 246, 214), axis=(0, 0, -1), sharp=80)


def truck():
    """The old police truck's shape and box (tools/jail_kit/build_bits.py), repainted; new: arches, grille, ribs, laundry bags and vegetable boxes."""
    T = ME('Truck', 'body'); w = 3.6; W, B, D_, G = CREAMW, (42, 108, 108), TDARK, GREY; fl, top, z0, z1 = 2.1, 10.2, -6., 7.
    for s in (-1, 1):
        x = s * w; L = [[(0, 2.9), (z1 - z0, 2.9)], [(0, 3.1), (z1 - z0, 3.1)], [(0, 3.35), (z1 - z0, 3.35)]]; pts = [(a, b) for a in spread(0, z1 - z0, 4) for b in spread(0, top - fl, 4, (.6,)) + [2.9, 3.1, 3.35]]
        o, u = ((x, fl, z0), (0, 0, 1)) if s < 0 else ((x, fl, z1), (0, 0, -1)); T.panel(o, u, UP, (z1 - z0, top - fl), lambda a, b: B if b < 2.9 or 3.1 < b < 3.35 else W, L, pts)
        x = s * (w - .15); pts = [(a, b) for a in spread(0, z1 - z0, 5) for b in spread(0, top - fl, 4, (.6,))]; o, u = ((x, fl, z1), (0, 0, -1)) if s < 0 else ((x, fl, z0), (0, 0, 1)); T.panel(o, u, UP, (z1 - z0, top - fl - .15), lambda a, b: G, [], pts)
        quad(T, [(s * w, fl, z1), (s * (w - .15), fl, z1), (s * (w - .15), top, z1), (s * w, top, z1)], (0, 0, 1), G)
        for z in (z0, z1): T.box((min(s * w, s * (w + .07)), fl, z - (.2 if z > 0 else 0)), (max(s * w, s * (w + .07)), top, z + (.2 if z < 0 else 0)), G, '-x' if s > 0 else '+x')
        for z in (-1.55, 2.55): T.box((min(s * w, s * (w + .07)), fl + 3.45, z - .08), (max(s * w, s * (w + .07)), top - .1, z + .08), mul(W, .93), '-y+y' + ('-x' if s > 0 else '+x'))
    quad(T, [(-w, top, z0), (w, top, z0), (w, top, z1), (-w, top, z1)], UP, W); quad(T, [(-w + .15, top - .15, z0), (w - .15, top - .15, z0), (w - .15, top - .15, z1), (-w + .15, top - .15, z1)], -UP, G)
    quad(T, [(-w, fl, z0), (w, fl, z0), (w, top, z0), (-w, top, z0)], (0, 0, -1), W); T.panel((-w + .15, fl, z0 + .15), (1, 0, 0), UP, (2 * w - .3, top - fl - .15), lambda a, b: G, [], [(a, b) for a in (.7, 2.4, 4.5, 6.2) for b in (.7, 3.2, 5.4, 7.2)])
    flat('Truck', 'body', -w, w, z0, z1, fl, 1, (150, 118, 86), step=4.); T.box((-w, fl - .3, z0), (w, fl - .02, z1), D_, '+y'); quad(T, [(-w + .15, top - .15, z1), (w - .15, top - .15, z1), (w - .15, top, z1), (-w + .15, top, z1)], (0, 0, 1), G)
    # cab
    cw = 3.35; c0, c1 = -12.2, -6.35; glass = (34, 48, 56); T.tag = 'cab'
    T.prism([(1.5, c0 + .1), (1.5, c1), (8.1, c1), (8.1, c0 + 1.9), (4.9, c0 + .25), (4.4, c0)], 0, -cw, cw, B, cuts=[0], cols=[D_, B, W, B, B, B])
    n = V((0, 1.65, -3.2)).normalized(); a, b = V((0, 4.95, c0 + .28)), V((0, 8., c0 + 1.85)); e = n * .07; f = n * .13
    q = lambda t, x, k: a.lerp(b, t) + V((x, 0, 0)) + k
    quad(T, [q(.1, -cw + .35, e), q(.1, cw - .35, e), q(.92, cw - .55, e), q(.92, -cw + .55, e)], n, glass)
    for x in (-1.5, 1.1): quad(T, [q(.13, x, f), q(.13, x + .12, f), q(.62, x + 1.02, f), q(.62, x + .92, f)], n, (20, 22, 24))      # wipers
    for s in (-1, 1):
        x = s * (cw + .06); quad(T, [(x, 5., c0 + 1.), (x, 5., c1 - 1.7), (x, 7.6, c1 - 1.7), (x, 7.6, c0 + 2.2)], (s, 0, 0), glass); quad(T, [(x, 3.55, c0 + .16), (x, 3.55, c1), (x, 4.15, c1), (x, 4.15, c0 + .05)], (s, 0, 0), W)
        arch = [(x, 1.62 + 1.7 * math.sin(t), -9.6 + 1.8 * math.cos(t)) for t in [math.pi * i / 8 for i in range(9)]]; quad(T, arch, (s, 0, 0), (26, 30, 32))
        for p in ([(x, 3.4, c1 - 1.55), (x, 7.8, c1 - 1.55), (x, 7.8, c1 - 1.47), (x, 3.4, c1 - 1.47)], [(x, 4.45, c1 - 2.6), (x, 4.65, c1 - 2.6), (x, 4.65, c1 - 1.9), (x, 4.45, c1 - 1.9)]): quad(T, [(u + s * .07, v, z) for u, v, z in p], (s, 0, 0), D_)
        T.box((min(s * 3.5, s * 4.1), 5.5, c0 + .85), (max(s * 3.5, s * 4.1), 7., c0 + 1.12), D_); T.cyl((s * 3.3, 6.75, c0 + 1.5), (s * 3.55, 6.75, c0 + 1.05), .06, 4, D_)
        T.lathe((s * 2.35, 3.3, c0 + .02), [(.52, 0), (.52, .1), (.4, .12), (.32, .06), (0, .14)], 10, [G, (206, 208, 204), G, (246, 242, 222)], axis=(0, 0, -1)); T.box((min(s * 2.95, s * 3.3), 2.35, c0 - .06), (max(s * 2.95, s * 3.3), 2.65, c0 + .1), (232, 146, 50), '+z')
        T.box((min(s * 2.5, s * 3.5), 1.68, z1), (max(s * 2.5, s * 3.5), 2.02, z1 + .12), (196, 42, 36), '-z')
        for z in (-9.6, 3.6):
            T.tag = 'wheel'; xa, xb = s * 2.5, s * 3.5; r = 1.5; n0 = len(T.T); T.cyl((min(xa, xb), r, z), (max(xa, xb), r, z), r, 14, (46, 46, 48), '-+'); T.lathe((xb, r, z), [(.86, .02), (.74, .08), (.34, .08), (.26, .15), (0, .15)], 11, [CREAMW, mul(CREAMW, .82), (112, 116, 116), (150, 154, 154)], axis=(s, 0, 0))
            if z > 0:                                                     # the back wheels end under the floor of the box, not in it
                for t in T.T[n0:]:
                    for v in t[0]: v.y = min(v.y, fl - .34)
        T.tag = 'frame'; T.box((min(s * 1., s * 1.4), 1.3, c1), (max(s * 1., s * 1.4), fl - .3, z1), D_, '+y-z'); T.box((min(s * 2.2, s * 3.3), .9, -4.2), (max(s * 2.2, s * 3.3), 1.75, .6), G); T.box((min(s * 2.4, s * 3.5), .55, 5.45), (max(s * 2.4, s * 3.5), 1.7, 5.52), (34, 34, 36))
    T.box((-3.48, 1.15, c0 - .38), (3.48, 1.95, c0 + .15), W, '', [0], 0); T.box((-1.65, 2.7, c0 - .03), (1.65, 3.95, c0 + .05), (30, 40, 42), '+z')
    for i in range(4): T.box((-1.6, 2.82 + i * .28, c0 - .12), (1.6, 2.96 + i * .28, c0 - .03), (196, 200, 196), '+z-x+x')
    T.box((-3.5, 1.15, z1 - .3), (3.5, 1.6, z1 + .3), D_, '', [0], 0)
    load(T, fl, z0)                                                       # (last: the flicker check measures along the first face of a direction)
    for name, s in (('TruckDoorL', 1), ('TruckDoorR', -1)):
        m = ME(name, 'door'); x1 = -s * (w - .03); lo, hi = min(0, x1), max(0, x1); m.box((lo, 0, 0), (hi, top - fl, .18), W, '+z', [x1 / 2], 0)
        L = [[(0, 2.9), (hi - lo, 2.9)], [(0, 3.1), (hi - lo, 3.1)], [(0, 3.35), (hi - lo, 3.35)]]; m.panel((lo, 0, .18), (1, 0, 0), UP, (hi - lo, top - fl), lambda a, b: B if b < 2.9 or 3.1 < b < 3.35 else W, L, [(a, b) for a in (.4, (hi - lo) / 2, hi - lo - .3) for b in (.6, 5., 7.5)])
        for q in (.3, .8):
            m.cyl((x1 * q, .15, .32), (x1 * q, top - fl - .15, .32), .07, 6, STEEL, '+')
            for y in (.5, 5.2, 7.4): m.box((x1 * q - .16, y, .18), (x1 * q + .16, y + .26, .42), STEELD, '-z')
        m.box((x1 * .8 - .34, 3.7, .36), (x1 * .8 + .34, 3.88, .5), DARK)
        for y in (.9, 4., 7.): m.box((min(0, -s * .55), y, .18), (max(0, -s * .55), y + .3, .27), STEELD, '-z')


def load(T, fl, z0):
    """At the front end inside: boxes of vegetables below, laundry bags above. Reaches to Z -3.6, the rest is room to stand."""
    T.tag = 'load'; box, boxl = (176, 128, 80), (206, 160, 104)
    def crate(x, y, z, veg):
        a, b, h = 1.05, .95, 1.25; T.box((x - a, y, z - b), (x + a, y + .1, z + b), box, '-y')
        for i in range(2): u = y + .12 + i * .6; T.box((x - a - .1, u, z + b), (x + a + .1, u + .42, z + b + .1), boxl); [T.box((min(x + s * a, x + s * (a + .1)), u, z - b), (max(x + s * a, x + s * (a + .1)), u + .42, z + b), boxl, '-z+z') for s in (-1, 1)]
        quad(T, [(x - a, y + h - .4, z - b), (x + a, y + h - .4, z - b), (x + a, y + h - .4, z + b), (x - a, y + h - .4, z + b)], UP, (78, 60, 44)); col, r, n = veg
        for i, (p, q) in enumerate([(-.62, .35), (.02, .42), (.62, .3), (-.34, -.3), (.36, -.34)][:n]): T.lathe((x + p, y + h - .55, z + q), [(r * .7, 0), (r, r * .7), (r * .62, r * 1.5), (0, r * 1.7)], 6, [mul(col, .85), col, mul(col, 1.14)], sharp=70)
    cab, tom, egg = ((112, 158, 74), .42, 5), ((204, 66, 48), .33, 5), ((112, 66, 122), .36, 5)
    crate(-2.28, fl, z0 + 1.25, cab); crate(.1, fl, z0 + 1.25, tom); crate(-2.2, fl + 1.42, z0 + 1.2, egg)
    def bag(x, y, z, r, h, c, tie):
        T.lathe((x, y, z), [(r * .9, 0), (r * 1.1, h * .13), (r * 1.02, h * .4), (r * .68, h * .64), (r * .2, h * .8), (r * .46, h), (0, h * .92)], 9, [mul(c, .9), c, c, mul(c, 1.04), tie, mul(c, .92)], sharp=75)
    bag(2.36, fl, z0 + 1.45, .98, 2.6, (226, 220, 204), (70, 120, 160)); bag(.25, fl + 1.42, z0 + 1.2, .98, 2.2, (120, 156, 190), (226, 220, 204)); bag(2.38, fl + 2.12, z0 + 1.2, .9, 1.9, (236, 230, 214), (184, 62, 52)); bag(1.6, fl, z0 + 3.1, .8, 1.7, (214, 190, 140), (120, 84, 52))


TX, TZ = -24., 4.
OFF = dict(MainGate=(0, 0, 0), Gate=(18, 0, 0), CellDoor=(27, 0, 0), FenceGate=(35.5, 0, 0), FenceGateNet=(35.5, 0, 0), WaterGate=(46, 0, 0), Grate=(6, 0, -13), FuseHandle=(11.5, 1, -15), CableHandle=(16, 3.4, -15), Beacon=(20.5, 0, -15), BeaconGlass=(20.5, 0, -15),
           CamArm=(24.5, 3, -15), CamHead=(24.5, 3, -15), CamEye=(24.5, 3, -15), LampHead=(30, 3, -15), LampGlass=(30, 3, -15), Truck=(TX, 0, TZ), TruckDoorL=(TX + 3.6, 2.1, TZ + 7.06), TruckDoorR=(TX - 3.6, 2.1, TZ + 7.06))


def build():
    import sys, os; sys.modules['__main__'].D = os.path.dirname(os.path.abspath(__file__))   # (run.py: `from base import *` turns its D into jail_kit)
    celldoor(); gate(); maingate(); fencegate(); grate(); watergate(); fuse(); cable(); beacon(); camera(); lamp(); truck()


class Floor(Sun):
    def __iter__(self):
        import bpy
        Sun.__iter__(self); me = bpy.data.meshes['PicGround']
        for v, (x, y) in zip(me.vertices, ((-70, -60), (80, -60), (80, 60), (-70, 60))): v.co = (x, y, -.02)
        b = next(n for n in me.materials[0].node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (.3, .31, .3, 1); return iter(())


LIGHTS = Floor(); S1 = (1500, 850); DOORS = ('TruckDoorL', 'TruckDoorR')
VIEWS = [('front', (10, 14, -58), (10, 5, 0), 66, None, (), (1600, 700)), ('back', (10, 14, 58), (10, 5, 0), 66, None, (), (1600, 700)), ('side', (-62, 14, -14), (-20, 5, 0), 50, None, (), S1), ('threequarter', (46, 22, -46), (8, 3, -2), 62, None, (), S1),
         ('main', (-5, 6, -22), (0, 6, 0), 60, None, (), S1), ('mainback', (6, 7, 20), (0, 6, 0), 62, None, (), S1), ('smalldoor', (3.5, 5, -9.5), (4.4, 4.4, 0), 55, None, (), (900, 900)), ('cell', (24.5, 5.6, -11), (27, 4.4, 0), 55, None, (), (800, 900)), ('gate', (14.5, 6, -13.5), (18, 4.8, 0), 55, None, (), (1000, 900)),
         ('fence', (33, 6, -13.5), (35.5, 4.6, 0), 55, None, (), (1000, 900)), ('water', (42, 5, -13), (46, 4, 0), 55, None, (), (1000, 900)), ('grate', (9.5, 7.5, -23.5), (6, 0, -16), 50, None, (), (1000, 800)), ('small', (16.5, 4.6, -23.5), (17, 2.2, -15), 62, None, (), S1), ('lamp', (26.2, 4.4, -22.5), (27.8, 2.8, -15), 58, None, (), S1),
         ('lampback', (31.5, 5, -7.8), (28.5, 2.6, -15), 58, None, (), S1), ('truck', (-39, 9, 24), (-25, 4.6, 2), 50, None, (), S1), ('truckfront', (-36, 8, -23), (-25, 4.6, -1), 52, None, (), S1), ('load', (-23, 7.2, 12.5), (-24.2, 4.6, -1), 58, None, DOORS, (1000, 850))]

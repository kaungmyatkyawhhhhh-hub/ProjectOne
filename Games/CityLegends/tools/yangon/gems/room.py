"""room.py: the one-off parts: floor, walls, ceilings, lobby, back wall, signs. Room space: x to the south, z into the building, y 0 = the floor.
Hall (Gems Mart) x -42.4..42.4, z -14..62, 12 high. Lobby x 0..42.4, z -39.6..-15, 13.2 high. The street door is at x 19..29, z -40."""
from pieces import *
X, ZH0, ZH1, HH = 42.4, -14., 62., 12.
LX0, LZ0, LZ1, LH = 0., -39.6, -15., 13.2
DOOR, DOORS, DH, MUR = (19., 29.), ((5.3, 11.8), (30.8, 37.3)), 8.4, (13.8, 28.8)
STALLS = [(s * 37.15, z, 90 * s) for s in (1, -1) for z in (4, 20, 36, 52)] + [(s * 4.15, z, -90 * s) for z in (7, 31) for s in (1, -1)]      # x, z, turn: 8 along the walls, 2 islands of two
COLS = [(s * 21., z) for s in (-1, 1) for z in (0, 14, 28, 42, 56)]; MOS = [(13.0, -23.6), (35.2, -23.6)]; STOOLS = [(31.4, 6.6), (31.4, 18.0), (31.2, 38.8), (-31.4, 1.6), (-31.4, 33.4), (-31.2, 54.2), (10.2, 9.6), (-10.2, 28.2)]
STATUES = [(12.9, -17.0, 12), (29.7, -17.0, -12)]; TREES = [(9.9 + .7, -16.6 - .1), (32.0 - .4, -16.7)]; SHOW = (0., 52.)
LIGHTS = [(s * 27., 8.6, z, 36, 'hall') for s in (-1, 1) for z in (8, 40)] + [(0, 8.6, 19, 36, 'hall'), (0, 9.2, 51, 34, 'hall'), (21.2, 9.4, -28, 32, 'lobby'), (21.2, 9.8, -19.5, 20, 'lobby')]      # x, y, z, range
CREAM, MINT, SKIRT, PLANK, FRAME = (238, 232, 208), (176, 212, 197), (112, 70, 50), (118, 62, 42), (62, 54, 50)
GREEN, PINK, LINE, BROWN, DKG = (166, 200, 184), (206, 188, 180), (232, 216, 178), (150, 104, 92), (118, 146, 130)


def rects():
    """bands of the terrazzo floor: (x0, x1, z0, z1, colour), later ones lie over earlier ones (photo Jul 2024: green ground, pink bands with a pale line, brown fields under the stalls)"""
    L = []
    def band(x0, x1, z0, z1, c): L.append((x0 - .11, x1 + .11, z0 - .11, z1 + .11, LINE)); L.append((x0, x1, z0, z1, c))
    for s in (-1, 1): a, b = sorted((s * 25.6, s * 28.4)); band(a, b, -9.6, 58, PINK)
    for a, b in ((-9.6, -6.8), (17.7, 20.3), (42.6, 45.2)): band(-25.6 + .0, 25.6, a, b, PINK)
    for z in (7, 31): band(-9.6, 9.6, z - 7.6, z + 7.6, BROWN); L.append((-8.7, 8.7, z - 6.7, z + 6.7, DKG))
    for s in (-1, 1):
        for z in (4, 20, 36, 52): a, b = sorted((s * 32.0, s * 42.4)); L.append((a - (.11 if s > 0 else 0), b + (.11 if s < 0 else 0), z - 7.01, z + 7.01, LINE)); L.append((a, b, z - 6.9, z + 6.9, BROWN)); a, b = sorted((s * 32.8, s * 42.4)); L.append((a, b, z - 6.2, z + 6.2, DKG))
    return L


def floors():
    m = M('FloorHall', 'terrazzo'); L = rects(); ex = [v for r in L for v in r[:2]]; ez = [v for r in L for v in r[2:4]]
    def col(x, z):
        c = GREEN
        for r in L:
            if r[0] < x < r[1] and r[2] < z < r[3]: c = r[4]
        return c
    m.sheet((X, 0, ZH0), (-1, 0, 0), (0, 0, 1), cuts(0, 2 * X, 5.2, [X - v for v in ex]), cuts(0, ZH1 - ZH0, 5.2, [v - ZH0 for v in ez]), lambda x, y: col(X - x, y + ZH0), uvs=(3., 3.))
    n = M('FloorLobby', 'granite'); n.sheet((X, 0, LZ0), (-1, 0, 0), (0, 0, 1), cuts(0, X - LX0, 2.4), cuts(0, LZ1 - LZ0, 2.4), (112, 100, 99), uvs=(6., 6.))
    n.sheet((DOOR[1], 0, -41.2), (-1, 0, 0), (0, 0, 1), [0, 5, 10], [0, 1.6], (112, 100, 99), uvs=(6., 6.))                 # the threshold in the street door
    for a, b in DOORS: n.sheet((b, 0, LZ1), (-1, 0, 0), (0, 0, 1), [0, (b - a) / 2, b - a], [0, 1.0], (112, 100, 99), uvs=(6., 6.))
    return m, n


def walls():
    """painted walls with soft corners. Hall cream, lobby pale green (photos 2017, 2024, 2026)"""
    m = M('Walls', 'plain')
    def wall(o, u, w, h, col, holes=(), y0=0.):
        xs = cuts(0, w, 3.2, [v for a in holes for v in a[:2]]); ys = cuts(0, h, 2.6, [.5, 1.3, h - 1.2] + [v for a in holes for v in a[2:]])
        m.sheet(o, u, (0, 1, 0), xs, ys, lambda x, y: None if any(a[0] < x < a[1] and a[2] < y < a[3] for a in holes) else col)
    wall((X, 0, ZH1), (-1, 0, 0), 2 * X, HH, CREAM); wall((X, 0, ZH0), (0, 0, 1), ZH1 - ZH0, HH, CREAM); wall((-X, 0, ZH1), (0, 0, -1), ZH1 - ZH0, HH, CREAM)
    wall((-X, 0, ZH0), (1, 0, 0), 2 * X, HH, CREAM, [(a + X, b + X, 0, DH) for a, b in DOORS])
    for a, b in DOORS:                                    # door cheeks through the 1 stud wall
        m.sheet((a, 0, ZH0), (0, 0, -1), (0, 1, 0), [0, 1], cuts(0, DH, 2.8), CREAM); m.sheet((b, 0, LZ1), (0, 0, 1), (0, 1, 0), [0, 1], cuts(0, DH, 2.8), CREAM); m.sheet((a, DH, LZ1), (1, 0, 0), (0, 0, 1), [0, (b - a) / 2, b - a], [0, 1], mul(CREAM, .92))
    wall((X, 0, LZ0), (0, 0, 1), LZ1 - LZ0, LH, MINT); wall((LX0, 0, LZ1), (0, 0, -1), LZ1 - LZ0, LH, MINT)
    wall((LX0, 0, LZ0), (1, 0, 0), X - LX0, LH, MINT, [(DOOR[0], DOOR[1], 0, LH)])
    return m


def ceilings():
    """hall: white tiles 1.2 x 0.6 m (photo Jul 2024); red-brown strips between them (photo Oct 2019). Lobby: red-brown boards in fields (photo Jul 2024)"""
    c = M('Ceiling', 'ceiling'); sx, sz = cuts(0, 2 * X, 5.2), cuts(0, ZH1 - ZH0, 5.2); c.sheet((-X, HH, ZH0), (1, 0, 0), (0, 0, 1), sx, sz, WHITE, uvs=(3.6, 3.6))
    p = M('Boards'); p.reg = 'wood'; p.px = 30; w = .62; z = LZ0; k = 0; xs = [0, 7.6, 14.2, 21.2, 28.2, 35.2, X]
    while z < LZ1 - .01:
        e = min(z + w, LZ1); t = [.86, 1.0, .93, 1.06, .9][k % 5]
        for a, b in zip(xs, xs[1:]): p.face([(a, LH, z + .03), (b, LH, z + .03), (b, LH, e - .03), (a, LH, e - .03)], mul(PLANK, t * (.96 + .08 * rnd.random())))
        z += w; k += 1
    p.face([(0, LH + .06, LZ0), (X, LH + .06, LZ0), (X, LH + .06, LZ1), (0, LH + .06, LZ1)], (30, 15, 11))      # the dark joints
    for x in xs[1:-1]: p.box((x - .3, LH - .42, LZ0 + .3), (x + .3, LH - .02, LZ1 - .3), mul(PLANK, 1.05), '+y-z+z', cuts=[-33, -27, -21], axis=2)
    for za, zb in ((LZ0, LZ0 + .3), (LZ1 - .3, LZ1), (-28.0, -27.4)): 
        for a, b in zip(xs, xs[1:]): p.box((a + (.3 if a else 0), LH - .42, za), (b - (.3 if b < X else 0), LH - .02, zb), mul(PLANK, 1.05), '+y-x+x')
    p.reg = None; return c, p


def panels():
    """what glows: the lit ceiling panels and lobby downlights"""
    m = M('Panels', 'glow'); u = M('PanelFrames')
    P = [(x, z) for x in (-30.6, -14.4, 0, 14.4, 30.6) for z in (-7.2, 7.2, 21.6, 36, 50.4)]
    for i, (x, z) in enumerate(P):
        x = round((x + X) / 3.6) * 3.6 - X + 1.8; z = round((z - ZH0) / 1.8) * 1.8 + ZH0 + .9
        for a, b, c, d in ((x - 1.75, x + 1.75, z - .85, z + .85),): m.face([(a, HH - .11, c), (b, HH - .11, c), (b, HH - .11, d), (a, HH - .11, d)], (250, 246, 226)); u.box((a - .06, HH - .06, c - .06), (b + .06, HH, d + .06), (214, 216, 214), '+y')
        if i % 2 == 0:                                     # an air grille beside every second one
            g = z + 3.6 if z < 45 else z - 3.6; u.box((x - .9, HH - .07, g - .9), (x + .9, HH, g + .9), (222, 224, 222), '+y-y'); u.pic([(x - .9, HH - .07, g - .9), (x + .9, HH - .07, g - .9), (x + .9, HH - .07, g + .9), (x - .9, HH - .07, g + .9)], 'grille')
    for x, z in ((3.8, -34), (10.9, -34), (24.7, -34), (31.7, -34), (38.8, -34), (3.8, -20.5), (10.9, -20.5), (17.7, -21), (24.7, -21), (31.7, -20.5), (38.8, -20.5)):
        u.lathe((x, LH - .1, z), [(.34, .1), (.42, .0), (.36, -.02), (.3, .03)], 8, (226, 224, 218)); m.face([(x + math.cos(i * math.pi / 5) * .3, LH - .07, z + math.sin(i * math.pi / 5) * .3) for i in range(10)], (255, 238, 208))
    return m, u


def joinery():
    """everything of wood and dark metal that is fixed to the room"""
    m = M('Joinery'); m.reg = 'wood'; m.px = 44
    def strip(a, b, y0, y1, d, col, side):                 # along a wall from a to b (x, z), sticking out d on the `side` normal
        a, b = V((a[0], 0, a[1])), V((b[0], 0, b[1])); n = V((side[0], 0, side[1])) * d; q = [a, b, b + n, a + n]; F = [[q[3] + V((0, y0, 0)), q[2] + V((0, y0, 0)), q[2] + V((0, y1, 0)), q[3] + V((0, y1, 0))]]
        F.append([p + V((0, y1, 0)) for p in q]) if y1 < HH - .1 else None; F.append([p + V((0, y0, 0)) for p in q]) if y0 > .1 else None
        for i, j in ((0, 3), (1, 2)): F.append([q[i] + V((0, y0, 0)), q[j] + V((0, y0, 0)), q[j] + V((0, y1, 0)), q[i] + V((0, y1, 0))])
        m.solid(F, (a + b) / 2 + n / 2 + V((0, (y0 + y1) / 2, 0)), col)
    # hall: skirting, the brown line at the ceiling, wall piers with trims
    HW = [((X, ZH0), (X, ZH1), (-1, 0)), ((-X, ZH0), (-X, ZH1), (1, 0)), ((-X, ZH1), (X, ZH1), (0, -1))]; FR = [(-X, DOORS[0][0]), (DOORS[0][1], DOORS[1][0]), (DOORS[1][1], X)]
    tuck = lambda p, d: (max(-X + d, min(X - d, p[0])), p[1])                 # the front and back strips stop at the side ones
    for a, b, n in HW: f = (lambda p, d: p) if n[0] else tuck; strip(f(a, .1), f(b, .1), 0, .42, .1, SKIRT, n); strip(f(a, .16), f(b, .16), HH - .4, HH - .01, .16, SKIRT, n)
    for a, b in FR: strip(tuck((a, ZH0), .1), tuck((b, ZH0), .1), 0, .42, .1, SKIRT, (0, 1))
    strip(tuck((-X, ZH0), .16), tuck((X, ZH0), .16), HH - .4, HH - .01, .16, SKIRT, (0, 1))
    for s in (-1, 1):
        for z in (-4, 12, 28, 44, 60):
            for k in (-1, 1): strip((s * X, z + k * 1.15 - .15), (s * X, z + k * 1.15 + .15), .42, HH - .4, .42, (142, 82, 56), (-s, 0))
    for x in (-28, -14, 14, 28):
        for k in (-1, 1): strip((x + k * 1.15 - .15, ZH1), (x + k * 1.15 + .15, ZH1), .42, HH - .4, .42, (142, 82, 56), (0, -1))
    m.reg = 'plaster'; m.px = 46
    for s in (-1, 1):
        for z in (-4, 12, 28, 44, 60): x = s * (X - .3); q = [(x, .42, z + 1), (x, .42, z - 1), (x, HH - .4, z - 1), (x, HH - .4, z + 1)]; m.tiled((x, .42, z + s * 1), (0, 0, -s), (0, 1, 0), 2, HH - .82, 'plaster', 2.8, 2.8, (248, 242, 222))
    for x in (-28, -14, 14, 28): m.tiled((x + 1, .42, ZH1 - .3), (-1, 0, 0), (0, 1, 0), 2, HH - .82, 'plaster', 2.8, 2.8, (248, 242, 222))
    # hall ceiling strips: along both column rows and across between the columns
    m.reg = 'wood'; m.px = 44; T = (134, 78, 54); zz = [ZH0 + .16, 0, 14, 28, 42, 56, ZH1 - .16]; xx = [-X + .16, -21, 21, X - .16]
    def beam(a, b, axis): 
        lo = [min(a[0], b[0]), HH - .24, min(a[1], b[1])]; hi = [max(a[0], b[0]), HH - .01, max(a[1], b[1])]; k = 2 if axis == 0 else 0; lo[k] -= .2; hi[k] += .2; m.box(lo, hi, T, '+y' + ('-x+x' if axis == 0 else '-z+z'))
    for x in (-21, 21):
        for a, b in zip(zz, zz[1:]): beam((x, a + (1.82 if a in (0, 14, 28, 42, 56) else 0)), (x, b - (1.82 if b in (0, 14, 28, 42, 56) else 0)), 2)
    for z in (0, 14, 28, 42, 56):
        for a, b in zip(xx, xx[1:]): beam((a + (1.82 if abs(a) == 21 else 0), z), (b - (1.82 if abs(b) == 21 else 0), z), 0)
    # lobby: skirting and door frames of dark metal
    for a, b, n in (((X, LZ0), (X, LZ1), (-1, 0)), ((LX0, LZ0), (LX0, LZ1), (1, 0)), ((LX0 + .1, LZ0), (DOOR[0], LZ0), (0, 1)), ((DOOR[1], LZ0), (X - .1, LZ0), (0, 1))): strip(a, b, 0, .4, .1, (128, 66, 50), n)
    m.reg = None; z0, z1 = LZ1 - .42, LZ1 - .005; F = lambda x0, x1, y0, y1, zz0=z0, zz1=z1: m.box((x0, y0, zz0), (x1, y1, zz1), FRAME, '+z' if zz1 > LZ1 - .1 else '')
    LAT = []
    for lo, hi, (a, b) in ((LX0 + .02, MUR[0], DOORS[0]), (MUR[1], X - .02, DOORS[1])):
        V_ = [lo, a - .3, b, hi - .3]
        for v in V_: F(v, v + .3, 0, LH - .45)
        for x0, x1 in ((lo + .3, a - .3), (a, b), (b + .3, hi - .3)):
            F(x0, x1, DH, DH + .3); F(x0, x1, LH - .75, LH - .45); F(x0, x1, 10.65, 10.85)
            LAT.append((x0, x1, DH + .3, 10.65)); LAT.append((x0, x1, 10.85, LH - .75))
            if (x0, x1) != (a, b): F(x0, x1, 0, .3); LAT.append((x0, x1, .3, DH))
    for x0, x1, y0, y1 in LAT: m.tiled((x1, y0, LZ1 - .24), (-1, 0, 0), (0, 1, 0), x1 - x0, y1 - y0, 'lattice', 1.9, 3.2, (240, 236, 228))
    # the street door: posts, head, lattice above, seen from both sides
    for v in (DOOR[0] - .02, DOOR[1] - .28): F(v, v + .3, 0, 16.4, -40.35, -40.05)
    F(DOOR[0] + .28, DOOR[1] - .28, DH, DH + .3, -40.35, -40.05); F(DOOR[0] + .28, DOOR[1] - .28, 12.6, 12.8, -40.35, -40.05); F(DOOR[0] + .28, DOOR[1] - .28, 16.1, 16.4, -40.35, -40.05)
    for x in (22.15, 25.55): F(x, x + .3, DH + .3, 12.6, -40.35, -40.05); F(x, x + .3, 12.8, 16.1, -40.35, -40.05)
    for x0, x1 in ((DOOR[0] + .28, 22.15), (22.45, 25.55), (25.85, DOOR[1] - .28)):
        for y0, y1 in ((DH + .3, 12.6), (12.8, 16.1)): m.tiled((x0, y0, -40.17), (1, 0, 0), (0, 1, 0), x1 - x0, y1 - y0, 'lattice', 1.9, 3.2, (240, 236, 228)); m.tiled((x1, y0, -40.23), (-1, 0, 0), (0, 1, 0), x1 - x0, y1 - y0, 'lattice', 1.9, 3.2, (214, 210, 204))
    m.sheet((DOOR[0], DH, LZ0), (1, 0, 0), (0, 1, 0), [0, 5, 10], [0, 0.01], MINT)
    # lobby side windows: lattice over curtains on the south wall (photo Jul 2024 shows them on the open side of the lobby)
    for z in (-34.6, -27.6, -20.6):
        x = X - .28; W_ = 2.6
        for a, b, c, d in ((z - W_, z + W_, 2.2, 2.5), (z - W_, z + W_, 11.5, 11.8), (z - W_ + .25, z + W_ - .25, 8.0, 8.2), (z - W_, z - W_ + .25, 2.5, 11.5), (z + W_ - .25, z + W_, 2.5, 11.5), (z - .12, z + .12, 2.5, 8.0)): m.box((x, c, a), (X - .02, d, b), FRAME, '+x')
        for a, b in ((z - W_ + .25, z - .12), (z + .12, z + W_ - .25)): m.tiled((X - .1, 2.5, a), (0, 0, 1), (0, 1, 0), b - a, 5.5, 'lattice', 1.9, 3.2, (255, 252, 240))
        m.tiled((X - .1, 8.2, z - W_ + .25), (0, 0, 1), (0, 1, 0), 2 * W_ - .5, 3.3, 'lattice', 1.9, 3.3, (255, 252, 240))
    return m


def leaf(m, g, hinge, yaw, w, h=8.1):
    """an open door leaf: grey frame, glass (photo Jul 2024)"""
    old = m.M; m.M = Matrix.Translation(hinge) @ Matrix.Rotation(math.radians(yaw), 4, 'Y'); g.M = m.M; t = .09; c = (78, 72, 66)
    for a, b, y0, y1 in ((0, .36, .08, h), (w - .36, w, .08, h), (.36, w - .36, .08, .6), (.36, w - .36, h - .36, h)): m.box((a, y0, -t), (b, y1, t), c)
    for s in (-1, 1): m.bar((w - .55, 3.2, s * .2), (w - .55, 4.6, s * .2), .07, .07, (190, 190, 186))
    for s in (-1, 1): q = [(.36, .6, s * .02), (w - .36, .6, s * .02), (w - .36, h - .36, s * .02), (.36, h - .36, s * .02)]; g.face(q if s > 0 else q[::-1], WHITE)
    m.M = old; g.M = Matrix.Identity(4)


def lobby():
    m = M('Lobby'); g = M('DoorGlass', 'glass')
    # the mural in a slim frame with four small white lamps, its plate
    a, b = MUR; z = LZ1 - .1; xs = [a + (b - a) * i / 6 for i in range(7)]; ys = [.35 + 12.35 * i / 5 for i in range(6)]
    for i in range(6):
        for j in range(5): m.pic([(xs[i + 1], ys[j], z), (xs[i], ys[j], z), (xs[i], ys[j + 1], z), (xs[i + 1], ys[j + 1], z)], 'mural', inset=.6, part=(1 - (i + 1) / 6, 1 - (j + 1) / 5, 1 - i / 6, 1 - j / 5))
    m.reg = 'wood'
    for p, q in (((a, 0, z - .12), (b, .35, LZ1 - .02)), ((a, 12.7, z - .12), (b, 12.98, LZ1 - .02))): m.box(p, q, (118, 58, 42), '+z')
    m.reg = None
    for i in range(4):
        x = 15.9 + i * 3.6; m.cyl((x, 12.76, -17.6), (x, 12.4, -17.6), .05, 6, (230, 230, 226)); p = V((x, 12.35, -17.6)); d = V((0, -.75, .55)).normalized(); m.cyl(p - d * .25, p + d * .55, .16, 10, (244, 244, 240), '-', r1=.3); u = V((1, 0, 0)); w = d.cross(u); m.face([p + d * .5 + (u * math.cos(k * math.pi / 5) + w * math.sin(k * math.pi / 5)) * .27 for k in range(10)], (255, 246, 222))
    m.box((19.6, 2.1, -16.0), (23.0, 2.85, -15.9), (128, 134, 136), '-z'); m.pic([(23.0, 2.1, -16.0), (19.6, 2.1, -16.0), (19.6, 2.85, -16.0), (23.0, 2.85, -16.0)], 'title')
    for x in (20.1, 22.5): post(m, x, -16.35)
    # rope row round the mural: eight posts in front, one more at each side
    P = [(12.0, -16.6)] + [(12.0 + i * 2.7, -19.6) for i in range(8)] + [(30.9, -16.6)]; m.add(ropes(P))
    # the floor plan board on two posts, in front of a column
    old = m.M; m.M = at(9.4, -27.4, -24)
    for s in (-1, 1):
        m.reg = 'wood'; m.cyl((s * 1.75, 0, .06), (s * 1.75, 3.25, .06), .2, 10, REDW); m.reg = None; m.lathe((s * 1.75, 0, .06), [(.42, 0), (.42, .1), (.28, .22), (.2, .24)], 10, mul(REDW, .8)); m.lathe((s * 1.95, 6.42, .06), [(.2, 0), (.2, .1), (.12, .16), (.27, .34), (.3, .52), (.2, .78), (.06, 1.02), (0, 1.1)], 10, REDW)
    m.box((-2.5, 3.25, -.12), (2.5, 6.42, .22), mul(REDW, .9), '-z'); W_ = .42
    for (x0, x1, y0, y1, vert) in ((-2.5, 2.5, 3.25, 3.25 + W_, 0), (-2.5, 2.5, 6.42 - W_, 6.42, 0), (-2.5, -2.5 + W_, 3.25 + W_, 6.42 - W_, 1), (2.5 - W_, 2.5, 3.25 + W_, 6.42 - W_, 1)):
        if vert:
            n = 1; L = y1 - y0; u0, v0, u1, v1 = reg('carve'); m.face([(x1, y0, -.12), (x0, y0, -.12), (x0, y1, -.12), (x1, y1, -.12)], WHITE, uv=[(u0, v0), (u0, v1), (u1, v1), (u1, v0)])
        else: m.tiled((x1, y0, -.12), (-1, 0, 0), (0, 1, 0), x1 - x0, W_, 'carve', 2.5, W_, WHITE)
    m.pic([(2.5 - W_, 3.25 + W_, -.05), (-2.5 + W_, 3.25 + W_, -.05), (-2.5 + W_, 6.42 - W_, -.05), (2.5 - W_, 6.42 - W_, -.05)], 'board')
    for p, q in (((-2.08, 3.67, -.12), (2.08, 3.67, -.05)), ((-2.08, 6.0, -.05), (2.08, 6.0, -.12))): m.face([(q[0], p[1], p[2]), (p[0], p[1], p[2]), (p[0], q[1], q[2]), (q[0], q[1], q[2])] if p[2] < q[2] else [(q[0], p[1], p[2]), (p[0], p[1], p[2]), (p[0], q[1], q[2]), (q[0], q[1], q[2])], mul(REDW, .7))
    m.M = old
    # the monitor over the right door and two framed pictures of jade on the green piers
    m.cyl((7.4, 12.76, -17.2), (7.4, 10.6, -17.2), .07, 6, DARK); m.box((5.5, 8.6, -17.15), (9.3, 10.75, -17.0), (20, 20, 22), '-z'); m.pic([(9.3, 8.6, -17.15), (5.5, 8.6, -17.15), (5.5, 10.75, -17.15), (9.3, 10.75, -17.15)], 'tv')
    for zc, n in ((-22.6, 'poster1'), (-18.2, 'poster2')): m.box((.02, 5.2, zc - 1.25), (.14, 7.9, zc + 1.25), (140, 104, 66), '-x+x'); m.pic([(.14, 5.2, zc + 1.25), (.14, 5.2, zc - 1.25), (.14, 7.9, zc - 1.25), (.14, 7.9, zc + 1.25)], n)
    # two desks beside the street door (the monitor in both photos shows one on each side)
    for x, yaw, pic in ((4.6, -90, 'deskA'), (37.8, 90, 'deskB')):
        m.M = at(x, -31.4, yaw); m.reg = 'wood'; c = (150, 72, 50)
        m.box((-3.4, .2, -1.2), (3.4, 2.7, -1.0), c); m.box((-3.4, .2, -1.0), (-3.2, 2.7, 1.1), c); m.box((3.2, .2, -1.0), (3.4, 2.7, 1.1), c); m.box((-3.6, 2.7, -1.4), (3.6, 2.9, 1.3), mul(c, 1.12)); m.box((-3.3, 0, -1.1), (3.3, .2, 1.0), DARK, '-y+y')
        for i in range(3): x0 = -3.1 + i * 2.13; m.box((x0, .55, -1.27), (x0 + 1.94, 2.4, -1.2), mul(c, .82), '+z')
        m.reg = None; m.box((-1.6, 2.9, -1.1), (1.6, 3.75, -.95), DARK, '-z-y'); m.pic([(1.6, 2.9, -1.1), (-1.6, 2.9, -1.1), (-1.6, 3.75, -1.1), (1.6, 3.75, -1.1)], pic)
        m.pic([(2.9, 2.96, -.9), (2.0, 2.96, -1.0), (2.1, 2.96, .2), (3.0, 2.96, .3)], 'paper'); m.box((-3.0, 2.9, -.5), (-2.1, 3.02, .5), (36, 60, 104), '-y'); m.lathe((-2.7, 2.9, -.95), [(0, 0), (.13, 0), (.13, .42), (.1, .42), (0, .1)], 8, (60, 62, 70))
        for i in range(3): m.cyl((-2.7 + (i - 1) * .04, 3.0, -.95), (-2.7 + (i - 1) * .12, 3.62, -.95 + .05 * (i % 2)), .025, 5, ((30, 50, 150), (170, 30, 36), (30, 30, 34))[i])
        m.reg = 'wood'; m.box((-.9, 1.35, 1.9), (.9, 1.52, 3.4), mul(c, .9)); m.box((-.9, 1.52, 3.25), (.9, 3.9, 3.4), mul(c, .95)); [m.box((s * .82 - .08, 0, z_ - .08), (s * .82 + .08, 1.35, z_ + .08), mul(c, .7), '+y-y') for s in (-1, 1) for z_ in (2.0, 3.3)]; m.reg = None
        m.M = Matrix.Identity(4)
    # doors standing open
    for (a, b), z in ((DOORS[0], LZ1 - .5), (DOORS[1], LZ1 - .5)): leaf(m, g, (a + .1, 0, z), 78, 3.1); leaf(m, g, (b - .1, 0, z), 102, 3.1)
    leaf(m, g, (DOOR[0] + .35, 0, LZ0 + .1), -80, 4.4); leaf(m, g, (DOOR[1] - .35, 0, LZ0 + .1), -100, 4.4)
    return m, g


def extinguisher(m, x, z, yaw):
    m.M = at(x, z, yaw); m.lathe((0, 1.9, -.3), [(0, 0), (.24, 0), (.26, .08), (.26, 1.2), (.14, 1.42), (.08, 1.46), (0, 1.46)], 10, (196, 24, 28)); m.box((-.12, 3.36, -.42), (.12, 3.52, -.2), DARK); m.cyl((.1, 3.4, -.3), (.24, 2.2, -.42), .04, 5, DARK); m.face([(.16, 2.3, -.615), (-.16, 2.3, -.615), (-.16, 2.9, -.615), (.16, 2.9, -.615)], (236, 232, 220)); m.M = Matrix.Identity(4)


def dressing():
    """along the hall walls (photos 2024 and 2026): panelled doors, dark cabinets, folding cane screens, extinguishers, a lamp against insects"""
    m = M('Dressing'); m.M = Matrix.Identity(4)
    def flat(x, z, yaw, w, y0, y1, d, name, frame, tint_=WHITE):
        m.M = at(x, z, yaw); m.reg = 'wood'; f = .22
        for a, b, c, e in ((-w / 2 - f, -w / 2, y0, y1 + f), (w / 2, w / 2 + f, y0, y1 + f), (-w / 2, w / 2, y1, y1 + f)): m.box((a, c, -d), (b, e, 0), frame, '+z')
        m.reg = None; m.pic([(w / 2, y0, -d + .1), (-w / 2, y0, -d + .1), (-w / 2, y1, -d + .1), (w / 2, y1, -d + .1)], name, tint_); m.M = Matrix.Identity(4)
    def screen(x, z, yaw, n=3):
        m.M = at(x, z, yaw); w = 1.5; p = V((-n * w / 2 * .94, 0, 0))
        for i in range(n):
            q = p + V((w * .94, 0, (.5 if i % 2 == 0 else -.5))); a, b = p + V((.03, 0, 0)), q - V((.03, 0, 0)); nn = (b - a).cross(V((0, 1, 0))).normalized() * .05; up = V((0, 6.0, 0)); lo = V((0, .3, 0))
            for s, k in ((1, (a, b)), (-1, (b, a))): m.pic([k[0] + nn * s + lo, k[1] + nn * s + lo, k[1] + nn * s + up, k[0] + nn * s + up], 'cane')
            c = (120, 80, 48); m.face([a - nn + up, a + nn + up, b + nn + up, b - nn + up], c); m.face([a - nn + lo, a + nn + lo, a + nn + up, a - nn + up], c); m.face([b + nn + lo, b - nn + lo, b - nn + up, b + nn + up], c)
            for e in ((a, b) if i == 0 else (b,)): m.box((e.x - .06, 0, e.z - .06), (e.x + .06, .3, e.z + .06), c, '-y+y')
            p = q
        m.M = Matrix.Identity(4)
    Zb = ZH1 - .02; flat(-7.4, Zb, 0, 3.6, .02, 7.6, .32, 'door', (110, 52, 36)); flat(7.4, Zb, 0, 3.6, .02, 7.6, .32, 'door', (110, 52, 36)); flat(-21, Zb, 0, 5.2, .02, 7.0, .5, 'cabinet', (100, 48, 34)); flat(21, Zb, 0, 5.2, .02, 7.0, .5, 'cabinet', (100, 48, 34))
    screen(-13.9 + 2.9 - .4, 59.7, 6, 2); screen(12.0, 59.8, -8, 2); screen(-34.6 + 1.2, 60.6, 0, 2)
    flat(-14, ZH0 + .02, 180, 5.2, .02, 7.0, .5, 'cabinet', (100, 48, 34)); flat(-28, ZH0 + .02, 180, 3.6, .02, 7.6, .32, 'door', (110, 52, 36)); screen(-20.6, ZH0 + 1.5, 180, 2)
    for s in (-1, 1):
        for z, k in ((4, 'door'), (20, 'cabinet'), (36, 'cabinet'), (52, 'door')): flat(s * (X - .02), z, 90 * s, 4.6 if k == 'cabinet' else 3.6, .02, 7.4, .34, k, (104, 50, 35))
        extinguisher(m, s * (X - .05), 12 - 2.2, 90 * s); extinguisher(m, s * (X - .05), 44 - 2.2, 90 * s)
    extinguisher(m, 15.9 + .6, ZH1 - .05, 0)
    for x in (-10.7, 10.9):                                 # the blue framed lamp on the wall
        m.box((x - .7, 6.1, ZH1 - .32), (x + .7, 6.3, ZH1 - .02), (44, 74, 120)); m.box((x - .7, 7.5, ZH1 - .32), (x + .7, 7.7, ZH1 - .02), (44, 74, 120)); [m.box((x + k - .05, 6.3, ZH1 - .24), (x + k + .05, 7.5, ZH1 - .14), (226, 232, 240), '-y+y') for k in (-.5, -.25, .25, .5)]; m.box((x - .14, 6.3, ZH1 - .3), (x + .14, 7.5, ZH1 - .02), (206, 212, 218), '-y+y')
    return m


def showpiece():
    """the stand of the Legends Heart and its rope ring. No photo of such a stand: made up for the game, in the carved red-brown wood of the lobby"""
    m = M('ShowStand'); n = 20; c = (SHOW[0], 0, SHOW[1]); W_ = (232, 200, 190); D_ = (150, 110, 100)
    m.drum(c, 3.5, 3.45, 0, .5, n, 'carve', 5, W_); m.drum(c, 3.45, 3.05, .5, .62, n, 'carve', 5, D_, (0, 0, 1, .1)); m.drum(c, 3.05, 3.0, .62, 1.46, n, 'carve', 5, W_); m.drum(c, 3.0, 2.95, 1.46, 2.3, n, 'carve', 5, W_); m.drum(c, 2.95, 3.3, 2.3, 2.5, n, 'carve', 5, D_, (0, 0, 1, .1)); m.drum(c, 3.3, 3.3, 2.5, 2.9, n, 'gilt', 5, WHITE); m.drum(c, 3.3, 2.6, 2.9, 2.95, n, 'gilt', 5, (200, 170, 120), (0, 0, 1, .1))
    m.lathe((c[0], 2.95, c[2]), [(2.6, 0), (2.62, .14), (2.45, .16), (2.45, -.05), (1.1, -.05), (.95, .75), (.55, 1.05), (0, 1.05)], n, [(214, 176, 92)] * 3 + [(40, 14, 22), (74, 16, 32), (88, 20, 38), (60, 12, 26)])
    m.box((c[0] - 1.3, 1.05, c[2] - 3.2), (c[0] + 1.3, 1.85, c[2] - 3.02), (120, 84, 40), '-z'); m.pic([(c[0] + 1.3, 1.05, c[2] - 3.2), (c[0] - 1.3, 1.05, c[2] - 3.2), (c[0] - 1.3, 1.85, c[2] - 3.2), (c[0] + 1.3, 1.85, c[2] - 3.2)], 'heart')
    P = [(c[0] + 5.6 * math.sin(2 * math.pi * (i + .5) / 8 + math.pi), c[2] + 5.6 * math.cos(2 * math.pi * (i + .5) / 8 + math.pi)) for i in range(8)]; r = M('r'); [post(r, *p) for p in P]; [chain(r, P[i], P[i + 1], n=8) for i in range(7)]; return m.add(r)


def signs():
    m = M('Signs')
    for i, (x, z, yaw) in enumerate(STALLS): m.M = at(x, z, yaw); m.pic([(2.25, 6.72, -3.3), (-2.25, 6.72, -3.3), (-2.25, 8.0, -3.3), (2.25, 8.0, -3.3)], 'sign%d' % (i + 1), inset=.5)
    m.M = Matrix.Identity(4); return m

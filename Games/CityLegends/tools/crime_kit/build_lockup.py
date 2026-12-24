"""Lockup: the made-up City Lockup room (lockup_sheet.jpg, lockup_props_sheet.jpg; where the sheet's plan disagrees with the brief, the brief wins).
Cell inside x -20..20, z -13..13, y 0..12. Bars at z -13, guard's corridor z -18..-13. Pivot = middle of the cell's floor top.
Bench +X wall, window and clay pots -X wall, back door +Z wall (5 x 8), warning lamp over it."""
from kitlib import *
R = random.Random(11)
W, ZB, ZF, ZC, H = 20., 13., -13., -18., 12.

CREAM, GREEN, SKIRT = (230, 223, 206), (130, 168, 150), (126, 122, 112)
FLOOR, JOINT, CEIL = (170, 165, 155), (122, 119, 112), (236, 233, 224)
BAR, BARL, STEEL, STEELD = (108, 109, 109), (126, 127, 127), (150, 155, 156), (118, 123, 125)
WOOD, WOODD, CLAY, WHITE, LOCK = (154, 108, 73), (126, 87, 59), (186, 106, 76), (226, 226, 220), (116, 82, 62)
PAPER, RED = (236, 230, 212), (214, 44, 36)

COLOR = dict(Lamp=(150, 26, 22), Tubes=(236, 244, 240))
GLOW = dict(Tubes=1.6, Outside=1.0)
LOOK = dict(Floor=(.35, 0), Bars=(.45, .6), Wood=(.6, 0), Walls=(.9, 0), Ceiling=(.9, 0), Props=(.55, 0), BackDoor=(.5, .4), Lamp=(.2, 0))
SHEETS = ('wall', 'floor', 'ceil', 'outside', 'reveal', 'skirt', 'trim')


def tint(c, k=.08):
    return mul(c, 1 + R.uniform(-k, k))


def steps(a, b, d):
    n = max(1, round(abs(b - a) / d)); return [a + (b - a) * i / n for i in range(n + 1)]


# ---------------------------------------------------------------------------------------------- walls, floor, ceiling
def wall(M, o, u, w, holes=(), z0=.4):
    """A painted wall: sea-green band to 4, off-white over it, a hand-painted uneven edge with small flakes. holes: (x0, y0, x1, y1)."""
    o = V(o); h = H - z0; L = []; P = []
    edge = [(x if 0 < x < w else x, 4 - z0 + .035 * math.sin(x * .9 + z0) + R.uniform(-.035, .035)) for x in [0] + [x + R.uniform(-.2, .2) for x in steps(0, w, 1.25)[1:-1]] + [w]]
    hs = [(a, max(0, b - z0), c, d - z0) for a, b, c, d in holes]
    inh = lambda x, y, g=0: any(a - g < x < c + g and b - g < y < d + g for a, b, c, d in hs)
    runs = [[]]                                                   # the paint edge stops at a hole
    for (x0, y0), (x1, y1) in zip(edge, edge[1:]):
        cut = [(a, c) for a, b, c, d in hs if b < 3.6 < d]
        if not runs[-1]: runs[-1].append((x0, y0))
        for a, c in cut:
            if x0 < a <= x1: runs[-1].append((a, y0)); runs.append([])
            if x0 <= c < x1: runs[-1] = [(c, y1)]
        if not any(a <= x1 <= c for a, c in cut): runs[-1].append((x1, y1))
    L += [r for r in runs if len(r) > 1]
    for a, b, c, d in hs: L.append([(a, b), (c, b), (c, d), (a, d), (a, b)])
    fl = []
    for _ in range(int(w / 6)):                                 # flakes: green chips over the edge, bare chips under it
        x = R.uniform(1.2, w - 1.2); up = R.random() < .3; y = 3.6 + (R.uniform(.2, .3) if up else -R.uniform(.2, .55)); r = R.uniform(.07, .15)
        if inh(x, y, .5): continue
        q = [(x + r * R.uniform(.7, 1.6) * math.cos(t), y + r * R.uniform(.5, .95) * math.sin(t)) for t in [2 * math.pi * k / 5 for k in range(5)]]
        fl.append((q, up)); L.append(q + q[:1])
    for i, y in enumerate((.08, .9, 2.3, 4.0, 5.0, 6.6, 8.6, 10.3, 11.1)):
        for x in [0, .5, 1.6] + steps(3.4, w - 3.4, 3.4) + [w - 1.6, w - .5, w]:
            if not inh(x, y, .5): P.append((x, min(y, h)))
    for a, b, c, d in hs:                                          # rings round a hole, for its soft edge shadow
        for g in (.6, 1.5): P += [(x, y) for x in steps(a - g, c + g, 1.8) for y in steps(max(.1, b - g), d + g, 1.8) if 0 < x < w and 0 < y < h - .3 and not inh(x, y, g - .02)]
    P += [(x, h) for x in [.5, 1.6] + steps(3.4, w - 3.4, 3.4) + [w - 1.6, w - .5]]
    def ey(x):
        for (x0, y0), (x1, y1) in zip(edge, edge[1:]):
            if x0 <= x <= x1: return y0 + (y1 - y0) * (x - x0) / (x1 - x0)
        return 3.6
    def col(x, y):
        if inh(x, y): return None
        for q, up in fl:
            if inside(q, x, y): return mix(GREEN, CREAM, .2) if up else mix(CREAM, GREEN, .35)
        return GREEN if y < ey(x) else CREAM
    M.panel(o + V((0, z0, 0)), u, (0, 1, 0), (w, h), col, L, P, 'wall')


def skirting(M, a, b, n):
    """Along the wall from a to b (floor points on the wall line); n = into the room."""
    a, b, n = V(a), V(b), V(n); t = .12; up = V((0, 1, 0)); M.tag = 'skirt'
    st = steps(0, (b - a).length, 6); d = (b - a).normalized()
    for s0, s1 in zip(st, st[1:]):
        p, q = a + d * s0, a + d * s1
        for f, c in (([p + n * t, q + n * t, q + n * t + up * .38, p + n * t + up * .38], SKIRT), ([p + n * t + up * .38, q + n * t + up * .38, q + up * .47, p + up * .47], mul(SKIRT, 1.25))):
            M.face(f if (f[1] - f[0]).cross(f[2] - f[0]).dot(n) > 0 else f[::-1], c)
    for e, s in ((a, -1), (b, 1)):                                # its ends, seen at the door
        f = [e, e + n * t, e + n * t + up * .38, e + up * .47]
        if s * d.dot((f[1] - f[0]).cross(f[2] - f[0])) < 0: f = f[::-1]
        M.face(f, SKIRT)


WIN = dict(z0=-6., z1=2., y0=7.6, y1=10.2, back=-21.)             # high window in the -X wall
PATCH = dict(x0=-13.4, x1=-7.6, z0=-6.6, z1=1.4)                  # its pale light on the floor


def shell():
    A, F, C, S = Mesh('Walls'), Mesh('Floor'), Mesh('Ceiling'), Mesh('Outside')
    wall(A, (-W, 0, ZB), (0, 0, -1), ZB - ZC, [(ZB - WIN['z1'], WIN['y0'], ZB - WIN['z0'], WIN['y1'])])      # -X, looks +X
    wall(A, (W, 0, ZC), (0, 0, 1), ZB - ZC)                                                                 # +X, looks -X
    wall(A, (W, 0, ZB), (-1, 0, 0), 2 * W, [(W - 2.5, -1, W + 2.5, 8.)])                                      # +Z, looks -Z
    wall(A, (-W, 0, ZC), (1, 0, 0), 2 * W)                                                                    # corridor back wall
    skirting(A, (-W, 0, ZC), (-W, 0, ZB), (1, 0, 0)); skirting(A, (W, 0, ZC), (W, 0, ZB), (-1, 0, 0)); skirting(A, (-W, 0, ZC), (W, 0, ZC), (0, 0, 1))
    skirting(A, (-W, 0, ZB), (-3.05, 0, ZB), (0, 0, -1)); skirting(A, (3.05, 0, ZB), (W, 0, ZB), (0, 0, -1))
    # window: plaster reveal, a raised plaster surround, the evening behind it
    A.tag = 'reveal'; b, y0, y1, z0, z1 = WIN['back'], WIN['y0'], WIN['y1'], WIN['z0'], WIN['z1']; c = mul(CREAM, .93)
    A.face([(-W, y0, z0), (b, y0, z0), (b, y0, z1), (-W, y0, z1)][::-1], c); A.face([(-W, y1, z0), (b, y1, z0), (b, y1, z1), (-W, y1, z1)], c)
    A.face([(-W, y0, z0), (b, y0, z0), (b, y1, z0), (-W, y1, z0)], c); A.face([(-W, y0, z1), (b, y0, z1), (b, y1, z1), (-W, y1, z1)][::-1], c)
    A.tag = 'trim'; t = .34; x = -W + .12; e = mul(CREAM, .97)
    A.box((-W, y1, z0 - t), (x, y1 + t, z1 + t), e, '-x', [z0, z1], 2); A.box((-W, y0 - t, z0 - t), (x + .12, y0, z1 + t), e, '-x', [z0, z1], 2)
    A.box((-W, y0, z0 - t), (x, y1, z0), e, '-x-y+y'); A.box((-W, y0, z1), (x, y1, z1 + t), e, '-x-y+y')
    S.tag = 'outside'; top, mid, low = (166, 178, 200), (218, 202, 188), (230, 194, 160)
    for ya, yb, ca, cb in ((y0, (y0 + y1) / 2, low, mid), ((y0 + y1) / 2, y1, mid, top)):
        S.face([(b, ya, z1), (b, ya, z0), (b, yb, z0), (b, yb, z1)], low, cols=[ca, ca, cb, cb])
    # behind the back door: a short way out with the evening street at its end
    A.tag = 'reveal'; zo = 16.; c = mul(CREAM, .9); g = mul(GREEN, .92)
    for s in (-1, 1):
        f = lambda ya, yb: [(s * 2.5, ya, 13.15), (s * 2.5, ya, zo), (s * 2.5, yb, zo), (s * 2.5, yb, 13.15)]
        for ya, yb, k in ((-.06, 4, g), (4, 8, c)): A.face(f(ya, yb)[::-1] if s < 0 else f(ya, yb), k)
    A.face([(-2.5, 8, 13.15), (2.5, 8, 13.15), (2.5, 8, zo), (-2.5, 8, zo)], c)
    roof = [(-2.5, 2.9), (-1.7, 2.9), (-1.7, 3.6), (-.9, 3.6), (-.9, 2.6), (.1, 2.6), (.1, 4.1), (1.2, 4.1), (1.2, 3.1), (2.5, 3.1)]
    dusk = (92, 94, 110); S.panel((2.5, -.06, zo), (-1, 0, 0), (0, 1, 0), (5, 8.06), lambda x, y: dusk if y < next((r[1] for r, q in zip(roof, roof[1:]) if r[0] <= 2.5 - x <= q[0]), 3) else (1, 1, 1),
            [[(2.5 - x, y) for x, y in roof], [(0, 1.2), (5, 1.2)]], [], 'outside')
    T = []
    for p, n, cc, tag in S.T:                                    # sky colours by height over the roofs
        T.append((p, n, [mix(low, mix(mid, top, max(0, min(1, (q.y - 5) / 3))), max(0, min(1, (q.y - 2.5) / 2.5))) if k == (1, 1, 1) else k for q, k in zip(p, cc)], tag))
    S.T = T
    for x, y in ((-2.1, 2.2), (-1.4, 3.1), (-1.4, 2.3), (.5, 3.5), (.85, 2.7), (.5, 2.2), (2, 2.5)): S.tag = 'outside'; S.face([(x + .09, y, zo - .06), (x - .09, y, zo - .06), (x - .09, y + .22, zo - .06), (x + .09, y + .22, zo - .06)], (240, 206, 140))
    # floor: cast slabs with thin joints, the window's light on it
    xs, zs = (-12., -4., 4., 12.), (-4.33, 4.33); j = .05; L = []; P = []; ox, oz = -W, ZB    # u = +X, v = -Z
    q = lambda x, z: (x - ox, oz - z)
    for x in xs: L += [[q(x + s, ZC), q(x + s, ZB)] for s in (-j, j)]
    for z in zs: L += [[q(-W, z + s), q(W, z + s)] for s in (-j, j)]
    a = PATCH; n = 16
    L.append([q(a['x0'] - .9, a['z0'] - .6), q(a['x1'] + 1.2, a['z0'] - .6), q(a['x1'] + 1.2, a['z1'] + .6), q(a['x0'] - .9, a['z1'] + .6), q(a['x0'] - .9, a['z0'] - .6)])
    for i in range(n + 1):
        z = a['z0'] + (a['z1'] - a['z0']) * i / n; L.append([q(a['x0'], z), q(a['x1'], z)])
    for x in (-W, -W + .5, -W + 1.6, -W + 3, -14.5, -10.2, -7.8, -5.6, -2, 0, 2, 6, 8.5, 10.4, 14.4, 16.4, W - 2.6, W - 1.3, W - .3, W):
        for z in (ZC, ZC + .5, ZC + 2.2, ZF - .9, ZF, ZF + .9, ZF + 2.2, -8.2, -6.6, -1.8, 1.8, 6.6, 8.3, 10.2, ZB - 1.4, ZB - .4, ZB):
            if not (a['x0'] - 1 < x < a['x1'] + 1.3 and a['z0'] - .7 < z < a['z1'] + .7): P.append(q(x, z))
    F.panel((-W, 0, ZB), (1, 0, 0), (0, 0, -1), (2 * W, ZB - ZC), lambda x, y: JOINT if any(abs(x + ox - k) < j for k in xs) or any(abs(oz - y - k) < j for k in zs) else FLOOR, L, P, 'floor')
    F.tag = 'floor'; F.face([(-2.5, -.06, ZB), (-2.5, -.06, zo), (2.5, -.06, zo), (2.5, -.06, ZB)], mul(FLOOR, .9))
    P = [(x + W, z - ZC) for x in (-W, -W + .7, -W + 2.4, -13.6, -11.2, -9.8, -8.2, -6.8, -4.2, 0, 4.2, 6.8, 8.2, 9.8, 11.2, 13.6, W - 2.4, W - .7, W) for z in (ZC, ZC + .7, ZF - .5, ZF + .5, -9.5, -6.8, -4.6, 0, 4.6, 6.8, 9.5, ZB - .7, ZB)]
    C.panel((-W, H, ZC), (1, 0, 0), (0, 0, 1), (2 * W, ZB - ZC), lambda x, y: CEIL, [], P, 'ceil')
    return A, F, C, S


# ---------------------------------------------------------------------------------------------- steel
def bars():
    M = Mesh('Bars'); z = ZF; n = 6
    def bar(x, a, b, r=.115, cuts=(1.0, 10.6)):
        M.tag = 'bar'; M.cyl((x, a, z), (x, b, z), r, n, tint(BAR, .05), '', [(c - a) / (b - a) for c in cuts if a + .3 < c < b - .3], phase=.4)
    def flat(x0, x1, y, h=.24, d=.4, c=BARL):
        M.tag = 'rail'; M.plank((x0, y - h / 2, z - d / 2), (x1, y + h / 2, z + d / 2), 0, '+y', c, .05, '', worn=1.2)
    # sill, head, end posts, gate posts
    M.tag = 'frame'; M.box((-W, 0, z - .22), (-2.77, .22, z + .22), BAR, '-y-x+x'); M.box((2.77, 0, z - .22), (W, .22, z + .22), BAR, '-y-x+x'); M.box((-W, H - .3, z - .22), (W, H, z + .22), BAR, '+y-x+x')
    for s in (-1, 1):
        M.box((s * 2.77 - .35 * (s > 0), 0, z - .24), (s * 2.77 + .35 * (s < 0), H - .3, z + .24), BARL, '-y+y', [1.2, 8.2], 1)
        M.box((min(s * W, s * (W - .22)), .22, z - .2), (max(s * W, s * (W - .22)), H - .3, z + .2), BAR, '-y+y' + ('+x' if s > 0 else '-x'))
    for s in (-1, 1):
        for i in range(17): bar(s * (3.72 + i * .98), .22, H - .3)
        for y in (2.7, 5.5, 8.35): flat(min(s * 2.77, s * (W - .22)), max(s * 2.77, s * (W - .22)), y)
    flat(-2.42, 2.42, 8.35, .3, .44)
    for x in (-1.6, -.53, .53, 1.6): bar(x, 8.5, H - .3)
    # the gate: its own frame, a finger's width inside the posts
    M.tag = 'gate'; c = mul(BARL, 1.06)
    for s in (-1, 1): M.box((min(s * 2.3, s * 2.06), .3, z - .17), (max(s * 2.3, s * 2.06), 8.05, z + .17), c, cuts=[1.4], axis=1)
    for y in (.3, 7.81): M.box((-2.06, y, z - .17), (2.06, y + .24, z + .17), c, '-x+x')
    for x in (-1.24, -.42, .42, 1.24): bar(x, .54, 7.81, .1)
    for y in (2.7, 5.5): M.tag = 'gate'; M.plank((-2.06, y - .12, z - .15), (2.06, y + .12, z + .15), 0, '+y', c, .05, '', worn=1.2)
    M.tag = 'gatelock'; M.box((1.2, 3.62, z - .32), (2.24, 4.86, z + .32), STEELD, cuts=None)
    for s in (-1, 1):
        zz = z + s * .32; M.box((1.5, 3.9, min(zz, zz + s * .06)), (1.94, 4.58, max(zz, zz + s * .06)), mul(STEELD, 1.25), '+z' if s < 0 else '-z'); M.T[-1:] = M.T[-1:]
        k = zz + s * .06; M.box((1.67, 4.12, min(k, k + s * .055)), (1.77, 4.4, max(k, k + s * .055)), (40, 38, 36), '+z' if s < 0 else '-z')
    for y in (1.2, 4.1, 7.1): M.tag = 'hinge'; M.cyl((-2.36, y - .24, z + .3), (-2.36, y + .24, z + .3), .1, 6, STEELD, '-+')
    # window bars
    w = WIN; M.tag = 'winbar'; x = -20.45
    for i in range(1, 9): zz = w['z0'] + (w['z1'] - w['z0']) * i / 9; M.cyl((x, w['y0'], zz), (x, w['y1'], zz), .1, 6, BAR, '')
    M.box((x - .13, 8.8, w['z0']), (x + .13, 9.0, w['z1']), BARL, '-z+z')
    return M


def rivet(M, p, u, v, r=.085, h=.05, c=STEELD):
    p, u, v = V(p), V(u), V(v); t = p + u.cross(v) * h; q = [p + (u * a + v * b) * r for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    for i in range(4): M.face([q[i], q[(i + 1) % 4], t], mul(c, 1.25 if i == 2 else .95))


def door():
    """BackDoor: the leaf and everything on it (hidden as one when the door opens). Seen from the cell, looking +Z: the lock is on the viewer's
    left (+X), the hinges on the right."""
    M = Mesh('BackDoor'); z = 13.0; r = V((-1, 0, 0)); up = V((0, 1, 0)); X, Y0, Y1 = 2.5, .05, 8.0
    M.tag = 'leaf'; M.box((-X, Y0, z), (X, Y1, z + .22), STEEL, '-z')
    rust = (128, 92, 70)
    pts = [(x, y) for x in (0, .3, 1.6, 3.4, 4.7, 5) for y in (0, .3, 1, 2.3, 3.6, 4.9, 6.2, 7.3, 7.95)]
    M.panel((X, Y0, z), r, up, (2 * X, Y1 - Y0), lambda x, y: STEEL, [], pts, 'leaf')
    M.tag = 'panel'
    for a, b in ((1.05, 3.05), (5.1, 7.35)):
        M.box((-1.85, a, z - .07), (1.85, b, z), mul(STEEL, 1.05), '+z', [0], 0)
    M.tag = 'kick'; M.box((-2.2, .14, z - .06), (2.2, .78, z), mul(STEELD, 1.1), '+z', [-1, 1], 0)
    for y in (1.6, 4.1, 6.7):
        M.tag = 'hinge'; M.box((-2.4, y - .3, z - .06), (-1.98, y + .3, z), STEELD, '+z'); M.cyl((-2.38, y - .37, z - .1), (-2.38, y + .37, z - .1), .1, 6, mul(STEELD, .9), '-+')
    for y in (.95, 2.4, 3.4, 4.8, 5.6, 7.6):
        for x in (-2.2, 2.25): M.tag = 'rivet'; rivet(M, (x, y, z), r, up)
    # the big old lock box: a plate, the box with its edges taken off, keyhole plate, bolt into the frame
    M.tag = 'lockplate'; M.box((.98, 3.3, z - .06), (2.4, 4.82, z), STEELD, '+z')
    a, b = (1.12, 3.44), (2.28, 4.68); zf, ch = z - .5, .1
    F = [[(a[0] + ch, a[1] + ch, zf), (b[0] - ch, a[1] + ch, zf), (b[0] - ch, b[1] - ch, zf), (a[0] + ch, b[1] - ch, zf)]]
    ring0 = F[0]; ring1 = [(a[0], a[1], zf + ch), (b[0], a[1], zf + ch), (b[0], b[1], zf + ch), (a[0], b[1], zf + ch)]; ring2 = [(x, y, z - .06) for x, y, _ in ring1]
    F += [[ring0[i], ring0[(i + 1) % 4], ring1[(i + 1) % 4], ring1[i]] for i in range(4)] + [[ring1[i], ring1[(i + 1) % 4], ring2[(i + 1) % 4], ring2[i]] for i in range(4)]
    M.tag = 'lockbox'; M.solid(F, (1.7, 4.06, z - .2), [LOCK] + [mul(LOCK, 1.3)] * 4 + [mul(LOCK, .92)] * 4)
    M.tag = 'keyplate'; M.box((1.48, 3.72, zf - .06), (1.92, 4.42, zf), (150, 128, 92), '+z')
    M.tag = 'keyhole'; M.box((1.655, 3.86, zf - .112), (1.745, 4.083, zf - .06), (34, 30, 28), '+z'); M.prism([(1.7 + .1 * math.cos(t), 4.17 + .1 * math.sin(t)) for t in [math.pi / 3 * i for i in range(6)]], 2, zf - .112, zf - .06, (34, 30, 28), '-')
    M.tag = 'handle'; M.cyl((.55, 3.5, z - .34), (.55, 4.7, z - .34), .075, 6, mul(STEEL, 1.15), '-+')
    for y in (3.62, 4.58): M.cyl((.55, y, z - .34), (.55, y, z), .06, 5, mul(STEEL, 1.05), '')
    # old steel: rust low down, round the hinges and in streaks under the plates
    T = []
    for p, n, c, tag in M.T:
        k = []
        for q, cc in zip(p, c):
            t = 0
            if tag in ('leaf', 'panel', 'kick'): t = .55 * max(0, 1 - q.y / 1.1) + .35 * max(0, 1 - math.hypot(abs(q.x) - 2.4, 0) / .35) * (.4 + .6 * abs(noise.noise(V((q.x, q.y * .8, 3))))) + .22 * max(0, noise.noise(V((q.x * 1.3, q.y * .35, 7))))
            k.append(mix(cc, rust, min(.7, t * 1.25)))
        T.append((p, n, k, tag))
    M.T = T
    return M


# ---------------------------------------------------------------------------------------------- wood
def wood():
    M = Mesh('Wood')
    # bench along the +X wall: 16 long, slats for the seat and the back, arm rests at the ends
    z0, z1, sy = -8., 8., 1.62; fr = (-7.75, -2.6, 2.6, 7.75); M.tag = 'bench'
    for i in range(5): x = 17.86 + i * .34; M.plank((x, sy - .13, z0), (x + .28, sy, z1), 2, '+y', tint(WOOD), .045, cuts=[-4, 0, 4])
    for z in fr:
        e = abs(z) > 5; c = tint(WOODD)
        M.box((17.92, 0, z - .14), (18.2, 2.42 if e else sy - .13, z + .14), c, '-y' if e else '-y+y', [.5], 1); M.box((19.36, 0, z - .14), (19.64, sy + .1, z + .14), c, '-y', [.5], 1)
        M.box((18.2, sy - .45, z - .1), (19.36, sy - .13, z + .1), tint(WOODD), '-x+x+y')
        if e: M.box((18.2, .42, z - .08), (19.36, .66, z + .08), tint(WOODD), '-x+x'); M.plank((17.78, 2.42, z - .22), (19.62, 2.55, z + .22), 0, '+y', tint(WOOD), .045)
    M.box((18.66, .46, z0 + .33), (18.86, .62, z1 - .33), tint(WOODD), '-z+z')
    M.M = Matrix.Translation((19.42, sy + .1, 0)) @ Matrix.Rotation(math.radians(-7), 4, 'Z')
    for z in fr: M.box((-.06, -.1, z - .08), (.2, 2.13, z + .08), tint(WOODD), '-y')
    M.plank((-.12, 1.86, z0), (.26, 2.2, z1), 2, '+y', tint(WOOD), .05, cuts=[-4, 0, 4]); M.box((0, .3, z0 + .25), (.14, .52, z1 - .25), tint(WOOD), '', [-4, 0, 4], 2)
    zs = [z0 + .55 + i * (z1 - z0 - 1.1) / 23 for i in range(24)]
    for z in zs:
        if min(abs(z - f) for f in fr) > .3: M.box((.02, .52, z - .15), (.1, 1.86, z + .15), tint(WOOD, .1), '-y+y')
    M.M = Matrix.Identity(4)
    # stand for the clay water pots, under the window
    M.tag = 'stand'; x0, x1, a, b, ty = -19.7, -17.6, -5.0, .8, 1.85
    for i in range(4): w = (x1 - x0) / 4; M.plank((x0 + i * w + .01, ty - .14, a), (x0 + (i + 1) * w - .04, ty, b), 2, '+y', tint(WOOD), .035)
    for x in (x0 + .12, x1 - .36):
        for z in (a + .15, b - .39): M.box((x, 0, z), (x + .24, ty - .14, z + .24), tint(WOODD), '-y+y', [.5], 1)
    for x in (x0 + .16, x1 - .3): M.box((x, ty - .42, a + .39), (x + .14, ty - .14, b - .39), tint(WOODD), '-z+z+y')
    for z in (a + .19, b - .33): M.box((x0 + .36, ty - .42, z), (x1 - .36, ty - .14, z + .14), tint(WOODD), '-x+x+y')
    M.plank((x0 + .2, .5, a + .24), (x1 - .2, .62, b - .24), 2, '+y', tint(WOODD), .035)
    # guard's desk and chair in the corridor
    M.tag = 'desk'; x0, x1, a, b, ty = -13.4, -6.9, -17.55, -15.15, 2.6
    M.plank((x0, ty - .16, a), (x1, ty, b), 0, '+y', WOOD, .05, cuts=[-10.5])
    M.box((-8.95, .3, a + .15), (-7.1, ty - .16, b - .12), WOODD, '+y'); M.box((x0 + .15, 1.95, a + .15), (-8.95, ty - .16, b - .12), WOODD, '+y+x'); M.box((x0 + .3, .7, a + .15), (-8.95, 1.95, a + .27), WOODD, '+y+x-z')
    for x in (x0 + .15, -8.95, -7.4):
        for z in (a + .15, b - .42): M.box((x, 0, z), (x + .3, .3 if x > -9 else 1.95, z + .3), WOODD, '-y+y')
    for i in range(3): y = .42 + i * .67; M.box((-8.8, y, b - .12), (-7.25, y + .58, b - .06), tint(WOOD), '-z'); M.box((-8.1, y + .24, b - .06), (-7.95, y + .37, b + .05), LOCK, '-z')
    M.box((-12.9, 2.02, b - .12), (-9.3, 2.38, b - .06), tint(WOOD), '-z'); M.box((-11.2, 2.13, b - .06), (-11.0, 2.27, b + .05), LOCK, '-z')
    M.M = Matrix.Translation((-11.0, 0, -14.42)) @ Matrix.Rotation(math.radians(14), 4, 'Y'); M.tag = 'chair'   # turned a little, as left by someone
    M.plank((-.7, 1.42, -.68), (.7, 1.54, .56), 0, '+y', WOOD, .04)
    for x in (-.64, .46):
        M.box((x, 0, -.62), (x + .18, 1.42, -.44), WOODD, '-y+y'); M.box((x, 0, .44), (x + .18, 3.1, .62), WOODD, '-y')
        M.box((x + .04, .55, -.44), (x + .14, .7, .44), WOODD, '-z+z')
    for y in (1.95, 2.35, 2.75): M.box((-.46, y, .48), (.46, y + .24, .58), tint(WOOD), '-x+x')
    M.M = Matrix.Identity(4)
    return M


# ---------------------------------------------------------------------------------------------- everything small
def pot(M, x, y, z, s, seed):
    c = [mul(CLAY, k) for k in (.9, .97, 1, 1, 1, .98, .95, 1.1)]
    P = [(0, 0), (.5, 0), (.88, .25), (1.09, .6), (1.13, .98), (.99, 1.36), (.68, 1.64), (.6, 1.76), (.76, 1.9)]; M.tag = 'pot%d' % seed
    M.lathe((x, y, z), [(a * s, b * s) for a, b in P], 14, c); M.tag = 'lid%d' % seed
    M.lathe((x, y + 1.9 * s, z), [(a * s, b * s) for a, b in ((.76, 0), (.86, .01), (.84, .1), (.3, .27), (.1, .3), (.17, .42), (0, .5))], 14, [mul(CLAY, k) for k in (.8, 1.15, 1.06, .9, 1.1, 1.15)])


def props():
    M = Mesh('Props'); L = Mesh('Lamp'); T = Mesh('Tubes')
    pot(M, -18.65, 1.85, -3.55, 1.0, 0); pot(M, -18.62, 1.85, -1.05, .95, 1)
    M.tag = 'cup'; M.lathe((-17.98, 1.85, .3), [(0, .02), (.17, .02), (.2, .42), (.17, .42), (.15, .08), (0, .08)], 8, [(176, 180, 182), (190, 194, 196), (215, 218, 218), (120, 124, 126), (110, 112, 114)])
    # door frame: steel, proud of the wall, riveted, with a threshold
    M.tag = 'frame'; z = 12.72
    for s in (-1, 1): M.box((min(s * 2.5, s * 3.05), 0, z), (max(s * 2.5, s * 3.05), 8.0, 13.15), STEELD, '-y+y+z', [1.2, 4, 6.8], 1)
    M.box((-3.05, 8.0, z), (3.05, 8.55, 13.15), STEELD, '+z', [-2.5, 2.5], 0); M.tag = 'sill'; M.box((-2.5, -.06, 12.78), (2.5, .05, 13.3), mul(STEELD, .85), '-y-x+x')
    for s in (-1, 1):
        for y in (.7, 2.2, 3.7, 5.2, 6.7, 8.27): M.tag = 'rivet'; rivet(M, (s * 2.775, y, z), (-1, 0, 0), (0, 1, 0), c=mul(STEELD, 1.05))
    for x in (-1.4, 0, 1.4): rivet(M, (x, 8.27, z), (-1, 0, 0), (0, 1, 0), c=mul(STEELD, 1.05))
    # warning lamp: wall flange, elbow, cap, red glass, cage (props sheet 2)
    x, zl, br = 0, 12.1, (128, 104, 78); M.tag = 'lampmount'
    M.lathe((x, 10.72, 13), [(.42, 0), (.42, .08), (.2, .14), (.13, .16)], 10, br, axis=(0, 0, -1)); M.cyl((x, 10.72, 12.88), (x, 10.72, zl), .12, 8, br)
    M.lathe((x, 10.26, zl), [(.3, -.06), (.46, -.06), (.46, .12), (.3, .26), (.14, .36), (.14, .62), (0, .68)], 10, [mul(br, .8), br, mul(br, 1.1), br, br, mul(br, 1.1)])
    L.tag = 'glass'; L.lathe((x, 9.1, zl), [(0, 0), (.2, .05), (.33, .2), (.37, .45), (.37, 1.12)], 10, (255, 255, 255))
    M.tag = 'cage'
    for y in (9.42, 9.86): M.ring((x, y, zl), (0, 1, 0), .5, .035, 10, 3, mul(br, .9))
    for i in range(5):
        t = 2 * math.pi * (i + .25) / 5; d = V((math.cos(t), 0, math.sin(t))); q = [V((x, 10.22, zl)) + d * .45, V((x, 9.36, zl)) + d * .5, V((x, 9.03, zl)) + d * .26, V((x, 8.96, zl))]
        for a, b in zip(q, q[1:]): M.cyl(a, b, .035, 3, mul(br, .9))
    # wiring to it, along the wall and the ceiling
    M.tag = 'conduit'; g = (196, 193, 182)
    M.box((-.07, 11.1, 12.86), (.07, 11.86, 13), g, '+z'); M.box((-.07, 11.86, .07), (.07, 12, 13), g, '+y+z'); M.box((-8.55, 11.86, -.07), (8.55, 12, .07), g, '+y-x+x')
    M.tag = 'switch'; M.box((4.0, 4.55, 12.86), (4.62, 5.35, 13), (232, 228, 214), '+z'); M.box((4.22, 4.83, 12.78), (4.4, 5.07, 12.86), (214, 208, 192), '+z')
    # tube lamps: white channel, end holders, two tubes each
    for s in (-1, 1):
        c = s * 9; M.tag = 'channel'; M.prism([(c - .48, 11.7), (c + .48, 11.7), (c + .34, 12), (c - .34, 12)], 2, -5, 5, WHITE, drop=(2,), cuts=[-2.5, 2.5])
        for e in (-1, 1): M.tag = 'holder'; M.box((c - .42, 11.36, min(e * 4.72, e * 4.92)), (c + .42, 11.7, max(e * 4.72, e * 4.92)), mul(WHITE, .9), '+y')
        for k in (-1, 1): T.tag = 'tube'; T.cyl((c + k * .23, 11.5, -4.72), (c + k * .23, 11.5, 4.72), .1, 6, (255, 255, 255), '')
    # on the desk: open ledger, enamel mug, a bundle of files
    M.tag = 'ledger'; M.M = Matrix.Translation((-11.1, 2.6, -16.05)) @ Matrix.Rotation(math.radians(-8), 4, 'Y')
    M.box((-.78, 0, -.52), (.78, .06, .52), (92, 46, 40), '-y')
    for s in (-1, 1):
        q = [(0, .06), (s * .72, .06), (s * .72, .12), (s * .3, .19), (0, .13)]; M.prism(q, 2, -.46, .46, PAPER, drop=(0,), cols=[PAPER, mul(PAPER, .85), PAPER, mul(PAPER, .95), PAPER])
        for i in range(3): zz = -.28 + i * .22; a, b = V((s * .34, .19 + .004, zz)), V((s * .66, .14, zz))
    M.M = Matrix.Translation((-7.75, 2.6, -16.7)) @ Matrix.Rotation(math.radians(6), 4, 'Y'); M.tag = 'files'
    y = 0
    for h, c in ((.2, (196, 172, 128)), (.16, (178, 150, 106)), (.22, (204, 184, 142))): M.box((-.55 + y * .1, y, -.75), (.55 + y * .1, y + h, .75 - y * .12), c, '-y'); y += h
    M.M = Matrix.Identity(4); M.tag = 'mug'
    M.lathe((-9.25, 2.6, -15.85), [(0, .01), (.2, .01), (.21, .4), (.18, .4), (.17, .1), (0, .1)], 8, [WHITE, WHITE, (52, 78, 128), mul(WHITE, .8), (120, 72, 40)])
    M.box((-9.03, 2.72, -15.88), (-8.9, 2.9, -15.82), WHITE)
    # wall fan (props sheet 7): bracket, motor, three blades, wire cage, tipped down at the desk
    M.tag = 'fanbracket'; g = (150, 156, 158); fx, fy = -14.9, 8.3
    M.box((fx - .28, fy - .75, ZC), (fx + .28, fy + .1, ZC + .16), g, '-z'); M.box((fx - .1, fy - .3, ZC + .16), (fx + .1, fy - .08, ZC + .75), mul(g, .9), '-z')
    M.M = Matrix.Translation((fx, fy, ZC + .95)) @ Matrix.Rotation(math.radians(20), 4, 'Y') @ Matrix.Rotation(math.radians(12), 4, 'X'); M.tag = 'fan'
    M.lathe((0, 0, -.42), [(0, 0), (.26, .02), (.36, .12), (.36, .52), (.2, .62), (.1, .64), (.1, .86), (0, .88)], 8, [g, g, g, mul(g, .9), g, g, mul(g, 1.1)], axis=(0, 0, 1))
    for i in range(3):
        a = M.M.copy(); M.M = a @ Matrix.Rotation(2 * math.pi * i / 3, 4, 'Z') @ Matrix.Rotation(math.radians(22), 4, 'Y'); M.tag = 'blade'
        M.prism([(-.12, .08), (.12, .08), (.36, .55), (.22, .98), (-.2, .98), (-.34, .55)], 2, .31, .35, mul(g, 1.2)); M.M = a
    M.tag = 'fancage'; w = mul(g, .85)
    M.ring((0, 0, .1), (0, 0, 1), 1.16, .035, 12, 3, w); M.ring((0, 0, .52), (0, 0, 1), 1.16, .035, 12, 3, w); M.ring((0, 0, .6), (0, 0, 1), .6, .025, 10, 3, w)
    for i in range(8):
        t = 2 * math.pi * i / 8; d = V((math.cos(t), math.sin(t), 0)); q = [d * .3 + V((0, 0, .0)), d * 1.16 + V((0, 0, .1)), d * 1.16 + V((0, 0, .52)), d * .16 + V((0, 0, .64))]
        for a, b in zip(q, q[1:]): M.cyl(a, b, .022, 3, w)
    M.lathe((0, 0, .62), [(.18, 0), (.18, .05), (0, .07)], 8, mul(g, 1.1), axis=(0, 0, 1)); M.M = Matrix.Identity(4)
    return M, L, T


# ---------------------------------------------------------------------------------------------- light laid into the corner colours
def post(part, tag, p, n, c, d):
    if tag in ('wall', 'floor', 'ceil', 'reveal'):                # old plaster and polished concrete are never one flat tone
        k = 1 + .055 * noise.noise(V((p.x * .16, p.y * .22, p.z * .16))) + .035 * noise.noise(V((p.x * .55 + 9, p.y * .5, p.z * .55)))
        c = mul(c, k)
        if tag == 'wall' and n.y < .5: c = mix(c, (150, 138, 116), .10 * max(0, 1 - p.y / 1.6))          # floor splash
    if tag == 'ceil':                                            # the tubes' light on the ceiling round them
        t = min(math.hypot(max(0, abs(p.x - s * 9) - .5), max(0, abs(p.z) - 5)) for s in (-1, 1)); c = mix(mul(c, .9), (250, 250, 244), .75 * math.exp(-(t / 2.6) ** 2))
    if tag == 'floor' and p.y > -.01:
        a = PATCH
        if a['x0'] - .01 <= p.x <= a['x1'] + .01 and a['z0'] - .01 <= p.z <= a['z1'] + .01:      # evening light, striped by the window bars
            i = round((p.z - a['z0']) / (a['z1'] - a['z0']) * 16); k = 0 if i in (0, 16) else (.34 if i % 2 else .12); c = mix(c, (255, 214, 166), k)
        else:                                                    # soft shine of the tubes on polished concrete
            t = min(math.hypot(max(0, abs(p.x - s * 9) - .4) / 2.2, max(0, abs(p.z) - 4) / 2.5) for s in (-1, 1)); c = mix(c, (206, 208, 204), .20 * math.exp(-t * t))
    return c


def simple(A, F, C):
    M = Mesh('simple')
    for lo, hi in (((17.9, 1.35, -8), (19.7, 1.62, 8)), ((19.5, 1.9, -8), (19.75, 3.1, 8)), ((-19.7, 1.4, -5), (-17.6, 1.85, .8)), ((-19.6, .5, -4.9), (-17.7, .62, .7)),
                   ((-19.5, 1.85, -4.5), (-17.8, 4, -2.6)), ((-19.5, 1.85, -1.9), (-17.8, 3.9, -.2)), ((-13.4, .3, -17.5), (-6.9, 2.6, -15.2)), ((-11.6, 1.4, -15), (-10.3, 1.54, -13.8)),
                   ((-W, 0, ZF - .2), (-2.77, .22, ZF + .2)), ((2.77, 0, ZF - .2), (W, .22, ZF + .2)), ((-W, H - .3, ZF - .2), (W, H, ZF + .2)), ((-9.5, 11.7, -5), (-8.5, 12, 5)), ((8.5, 11.7, -5), (9.5, 12, 5))): M.box(lo, hi, WHITE)
    K = [Mesh('k')]; K[0].T = [t for m in (A, F, C) for t in m.T if t[3] in ('wall', 'floor', 'ceil')]
    return [M] + K


def build():
    A, F, C, S = shell(); B = bars(); D = door(); Wd = wood(); M, L, T = props()
    solid = [A, F, C, B, Wd, M]
    bake(solid, solid, 3.2, k=.62, cap=.44, post=post, sheets=('wall', 'floor', 'ceil'), simple=simple(A, F, C), weak=dict(rivet=.3, conduit=.5, cage=.6, fancage=.5)); bake([D], solid + [D], 1.3, k=.55, cap=.42, weak=dict(rivet=.3, keyplate=.5, lockbox=.6))
    bake([L], [L, M], .5, k=.5, cap=.35); 
    return [A, F, C, B, Wd, M, D, L, T, S]


WORLD = ((.62, .64, .66), .55)
e = 4.6
VIEWS = [('front', (3, e, 11.5), (-1, 5, -13), 78, 0, (), (1400, 700)), ('back', (-3, e, -11.5), (.5, 5.2, 13), 78, 0, (), (1400, 700)), ('side_window', (15.5, e, 3), (-20, 5, -2.5), 74, 0, (), (1400, 700)), ('side_bench', (-15.5, e, -3), (20, 4.4, 1), 74, 0, (), (1400, 700)),
         ('corner1', (17.5, e, 11), (-12, 4.6, -13), 80, 0, (), (1400, 700)), ('corner2', (-17.5, e, 11), (12, 4.6, -13), 80, 0, (), (1400, 700)), ('corner3', (-17, e, -11), (12, 4.6, 13), 80, 0, (), (1400, 700)), ('corner4', (17, e, -11), (-12, 4.6, 13), 80, 0, (), (1400, 700)),
         ('threequarter_above', (22, 40, 26), (0, 0, -2.5), 52, 0, ('Ceiling', 'Tubes'), (1400, 900)), ('open_door', (-1.6, e, 4), (0, 4.4, 13), 66, 0, ('BackDoor',), (900, 700)),
         ('close_door', (.8, 4.8, 6.4), (.3, 5.4, 13), 70, 0, (), (900, 1000)), ('close_pots', (-13.4, 4.4, 2.4), (-19, 3, -2.2), 58, 0, (), (1000, 750)), ('close_desk', (-8, 4.8, -12.2), (-11, 3.6, -17), 88, 0, ('Bars',), (1100, 850)),
         ('close_bench', (12.5, 4.4, -9.5), (19, 1.8, -3), 60, 0, (), (1000, 750)), ('close_gate', (4.5, 4.8, -8), (.6, 4.2, -13), 66, 0, (), (1000, 850))]


def lights(area, point):
    for s in (-1, 1): point((s * 9, 9.5, 0), 760, (1, .98, .93), 1)

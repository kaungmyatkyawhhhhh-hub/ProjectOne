"""The ladder of tools: StunGun, Handcuffs, Shotgun, Smg, Rifle, in the look and measure of the Kite and the Monsoon (../kit/build_guns.py):
150 px = 1 stud, muzzle to -Z, the origin is where the hand holds the grip, colours are plain screen colours in the corners.
Here a px point is (z, y): z grows to the back, y grows DOWN, both counted from the hand. Everything is made up.
From sheet_ladder.png: the handcuffs, the StunGun's layout, the Smg's wire stock. Shotgun, Smg and Rifle follow the Kite and the Monsoon, not the sheet
(no bubbles, nothing glows, dark barrels, dark steel magazines; the StunGun's grip is black rubber)."""
from kitlib import *
import build_guns as K
from build_guns import S, STEEL, DARK, HOLE, TEAK, TEAKD, BRASS, BRASSD, offset, strip
from mathutils.geometry import tessellate_polygon

AT = (0, 0)
BLUE, BLUED, WORN = (62, 73, 93), (43, 50, 64), (134, 145, 162)           # the rifle's worn blue steel
YEL, YELD, BLK, BLKL = (247, 192, 38), (196, 142, 22), (40, 42, 47), (66, 69, 76)
RED, CELL, CHROME = (184, 52, 42), (52, 178, 255), (172, 179, 188)
GRIP = [(-40, -36), (-12, -54), (0, -55), (4, -36), (15, -10), (41, 23), (37, 35), (-3, 51), (-13, 45), (-21, 14), (-33, -14)]      # the Monsoon's, its short corners a bit longer
R = random.Random(7)


def p3(x, y, z): return (x * S, -y * S, z * S)
def pt(z, y, x=0): return tuple(round(v, 4) for v in p3(x, y, z))


def slab(m, px, half, bevel, col, edge=1.3, holes=(), both=True, x0=0., worn=0., ecol=None, inset=None):
    """An outline pushed out to both sides, edges taken off (as K.slab), with any number of openings in the side faces.
    holes: (outline, side -1/0/1, pit px or None, wall colour, floor colour or None). pit None = open, something stands in it.
    both=False: a thin plate on each side only, from x0 to half."""
    A = sum(px[i][0] * px[(i + 1) % len(px)][1] - px[(i + 1) % len(px)][0] * px[i][1] for i in range(len(px)))
    P = px if A > 0 else px[::-1]; I = offset(P, inset or bevel); n = len(P); f = lambda q, x: p3(x, q[1], q[0]); e = ecol or mul(col, edge)
    def put(a, b, c, want, colr):
        g = (V(b) - V(a)).cross(V(c) - V(a)); m.face([a, b, c] if g.dot(V(want)) > 0 else [a, c, b], colr)
    E = [mul(e, 1 + worn * R.uniform(-1, 1)) for _ in P]
    for s in (-1, 1):
        H = [h for h in holes if h[1] in (0, s)]; Q = I + [q for h in H for q in h[0]]
        for t in tessellate_polygon([[V((*q, 0)) for q in L] for L in [I] + [h[0] for h in H]]): put(*[f(Q[i], s * half) for i in t], (s, 0, 0), col)
        for hp, _, pit, wc, fc in H:
            if not pit: continue
            c = [sum(q[k] for q in hp) / len(hp) for k in (0, 1)]; a0, b0 = s * half, s * (half - pit)
            for i in range(len(hp)):
                a, b = hp[i], hp[(i + 1) % len(hp)]; w = (0, -(c[1] - (a[1] + b[1]) / 2), c[0] - (a[0] + b[0]) / 2); k = (f(a, a0), f(b, a0), f(b, b0), f(a, b0)); put(k[0], k[1], k[2], w, wc); put(k[0], k[2], k[3], w, wc)
            if fc:
                for t in tessellate_polygon([[V((*q, 0)) for q in hp]]): put(*[f(hp[i], b0) for i in t], (s, 0, 0), fc)
        for i in range(n):
            j = (i + 1) % n; a, b, c, d = f(P[i], s * (half - bevel)), f(P[j], s * (half - bevel)), f(I[j], s * half), f(I[i], s * half); o = (V(a) + V(b)) / 2 - (V(c) + V(d)) / 2
            put(a, b, c, (s * .5, o.y, o.z), E[i]); put(a, c, d, (s * .5, o.y, o.z), E[i])
            if not both: a2, b2 = f(P[i], s * x0), f(P[j], s * x0); put(a, b, b2, (0, o.y, o.z), col); put(a, b2, a2, (0, o.y, o.z), col)
    if both:
        for i in range(n):
            j = (i + 1) % n; a, b = f(P[i], half - bevel), f(P[j], half - bevel); a2, b2 = f(P[i], bevel - half), f(P[j], bevel - half); o = V(f(P[i], 0)) + V(f(P[j], 0)) - V(f(I[i], 0)) - V(f(I[j], 0)); put(a, b, b2, o, col); put(a, b2, a2, o, col)


def loft(m, rings, cols, skip=(), caps=(None, None)):
    """Sections of a convex bar joined one after the other; cols by side; skip = sides nobody can see."""
    for A, B in zip(rings, rings[1:]):
        mid = sum((V(p) for p in A + B), V((0, 0, 0))) / (2 * len(A)); n = len(A)
        for i in range(n):
            if i not in skip: j = (i + 1) % n; m.solid([[A[i], A[j], B[j], B[i]]], mid, cols[i])
    mid = sum((V(p) for r in rings for p in r), V((0, 0, 0))) / sum(len(r) for r in rings)
    for r, c in ((rings[0], caps[0]), (rings[-1], caps[1])):
        if c: m.solid([r], mid, c)


def turn(m, z, y, prof, n, cols, axis=(0, 0, -1), x=0): m.lathe(p3(x, y, z), [(r * S, h * S) for r, h in prof], n, cols, axis=axis)


def wire(m, pts, r, k, col, closed=False, caps=True):
    """A round wire bent along px points (x, y, z)."""
    P = [V(p3(*p)) for p in pts]; n = len(P); rings = []; u = None
    for i in range(n):
        a, b = (P[i - 1], P[(i + 1) % n]) if closed or 0 < i < n - 1 else (P[max(0, i - 1)], P[min(n - 1, i + 1)]); d = (b - a).normalized()
        u = d.orthogonal() if u is None else u; u = (u - d * u.dot(d)).normalized(); w = d.cross(u)
        q = [u * math.cos(2 * math.pi * j / k + .4) + w * math.sin(2 * math.pi * j / k + .4) for j in range(k)]; e = 1.
        if closed or 0 < i < n - 1: e = 1 / max(.6, math.cos((P[i] - a).angle(b - P[i]) / 2))
        rings.append([(P[i] + v * r * S * e, v) for v in q])
    for i in range(n if closed else n - 1):
        A, B = rings[i], rings[(i + 1) % n]; o = 0
        if closed and i == n - 1: o = min(range(k), key=lambda s: sum((A[j][0] - B[(j + s) % k][0]).length for j in range(k)))
        for j in range(k): h = (j + 1) % k; q = [A[j], A[h], B[(h + o) % k], B[(j + o) % k]]; m.face([p for p, _ in q], col, [v for _, v in q])
    if not closed and caps: m.face([p for p, _ in rings[0]][::-1], col); m.face([p for p, _ in rings[-1]], col)


def guard(m, px, tr, col, tcol):
    m.tag = 'guard'; strip(m, px, 15, 8, col, AT); m.tag = 'trigger'; strip(m, tr, 8, 7, tcol, AT)


def box(m, x, y, z, col, skip=''): m.box((x[0] * S, -y[1] * S, z[0] * S), (x[1] * S, -y[0] * S, z[1] * S), col, skip=skip)
def rect(z0, z1, y0, y1): return [(z0, y0), (z1, y0), (z1, y1), (z0, y1)]
def hexa(z, y, r): return [(z + r * math.cos(math.pi * (i + .5) / 3), y + r * math.sin(math.pi * (i + .5) / 3)) for i in range(6)]


# ---- Rifle ------------------------------------------------------------------------------------------------------------------
def rifle():
    m = Mesh('Rifle'); steel = dict(worn=.13, ecol=WORN)
    pl = [(-140, -86), (-42, -86), (-34, -78), (-34, -62), (-42, -54), (-140, -54)]; port = rect(-122, -40, -107, -92)
    m.tag = 'receiver'; slab(m, [(-150, -112), (46, -112), (46, -58), (32, -46), (-150, -46)], 23, 5, BLUE, holes=[(pl, 0, None, 0, 0), (port, 1, 8, BLUED, HOLE)], **steel)
    # the brass plate, three lotus leaves cut through it
    leaf = [(0, -23), (5.5, -13), (4.5, -5), (0, 0), (-4.5, -5), (-5.5, -13)]; cz, cy = -88, -59; cuts = []
    for deg, out, k in ((0, 0, 1), (62, 6, .86), (-62, 6, .86)):
        a = math.radians(deg); cuts.append([(cz + (x * k) * math.cos(a) - (y * k - out) * math.sin(a), cy + (x * k) * math.sin(a) + (y * k - out) * math.cos(a)) for x, y in leaf])
    m.tag = 'plate'; slab(m, pl, 27, 2.5, BRASS, 1.12, holes=[(c, 0, 5, BRASSD, BLUED) for c in cuts], both=False, x0=18)
    # the ribbed cover on top
    m.tag = 'cover'; sec = lambda z, k: [p3(x, y, z) for x, y in ((-20 - k, -107), (-20 - k, -121 - k * .5), (-11 - k * .5, -133 - k), (11 + k * .5, -133 - k), (20 + k, -121 - k * .5), (20 + k, -107))]
    rings = [sec(-142, -6), sec(-136, 0)]
    for z in (-96, -62, -28): rings += [sec(z - 7, 0), sec(z - 4, 2.6), sec(z + 4, 2.6), sec(z + 7, 0)]
    rings += [sec(30, 0), sec(43, -9)]; loft(m, rings, [BLUE, mul(BLUE, 1.35), mul(BLUE, 1.5), mul(BLUE, 1.35), BLUE, BLUE], skip=(5,), caps=(mul(BLUE, .9), mul(BLUE, .8)))
    m.tag = 'block'; slab(m, [(-190, -116), (-182, -125), (-146, -125), (-140, -118), (-140, -60), (-148, -53), (-190, -53)], 20, 4, BLUE, **steel)
    m.tag = 'sight'; slab(m, [(-184, -122), (-178, -139), (-168, -139), (-150, -122)], 9, 2.5, BLUED, 1.5)
    # wood: lower with its finger groove, upper
    m.tag = 'fore'; slab(m, [(-280, -100), (-186, -104), (-186, -58), (-196, -50), (-262, -53), (-280, -66)], 24, 8, TEAK, 1.14, holes=[([(-262, -84), (-206, -86), (-200, -80), (-206, -73), (-262, -72), (-268, -78)], 0, 4.5, TEAKD, mul(TEAKD, .9))])
    m.tag = 'upper'; slab(m, [(-276, -133), (-194, -137), (-188, -129), (-188, -97), (-276, -97)], 17, 6, TEAK, 1.14)
    m.tag = 'band'; slab(m, [(-292, -126), (-271, -129), (-271, -57), (-281, -57), (-292, -67)], 21, 4, BLUE, **steel)
    m.tag = 'barrel'; turn(m, -188, -88, [(9.5, 0), (9.5, 164)], 12, BLUED); m.tag = 'tube'; turn(m, -286, -115, [(8, 0), (8, 26)], 8, BLUED)
    m.tag = 'post'; slab(m, [(-343, -76), (-343, -102), (-335, -141), (-325, -141), (-318, -125), (-303, -125), (-303, -76)], 12, 3, BLUE, **steel)
    m.tag = 'muzzle'; turn(m, -347, -88, [(9, 0), (14, 1), (14, 9), (11, 11), (11, 16), (15, 20), (15, 28), (12.5, 30), (7.5, 30), (7, 12), (0, 12)], 12, [WORN, BLUED, WORN, HOLE, WORN, BLUED, WORN, BLUE, HOLE, HOLE])
    m.tag = 'stock'; slab(m, [(38, -106), (64, -103), (174, -95), (181, -89), (181, -10), (174, -5), (84, -55), (38, -59)], 18, 7, TEAK, 1.14)
    m.tag = 'butt'; slab(m, [(176, -97), (190, -92), (190, -8), (176, -2)], 20.5, 4, BLUED, 1.6)
    guard(m, [(-74, -49), (-73, -26), (-65, -11), (-51, -5), (-37, -7), (-26, -14)], [(-52, -49), (-48, -36), (-51, -26), (-58, -19)], BLUE, WORN)
    m.tag = 'grip'; slab(m, GRIP, 20, 8, TEAK, 1.12)
    # the curved magazine
    g = Mesh('RifleMag'); o = (-284, -58); a = lambda r, d: (o[0] + r * math.cos(math.radians(d)), o[1] + r * math.sin(math.radians(d))); n = 5; T = [40 * i / n for i in range(n + 1)]
    g.tag = 'mag'; slab(g, [a(195, t) for t in T] + [a(150, t) for t in T[::-1]], 14.5, 4, BLUED, holes=[([a(q + 3.6, t) for t in (13, 21, 29, 36)] + [a(q - 3.6, t) for t in (36, 29, 21, 13)], 0, 3, HOLE, mul(BLUED, .72)) for q in (180, 165)], **steel)
    g.tag = 'foot'; slab(g, [a(199, 39), a(199, 44), a(146, 44.5), a(146, 38.6)], 17, 3, BLUE, **steel)
    # the bolt with its handle, right side
    b = Mesh('RifleBolt'); b.tag = 'bolt'; box(b, (11, 25.5), (-105, -94), (-118, -76), CHROME, skip='-x'); b.tag = 'handle'
    turn(b, -84, -99.5, [(4.2, 0), (4.2, 14), (7.5, 16), (7.5, 23), (5, 26), (0, 26)], 8, [CHROME, CHROME, mul(CHROME, 1.1), mul(CHROME, 1.25), mul(CHROME, 1.1)], axis=(1, 0, 0), x=24)
    return [m, g, b], dict(Grip=pt(0, 0), OffHand=pt(-232, -54), Muzzle=pt(-379, -88), Shell=pt(-81, -99.5, 24)), dict(
        RifleMag=dict(pivot=pt(-132, -50), move='hooks in at the front: turn about X, then down'), RifleBolt=dict(pivot=pt(-97, -99.5, 18), move='slides back along +Z', travel=round(34 * S, 3)))


# ---- Shotgun ----------------------------------------------------------------------------------------------------------------
def shotgun():
    m = Mesh('Shotgun'); port = rect(-116, -56, -104, -80); pl = [(-116, -100), (-34, -100), (-14, -88), (-14, -70), (-24, -62), (-116, -62)]
    m.tag = 'receiver'; slab(m, [(-129, -121), (-12, -121), (28, -103), (40, -89), (40, -60), (24, -44), (-129, -44)], 25, 8, STEEL, holes=[(port, 1, 12, DARK, HOLE), (pl, -1, None, 0, 0)])
    m.tag = 'plate'; one = Mesh('x'); slab(one, pl, 28, 3, mul(STEEL, 1.1), both=False, x0=20); m.T += [(a, b, c, 'plate') for a, b, c, _ in one.T if a[0].x < 0]
    m.tag = 'inshell'; turn(m, -60, -92, [(0, 0), (9, 0), (9, 9), (8, 9), (8, 48), (0, 48)], 8, [BRASS, BRASS, BRASS, RED, RED], x=19)
    for s in (-1, 1): m.tag = 'pin'; turn(m, -4, -80 if s > 0 else -53, [(5, 0), (5, 5), (0, 5)], 8, [STEEL, mul(STEEL, 1.4)], axis=(s, 0, 0), x=s * 22.5)
    m.tag = 'barrel'; turn(m, -125, -98, [(14, 0), (14, 159)], 16, mul(DARK, 1.12))
    m.tag = 'muzzle'; turn(m, -276, -98, [(12, 0), (17.5, 1), (17.5, 14), (15, 17), (10, 17), (9.5, -8), (0, -8)], 16, [STEEL, mul(STEEL, 1.1), mul(STEEL, 1.4), mul(STEEL, 1.15), HOLE, HOLE])
    m.tag = 'bead'; turn(m, -283, -114, [(3.5, 0), (4, 4), (8, 7), (8.5, 11), (6, 16), (0, 18)], 8, BRASS, axis=(0, 1, 0))
    m.tag = 'tube'; turn(m, -125, -61, [(10.5, 0), (10.5, 141)], 12, DARK); turn(m, -262, -61, [(8, 0), (13.5, 1), (13.5, 11), (10, 15), (0, 15)], 12, [STEEL, STEEL, mul(STEEL, 1.4), mul(STEEL, 1.15)])
    m.tag = 'clamp'; slab(m, [(-262, -118), (-245, -118), (-245, -47), (-262, -47)], 19, 4.5, STEEL, 1.35)
    guard(m, [(-104, -46), (-101, -24), (-91, -10), (-75, -3), (-56, -4), (-42, -14), (-32, -28)], [(-66, -46), (-62, -33), (-65, -22), (-73, -14)], STEEL, mul(STEEL, 1.4))
    m.tag = 'stock'; slab(m, [(0, -98), (42, -95), (64, -89), (146, -104), (154, -98), (154, -22), (146, -15), (58, -42), (25, -10), (43, 24), (38, 36), (-3, 51), (-13, 45), (-21, 14), (-33, -14), (-40, -40), (-20, -52), (0, -60)], 21, 8, TEAK, 1.13)
    m.tag = 'butt'; slab(m, [(150, -108), (163, -102), (163, -18), (150, -11)], 23, 4, DARK, 1.35)
    # four shells in their loops, both sides
    for s in (-1, 1):
        for z in (76, 93, 110, 127):
            m.tag = 'shell'; turn(m, z, -45, [(0, 0), (8, 0), (8, 9), (7, 9), (7, 42), (0, 42)], 6, [BRASSD, BRASS, BRASS, RED, mul(RED, 1.2)], axis=(0, 1, 0), x=s * 24)
        m.tag = 'strap'; a, b = sorted((s * 19, s * 33.5)); box(m, (a, b), (-73, -60), (66, 137), TEAKD, skip='-x' if s > 0 else '+x')
    p = Mesh('ShotgunPump'); p.tag = 'pump'; prof = [(8, 0), (18, 0), (21.5, 4), (21.5, 14)]
    for i in range(3): h = 14 + i * 20; prof += [(17.5, h + 3), (17.5, h + 8), (21.5, h + 11), (21.5, h + 20)]
    prof = prof[:-1] + [(21.5, 74), (18, 78), (8, 78)]
    cols = [mul(TEAK, .8), mul(TEAK, 1.14)] + [TEAK] + [mul(TEAK, .72), TEAKD, mul(TEAK, 1.14), TEAK] * 3 + [mul(TEAK, 1.14), mul(TEAK, .8)]
    turn(p, -164, -61, prof, 12, cols[:len(prof) - 1])
    return [m, p], dict(Grip=pt(0, 0), OffHand=pt(-203, -48), Muzzle=pt(-295, -98), Shell=pt(-86, -92, 27)), dict(ShotgunPump=dict(pivot=pt(-203, -61), move='slides back along +Z', travel=round(33 * S, 3)))


# ---- Smg --------------------------------------------------------------------------------------------------------------------
def smg():
    m = Mesh('Smg'); port = rect(-134, -76, -106, -84); pl = [(-62, -106), (26, -106), (32, -100), (32, -74), (26, -68), (-62, -68)]; lp = [(-134, -106), (-82, -106), (-76, -100), (-76, -74), (-82, -68), (-134, -68)]
    m.tag = 'body'; slab(m, [(-150, -120), (42, -120), (48, -114), (48, -62), (40, -54), (-150, -54)], 25, 6, STEEL, 1.35, holes=[(port, 1, 9, DARK, HOLE), (lp, -1, 4, DARK, mul(STEEL, .84)), (pl, 0, None, 0, 0)])
    m.tag = 'plate'; slab(m, pl, 28, 3, mul(STEEL, 1.12), 1.3, both=False, x0=20, holes=[(rect(-52, 22, z, z + 6), 0, 5, HOLE, HOLE) for z in (-99, -90, -81)])
    # two rails on top, the cocking knob runs between them
    for s in (-1, 1): m.tag = 'rail'; a, b = sorted((s * 6.5, s * 13)); box(m, (a, b), (-128, -118), (-134, -34), DARK, skip='-y')
    m.tag = 'sight'; slab(m, [(-147, -117), (-147, -132), (-142, -138), (-136, -138), (-132, -130), (-132, -117)], 13.5, 3, DARK, 1.5); slab(m, [(-36, -117), (-32, -133), (-24, -138), (-14, -138), (-6, -117)], 13.5, 3, DARK, 1.5)
    m.tag = 'shroud'; slab(m, [(-210, -110), (-146, -110), (-146, -62), (-210, -62)], 20, 7, DARK, 1.45, holes=[(hexa(z, -86, 8.5), 0, 6, HOLE, HOLE) for z in (-194, -174)])
    m.tag = 'muzzle'; turn(m, -206, -86, [(13, 0), (13, 10), (16, 11), (16, 20), (13.5, 23), (8.5, 23), (8, 7), (0, 7)], 14, [STEEL, BRASS, BRASS, mul(BRASS, 1.12), BRASSD, HOLE, HOLE])
    m.tag = 'well'; slab(m, [(-134, -58), (-82, -58), (-82, -34), (-86, -30), (-130, -30), (-134, -34)], 19, 4, STEEL, 1.35)
    guard(m, [(-84, -40), (-80, -22), (-68, -9), (-53, -5), (-38, -8), (-27, -16)], [(-56, -56), (-52, -40), (-55, -28), (-62, -20)], STEEL, mul(STEEL, 1.4))
    m.tag = 'grip'; slab(m, GRIP, 21, 8, TEAK, 1.12)
    # the folding wire stock: hinge block, a wire on each side, one shoulder bow
    m.tag = 'hinge'; slab(m, [(44, -108), (60, -108), (64, -103), (64, -86), (60, -81), (44, -81)], 20, 4, DARK, 1.45)
    for x in (-1, 1): m.tag = 'pin'; turn(m, 55, -94.5, [(8, 0), (8, 10), (5, 12), (0, 12)], 8, [BRASS, mul(BRASS, 1.15), mul(BRASS, 1.05)], axis=(x, 0, 0), x=x * 13)
    loop = [(-99, 58), (-109, 134), (-107, 146), (-98, 152), (-48, 155), (-38, 151), (-37, 141), (-89, 58)]
    for x in (-10, 10): m.tag = 'wire'; wire(m, [(x, y, z) for y, z in loop], 5.2, 6, mul(STEEL, 1.25))
    m.tag = 'butt'; slab(m, [(146, -96), (163, -94), (165, -52), (149, -50)], 18, 4, DARK, 1.45)
    g = Mesh('SmgMag'); g.tag = 'mag'; k = lambda y: -(y + 50) * .07
    q = [(-123 + k(-50), -50), (-93 + k(-50), -50), (-93 + k(50), 50), (-123 + k(50), 50)]; slab(g, q, 13, 4, DARK, 1.6, holes=[(hexa(-108 + k(y), y, 6.5), 0, 3.5, HOLE, BRASS) for y in (-12, 9, 30)])
    g.tag = 'foot'; slab(g, [(-128 + k(46), 46), (-88 + k(46), 46), (-88 + k(56), 57), (-128 + k(56), 57)], 16, 3, STEEL, 1.4)
    b = Mesh('SmgBolt'); b.tag = 'bolt'; box(b, (12, 27), (-103, -87), (-130, -98), mul(CHROME, .82), skip='-x'); box(b, (20, 30), (-98, -92), (-126, -102), CHROME, skip='-x')
    b.tag = 'knob'; box(b, (-4.5, 4.5), (-130, -118), (-124, -106), CHROME, skip='-y'); turn(b, -115, -129, [(5, 0), (9, 5), (9, 12), (6, 16), (0, 16)], 8, [BRASSD, BRASS, mul(BRASS, 1.15), mul(BRASS, 1.1)], axis=(0, 1, 0))
    return [m, g, b], dict(Grip=pt(0, 0), OffHand=pt(-108, -30), Muzzle=pt(-231, -86), Shell=pt(-105, -95, 26)), dict(
        SmgMag=dict(pivot=pt(-108, -50), move='straight down out of the well'), SmgBolt=dict(pivot=pt(-114, -95), move='slides back along +Z', travel=round(20 * S, 3)))


# ---- StunGun ----------------------------------------------------------------------------------------------------------------
def stungun():
    m = Mesh('StunGun'); pill = lambda g: [(-85 - g, -90 - g * .4), (-78 - g * .6, -98 - g), (-42 + g * .6, -98 - g), (-35 + g, -90 - g * .4), (-35 + g, -78 + g * .4), (-42 + g * .6, -70 + g), (-78 - g * .6, -70 + g), (-85 - g, -78 + g * .4)]
    m.tag = 'body'; slab(m, [(-116, -115), (-6, -115), (26, -102), (35, -88), (35, -60), (20, -46), (-52, -46), (-116, -54)], 25, 8, YEL, holes=[(pill(8), 0, None, 0, 0)] + [(rect(z, z + 6, -97, -71), 0, 5, YELD, BLK) for z in (-16, -4)], ecol=(255, 220, 104))
    m.tag = 'frame'; slab(m, pill(8), 28.5, 3.5, BLK, 1.9, holes=[(pill(0), 0, 11, BLKL, None)], both=False, x0=17)
    m.tag = 'nose'; slab(m, [(-148, -110), (-139, -119), (-114, -119), (-106, -111), (-106, -56), (-114, -49), (-139, -49), (-148, -57)], 28.5, 7, BLK, 1.75)
    m.tag = 'cap'; slab(m, [(9, -109), (16, -118), (26, -114), (41, -92), (41, -57), (26, -41), (15, -41), (9, -49)], 27.5, 6, BLK, 1.75)
    for y in (-98, -70): m.tag = 'contact'; turn(m, -145, y, [(6, 0), (6, 10), (10, 13), (11.5, 19), (9, 26), (0, 29)], 8, [BRASSD, BRASS, BRASS, mul(BRASS, 1.1), mul(BRASS, 1.15)])
    m.tag = 'knob'; turn(m, -62, -113, [(12, 0), (12, 5), (7, 10), (0, 11)], 8, [BRASS, mul(BRASS, 1.1), mul(BRASS, 1.15)], axis=(0, 1, 0))
    guard(m, [(-90, -52), (-87, -28), (-77, -13), (-61, -6), (-44, -9), (-30, -20)], [(-60, -47), (-56, -35), (-59, -25), (-66, -18)], BLK, YEL)
    pad = [(-22, -29), (-8, -29), (2, -9), (19, 16), (19, 25), (0, 32), (-5, 30), (-10, 12)]
    m.tag = 'grip'; slab(m, GRIP, 20, 8, BLK, 1.6, holes=[(pad, 0, None, 0, 0)])
    m.tag = 'pad'; slab(m, pad, 23, 2.5, BLKL, 1.3, both=False, x0=14)
    c = Mesh('StunCell'); c.tag = 'cell'; slab(c, pill(3), 22, 5, CELL, 1.0, ecol=(150, 226, 255))
    return [m, c], dict(Grip=pt(0, 0), OffHand=pt(-30, -30), Muzzle=pt(-176, -84), ContactTop=pt(-175, -98), ContactLow=pt(-175, -70)), dict(StunCell=dict(pivot=pt(-60, -84), move='glows'))


# ---- Handcuffs --------------------------------------------------------------------------------------------------------------
def arc(m, a0, a1, n, r0, r1, half, bev, col, ends=(True, True)):
    """A flat band bent round (0,0), px and degrees in the side picture; brushed: every length a touch lighter or darker."""
    f = lambda d, r, x: V(p3(x, -r * math.sin(d), -r * math.cos(d))); T = [math.radians(a0 + (a1 - a0) * i / n) for i in range(n + 1)]
    sec = [(r0, -half), (r1 - bev, -half), (r1, bev - half), (r1, half - bev), (r1 - bev, half), (r0, half)] if bev else [(r0, -half), (r1, -half), (r1, half), (r0, half)]; k = len(sec)
    tone = {6: (.94, 1.22, 1.06, 1.22, .94, .62), 4: (.94, 1.1, .94, .62)}[k]
    for i in range(n):
        c0 = sum((f(T[i + e], (r0 + r1) / 2, 0) for e in (0, 1)), V((0, 0, 0))) / 2; w = 1 + .05 * (-1) ** i
        for j in range(k):
            h = (j + 1) % k; q = [f(T[i], *sec[j]), f(T[i + 1], *sec[j]), f(T[i + 1], *sec[h]), f(T[i], *sec[h])]; g = (q[1] - q[0]).cross(q[2] - q[0]).normalized(); s = 1 if g.dot(sum(q, V((0, 0, 0))) / 4 - c0) > 0 else -1; g *= s; N = []
            for t in (T[i], T[i + 1], T[i + 1], T[i]):      # smooth along the bend, sharp across it
                a = f((T[i] + T[i + 1]) / 2, 1, 0).normalized(); b = f(t, 1, 0).normalized(); N.append((g + (b - a) * g.dot(a)).normalized())
            m.face(q if s > 0 else q[::-1], mul(col, tone[j] * w), N if s > 0 else N[::-1])
    for e, t, nx in ((ends[0], T[0], T[1]), (ends[1], T[-1], T[-2])):
        if e: m.solid([[f(t, *q) for q in sec]], f(nx, (r0 + r1) / 2, 0), mul(col, .9))


def cuffs():
    m = Mesh('Handcuffs'); j = Mesh('CuffJaw'); OPEN, K9 = 30, .9; HZ = -57
    base = Matrix.Translation(V(p3(0, 5, -46))) @ Matrix.Rotation(math.radians(-18), 4, 'X') @ Matrix.Scale(K9, 4)      # first ring: its back is in the hand, the rest points forward and a little down
    def ring(M, jm, jaw):      # local: the chain leaves to -Z (degree 0); fixed half over the top, the jaw below
        m.M = M; m.tag = 'half'; arc(m, 34, 184, 7, 42, 61, 10, 3.5, CHROME, ends=(False, True))
        m.tag = 'lock'; slab(m, [(-77, -21), (-58, -46), (-35, -57), (-24, -37), (-38, -14), (-38, 14), (-24, 37), (-35, 57), (-58, 46), (-77, 21)], 14.5, 4, CHROME, 1.2)
        for s in (-1, 1): m.tag = 'rivet'; turn(m, HZ, 0, [(8.5, 0), (7, 5), (0, 5)], 8, [BRASS, mul(BRASS, 1.12)], axis=(s, 0, 0), x=s * 13)
        jm.M = jaw; jm.tag = 'jaw'; arc(jm, 172, 322, 6, 45, 57.5, 7, 0, mul(CHROME, .92), ends=(jm is not m, jm is not m))
    ring(base, m, base)
    m.M = base; m.tag = 'chain'
    for i in range(3):
        c = -(87 + i * 21); L, W = 8, 8.5; o = [(L + W, 0), (L, W), (-L, W), (-L - W, 0), (-L, -W), (L, -W)]
        wire(m, [(0, b, c + a) if i % 2 == 0 else (b, 0, c + a) for a, b in o], 4.2, 4, mul(CHROME, .8 if i % 2 else .9), closed=True)
    far = base @ Matrix.Translation(V(p3(0, 0, -216))) @ Matrix.Rotation(math.pi, 4, 'Y')
    hinge = Matrix.Translation(V(p3(0, 0, HZ))); jaw = far @ hinge @ Matrix.Rotation(math.radians(OPEN), 4, 'X') @ hinge.inverted()
    ring(far, j, jaw); j.tag = 'teeth'
    for d in (175, 184, 193, 202):      # the ratchet teeth on the outside of its free end
        a = [math.radians(d + e) for e in (0, 7, 1)]; f = lambda t, r, x: p3(x, -r * math.sin(t), -r * math.cos(t)); A = [[f(a[0], 56, x), f(a[1], 56, x), f(a[2], 61, x)] for x in (-4.5, 4.5)]
        j.solid([A[0], A[1], [A[0][1], A[0][2], A[1][2], A[1][1]], [A[0][0], A[0][2], A[1][2], A[1][0]]], f(a[2] + .02, 57.5, 0), mul(CHROME, .75))
    w = lambda z, y, x=0, M=far: tuple(round(v, 4) for v in M @ V(p3(x, y, z))); m.M = j.M = Matrix.Identity(4)
    turned = far.to_3x3() @ V((1, 0, 0))      # the second ring looks back, so its own X points to the tool's -X
    return [m, j], dict(Grip=pt(0, 0), OffHand=w(HZ, 40), Muzzle=w(0, 0)), dict(CuffJaw=dict(pivot=w(HZ, 0), move='turn about the tool\'s X to shut', shut_deg=-OPEN if turned.x > 0 else OPEN))


ALL = dict(StunGun=stungun, Handcuffs=cuffs, Shotgun=shotgun, Smg=smg, Rifle=rifle)
LIMIT = dict(StunGun=900, Handcuffs=700, Shotgun=1800, Smg=1800, Rifle=1800)
REACH = dict(StunGun=.3, Handcuffs=.2, Shotgun=.35, Smg=.32, Rifle=.35)
GLOW = {'StunCell': .75}
LOOK = dict(Kite=(.42, .1), Monsoon=(.42, .1), Handcuffs=(.34, .25), CuffJaw=(.34, .25))
WORLD = K.WORLD; lights = K.lights
for n in ('Rifle', 'RifleMag', 'RifleBolt', 'Shotgun', 'ShotgunPump', 'Smg', 'SmgMag', 'SmgBolt', 'StunGun', 'StunCell'): LOOK[n] = (.42, .1)


def build(name):
    """(parts, points, moving parts): the first part is the tool's body."""
    R.seed(7); parts, points, moves = ALL[name](); solid = [p for p in parts if p.name not in GLOW]; bake(solid, parts, REACH[name], k=.85, cap=.45, rays=48)
    return parts, points, moves


def views(parts):
    P = [p for m in parts for t in m.T for p in t[0]]; lo = [min(p[k] for p in P) for k in range(3)]; hi = [max(p[k] for p in P) for k in range(3)]; c = tuple((a + b) / 2 for a, b in zip(lo, hi)); big = max(b - a for a, b in zip(lo, hi)); o = big * 1.12; d = big * 3
    e = lambda x, y, z: (c[0] + x * d, c[1] + y * d, c[2] + z * d); n = max(hi[0] - lo[0], hi[1] - lo[1]) * 1.4
    return [('side', e(-1, 0, 0), c, 0, o, (), (900, 620)), ('front', e(0, 0, -1), c, 0, n, (), (700, 620)), ('back', e(0, 0, 1), c, 0, n, (), (700, 620)), ('top', e(0, 1, .0001), c, 0, o, (), (900, 620)),
            ('threequarter', e(-.5, .33, -.42), c, 27, 0, (), (1000, 720)), ('threequarter2', e(.42, .3, .5), c, 27, 0, (), (1000, 720))]

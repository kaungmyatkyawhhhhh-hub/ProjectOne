"""pieces.py: the pieces that stand in the hall more than once. Sizes from the photos (3 studs = 1 m), see sheet/gems_sheet.png."""
from gemlib import *
ALU, LAM, TRIM, WOOD, DARK = (232, 236, 238), (255, 255, 255), (150, 112, 78), (134, 74, 48), (34, 28, 26)
REDW = (106, 44, 31)                                    # the varnished posts and the board
O = [(-6.25, 4), (-6.25, -2.3), (-4.55, -4), (4.55, -4), (6.25, -2.3), (6.25, 4)]      # a stall seen from above: a front with two cut corners and two sides
GEMC = [(196, 20, 54), (30, 70, 190), (24, 150, 86), (236, 168, 36), (158, 92, 206), (120, 196, 64), (226, 104, 142)]


def inset(d, P=O):
    """the outline moved in by d"""
    P = [V((x, 0, z)) for x, z in P]; L = [];
    for a, b in zip(P, P[1:]): e = (b - a).normalized(); L.append(V((-e.z, 0, e.x)))       # inward side
    out = [P[0] + L[0] * d]
    for i in range(1, len(P) - 1): m = (L[i - 1] + L[i]).normalized(); out.append(P[i] + m * (d / m.dot(L[i])))
    return out + [P[-1] + L[-1] * d]


def run(m, d0, y0, d1, y1, col, segs=range(5), pic=None, tw=3., flip=False):
    """a strip along the outline from inset d0 at height y0 to inset d1 at height y1"""
    A, B = inset(d0), inset(d1)
    for i in segs:
        a, b, c, d = A[i + 1].copy(), A[i].copy(), B[i].copy(), B[i + 1].copy(); a.y = b.y = y0; c.y = d.y = y1; q = [a, b, c, d]
        if flip: q = [b, a, d, c]
        if pic and not flip: w = (b - a).length; h = (d - a).length; m.tiled(a, (b - a).normalized(), (d - a).normalized(), w, h, pic, tw, h, col)
        else: m.face(q, col)


def bust(m, p, yaw, h, body, bead):
    """a necklace stand: neck and shoulders, slightly leaning back, with a necklace"""
    old = m.M; m.M = old @ Matrix.Translation(p) @ Matrix.Rotation(math.radians(yaw), 4, 'Y') @ Matrix.Scale(h, 4); n = 7; R = [(0, .20, .13, 0), (.34, .33, .16, .02), (.56, .36, .12, .05), (.70, .13, .09, .06), (1, .10, .085, .07)]
    P = [[V((math.cos(2 * math.pi * i / n) * a, y, math.sin(2 * math.pi * i / n) * b + z)) for i in range(n)] for y, a, b, z in R]
    Nn = [[V((math.cos(2 * math.pi * i / n) / a, .25 if k < 2 else .9 if k == 2 else .2, math.sin(2 * math.pi * i / n) / b)).normalized() for i in range(n)] for k, (y, a, b, z) in enumerate(R)]
    for k in range(4):
        for i in range(n): j = (i + 1) % n; m.face([P[k][j], P[k][i], P[k + 1][i], P[k + 1][j]], body, [Nn[k][j], Nn[k][i], Nn[k + 1][i], Nn[k + 1][j]])
    m.face(P[4][::-1], body)
    L = [(-.13, .72), (-.17, .52), (-.09, .34), (0, .27), (.09, .34), (.17, .52), (.13, .72)]; z = lambda x, y: -(.215 - .55 * abs(x) ** 1.4) + (.10 if y > .6 else 0)
    for (a, b), (c, d) in zip(L, L[1:]):                 # the necklace: a flat string of beads in front
        e = V((d - b, a - c, 0)).normalized() * .035; q = [V((a, b, z(a, b))), V((c, d, z(c, d)))]; m.face([q[0] + e, q[1] + e, q[1] - e, q[0] - e], bead); m.face([q[0] - e, q[1] - e, q[1] + e, q[0] + e], bead)
    m.face([(-.045, .28, -.235), (0, .2, -.235), (.045, .28, -.235), (0, .33, -.24)][::-1], mul(bead, 1.15)); m.M = old


def tray(m, c, yaw, w, d, name, tilt=.16, y=2.08):
    """a white tray lying a little towards the visitor"""
    old = m.M; m.M = old @ Matrix.Translation((c[0], y, c[1])) @ Matrix.Rotation(math.radians(yaw), 4, 'Y'); h0, h1 = .1, .1 + tilt
    p = lambda x, y, z: V((x * w / 2, y, z * d / 2)); a, b, e, f = p(1, h0, -1), p(-1, h0, -1), p(-1, h1, 1), p(1, h1, 1); m.pic([a, b, e, f], name)
    lo = [p(1, 0, -1), p(-1, 0, -1), p(-1, 0, 1), p(1, 0, 1)]; hi = [a, b, e, f]
    for i in range(4): j = (i + 1) % 4; m.face([lo[i], lo[j], hi[j], hi[i]], (236, 236, 234))
    m.M = old


def lamp(m, x, y, z, lean=(0, 0)):
    """a small silver spot on the frame"""
    a = V((lean[0], -1, lean[1])).normalized(); p = V((x, y, z)); m.cyl(p, p + a * .5, .1, 6, ALU, '', r1=.18); n = 6; u = a.orthogonal().normalized(); w = a.cross(u); q = p + a * .46
    m.face([q + (u * math.cos(2 * math.pi * i / n) + w * math.sin(2 * math.pi * i / n)) * .16 for i in range(n)][::1], (255, 250, 236))


def stall():
    """One stall like no. 21 (photos Jul 2024 and Jun 2026): dark grooved counters 1 m high with lit glass tops, white posts, a white frame with tubes,
    small spots, hanging necklaces and a sign. Front = -Z. Body, SideGlass, CaseGlass (the front: can be smashed), Tubes, StonesA / StonesB (go with CaseGlass)."""
    b = M('StallBody'); s = M('SideGlass', 'glass'); g = M('CaseGlass', 'glass'); t = M('Tubes', 'glow')
    run(b, .14, 0, .14, .25, DARK); run(b, 0, .25, 0, 1.9, LAM, pic='ribs', tw=2.6)
    run(b, -.05, 1.9, -.05, 2.02, TRIM); run(b, -.05, 2.02, .06, 2.02, mul(TRIM, 1.15)); run(b, 0, 1.9, -.05, 1.9, mul(TRIM, .6))
    run(b, .06, 2.02, .06, 2.09, ALU); run(b, .06, 2.09, .16, 2.09, ALU); run(b, .16, 2.05, 1.72, 2.05, (246, 247, 245))                       # rail, white bed
    run(b, 1.72, 0, 1.72, 2.05, mul(WOOD, .8), flip=True); run(b, 1.72, 2.05, 1.78, 2.05, ALU)
    run(b, .19, 2.98, .19, 3.07, ALU); run(b, .19, 3.07, .28, 3.07, ALU); run(b, .28, 2.98, .28, 3.07, ALU, flip=True); run(b, .28, 2.98, .19, 2.98, mul(ALU, .8), flip=False)
    run(b, 1.70, 2.98, 1.70, 3.07, ALU); run(b, 1.70, 3.07, 1.78, 3.07, ALU); run(b, 1.78, 2.98, 1.78, 3.07, ALU, flip=True)
    A, B, C, D = inset(.07), inset(.23), inset(1.74), inset(1.74)
    mull = [(A[i], B[i]) for i in range(1, 5)] + [((A[2] + A[3]) / 2, (B[2] + B[3]) / 2)]
    for p, q in mull: b.bar((p.x, 2.09, p.z), (q.x, 2.98, q.z), .11, .11, ALU)
    for i in (0, 5): b.bar((A[i].x, 2.09, A[i].z - .06), (B[i].x, 2.98, B[i].z - .06), .11, .11, ALU); b.bar((C[i].x, 2.05, C[i].z - .06), (C[i].x, 2.98, C[i].z - .06), .09, .09, ALU)
    for p, q in ((inset(0), inset(1.72)),):              # ends at the back
        for i, f in ((0, 1), (5, -1)): k = [(p[i].x, 0, 4), (q[i].x, 0, 4), (q[i].x, 2.03, 4), (p[i].x, 2.03, 4)]; b.face(k if f > 0 else k[::-1], mul(WOOD, .8))
    for m, sg in ((s, (0, 1, 3, 4)), (g, (2,))): run(m, .10, 2.10, .21, 2.97, WHITE, sg); run(m, .285, 3.05, 1.695, 3.05, WHITE, sg)
    for i, f in ((0, 1), (5, -1)): p, q, r, u = inset(.12)[i], inset(1.68)[i], inset(1.68)[i], inset(.22)[i]; k = [(p.x, 2.10, 3.93), (q.x, 2.10, 3.93), (r.x, 2.97, 3.93), (u.x, 2.97, 3.93)]; s.face(k if f > 0 else k[::-1], WHITE)
    # posts, the frame above and its tubes
    P = inset(1.62); mid = (P[2] + P[3]) / 2
    for i, p in enumerate(P + [mid]):
        z = p.z - (.2 if i in (0, 5) else 0); b.box((p.x - .08, 3.02, z - .08), (p.x + .08, 6.66, z + .08), ALU, '-y+y')
        if i % 2 == 0: b.box((p.x - .135, 4.1, z - .135), (p.x + .135, 4.24, z + .135), DARK)
    run(b, .95, 6.62, .95, 7.12, ALU); run(b, .95, 7.12, 1.12, 7.12, ALU); run(b, 1.12, 6.62, 1.12, 7.12, mul(ALU, .95), flip=True); run(b, 1.12, 6.62, .95, 6.62, mul(ALU, .85)); run(b, 1.12, 6.62, 1.7, 6.66, mul(ALU, .9), flip=True); run(b, 1.12, 7.0, 1.7, 7.0, ALU); run(b, 1.7, 6.66, 1.7, 7.0, ALU, flip=True)
    for i, f in ((0, 1), (5, -1)): p, q, r = inset(.95)[i], inset(1.12)[i], inset(1.7)[i]; k = [(p.x, 6.62, 4), (q.x, 6.62, 4), (q.x, 7.12, 4), (p.x, 7.12, 4)]; b.face(k if f > 0 else k[::-1], ALU); k = [(q.x, 6.63, 4), (r.x, 6.66, 4), (r.x, 7, 4), (q.x, 7, 4)]; b.face(k if f > 0 else k[::-1], ALU)
    def tube(p, q, h):                                     # only the three sides one can see
        d = (q - p).normalized(); e = d.cross(V((0, 1, 0))) * h / 2; y = V((0, h / 2, 0))
        for a, c in ((-e + y, -e - y), (-e - y, e - y), (e - y, e + y)): F = [p + a, p + c, q + c, q + a]; f = (F[1] - F[0]).cross(F[2] - F[0]).dot(a + c) > 0; t.face(F if f else F[::-1], WHITE)
    T = inset(1.42)
    for i, (f0, f1) in ((0, (.06, .47)), (0, (.53, .94)), (1, (.15, .85)), (2, (.05, .47)), (2, (.53, .95)), (3, (.15, .85)), (4, (.06, .47)), (4, (.53, .94))):
        p, q = T[i].lerp(T[i + 1], f0), T[i].lerp(T[i + 1], f1); p.y = q.y = 6.52; tube(p, q, .11)
        for e in [e for e, f in ((p, f0), (q, f1)) if abs(f - .5) > .1]: d = (q - p).normalized() * (.03 if e is p else -.03); b.box((e.x - .11, 6.41, e.z - .11), (e.x + .11, 6.62, e.z + .11), (210, 212, 214), '+y')
    I = inset(.34)                                       # the light strip inside the top front edge of the glass
    for i in (2,): p, q = I[i].lerp(I[i + 1], .02), I[i].lerp(I[i + 1], .98); p.y = q.y = 2.93; tube(p, q, .05)
    for i in (0, 1, 3, 4): p, q = I[i].lerp(I[i + 1], .04), I[i].lerp(I[i + 1], .96); p.y = q.y = 2.93; tube(p, q, .05)
    for x, z, l in ((-3.9, -3.0, (0, -.1)), (3.9, -3.0, (0, -.1)), (-1.0, -3.0, (-.1, -.1)), (1.0, -3.0, (.1, -.1)), (-5.1, -1.6, (-.15, -.1)), (5.1, -1.6, (.15, -.1)), (-5.22, 1.6, (-.15, 0)), (5.22, 1.6, (.15, 0))): lamp(b, x, 6.63, z, l)
    # necklaces hung from the frame, front left and right and at the sides
    def strand(x, z, L, i, ax=(1, 0)):                     # one necklace: down on both sides, meeting in a small stone
        x0, y0, x1, y1 = reg('beads'); w = (x1 - x0) / 8; r = V((ax[0], 0, ax[1])); n = r.cross(V((0, 1, 0))); c = V((x, 0, z)); h = .055
        for k in (-1, 1):
            P = [c + r * k * .09 + V((0, 6.6, 0)), c + r * k * .11 + V((0, 6.6 - L * .72, 0)), c + r * k * .058 + V((0, 6.6 - L, 0))]; f = [0, .72, 1]
            for j in (0, 1):
                v0, v1 = y0 + (y1 - y0) * f[j] * L / 2.0, y0 + (y1 - y0) * f[j + 1] * L / 2.0; u0, u1 = x0 + w * i, x0 + w * (i + 1); O_ = [n * h, r * h - n * h * .6, r * -h - n * h * .6]
                for q in range(3):
                    a, e = O_[q], O_[(q + 1) % 3]; F = [P[j + 1] + a, P[j + 1] + e, P[j] + e, P[j] + a]; N = [a, e, e, a]; o = (F[1] - F[0]).cross(F[3] - F[0]).dot(a + e) > 0; U = [(u0, v1), (u1, v1), (u1, v0), (u0, v0)]
                    b.face(F if o else F[::-1], WHITE, N if o else N[::-1], uv=U if o else U[::-1])
        c = c + V((0, 6.56 - L, 0)); b.solid([[c + r * .08 * p + V((0, .06, 0)), c + n * .05 * q, c + V((0, -.1, 0))] for p in (-1, 1) for q in (-1, 1)] + [[c + r * .08 * p + V((0, .06, 0)), c + n * .05 * q, c + V((0, .08, 0))] for p in (-1, 1) for q in (-1, 1)], c, GEMC[(i * 3) % 7])
    for k, (x, L, i) in enumerate(((-3.2, 1.7, 0), (-2.85, 1.45, 3), (-2.5, 1.75, 1), (-2.15, 1.35, 6), (2.0, 1.5, 2), (2.35, 1.8, 7), (2.7, 1.4, 4), (3.05, 1.65, 5), (3.4, 1.5, 3))): strand(x, -2.86, L, i)
    for x, s_ in ((-5.12, 1), (5.12, -1)):
        for k, (z, L, i) in enumerate(((-.45, 1.5, 5), (0, 1.7, 1), (.45, 1.4, 3))): strand(x, z, L, i, (0, 1))
    # the side counters are always full: trays and stands
    for sx in (-1, 1):
        for k, nme in enumerate(('trayB', 'trayD', 'trayC', 'trayA') if sx < 0 else ('trayA', 'trayC', 'trayB', 'trayD')): tray(b, (sx * 5.42, 3.05 - k * 1.42), -90 * sx, 1.3, 1.02, nme)
        tray(b, (sx * 4.72, -2.44), -45 * sx, 1.35, .95, 'trayD' if sx < 0 else 'trayA')
        bust(b, (sx * 4.72, 3.075, 2.7), -90 * sx, .92, (26, 25, 28), GEMC[1 if sx < 0 else 2]); bust(b, (sx * 4.95, 3.075, -.4), -80 * sx, .8, (238, 236, 230), GEMC[2 if sx < 0 else 0])
    # a roll of bracelets, left counter
    b.cyl((-5.15, 3.36, .55), (-5.15, 3.36, 1.75), .15, 6, (40, 40, 44), '-+'); b.box((-5.3, 3.075, .7), (-5.0, 3.2, 1.6), DARK, '-y')
    x0, y0, x1, y1 = reg('bracelets')
    for i in range(8):
        a0, a1 = 2 * math.pi * i / 8, 2 * math.pi * (i + 1) / 8; q = lambda a, z: V((-5.15 + math.cos(a) * .22, 3.36 + math.sin(a) * .22, z)); n = [V((math.cos(a), math.sin(a), 0)) for a in (a0, a1)]
        b.face([q(a1, .7), q(a0, .7), q(a0, 1.6), q(a1, 1.6)][::-1], WHITE, [n[1], n[0], n[0], n[1]][::-1], uv=[(x0, y0 + (y1 - y0) * (i + 1) / 8), (x0, y0 + (y1 - y0) * i / 8), (x1, y0 + (y1 - y0) * i / 8), (x1, y0 + (y1 - y0) * (i + 1) / 8)][::-1])
    b.lathe((5.2, 3.075, 1.5), [(.0, 0), (.12, 0), (.2, .18), (.13, .36), (.16, .42)], 8, (196, 150, 76))           # a vase with leaves, right counter
    for i in range(9): a = i * 2.4; r = .1 + .03 * (i % 3); c = V((5.2, 3.45, 1.5)); e = V((math.cos(a), 0, math.sin(a))); up = V((0, .62 + .1 * (i % 3), 0)); w = V((-e.z, 0, e.x)) * .07; q = [c, c + e * .2 + up * .55 + w, c + e * .42 + up, c + e * .2 + up * .55 - w]; b.face(q, (90, 158, 62)); b.face(q[::-1], (76, 140, 54))
    # the sign board (its front with the name is laid by the room: Signs)
    b.box((-2.25, 6.72, -3.3), (2.25, 8.0, -3.12), ALU, '-z')
    for x in (-1.9, 1.9): b.box((x - .05, 6.86, -3.12), (x + .05, 6.96, -3.05), ALU, '-z+z')
    return b, s, g, t, stones('A'), stones('B')


def ringbox(m, x, z, c, k):
    """a white wedge with one ring"""
    b, t = 2.055, .26; w = .16; m.solid([[(x - w, b, z - .2), (x + w, b, z - .2), (x + w, b + .1, z - .2), (x - w, b + .1, z - .2)], [(x - w, b + .1, z - .2), (x + w, b + .1, z - .2), (x + w, b + t, z + .15), (x - w, b + t, z + .15)], [(x - w, b, z - .2), (x - w, b + .1, z - .2), (x - w, b + t, z + .15), (x - w, b, z + .15)], [(x + w, b, z - .2), (x + w, b + .1, z - .2), (x + w, b + t, z + .15), (x + w, b, z + .15)]], (x, b + .08, z), (244, 244, 242))
    y = b + .24; g = (214, 172, 84) if k % 3 else (206, 212, 220); m.bar((x - .06, y - .03, z - .03), (x + .06, y - .03, z - .03), .03, .05, g); q = V((x, y + .13, z - .06)); r = [q + V((.075 * math.cos(a), -.05, .075 * math.sin(a))) for a in (0, 1.57, 3.14, 4.71)]; lo = q + V((0, -.12, 0))
    m.solid([[r[i], r[(i + 1) % 4], q] for i in range(4)] + [[r[i], r[(i + 1) % 4], lo] for i in range(4)], q + V((0, -.05, 0)), [mul(c, f) for f in (1.25, .9, 1.05, 1.4, .7, .6, .8, .9)])


def stones(kind):
    """what lies in the front counter and is taken: A = trays and a row of rings, B = necklaces on stands"""
    m = M('Stones' + kind)
    if kind == 'A':
        for k, n in enumerate(('trayA', 'trayD', 'trayB', 'trayC', 'trayA')): tray(m, (-3.44 + k * 1.72, -2.92), 0, 1.58, 1.0, n, .3)
        for k in range(18):
            x = -4.05 + k * .4765
            if abs(x) > .2: ringbox(m, x, -3.62, GEMC[(k * 3) % 7], k)
        for x, c in ((-4.0, 2), (4.0, 1)): bust(m, (x, 2.36, -2.55), 0, .56, (240, 238, 232), GEMC[c])
    else:
        for k in range(8): x = -3.85 + k * 1.1; bust(m, (x, 2.055, -3.2 + (.18 if k % 2 else -.05)), rnd.uniform(-9, 9), .86, (240, 238, 232) if k % 3 else (28, 27, 30), GEMC[(k * 2 + 1) % 7])
        for x, n in ((-2.9, 'trayC'), (0, 'trayB'), (2.9, 'trayD')): tray(m, (x, -2.6), 0, 1.9, .5, n, .2)
        for k in range(12):
            x = -3.9 + k * .71
            if abs(x) > .2: ringbox(m, x, -3.62, GEMC[(k * 5 + 1) % 7], k)
    return m


def column(h=12.):
    """square cream column, 1 m, with red-brown wood trims (photo Oct 2019; the same trims show through the door in the photo of Jul 2024)"""
    m = M('Column'); a = 1.5; w = .34; T = (120, 70, 49)
    for k in range(4):
        old = m.M; m.M = Matrix.Rotation(math.pi / 2 * k, 4, 'Y'); f = -a
        m.tiled((a - .06, 0.42, f + .06), (-1, 0, 0), (0, 1, 0), 2 * a - .12, 1.1, 'plaster', 2.8, 3., (246, 240, 218)); m.tiled((a - w, 1.86, f + .1), (-1, 0, 0), (0, 1, 0), 2 * (a - w), 8.5, 'plaster', 2.32, 2.83, (248, 242, 222)); m.tiled((a - .06, 10.7, f + .06), (-1, 0, 0), (0, 1, 0), 2 * a - .12, .85, 'plaster', 2.8, 3., (246, 240, 218))
        m.reg = 'wood'; m.px = 40
        def fr(x0, x1, y0, y1): m.box((x0, y0, f), (x1, y1, f + .16), T, '+z')
        fr(-a, -a + w, 1.52, 10.7); m.box((a - w, 1.52, f), (a - .16, 10.7, f + .16), T, '+z+x'); fr(-a + w, a - w, 1.52, 1.86); fr(-a + w, a - w, 10.36, 10.7)
        m.face([(a + .06, 0, f - .06), (-a - .06, 0, f - .06), (-a - .06, .42, f - .06), (a + .06, .42, f - .06)], T); m.face([(a + .06, .42, f - .06), (-a - .06, .42, f - .06), (-a + .06, .48, f + .06), (a - .06, .48, f + .06)], mul(T, 1.15))
        for y0, y1, d in ((11.55, 11.78, .08), (11.78, h, .3)): m.face([(a + d, y0, f - d), (-a - d, y0, f - d), (-a - d, y1, f - d), (a + d, y1, f - d)], T); m.face([(a - .06, y0, f + .06), (-a + .06, y0, f + .06), (-a - d, y0, f - d), (a + d, y0, f - d)], mul(T, .8))
        m.reg = None; m.M = old
    return m


def mosaic(h=13.2):
    """round lobby column in pale green mosaic on a carved red-brown foot (photo Jul 2024)"""
    m = M('MosaicColumn'); m.drum((0, 0, 0), 1.3, 1.3, .92, h, 20, 'mosaic', 5, WHITE, rows=6)
    m.drum((0, 0, 0), 1.72, 1.66, 0, .5, 20, 'carve', 5, (232, 200, 190)); m.drum((0, 0, 0), 1.66, 1.5, .5, .62, 20, 'carve', 5, (150, 110, 100), (0, 0, 1, .1)); m.drum((0, 0, 0), 1.5, 1.38, .62, .92, 20, 'carve', 5, (232, 200, 190), (0, .2, 1, .8)); m.drum((0, 0, 0), 1.38, 1.3, .92, .94, 20, 'carve', 5, (150, 110, 100), (0, 0, 1, .1)); return m


def stool():
    """round visitor stool: pink seat, black legs and foot ring (photo Jul 2024)"""
    m = M('Stool'); K = (30, 30, 34); m.lathe((0, 0, 0), [(0, 1.98), (.56, 1.98), (.64, 2.06), (.62, 2.2), (.45, 2.26), (0, 2.27)], 10, [(60, 24, 40)] + [(178, 46, 104)] * 4); m.cyl((0, .55, 0), (0, 1.98, 0), .09, 6, K)
    for i in range(4): a = math.pi / 4 + i * math.pi / 2; c, s = math.cos(a), math.sin(a); m.cyl((c * .66, 0, s * .66), (c * .62, .5, s * .62), .045, 5, K); m.cyl((c * .62, .5, s * .62), (c * .06, .72, s * .06), .045, 5, K)
    m.ring((0, .5, 0), (0, 1, 0), .62, .04, 10, 3, K); return m


POST = [(.31, .07), (.17, .22), (.1, .3), (.14, .62), (.085, .8), (.085, 1.36), (.145, 1.5), (.085, 1.64), (.085, 2.3), (.14, 2.44), (.09, 2.56), (.125, 2.66), (0, 2.92)]
def post(m, x, z): m.lathe((x, 0, z), [(.31, 0)] + POST, 6, [mul(REDW, .75)] * 2 + [REDW, mul(REDW, 1.15)] * 5 + [REDW])
def chain(m, a, b, y=2.42, sag=.75, n=8):
    a, b = V((a[0], y, a[1])), V((b[0], y, b[1])); d = (b - a).normalized() * .1; a, b = a + d, b - d; P = [a.lerp(b, i / n) - V((0, sag * 4 * (i / n) * (1 - i / n), 0)) for i in range(n + 1)]
    for i, (p, q) in enumerate(zip(P, P[1:])): m.bar(p, q, .085 if i % 2 else .03, .03 if i % 2 else .085, (188, 186, 176))
def ropes(P, closed=False):
    m = M('Ropes')
    for p in P: post(m, *p)
    for a, b in zip(P, P[1:] + (P[:1] if closed else [])): 
        if (V(a) - V(b)).length < 4.6: chain(m, a, b)
    return m


def statue():
    """bronze lady with a bowl at each side of the mural (photo Jul 2024)"""
    m = M('Statue'); C = (80, 52, 38); n = 10
    def loft(R, c=C):
        P = [[V((x + math.cos(2 * math.pi * i / n) * a, y, z + math.sin(2 * math.pi * i / n) * b)) for i in range(n)] for y, x, z, a, b in R]
        for k in range(len(R) - 1):
            for i in range(n):
                j = (i + 1) % n; q = [P[k][j], P[k][i], P[k + 1][i], P[k + 1][j]]; N = []
                for kk, ii in ((k, j), (k, i), (k + 1, i), (k + 1, j)):
                    u = P[kk][(ii + 1) % n] - P[kk][ii - 1]; v = P[min(kk + 1, len(R) - 1)][ii] - P[max(kk - 1, 0)][ii]; N.append(v.cross(u).normalized())
                m.face(q, c, N)
        m.face(P[-1][::-1], c)
    m.lathe((0, 0, 0), [(.85, 0), (.85, .22), (.74, .32), (0, .33)], 14, mul(C, .8))
    loft([(.32, .02, 0, .56, .40), (.5, .02, 0, .44, .34), (1.3, .0, 0, .36, .30), (2.2, -.03, .02, .42, .33), (2.75, -.05, .02, .45, .33), (3.15, -.02, .0, .36, .25), (3.4, 0, 0, .30, .21), (3.75, .01, -.03, .36, .25), (4.1, .02, 0, .41, .22), (4.32, .03, .02, .30, .16), (4.42, .03, .02, .12, .11), (4.62, .03, .0, .10, .10)])
    loft([(4.55, .03, -.03, .08, .1), (4.66, .03, -.04, .17, .19), (4.84, .03, -.02, .21, .23), (5.02, .03, .0, .19, .21), (5.14, .03, .04, .1, .12), (5.2, .03, .06, .13, .13), (5.36, .03, .07, .12, .12), (5.44, .03, .07, .04, .04)])
    for s in (-1, 1):
        a, b, c = V((.02 + s * .40, 4.15, 0)), V((.02 + s * .56, 3.42, -.08)), V((.02 + s * .2, 3.36, -.56)); m.cyl(a, b, .115, 6, C, r1=.09); m.cyl(b, c, .09, 6, C, '+', r1=.06); m.lathe(b - V((0, .09, 0)), [(0, 0), (.09, .09), (0, .18)], 6, C)
        m.solid([[(s * .1, 3.38, -.3), (s * .5, 2.5, -.36), (s * .62, 2.45, -.1), (s * .42, 3.35, 0)], [(s * .42, 3.35, 0), (s * .62, 2.45, -.1), (s * .5, 2.4, .2), (s * .36, 3.3, .12)], [(s * .1, 3.38, -.3), (s * .42, 3.35, 0), (s * .36, 3.3, .12)], [(s * .5, 2.5, -.36), (s * .62, 2.45, -.1), (s * .5, 2.4, .2)], [(s * .1, 3.38, -.3), (s * .5, 2.5, -.36), (s * .5, 2.4, .2), (s * .36, 3.3, .12)]], (s * .4, 2.9, -.1), mul(C, .92))      # the shawl
    m.lathe((.02, 3.28, -.62), [(0, 0), (.12, 0), (.1, .08), (.3, .22), (.34, .34), (.28, .34), (0, .26)], 10, mul(C, 1.25)); return m


def tree():
    """potted tree with gems for flowers: a glazed jar on a stand (photo Jul 2024)"""
    m = M('Tree'); J = (172, 116, 48); m.lathe((0, 0, 0), [(.62, 0), (.62, .1), (.5, .2), (.46, .75), (.56, .95), (.42, .98), (.62, 1.12), (.9, 1.5), (.93, 1.8), (.78, 2.05), (.86, 2.14), (.8, 2.16), (.72, 2.02), (0, 2.02)], 14, [J, mul(J, .8), mul(J, .55), J, mul(J, .5), J, mul(J, .75), mul(J, 1.1), J, mul(J, 1.2), J, mul(J, .5), (206, 204, 196)])
    for a, b, r in (((0, 2.0, 0), (.08, 3.5, .03), .1), ((.08, 3.4, .03), (-.5, 4.6, .1), .06), ((.08, 3.4, .03), (.6, 4.7, -.1), .06), ((.05, 3.2, .0), (.0, 4.8, .45), .05)): m.cyl(a, b, r, 6, (96, 72, 54), r1=r * .7)
    g = random.Random(5); m.reg = 'blossom'; m.px = 40       # the crown: loose clumps of leaves and small flowers, twigs showing between them
    CL = ((.05, 5.35, 0, .95), (-.62, 4.75, .1, .74), (.68, 4.85, -.12, .74), (.05, 4.7, .62, .7), (.02, 4.75, -.62, .68), (-.4, 5.85, -.15, .62), (.45, 5.9, .15, .6))
    for x, y, z, R_ in CL:
        c = V((x, y, z)); N, K = 7, 5; sd = V((x * 5, y * 3, z * 7))
        def p(i, k): t = math.pi * k / K; a = 2 * math.pi * (i % N) / N + k * .4; d = V((math.sin(t) * math.cos(a), math.cos(t), math.sin(t) * math.sin(a))); e = 1 + .34 * noise.noise(d * 2.4 + sd); return c + V((d.x * R_, d.y * R_ * .86, d.z * R_)) * e, d
        for k in range(K):
            for i in range(N):
                q = [p(i, k), p(i + 1, k), p(i + 1, k + 1), p(i, k + 1)]; q = q[1:] if k == 0 else q[:3] if k == K - 1 else q; m.face([v for v, _ in q], (240, 232, 216), [d for _, d in q])
    m.reg = None
    n = i = 0
    while n < 46:                                          # single flowers and leaves, each lying on the skin of a clump
        x, y, z, R_ = CL[i % 7]; q = g.uniform(-.8, 1); a = i * 2.4; i += 1; d = V((math.sqrt(1 - q * q) * math.cos(a), q, math.sqrt(1 - q * q) * math.sin(a))); o = V((x, y, z)) + V((d.x * R_, d.y * R_ * .86, d.z * R_)) * (1 + .34 * noise.noise(d * 2.4 + V((x * 5, y * 3, z * 7)))) * .94 + d * .02
        if any((o - V(c[:3])).length < c[3] * .95 for c in CL if c[:3] != (x, y, z)): continue
        n += 1; u = d.orthogonal().normalized(); w = d.cross(u); t = g.random() * 6.3; u, w = u * math.cos(t) + w * math.sin(t), w * math.cos(t) - u * math.sin(t); r = g.uniform(.09, .15)
        col = g.choice([(222, 140, 112), (232, 176, 146), (206, 116, 96), (112, 128, 66), (92, 110, 54)]); m.face([o + (u * math.cos(k * 1.2566) + w * math.sin(k * 1.2566)) * r for k in range(5)], col, [d] * 5)
    m.reg = None; return m


def gem():
    """the Legends Heart: a round brilliant cut (made up for the game)"""
    m = M('HeartGem', 'glow'); n = 8; R = [(1.0, 0, 0), (.62, .3, .5), (.40, .34, 0)]; c = (255, 120, 180); P = [[V((math.cos(2 * math.pi * (i + o) / n) * r, y, math.sin(2 * math.pi * (i + o) / n) * r)) for i in range(n)] for r, y, o in R]; lo = V((0, -.95, 0)); f = [1, .82, .94, .7, .88, 1, .76, .9]
    for i in range(n):
        j = (i + 1) % n; A, B, D = P; m.solid([[A[i], A[j], B[i]], [A[j], B[i], B[j]], [B[i], B[j], D[j]], [B[i], D[i], D[j]], [A[i], A[j], lo]], (0, -.1, 0), [mul(c, f[i]), mul(c, f[(i + 3) % 8]), mul(c, 1.0), mul(c, f[(i + 5) % 8]), mul(c, f[(i + 2) % 8] * .8)])
    m.face(P[2][::-1], (255, 190, 220)); return m

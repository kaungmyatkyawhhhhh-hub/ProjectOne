"""Yard things of the big prison (sheet/outside_sheet.jpg): chinlone court, football pitch, washing lines, the brick bench round the rain tree,
workout corner, benches under a tin shade, water pots, hand pump. The ground and the tree itself are not here. Y 0 = the yard's ground.
Washing lines run along Z, so the cloths stand across the light of the towers at both sides. Solid boxes with cloth=True hide you from a lamp."""
from base import *
import base, plan
GROUP = 'PrisonYard'
R = random.Random(27)
TEAL, TEALD, RUST = (44, 104, 104), (32, 76, 80), (146, 84, 50)
CLAY, CLAYD, CHALK, GROUND = (176, 92, 60), (122, 62, 44), (232, 228, 214), (186, 158, 116)
SAND, SANDL, SANDD = (212, 184, 138), (226, 202, 160), (192, 162, 116)
BRICKC, BRICKP, CEM, CEMD, SEAT, BAMB = (170, 80, 58), (234, 228, 214), (168, 164, 154), (140, 136, 128), (192, 184, 166), (190, 158, 96)
THIN = ('Wire', 'Lines')
def solid(n, lo, hi, **f): base.solid(n, lo, hi, thing=True, **f)       # thing = never drawn, also when it is high (make_place.py)


LOOKS = dict(Steel=(.5, .1), Roof=(.55, .1), Cloth=(.9, 0), YardSand=(.95, 0))


def smooth(m, pts, nrms, col, cols=None):
    """A four-sided piece with rounded shading, turned to where its corner directions look."""
    p = [V(x) for x in pts]
    if (p[2] - p[0]).cross(p[3] - p[1]).dot(sum((V(n) for n in nrms), V((0, 0, 0)))) < 0: p, nrms, cols = p[::-1], nrms[::-1], cols and cols[::-1]
    m.face(p, col, nrms, cols)


def stain(m, n0, fn):
    """Corner colours changed by place, from piece n0 on: rust, damp, dust."""
    for t in m.T[n0:]: t[2][:] = [fn(p, c) for p, c in zip(t[0], t[2])]


def rusty(amount, foot=1.2, y0=0.):
    def f(p, c):
        k = amount * max(0, noise.noise(p * .9) + .15) + .55 * math.exp(-max(p.y - y0, 0) / foot) * amount * 1.6
        return mix(c, RUST, min(.8, k))
    return f


def ballish(m, p, r, n, k, col, sq=1.):
    pr = [(r * math.sin(math.pi * i / k), -r * sq * math.cos(math.pi * i / k)) for i in range(k + 1)]; pr[0] = (0, pr[0][1]); pr[-1] = (0, pr[-1][1])
    m.lathe(p, pr, n, col, sharp=80)


def tube(m, pts, r, n, col, side, caps=''):
    """A bent pipe or rope in one piece (the rings are shared, so nothing overlaps at a bend). side: a direction square to the bends."""
    P = [V(p) for p in pts]; u = V(side).normalized(); rings = []
    for i, p in enumerate(P):
        d = ((P[i + 1] - p).normalized() if i + 1 < len(P) else V((0, 0, 0))) + ((p - P[i - 1]).normalized() if i else V((0, 0, 0))); w = d.normalized().cross(u).normalized()
        rings.append([(p + (u * math.cos(t) + w * math.sin(t)) * r, u * math.cos(t) + w * math.sin(t)) for t in [2 * math.pi * k / n + .4 for k in range(n)]])
    for a, b in zip(rings, rings[1:]):
        for k in range(n): j = (k + 1) % n; smooth(m, [a[k][0], a[j][0], b[j][0], b[k][0]], [a[k][1], a[j][1], b[j][1], b[k][1]], col)
    for c, ring, d in (('-', rings[0], P[0] - P[1]), ('+', rings[-1], P[-1] - P[-2])):
        if c in caps: quad(m, [q for q, _ in ring], d, col)


# ---- chinlone court
def court():
    (cx, cz), r = plan.COURT['at'], plan.COURT['r']; S = ME('YardSand', 'floor'); n = 24; rr = [0, 2.4, 4.6, 6.8, 8.9, 10.9, 12.75]
    at = lambda i, q, y: V((cx + q * math.cos(2 * math.pi * i / n), y, cz + q * math.sin(2 * math.pi * i / n)))
    for j, (a, b) in enumerate(zip(rr, rr[1:])):                          # broom strokes: every ring runs from dark to light
        for i in range(n):
            ka, kb = [1 + .035 * math.sin(2 * math.pi * 5 * t / n + j * 2.1) for t in (i, i + 1)]; c0, c1 = mix(SAND, SANDD, .7), SANDL; ca, ca2, cb, cb2 = mul(c0, ka), mul(c0, kb), mul(c1, ka), mul(c1, kb); ya, yb = .14, .14 if j < 5 else .1
            q = [at(i, a, ya), at(i + 1, a, ya), at(i + 1, b, yb), at(i, b, yb)]; q, c = (q, [ca, ca2, cb2, cb]) if a else (q[1:], [c0, cb2, cb])
            quad(S, q, UP, SAND, c)
    B = ME('Brick', 'kerb'); k = 62                                       # bricks standing on a corner, half in the ground
    for i in range(k):
        if i in (19, 48): continue                                        # two are gone
        a = 2 * math.pi * i / k; h = R.uniform(.56, .74); w = .6; put_at(B, (cx + r * math.cos(a), 0, cz + r * math.sin(a)), -math.degrees(a) + R.uniform(-4, 4))
        c = mul(BRICKP if i % 2 else BRICKC, R.uniform(.92, 1.04)); d = mix(c, BRICKC, .45 if i % 2 else 0); o = R.uniform(-.06, .06)
        for s in (-1, 1):
            quad(B, [(-.4, 0, s * w), (.4, 0, s * w), (.4, h, o), (-.4, h, o)], (0, 1, s), c, [d, d, c, c]); quad(B, [(s * .4, 0, -w), (s * .4, 0, w), (s * .4, h, o)], (s, 0, 0), c, [d, d, c])
    home(B)
    L = ME('Lines', 'line')                                               # the little middle ring, worn
    for i in range(20):
        if i in (4, 11, 12): continue
        a, b = [2 * math.pi * x / 20 for x in (i + .04, i + .96)]; p = lambda t, q: (cx + q * math.cos(t), .195, cz + q * math.sin(t)); quad(L, [p(a, 3.), p(b, 3.), p(b, 3.34), p(a, 3.34)], UP, mix(CHALK, SAND, R.uniform(.05, .45)))
    rattan((cx + 4.2, .14 + .62, cz - 3.4))


def rattan(c):
    """The chinlone ball: six woven bands (12 five-sided holes, 20 crossings of three), each over one and under the next, round a dark middle."""
    m = ME('Ball', 'ball'); c = V(c); g = (1 + 5 ** .5) / 2; r = .62; W = [V(q).normalized() for q in ((0, 1, g), (0, 1, -g), (1, g, 0), (1, -g, 0), (g, 0, 1), (-g, 0, 1))]
    runs = []
    for i, a in enumerate(W):
        u = a.orthogonal().normalized(); w = a.cross(u); P = []
        for j, b in enumerate(W):
            if i != j:
                for s in (1, -1): d = a.cross(b).normalized() * s; P.append((math.atan2(d.dot(w), d.dot(u)), frozenset((i, j)), tuple(round(x, 3) + 0. for x in d)))
        runs.append((a, u, w, sorted(P)))
    for bits in range(64):                                                # which band is over: turn by turn on every band
        over = {}; ok = True
        for i, (_, _, _, P) in enumerate(runs):
            for k, (_, _, d) in enumerate(P):
                o = (k + (bits >> i)) % 2
                if d in over and over[d] == o: ok = False
                over.setdefault(d, o)
        if ok: break
    print('BALL weave', ok)
    for i, (a, u, w, P) in enumerate(runs):
        S = []
        for k, (t, _, _) in enumerate(P):
            t2 = P[(k + 1) % 10][0] + (2 * math.pi if k == 9 else 0); S += [(t, r + (.03 if (k + (bits >> i)) % 2 else -.03)), ((t + t2) / 2, r)]
        for (t0, r0), (t1, r1) in zip(S, S[1:] + [(S[0][0] + 2 * math.pi, S[0][1])]):
            d0, d1 = u * math.cos(t0) + w * math.sin(t0), u * math.cos(t1) + w * math.sin(t1)
            col = ((232, 186, 108), (214, 164, 88), (240, 200, 128))[i % 3]; e = lambda d, q, s: c + (d * q + a * .15 * s).normalized() * q; smooth(m, [e(d0, r0, -1), e(d1, r1, -1), e(d1, r1, 1), e(d0, r0, 1)], [(d0 - a * .25), (d1 - a * .25), (d1 + a * .25), (d0 + a * .25)], col, [mul(col, k * (.78 if q < r else 1.06 if q > r else .96)) for q, k in ((r0, .84), (r1, .84), (r1, 1), (r0, 1))])
    ballish(m, c, .565, 8, 5, (158, 108, 62)); MARK['Ball'] = dict(p=[round(x, 2) for x in c], look=None)


# ---- football pitch
def chalk(m, a, b, w=.5, y=.09, wear=.3, skip=()):
    a, b = V((a[0], y, a[1])), V((b[0], y, b[1])); L = (b - a).length; d = (b - a) / L; s = V((-d.z, 0, d.x)); t = 0.
    while t < L - .05:
        e = min(L, t + R.uniform(3.4, 7.5)); e = L if L - e < 1.2 else e; g = R.uniform(.25, .9) if R.random() < wear and e < L else 0.
        if not any(q0 < e and t < q1 for q0, q1 in skip):
            k = [w / 2 * R.uniform(.7, 1.05) for _ in range(4)]; c = [mix(CHALK, GROUND, R.uniform(.05, .5)) for _ in range(4)]; quad(m, [a + d * t - s * k[0], a + d * (e - g) - s * k[1], a + d * (e - g) + s * k[2], a + d * t + s * k[3]], UP, CHALK, c)
        t = e


def pitch():
    x0, x1, z0, z1 = plan.PITCH; L = ME('Lines', 'line'); mz, mx = (z0 + z1) / 2, (x0 + x1) / 2; h = .28
    for z in (z0, z1): chalk(L, (x0 - h, z), (x1 + h, z))
    for x in (x0, x1): chalk(L, (x, z0 + h), (x, z1 - h))
    chalk(L, (mx, z0 + h), (mx, mz - 7.35)); chalk(L, (mx, mz - 6.65), (mx, mz - .9)); chalk(L, (mx, mz + .9), (mx, mz + 6.65)); chalk(L, (mx, mz + 7.35), (mx, z1 - h))
    for i in range(22):
        if i in (6, 13): continue
        a, b = [2 * math.pi * q / 22 for q in (i + .02, i + .97)]; p = lambda t, q: (mx + q * math.cos(t), .09, mz + q * math.sin(t)); quad(L, [p(a, 6.75), p(b, 6.75), p(b, 7.25), p(a, 7.25)], UP, mix(CHALK, GROUND, R.uniform(.05, .45)))
    quad(L, [(mx + .6 * math.cos(i * math.pi / 3), .09, mz + .6 * math.sin(i * math.pi / 3)) for i in range(6)], UP, mix(CHALK, GROUND, .15))
    for x, s in ((x0, 1), (x1, -1)):
        e = x + s * 10.
        for q in (-13., 13.): chalk(L, (x + s * h, mz + q), (e + s * .25, mz + q))
        chalk(L, (e, mz - 12.7), (e, mz + 12.7)); goal(x, mz, -s)
    B = ME('Things', 'ball'); ballish(B, (mx + 12., .7, mz - 9.), .7, 8, 5, [(66, 70, 78), (232, 230, 222), (224, 222, 212), (232, 230, 222), (66, 70, 78)])


def goal(x, z, s):
    """Mouth 14 wide, 6.8 high, on the line; the net hangs to the side s (along X)."""
    S = ME('Steel', 'pipe'); N = ME('Wire', 'net'); w, h, d0, d1 = 7., 6.8, 1.4, 3.8; r = .17; c = (228, 226, 216); n0 = len(S.T)
    p = lambda a, y, b: V((x + s * a, y, z + b))
    for q in (-w, w):
        S.cyl(p(0, 0, q), p(0, h + r, q), r, 6, c, '+', [.25]); S.cyl(p(0, h - .02, q), p(d0, h - .1, q), .11, 5, c); S.cyl(p(d0, h - .1, q), p(d1, .12, q), .11, 5, c); S.cyl(p(0, .12, q), p(d1, .12, q), .11, 5, c)
        solid('GoalPost', p(-.2, 0, q - .2), p(.2, h, q + .2))
    S.cyl(p(0, h, -w + r), p(0, h, w - r), r, 6, c); S.cyl(p(d1, .12, -w), p(d1, .12, w), .11, 5, c, '-+'); S.cyl(p(d0, h - .1, -w), p(d0, h - .1, w), .09, 5, c)
    stain(S, n0, rusty(.75, .9)); solid('GoalNet', p(1.6, 0, -w), p(2.6, 5., w), glass=True); solid('GoalBar', p(-.15, h - .15, -w), p(.15, h + .15, w))
    t = (206, 208, 200); f = lambda y: d0 + (d1 - d0) * (1 - (y - .12) / (h - .22)); bag = lambda q, y: f(y) + .32 * math.sin(math.pi * (y - .1) / (h - .2)) * math.cos(math.pi * q / 2 / w)
    line = lambda *q, side=(0, 0, 1): tube(N, q, .05, 3, t, side)
    for i in range(1, 8):                                                 # down strings, with a belly
        q = -w + 2 * w * i / 8; line(p(.1, h, q), p(d0, h - .1, q), p(bag(q, 3.6), 3.6, q), p(bag(q, .15), .15, q))
    for y in (5.3, 3.95, 2.6, 1.25):
        line(*[p(bag(q, y), y, q) for q in (-w, 0, w)], side=(0, 1, 0))
        for q in (-w, w): line(p(.12, y, q), p(f(y), y, q))
    for q in (-w, w):
        for a in (1.6,): line(p(a, .12, q), p(a, min(h - .1, .12 + (h - .22) * (d1 - a) / (d1 - d0)), q), side=(1, 0, 0))


# ---- washing lines
CHECK = [((92, 58, 138), (226, 216, 236)), ((44, 98, 60), (228, 198, 92)), ((176, 48, 54), (240, 224, 214)), ((44, 84, 158), (220, 228, 240)), ((206, 116, 44), (244, 224, 190)), ((36, 96, 98), (222, 224, 200)), ((122, 34, 58), (226, 172, 176)), ((40, 60, 52), (128, 158, 112))]
PLAID = [((66, 34, 44), (188, 92, 78), (232, 200, 140)), ((36, 58, 92), (110, 146, 182), (226, 224, 206)), ((46, 74, 54), (132, 150, 84), (226, 206, 130)), ((86, 62, 44), (170, 128, 84), (236, 220, 184))]
PLAIN = [((196, 70, 92), (240, 206, 116)), ((52, 126, 132), (236, 226, 196)), ((226, 206, 166), (178, 84, 60)), ((112, 74, 142), (236, 190, 92)), ((232, 232, 224), (72, 122, 170))]


def cloth(x, z0, w, rope, yb, kind, pal, seed):
    m = ME('Cloth', 'cloth'); q = random.Random(seed); ph, p2, A, k = q.uniform(0, 6.28), q.uniform(0, 6.28), q.uniform(.22, .4), q.choice((1.5, 2, 2.5))
    if kind == 'check': U, W = [i / 6 for i in range(7)], [i / 5 for i in range(6)]; col = lambda i, j: (pal[1], mix(pal[0], pal[1], .42), pal[0])[i % 2 + j % 2]
    elif kind == 'plaid': U, W = [0, .22, .3, .68, .76, 1], [0, .24, .32, .68, .76, 1]; col = lambda i, j: (pal[0], pal[1], pal[2])[i % 2 + j % 2]
    else: U, W = [0, .25, .5, .75, 1], [0, .36, .72, .84, 1]; col = lambda i, j: mix(pal[0], pal[1], .85) if j == 2 else pal[0]
    def S(u, v, f):
        z = z0 + u * w; yt = rope(z) + .08; hem = yb + .1 * math.sin(p2 + u * 5); c = x + .22 * v + A * v ** 1.4 * math.sin(ph + u * 2.6) + .15 * (.2 + .8 * v) * math.cos(6.283 * k * u + p2)
        s = .12 * min(1, 6 * u * (1 - u)) * min(1, v * 6) * min(1, (1 - v) * 6); return V((c + f * s, yt + (hem - yt) * v, z + .12 * math.sin(3.1 * v + ph) * (u - .5)))
    def nr(u, v, f):
        e = .04; a = S(min(1, u + e), v, 0) - S(max(0, u - e), v, 0); b = S(u, min(1, v + e), 0) - S(u, max(0, v - e), 0); n = a.cross(b).normalized(); return n * f if n.x > 0 else -n * f
    for f in (1, -1):
        for i, (a, b) in enumerate(zip(U, U[1:])):
            for j, (c, d) in enumerate(zip(W, W[1:])):
                C = [(a, c), (b, c), (b, d), (a, d)]; g = col(i, j); smooth(m, [S(u, v, f) for u, v in C], [nr(u, v, f) for u, v in C], g, [mul(g, 1.03 - .1 * v + .05 * math.cos(6.283 * k * u + p2) * f) for u, v in C])
    T = ME('Things', 'peg')
    for u in (.05, .95) if kind != 'plain' else ():                       # pegs; the towels are folded over the rope
        z = z0 + u * w; y = rope(z); T.cyl((x, y - .3, z), (x, y + .3, z), .15, 3, q.choice(((222, 176, 60), (70, 130, 176), (196, 74, 62), (206, 178, 128))), '', phase=ph)
    solid('Cloth', (x - .15, yb, z0), (x + .35, rope(z0 + w / 2), z0 + w), cloth=True)


def lines():
    x0, x1, z0, z1 = plan.LINES; W, N = ME('Wood', 'post'), ME('Wire', 'rope'); a, mid, b = z0 + 1., (z0 + z1) / 2, z1 - 1.; seed = 0; H = 8.2; ck = pl = pn = 0
    counts = ((3, 3), (3, 2), (2, 3), (3, 2), (2, 3)); kinds = 'check plaid plain check plain check plaid check plain plain'.split()
    for i, (na, nb) in enumerate(counts):
        x = x0 + 2.4 + i * (x1 - x0 - 4.8) / 4
        for z, s in ((a, -1), (mid, 0), (b, 1)):
            lean = V((0, 0, 0)) if s else V((R.uniform(-.25, .25), 0, 0)); n0 = len(W.T)
            W.cyl(V((x, 0, z)) - lean, V((x, H + .5, z)) + lean * .1, .2, 5 if not s else 6, BAMB if not s else (134, 100, 70), '+', [.34, .67] if not s else [], r1=.15)
            if not s: stain(W, n0, lambda p, c: mul(c, .72) if .3 < (p.y % 2.95) < 3 else mul(c, .95))
            else:
                C = ME('Concrete', 'foot'); C.cyl((x, 0, z), (x, .3, z), .62, 5, CEM, '+', r1=.5); N.cyl((x, H + .1, z), (x, .1, z + s * 2.6), .045, 3, (214, 204, 176))
            solid('LinePost', (x - .25, 0, z - .25), (x + .25, H + .4, z + .25))
        for za, zb, n in ((a, mid, na), (mid, b, nb)):
            rope = lambda z, za=za, zb=zb: H - .5 * 4 * (z - za) / (zb - za) * (1 - (z - za) / (zb - za)); L = zb - za; w = 6.9 if n == 3 else 7.4; w = [w + R.uniform(-.35, .25) for _ in range(n)]
            free = L - .7 - sum(w); g = [free * f for f in ((.2, .27, .27, .26) if n == 3 else ((.1, .8, .1), (.75, .12, .13), (.12, .13, .75))[(i + (za > a)) % 3])]; z = za + .35; edge = [za]
            for j in range(n):
                z += g[j]; kind = kinds[seed % 10]; seed += 1
                if kind == 'check': pal = CHECK[ck % 8]; ck += 1
                elif kind == 'plaid': pal = PLAID[pl % 4]; pl += 1
                else: pal = PLAIN[pn % 5]; pn += 1
                cloth(x, z, w[j], rope, 1.5 + R.uniform(0, .18), kind, pal, seed); edge += [z + .06, z + w[j] - .06]; z += w[j]
            edge.append(zb)
            for p, q in zip(edge[::2], edge[1::2]):
                Z = [p, (p + q) / 2, q] if q - p > 5 else [p, q]; tube(N, [(x, rope(u), u) for u in Z], .055, 3, (222, 212, 184), (1, 0, 0))
    k = ME('Things', 'basket'); bx, bz = x0 + 6.2, z0 - 1.6                # a cane basket with wet washing, by the first line
    k.lathe((bx, 0, bz), [(.95, 0), (1.25, .6), (1.4, 1.1), (1.26, 1.1), (1.2, .8)], 9, [(176, 130, 76), (196, 150, 92), (160, 116, 68), (120, 84, 50)]); k.lathe((bx, .75, bz), [(1.25, 0), (.8, .42), (0, .6)], 7, [(64, 104, 168), (222, 218, 206)], sharp=80)


# ---- round bench
def bench_ring():
    cx, cz = plan.TREE; B, C = ME('Brick', 'wall'), ME('Concrete', 'seat'); n = 18
    at = lambda i, r, y: V((cx + r * math.cos(2 * math.pi * i / n), y, cz + r * math.sin(2 * math.pi * i / n)))
    dr = lambda i, s: V((math.cos(2 * math.pi * i / n) * s, 0, math.sin(2 * math.pi * i / n) * s))
    def band(m, r0, y0, r1, y1, s, col, jit=.0, up=0):
        for i in range(n): c = mul(col, 1 + R.uniform(-jit, jit)); smooth(m, [at(i, r0, y0), at(i + 1, r0, y0), at(i + 1, r1, y1), at(i, r1, y1)], [UP * up] * 4 if up else [dr(i, s), dr(i + 1, s), dr(i + 1, s), dr(i, s)], c)
    for y0, y1 in ((0, .72), (.72, 1.44)): band(B, 6.2, y0, 6.2, y1, 1, BRICKC, .1)
    band(C, 6.2, 1.44, 6.5, 1.44, 1, CONC, up=-1); band(C, 6.5, 1.44, 6.42, 1.84, 1, SEAT); band(C, 6.42, 1.84, 4.3, 1.84, 1, SEAT, .015, up=1)
    band(B, 4.3, 1.84, 4.3, 2.5, 1, BRICKC, .1); band(B, 4.3, 2.5, 3.5, 2.5, 1, mul(BRICKC, 1.12), .08, up=1); band(B, 3.5, 2.5, 3.5, 0, -1, mul(BRICKC, .8), .06)
    z = -6.2
    while z < 6.1:
        z2 = z + 1.24; q = max(abs(z), abs(z2)); q0 = min(abs(z), abs(z2)); o = math.sqrt(max(.5, 6.2 ** 2 - ((q + q0) / 2) ** 2)); i = math.sqrt(3.5 ** 2 - q ** 2) if q < 3.4 else 0
        for s in ((-1, 1) if i else (0,)): solid('TreeBench', (cx + (s * i if s else -o), 0, cz + z), (cx + (s * o if s else o), 1.84, cz + z2))
        z = z2


# ---- workout corner
def tin(m, p, ax, r, l, col, big=True):
    """A paint tin full of cement on a pipe."""
    p, ax = V(p), V(ax); n = 8 if big else 7; m.cyl(p - ax * l / 2, p + ax * l / 2, r, n, col)
    for s in (-1, 1): m.lathe(p + ax * s * l / 2, [(r, 0), (r * .86, 0), (0, -.04)] if big else [(r, 0), (0, .04)], n, [mul(col, 1.1), CEM] if big else CEM, axis=ax * s)


def workout():
    x0, x1, z0, z1, y = -384., -348., 188.6, 205., .28; C, S, T, W = ME('Concrete', 'floor'), ME('Steel', 'pipe'), ME('Things', 'gym'), ME('Wood', 'wood')
    flat('Concrete', 'floor', x0 + .15, x1 - .15, z0 + .15, z1 - .15, y, 1, CEM, step=6.); C.tag = 'pad'
    for a, b in (((x0, z0), (x1, z0)), ((x1, z0), (x1, z1)), ((x1, z1), (x0, z1)), ((x0, z1), (x0, z0))):
        i = lambda p: (p[0] + (.15 if p[0] == x0 else -.15), y, p[1] + (.15 if p[1] == z0 else -.15)); n = V(((a[1] == b[1]) * 0. + (a[0] == b[0]) * (1 if a[0] == x1 else -1), 0, (a[1] == b[1]) * (1 if a[1] == z1 else -1)))
        quad(C, [(a[0], 0, a[1]), (b[0], 0, b[1]), i(b), i(a)], n + UP * .4, CEMD)
    solid('Pad', (x0, -.5, z0), (x1, y, z1)); n0 = len(S.T)
    X = (-381.5, -375.2, -368.9); z = 192.; Hs = (8.6, 7.2)                 # two pull-up bars, one high, one lower
    for x, h in zip(X, (8.6, 8.6, 7.2)): S.cyl((x, y, z), (x, h + .25, z), .21, 6, TEAL, '+', [.25]); S.cyl((x, y, z), (x, y + .1, z), .5, 5, STEELD, '+'); solid('BarPost', (x - .25, 0, z - .25), (x + .25, h, z + .25))
    for xa, xb, h in ((X[0], X[1], 8.6), (X[1], X[2], 7.2)):
        S.cyl((xa + .19, h, z), (xb - .19, h, z), .115, 6, (186, 188, 186))
    for x in (-364.6, -362.1):                                              # dip bars
        S.cyl((x, 4.3, 190.4), (x, 4.3, 195.6), .13, 6, (182, 184, 182), '-+')
        for q in (191.2, 194.8): S.cyl((x, y, q), (x, 4.2, q), .15, 5, TEAL); S.box((x - .4, y, q - .4), (x + .4, y + .1, q + .4), STEELD, '-y')
        solid('DipBar', (x - .2, 0, 190.4), (x + .2, 4.4, 195.6))
    bx, bz = -356.6, 190.2                                                  # weight bench with its bar on two forks
    for q in (bz + .5, bz + 5.2): S.box((bx - .65, y, q - .12), (bx + .65, 1.75, q + .12), TEALD, '-y+y')
    W.plank((bx - .8, 1.75, bz), (bx + .8, 2.05, bz + 6.), 2, '+y', (138, 92, 58)); W.plank((bx - .72, 2.05, bz + .1), (bx + .72, 2.3, bz + 5.9), 2, '+y', (122, 44, 40), ch=.09)
    for s in (-1, 1): S.box((bx + s * 1.5 - .13, y, bz + .6), (bx + s * 1.5 + .13, 4.3, bz + .86), TEAL, '-y', [1.4], 1); S.box((bx + s * 1.5 - .13, 4.3, bz + .3), (bx + s * 1.5 + .13, 4.75, bz + .5), TEAL); S.box((bx + s * 1.5 - .13, 4.06, bz + .3), (bx + s * 1.5 + .13, 4.3, bz + .6), TEAL, '+z')
    solid('WeightBench', (bx - .8, 0, bz), (bx + .8, 2.3, bz + 6)); solid('WeightRack', (bx - 1.7, 0, bz + .3), (bx + 1.7, 4.8, bz + .9))
    def barbell(p, l, r, w, c, turn=0):
        p = V(p); a = V((math.cos(math.radians(turn)), 0, math.sin(math.radians(turn)))); T.cyl(p - a * l / 2, p + a * l / 2, .1, 6, STEEL, '-+'); [tin(T, p + a * s * (l / 2 - w / 2 - .35), a, r, w, c, r > .6) for s in (-1, 1)]
    barbell((bx, 4.42, bz + .58 + .12), 7.2, .82, 1.15, (58, 104, 150)); barbell((-367.5, y + .92, 201.2), 6.6, .92, .8, (186, 150, 62), 14)
    barbell((-359.4, y + .5, 201.), 2.7, .5, .66, (170, 66, 52), 52)
    stain(S, n0, rusty(.6, .8, y)); n0 = len(S.T)
    hx, hz, ht = -351.8, 197., 9.6                                          # the frame for the sand bag
    for s in (-1, 1): S.cyl((hx, y, hz + s * 2.9), (hx, ht, hz + s * 2.2), .2, 6, TEAL, '', [.25]); S.box((hx - .55, y, hz + s * 2.9 - .4), (hx + .55, y + .1, hz + s * 2.9 + .4), STEELD, '-y'); S.cyl((hx, ht - 1.7, hz + s * 2.32), (hx, ht - .1, hz + s * .9), .1, 5, TEAL); solid('BagPost', (hx - .25, 0, hz + s * 2.6 - .4), (hx + .25, ht, hz + s * 2.6 + .4))
    S.cyl((hx, ht, hz - 2.5), (hx, ht, hz + 2.5), .22, 6, TEAL, '-+'); S.ring((hx, ht - .34, hz), (1, 0, 0), .17, .05, 6, 3, STEELD); stain(S, n0, rusty(.5, .8, y))
    B = ME('PunchBag', 'bag'); hook = V((hx, ht - .5, hz)); MARK['PunchBag'] = dict(p=[round(q, 2) for q in hook], look=None); c, d, t = (150, 58, 44), (122, 46, 38), (196, 196, 190)
    prof = [(0, 0), (.62, .04), (.86, .2), (.93, .9), (.92, 1.7), (.92, 2.15), (.9, 3.1), (.86, 3.95), (.7, 4.1), (0, 4.14)]
    B.lathe((hx, hook.y - 6.1, hz), prof, 10, [d, d, c, c, t, c, c, d, d], sharp=60)
    for i in range(3): a = math.pi * 2 / 3 * i + .5; B.cyl(hook + V((math.cos(a), 0, math.sin(a))) * .07, (hx + .68 * math.cos(a), hook.y - 2.03, hz + .68 * math.sin(a)), .05, 3, (90, 92, 94))
    tx, tz = -379.2, 200.6                                                  # an old truck tyre to turn over
    T.lathe((tx, y, tz), [(1.85, 0), (2.05, .25), (2.05, .85), (1.75, 1.1), (1.05, 1.), (1.12, .1)], 11, [(52, 52, 54), (62, 61, 60), (52, 52, 54), (44, 44, 46), (30, 30, 32)]); solid('Tyre', (tx - 1.7, 0, tz - 1.7), (tx + 1.7, y + 1.1, tz + 1.7))


# ---- benches under the tin roof
def shade():
    x0, x1, zb, zf, yb, yf = -342., -298., 186.35, 193.4, 10.24, 8.74; T, W, S = ME('Roof', 'tin'), ME('Wood', 'wood'), ME('Steel', 'post'); n = 40; dx = (x1 - x0) / n
    tones = [(150, 160, 160), (164, 170, 166), (92, 136, 140), (156, 124, 100), (152, 162, 162), (98, 140, 142), (166, 168, 160), (150, 116, 92)]
    ex = [R.uniform(-.25, .3) for _ in range(8)]
    for i in range(n):
        a, b = x0 + i * dx, x0 + (i + 1) * dx; k = i // 5; c = tones[k]; ha, hb = (.13 if i % 2 else -.13), (-.13 if i % 2 else .13); l = .07 * (k % 2); e = zf + ex[k]; ye = yf - (e - zf) * .21
        q = [(a, yb + ha + l, zb), (b, yb + hb + l, zb), (b, ye + hb + l, e), (a, ye + ha + l, e)]; r = mix(c, RUST, R.uniform(.25, .6)); quad(T, q, UP, c, [c, c, r, r]); u = mul(c, .72); quad(T, q, -UP, u, [u, u, mul(r, .75), mul(r, .75)])
    n0 = len(S.T)
    for i in range(5):
        x = x0 + 1. + i * (x1 - x0 - 2.) / 4
        for z, y in ((187.1, 9.55), (192.5, 8.4)): S.cyl((x, 0, z), (x, y, z), .19, 5, TEAL, '', [.12]); solid('ShadePost', (x - .25, 0, z - .25), (x + .25, y, z + .25))
        W.prism([(9.77, 186.7), (9.42, 186.7), (8.08, 193.), (8.43, 193.)], 0, x - .13, x + .13, WOOD)
    for z, y in ((187.1, 9.69), (192.5, 8.54)): W.box((x0 + .3, y, z - .12), (x1 - .3, y + .22, z + .12), WOODL, '', [x0 + 22], 0)
    stain(S, n0, rusty(.7, .9)); solid('Shade', (x0, 9.2, zb), (x1, 9.6, zf), roof=True); C = ME('Concrete', 'leg')
    for a, b in ((x0 + 2., x0 + 21.), (x1 - 21., x1 - 2.)):
        for z in (188., 188.95): W.plank((a, 1.5, z), (b, 1.76, z + .85), 0, '+y', (156, 108, 70) if z < 188.5 else (146, 98, 62))
        for i in range(4): x = a + 1. + i * (b - a - 3.) / 3; C.box((x, 0, 188.15), (x + 1., 1.5, 189.65), CEM, '-y+y')
        solid('Bench', (a, 0, 188.), (b, 1.76, 189.8))
    K = ME('Things', 'cups')                                               # tea on the bench: pot and two cups
    K.lathe((-325.5, 1.76, 188.8), [(.3, 0), (.42, .2), (.34, .5), (0, .66)], 8, [(196, 198, 196), (206, 208, 206), (176, 178, 176)]); K.cyl((-325.15, 2., 188.8), (-324.85, 2.3, 188.8), .06, 5, (196, 198, 196), '+')
    for x in (-326.6, -324.2): K.lathe((x, 1.76, 188.9), [(.13, 0), (.19, .26), (0, .2)], 6, [(232, 230, 220), (150, 90, 50)])


# ---- water pots, pump
def pots():
    x0, x1, z0, z1 = -284.4, -274.6, 187.2, 190.; W, T, F = ME('Wood', 'stand'), ME('Things', 'cups'), ME('Roof', 'tin'); C = ME('Clay', 'pot'); wd = (120, 82, 54)
    for x in (x0 + .3, x1 - .3):
        for z, h in ((z0 + .3, 7.8), (z1 - .3, 7.)): W.box((x - .16, 0, z - .16), (x + .16, h, z + .16), wd, '-y+y', [2.2], 1)
    W.box((x0, 1.9, z0), (x1, 2.15, z1), (146, 104, 68), '', [x0 + 3.3, x1 - 3.3], 0); W.box((x0 + .46, .7, z0 + .2), (x1 - .46, .95, z0 + .4), wd, '-x+x'); W.box((x0 + .46, 5.3, z0 + .06), (x1 - .46, 5.5, z0 + .75), (146, 104, 68), '')
    for f in (1, -1):
        q = [(x0 - .5, 8.08, z0 - .4), (x1 + .5, 8.08, z0 - .4), (x1 + .5, 6.98, z1 + .7), (x0 - .5, 6.98, z1 + .7)]; c = (92, 136, 140) if f > 0 else (70, 100, 104); quad(F, q, (0, f, 0), c, [c, c, mix(c, RUST, .5), mix(c, RUST, .3)])
    for i in range(3):
        x = x0 + 1.75 + i * 3.15; z = 188.7; k = (1., .94, 1.03)[i]; c = mul(CLAY, k)
        C.lathe((x, 2.15, z), [(.5, 0), (.98, .42), (1.18, 1.), (1.04, 1.55), (.62, 1.92), (.6, 2.1), (.76, 2.24)], 11, [mix(c, CLAYD, .75), mix(c, CLAYD, .4), c, mul(c, 1.06), mul(c, .82), mul(c, 1.12)], sharp=70)
        T.lathe((x, 4.39, z), [(.84, 0), (.84, .1), (0, .24)], 9, [(150, 154, 156), (188, 192, 194)]); T.lathe((x, 4.6, z), [(.24, 0), (.2, .42), (0, .42)], 7, [((70, 120, 170), (222, 218, 206), (190, 70, 60))[i], (206, 206, 200)])
    for i in range(3): T.lathe((x0 + 1.4 + i * 1.1, 5.5, z0 + .4), [(.17, 0), (.21, .4), (0, .3)], 7, [(200, 202, 200), (96, 98, 98)])
    solid('PotStand', (x0, 0, z0), (x1, 4.4, z1)); solid('PotRoof', (x0 - .5, 7.2, z0 - .4), (x1 + .5, 7.8, z1 + .7), roof=True)


def pump():
    x, z = -267., 192.6; C, S, T = ME('Concrete', 'pad'), ME('Steel', 'pump'), ME('Things', 'bucket'); a = 3.
    C.box((x - a, 0, z - 2.6), (x + a, .22, z + 3.8), CEM, '-y+y'); flat('Concrete', 'floor', x - a, x + a, z - 2.6, z + 3.8, .22, 1, CEM, step=2.2)
    for lo, hi, sk in (((x - a, z - 2.6), (x - a + .4, z + 3.8), '-y'), ((x + a - .4, z - 2.6), (x + a, z + 3.8), '-y'), ((x - a + .4, z + 3.4), (x + a - .4, z + 3.8), '-y-x+x')): C.box((lo[0], .22, lo[1]), (hi[0], .55, hi[1]), CONCL, sk)
    G = (52, 104, 92); n0 = len(S.T); y = .22
    S.lathe((x, y, z), [(.72, 0), (.72, .16), (.36, .24), (.33, 2.5), (.52, 2.62), (.52, 3.45), (.38, 3.62), (0, 3.66)], 9, [STEELD, STEELD, G, G, mul(G, 1.1), G, G]); tube(S, [(x, y + 2.98, z + .4), (x, y + 2.86, z + 1.2), (x, y + 2.2, z + 1.5)], .21, 7, mul(G, .95), (1, 0, 0)); quad(S, [(x + .15 * math.cos(q), y + 2.27, z + 1.47 + .15 * math.sin(q)) for q in [i * math.pi / 3 for i in range(6)]], (0, -1, 0), (30, 36, 36))
    S.cyl((x, y + 3.6, z), (x, y + 4.45, z), .07, 5, STEEL); S.box((x - .14, y + 3.4, z - .95), (x + .14, y + 4.2, z - .6), G, '-y'); S.box((x - .22, y + 3.1, z - 1.02), (x + .22, y + 3.4, z - .3), G, '+z')
    P = [V((x, y + 4.42, z + .1)), V((x, y + 4.2, z - .8)), V((x, y + 3.5, z - 1.9)), V((x, y + 2.3, z - 2.35))]; tube(S, P, .12, 6, STEELD, (1, 0, 0), '-+'); stain(S, n0, rusty(.55, .8, y))
    T.lathe((x, y, z + 1.55), [(.55, 0), (.74, 1.1), (.78, 1.14), (.68, 1.14), (.62, .8), (0, .8)], 10, [(60, 118, 164), (80, 138, 180), (80, 138, 180), (44, 90, 130), (150, 186, 196)])
    solid('Pump', (x - .6, 0, z - .6), (x + .6, 4.4, z + .6)); solid('PumpPad', (x - a, -.5, z - 2.6), (x + a, .22, z + 3.8)); solid('Bucket', (x - .7, 0, z + .85), (x + .7, 1.35, z + 2.25))


def build():
    import sys, os; sys.modules['__main__'].D = os.path.dirname(os.path.abspath(__file__))   # (run.py: `from base import *` turns its D into jail_kit)
    court(); pitch(); lines(); bench_ring(); workout(); shade(); pots(); pump()


class Sun(list):
    """Only for the pictures: a plain piece of ground under the things (never in the model)."""
    def __iter__(self):
        import bpy
        me = bpy.data.meshes.new('PicGround'); me.from_pydata([(-440, -330, 0), (-180, -330, 0), (-180, -180, 0), (-440, -180, 0)], [], [(0, 1, 2, 3)]); mt = bpy.data.materials.new('PicGround'); mt.use_nodes = True
        b = next(n for n in mt.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (.44, .32, .17, 1); b.inputs['Roughness'].default_value = 1; b.inputs['Specular'].default_value = 0; me.materials.append(mt)
        bpy.context.scene.collection.objects.link(bpy.data.objects.new('PicGround', me)); return iter(())


LIGHTS = Sun(); S1 = (1500, 850)
VIEWS = [('front', (-305, 70, 120), (-305, 0, 250), 60, None, (), S1), ('back', (-305, 60, 385), (-305, 0, 245), 60, None, (), S1), ('side', (-470, 45, 245), (-330, 0, 245), 60, None, (), S1), ('threequarter', (-172, 72, 350), (-300, 0, 238), 55, None, (), S1),
         ('court', (-300, 9, 214), (-300, 0, 238), 62, None, (), S1), ('ball', (-293.2, 2.2, 231.6), (-295.8, .7, 234.6), 40, None, (), (900, 700)), ('cloth', (-249, 6.5, 243), (-222, 4, 272), 65, None, (), S1), ('row', (-228, 5, 248.5), (-228, 4.4, 290), 65, None, (), S1),
         ('goal', (-398, 6, 222), (-411, 3, 238), 60, None, (), S1), ('tree', (-275, 8, 265), (-262, 1, 280), 55, None, (), S1), ('workout', (-364, 9, 219), (-366, 3.4, 196), 70, None, (), S1), ('gym', (-349, 6, 207), (-357, 3, 194), 62, None, (), S1),
         ('shade', (-303, 5.5, 206), (-322, 4, 189), 65, None, (), S1), ('pots', (-272, 6, 203), (-275, 3.4, 189.6), 62, None, (), S1), ('pump', (-261, 5, 200), (-267, 2.4, 193), 45, None, (), (1000, 850))]

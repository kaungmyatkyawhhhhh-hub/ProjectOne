"""sule30_ring.py: the ring of shops: bays with slanting fins, hoods and balconies, gable walls, the gold crest with its birds"""
import math, random
import numpy as np
from sule30_kit import Frame, face, g, m, c, px, wall_uv, lathe, T

rng = random.Random(5)
R_SHOP, R_SLAB, R_IN = 128.4, 131.0, 107.0          # shop wall, slab edge (outer face), yard side
SB, S = 9.5, 10.35                                  # slab: under and upper side over the pavement
R_WIN, R_BACK, R_CR = 125.4, 122.7, 124.6           # balcony wall, dark gap, crest face
SHOP = lambda i, a=0., b=1., lo=0., hi=1.: px(i % 2 * 512 + 512 * a, i // 2 * 512 + 512 * (1 - hi), 512 * (b - a), 512 * (hi - lo))
DOOR = {0: (5.7, 7.7), 1: (.9, 2.9), 2: (4.1, 6.2)}  # where the picture has a door


def seg(a0, a1, r):
    """a flat piece of ring between two bearings (degrees): frame in the middle, half width at radius r"""
    h = math.radians(a1 - a0) / 2; f = Frame((a0 + a1) / 2, r0=-R_SHOP * (1 / math.cos(h) - 1)); return f, h      # pieces of different length still meet at their corners


def W(h, r): return r * math.tan(h)                  # half width of a piece at distance r from the middle, joints meet


def slant(f, k, h, r0, y0, r1, y1, n, uv):
    """a face across the piece from (r0, y0) below to (r1, y1) above"""
    f.quad(k, [(-W(h, r0), r0, y0), (W(h, r0), r0, y0), (W(h, r1), r1, y1), (-W(h, r1), r1, y1)], n, uv)


def shop(f, h, kind, w0=0., w1=1.):
    """street floor: the picture's door is cut out and set back"""
    u, r = W(h, R_SHOP), R_SHOP; X = lambda x: -u + 2 * u * ((x / 10.3) - w0) / (w1 - w0)
    d = DOOR.get(kind)
    if not d or X(d[0]) < -u or X(d[1]) > u: f.front("SHP", -u, u, r, 0, SB, SHOP(kind, w0, w1)); return
    a, b = X(d[0]), X(d[1]); pa, pb = d[0] / 10.3, d[1] / 10.3; t = 7.2 / 9.5
    f.front("SHP", -u, a, r, 0, SB, SHOP(kind, w0, pa)); f.front("SHP", b, u, r, 0, SB, SHOP(kind, pb, w1))
    f.front("SHP", a, b, r, 7.2, SB, SHOP(kind, pa, pb, t, 1)); f.front("SHP", a, b, r - 1.1, 0, 7.2, SHOP(kind, pa + .004, pb - .004, .02, t - .01))
    f.side("MSC", a, r - 1.1, r, 0, 7.2, m("concL"), True); f.side("MSC", b, r - 1.1, r, 0, 7.2, m("concL"), False)
    f.level("MSC", a, b, r - 1.1, r, 7.2, m("concL"), False)
    if kind == 1:                                    # the barred door stands open
        f.quad("CUT", [(a, r, .1), (a - .5, r + 1.5, .1), (a - .5, r + 1.5, 7.0), (a, r, 7.0)], (1, 0, 0), c("fence", 0, .2, .18, 1))


def slab(f, h):
    slant(f, "MSC", h, R_SLAB, SB, R_SLAB, S, (0, 1, 0), m("maroon", 0, 1, .2, .5))
    f.quad("MSC", [(-W(h, R_SLAB), R_SLAB, SB), (W(h, R_SLAB), R_SLAB, SB), (W(h, R_SHOP), R_SHOP, SB), (-W(h, R_SHOP), R_SHOP, SB)], (0, 0, -1), m("teal"))
    f.quad("MSC", [(-W(h, R_SLAB), R_SLAB, S), (W(h, R_SLAB), R_SLAB, S), (W(h, R_WIN - .4), R_WIN - .4, S), (-W(h, R_WIN - .4), R_WIN - .4, S)], (0, 0, 1), m("concL"))


def sign(f, u, w, i):
    """a small board hung from the slab, leaning forward, no words"""
    y0, y1, r0, r1 = 7.35, 9.15, 129.6, 130.55; q = m("sign%d" % (i % 8)); e = m("steel")
    f.quad("MSC", [(u - w, r0, y0), (u + w, r0, y0), (u + w, r1, y1), (u - w, r1, y1)], (0, 1, -.5), q)
    f.quad("MSC", [(u - w, r0 - .12, y0), (u + w, r0 - .12, y0), (u + w, r1 - .12, y1), (u - w, r1 - .12, y1)], (0, -1, .5), e)
    for x in (u - w * .8, u + w * .8): f.quad("MSC", [(x - .05, r1 - .06, y1), (x + .05, r1 - .06, y1), (x + .05, r1 - .06, SB), (x - .05, r1 - .06, SB)], (0, 1, 0), m("black"))


FIN = [(130.8, 0.), (130.8, 4.7), (124.2, 10.9), (124.2, 0.)]                # the fin seen from the side (r, y over the slab)


def fin(deg, end=0):
    f = Frame(deg); w = .58; x = rng.random()
    for sg in (1, -1):
        f.quad("WHT", [(sg * w, r, S + y) for r, y in FIN], (sg, 0, 0), [(x + (131 - r) / T, (10.9 - y) / T) for r, y in FIN])
    f.front("WHT", -w, w, 130.8, S, S + 4.7, wall_uv(1.2, 4.7, x, .2))
    f.quad("WHT", [(-w, 130.8, S + 4.7), (w, 130.8, S + 4.7), (w, 124.2, S + 10.9), (-w, 124.2, S + 10.9)], (0, 1, 1), wall_uv(1.2, 9.05, x + .3))
    f.box("MSC", -w, w, 130.0, 131.12, SB - .55, S + .02, m("rust", 0, .5, 0, .9), "flrb")


def bay(a0, a1, kind, i):
    f, h = seg(a0, a1, R_SLAB); shop(f, h, kind); slab(f, h); x = rng.random()
    slant(f, "MSC", h, R_WIN, S, R_WIN, S + 7.05, (0, 1, 0), m("win"))
    lip = W(h, 127.1)
    slant(f, "WHT", h, 127.1, S + 7.05, 127.1, S + 7.4, (0, 1, 0), wall_uv(2 * lip, .35, x, .55))
    slant(f, "WHT", h, 127.1, S + 7.4, 124.1, S + 10.2, (0, 1, 1), wall_uv(2 * lip, 4.1, x))
    f.quad("WHT", [(-lip, 127.1, S + 7.05), (lip, 127.1, S + 7.05), (W(h, R_WIN), R_WIN, S + 7.05), (-W(h, R_WIN), R_WIN, S + 7.05)], (0, 0, -1), wall_uv(2 * lip, 1.7, x, .3))
    u = W(h, 130.3) - .56
    f.front("CUT", -u, u, 130.3, S + .12, S + 3.35, c("rail"))
    f.box("MSC", -u, u, 130.0, 130.65, S + 3.35, S + 3.9, m("blue", 0, 1, .1, .5), "fktb")
    gap(f, h); clutter(f, h, i)
    for a in ((DOOR.get(kind, (5, 6))[1] / 10.3 - .5) * 10 + .95, rng.uniform(-4.4, -3)):       # plain coloured boards beside the doors, no words
        w, y0, y1 = rng.choice(((.55, 1.5, 5.6), (.7, 3.2, 5.6), (.8, 1.1, 3.0))); f.box("MSC", a - w, a + w, R_SHOP + .05, R_SHOP + .15, y0, y1, m("sign%d" % rng.randrange(8)), "frl")
    sign(f, rng.uniform(-1.6, 1.6), rng.choice([1.7, 2.0, 2.3]), i)


def rod(f, u, p, q, w):
    """a thin three-sided pole in the plane u, from (y, r) to (y, r)"""
    L = math.hypot(q[0] - p[0], q[1] - p[1]); k = ((q[1] - p[1]) / L, (q[0] - p[0]) / L); A = [(math.cos(t) * w, math.sin(t) * w) for t in (.5, 2.6, 4.7)]
    X = lambda e, c_: (u + c_[0], e[1] + c_[1] * k[1], e[0] - c_[1] * k[0])
    for a, b in zip(A, A[1:] + A[:1]): m_ = (a[0] + b[0], a[1] + b[1]); f.quad("MSC", [X(p, a), X(p, b), X(q, b), X(q, a)], (m_[0], m_[1] * k[1], -m_[1] * k[0]), m("steel"))


def ribbon(f, k, P, w, uv):
    """a cable: a narrow upright strip seen from the road"""
    for a, b in zip(P, P[1:]): f.quad(k, [a, b, (b[0], b[1], b[2] + w), (a[0], a[1], a[2] + w)], (0, 1, 0), uv)


def clutter(f, h, i):
    """cables under the slab, now and then an air conditioner on the balcony"""
    u = W(h, 130); q = rng.uniform(.25, .6); ribbon(f, "MSC", [(-u, 130.3, 9.3), (-u * .3, 130.3, 9.3 - q), (u * .4, 130.3, 9.25 - q * .8), (u, 130.3, 9.3)], .09, m("black"))
    if i % 2: ribbon(f, "MSC", [(-u, 124.75, S + 11.5), (0, 124.75, S + 11.1), (u, 124.75, S + 11.5)], .08, m("black"))
    if i % 4 == 1: f.box("MSC", u - 3.2, u - .8, 125.5, 126.6, S + .5, S + 2.2, m("steel"), "frlt"); f.front("MSC", u - 2.9, u - 1.7, 126.66, S + .7, S + 2.0, m("concD"))


def gap(f, h):
    """the shadow under the crest: ledge, pierced frieze, the crest's underside; then the roof and the yard wall"""
    f.quad("WHT", [(-W(h, 124.1), 124.1, S + 10.2), (W(h, 124.1), 124.1, S + 10.2), (W(h, R_BACK), R_BACK, S + 10.2), (-W(h, R_BACK), R_BACK, S + 10.2)], (0, 0, 1), wall_uv(9, 1.4))
    slant(f, "MSC", h, R_BACK, S + 10.2, R_BACK, S + 12.06, (0, 1, 0), m("frieze", 0, 1, .02, .98))
    f.quad("MSC", [(-W(h, 123.95), 123.95, S + 12.06), (W(h, 123.95), 123.95, S + 12.06), (W(h, R_BACK), R_BACK, S + 12.06), (-W(h, R_BACK), R_BACK, S + 12.06)], (0, 0, -1), m("concD"))
    slant(f, "MSC", h, 124.0, S + 12.4, R_IN - 1.2, S + 11.2, (0, 0, 1), m("roof"))
    slant(f, "SHP", h, R_IN, 9.2, R_IN, 18.7, (0, -1, 0), SHOP(rng.choice((3, 3, 1, 0)))); slant(f, "MSC", h, R_IN, 18.7, R_IN, S + 11.2, (0, -1, 0), m("yel", 0, .9, 0, .3))
    slant(f, "MSC", h, R_IN - 1.2, S + 10.7, R_IN - 1.2, S + 11.2, (0, -1, 0), m("maroon", 0, 1, 0, .3))
    f.quad("MSC", [(-W(h, R_IN), R_IN, S + 10.7), (W(h, R_IN), R_IN, S + 10.7), (W(h, R_IN - 1.2), R_IN - 1.2, S + 10.7), (-W(h, R_IN - 1.2), R_IN - 1.2, S + 10.7)], (0, 0, -1), m("concD"))


def crest(f, u0, u1, r, y=S + 12, skip=()):
    """a straight run of the gold crest in frame f: beads, leaf fingers with pointed heads"""
    L = u1 - u0; n = max(2, round(L / .7)); w = L / n; e = rng.randrange(8); q = L / 22.0
    f.front("GLD", u0, u1, r + .28, y, y + .85, g("bead", 0, min(1, q), 0, 1))
    f.level("GLD", u0, u1, r, r + .28, y + .85, g("plain"), True); f.level("GLD", u0, u1, r - .6, r + .28, y, g("plain"), False)
    f.front("GLD", u0, u1, r - .6, y, y + 3.0, px(0, 0, 1024, 250), True)
    for i in range(n):
        a = u0 + i * w; k = (i + e) % 8
        if any(p < a + w / 2 < s for p, s in skip): continue
        A, B, Cc, D = px(k * 128, 0, 128, 256); t = B[1] - (B[1] - Cc[1]) * .87
        f.quad("GLD", [(a, r, y + .85), (a + w, r, y + .85), (a + w, r, y + 3.12), (a, r, y + 3.12)], (0, 1, 0), [A, B, (B[0], t), (A[0], t)])
        f.quad("GLD", [(a, r, y + 3.12), (a + w, r, y + 3.12), (a + w / 2, r, y + 3.4)], (0, 1, 0), [(A[0], t), (B[0], t), ((A[0] + B[0]) / 2, D[1])])


def post(f, x, r, y=S + 12):
    """the taller finger that stands over every middle fin and in every dip beside a gable"""
    q = px(256, 0, 128, 250); f.box("GLD", x - .42, x + .42, r - .5, r + .5, y - .12, y + 3.6, q, "flrb")
    f.quad("GLD", [(x - .42, r + .5, y + 3.6), (x + .42, r + .5, y + 3.6), (x, r + .1, y + 4.15)], (0, 1, .5), g("plain"))
    for sg in (1, -1): f.quad("GLD", [(x + sg * .42, r + .5, y + 3.6), (x + sg * .42, r - .5, y + 3.6), (x, r + .1, y + 4.15)], (sg, 0, .5), g("plain"))


def comb(f, r, cols, th, back):
    """gold fingers side by side: cols = [(u0, u1, low0, low1, top)], pointed heads, thickness th"""
    for i, (u0, u1, l0, l1, t) in enumerate(cols):
        A, B, Cc, D = px(i % 8 * 128, 0, 128, 256); hh = min(1, (t - min(l0, l1)) / 3.4); v0, v1 = Cc[1], Cc[1] + (B[1] - Cc[1]) * hh; vm = v0 + (v1 - v0) * .1
        f.quad("GLD", [(u0, r, l0), (u1, r, l1), (u1, r, t), (u0, r, t)], (0, 1, 0), [(A[0], v1), (B[0], v1), (B[0], vm), (A[0], vm)])
        f.quad("GLD", [(u0, r, t), (u1, r, t), ((u0 + u1) / 2, r, t + .28)], (0, 1, 0), [(A[0], vm), (B[0], vm), ((A[0] + B[0]) / 2, v0)])


def beam(f, k, r0, r1, p, q, w, uv, uv2):
    """a sloping bar in the (u, y) plane from p to q, w wide measured upright, standing proud from r0 to r1"""
    (a, ya), (b, yb) = (p, q) if p[0] < q[0] else (q, p); s = 1 if yb > ya else -1
    f.quad(k, [(a, r1, ya), (b, r1, yb), (b, r1, yb + w), (a, r1, ya + w)], (0, 1, 0), uv)
    f.quad(k, [(a, r1, ya + w), (b, r1, yb + w), (b, r0, yb + w), (a, r0, ya + w)], (-s, 0, 1), uv2)
    f.quad(k, [(a, r1, ya), (b, r1, yb), (b, r0, yb), (a, r0, ya)], (s, 0, -1), uv2)


def bird(f, r, y, k, n=6):
    """hintha: a plain gilded bird with a long upright neck, looking out over the road"""
    pr = [(.18, 0), (.72, .5), (.95, 1.2), (.78, 2.1), (.36, 3.0), (.22, 3.7), (.22, 4.3)] if n > 5 else [(.18, 0), (.85, .75), (.72, 1.9), (.24, 3.1), (.2, 4.2)]
    B = lambda h: (0, k * (.0 if h < 1.2 * k else .16 * math.sin(min(1, (h / k - 1.2) / 3.1) * math.pi)))
    lathe("GLD", f, 0, r, y, [(q * k, h * k) for q, h in pr], n, g("plain"), B)
    a, b = y + 3.95 * k, y + 5.2 * k; w = .46 * k       # the head: a tall comb and a short beak
    tip, rear, top = (0, r + .95 * k, a + .1 * k), (0, r - .32 * k, a + .1 * k), (0, r + .12 * k, b)
    for sg in (1, -1):
        f.quad("GLD", [rear, (sg * w, r + .1 * k, a + .35 * k), top], (sg, -.6, .2), g("plain")); f.quad("GLD", [(sg * w, r + .1 * k, a + .35 * k), tip, top], (sg, .6, .2), g("plain"))
        f.quad("GLD", [rear, tip, (sg * w, r + .1 * k, a + .35 * k)], (sg * .5, 0, -1), g("plain"))


def gable(a0, a1, i):
    """the flat tiled wall between two pairs of bays, with the small gable, the big one behind it, the wings and two birds"""
    f, h = seg(a0, a1, R_SLAB); shop(f, h, 3 if i % 3 else 0, .0 if i % 3 else .08, .62 if i % 3 else .7); slab(f, h); gap(f, h); r = 129.0; u = W(h, r) - .5; x = rng.random()
    f.front("WHT", -u, u, r, S, S + 7.9, wall_uv(2 * u, 7.9, x)); f.quad("WHT", [(-u, r, S + 7.9), (u, r, S + 7.9), (0, r, S + 12.1)], (0, 1, 0), [(x, .42), (x + .6, .42), (x + .3, 0)])
    for sg in (1, -1):
        f.quad("WHT", [(sg * u, r, S + 3), (sg * u, 124.2, S + 3), (sg * u, 124.2, S + 7.9), (sg * u, r, S + 7.9)], (sg, 0, 0), wall_uv(4.8, 4.9, x))
        f.quad("MSC", [(sg * u, r, S + 7.9), (sg * u, 124.6, S + 7.9), (0, 124.6, S + 12.1), (0, r, S + 12.1)], (sg, 0, 1), m("concD"))
    z = S + 8.0; R1, R0 = r + .55, r + .02                                   # small gable
    for sg in (1, -1):
        L = lambda q: z + 4.1 * (1 - q / 3.3)                                # underside of the arm
        cols = [(sg * q, sg * (q + .66), max(z - .25, L(q)), max(z - .25, L(q + .66)), z + 5.0 - 1.02 * j) for j, q in enumerate(np.arange(5) * .66)]
        comb(f, R1 - .15, [c_ if sg > 0 else (c_[1], c_[0], c_[3], c_[2], c_[4]) for c_ in cols], .4, False)
        beam(f, "GLD", R0, R1 + .1, (sg * 3.3, z - .25), (0, z + 3.85), .62, g("plain", 0, 1, 0, .25), g("plain", 0, 1, .3, .6))
        f.quad("GLD", [(sg * 3.3, R1 - .15, z - .25), (sg * 3.3, R0, z - .25), (sg * 3.3, R0, z + .9), (sg * 3.3, R1 - .15, z + .9)], (sg, 0, 0), g("plain"))
    bird(f, R1 - .3, z + 4.7, .62, 5)
    R1, R0, z = 126.5, R_CR + .3, S + 10.7                                   # big gable and wings
    f.quad("MSC", [(-3.4, R0 + .1, z), (3.4, R0 + .1, z), (0, R0 + .1, z + 6.6)], (0, 1, 0), m("concD"))
    for sg in (1, -1):
        L = lambda q: max(z, z + 5.7 * (1 - q / 3.2)); tops = [7.3, 6.5, 5.6, 4.7, 3.9, 3.2, 3.2, 3.7, 4.4, 5.0]; w = .645
        cols = [(sg * j * w, sg * (j + 1) * w, L(j * w), L((j + 1) * w), z + t) for j, t in enumerate(tops)]
        comb(f, R1, [c_ if sg > 0 else (c_[1], c_[0], c_[3], c_[2], c_[4]) for c_ in cols], 1, True); E = 10 * w
        beam(f, "GLD", R0, R1 + .3, (sg * 3.3, z - .15), (0, z + 5.6), .8, g("plain", 0, 1, 0, .25), g("plain", 0, 1, .3, .6))
        beam(f, "GLD", R1, R1 + .25, (sg * 3.9, z), (sg * E, z + 3.7), .5, g("plain", 0, 1, 0, .2), g("plain", 0, 1, .3, .6))
        f.quad("GLD", [(sg * 4.6, R1 + .12, z + .05), (sg * E, R1 + .12, z + .05), (sg * E, R1 + .12, z + 3.2)], (0, 1, 0), [g("scroll")[0], g("scroll")[1], g("scroll")[2]])
        f.quad("GLD", [(sg * E, R1, z), (sg * E, R0 - .4, z), (sg * E, R0 - .4, z + 5), (sg * E, R1, z + 5)], (sg, 0, 0), g("plain"))
        f.quad("GLD", [(sg * E, R1, z), (sg * 3.2, R1, z), (sg * 3.2, R0, z + .9), (sg * E, R0, z + .9)], (0, 0, -1), g("plain"))
        f.quad("GLD", [(sg * (E - .45), R1 + .1, z + 4.9), (sg * (E + .1), R1 + .1, z + 4.4), (sg * (E + .2), R1 + .1, z + 6.3)], (0, 1, 0), g("plain"))
        f.quad("GLD", [(0, R0 - .1, z), (sg * E, R0 - .1, z), (sg * E, R0 - .1, z + 4.6), (0, R0 - .1, z + 5.4)], (0, -1, 0), g("plain"))
    bird(f, R1 - .7, z + 7.0, 1.0)
    for p, q in (((S + .1, 130.9), (S + 8.6, 130.9)), ((S + 8.6, 130.9), (S + 9.6, 133.0))): rod(f, u - .5, p, q, .09)   # the lamp on its bent pole
    f.box("MSC", -u + .3, -u + 1.6, 129.5, 130.4, S + 8.3, S + 9.1, m("black"), "frltb")
    lathe("MSC", f, u - .5, 133.0, S + 8.9, [(.5, 0), (.14, .7)], 5, m("steel"))

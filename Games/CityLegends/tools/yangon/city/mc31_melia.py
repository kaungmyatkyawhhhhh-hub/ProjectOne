"""mc31_melia.py: the hotel: podium in three steps, pool deck with palms, slab tower on dark columns, stepped south wing.
Heights and corners from the drone frame 30 (camera solved), looks from 19, 20, 21, 29."""
import json, math, os
import numpy as np
from shapely.geometry import Polygon, LineString, box as sbox
import shapely
import mc31_spec as S, mc31_kit as K
from mc31_kit import g, quad, tri, ring, out, move, edges, wall, band, lid, flat, box, beam
from mc31_mall import ribbon, tower, glass, plant
import mc31_green as G
KEY = "HTL"
TEXT = json.load(open(os.path.join(S.ROOT, "build/landmarks/text3d.json")))


def letters(text, mid, right, h, depth, col, y, tilde=None):
    """our own standing letters: mid = middle of the foot on the wall, right = reading direction, h = capital height"""
    L = TEXT[text]; s = h / .983; rt = np.array(right, float); f = np.array((-rt[1], rt[0])); w = L["w"] * s; at = lambda u, v, t: (mid[0] + rt[0] * (u * s - w / 2) - f[0] * v * depth, y + t * s, mid[1] + rt[1] * (u * s - w / 2) - f[1] * v * depth)
    for t in L["tris"]:
        P = [at(*q) for q in t]; K.mesh("LET").tri(*P, (0, 0), (0, 0), (0, 0), col)
    if tilde is not None:                                                  # the accent over the last A of MELIA
        c = tilde * s - w / 2
        for a, b, ya, yb in ((-.30, -.08, 1.10, 1.17), (-.08, .10, 1.17, 1.11), (.10, .30, 1.11, 1.19)):
            p = [mid + rt * (c + v * s) - f * depth / 2 for v in (a, b)]; beam("LET", (p[0][0], y + ya * s, p[0][1]), (p[1][0], y + yb * s, p[1][1]), depth, .09 * s, "whi"); m = K.M["LET"]; m.C[-36:] = [col] * 36
    return w


def glow(mid, right, h, depth, y, text):
    """night: a thin warm face just before the letters (own mesh NAM)"""
    m = K.M["LET"]; i0 = len(m.T); letters(text, mid, right, h, depth, (255, 255, 255), y, TEXT["MELIA"]["w"] - .42); rt = np.array(right, float); f = np.array((-rt[1], rt[0])); new = np.array(m.P[-(len(m.T) - i0):]); N = np.array(m.N[-(len(m.T) - i0):]); c = len(m.T) - i0
    for lst in (m.P, m.N, m.U, m.C): del lst[-c:]
    del m.T[i0:]; f = f if np.dot(f, (-1, 0)) > 0 else -f
    for t in range(0, c, 3):
        if N[t][0] * f[0] + N[t][2] * f[1] > .9: tri("NAM", *[tuple(v + np.array((f[0], 0, f[1])) * .08) for v in new[t:t + 3]], (f[0], 0, f[1]), col=(255, 255, 255))


def rail(pts, y, h=3.1, d=0., step=9.):
    """glass balustrade with posts and a hand rail along an open line of points"""
    for a, b in zip(pts, pts[1:]):
        a, b = np.array(a, float), np.array(b, float); L = np.hypot(*(b - a)); n = out(a, b)
        for s in (1, -1): quad("GLR", (a[0], y + h - .35, a[1]), (b[0], y + h - .35, b[1]), (b[0], y + .25, b[1]), (a[0], y + .25, a[1]), (n[0] * s, 0, n[1] * s), [(0, 0), (L / 8, 0), (L / 8, 1), (0, 1)])
        beam(KEY, (a[0], y + h - .15, a[1]), (b[0], y + h - .15, b[1]), .28, .28, "whi", .95)
        for i in range(max(1, int(L / step))): p = a + (b - a) * (i / max(1, int(L / step))); beam(KEY, (p[0], y, p[1]), (p[0], y + h - .1, p[1]), .22, .22, "whi", .8, False)


def part(rg, i0, i1): return [rg[i % len(rg)] for i in range(i0, i1 + 1 if i1 >= i0 else i1 + 1 + len(rg))]
def idx(rg, p): return min(range(len(rg)), key=lambda i: math.dist(rg[i], p))
def not_low(rg): return [i for a, b, i in edges(rg) if not S.low(a, b)]


def amber(y):
    """night: one long warm floor over the name, 12 panes (photo 34)"""
    a, b = np.array(S.H1), np.array(S.B2); L = math.dist(a, b); d = (b - a) / L; n = out(tuple(b), tuple(a)); n = n if n[0] < 0 else -n; u = L / 12
    for i in range(12):
        p, q = a + d * (u * i + .45) + n * .1, a + d * (u * (i + 1) - .45) + n * .1; o = (i * 3 % 7) / 10; quad("LIT", (p[0], y + 13.4, p[1]), (q[0], y + 13.4, q[1]), (q[0], y + 6.55, q[1]), (p[0], y + 6.55, p[1]), (n[0], 0, n[1]), [(o, .76), (o + .3, .76), (o + .3, .995), (o, .995)])


def podium():
    L = S.L; r1, r2, r3 = S.S1, S.S2, S.S3
    ribbon(KEY, r1, L[1], True, not_low(r1), .05, ("room",)); ribbon(KEY, r2, L[2], False, not_low(r2), 0, ("hall",)); ribbon(KEY, r3, L[3], False, not_low(r3), .06, ("room",)); amber(L[2])
    # stone edge of the two terraces where the storey above steps back
    def edge(r, rr, y):
        u = LineString(rr + rr[:1]); sk = [i for a, b, i in edges(r) if not S.low(a, b) or u.distance(shapely.Point((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)) < .6]
        band(KEY, r, y - 1.5, y + 2, "gra", .5, skip=sk); lid(KEY, r, -.02, .5, y - 1.5, False, "gra", .5, sk); lid(KEY, r, -.9, .5, y + 2, True, "gra", 1, sk); band(KEY, r, y, y + 2, "gra", -.9, True, sk); return [i for i in range(len(r)) if i not in sk]
    e1, e2 = edge(r1, r2, L[2]), edge(r2, r3, L[3]); a = [i for a_, b_, i in edges(r3) if S.low(a_, b_)]; sk = [i for i in range(len(r3)) if i not in a]
    band(KEY, r3, L[4] - 1.5, L[4] + 2, "gra", .5, skip=sk); lid(KEY, r3, -.02, .5, L[4] - 1.5, False, "gra", .5, sk); lid(KEY, r3, -.9, .5, L[4] + 2, True, "gra", 1, sk); band(KEY, r3, L[4], L[4] + 2, "gra", -.9, True, sk)
    for r, e, y in ((r2, e2, L[3]), (r3, [i for i in a if r3[i][0] < 34850], L[4])):
        q = move(r, -.2)
        for i in e: rail([q[i], q[(i + 1) % len(q)]], y + 2)
    P1, P2, P3 = [Polygon(r) for r in (r1, r2, r3)]; south = sbox(34600, 27682, 35000, 28000)
    T1, T2, D = P1.difference(P2).buffer(-.9, join_style=2), P2.difference(P3).buffer(-.9, join_style=2), P3.intersection(south).buffer(-.9, join_style=2)
    K.strips("SIT", T2, L[3] + .1, 11, .01, .24, 48., (255, 214, 190)); K.strips("SIT", T1, L[2] + .1, 12, .89, .99, 48.); G.shrubs(T1, L[2] + .1, 2.6, 26)
    G.shrubs(T2.intersection(sbox(34600, 27880, 34720, 27960)).buffer(-1), L[3] + .1, 2.4, 14)
    Q = Polygon(S.HOT).buffer(-4.2, join_style=2).difference(Polygon(S.S1)).intersection(sbox(34800, 27880, 34850, 27920)); q = lambda x, z: (x / 64, .94)      # lid over the lobby's corner that looks out under the cut
    if not Q.is_empty: flat(KEY, Q, L[1] + .3, uv=q, col=g(.8)); flat(KEY, Q, L[1] - .65, False, uv=q, col=g(.5)); [wall(KEY, a, b, L[1] - .65, L[1] + .3, "whi") for a, b, _ in edges(ring(max(getattr(Q, 'geoms', [Q]), key=lambda v: v.area).exterior.coords[:-1]))]
    return D


def deck(D):
    """pool deck: pavers, the pool, beds with palms along the edge, parasols"""
    y = S.L[4]; tc = Polygon(S.TC); PX = np.array((34747., 27785.)); ax = np.array((.13, .99)); ax = ax / np.hypot(*ax); bx = np.array((ax[1], -ax[0])); pool = Polygon([tuple(PX + bx * a + ax * b) for a, b in ((-13, -30), (9, -32), (14, -10), (9, 8), (15, 26), (-8, 34), (-15, 12), (-9, -8))]).buffer(3).buffer(-1.5)
    edge = D.difference(D.buffer(-9)).intersection(sbox(34600, 27725, 34735, 27905)); flat("PAV", D.difference(pool).difference(edge), y + .1, col=(236, 232, 222)); flat("WAT", pool, y - .35, col=(86, 168, 176)); r = ring(pool.simplify(.4).exterior.coords[:-1])
    for a, b, _ in edges(r): n = -out(a, b); quad("SIT", (a[0], y + .1, a[1]), (b[0], y + .1, b[1]), (b[0], y - .5, b[1]), (a[0], y - .5, a[1]), (n[0], 0, n[1]), [(0, .26), (.3, .26), (.3, .28), (0, .28)])
    b1 = ring(max(getattr(edge, "geoms", [edge]), key=lambda s: s.area).simplify(.5).exterior.coords[:-1])
    band(KEY, b1, y + .1, y + 1.6, "gra"); K.strips("SIT", Polygon(b1), y + 1.5, 12, .89, .99); G.shrubs(Polygon(b1).buffer(-.8), y + 1.5, 3.6, 40)
    for x, z, s in ((34690, 27762, 1), (34682, 27800, .95), (34680, 27826, 1.05), (34700, 27750, .9), (34715, 27741, 1.), (34696, 27862, .92)): G.palm(x, y + 1.4, z, s * 1.22)
    for x, z in ((34725, 27760), (34722, 27805), (34728, 27826), (34762, 27826), (34765, 27745)): G.parasol(x, y + .1, z)
    return pool


def slab():
    y4, y5 = S.L[4], S.L[5]; c = S.TC; H = 10.5
    for p in ((34797, 27693), (34812, 27692.5), (34832, 27692.), (34849, 27691.5), (34798, 27725), (34796, 27757), (34793, 27790), (34790, 27820), (34846, 27725), (34841, 27757), (34836, 27790), (34831, 27825), (34776, 27838), (34803, 27838), (34827, 27852), (34803, 27850)):
        if Polygon(c).buffer(.5).contains(shapely.Point(p)): box(KEY, (p[0], y4 + .1, p[1]), 4.4, y5 - y4 - .1, 4.4, .1, "blk", "nsew")
    core = ring(Polygon(c).buffer(-14, join_style=2).exterior.coords[:-1]); band("GLP", core, y4, y5, "gra"); fix_glass(core, y4, y5)
    flat(KEY, c, y5, False, uv=lambda x, z: (x / 64, .94), col=g(.5))
    tower(c, y5, 17, H, 0.1, .20, ("room", "room", "warm"), .5, KEY, (4, 5, 6, 7, 4), roof=False) ; y = y5 + 17 * H
    band(KEY, c, y - 1.1, y + .1, "whi", .75); lid(KEY, c, -.02, .75, y - 1.1, False, "whi", .5); q = move(c, -5); lid(KEY, c, -5, .75, y + .1, True, "whi", .8); band(KEY, q, y, y + 9.5, "blk"); lid(KEY, c, -5, .75, y + 9.5, False, "whi", .5)      # open row under the crown
    for a, b, i in edges(c):
        n = max(1, round(math.dist(a, b) / 30)); nn = out(a, b)
        for j in range(n + 1): p = np.array(a) + (np.array(b) - a) * j / n - nn * .9; box(KEY, (p[0], y + .1, p[1]), 2.6, 9.4, 1.6, math.atan2(b[1] - a[1], b[0] - a[0]), "whi", "nsew")
    y += 9.5; band(KEY, c, y, y + 9.2, "whi", .75); band(KEY, c, y + 9.2, y + 18.4, "whi", .75); t = y + 18.4; lid(KEY, c, -.8, .75, t, True, "whi", 1); band(KEY, c, t - 4, t, "pla", -.8, True); flat(KEY, move(c, -.8), t - 4, uv=lambda x, z: (x / 64, .94), col=g(.8)); plant(c, t - 4, 7, 15, KEY)
    a, b = np.array(c[idx(c, (34795.5, 27689.7))]), np.array(c[idx(c, (34772.5, 27841.6))]); n = np.array((-1., -.15)); d = (b - a) / np.hypot(*(b - a)); n = np.array((-d[1], d[0])); n = n if n[0] < 0 else -n
    letters("MELIA", a + d * 28.5 + n * 1.35, d, 9.2, .55, (62, 48, 38), y + 3.6, TEXT["MELIA"]["w"] - .42); glow(a + d * 28.5 + n * 1.35, d, 9.2, .55, y + 3.6, "MELIA"); return t


def fix_glass(rg, y0, y1):
    """dark lounge glass behind the columns"""
    m = K.M["GLP"]; n = len(rg) * 6; m.U[-n:] = [(u, .5 + (v * 1024 - 2) / 252 * .25) for u, v in m.U[-n:]]


def wing():
    y4, y5, H = S.L[4], S.L[5], 10.5; w, u = Polygon(S.WING), S.WU; far = lambda d: Polygon([tuple(S.K1 + u * d + np.array((-u[1], u[0])) * v) for v in (-60, 160)] + [tuple(S.K1 + u * 300 + np.array((-u[1], u[0])) * v) for v in (160, -60)])
    ln = np.dot(S.K2 - S.K1, u); st = [S.WING] + [ring(w.intersection(far(d)).simplify(.5).exterior.coords[:-1]) for d in (30, 57)]; c = np.array(w.centroid.coords[0]); ground = lambda p: S.L[2]
    for p in list(S.WING) + [tuple((S.K1 + S.K2) / 2 + u * 2), tuple(S.K1 + u * 45), tuple(S.K2 + u * 42), tuple(S.K2 + u * 84)]:
        q = np.array(p) + (c - p) / np.hypot(*(c - p)) * 4; ins = Polygon(S.S3).contains(shapely.Point(q)); y0 = y4 if ins else S.L[3] if Polygon(S.S2).contains(shapely.Point(q)) else S.L[2]; box(KEY, (q[0], y0 + .1, q[1]), 4.6, y5 - y0 - .1, 4.6, -.32, "blk", "nsew")
    flat(KEY, S.WING, y5, False, uv=lambda x, z: (x / 64, .94), col=g(.5)); y = y5; skip = [i for a, b, i in edges(S.WING) if a[0] > 34773 and b[0] > 34773 and max(a[1], b[1]) < 27855]
    for i, (r, n) in enumerate(((st[0], 11), (st[1], 1), (st[2], 1))):
        tower(r, y, n, H, .1, .20, ("room", "room", "warm"), .5, KEY, (4, 5, 6, 7, 4), skip if i == 0 else [], roof=False); y += n * H; nx = Polygon(st[i + 1]) if i < 2 else None; T = Polygon(r).buffer(-.9, join_style=2)
        sh = [j for a, b, j in edges(r) if nx and nx.exterior.distance(shapely.Point((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)) < .5] + (skip if i == 0 else [])
        band(KEY, r, y + .1, y + 3.6, "whi", .75, skip=sh); lid(KEY, r, -.9, .75, y + 3.6, True, "whi", 1, sh); band(KEY, r, y + .1, y + 3.6, "whi", -.9, True, sh); T = T.difference(nx) if nx else T
        K.strips("SIT", T, y + .15, 11, .01, .24, 48., (255, 214, 190)); G.shrubs(T.difference(T.buffer(-3.5)), y + .4, 4.6, 14)
    m, n = (S.K1 + S.K2) / 2, out(S.K2, S.K1); n = n if n[0] < 0 else -n; yaw = math.atan2(S.K2[1] - S.K1[1], S.K2[0] - S.K1[0])        # balconies in the middle of the west end
    t = np.array((math.cos(yaw), math.sin(yaw))); p = m + n * .84; w_ = lambda a, b: wall(KEY, tuple(p + t * a), tuple(p + t * b), y5 + 5.9, y5 + 11 * H - .4, "blk", 0, n, [g(1)] * 4); w_(-9.5, 9.5)      # dark recess behind them
    for f in range(11): p = m + n * 3.1; z = 13 if f % 2 else 17; box(KEY, (p[0], y5 + f * H - .1, p[1]), z, 5.7, 5.2, yaw, "whi", "nsewb"); quad(KEY, *[(q[0], y5 + f * H + 4.9, q[1]) for q in [m + n * a + np.array((math.cos(yaw), math.sin(yaw))) * b for a, b in ((.8, -z / 2 + .3), (5.4, -z / 2 + .3), (5.4, z / 2 - .3), (.8, z / 2 - .3))]], (0, 1, 0), [(0, .95)] * 4, g(.35))
    return y


def front():
    """black square columns at the street line, letters on the stone band"""
    a, b = np.array(S.H1), np.array(S.H2); d = (b - a) / np.hypot(*(b - a)); n = out(tuple(b), tuple(a)); n = n if n[0] < 0 else -n; c = []
    for s in (6, 42, 86, 126, 166, 206): p = a + d * s - n * 2.4; box(KEY, (p[0], S.PLANE(*p) - .5, p[1]), 3.6, S.L[1] - S.PLANE(*p), 3.6, math.atan2(d[1], d[0]), "blk", "nsew"); c.append(p.round(2).tolist())
    p = a + d * 82 + n * .95; letters("MELIA YANGON", p, d, 2.1, .3, (176, 176, 170), S.L[1] + 1.9, TEXT["MELIA"]["w"] - .42); glow(p, d, 2.1, .3, S.L[1] + 1.9, "MELIA YANGON"); return c


def build(): D = podium(); deck(D); t = slab(); w = wing(); return dict(columns=front(), top=t, wing=w)

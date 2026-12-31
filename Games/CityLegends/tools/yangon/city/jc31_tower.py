"""jc31_tower.py: the Pan Pacific hotel tower (west) and the office tower (east) of Junction City. Stone bars change place every second floor;
dark ledges; the bars' places were read off the straightened drone picture (real/r_hotW.jpg, r_offW.jpg)."""
import jc31_spec as S
from jc31_spec import Wall, R, box, flat, coll, letters
HP = [(29, 32), (38.5, 41), (51, 57), (66.5, 69.5), (76, 82), (89, 92), (101.5, 107), (114.5, 117.5), (130, 133), (143, 146)]
HQ = [(13.5, 16), (26, 29), (41, 44.5), (53.5, 56.5), (63.5, 69), (79, 82), (89, 95), (104, 107.5), (117.5, 120), (128, 130.5), (140.5, 143), (153, 156)]
OA = [(10.5, 13.5), (23.5, 26.5), (36, 42), (48.5, 51.5), (61.5, 67.5), (74, 77), (87, 93), (100, 102.5), (112, 118.5), (125, 128), (138, 144), (154, 157), (163.5, 170), (176.5, 180)]
OB = [(14, 17), (26.5, 29.5), (36, 39), (48.5, 55), (61, 64.5), (74, 80), (90, 96), (102.5, 106), (115.5, 121.5), (128.5, 131.5), (140.5, 144), (150.5, 157), (167, 170), (180, 183)]
H = [292.7 - 9.786 * k for k in range(21)]; O = [306.2, 299.6] + [274.6 - 12.47 * k for k in range(15)]
DARK = (3, 1, 7, 5); ALL = (0, 1, 2, 3, 4, 5, 6, 7)


def rooms(w, gaps, h0, h1, p, strip=.35):
    """at night: some rooms warm, some with only a strip of light beside the stone"""
    for a, b in gaps:
        if b - a < 3 or R.random() > p: continue
        if R.random() < strip: w.lit(a + .1, min(b - .1, a + 2.4), h0, h1, 3, uw=130.)
        else: x = a + .1 if b - a < 9 else float(R.uniform(a + .1, b - 8)); w.lit(x, min(b - .1, x + float(R.uniform(3.5, 8))), h0, h1, 2)


def gaps(piers, L):
    e = [0.] + [q for p in piers for q in p] + [L]; return [(e[i], e[i + 1]) for i in range(0, len(e), 2)]


def stone(k, w, lines, layout, ledges, p, d=1.25, first=0., dz=0., cap=True):
    """one long side: lines = floor heights from the top down, layout(i) = bars of row i, ledges = lines with the dark ledge"""
    L = w.L
    for i in range(len(lines) - 1):
        h1, h0 = lines[i], lines[i + 1]; w.glass("GLT", first, L, h0, h1, ALL); q = [b for b in layout(i) if b[0] >= first and b[1] < L]
        if i == 0 or layout(i - 1) is not layout(i):
            j = i
            while j + 1 < len(lines) - 1 and layout(j + 1) is layout(i): j += 1
            for a, b in q: w.pier(k, a, b, lines[j + 1], h1, 0, d)
        rooms(w, gaps(q, L), h0 + .6, h1 - .6, p)
    for i, h in enumerate(lines):
        if i == 0 and not cap: continue
        same = 0 < i < len(lines) - 1 and layout(i - 1) is layout(i)
        if i in ledges: w.bar(k, first - (1.9 if first == 0 else 0), L + 1.9, h - .5 + dz, h + .75 + dz, 0, 2.6 + dz, "blk", 1.); w.bar(k, first, L, h + .75 + dz, h + 1.5, 0, 1.4, "cre", 1., False)
        else: w.bar(k, first, L, h - .5, h + .5, 0, .8 if same else 1.42, "cre", 1.02, not same)


def plain(k, w, lines, rows=DARK, p=.12, thin=(.3, .45), s0=0., s1=None):
    """the narrow dark glass ends: only thin floor lines"""
    s1 = w.L if s1 is None else s1
    for i in range(len(lines) - 1):
        w.glass("GLT", s0, s1, lines[i + 1], lines[i], rows)
        if p and R.random() < p * 2: a = float(R.uniform(s0, max(s0 + .1, s1 - 8))); w.lit(a, min(s1, a + 7), lines[i + 1] + .5, lines[i] - .5, 2)
    for h in lines[1:-1]: w.bar(k, s0, s1, h - thin[1] / 2, h + thin[1] / 2, 0, thin[0], "whi", .92, False)


def roof(k, u0, u1, v0, v1, h, par, row="cre"):
    flat(k, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)], h, sh=.8)
    for a, b, n in (((u0, v0), (u1, v0), (0, 1)), ((u0, v1), (u1, v1), (0, -1)), ((u0, v0), (u0, v1), (1, 0)), ((u1, v0), (u1, v1), (-1, 0))): Wall(a, b, n).face(k, 0, Wall(a, b, n).L, h, par, 0, "pla", .8)


def plant(k, u0, u1, v0, v1, h, n, seed):
    """machines on a roof"""
    import numpy as np; r = np.random.default_rng(seed)
    for i in range(n): a, b = r.uniform(u0, u1 - 12), r.uniform(v0 + i * (v1 - v0) / n, v0 + (i + .5) * (v1 - v0) / n); box(k, a, a + r.uniform(6, 14), b, b + r.uniform(5, 9), h, h + r.uniform(3, 7), "pla" if i % 3 else "rib", sh=r.uniform(.8, 1.05))


def hotel():
    k = "HTL"; u0, us0, us1, u1, v0, vb, v1, T, B = 2.8, 32.2, 37.3, 67., .8, -4.5, 171.3, 300.3, 114.9; low = [97., 73.5]
    w = Wall((u0, v0), (u0, v1), (-1, 0)); stone(k, w, H + [73.5], lambda i: HP if i == 20 or i // 2 % 2 == 0 else HQ, (4, 8, 12, 16, 20), .26)
    w.glass("GLT", 0, w.L, H[0], T, (0, 2)); w.bar(k, -.4, w.L + .4, T - .7, T + .2, 0, .9, "whi", .95)
    lo = [73.5, 59.5, 46., 32.5]; stone(k, w, lo, lambda i: HQ, (), .3, first=16.2, cap=False)
    n = Wall((u0, v0), (us0, v0), (0, -1)); plain(k, n, [T] + H + [85.2, 73.5]); n.bar(k, -.4, n.L, T - .7, T + .2, 0, .9, "whi", .95)
    a = Wall((us0, v0), (us0, v0 + 12), (1, 0)); a.glass("GLT", 0, 12, 97, T, (3, 7)); a = Wall((us0, v0 + 12), (us1, v0 + 12), (0, -1)); a.face(k, 0, a.L, 97, T, 0, "blk", .7); a = Wall((us1, vb), (us1, v0 + 12), (-1, 0)); a.glass("GLT", 0, a.L, B, T, (3, 7))
    top = [T] + [h for h in H if h > B + 2] + [B]; e = Wall((us1, vb), (u1, vb), (0, -1)); plain(k, e, top); led = [H[i] for i in range(2, 18, 2)]
    for h in led: e.bar(k, -1.2, e.L + 1.6, h - .35, h + .35, 0, 1.7, "blk", 1.05)
    for h in (H[4], H[8], H[12], H[16], H[20]): n.bar(k, -2.5, n.L, h - .42, h + .66, 0, 2.5, "blk", 1.)
    e.bar(k, -.4, e.L + .4, T - .7, T + .2, 0, .9, "whi", .95); e.bar(k, 0, e.L, B, B + 3.4, 0, 1., "whi", .9)
    x = Wall((u1, vb), (u1, v1), (1, 0)); LE = [T, H[0]] + [h for h in H[1:] if h > B + 2]; stone(k, x, LE, lambda i: HP if (i + 1) // 2 % 2 else HQ, (5, 9, 13), .2); x.glass("GLT", 0, x.L, B, LE[-1], ALL); x.bar(k, 0, x.L, B, B + 1.6, 0, 1., "whi", .9)
    q = Wall((u0, v1), (u1, v1), (0, 1)); stone(k, q, [T] + H + [73.5], lambda i: ((9, 12), (24, 29), (41, 44), (55, 59)) if (i // 2) % 2 else SOUTH, (5, 9, 13, 17, 21), .2, dz=-.1)
    flat(k, [(us1, vb), (u1, vb), (u1, v1), (us1, v1)], B, False, sh=.62)                                   # the east half floats over the pool deck
    c = Wall((us1 + 1, v0 + 14), (us1 + 1, v1 - 4), (1, 0)); c = Wall((us1 + 4, 14), (u1 - 7, 14), (0, -1)); c.glass("GLT", 0, c.L, 96, B, (3,)); c = Wall((u1 - 7, 14), (u1 - 7, v1), (1, 0)); c.glass("GLT", 0, c.L, 96, B, (3, 7))
    for v in (-1, 24, 49, 74, 99, 124, 149): box(k, u1 - 4.4, u1 - 1.8, v, v + 2.6, 96, B, "gra", "nsew", .9)
    box(k, us1 + 1, us1 + 3.6, -1, 1.6, 96, B, "gra", "nsew", .9)
    for a in ((u0, us0, v0), (us0, us1, v0 + 12), (us1, u1, vb)): roof(k, a[0], a[1], a[2], v1, T - 4, T + .15)
    plant(k, 22, 62, 14, 165, T - 4, 9, 5); d = 1.0
    letters("PAN PACIFIC", w, 42, 293.6, 4.7, .7, "georgia.ttf", d=d); letters("JUNCTION CITY", w, 137, 294.0, 4., .7, "seguisb.ttf", d=d); letters("JUNCTION", e, 15, 294.4, 3.2, .7, "seguisb.ttf", d=d); letters("CITY", e, 15, 289.4, 3.2, .7, "seguisb.ttf", d=d)
    coll(u0, u1, v0, v1, 97, T); return T


SOUTH = ((15, 18), (31, 37), (48, 51))
def low_glass(w, h0, h1):
    """the closed glass foot, one picture row for each floor"""
    n = max(1, round((h1 - h0) / 12.4)); f = (h1 - h0) / n
    for i in range(n): w.glass("GLT", 0, w.L, h0 + i * f, h0 + (i + 1) * f, DARK)


def office():
    k = "OFF"; u0, b0, b1, u1, v0, v1, T, TE = 398.3, 434.2, 447.5, 487.5, 3.7, 197., 306.2, 296.
    w = Wall((u0, v0), (u0, v1), (-1, 0)); L = O[:1] + O[2:]; lay = lambda i: OA if i == 0 or (i + 1) // 2 % 2 == 0 else OB
    stone(k, w, L, lay, (1, 3, 5, 7, 9, 11, 13), .2); w.bar(k, 0, w.L, O[1] - .4, O[1] + .4, 0, .8, "cre", 1., False); low_glass(w, 30, L[-1]); w.bar(k, -.4, w.L + .4, T - .8, T + .2, 0, 1.5, "whi", .95)
    dn = [L[-1] - 12.4 * i for i in range(1, 6)]
    n = Wall((u0, v0), (b0, v0), (0, -1)); plain(k, n, L + dn + [31.]); n.bar(k, -.4, n.L, T - .8, T + .2, 0, .9, "whi", .95)
    for h in L[1:-1:2]: n.bar(k, -2.5, n.L, h - .42, h + .5, 0, 1.7, "blk", 1.05)
    e = Wall((b1, v0 + 1.4), (u1, v0 + 1.4), (0, -1)); plain(k, e, [TE] + [h - 8 for h in L[1:] + dn if h > 44] + [31.]); e.bar(k, 0, e.L + .4, TE - .8, TE + .2, 0, .9, "whi", .95)
    b = Wall((b0, v0 - 2.6), (b1, v0 - 2.6), (0, -1)); b.face(k, 0, b.L, 30, T + .6, 0, "blk", 1.15); b.pier(k, 0, 1.8, 30, T + .5, .06, .9, "whi", .8)
    for q, s in (((b0, b0), -1), ((b1, b1), 1)): c = Wall((q[0], v0 - 2.6), (q[1], v0 + (1.4 if s > 0 else 0)), (s, 0)); c.face(k, 0, c.L, 30, T + .6, 0, "blk", .9)
    c = Wall((b1, v0 + 1.4), (b1, v1), (1, 0)); c.face(k, 0, c.L, TE + .15, T + .6, 0, "blk", .9)
    x = Wall((u1, v0 + 1.4), (u1, v1), (1, 0)); X = [TE] + L[1:]; stone(k, x, X, lay, (1, 3, 5, 7, 9, 11, 13), .2); low_glass(x, 30, X[-1])
    s = Wall((u0, v1), (u1, v1), (0, 1)); stone(k, s, X, lambda i: SA if i == 0 or (i + 1) // 2 % 2 == 0 else SB, (1, 3, 5, 7, 9, 11, 13), .15, dz=-.1); low_glass(s, 60, X[-1]); s.face(k, 0, s.L, 0, 60, 0, "whi", .95)
    c = Wall((u0, v1), (b1, v1), (0, 1)); c.face(k, 0, c.L, TE + .2, T + .6, .02, "blk", .9)
    roof(k, u0, b1, v0, v1, T - 4, T + .15); roof(k, b1, u1, v0 + 1.4, v1, TE - 4, TE + .15); plant(k, u0 + 3, b1 - 3, 10, 185, T - 4, 7, 8)
    m = Wall((u0, v0 - .8), (b0 - .4, v0 - .8), (0, -1)); m.bar(k, 1.4, 34.6, 37.4, 62.6, -.6, .3, "blk", .9)                # the sign board at the foot of the tower: 2 x 3 empty panels
    for i in range(2):
        for j in range(3): m.face("LET", 2.2 + i * 16.4, 17.4 + i * 16.4, 38.2 + j * 8.1, 45.6 + j * 8.1, .42, uvq=[(.01, .02), (.02, .02), (.02, .04), (.01, .04)])
    coll(u0, u1, v0 + 1, v1, 29, T); return T


SA, SB = ((10, 13), (24, 30), (44, 47), (60, 66), (76, 79)), ((16, 19), (33, 36), (50, 56), (69, 72))

"""glyphs.py: the letters of a Myanmar plate, drawn as strokes in mm (second version, 27 Dec 2026, owner: "the license plate looks abit
fake"). Measured on 8 real plates laid flat (vault note "2026-12-27 Number plate - real one against ours.md"). Our own drawing, no font
file. What the first version had wrong: the measured letter was the white top PLUS its slope, all painted white, so every stroke looked
12 mm wide and puffy. On the real plate only the flat top is white (9 mm), the slope round it has the colour of the sheet.

    poly(ch, w, h, t) -> shapely polygon in mm (the white top), middle of the letter at 0,0, curves in steps of 0.75 degrees"""
import math
from shapely.geometry import LineString, Polygon, box
from shapely.ops import unary_union

BIG, SMALL, NAME = (40., 75., 9.2), (22.5, 24., 4.9), (10., 20., 3.2)     # width, height, stroke
STEP = .75                                    # degrees; build.py lays its own even steps over this


def arc(cx, cy, rx, ry, a0, a1):
    n = max(2, round(abs(a1 - a0) / STEP))
    return [(cx + rx * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + ry * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


def bez(*P, n=120):
    out = []
    for i in range(n + 1):
        Q, u = list(P), i / n
        while len(Q) > 1: Q = [(a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u) for a, b in zip(Q, Q[1:])]
        out.append(Q[0])
    return out


def strokes(c, A, B, t):
    """middle lines of the strokes: x -A..A, y -B..B. Each: (kind, points); kind 'o' = closed, else how the two ends run on:
    '.' stops there, 'x' runs on to the letter's edge"""
    r = min(A, B * .94)                       # a round end is a half circle as wide as the letter (0, 6, 8, 9, U ...)
    T, L = B - r, -B + r                      # where the straight sides stop
    ring = arc(0, T, A, r, 0, 180) + arc(0, L, A, r, 180, 360)
    if c == '0' or c == 'O': return [('o', ring)]
    if c == '1': s = A * .42; return [('xx', [(s, -B), (s, B)]), ('..', bez((s, B + t * .32), (s - A * .55, B - t * .75), (s - A * 1.16, B - t * 1.28)))]
    if c == '2':
        q = r * .98
        return [('.x', arc(0, B - q, A, q, 188, -4) + bez((A * .985, B - q * 1.12), (A * .86, B * .02), (-A * .30, -B * .32), (-A * .93, -B * .66), (-A, -B)) + [(A, -B)])]
    if c == '3':
        y = B * .115; u, d = (B - y) / 2, (B + y) / 2
        return [('..', arc(-A * .02, B - u, A * .93, u, 176, -90)), ('..', [(-A * .42, y), (0, y)]), ('..', arc(0, y - d, A, d, 90, -176))]
    if c == '4':
        s, y = A * .56, -B * .50
        return [('xx', [(s, B), (s, -B)]), ('..', [(s - t * .02, B + t * .32), (-A, y), (0, y)]), ('.x', [(-A, y), (A, y)])]
    if c == '5':
        d = B * .645; cy = -B + d
        return [('x.', [(A, B), (-A * .70, B), (-A * .99, -B * .10)]), ('..', arc(0, cy, A, d, 158, -170))]
    if c in '69':
        d = B * (.685 if B > A * 1.4 else .60); cy = -B + d                                     # the closed bowl: two thirds of the height
        P = [('o', arc(0, cy, A, d, 0, 360)[:-1]), ('..', arc(0, T, A, r, 4 if B > A * 1.4 else 44, 180) + [(-A, cy)])]
        return P if c == '6' else [(k, [(-x, -y) for x, y in p]) for k, p in P]
    if c == '7': return [('xx', [(-A, B), (A * .97, B)]), ('xx', bez((A * .97, B), (A * .22, B * .30), (-A * .72, -B * .30), (-A * .93, -B)))]
    if c == '8':
        y = B * .10; u, d = (B - y) / 2, (B + y) / 2
        return [('o', arc(0, B - u, A * .90, u, 0, 360)[:-1]), ('o', arc(0, y - d, A, d, 0, 360)[:-1])]
    if c == 'A': return [('xx', [(-A * 1.04, -B), (0, B * 1.06), (A * 1.04, -B)]), ('..', [(-A * .72, -B * .42), (A * .72, -B * .42)])]
    if c == 'B':
        y = B * .06; u, d = (B - y) / 2, (B + y) / 2; q = min(A, u); e = min(A, d)
        return [('o', [(-A, y), (-A, B)] + [(A * .92 - q, B)] + arc(A * .92 - q, B - u, q, u, 90, -90)), ('o', [(-A, -B), (-A, y)] + [(A - e, y)] + arc(A - e, y - d, e, d, 90, -90))]
    if c == 'C': return [('..', arc(0, T, A, r, 4, 180) + arc(0, L, A, r, 180, 356))]
    if c == 'D': q = min(A * 1.1, B); return [('o', [(-A, -B), (-A, B), (A - q, B)] + arc(A - q, B - q, q, q, 90, 0) + arc(A - q, -B + q, q, q, 0, -90))]
    if c == 'E': return [('xx', [(A, B), (-A, B), (-A, -B), (A, -B)]), ('..', [(-A, B * .05), (A * .72, B * .05)])]
    if c == 'F': return [('xx', [(A, B), (-A, B), (-A, -B)]), ('..', [(-A, B * .02), (A * .72, B * .02)])]
    if c == 'G': return [('..', arc(0, T, A, r, 8 if B > A * 1.4 else 40, 180) + arc(0, L, A, r, 180, 360) + [(A, max(L, -B * .08)), (A * .05, max(L, -B * .08))])]      # (never back down from the bowl's end: that made a spike)
    if c == 'H': return [('xx', [(-A, -B), (-A, B)]), ('xx', [(A, -B), (A, B)]), ('..', [(-A, 0), (A, 0)])]
    if c == 'I': return [('xx', [(0, -B), (0, B)])] + [('..', [(-A * .85, y), (A * .85, y)]) for y in (B, -B)]
    if c == 'J': return [('x.', [(A * .92, B), (A * .92, L)] + arc(-A * .04, L, A * .96, r, 0, -172))]
    if c == 'K': return [('xx', [(-A, -B), (-A, B)]), ('xx', [(A * .97, B), (-A * .92, -B * .36)]), ('.x', [(-A * .25, B * .12), (A, -B)])]
    if c == 'L': return [('xx', [(-A, B), (-A, -B), (A, -B)])]
    if c == 'M': return [('xx', [(-A, -B), (-A, B)]), ('xx', [(A, -B), (A, B)]), ('xx', [(-A * .98, B), (0, -B * .45), (A * .98, B)])]
    if c == 'N': return [('xx', [(-A, -B), (-A, B)]), ('xx', [(A, -B), (A, B)]), ('xx', [(-A * .94, B), (A * .94, -B)])]
    if c == 'P': u = B * .53; q = min(A, u); return [('xx', [(-A, -B), (-A, B)]), ('..', [(-A, B), (A - q, B)] + arc(A - q, B - u, q, u, 90, -90) + [(-A, B - 2 * u)])]
    if c == 'Q': return [('o', ring), ('.x', [(A * .22, -B * .56), (A * 1.02, -B * 1.04)])]
    if c == 'R':
        u = B * .505; q = min(A * .97, u); y = B - 2 * u
        return [('xx', [(-A, -B), (-A, B)]), ('..', [(-A, B), (A * .95 - q, B)] + arc(A * .95 - q, B - u, q, u, 90, -90) + [(-A, y)]), ('.x', bez((A * .02, y), (A * .55, -B * .10), (A * .74, -B * .52), (A, -B)))]
    if c == 'S':
        y = B * .06; u, d = (B - y) / 2, (B + y) / 2
        return [('..', arc(0, B - u, A * .95, u, 10, 180) + bez((-A * .95, B - u), (-A * .92, y * 1.2), (0, y * 1.6), (A, -y * 1.2), (A, y - d))[1:-1] + arc(0, y - d, A, d, 0, -172))]
    if c == 'T': return [('xx', [(-A, B), (A, B)]), ('xx', [(0, B), (0, -B)])]
    if c == 'U': return [('xx', [(-A, B)] + arc(0, L, A, r, 180, 360) + [(A, B)])]
    if c == 'V': return [('xx', [(-A * 1.04, B), (0, -B * 1.06), (A * 1.04, B)])]
    if c == 'W': return [('xx', [(-A * 1.05, B), (-A * .56, -B * 1.02), (0, B * .62), (A * .56, -B * 1.02), (A * 1.05, B)])]
    if c == 'X': return [('xx', [(-A, -B), (A, B)]), ('xx', [(-A, B), (A, -B)])]
    if c == 'Y': return [('x.', [(-A, B), (0, -B * .06)]), ('x.', [(A, B), (0, -B * .06)]), ('.x', [(0, 0), (0, -B)])]
    if c == 'Z': return [('xx', [(-A, B), (A * .97, B), (-A * .97, -B), (A, -B)])]
    if c == '&': return [('..', [(A, -B)] + bez((A * .6, -B * .55), (-A * .9, B * .45), (-A * .75, B), (0, B)) + bez((0, B), (A * .8, B), (A * .7, B * .35), (-A * .2, B * .1)) + bez((-A * .2, B * .1), (-A * 1.2, -B * .3), (-A * .9, -B), (-A * .1, -B)) + bez((-A * .1, -B), (A * .6, -B), (A * .9, -B * .5), (A, -B * .1)))]
    if c in '()': P = bez((A * .5, B), (-A * .7, B * .5), (-A * .7, -B * .5), (A * .5, -B)); return [('..', P if c == '(' else [(-x, y) for x, y in P])]
    if c == '/': return [('xx', [(-A, -B), (A, B)])]
    raise KeyError(c)


def poly(c, w, h, t, soft=None):
    """soft = how round the press leaves the corners (mm)"""
    if c == '-':      # (the dash of the big line: 21 x 10.5 mm)
        g = box(-w * .26, -t * .57, w * .26, t * .57)
    elif c == '.':
        g = box(-t * .6, -h / 2, t * .6, -h / 2 + t * 1.15)
    else:
        if c == '1' and w < 30: w *= .62      # (BGO-11: the small one is narrow)
        t *= {'W': .8, 'M': .86, '&': .8, 'Q': .92}.get(c, 1.) if h > 30 or w < 15 else {'3': .92, '6': .88, '8': .88, '9': .88, 'M': .86, 'W': .8}.get(c, 1.)
        out = []
        for ends, P in strokes(c, (w - t) / 2, (h - t) / 2, t):
            P = [p for i, p in enumerate(P) if i == 0 or math.dist(p, P[i - 1]) > .001]
            if ends == 'o': out.append(LineString(P + P[:2]).buffer(t / 2, cap_style='flat', join_style='mitre', mitre_limit=2.4)); continue
            for k, i, j in ((0, 0, 1), (1, -1, -2)):
                if ends[k] == 'x':
                    d = math.dist(P[i], P[j]); P[i] = tuple(p + (p - q) / d * t * 1.2 for p, q in zip(P[i], P[j]))
            out.append(LineString(P).buffer(t / 2, cap_style='flat', join_style='mitre', mitre_limit=5))
        g = unary_union(out).intersection(box(-w / 2, -h / 2, w / 2, h / 2))
    s = t * .15 if soft is None else soft
    g = g.buffer(.02).buffer(-.02)
    g = g.buffer(-s, quad_segs=24).buffer(2 * s, quad_segs=24).buffer(-s, quad_segs=24)       # (no sharp corner outside, none inside)
    if g.geom_type != 'Polygon': g = max(g.geoms, key=lambda q: q.area)
    return Polygon(g.exterior, [i for i in g.interiors if Polygon(i).area > t * t * .12])

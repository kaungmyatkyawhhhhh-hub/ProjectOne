"""ss31_solid.py (31 Dec 2026): the invisible floors, ramps and walls of the three stairs. boxes(k) -> [e, d, y, half e, half height, half d, tilt degrees] in metres in the
frame of ss31_geo; the walk is one closed line of tops from the pavement to the platform. python ss31_solid.py tests that line."""
import math
import numpy as np
from ss31_geo import Place
import ss31_east as ea, ss31_north as no, ss31_west as we
from ss31_yard import edge


def slab(e0, e1, a, b, th=.5):
    """a floor whose TOP runs from a = (d, y) nearer the road to b = (d, y) up the hill"""
    L = math.dist(a, b); t = math.atan2(b[1] - a[1], a[0] - b[0]); m = ((a[0] + b[0]) / 2 - math.sin(t) * th, (a[1] + b[1]) / 2 - math.cos(t) * th); return [(e0 + e1) / 2, m[0], m[1], (e1 - e0) / 2, th, L / 2 + .04, math.degrees(t)]


def wall(e0, e1, d0, d1, y0, y1): return [(e0 + e1) / 2, (d0 + d1) / 2, (y0 + y1) / 2, (e1 - e0) / 2, (y1 - y0) / 2, (d1 - d0) / 2, 0]


def flights(p):
    """(d nearer road, d up hill, y below, y above) of every flight of steps, from the step list"""
    F = []; run = None
    for (a, b, l), (a2, b2, l2) in zip(p.steps, p.steps[1:]):
        if l2 - l < .01: continue
        if run and a2 - run[1] < .45: run[1], run[3] = a2, l2
        else:
            if run: F.append(run)
            run = [a2, a2, l, l2]
    return F + [run]


def walk(p, front):
    """tops (d, y) from the street to the platform; front = the points before the first flight"""
    P = list(front)
    for a, b, ya, yb in flights(p): P += [(-(a - .34), ya), (-b, yb)]
    return P + [(-p.L, P[-1][1])]


def boxes(k):
    p = Place(k); g = dict(E=ea, N=no, W=we)[k]; W = p.WALL - .2; O = []; S = lambda *a: O.append(slab(*a))
    fr = dict(E=[(1.5, ea.FOOT), (-2.6 - .3, 0)], N=[(3.0, no.Y0), (-.8 - .33, 0)], W=[(5.0, we.G), (.5 - .35, 0)])[k]; P = walk(p, fr); gap = (-76.6, -91.5) if k == "E" else None
    for i, (a, b) in enumerate(zip(P, P[1:])):
        w = W if i else dict(E=3.75, N=6.0, W=8.2)[k]
        if i == 1: w = dict(E=9.7, N=10.3, W=7.6)[k]; S(-w, w, a, (p.runs[0][0], 0)); a = (p.runs[0][0], 0); w = W
        if a[0] - b[0] < .02 and abs(a[1] - b[1]) < .02: continue
        if gap and a[0] > gap[0] and b[0] < gap[1]: S(-8.4, 8.4, a, (gap[0] - .5, a[1])); S(-8.4, 8.4, (gap[1] + .5, b[1]), b); continue
        S(-w, w, a, b)
    for r in p.secs:                                       # outer walls and the edge of the raised side floors
        for d1, d0, lo, hi in r:
            for s in (1, -1): O.append(wall(*sorted((s * (p.WALL - .2), s * (p.WALL + .02))), d0, d1, lo - .5, hi + 4.3))
    for e, d, y, sc in g.LIONS: O.append([e, d - .2 * sc, y + 4.6 * sc, 2.3 * sc, 4.8 * sc, 3.6 * sc, 0])
    for s in (1, -1):
        q = lambda a, b, *r: O.append(wall(*sorted((s * a, s * b)), *r))
        if k == "E":
            S(-3.75, 3.75, (1.65, ea.FOOT), (1.4, ea.FOOT)) if s > 0 else None
            q(3.75, 4.3, -2.6, 1.3, -3.1, .4); q(3.75, 9.7, -2.9, -2.6, -3.1, 1.2); q(9.42, 9.7, -21, -2.6, -3.4, 1.3); q(5.5, 9.7, 1.15, 1.45, -2.8, .2); q(8.2, 9.7, -21, -20.7, 0, 3)
            q(8.2, 8.4, -21, -9.2, 0, 4.7); [q(*a, -9.7, -9.2, 0, 4.7) for a in ((4.6, 5.45), (7.75, 8.4), (5.45, 7.75))]; [q(2.45, 3.05, d - .3, d + .3, 0, 5) for d in (-7.0, -9.9)]; S(*sorted((s * 3.75, s * 9.7)), (1.6, ea.FOOT + .1), (-2.6, ea.FOOT + .1))
        if k == "N":
            q(6.0, 6.45, .4, 3.1, -2.4, .3); q(10.1, 10.33, -10, .4, -2.9, 1.0); q(9.15, 10.3, -10, -9.75, 0, 4.4); O.append(wall(s * 5.35 - 2.75, s * 5.35 + 2.75, 3.5, 10.7, -3, -.95)); S(*sorted((s * 6.0, s * 10.3)), (3.05, no.Y0), (.4, no.Y0))
            [q(e - .33, e + .33, d - .33, d + .33, 0, 5) for e in (2.9, 6.2, 9.6) for d in (-1.0, -5.0, -9.0)]
        if k == "W":
            q(8.85, 9.75, -3.8, 5.1, -2.8, 0.6); O.append(wall(s * 14.6 - 4.3, s * 14.6 + 4.3, -7.8, 2.35, -3, -.62)); q(7.4, 7.7, -18, -3.6, -1, 9); q(2.25, 4.25, -1.6, 0, 0, 9); q(4.25, 6.0, -2.6, -.6, 0, 9); q(6.0, 7.7, -3.6, -1.5, 0, 9); q(5.8, 7.7, -18, -17.5, 0, 9); [q(3.3, 3.9, d - .3, d + .3, 0, 8) for d in (-5, -9, -13, -17)]
    if k == "N":
        for e in np.arange(-11, 8.2, 1.0):                  # the court falls towards the street, one strip a metre
            m = min(e + .5, 8.1); de, ye = edge("N", m); S(e, min(e + 1, 8.2), (de + .1, ye), (3.0, no.Y0))
        P = lambda e: (e, edge("N", e)[0] - .5, edge("N", e)[1]); O.append(wall(-11.3, -11, .4, 9, -2.9, 0))
        for a, b in zip((-10.7, -8.6, -6.3, 2.0, 4.0, 6.0), (-8.6, -6.3, -4.0, 4.0, 6.0, 7.9)): (e0, d0, y0), (e1, d1, y1) = P(a), P(b); O.append([(e0 + e1) / 2, (d0 + d1) / 2, (y0 + y1) / 2 + .9, math.dist((e0, d0), (e1, d1)) / 2, 1.2, .12, 0, math.degrees(math.atan2(d1 - d0, e1 - e0))])
        O.append(wall(8.5, 23.4, .8, 21.6, -3.4, -1.56)); [O.append(wall(*w, -3.4, -1.15)) for w in ((8.5, 23.4, 21.05, 21.6), (8.5, 23.4, .8, 1.35), (8.5, 9.05, .8, 21.6), (22.85, 23.4, .8, 21.6))]
    if k == "W":
        for e in np.arange(-20.5, 20.5, 1.5):
            m = e + .75; de, ye = edge("W", m); S(e, min(e + 1.5, 20.5), (de + .1, ye), (4.95 if abs(m) < 9.7 else -7.6, we.G))
    return [[round(float(v), 3) for v in (b + [0] * (8 - len(b)))] for b in O], P if k != "N" else walk(p, fr), p


if __name__ == "__main__":
    for k in "ENW":
        O, P, p = boxes(k); worst = 0
        def tops(e, d):                                       # height of the highest floor box under a person at (e, d) whose body is not inside a wall
            r = []
            for b in O:
                if b[7] or b[4] > .51: continue
                t = math.radians(b[6]); n = (math.sin(t), math.cos(t)); y = b[2] + b[4] / n[1] - (d - b[1]) * math.tan(t); l = (d - b[1]) * math.cos(t) - (y - b[2]) * math.sin(t)
                if abs(e - b[0]) <= b[3] + .001 and abs(l) <= b[5] + .001: r.append(y)
            return max(r) if r else None
        fl = lambda d: p.floor(d)
        for e in (-2.0, 0.0, 2.0):
            last = None; d0 = edge(k, e)[0]
            for d in np.arange(d0 - .05, -p.L + .1, -.25):
                y = tops(e, d); inroad = k == "E" and -91 < d < -77.1
                if inroad: last = None; continue
                if y is None: print(k, "HOLE at e %.1f d %.1f" % (e, d)); continue
                if last is not None: worst = max(worst, abs(y - last))
                last = y
                q = fl(d)
                if d < p.runs[0][0] and q is not None and not -.45 < y - q < .3: print(k, "floor and box differ at", round(d, 1), round(y - q, 2))
        print(k, "boxes", len(O), "biggest step on the walk %.2f m" % worst, "start %.2f pavement %.2f, end y %.2f" % (tops(0, edge(k, 0)[0] - .05), edge(k, 0)[1], p.y + tops(0, -p.L + .1) * 3))

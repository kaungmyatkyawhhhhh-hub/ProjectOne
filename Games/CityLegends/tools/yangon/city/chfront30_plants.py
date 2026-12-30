"""chfront30: royal palms (2) and clipped umbrella trees (3) as meshes; foot of the trunk = 0, 0, 0; picture plants.png"""
import math, random
import numpy as np
from glb import Mesh
WH = (255, 255, 255)
def V(*a): return np.array(a, float)
def unit(v): return v / max(np.linalg.norm(v), 1e-9)
def uv(x, y): return (x / 1024, y / 1024)


def face(m, P, U, out=None, both=True, under=None):
    """a quad; out = the soft normal per corner (from the crown's middle); each side gets its own copy, its normal never points past the viewer"""
    for back in ((0, 1) if both else (0,)):
        o = [0, 1, 2, 3] if not back else [3, 2, 1, 0]; p = [P[i] for i in o]; f = unit(np.cross(p[1] - p[0], p[2] - p[0]) + np.cross(p[2] - p[0], p[3] - p[0])); n = None
        if out is not None:
            n = []
            for i in o: d = float(np.dot(out[i], f)); n.append(tuple(unit(out[i] + f * (max(0, .12 - d) + .15))))
        T = under if under and f[1] < 0 else U; m.quad(*[tuple(q) for q in p], *[T[i] for i in o], WH, n)


def tube(m, path, rad, sides, u, v, lean=0):
    """rings along a path; u = texture x per ring, v = (row, row) round the tube; open ends are buried"""
    rings = []
    for c, r in zip(path, rad): rings.append([c + V(math.cos(a) * r, 0, math.sin(a) * r) for a in [2 * math.pi * k / sides for k in range(sides + 1)]])
    for i in range(len(path) - 1):
        for k in range(sides):
            P = [rings[i][k + 1], rings[i][k], rings[i + 1][k], rings[i + 1][k + 1]]; w = [v[0] + (v[1] - v[0]) * (k + 1) / sides, v[0] + (v[1] - v[0]) * k / sides]
            slope = (rad[i] - rad[i + 1]) / max(path[i + 1][1] - path[i][1], .01); mid = [path[i], path[i], path[i + 1], path[i + 1]]
            N = [tuple(unit(unit((p - q) * V(1, 0, 1)) + V(0, slope, 0))) for p, q in zip(P, mid)]
            m.quad(*[tuple(p) for p in P], uv(u[i], w[0]), uv(u[i], w[1]), uv(u[i + 1], w[1]), uv(u[i + 1], w[0]), WH, N)


def frond(m, base, az, el, length, bend, core, seg, width, twist, wings):
    """a feather leaf that arches over; wings = (which side, angle to the leaf's plane, width share, picture row)"""
    d0 = V(math.cos(az), 0, math.sin(az)); side = V(-math.sin(az), 0, math.cos(az)); p = base.copy(); pts, ups = [p], []
    for i in range(seg + 1):
        t = i / seg; a = el - bend * t ** 1.25; d = d0 * math.cos(a) + V(0, 1, 0) * math.sin(a); ups.append((unit(np.cross(d, side)) * -1 if np.cross(d, side)[1] < 0 else unit(np.cross(d, side)), d)); 
        if i < seg: p = p + d * length / seg; pts.append(p)
    for s, ang, w, row in wings:
        E = []
        for i, (q, (n, d)) in enumerate(zip(pts, ups)):
            tw = twist * i / seg; sd = unit(side * math.cos(tw) + n * math.sin(tw)); nn = unit(np.cross(sd, d)); nn = nn if np.dot(nn, n) > 0 else -nn
            E.append(q + (sd * s * math.cos(ang) + nn * math.sin(ang)) * width * w)
        for i in range(seg):
            P = [pts[i], pts[i + 1], E[i + 1], E[i]]; a, b = 1020 * i / seg + 2, 1020 * (i + 1) / seg + 2; U, G = [[uv(a, o + 174), uv(b, o + 174), uv(b, o + 2), uv(a, o + 2)] for o in (row, 0)]        # G: seen from below the sun shines through
            face(m, P, U, [unit(unit(q - core) + V(0, .9, 0)) for q in P], under=G)


def palm(tall, seed):
    r = random.Random(seed); m = Mesh()
    if tall: H, S, prof, L, W, n = 14.6, 4.6, [(0, .80), (.8, .66), (4, .74), (8, .84), (11.6, .76), (13.8, .52), (14.6, .47)], 9.8, 2.3, 13
    else: H, S, prof, L, W, n = 11.4, 3.3, [(0, .62), (.7, .44), (4.5, .42), (8.5, .38), (11.4, .31)], 7.9, 2.0, 11
    bow = lambda y: V(.35 * math.sin(y / H * 1.6) * (1 if tall else 1.4) - (0 if tall else .1), y, 0) - V(0, 0, 0); s = 8 if tall else 7
    tube(m, [bow(y) for y, _ in prof], [q for _, q in prof], s, [8 + 1008 * y / H for y, _ in prof], (834, 930))
    neck = [(H - .06, prof[-1][1] * 1.13), (H + S * .3, prof[-1][1] * 1.02), (H + S * .75, prof[-1][1] * .72), (H + S, prof[-1][1] * .5)]
    tube(m, [bow(H) + V(0, y - H, 0) for y, _ in neck], [q for _, q in neck], s, [6, 160, 380, 500], (950, 1016)); top = bow(H) + V(0, S - .25, 0); core = top + V(0, 1.2, 0)
    for i in range(n):
        k = i / (n - 1); el = math.radians(76 - 70 * k ** .9 + r.uniform(-9, 9)); az = i * 2.39996 + r.uniform(-.4, .4) + seed; l = L * r.uniform(.82, 1.06) * (1 - .10 * (1 - k)); bend = math.radians(46 + 38 * k + r.uniform(-14, 14))
        sun = 0 if k < .8 else 184; j = lambda: r.uniform(-.28, .28); w = [(1, .12 + j(), 1, sun), (-1, .12 + j(), .94, sun), (1, -.95 + j(), .88, 184 - sun), (-1, -.95 + j(), .96, 184)] if i else [(1, .9, .3, 0), (-1, .9, .3, 0)]
        frond(m, top + V(math.cos(az), 0, math.sin(az)) * .12 - V(0, .5 * k, 0), az, el if i else 1.5, l if i else l * .72, bend if i else .12, core, 6 if tall else 6, W, r.uniform(-.8, .8), w)
    return m


def clipped(width, stems, seed):
    r = random.Random(seed); m = Mesh(); a, b, y0, h = width / 2 - .20, width * .38, 6.55, 2.75; K = 14
    prof = [(0, 1.0), (.50, .98), (.80, .84), (.98, .55), (.95, .25), (.70, .04), (0, .10)]; row = [372, 420, 470, 524, 570, 604, 620]; ph = [r.uniform(0, 6.28) for _ in range(4)]
    lump = lambda t: 1 + .07 * math.sin(3 * t + ph[0]) + .05 * math.sin(5 * t + ph[1]); rise = lambda t, q: .16 * math.sin(2 * t + ph[2]) * q + .10 * math.sin(4 * t + ph[3]) * q
    pt = lambda t, i: V(math.cos(t) * prof[i][0] * a * lump(t), y0 + h * prof[i][1] + rise(t, min(1, prof[i][0] * 1.4)), math.sin(t) * prof[i][0] * b * lump(t)); mid = V(0, y0 + h * .35, 0)
    nor = lambda p: unit((p - mid) * V(1 / a, 1.5 / h, 1 / b))
    for k in range(K):
        t0, t1 = 2 * math.pi * k / K, 2 * math.pi * (k + 1) / K; u0, u1 = 1024 * k / K, 1024 * (k + 1) / K
        for i in range(6):
            P = [pt(t1, i), pt(t0, i), pt(t0, i + 1), pt(t1, i + 1)]; N = [tuple(nor(p)) for p in P]; U = [uv(u1, row[i]), uv(u0, row[i]), uv(u0, row[i + 1]), uv(u1, row[i + 1])]
            if i < 2: U = [uv(512 + p[0] * 38, 446 + p[2] / b * 74) for p in P]     # the flat top: laid on from above, or the leaves would run to a star
            P = [tuple(p) for p in P]; m.tri(P[0], P[2], P[1], U[0], U[2], U[1], WH, (N[0], N[2], N[1])); m.tri(P[0], P[3], P[2], U[0], U[3], U[2], WH, (N[0], N[3], N[2]))
    for j in range(96):                                 # loose bunches make the edge ragged: rim, shoulder, top, hanging under the rim
        t = j * 2.39996 + r.uniform(-.2, .2); kind = j % 8; i, pic = [(3, 0), (4, 2), (2, 1), (3, 2), (4, 3), (4, 2), (5, 4), (3, 1)][kind]; p = pt(t, i); o = nor(p); f = unit(o + V(r.uniform(-.25, .25), r.uniform(-.1, .25), r.uniform(-.25, .25)))
        x = unit(np.cross(V(0, 1, 0), f)); y = np.cross(f, x); g = r.uniform(-.5, .5); x, y = x * math.cos(g) + y * math.sin(g), y * math.cos(g) - x * math.sin(g); s = r.uniform(.55, .85); c = p + o * .06; q = pic * 204
        face(m, [c - x * s - y * s, c + x * s - y * s, c + x * s + y * s, c - x * s + y * s], [uv(q + 2, 822), uv(q + 190, 822), uv(q + 190, 634), uv(q + 2, 634)], [o] * 4)
    for x0, z0, x1, z1, q in stems:
        path = [V(x0, 0, z0), V(x0 * .8 + x1 * .2 + .12, 2.2, z0), V(x0 * .4 + x1 * .6 - .08, 4.4, (z0 + z1) / 2), V(x1, 7.4, z1)]; tube(m, path, [q * 1.25, q, q * .9, q * .7], 5, [520, 680, 840, 1016], (950, 1016))
    return m


def pieces():
    return [('palm_tall', palm(True, 3)), ('palm_young', palm(False, 8)),
            ('clip_a', clipped(8.6, [(-.7, 0, -1.7, .2, .17), (.6, .15, 1.6, -.2, .15), (.1, -.4, .2, -.9, .12)], 1)),
            ('clip_b', clipped(7.4, [(-.3, 0, -.9, .1, .19), (.45, .1, 1.3, .1, .14)], 2)),
            ('clip_c', clipped(9.8, [(-1.5, 0, -2.6, .1, .17), (-.9, .2, -.4, .3, .12), (1.2, 0, 2.5, -.1, .18), (.7, -.3, .8, -.9, .11)], 6))]

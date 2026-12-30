"""chfront30: fence piece, pier, double gate; middle of the foot = 0, 0, 0; length runs along x; picture iron.png (96 px = 1 stud on the long rows)"""
import math
from glb import Mesh
from chfront30_plants import V, unit, tube, WH
P = 1024 / 12 / 96                                       # one bar pattern: .889 studs
FOOT, WALL, RAIL, SPIKE = .42, 1.72, 4.47, .36           # rubble top, wall top, top rail, spike over the rail
def uv(x, y): return (x / 1024, y / 1024)


def box(m, a, b, row, skip='', u0=0., k=96., shade=1.):
    """a box with one picture row; skip letters: - + z faces 'nf', ends 'lr', top 't', bottom 'b' (corner colours carry soft shade for the pier only)"""
    x0, y0, z0 = a; x1, y1, z1 = b; v0, v1 = row; L = (x1 - x0) * k; D = (z1 - z0) * k; u = lambda q: u0 + q; c = lambda s: tuple(int(255 * shade * s) for _ in 'rgb')
    def q(p, U, s): m.quad(*p, *[uv(*e) for e in U], c(s))
    if 'f' not in skip: q([(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], [(u(0), v1), (u(L), v1), (u(L), v0), (u(0), v0)], 1)
    if 'n' not in skip: q([(x1, y0, z0), (x0, y0, z0), (x0, y1, z0), (x1, y1, z0)], [(u(0), v1), (u(L), v1), (u(L), v0), (u(0), v0)], 1)
    if 'r' not in skip: q([(x1, y0, z1), (x1, y0, z0), (x1, y1, z0), (x1, y1, z1)], [(u(0), v1), (u(D), v1), (u(D), v0), (u(0), v0)], 1)
    if 'l' not in skip: q([(x0, y0, z0), (x0, y0, z1), (x0, y1, z1), (x0, y1, z0)], [(u(0), v1), (u(D), v1), (u(D), v0), (u(0), v0)], 1)
    if 't' not in skip: q([(x0, y1, z1), (x1, y1, z1), (x1, y1, z0), (x0, y1, z0)], [(u(0), (v0 * .4 + v1 * .6)), (u(L), (v0 * .4 + v1 * .6)), (u(L), v0), (u(0), v0)], 1)
    if 'b' not in skip: q([(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], [(u(0), v0), (u(L), v0), (u(L), v1), (u(0), v1)], .7)


def bars(m, x0, n, y0, y1):
    """n patterns of bars from x0: a flat see-through strip, once for each side, .03 apart; the picture's upper edge sits behind the top rail"""
    x1 = x0 + n * P; v1 = 4 + (y1 - y0) * 96
    for z, s in ((.015, 1), (-.015, -1)):
        a, b = (x0, x1) if s > 0 else (x1, x0); ua, ub = (0, n * 1024 / 12) if s > 0 else (n * 1024 / 12, 0)
        m.quad((a, y0, z), (b, y0, z), (b, y1, z), (a, y1, z), uv(ua, v1), uv(ub, v1), uv(ub, 4), uv(ua, 4), WH)


def spikes(m, x0, n, y):
    """a pointed tip on every middle bar and a smaller one on every narrow arch: real four-sided points"""
    for i in range(2 * n):
        x = x0 + (i + .5) * P / 2; big = i % 2 == 0; x = x0 + (i // 2 + .5) * P if big else x0 + (i // 2 + 1) * P
        if not big and i == 2 * n - 1: x -= .06
        r, h = (.062, SPIKE) if big else (.05, SPIKE * .72); c = [(x + r, y, 0), (x, y, -r), (x - r, y, 0), (x, y, r)]
        for k in range(4): m.tri(c[k], c[(k + 1) % 4], (x, y + h, 0), uv(300, 560), uv(306, 560), uv(303, 545), WH)


def fence(n=27):
    m = Mesh(); L = n * P; a, b = -L / 2, L / 2
    box(m, (a, 0, -.56), (b, FOOT, .56), (474, 526), 'b'); box(m, (a, FOOT, -.46), (b, .92, .46), (410, 462), 'bt'); box(m, (a, .92, -.48), (b, 1.40, .48), (330, 396), 't'); box(m, (a, 1.40, -.55), (b, WALL, .55), (282, 312))
    bars(m, a, n, WALL - .03, RAIL); I = (540, 556)
    box(m, (a, RAIL - .05, -.05), (b, RAIL + .05, .05), I, 'lr'); box(m, (a, WALL + .24, -.045), (b, WALL + .33, .045), I, 'lr'); spikes(m, a, n, RAIL + .05)
    return m


def pier():
    """white square pillar with a brown foot, a thin step and a low pointed cap; closed, so it may also be used without see-through"""
    m = Mesh(); w = .84; W2 = (620, 1010)
    box(m, (-w - .10, 0, -w - .10), (w + .10, FOOT, w + .10), (474, 526), 'b', 40); box(m, (-w - .02, FOOT, -w - .02), (w + .02, .95, w + .02), (410, 462), 'bt', 90)
    box(m, (-w, .95, -w), (w, 5.0, w), W2, 'bt', 6, 96, 1.); box(m, (-w - .09, 5.0, -w - .09), (w + .09, 5.22, w + .09), (760, 782), '', 300); box(m, (-w - .01, 5.22, -w - .01), (w + .01, 5.42, w + .01), (800, 820), 'bt', 300)
    e = w + .01; T = (0, 5.86, 0); c = [(-e, 5.42, e), (e, 5.42, e), (e, 5.42, -e), (-e, 5.42, -e)]
    for k in range(4): m.tri(c[k], c[(k + 1) % 4], T, uv(300, 930), uv(500, 930), uv(400, 840), (WH, WH)[k % 2])
    lit = lambda y: .80 + .20 * min(1, y / 1.6) if y < 4.9 else 1.                 # soft shade towards the ground, in the corner colours (only seen without a SurfaceAppearance)
    m.C = [tuple(int(c * lit(p[1]) * (.86 if 4.99 < p[1] < 5.01 else 1)) for c in col) for p, col in zip(m.P, m.C)]
    return m


def gate():
    """two leaves of five patterns, a closed panel below, a round post at each end"""
    m = Mesh(); I = (540, 596); g, lo, hi = .05, .18, 1.62
    for s in (-1, 1):
        a, b = (g, g + 5 * P) if s > 0 else (-g - 5 * P, -g)
        box(m, (a, lo, -.06), (b, hi, .06), (604, 730), '', 232 + (0 if s < 0 else 330), 88); bars(m, a, 5, hi - .03, RAIL); spikes(m, a, 5, RAIL + .05)
        box(m, (a, RAIL - .05, -.05), (b, RAIL + .05, .05), I, 'lr'); box(m, (a, hi + .24, -.045), (b, hi + .33, .045), I, 'lr')
        for x in (a + .05, b - .05): box(m, (x - .055, hi - .02, -.07), (x + .055, RAIL - .06, .07), I, 'bt', 200)
        x = s * (g + 5 * P + .30); tube(m, [V(x, 0, 0), V(x, 4.62, 0)], [.19, .19], 8, [100, 540], (540, 596))
        for k in range(8):
            t = lambda q: 2 * math.pi * q / 8; p = lambda q: (x + .19 * math.cos(t(q)), 4.62, .19 * math.sin(t(q))); m.tri(p(k + 1), p(k), (x, 4.74, 0), uv(300, 560), uv(306, 560), uv(303, 545), WH)
    return m


def pieces(): return [('fence', fence()), ('fence_half', fence(14)), ('pier', pier()), ('gate', gate())]

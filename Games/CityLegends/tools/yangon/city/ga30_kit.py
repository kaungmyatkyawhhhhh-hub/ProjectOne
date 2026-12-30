"""ga30_kit.py (31 Dec 2026): frame, atlas cells and small shapes for Green Auto Car Sale Center (green_auto30.py).
Local frame, studs: u = right along the front as the road sees it, y = up from the floor, v = toward the road. Front line v = 0."""
import math, os, sys
import shapely
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from glb import Mesh

O = (31001.715, 28506.837)                  # the front line, u = 0 (old showroom's middle, 11 studs nearer to the road)
B = math.radians(27)
U, F = (-math.cos(B), -math.sin(B)), (math.sin(B), -math.cos(B))
YB = 61.05                                  # the building's floor level (world y)
UL, P = -7.0, 3.45                          # left end of the front, one fascia panel (1.15 m, from the photos)
WID = 10.9 * P
DEPTH = 50.0
SKEW = math.tan(math.radians(24))           # the shed runs back at a slant, as the plot does (both photos)
WHITE = (255, 255, 255)
# atlas cells: x0 y0 x1 y1 in 1024 (y down)
CELL = dict(conc=(0, 0, 512, 512), red=(512, 0, 1024, 512), brick=(0, 512, 512, 768), panel=(0, 768, 256, 1024), steel=(256, 768, 384, 1024),
            drain=(384, 768, 512, 1024), white=(512, 512, 768, 768), dark=(768, 512, 1024, 768), green=(512, 768, 768, 1024), coping=(768, 768, 1024, 1024))


def ground(u): return 60.93 - YB + .0096 * u   # forecourt and floor lie in the pavement's own slope


def W(p): return (O[0] + U[0] * p[0] + F[0] * p[2], YB + p[1], O[1] + U[1] * p[0] + F[1] * p[2])


def shed(a, y, d): return (UL + a - d * SKEW, y, -d)      # a across the front, d back into the shed


def uv(cell, s, t, pad=7):
    x0, y0, x1, y1 = CELL[cell]
    return ((x0 + pad + (x1 - x0 - 2 * pad) * s) / 1024, (y0 + pad + (y1 - y0 - 2 * pad) * t) / 1024)


class Kit:
    def __init__(s): s.m = Mesh()

    def quad(s, a, b, c, d, cell, r=(0, 0, 1, 1), col=WHITE):
        """a b c d counter-clockwise seen from outside, a = lower left; r = part of the cell (s0 t0 s1 t1, t down)"""
        s0, t0, s1, t1 = r
        s.m.quad(W(a), W(b), W(c), W(d), uv(cell, s0, t1), uv(cell, s1, t1), uv(cell, s1, t0), uv(cell, s0, t0), col)

    def raw(s, a, b, c, d, q, col=WHITE): s.m.quad(W(a), W(b), W(c), W(d), *q, col)

    def box(s, lo, hi, cell, col=WHITE, skip='', f=lambda u, y, v: (u, y, v), r=(0, 0, 1, 1)):
        """axis box; skip any of l r b t k f (left right bottom top back front); f bends the corners (the shed's slant)"""
        (x0, y0, z0), (x1, y1, z1) = lo, hi
        c = lambda i, j, k: f((x0, x1)[i], (y0, y1)[j], (z0, z1)[k])
        for n, q in dict(f=((0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)), k=((1, 0, 0), (0, 0, 0), (0, 1, 0), (1, 1, 0)), l=((0, 0, 0), (0, 0, 1), (0, 1, 1), (0, 1, 0)),
                         r=((1, 0, 1), (1, 0, 0), (1, 1, 0), (1, 1, 1)), t=((0, 1, 1), (1, 1, 1), (1, 1, 0), (0, 1, 0)), b=((0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1))).items():
            if n not in skip: s.quad(*[c(*i) for i in q], cell, r, col)

    def bar(s, p, q, w, h, cell='steel', col=WHITE, caps=False):
        """square bar from p to q: w across, h high"""
        d = [q[i] - p[i] for i in range(3)]; L = math.sqrt(sum(x * x for x in d)); d = [x / L for x in d]
        up = (0, 1, 0) if abs(d[1]) < .95 else (0, 0, 1)
        n = [d[1] * up[2] - d[2] * up[1], d[2] * up[0] - d[0] * up[2], d[0] * up[1] - d[1] * up[0]]; k = math.sqrt(sum(x * x for x in n)); n = [x / k for x in n]
        t = [n[1] * d[2] - n[2] * d[1], n[2] * d[0] - n[0] * d[2], n[0] * d[1] - n[1] * d[0]]
        ring = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        pt = lambda e, i: tuple(e[j] + n[j] * ring[i % 4][0] * w / 2 + t[j] * ring[i % 4][1] * h / 2 for j in range(3))
        for i in range(4): s.quad(pt(p, i + 1), pt(p, i), pt(q, i), pt(q, i + 1), cell, (0, 0, .5, min(1, L / 12)), col)
        if caps:
            s.quad(*[pt(p, i) for i in range(4)], cell, (0, 0, .3, .1), col); s.quad(*[pt(q, i) for i in (3, 2, 1, 0)], cell, (0, 0, .3, .1), col)

    def flat(s, poly, y, tile, col=WHITE, cell=None):
        """a level polygon (shapely, u v) seen from above; y(u, v) its height; uv = place / tile"""
        for g in shapely.get_parts(shapely.constrained_delaunay_triangles(poly)):
            c = list(shapely.orient_polygons(g).exterior.coords)[:3]
            c = [c[0], c[2], c[1]] if (W((c[1][0], 0, c[1][1]))[0] - W((c[0][0], 0, c[0][1]))[0]) * (W((c[2][0], 0, c[2][1]))[2] - W((c[0][0], 0, c[0][1]))[2]) - (W((c[1][0], 0, c[1][1]))[2] - W((c[0][0], 0, c[0][1]))[2]) * (W((c[2][0], 0, c[2][1]))[0] - W((c[0][0], 0, c[0][1]))[0]) > 0 else c
            t = [(b / tile, a / tile) if cell is None else uv(cell, *tile(a, b)) for a, b in c]
            s.m.tri(*[W((a, y(a, b), b)) for a, b in c], *t, col)

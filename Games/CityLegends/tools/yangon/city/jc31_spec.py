"""jc31_spec.py: where everything of Junction City stands. Own frame: u east along the Bogyoke Road front, v south, h over G = 33 (studs).
Sizes solved from the drone picture and the picture from the crossing (build/swarm31/junction_city/work/solve.py), outline from OpenStreetMap 481323871."""
import json, math, os
import numpy as np
import mc31_kit as K
from mc31_kit import g, quad, tri
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.join(HERE, "..", "..", ".."); MY = os.path.join(ROOT, "build", "swarm31", "junction_city")
K.ROW.clear(); K.ROW.update(gra=(2, 198), cre=(202, 398), whi=(402, 598), blk=(602, 698), pla=(702, 822), rib=(826, 1022)); K.UW.clear(); K.UW.update(gra=32., cre=64., whi=80., blk=60., pla=64., rib=64.)
_t = math.radians(1.45); A = np.array((34325.6, 43486.5)); E1 = np.array((math.cos(_t), math.sin(_t))); E2 = np.array((-E1[1], E1[0])); G = 33.; YAW = _t
R = np.random.default_rng(481); COLL = []


def P(u, v): return tuple(A + E1 * u + E2 * v)
def uv(x, z): d = np.array((x, z)) - A; return float(d @ E1), float(d @ E2)
def coll(u0, u1, v0, v1, h0, h1, pitch=0.): c = P((u0 + u1) / 2, (v0 + v1) / 2); COLL.append([c[0], G + (h0 + h1) / 2, c[1], u1 - u0, h1 - h0, v1 - v0, -YAW, pitch])


class Wall:
    """an upright plane from a to b (own frame); s along it, d out of it. The outside is on the left of a -> b (map, z down)... give n to be sure"""
    def __init__(s, a, b, n): s.a, s.b = np.array(P(*a)), np.array(P(*b)); s.L = math.dist(s.a, s.b); s.t = (s.b - s.a) / s.L; s.n = E1 * n[0] + E2 * n[1]
    def at(s, x, d, h): p = s.a + s.t * x + s.n * d; return (p[0], G + h, p[1])
    def face(s, k, s0, s1, h0, h1, d=0., row="cre", sh=1., off=0., uvq=None):
        if uvq is None: v0, v1 = [q / 1024 for q in K.ROW[row]]; a, b = (s0 + off) / K.UW[row], (s1 + off) / K.UW[row]; uvq = [(a, v0), (b, v0), (b, v1), (a, v1)]
        quad(k, s.at(s0, d, h1), s.at(s1, d, h1), s.at(s1, d, h0), s.at(s0, d, h0), (s.n[0], 0, s.n[1]), uvq, g(sh))
    def side(s, k, x, d0, d1, h0, h1, sgn, row="cre", sh=.8): v0, v1 = [q / 1024 for q in K.ROW[row]]; w = abs(d1 - d0) / K.UW[row]; quad(k, s.at(x, d0, h1), s.at(x, d1, h1), s.at(x, d1, h0), s.at(x, d0, h0), (s.t[0] * sgn, 0, s.t[1] * sgn), [(0, v0), (w, v0), (w, v1), (0, v1)], g(sh))
    def flat(s, k, s0, s1, d0, d1, h, up=True, row="cre", sh=1.): v0, v1 = [q / 1024 for q in K.ROW[row]]; m = (v0 + v1) / 2; w = min(.05, abs(d1 - d0) / 300); quad(k, s.at(s0, d0, h), s.at(s1, d0, h), s.at(s1, d1, h), s.at(s0, d1, h), (0, 1 if up else -1, 0), [(s0 / 64, m), (s1 / 64, m), (s1 / 64, m + w), (s0 / 64, m + w)], g(sh))
    def pier(s, k, s0, s1, h0, h1, d0, d1, row="cre", sh=1., ends=False):
        """a stone bar standing out of the wall: front and two cheeks (+ top and foot)"""
        s.face(k, s0, s1, h0, h1, d1, row, sh, off=float(R.integers(0, 60))); s.side(k, s0, d0, d1, h0, h1, -1, row, sh * .8); s.side(k, s1, d0, d1, h0, h1, 1, row, sh * .8)
        if ends: s.flat(k, s0, s1, d0, d1, h1, True, row, sh); s.flat(k, s0, s1, d0, d1, h0, False, row, sh * .55)
    def bar(s, k, s0, s1, h0, h1, d0, d1, row="cre", sh=1., cheeks=True):
        """a ledge along the wall: front, top, foot"""
        v0, v1 = [q / 1024 for q in K.ROW[row]]; w = min(1, (h1 - h0) / 12); s.face(k, s0, s1, h0, h1, d1, row, sh, uvq=[(s0 / 64, v0), (s1 / 64, v0), (s1 / 64, v0 + (v1 - v0) * w), (s0 / 64, v0 + (v1 - v0) * w)]); s.flat(k, s0, s1, d0, d1, h1, True, row, sh); s.flat(k, s0, s1, d0, d1, h0, False, row, sh * .5)
        if cheeks: s.side(k, s0, d0, d1, h0, h1, -1, row, sh * .85); s.side(k, s1, d0, d1, h0, h1, 1, row, sh * .85)
    def glass(s, k, s0, s1, h0, h1, rows, d=0., per=8, uw=48.):
        """panes; rows = picture rows to choose from; long walls are cut into runs with other rows so that nothing repeats"""
        x = s0
        while x < s1 - .01:
            m = min(s1, x + float(R.uniform(16, 40))); m = s1 if s1 - m < 6 else m; r = rows[int(R.integers(len(rows)))]; o = float(R.random()); a, b = o, o + (m - x) / uw; e = 1 / 2048
            s.face(k, x, m, h0, h1, d, uvq=[(a, r / per + e), (b, r / per + e), (b, (r + 1) / per - e), (a, (r + 1) / per - e)]); x = m
    def lit(s, s0, s1, h0, h1, row, d=.12, uw=48.): o = float(R.random()); e = 2 / 1024; s.face("LIT", s0, s1, h0, h1, d, uvq=[(o, row / 4 + e), (o + (s1 - s0) / uw, row / 4 + e), (o + (s1 - s0) / uw, (row + 1) / 4 - e), (o, (row + 1) / 4 - e)])


def flat(k, pts, h, up=True, row="pla", sh=.9):
    """a flat roof or ceiling from corners in the own frame"""
    m = sum(K.ROW[row]) / 2048; r = (K.ROW[row][1] - K.ROW[row][0]) / 2048 * .9; K.flat(k, [P(*p) for p in pts], G + h, up, lambda x, z: (x / 64, m + r * math.sin(z / 23)), g(sh))


def box(k, u0, u1, v0, v1, h0, h1, row="whi", faces="tnsew", sh=1.): c = P((u0 + u1) / 2, (v0 + v1) / 2); K.box(k, (c[0], G + h0, c[1]), u1 - u0, h1 - h0, v1 - v0, YAW, row, faces, sh)


_font = {}
def letters(text, wall, s, h, H, depth=.6, font="georgia.ttf", k="LET", d=0., weight=0.):
    """names in plain letters of a Windows typeface, standing out of a wall: s = middle, h = foot, H = capital height"""
    from matplotlib.textpath import TextPath; from matplotlib.font_manager import FontProperties; from shapely.geometry import Polygon; import shapely
    if (text, font) not in _font:
        t = TextPath((0, 0), text, 1, prop=FontProperties(fname="C:/Windows/Fonts/" + font)); T = None
        for q in t.to_polygons(closed_only=True): p = Polygon(q).buffer(0); T = p if T is None else T.symmetric_difference(p)
        _font[text, font] = T.simplify(.012)
    T = _font[text, font]; x0, _, x1, y1 = T.bounds; c = TextPath((0, 0), "H", 1, prop=FontProperties(fname="C:/Windows/Fonts/" + font)).get_extents().height; f = H / c; T = T.buffer(weight / f) if weight else T; m = (x0 + x1) / 2
    # reading direction: to the right for somebody who stands in front of the wall
    sg = 1 if wall.t[0] * wall.n[1] - wall.t[1] * wall.n[0] > 0 else -1; q = lambda x, y, e: wall.at(s + sg * (x - m) * f, d + e, h + y * f); w = [(.01, .02), (.02, .02), (.01, .04)]; W4 = [(.01, .02), (.02, .02), (.02, .04), (.01, .04)]
    for pg in getattr(T, "geoms", [T]):
        for t in shapely.constrained_delaunay_triangles(pg).geoms: tri(k, *[q(x, y, depth) for x, y in t.exterior.coords[:3]], (wall.n[0], 0, wall.n[1]), w)
        if depth > .3:
            for rg in [pg.exterior, *pg.interiors]:
                cc = list(rg.coords); ar = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(cc, cc[1:]))
                for a, b in zip(cc, cc[1:]):
                    nx, ny = (b[1] - a[1], a[0] - b[0]); nx, ny = (nx, ny) if ar > 0 else (-nx, -ny); nx, ny = (-nx, -ny) if rg is not pg.exterior else (nx, ny); quad(k, q(*a, 0), q(*b, 0), q(*b, depth), q(*a, depth), (wall.t[0] * sg * nx, ny, wall.t[1] * sg * nx), W4)
    return (x1 - x0) * f

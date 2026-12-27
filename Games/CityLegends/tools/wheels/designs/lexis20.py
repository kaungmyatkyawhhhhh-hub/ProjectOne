"""LFA: the factory 20 inch forged wheel. Five V-shaped pairs = ten arms, each a small roof: a sharp ridge near the inside of the V, a
narrow bevel down into the V and a broad one outwards that gets steeper towards the sunk hub. Dark polished grey, no separate lip.
Photos: https://commons.wikimedia.org/wiki/File:Lexus_LF-A_Wheels_(6176730207).jpg (front)
https://commons.wikimedia.org/wiki/File:2011_Lexus_LFA_Low.jpg (from the side, for the depth)"""

import numpy as np
from wheelkit import RX, Shape, Wheel, disc, ring, sink, smooth_line

INFO = dict(
    name="Lexis20",
    cars=["lexis_lfa"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=90,
    tyre_front=(0.265, 0.6935, 0.783),  # 265/35 R20
    tyre_rear=(0.305, 0.691, 0.786),  # 305/30 R20
    deep=0.0,
    paint=((112, 113, 116), 0.8, 0.27),
    cap_rgb=(22, 22, 24),
    bolt_rgb=(205, 206, 210),
    barrel_rgb=(58, 59, 61),
    caliper_rgb=(200, 20, 30),
    photo="Lexis20",
    valve=125,
    tol=0.0027,
)


def both(half):
    """a closed outline from its upper half"""
    return half + [(u, -s) for u, s in half[::-1] if s > 0]


def polar(pts):
    """(radius, degrees off the V's middle line) -> (u, s)"""
    return [(r * np.cos(np.radians(a)), r * np.sin(np.radians(a))) for r, a in pts]


def soft(pts, start=0):
    """a soft line through the points (from number `start` on): no kinks in the light along an arm"""
    p = [(u, s, 0.0) for u, s in pts]
    return pts[:start] + [(float(u), float(s)) for u, s, _ in smooth_line(p[start:])]


def press(depth):
    """push the metal back by a depth that changes from place to place (a `sink` whose slope is the drawing itself)"""
    return sink(Shape(lambda y, z: -depth(y, z)), 0.5, 0.5)


def flat_r(y, z, turn, m):
    """the radius of a circle made of 5 x `m` straight pieces, their corners ON the circle: the same along each piece. A rim drawn with it
    has all its mesh corners at the same angles, so its bands are clean strips and their light does not break (the light itself stays
    round, the maker blends it over the corners). The pieces are a hair uneven: with even ones the maker's thinning cannot tell a corner
    from the middle of a piece"""
    step = np.radians(72 / m)
    at = step * (np.arange(m) + 0.09 * np.sin(np.arange(m) * 2.4))  # where the corners are, in one fifth of the wheel
    at = np.append(at, at[0] + np.radians(72))
    t = np.mod(np.arctan2(z, y) - np.radians(turn) - at[0], np.radians(72)) + at[0]
    i = np.clip(np.searchsorted(at, t, side="right") - 1, 0, m - 1)
    half = (at[i + 1] - at[i]) / 2
    return np.hypot(y, z) * np.cos(t - at[i] - half) / np.cos(half)


def even(r, turn, m):
    """a disc with that outline"""
    return Shape(lambda y, z: flat_r(y, z, turn, m) - r)


def whole(shape, slack=0.0014):
    """the maker leaves out a thin triangle whose middle lies a hair outside the drawing, which tears a slit along an edge:
    let those count as metal (only where it asks point by point; the drawing's own line stays)"""

    def f(y, z):
        s = shape(y, z)
        return np.where((s > 0) & (s < slack), 0.0, s) if np.ndim(s) == 1 else s

    return Shape(f)


def own_bolts(w, r, turn, seat, prof, n=5):
    """bolts of the real size and shape (the kit's are a flat hexagon). prof: (height over the seat, radius at the corners, radius
    between them). Only this wheel gets them; the valve and every other wheel stay the kit's"""
    import math
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return  # (only the drawing is wanted)
    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut(info) if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)

    def nut(info):
        def fill(bm):
            x, an = RX - seat / w.sx, [i / 12 * math.tau for i in range(12)]
            for i in range(n):
                a = math.radians(turn) + i / n * math.tau
                at = lib.Matrix.Translation((x, r * math.cos(a), r * math.sin(a))) @ lib.Matrix.Rotation(a, 4, "X")
                lib.sub_mesh(bm, lambda b: lib.lathe(b, [(p[0] / w.sx, p[1]) for p in prof], 0, angles=an, radius=lambda k, j, q: prof[k][1 + j % 2]), at)
            w.lug = None  # (the kit then only draws the valve)
            lib.kit_nuts_piece(w, info)(bm)

        return fill

    w.own_nut = nut


def build(w):
    w.bowl([(0.10, 0.192), (0.18, 0.186), (0.265, 0.098), (0.33, 0.075), (0.37, 0.064), (0.45, 0.053), (0.60, 0.048), (0.93, 0.046), (0.975, 0.034), (1.0, 0.0)])
    # the opening inside a V
    inside = w.area(both([(0.449, 0.0)] + soft([(0.455, 0.040), (0.53, 0.097), (0.615, 0.158), (0.73, 0.232), (0.845, 0.297), (0.90, 0.327), (1.04, 0.40)])), round=0.012)
    # everything on the V's inner side of the ridge; the ridge runs as one line from the hub to the rim
    line = [(0.0, 0.050), (0.15, 0.052), (0.22, 0.054)] + polar([(0.30, 10.6), (0.35, 12.6), (0.40, 13.9), (0.45, 14.9), (0.50, 15.9), (0.56, 17.0), (0.653, 18.7), (0.782, 20.8), (0.916, 22.8), (0.985, 23.4), (1.08, 23.8)])
    ridge = w.area(both(soft(line)), round=0.006)
    # the arms' outer edge
    outside = w.area(both(soft([(0.0, 0.080), (0.17, 0.085), (0.25, 0.092), (0.30, 0.102), (0.35, 0.116), (0.40, 0.138), (0.45, 0.165), (0.51, 0.202), (0.571, 0.239), (0.666, 0.307), (0.759, 0.3745), (0.826, 0.4245), (0.88, 0.468), (1.0, 0.57)])), round=0.012)
    # (round every bolt a well is cut into the arms, so that the whole bolt shows)
    k = dict(turn=w.turn + 36)
    star = (((outside | disc(0.165)) - inside) & disc(0.96)).cut(w.hole(0.2105, 0, 0.061, **k), 0.025) - disc(0.12)
    face = star | (even(0.9985, w.turn, 14) - disc(0.930))

    falls = [(0.0, 0.0), (0.18, 0.015), (0.265, 0.085), (0.33, 0.115), (0.40, 0.125), (0.45, 0.10), (0.523, 0.066), (0.617, 0.052), (0.733, 0.038), (0.845, 0.029), (0.93, 0.018), (0.975, 0.0), (2.0, 0.0)]
    aux = Wheel(5)  # (only for the kit's kink-free line through depth points)
    aux.bowl([(r, d) for r, d in falls if 0 < r < 1])

    def roof(y, z):
        """how far the metal lies under the ridge"""
        r = np.hypot(y, z)
        a = ridge(y, z)  # + = beyond the ridge, outwards
        fade = np.clip((0.975 - r) / 0.045, 0, 1)
        # (hollow flanks: steep right beside the ridge, level at the arm's edge; that makes the ridge sharp)
        hollow = lambda t: 1 - (1 - np.clip(t, 0, 1)) ** 2  # noqa: E731
        out = np.maximum((RX - aux.bowl_x(r)) * aux.sx, 0) * hollow(a / (np.maximum(a, 0) + np.maximum(-outside(y, z), 0) + 1e-6))
        inn = 0.034 * fade * hollow(-a / (np.maximum(-a, 0) + np.maximum(inside(y, z), 0) + 1e-6))
        return np.maximum(out, inn)

    def skin(y, z):
        """the whole depth behind the rim's edge: the bowl and the roofs on it"""
        r = np.hypot(y, z)
        r = r + (flat_r(y, z, w.turn, 14) - r) * np.clip((r - 0.90) / 0.03, 0, 1)
        return (RX - w.bowl_x(r)) * w.sx + roof(y, z)

    # lines without depth, only so that the mesh has an edge where the metal bends
    lines = [Shape(lambda y, z: np.maximum(ridge(y, z), np.hypot(y, z) - 0.975)), disc(0.18), disc(0.265), disc(0.33), even(0.975, w.turn, 14)]
    # (the arms' sides end on one level behind; the maker's own limit for the brake would leave a step in them)
    side = lambda r: float(np.interp(r, [0.25, 0.33, 0.40, 0.45, 0.50, 0.60], [0.067, 0.060, 0.071, 0.097, 0.124, 0.130]))  # noqa: E731
    w.layer(whole(face), edge=0.009, bowl=[(0.0, 0.0), (1.0, 0.0)], wall=side, draft=0.10, relief=[press(skin)] + [sink(s, 0.0, 9.0) for s in lines])
    # the bolts' seats: a sunk collar round each, between them one sees the dark brake behind (no plate)
    w.layer(disc(0.170) | w.hole(0.2105, 0, 0.078, **k), bowl=[(0.08, 0.215), (0.30, 0.215)], edge=0.007, wall=0.07, draft=0.1, relief=[sink(w.hole(0.2105, 0, 0.060, **k), 0.039, 0.008)])
    # the second, sloping ring behind the rim's face
    w.layer(disc(0.945) - even(0.835, w.turn, 14), bowl=[(0.82, 0.232), (0.835, 0.224), (0.897, 0.180), (0.945, 0.172)], edge=0.008, wall=0.06, draft=0.1)
    w.bolts(r=0.2105, n=5, turn=w.turn + 36, level=0.100, size=0.047, style="round")
    # round chrome bolts, a six-pointed key in a deep dark ring
    c, h = 0.047, 0.060
    own_bolts(w, 0.2105, w.turn + 36, 0.258, [(-0.02, c, c), (h - 0.006, c, c), (h, c * 0.93, c * 0.93), (h, c * 0.70, c * 0.70), (h - 0.034, c * 0.66, c * 0.66), (h - 0.034, c * 0.46, c * 0.37), (h - 0.010, c * 0.46, c * 0.37), (h - 0.006, c * 0.38, c * 0.30), (h - 0.006, 0.001, 0.001)])
    w.cap(r=0.108, height=0.004, dome=0.006, ring=True)

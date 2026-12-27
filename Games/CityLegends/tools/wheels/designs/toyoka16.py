"""Chaser JZX100 Tourer V: the factory 16 inch wheel. Five broad, softly rounded spokes that bow outwards, five deep bolt wells between
them, a small flush cap. The spokes run into a silver dish; round it a band, one fine groove and a flat edge. Silver paint.
Photos: Yahoo auctions Japan, a set of factory wheels lying on the floor and two frontal ones
(auctions.c.yimg.jp ... i-img1198x898-1714803658zpcutf417915.jpg, i-img1200x900-17329461882491ichpwx25804.jpg)
Measured: the hub stands 0.07 IN FRONT of the rim's edge. The kit allows nothing in front of it, so here the hub is level with the edge
and the spokes keep half of their bow."""

import numpy as np
from wheelkit import RX, Shape, disc, ring, sink, smooth_line

INFO = dict(
    name="Toyoka16",
    cars=["toyoka_chaser"],
    repeats=5,
    spokes=5,
    bolts=5,
    machined=False,
    lip="painted",
    turn=116.8,
    tyre_front=(0.205, 0.632, 0.698),  # 205/55 R16
    tyre_rear=(0.225, 0.631, 0.699),  # 225/50 R16
    deep=0.03,
    paint=((190, 192, 196), 0.5, 0.36),
    cap_rgb=(178, 180, 184),
    cap_metal=0.5,
    bolt_rgb=(196, 198, 202),
    barrel_rgb=(205, 207, 211),
    caliper_rgb=(120, 118, 115),
    photo="Toyoka16",
    valve=81,
    tol=0.0023,
)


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


def whole(shape, slack=0.002):
    """the maker leaves out a thin triangle whose middle lies a hair outside the drawing, which tears a slit along an edge:
    let those count as metal (only where it asks point by point; the drawing's own line stays)"""

    def f(y, z):
        s = shape(y, z)
        return np.where((s > 0) & (s < slack), 0.0, s) if np.ndim(s) == 1 else s

    return Shape(f)


def acorn(c, high):
    """a closed six-sided wheel nut, its corners cut round, the top a little domed; c = its corners' radius"""
    return [(-0.02, c * 1.1, c * 1.1), (0.004, c * 1.1, c * 1.1), (0.009, c, c * 0.866), (high - 0.013, c, c * 0.866), (high - 0.006, c * 0.87, c * 0.83), (high - 0.001, c * 0.68, c * 0.68), (high + 0.003, c * 0.3, c * 0.3), (high + 0.004, 0.001, 0.001)]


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
    crown = ([0.10, 0.30, 0.45, 0.60, 0.75, 0.88, 0.95], [0.003, 0.005, 0.009, 0.014, 0.020, 0.030, 0.042])
    w.bowl(list(zip(*crown)))
    half = np.radians(180 / w.n)
    # the spoke's side as (radius, degrees off its middle line), read off the unrolled photos; the window is what lies between two of them
    edge = [(0.440, 34.0), (0.446, 28.0), (0.464, 23.5), (0.50, 19.6), (0.55, 17.0), (0.60, 15.2), (0.70, 13.7), (0.745, 13.5), (0.778, 15.2), (0.798, 18.5), (0.806, 23.5), (0.807, 34.0)]
    side = [(r * np.cos(half - np.radians(a)), r * np.sin(half - np.radians(a)), 0.0) for r, a in edge]
    side = [(u, s) for u, s, _ in smooth_line([(u, -s, 0.0) for u, s, _ in side[:1]] + side, 4)[4:]]  # (a soft line, level at the middle)
    window = w.area(side + [(u, -s) for u, s in side[::-1]], round=0.004, turn=w.turn + 36)
    # the spoke itself runs on under the rim: the same sides, never closing
    free = [(u, s) for u, s in side if np.hypot(u, s) < 0.745] + [(r * np.cos(half - np.radians(a)), r * np.sin(half - np.radians(a))) for r, a in ((0.80, 13.0), (0.85, 12.4), (0.95, 11.2), (1.15, 9.5))]
    body = disc(1.2).cut(w.area(free + [(u, -s) for u, s in free[::-1]], round=0.004, turn=w.turn + 36), 0.05)
    k = dict(n=5, turn=w.turn + 36)
    face = even(0.9985, w.turn, 15) - window - w.hole(0.259, 0, 0.084, **k) - disc(0.157)
    # rim and dish in one line from the outer edge inwards: flat edge, one fine groove, the band, the dish's slope and, from 0.85 on,
    # the steep silver inner wall that closes the windows
    rim = ([0.70, 0.807, 0.848, 0.880, 0.896, 0.906, 0.956, 0.966, 0.976, 1.0], [0.50, 0.228, 0.107, 0.056, 0.035, 0.024, 0.0045, 0.009, 0.001, 0.0])
    wide, drop, soft = ([0.55, 0.65, 0.71, 0.77, 0.85], [0.060, 0.067, 0.084, 0.115, 0.160]), ([0.60, 0.72, 0.85], [0.068, 0.070, 0.082]), ([0.82, 0.91], [0.080, 0.034])

    def parts(y, z):
        """depths behind the rim's edge: the spokes (their sides roll over; towards the rim wider and softer), the rim with its dish"""
        r = np.hypot(y, z)
        p = np.maximum(1 + body(y, z) / np.interp(r, *wide), 0)
        q = np.minimum(p, 1)
        t = np.clip((r - 0.70) / 0.10, 0, 1)
        t = t * t * (3 - 2 * t)
        # (a quarter circle ends in a cliff; near the rim an open curve, that runs on beyond the side, flows into the dish)
        curve = (1 - np.sqrt(1 - q * q) + 2 * (p - q)) * (1 - t) + (q * q + 2 * (p - q)) * t
        return (RX - w.bowl_x(r)) * w.sx + np.interp(r, *drop) * curve, np.interp(flat_r(y, z, w.turn, 15), *rim), p

    def depth(y, z):
        """one skin: whichever lies in front, with a soft hollow where they meet (so no line, no step)"""
        spoke, dish, _ = parts(y, z)
        k = np.interp(np.hypot(y, z), *soft)
        h = np.clip(0.5 + 0.5 * (dish - spoke) / k, 0, 1)
        return np.maximum(dish * (1 - h) + spoke * h - k * h * (1 - h), 0)

    def foot(q):
        """a line along the foot of the spoke's end"""

        def f(y, z):
            spoke, dish, _ = parts(y, z)
            return np.maximum.reduce([spoke - dish - q * np.interp(np.hypot(y, z), *soft), 0.72 - np.hypot(y, z), 0.014 - window(y, z)])

        return Shape(f)

    def along(q):
        """a line along the spoke where its side has rolled over by q (0 = still flat, 1 = its edge)"""

        def f(y, z):
            spoke, dish, p = parts(y, z)
            return np.maximum.reduce([0.1 * (p - q), spoke - dish + 0.028, 0.014 - window(y, z)])

        return Shape(f)

    # lines without depth, only so that the mesh has an edge where the metal bends
    lines = [foot(-0.6), foot(0.6)] + [along(q) for q in (0.08, 0.45, 0.8)] + [even(r, w.turn, 15) for r in (0.848, 0.906, 0.956, 0.966, 0.976)]
    # (the spokes' sides go down to the level where the inner wall ends)
    w.layer(whole(face), bowl=[(0.0, 0.0), (1.0, 0.0)], edge=0.014, wall=0.14, draft=0.12, relief=[press(depth)] + [sink(s, 0.0, 9.0) for s in lines])
    # the bottom of the bolt wells
    w.layer(disc(0.40), bowl=[(0.08, 0.172), (0.42, 0.172)], edge=0.004, wall=0.05, draft=0.1)
    w.bolts(r=0.259, n=5, turn=w.turn + 36, level=0.165, size=0.0549)
    own_bolts(w, 0.259, w.turn + 36, 0.170, acorn(0.0549, 0.112))  # (21 mm)
    w.cap(r=0.151, height=0.001, dome=0.0, ring=False)

"""Chaser JZX100 Tourer V: the factory 16 inch wheel. Five broad, softly rounded spokes that bow outwards, five deep bolt wells between
them, a small flush cap, a flat lip with one fine groove and a sunk ring behind it. Silver paint.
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
    barrel_rgb=(168, 170, 174),
    caliper_rgb=(120, 118, 115),
    photo="Toyoka16",
    valve=81,
    tol=0.0025,
)


def press(depth):
    """push the metal back by a depth that changes from place to place (a `sink` whose slope is the drawing itself)"""
    return sink(Shape(lambda y, z: -depth(y, z)), 0.5, 0.5)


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
    w.bowl([(0.10, 0.003), (0.30, 0.005), (0.45, 0.012), (0.60, 0.024), (0.75, 0.039), (0.88, 0.054), (0.95, 0.062)])
    half = np.radians(180 / w.n)
    # the spoke's side as (radius, degrees off its middle line), read off the unrolled photos; the window is what lies between two of them
    edge = [(0.440, 34.0), (0.446, 28.0), (0.464, 23.5), (0.50, 19.6), (0.55, 17.0), (0.60, 15.2), (0.70, 13.7), (0.77, 13.5), (0.815, 15.0), (0.840, 18.5), (0.849, 24.0), (0.850, 34.0)]
    side = [(r * np.cos(half - np.radians(a)), r * np.sin(half - np.radians(a)), 0.0) for r, a in edge]
    side = [(u, s) for u, s, _ in smooth_line([(u, -s, 0.0) for u, s, _ in side[:1]] + side, 4)[4:]]  # (a soft line, level at the middle)
    window = w.area(side + [(u, -s) for u, s in side[::-1]], round=0.004, turn=w.turn + 36)
    # the spoke's end is an arch just inside the lip
    arch = w.area([(0.0, 0.7), (0.70, 0.36), (0.775, 0.235), (0.835, 0.16), (0.878, 0.09), (0.904, 0.03), (0.904, -0.03), (0.878, -0.09), (0.835, -0.16), (0.775, -0.235), (0.70, -0.36), (0.0, -0.7)], round=0.09)
    k = dict(n=5, turn=w.turn + 36)
    body = (disc(0.906) & arch).cut(window, 0.05)
    face = disc(0.916) - window - w.hole(0.259, 0, 0.084, **k) - disc(0.157)
    # the sides roll over in a wide round edge; behind the spokes' ends lies the sloping ring that closes the windows
    wide, drop = 0.060, 0.068
    slope = ([0.60, 0.80, 0.840, 0.916], [0.60, 0.240, 0.155, 0.080])

    def parts(y, z):
        """how far behind the bowl: the round edge of the spokes, the sloping ring"""
        r, p = np.hypot(y, z), np.maximum(1 + body(y, z) / wide, 0)
        steep = drop * (1 - np.sqrt(np.clip(1 - p * p, 0, 1))) + 3 * wide * np.maximum(p - 1, 0)
        # (at the spoke's end the round edge stops at 0.8 and runs on straight, so that it flows into the ring)
        easy = np.where(p < 0.8, steep, drop * (0.4 + (p - 0.8) / 0.75))
        t = np.clip((r - 0.76) / 0.08, 0, 1)
        t = t * t * (3 - 2 * t)
        return steep * (1 - t) + easy * t, np.interp(r, *slope) - (RX - w.bowl_x(r)) * w.sx

    soft = 0.030

    def fall(y, z):
        spoke, well = parts(y, z)
        h = np.clip(0.5 + 0.5 * (well - spoke) / soft, 0, 1)  # (a soft corner where the two meet)
        return np.maximum(well * (1 - h) + spoke * h - soft * h * (1 - h), 0)

    def foot(q):
        """a line along the foot of the spoke's end"""

        def f(y, z):
            spoke, well = parts(y, z)
            return np.maximum.reduce([spoke - well - q, 0.70 - np.hypot(y, z), -0.026 - body(y, z), 0.014 - window(y, z)])

        return Shape(f)

    # lines without depth, only so that the mesh has an edge there: two at the foot of the spoke's end, two along the round edge
    lines = [foot(-0.018), foot(0.020)] + [Shape(lambda y, z, k=k: body(y, z) + k) for k in (0.016, 0.036)]
    w.layer(whole(face), edge=0.010, wall=0.09, draft=0.12, relief=[press(fall)] + [sink(s, 0.0, 9.0) for s in lines])
    lip = ring(0.916, 1.0)
    w.layer(lip, bowl=[(0.90, 0.017), (0.945, 0.002), (0.985, 0.0), (1.0, 0.0)], edge=0.014, wall=0.10, draft=0.45, relief=[sink(ring(0.960, 0.974), 0.0045, 0.0068)])
    # the bottom of the bolt wells
    w.layer(disc(0.40), bowl=[(0.08, 0.172), (0.42, 0.172)], edge=0.004, wall=0.05, draft=0.1)
    w.bolts(r=0.259, n=5, turn=w.turn + 36, level=0.165, size=0.0549)
    own_bolts(w, 0.259, w.turn + 36, 0.170, acorn(0.0549, 0.112))  # (21 mm)
    w.cap(r=0.151, height=0.001, dome=0.0, ring=False)

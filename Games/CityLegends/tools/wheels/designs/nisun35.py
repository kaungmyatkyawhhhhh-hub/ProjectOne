"""R35 GT-R: the factory 20 inch forged wheel of the dark version. Six broad straight spokes with three fine slots each, level with the
rim's edge, that dive down to a ring deep in the barrel. A sunk hub with five fluted ribs between the bolts. Dark chrome-grey, bright rim edge.
Photos: https://i.ebayimg.com/images/g/b6EAAeSw4QFpJApG/s-l1600.jpg (a set lying on the ground; its red line is a sticker)
https://commons.wikimedia.org/wiki/File:Chicago_Auto_Show_2011_(5456053233).jpg (on the car: the colours)"""

import numpy as np
from wheelkit import RX, Shape, disc, ring, sink

INFO = dict(
    name="Nisun35",
    cars=["nisun_gtr"],
    repeats=6,
    spokes=6,
    bolts=5,
    machined=True,
    lip="polished",
    turn=11.3,
    tyre_front=(0.255, 0.712, 0.763),  # 255/40 R20
    tyre_rear=(0.285, 0.7075, 0.767),  # 285/35 R20
    deep=0.02,
    paint=((122, 125, 132), 0.85, 0.24),
    bright=((196, 197, 200), 0.9, 0.2),
    cap_rgb=(122, 125, 132),
    cap_metal=0.8,
    bolt_rgb=(172, 173, 176),
    barrel_rgb=(38, 39, 42),
    caliper_rgb=(215, 125, 20),
    photo="Nisun35",
    valve=101,
    tol=0.0012,
)
BOLTS = 21.3  # the five bolts do not follow the six spokes


def whole(shape, slack=0.001):
    """the maker leaves out a thin triangle whose middle lies a hair outside the drawing, which tears a slit along an edge:
    let those count as metal (only where it asks point by point; the drawing's own line stays)"""

    def f(y, z):
        s = shape(y, z)
        return np.where((s > 0) & (s < slack), 0.0, s) if np.ndim(s) == 1 else s

    return Shape(f)


def acorn(c, high):
    """a closed six-sided wheel nut with a round top; c = its corners' radius"""
    return [(-0.02, c * 1.1, c * 1.1), (0.004, c * 1.1, c * 1.1), (0.009, c, c * 0.866), (high - 0.026, c, c * 0.866), (high - 0.018, c * 0.88, c * 0.85), (high - 0.007, c * 0.66, c * 0.66), (high, c * 0.3, c * 0.3), (high, 0.001, 0.001)]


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
    w.bowl([(0.10, 0.178), (0.285, 0.178), (0.30, 0.034), (0.345, 0.027), (0.49, 0.012), (0.58, 0.002), (0.68, 0.0), (0.735, 0.003), (0.775, 0.013), (0.81, 0.033), (0.84, 0.062), (0.87, 0.108), (0.90, 0.168), (0.915, 0.21), (1.0, 0.21)])
    # a spoke's edge as (radius, degrees off its middle line), from the round end of the window at the hub to the foot in the barrel
    side = [(0.350, 34), (0.349, 28), (0.354, 23), (0.366, 19.2), (0.386, 16.4), (0.42, 14.0), (0.47, 12.2), (0.55, 10.4), (0.65, 8.8), (0.75, 7.6), (0.84, 7.05), (0.90, 7.05), (0.93, 7.3)]
    pts = [(r * np.cos(np.radians(a)), r * np.sin(np.radians(a))) for r, a in side]
    star = w.area([(0.2, 0.12)] + pts + [(u, -s) for u, s in pts[::-1]] + [(0.2, -0.12)], round=0.01) | disc(0.347)
    slots = w.slot(0.344, 0.488, 0.025) | w.slot(0.532, 0.678, 0.025) | w.slot(0.719, 0.885, 0.025)

    # the bright rim edge with one fine groove, and the dark wall behind it
    lip = ring(0.930, 1.0)
    w.layer(whole(lip), bowl=[(0.92, 0.034), (0.930, 0.031), (0.965, 0.010), (0.985, 0.0), (1.0, 0.0)], edge=0.013, wall=0.23, draft=0.06)
    w.machined(ring(0.932, 0.999))
    # the spokes, open in the middle
    w.layer(whole((star & disc(0.922)) - disc(0.310)), edge=0.008, wall=lambda r: np.where(r < 0.335, 0.165, 0.125), draft=0.15, relief=[sink(slots, 0.011, 0.006)])
    # five ribs with a fluted groove that widens outwards, the bolt pockets lower between them
    k = dict(n=5, turn=BOLTS + 36)
    ribs = w.area([(0.08, 0.056), (0.15, 0.061), (0.31, 0.092), (0.31, -0.092), (0.15, -0.061), (0.08, -0.056)], round=0.006, **k)
    flute = w.area([(0.148, 0.012), (0.30, 0.033), (0.36, 0.036), (0.36, -0.036), (0.30, -0.033), (0.148, -0.012)], round=0.011, **k)
    # (their outer end bends down to the wall of the sunk hub)
    bend = [(0.08, 0.172), (0.252, 0.172), (0.30, 0.206), (0.32, 0.220)]
    w.layer(ribs & disc(0.300), bowl=bend, edge=0.006, wall=0.04, draft=0.2, relief=[sink(flute, 0.014, 0.006), sink(ring(0.252, 2.0), 0.0, 9.0)])
    w.layer(disc(0.300) - w.hole(0.2105, 0, 0.060, n=5, turn=BOLTS), bowl=[(0.08, 0.206), (0.32, 0.206)], edge=0.006, wall=0.06, draft=0.1)
    w.layer(disc(0.290), bowl=[(0.08, 0.268), (0.32, 0.268)], edge=0.004, wall=0.02, draft=0.0)  # (the bottom of the wells)
    # the ring in the barrel on which the spokes stand
    w.layer(ring(0.845, 0.94), bowl=[(0.84, 0.250), (0.94, 0.244)], edge=0.007, wall=0.06, draft=0.1)
    w.bolts(r=0.2105, n=5, turn=BOLTS, level=0.090, size=0.0447)
    own_bolts(w, 0.2105, BOLTS, 0.266, acorn(0.0447, 0.075))  # (21 mm)
    w.cap(r=0.125, height=0.012, dome=0.004)

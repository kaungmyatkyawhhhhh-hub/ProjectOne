"""R35 GT-R: the factory 20 inch forged wheel of the dark version. Six broad straight spokes with three fine slots each, level with the
rim's edge, that dive down to a ring deep in the barrel. A sunk hub with five fluted ribs between the bolts. Dark chrome-grey, bright rim edge.
Photos: https://i.ebayimg.com/images/g/b6EAAeSw4QFpJApG/s-l1600.jpg (a set lying on the ground; its red line is a sticker)
https://commons.wikimedia.org/wiki/File:Chicago_Auto_Show_2011_(5456053233).jpg (on the car: the colours)"""

import numpy as np
from wheelkit import Shape, disc, ring, sink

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
    paint=((104, 107, 114), 0.8, 0.24),
    bright=((196, 197, 200), 0.9, 0.2),
    cap_rgb=(104, 107, 114),
    cap_metal=0.8,
    bolt_rgb=(135, 136, 139),
    barrel_rgb=(38, 39, 42),
    caliper_rgb=(215, 125, 20),
    photo="Nisun35",
    valve=101,
    tol=0.0024,
)
BOLTS = 21.3  # the five bolts do not follow the six spokes


def whole(shape, slack=0.001):
    """the maker leaves out a thin triangle whose middle lies a hair outside the drawing, which tears a slit along an edge:
    let those count as metal (only where it asks point by point; the drawing's own line stays)"""

    def f(y, z):
        s = shape(y, z)
        return np.where((s > 0) & (s < slack), 0.0, s) if np.ndim(s) == 1 else s

    return Shape(f)


def build(w):
    w.bowl([(0.10, 0.178), (0.285, 0.178), (0.30, 0.034), (0.345, 0.027), (0.49, 0.012), (0.58, 0.002), (0.68, 0.0), (0.735, 0.003), (0.775, 0.013), (0.81, 0.033), (0.84, 0.062), (0.87, 0.108), (0.90, 0.168), (0.915, 0.21), (1.0, 0.21)])
    # a spoke's edge as (radius, degrees off its middle line), from the round end of the window at the hub to the foot in the barrel
    side = [(0.350, 34), (0.349, 28), (0.354, 23), (0.366, 19.2), (0.386, 16.4), (0.42, 14.0), (0.47, 12.2), (0.55, 10.4), (0.65, 8.8), (0.75, 7.6), (0.84, 7.05), (0.90, 7.05), (0.93, 7.3)]
    pts = [(r * np.cos(np.radians(a)), r * np.sin(np.radians(a))) for r, a in side]
    star = w.area([(0.2, 0.12)] + pts + [(u, -s) for u, s in pts[::-1]] + [(0.2, -0.12)], round=0.01) | disc(0.347)
    slots = w.slot(0.344, 0.488, 0.025) | w.slot(0.532, 0.678, 0.025) | w.slot(0.719, 0.885, 0.025)

    # the bright rim edge with one fine groove, and the dark wall behind it
    lip = ring(0.930, 1.0)
    w.layer(whole(lip), bowl=[(0.92, 0.034), (0.930, 0.031), (0.965, 0.010), (0.99, 0.0), (1.0, 0.002)], edge=0.006, wall=0.23, draft=0.06)
    w.machined(ring(0.932, 0.999))
    # the spokes, open in the middle
    w.layer(whole((star & disc(0.922)) - disc(0.310)), edge=0.008, wall=lambda r: np.where(r < 0.335, 0.165, 0.125), draft=0.15, relief=[sink(slots, 0.011, 0.006)])
    # five ribs with a fluted groove that widens outwards, the bolt pockets lower between them
    k = dict(n=5, turn=BOLTS + 36)
    ribs = w.area([(0.08, 0.056), (0.15, 0.061), (0.31, 0.092), (0.31, -0.092), (0.15, -0.061), (0.08, -0.056)], round=0.006, **k)
    flute = w.area([(0.148, 0.013), (0.274, 0.031), (0.274, -0.031), (0.148, -0.013)], round=0.012, **k)
    floor = [(0.08, 0.178), (0.32, 0.178)]
    w.layer(ribs & disc(0.300), bowl=floor, edge=0.006, wall=0.03, draft=0.25, relief=[sink(flute, 0.013, 0.007)])
    w.layer(disc(0.300) - w.hole(0.2105, 0, 0.060, n=5, turn=BOLTS), bowl=[(r, d + 0.018) for r, d in floor], edge=0.006, wall=0.07, draft=0.1)
    # the ring in the barrel on which the spokes stand
    w.layer(ring(0.845, 0.94), bowl=[(0.84, 0.250), (0.94, 0.244)], edge=0.007, wall=0.06, draft=0.1)
    w.bolts(r=0.2105, n=5, turn=BOLTS, level=0.075, size=0.036)
    w.cap(r=0.125, height=0.012, dome=0.004)

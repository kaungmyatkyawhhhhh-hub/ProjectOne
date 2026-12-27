"""Huracan Sterrato: 19 inch, seven straight Y spokes (14 ends), a slot in every stem, arms of one width that end bluntly
on the rim's bead, a step along both sides of every arm, two light steps inside the rim; flat hub with five sunk bolts. Satin black (also sold in bronze). Traced from a straight photo of
the bronze one, depth and camera from an angled photo of the black one.
Photos: lus.so/images/vehicles/2024-lamborghini-huracan-ec0029-07.webp, media.zenfs.com/en/2gamesome_455/11424f1c7b3f23e9dbe5345e94f824fa"""

import math

import numpy as np
from wheelkit import Shape, disc, ring, sink

INFO = dict(
    name="Dunaseven",
    cars=["lambrini_sterrato"],
    repeats=7,
    spokes=14,
    bolts=5,
    machined=False,
    lip="none",
    turn=280.3,  # a stem's middle line, as on the photo
    tyre_front=(0.235, 0.671, 0.79),
    tyre_rear=(0.285, 0.711, 0.78),
    deep=0.05,
    paint=((26, 26, 28), 0.25, 0.14),
    cap_rgb=(17, 17, 19),
    bolt_rgb=(40, 40, 43),
    barrel_rgb=(32, 32, 34),
    caliper_rgb=(235, 120, 20),
    photo="Dunaseven",
    tol=0.0030,
    tyre_kind="terrain",  # tyre3_terrain_*: made by build/wheels3/Dunaseven/terrain_tyre.py
)


def rear(w, p):
    """a layer's own depths plus the wide rear wheel's extra depth (the maker adds `deep` to the main bowl only)"""
    return [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in p]


def both(p):
    """a half outline and its mirror image"""
    return p + [(u, -s) for u, s in reversed(p) if s != 0]


def beside(p):
    """points read in a stem's frame, turned into the frame of the window between two stems"""
    q = [(math.hypot(u, s), math.pi / 7 - math.atan2(s, u)) for u, s in p]
    return [(r * math.cos(a), r * math.sin(a)) for r, a in q]


def bead(valley, width, depth):
    """the inner side of a raised border: from `depth` at the valley's line it rises in a round over `width` to its crest.
    (Counted upwards, with a slope of -1: so the kit draws no lines of its own for it)"""

    def f(y, z):
        t = np.clip(1 + valley(y, z) / width, 0, 1.5)  # valley: minus towards the window
        return 1e-6 + depth * t * t

    return sink(Shape(f), 1.0, -1.0)


def build(w):
    w.bowl([(0.12, 0.165), (0.20, 0.155), (0.28, 0.110), (0.37, 0.058), (0.461, 0.022), (0.6, 0.004), (0.8, 0.002), (1.0, 0.0)])
    half = w.turn + 180 / 7
    # the edges of the flat tops: the window inside a Y, and the one between two Ys
    a = w.area(both([(0.513, 0.034), (0.533, 0.0605), (0.85, 0.205), (1.05, 0.2955)]), round=0.010)
    b = w.area(both([(0.288, 0.050)] + beside([(0.320, 0.0715), (0.455, 0.0715), (0.500, 0.0880), (0.550, 0.1135), (0.920, 0.2735), (1.02, 0.3170)])), round=0.014, turn=half)
    open_ = (a | b).cut(disc(1.2) - disc(0.962), 0.010)
    slot = w.area(both([(0.290, 0.0290), (0.466, 0.0335)]), round=0.009)
    valley = open_.grow(-0.006)
    turn5 = w.turn + 61.7  # (one bolt stands on a stem line, the 5 and the 7 share it)
    seats = w.hole(0.204, 0, 0.056, n=5, turn=turn5)
    # The flat arms with a round shoulder, and round every window a raised border: a layer of its own, because a crease inside
    # one layer mixes the light of its two sides. Slopes near 45 degrees mirror the sky, steeper ones mirror the dark
    deep = lambda r: 0.17 - 0.06 * r  # noqa: E731
    w.layer(disc(1.0) - valley - slot, edge=0.008, wall=deep, draft=0.12, relief=[sink(disc(0.186), 0.007, 0.006), sink(seats, 0.055, 0.007)])
    w.layer(open_.grow(0.02) - open_.grow(-0.021), level=0.001, edge=0.0055, wall=deep, draft=0.12, relief=[bead(valley, 0.0095, 0.0058)])
    # inside the rim: a light slope, a dark step, a light ledge
    w.layer(ring(0.906, 0.955), bowl=rear(w, [(0.906, 0.052), (0.955, 0.020)]), edge=0.005, wall=0.05, draft=0.05)
    w.layer(ring(0.838, 0.915), bowl=rear(w, [(0.838, 0.122), (0.915, 0.104)]), edge=0.006, wall=0.05, draft=0.1)
    w.bolts(r=0.204, n=5, turn=turn5, level=0.046, size=0.034, style="round")
    w.cap(r=0.107, height=0.002, dome=0.006)

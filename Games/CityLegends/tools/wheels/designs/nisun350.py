"""350Z 2006 (Z33): the factory 18 inch wheel. Five broad spokes with a flat face that runs level from the rim's edge to 0.44 and
ends in a round tip; from there the spoke dives to a deep hub with deep bolt wells. Rounded flanks, a deep sloping band between the
spokes, hyper silver all over.
Photos: https://assets.suredone.com/2525/media-photos/unq22860-nissan-350z-06-08-front-alloy-disc-wheel-rim-18x8-inch-5-spoke-40300-cf025-3.jpeg (front)
https://commons.wikimedia.org/wiki/File:Nissan_350Z_2007_(14491187976).jpg (from the side, for the depth)"""

import numpy as np
from wheelkit import Shape, disc, ring, sink

INFO = dict(
    name="Nisun350",
    cars=["nisun_350z"],
    repeats=5,
    spokes=5,
    bolts=5,
    machined=False,
    lip="thin",
    turn=0.4,
    tyre_front=(0.225, 0.660, 0.75),  # 225/45 R18
    tyre_rear=(0.245, 0.678, 0.73),  # 245/45 R18
    deep=0.04,
    paint=((185, 187, 190), 0.75, 0.30),
    cap_rgb=(150, 152, 156),
    cap_metal=0.6,
    bolt_rgb=(165, 167, 170),
    barrel_rgb=(120, 121, 124),
    caliper_rgb=(190, 120, 40),
    photo="Nisun350",
    valve=109,
)


def slope(shape, crest, window, curve):
    """a crown for w.layer(top=..., curve=1): 0 on the crest, falling to full depth at the window's edge, measured from the
    window alone (the kit also counts the way to the rim and to the centre hole, which draws false creases)"""

    def f(y, z):
        m = crest(y, z)
        a = np.maximum(m, 0)
        t = np.clip(a / (a + np.maximum(window(y, z), 0) + 1e-6), 0, 0.999) ** curve
        r = np.hypot(y, z)
        e = np.maximum(-np.maximum(shape(y, z), np.maximum(r - 0.999, 0.1 - r)), 1e-5)
        return np.where(m < 0, m, np.maximum(t / (1 - t) * e, 1e-6))

    return Shape(f)


def whole(shape, slack=0.0008):
    """the maker leaves out a thin triangle whose middle lies a hair outside the drawing, which tears a slit along an edge:
    let those count as metal (only where it asks point by point; the drawing's own line stays)"""

    def f(y, z):
        s = shape(y, z)
        return np.where((s > 0) & (s < slack), 0.0, s) if np.ndim(s) == 1 else s

    return Shape(f)


def build(w):
    w.bowl([(0.10, 0.085), (0.20, 0.075), (0.34, 0.020), (0.44, 0.0), (1.0, 0.0)])
    flat = w.area([(0.442, 0.045), (0.49, 0.074), (0.60, 0.083), (0.965, 0.106), (1.04, 0.110), (1.04, -0.110), (0.965, -0.106), (0.60, -0.083), (0.49, -0.074), (0.442, -0.045)], round=0.03)
    # one window, drawn from its own middle line: (u, s) of the spoke's edge turned by half a repeat
    half = np.radians(180 / w.n)
    edge = [(0.36, 0.150), (0.44, 0.150), (0.56, 0.160), (0.70, 0.188), (0.826, 0.214)]
    side = [(u * np.cos(half) + s * np.sin(half), s * np.cos(half) - u * np.sin(half)) for u, s in edge]
    arc = [(0.853 * np.cos(a), 0.853 * np.sin(a)) for a in np.linspace(side[-1][1] * 0.8, -side[-1][1] * 0.8, 5)]
    out = side + arc + [(u, -s) for u, s in side[::-1]] + [(0.358, 0.0)]
    middle = w.turn + 180 / w.n
    window = w.area(out, round=0.05, turn=middle)
    face = disc(1.2) - window
    rim = ring(0.968, 1.2)
    # the valley where a spoke's flank meets the band between the spokes: no depth, it only puts mesh edges there
    valley = Shape(lambda y, z: flat(y, z) - rim(y, z))
    wells = w.hole(0.245, 0, 0.074)
    top = slope(face, flat | rim, w.area(out, round=0.05, turn=middle, soft=0.12), 1.2)
    w.layer(whole(face), top=top, flank=0.17, edge=0.010, wall=0.13, draft=0.15, relief=[sink(wells, 0.13, 0.016), sink(valley, 0.0, 0.03)])
    w.bolts(r=0.245, n=5, level=0.205, size=0.036)
    w.cap(r=0.118, height=-0.068, dome=0.008)  # (the hub lies lower than the bowl here)

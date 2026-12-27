"""Supra JZA80 RZ: the factory 17 inch wheel. Five broad spokes that swell outwards and roll over into big oval windows, a large
smooth cover that hides the bolts, a flat lip with a thin outer edge and a sunk ring behind it. Silver paint.
Photos: Wikimedia Commons "Toyota E-JZA80 Supra RZ (24010610293).jpg" (front wheel) and "(24010610300).jpg" (rear wheel from the side);
that museum car wears the dark grey version of the same wheel."""

import numpy as np
from wheelkit import RX, Shape, disc, ring, sink, smooth_line

INFO = dict(
    name="Toyoka17",
    cars=["toyoka_supra_mk4"],
    repeats=5,
    spokes=5,
    bolts=5,
    machined=False,
    lip="painted",
    turn=86.5,
    tyre_front=(0.235, 0.643, 0.726),  # 235/45 R17
    tyre_rear=(0.255, 0.636, 0.734),  # 255/40 R17
    deep=0.04,
    paint=((186, 188, 192), 0.5, 0.36),
    cap_rgb=(178, 180, 184),
    cap_metal=0.5,
    bolt_rgb=(150, 151, 154),
    barrel_rgb=(166, 168, 172),
    caliper_rgb=(175, 178, 180),
    photo="Toyoka17",
    valve=270,
    tol=0.0018,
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


def build(w):
    w.bowl([(0.0, 0.040), (0.38, 0.042), (0.55, 0.043), (0.70, 0.049), (0.80, 0.058), (0.87, 0.070), (0.95, 0.090)])
    half = np.radians(180 / w.n)
    # half of a window as (radius, degrees off its middle line), read off the unrolled photo; the metal is what lies between the windows
    oval = [(0.497, 0.0), (0.502, 7.0), (0.520, 13.0), (0.550, 17.6), (0.60, 21.2), (0.65, 23.2), (0.70, 24.1), (0.75, 24.2), (0.80, 22.9), (0.84, 19.3), (0.861, 14.0), (0.869, 7.0), (0.870, 0.0)]
    side = [(r * np.cos(np.radians(a)), r * np.sin(np.radians(a)), 0.0) for r, a in oval]
    side = [(u, -s, 0.0) for u, s, _ in side[1:3][::-1]] + side + [(u, -s, 0.0) for u, s, _ in side[-3:-1][::-1]]
    side = [(u, s) for u, s, _ in smooth_line(side, 4) if s > 1e-6]  # (a soft line, level where it crosses the middle)
    window = w.area([(0.497, 0.0)] + side + [(0.870, 0.0)] + [(u, -s) for u, s in side[::-1]], round=0.001, turn=w.turn + 36)
    # the spoke's end is an arch just inside the lip
    arch = w.area([(0.0, 0.7), (0.66, 0.40), (0.745, 0.30), (0.815, 0.225), (0.862, 0.15), (0.888, 0.075), (0.896, 0.0), (0.888, -0.075), (0.862, -0.15), (0.815, -0.225), (0.745, -0.30), (0.66, -0.40), (0.0, -0.7)], round=0.09)
    body = (disc(0.900) & arch).cut(window, 0.06)
    face = disc(0.907) - window - disc(0.384)
    # the sides roll over in a wide round edge; behind the spokes' ends lies the sloping ring that closes the windows
    wide, drop = 0.085, 0.095
    slope = ([0.60, 0.80, 0.855, 0.907], [0.60, 0.270, 0.175, 0.100])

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
            return np.maximum.reduce([spoke - well - q, 0.70 - np.hypot(y, z), -0.034 - body(y, z), 0.014 - window(y, z)])

        return Shape(f)

    # lines without depth, only so that the mesh has an edge there: two at the foot of the spoke's end, two along the round edge
    lines = [foot(-0.018), foot(0.020)] + [Shape(lambda y, z, k=k: body(y, z) + k) for k in (0.020, 0.048)]
    w.layer(whole(face), edge=0.007, wall=0.06, draft=0.12, relief=[press(fall)] + [sink(s, 0.0, 9.0) for s in lines])
    w.layer(ring(0.907, 1.0), bowl=[(0.90, 0.034), (0.952, 0.019), (0.971, 0.006), (0.981, 0.0), (1.0, 0.0)], edge=0.014, wall=0.10, draft=0.4, relief=[sink(ring(r, 2.0), 0.0, 9.0) for r in (0.952, 0.971, 0.981)])
    w.layer(disc(0.40), bowl=[(0.0, 0.085), (0.42, 0.085)], edge=0.004, wall=0.05, draft=0.1)
    w.bolts(r=0.245, n=5, turn=w.turn + 36, style="none")
    w.cap(r=0.374, height=0.0, dome=0.004, ring=False)

"""Supra JZA80 RZ: the factory 17 inch wheel. Five broad spokes that swell outwards and roll over into big oval windows, a large
smooth cover that hides the bolts, a narrow lip with one groove; the band behind it slopes into the dish. Silver paint.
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
    barrel_rgb=(200, 202, 206),
    caliper_rgb=(175, 178, 180),
    photo="Toyoka17",
    valve=270,
    tol=0.0018,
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


def build(w):
    crown = ([0.0, 0.38, 0.55, 0.70, 0.80, 0.87, 0.92], [0.040, 0.042, 0.043, 0.046, 0.050, 0.056, 0.066])
    w.bowl(list(zip(*crown)))
    # half of a window as (radius, degrees off its middle line), read off the unrolled photo; the metal is what lies between the windows
    oval = [(0.497, 0.0), (0.502, 7.0), (0.520, 13.0), (0.550, 17.6), (0.60, 21.2), (0.65, 23.2), (0.70, 24.1), (0.75, 24.2), (0.80, 22.9), (0.84, 19.3), (0.861, 14.0), (0.869, 7.0), (0.870, 0.0)]
    side = [(r * np.cos(np.radians(a)), r * np.sin(np.radians(a)), 0.0) for r, a in oval]
    side = [(u, -s, 0.0) for u, s, _ in side[1:3][::-1]] + side + [(u, -s, 0.0) for u, s, _ in side[-3:-1][::-1]]
    side = [(u, s) for u, s, _ in smooth_line(side, 4) if s > 1e-6]  # (a soft line, level where it crosses the middle)
    window = w.area([(0.497, 0.0)] + side + [(0.870, 0.0)] + [(u, -s) for u, s in side[::-1]], round=0.001, turn=w.turn + 36)
    # the spoke itself runs on under the rim, a little wider there: the same sides, never closing
    free = [(u, s) for u, s in side if u < 0.60 or np.hypot(u, s) < 0.74] + [(r * np.cos(np.radians(a)), r * np.sin(np.radians(a))) for r, a in ((0.80, 24.0), (0.86, 23.0), (0.95, 21.0), (1.15, 18.0))]
    free = [p for p in free if np.hypot(*p) < 0.74 or p[1] > 0.3]
    body = disc(1.2).cut(w.area([(0.497, 0.0)] + free + [(u, -s) for u, s in free[::-1]], round=0.001, turn=w.turn + 36), 0.06)
    face = even(0.9985, w.turn, 16) - window - disc(0.384)
    # rim and dish in one line from the outer edge inwards: a narrow flat edge with one groove, then the band that already slopes into the dish
    rim = ([0.70, 0.80, 0.840, 0.870, 0.895, 0.912, 0.942, 0.951, 0.960, 0.970, 0.980, 1.0], [0.55, 0.290, 0.185, 0.125, 0.079, 0.054, 0.024, 0.005, 0.002, 0.0085, 0.001, 0.0])
    wide, drop, soft = ([0.60, 0.68, 0.74, 0.80, 0.87], [0.085, 0.089, 0.101, 0.122, 0.145]), ([0.60, 0.85], [0.095, 0.098]), 0.050

    def parts(y, z):
        """depths behind the rim's edge: the spokes (their sides roll over; towards the rim wider and softer), the rim with its dish"""
        r = np.hypot(y, z)
        p = np.maximum(1 + body(y, z) / np.interp(r, *wide), 0)
        q = np.minimum(p, 1)
        t = np.clip((r - 0.70) / 0.10, 0, 1)
        t = t * t * (3 - 2 * t)
        # (a quarter circle ends in a cliff; near the rim an open curve, that runs on beyond the side, flows into the dish)
        curve = (1 - np.sqrt(1 - q * q) + 2 * (p - q)) * (1 - t) + (q * q + 2 * (p - q)) * t
        return (RX - w.bowl_x(r)) * w.sx + np.interp(r, *drop) * curve, np.interp(flat_r(y, z, w.turn, 16), *rim), p

    def depth(y, z):
        """one skin: whichever lies in front, with a soft hollow where they meet (so no line, no step)"""
        spoke, dish, _ = parts(y, z)
        h = np.clip(0.5 + 0.5 * (dish - spoke) / soft, 0, 1)
        return np.maximum(dish * (1 - h) + spoke * h - soft * h * (1 - h), 0)

    def foot(q):
        """a line along the foot of the spoke's end"""

        def f(y, z):
            spoke, dish, _ = parts(y, z)
            return np.maximum.reduce([spoke - dish - q, 0.72 - np.hypot(y, z), 0.014 - window(y, z)])

        return Shape(f)

    def along(q):
        """a line along the spoke where its side has rolled over by q (0 = still flat, 1 = its edge)"""

        def f(y, z):
            spoke, dish, p = parts(y, z)
            return np.maximum.reduce([0.1 * (p - q), spoke - dish + 0.028, 0.014 - window(y, z)])

        return Shape(f)

    # lines without depth, only so that the mesh has an edge where the metal bends
    lines = [foot(-0.020), foot(0.020)] + [along(q) for q in (0.06, 0.4, 0.75)] + [even(r, w.turn, 16) for r in (0.912, 0.942, 0.951, 0.960, 0.970, 0.980)]
    w.layer(whole(face), bowl=[(0.0, 0.0), (1.0, 0.0)], edge=0.013, wall=0.12, draft=0.12, relief=[press(depth)] + [sink(s, 0.0, 9.0) for s in lines])
    w.layer(disc(0.40), bowl=[(0.0, 0.085), (0.42, 0.085)], edge=0.004, wall=0.05, draft=0.1)
    w.bolts(r=0.245, n=5, turn=w.turn + 36, style="none")
    w.cap(r=0.374, height=0.0, dome=0.004, ring=False)

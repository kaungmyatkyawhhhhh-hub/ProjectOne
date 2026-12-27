"""R34 GT-R: the factory 18 inch forged wheel. Six slim flat spokes with crisp edges that flare out into the rim's face, a deep
step and a second, sloping shelf behind it, a round cover over the bolts with a six-sided boss in the middle. Satin silver-bronze.
Photos: https://www.jdmgarage.com.au/wp-content/uploads/2025/06/img_0009.jpeg (front)
https://i.ebayimg.com/images/g/WwoAAOSwtxdm7Y4K/s-l1600.jpg (from above, for the depth)"""

import numpy as np
from wheelkit import Shape, disc, ring, sink

INFO = dict(
    name="Nisun34",
    cars=["nisun_r34"],
    repeats=6,
    spokes=6,
    bolts=5,
    machined=False,
    lip="thin",
    turn=32.5,
    tyre_front=(0.245, 0.653, 0.753),  # 245/40 R18
    tyre_rear=(0.245, 0.653, 0.753),
    deep=0.0,  # the same wheel front and rear
    paint=((173, 170, 163), 0.5, 0.36),
    cap_rgb=(24, 24, 26),
    bolt_rgb=(168, 163, 154),
    barrel_rgb=(74, 71, 67),
    caliper_rgb=(195, 135, 35),
    photo="Nisun34",
    tol=0.00118,
)


def whole(shape, slack=0.0014):
    """the maker leaves out a thin triangle whose middle lies a hair outside the drawing, which tears a slit along an edge:
    let those count as metal (only where it asks point by point; the drawing's own line stays)"""

    def f(y, z):
        s = shape(y, z)
        return np.where((s > 0) & (s < slack), 0.0, s) if np.ndim(s) == 1 else s

    return Shape(f)


def press(depth):
    """push the metal back by a depth that changes from place to place (a `sink` whose slope is the drawing itself)"""
    return sink(Shape(lambda y, z: 1e-6 - depth(y, z)), 0.5, 0.5)


def build(w):
    w.bowl([(0.10, 0.100), (0.17, 0.097), (0.30, 0.078), (0.40, 0.055), (0.50, 0.035), (0.65, 0.012), (0.80, 0.002), (1.0, 0.0)])
    # a spoke's edge as (radius, degrees off its middle line): from the round end of the window at the hub out to the flare at the rim
    side = [(0.330, 33), (0.332, 27), (0.340, 22.5), (0.355, 18.6), (0.375, 15.6), (0.40, 13.0), (0.45, 9.4), (0.50, 7.3), (0.60, 5.1), (0.70, 3.95), (0.85, 3.3), (0.92, 3.5), (0.955, 4.3), (0.985, 6.0), (1.04, 9.0)]
    pts = [(r * np.cos(np.radians(a)), r * np.sin(np.radians(a))) for r, a in side]
    spokes = w.area([(0.2, 0.12)] + pts + [(u, -s) for u, s in pts[::-1]] + [(0.2, -0.12)], round=0.012) | disc(0.328)

    def six(a):  # a six-sided nut, corners a little rounded
        def f(y, z):
            b = (np.arctan2(z, y) - np.radians(w.turn) + np.pi / 6) % (np.pi / 3) - np.pi / 6
            r = np.hypot(y, z)
            return np.maximum(r * np.cos(b) - a, r - 1.1 * a)

        return Shape(f)

    # the boss: six sides, the dark cap lies in it; a round step under it; the cover over the bolts; a fine gap round the cover
    w.layer(six(0.128), level=-0.058, edge=0.014, wall=0.075, draft=0.12)
    w.layer(disc(0.170), level=-0.012, edge=0.016, wall=0.03, draft=0.5)
    # (the hub is no flat plate: the spokes run on over the cover as soft ridges, between them it lies lower)
    def wave(y, z):
        r, t = np.hypot(y, z), 0.5 - 0.5 * np.cos(6 * (np.arctan2(z, y) - np.radians(w.turn)))
        a, b = np.clip((r - 0.165) / 0.115, 0, 1), np.clip((r - 0.36) / 0.18, 0, 1)
        return 0.040 * t * a * a * (3 - 2 * a) * (1 - b * b * (3 - 2 * b))

    steps = [sink(Shape(lambda y, z, q=q: q - wave(y, z)), 0.0, 9.0) for q in (0.010, 0.030)]
    w.layer(disc(0.290), edge=0.005, wall=0.04, relief=[press(wave)] + steps)
    # (between the spokes the rim falls back in a hollow curve from its outer band to the windows)
    face = (spokes | ring(0.905, 1.0)) - disc(0.2965)
    crown = spokes.grow(0.004) | ring(0.975, 1.0)

    def hollow(y, z):
        m = np.maximum(crown(y, z), 0)
        return 0.055 * (m / (m + np.maximum(-face(y, z), 0) + 1e-6)) ** 2

    half = Shape(lambda y, z: 0.014 - hollow(y, z))
    w.layer(whole(face), edge=0.008, wall=0.13, draft=0.12, relief=[press(lambda y, z: hollow(y, z) + wave(y, z)), sink(half, 0.0, 9.0)] + steps)
    # the shelf behind the step
    w.layer(ring(0.822, 0.93), bowl=[(0.80, 0.191), (0.822, 0.178), (0.93, 0.114)], edge=0.006, wall=0.10, draft=0.1)
    w.bolts(style="none")
    w.cap(r=0.103, height=0.056, dome=0.006, ring=False)

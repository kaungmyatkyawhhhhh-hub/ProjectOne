"""bentlee_bentayga: the 22 inch directional wheel. Five wide blades that lean one way round, each with a crest where the
flat outer part begins, a steep chamfer along its back edge, a narrow slot and a slim lower strip; between the blades the
rim is a broad band that slopes inwards. Dark satin grey (the car has the black trim).
Photos: https://wheel-boys.com/wp-content/uploads/2025/06/57-21588.jpg (traced), 57-21589.jpg (the depths)"""

import math

import numpy as np
from wheelkit import Shape, disc, ring, sink

INFO = dict(
    name="Bentlee5",
    cars=["bentlee_bentayga"],
    repeats=5,
    spokes=5,
    bolts=5,
    machined=False,
    lip="none",
    turn=90,
    valve=337,
    tyre_front=(0.285, 0.787, 0.78),
    tyre_rear=(0.285, 0.787, 0.78),
    deep=0.0,
    paint=((60, 61, 66), 0.5, 0.32),
    cap_rgb=(24, 24, 26),
    bolt_rgb=(40, 40, 43),
    barrel_rgb=(44, 45, 48),
    caliper_rgb=(25, 25, 27),
    tol=0.0022,
    photo="Bentlee5",
)


def inside_crest(w, soft=True):
    """how far a point lies inside the crest line of its own blade (the crest runs slanting over the blade, not round
    the wheel): the blade falls evenly from there to the hub"""
    step = math.tau / w.n

    def f(y, z):
        r = np.hypot(y, z)
        a = (np.arctan2(z, y) - math.radians(w.turn) + step / 2) % step - step / 2
        d = 0.938 * r * np.cos(a) - 0.347 * r * np.sin(a) - 0.738
        d = d + 2.5 * np.maximum(r - 0.84, 0)
        return -0.022 * np.logaddexp(0, -d / 0.022) if soft else d  # (a rounded crest, not a fold)

    return Shape(f)


def build(w):
    w.bowl([(0.12, 0.262), (0.21, 0.242), (0.45, 0.14), (0.75, 0.0), (1.0, 0.0)])
    flat = [(0.0, 0.0), (1.05, 0.0)]
    fall = sink(inside_crest(w), 0.267, 0.6)
    line = inside_crest(w, False)
    round1, round2 = sink(line.grow(0.04), 0.0, 0.04), sink(line.grow(-0.04), 0.0, 0.04)  # (sinks of 0: only lines, so the mesh bends there)
    well = sink(w.hole(0.2, 0.065, 0.057), 0.012, 0.007)  # (shallow: the brake disc's hat stands right behind)
    # the blade's front, with the rim's edge
    blade = w.area([(0.08, -0.012), (0.945, 0.160), (1.03, 0.175), (1.03, -0.28), (0.935, -0.252), (0.87, -0.200), (0.747, -0.113), (0.50, -0.107), (0.08, -0.102)], round=0.012)
    front = blade.join(ring(0.962, 1.0), 0.012)
    # behind its back edge a face that tilts away to the side, with the narrow slot in it
    strip = w.area(
        [(0.08, -0.05), (0.70, -0.05), (0.87, -0.15), (0.888, -0.232), (0.848, -0.302), (0.77, -0.358), (0.745, -0.346), (0.69, -0.298), (0.55, -0.245), (0.40, -0.207), (0.26, -0.186), (0.16, -0.20)],
        round=0.030,
    )
    # its far end sinks to the height of the rim's slope, so it runs into the rim instead of standing on it like an arrowhead
    tip = sink(Shape(lambda y, z: 0.76 - np.hypot(y, z)), 0.028, 0.13)
    tilt = sink(Shape(lambda y, z: -blade(y, z)), 0.53 * 0.25, 0.25)
    slot = w.area([(0.35, -0.151), (0.722, -0.148), (0.772, -0.186), (0.735, -0.212), (0.70, -0.230), (0.35, -0.177)], round=0.006)
    pocket = w.area([(0.29, -0.138), (0.728, -0.137), (0.832, -0.230), (0.70, -0.252), (0.29, -0.178)], round=0.01)
    # the hub between the blades, with the bolt seats
    hub = disc(0.28)

    side = lambda r: 0.24 - 0.10 * r  # noqa: E731
    w.layer(front, bowl=flat, edge=0.007, wall=side, draft=0.1, relief=[fall, round1, round2, well])
    w.layer(strip.cut(slot, 0.003), bowl=flat, edge=0.006, wall=side, draft=0.1, relief=[fall, tilt, tip, well, sink(pocket, 0.018, 0.008)])
    w.layer(hub, level=0.014, edge=0.012, wall=0.12, relief=[well])
    w.layer(ring(0.83, 0.975).join(strip - disc(0.72), 0.06), bowl=[(0.0, 0.118), (0.83, 0.118), (0.955, 0.010), (0.975, 0.004), (1.05, 0.004)], edge=0.010, wall=0.05)
    w.bolts(r=0.21, n=5, turn=w.turn + 18, level=0.022, size=0.042)
    w.cap(r=0.103, height=0.012, dome=0.008)

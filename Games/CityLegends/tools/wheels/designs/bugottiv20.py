"""bugotti_veyron_sport: ten Y spokes in mirrored pairs (twenty ends), gloss orange. Round every bolt runs a raised U whose
two sides become the broad arms; the thin arms leave them at 0.57 of the radius. Everything outside the U's lies a step lower.
Photos: https://4.bp.blogspot.com/_J3_liDBfbvs/TMzc99_mzUI/AAAAAAAAzYc/cZCsxrVQzss/s1600/2011+Bugatti+Veyron+16.4+Super+Sport+Wheel.jpg (traced),
https://spots.ag/2023/07/16/bugatti-veyron-164-super-sport-ledition-speciale-record-du-monde-c241916072023192305_1.jpg (depth)"""

import math

import numpy as np
from wheelkit import Shape, disc, ring, sink

INFO = dict(
    name="BugottiV20",
    cars=["bugotti_veyron_sport"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=87.6,
    valve=87,
    tyre_front=(0.265, 0.680, 0.78),
    tyre_rear=(0.365, 0.710, 0.80),
    deep=0.04,
    paint=((246, 90, 8), 0.05, 0.1),
    cap_rgb=(246, 90, 8),
    bolt_rgb=(205, 206, 210),
    barrel_rgb=(228, 80, 8),
    caliper_rgb=(22, 22, 24),
    photo="BugottiV20",
    tol=0.0028,
)


def arc(r, a0, a1, k=3):
    a = [math.radians(a0 + (a1 - a0) * i / k) for i in range(k + 1)]
    return [(r * math.cos(q), r * math.sin(q)) for q in a]


def both(half):
    return half + [(u, -s) for u, s in reversed(half) if s > 0]


def build(w):
    w.bowl([(0.12, 0.236), (0.25, 0.200), (0.955, 0.012), (1.0, 0.0)])
    between = w.turn + 36
    # the three kinds of window, every corner round
    wide = w.area(both([(0.455, 0.0), (0.466, 0.050), (0.500, 0.095), (0.560, 0.128), (0.650, 0.146), (0.80, 0.156), (0.892, 0.160), (0.926, 0.128), *arc(0.940, 5.0, 0, 2)]), round=0.030)
    long = w.area(both([(0.415, 0.0), (0.418, 0.036), (0.434, 0.062), (0.50, 0.078), (0.70, 0.091), (0.890, 0.097), (0.925, 0.068), *arc(0.934, 2.0, 0, 1)]), round=0.030, turn=between)
    small = [(0.578, 0.212), (0.70, 0.222), (0.885, 0.243), (0.906, 0.272), *arc(0.940, 18.4, 24.0, 2), (0.842, 0.396), (0.80, 0.400), (0.69, 0.312), (0.590, 0.228)]
    holes = wide | long | w.area(small, round=0.022) | w.area([(u, -s) for u, s in small], round=0.022)

    inside_u = w.area(both([(0.153, 0.0), (0.162, 0.042), (0.200, 0.086), (0.270, 0.116), (0.360, 0.134), (0.50, 0.148), (0.70, 0.160)]), round=0.02)
    # the raised U's: everything outside them (the hub between, the roots of the thin arms) lies a step lower
    u_shape = w.area(both([(0.110, 0.0), (0.118, 0.052), (0.160, 0.114), (0.230, 0.150), (0.340, 0.177), (0.572, 0.208), (0.90, 0.243), (0.96, 0.249)]), round=0.02)
    # (it comes up to the U's height before the arms fork, so no step runs over a fork)
    lower = Shape(lambda y, z: np.maximum(-u_shape(y, z), (np.hypot(y, z) - 0.545) * 0.2))
    w.layer(
        disc(1.0).cut(holes, 0.004),
        edge=0.018,
        wall=lambda r: 0.24 - 0.10 * r,
        draft=0.16,
        relief=[sink(inside_u, 0.032, 0.036, soft=True), sink(lower, 0.022, 0.026)],
    )
    # inside every window the rim goes on as a broad orange ledge
    w.layer(ring(0.872, 0.955), bowl=[(0.0, 0.100), (0.872, 0.100), (0.955, 0.080), (1.05, 0.080)], edge=0.006, wall=0.035, draft=0.05)
    w.bolts(r=0.252, n=5, turn=w.turn, level=0.030, size=0.050)
    w.cap(r=0.106, height=0.004, dome=0.004, ring=False)

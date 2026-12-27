"""bugotti_veyron_sport: ten Y spokes in mirrored pairs (twenty ends), gloss orange. Round every bolt runs a raised U whose
two sides become the broad arms; the thin arms leave them at 0.57 of the radius. Everything outside the U's lies a step lower.
Photos: https://4.bp.blogspot.com/_J3_liDBfbvs/TMzc99_mzUI/AAAAAAAAzYc/cZCsxrVQzss/s1600/2011+Bugatti+Veyron+16.4+Super+Sport+Wheel.jpg (traced),
https://spots.ag/2023/07/16/bugatti-veyron-164-super-sport-ledition-speciale-record-du-monde-c241916072023192305_1.jpg (depth)"""

import math

import numpy as np
from wheelkit import Shape, disc, sink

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
    paint=((238, 86, 20), 0.05, 0.2),
    cap_rgb=(238, 86, 20),
    bolt_rgb=(205, 206, 210),
    barrel_rgb=(222, 78, 18),
    caliper_rgb=(22, 22, 24),
    photo="BugottiV20",
    tol=0.0020,
)


def arc(r, a0, a1, k=3):
    a = [math.radians(a0 + (a1 - a0) * i / k) for i in range(k + 1)]
    return [(r * math.cos(q), r * math.sin(q)) for q in a]


def both(half):
    return half + [(u, -s) for u, s in reversed(half) if s > 0]


def build(w):
    w.bowl([(0.12, 0.236), (0.25, 0.200), (0.955, 0.012), (1.0, 0.0)])
    between = w.turn + 36
    wide = w.area(both([(0.455, 0.0), (0.466, 0.050), (0.500, 0.095), (0.560, 0.128), (0.650, 0.146), (0.90, 0.161), *arc(0.955, 9.6, 0, 2)]), round=0.018)
    long = w.area(both([(0.415, 0.0), (0.420, 0.066), (0.50, 0.078), (0.70, 0.092), (0.90, 0.097), *arc(0.945, 5.9, 0, 2)]), round=0.018, turn=between)
    small = [(0.572, 0.208), (0.90, 0.243), *arc(0.945, 15.4, 27.0), (0.80, 0.403)]
    holes = wide | long | w.area(small, round=0.012) | w.area([(u, -s) for u, s in small], round=0.012)
    # inside every window the rim slopes back as a broad orange lip: the real opening ends further in
    wide_in = w.area(both([(0.455, 0.0), (0.466, 0.050), (0.500, 0.095), (0.560, 0.128), (0.650, 0.146), (0.85, 0.158), *arc(0.888, 10.2, 0, 2)]), round=0.022)
    long_in = w.area(both([(0.415, 0.0), (0.420, 0.066), (0.50, 0.078), (0.70, 0.092), (0.85, 0.096), *arc(0.882, 6.2, 0, 2)]), round=0.022, turn=between)
    small_in = [(0.572, 0.208), (0.84, 0.237), *arc(0.882, 15.8, 26.4), (0.77, 0.377)]
    open_in = wide_in | long_in | w.area(small_in, round=0.016) | w.area([(u, -s) for u, s in small_in], round=0.016)

    inside_u = w.area(both([(0.153, 0.0), (0.162, 0.042), (0.200, 0.086), (0.270, 0.116), (0.360, 0.134), (0.50, 0.148), (0.70, 0.160)]), round=0.02)
    # the raised U's: everything outside them (the thin arms, the hub between) lies a step lower
    u_shape = w.area(both([(0.110, 0.0), (0.118, 0.052), (0.160, 0.114), (0.230, 0.150), (0.340, 0.177), (0.572, 0.208), (0.90, 0.243), (0.96, 0.249)]), round=0.02)
    lower = Shape(lambda y, z: np.maximum(-u_shape(y, z), np.hypot(y, z) - 0.952))
    well = w.hole(0.252, 0, 0.066)
    w.layer(
        disc(1.0).cut(open_in, 0.004),
        edge=0.013,
        wall=lambda r: 0.24 - 0.10 * r if r < 0.868 else 0.03,
        draft=0.16,
        relief=[sink(inside_u, 0.032, 0.022), sink(lower, 0.022, 0.014), sink(well, 0.03, 0.008), sink(holes, 0.075, 0.058)],
    )
    w.bolts(r=0.252, n=5, turn=w.turn, level=0.012, size=0.050)
    w.cap(r=0.106, height=0.004, dome=0.004, ring=False)

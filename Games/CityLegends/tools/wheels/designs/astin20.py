"""astin_dbx (the 707): the 23 inch wheel with twenty ends. Ten Y spokes in mirrored pairs: a broad flat arm that runs
over the rim to its very edge, and a thin arm that leaves it at half radius. Satin dark grey, nothing machined.
Photos: https://forzaaa.com/cdn/shop/products/new-oem-707-style-aston-martin-dbx-2023-forged-wheels-DBX-707_3.jpg (traced),
https://assets.autobuzz.my/wp-content/uploads/2022/09/01115857/2022-aston-martin-dbx707-launch-malaysia-gallery.jpg (depth)"""

import math

from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="Astin20",
    cars=["astin_dbx"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=46.2,
    valve=297,
    tyre_front=(0.285, 0.784, 0.82),
    tyre_rear=(0.325, 0.779, 0.82),
    deep=0.05,
    paint=((93, 95, 102), 0.5, 0.36),
    cap_rgb=(40, 41, 45),
    bolt_rgb=(22, 22, 24),
    barrel_rgb=(58, 60, 65),
    caliper_rgb=(235, 205, 30),
    tol=0.0014,
    photo="Astin20",
)


def arc(r, a0, a1, k=3):
    a = [math.radians(a0 + (a1 - a0) * i / k) for i in range(k + 1)]
    return [(r * math.cos(q), r * math.sin(q)) for q in a]


def both(half):
    return half + [(u, -s) for u, s in reversed(half) if s > 0]


def build(w):
    w.bowl([(0.12, 0.095), (0.35, 0.073), (0.6, 0.050), (0.8, 0.031), (1.0, 0.012)])  # (0.012 back: the broad arms stand proud)
    between = w.turn + 36

    def windows(r1, k):
        """the three kinds of opening, out to radius r1"""
        mid = w.area(both([(0.196, 0.012), (0.225, 0.043), (0.262, 0.066), (0.31, 0.081), (0.40, 0.091), (0.88, 0.117), *arc(r1, 7.4 * 0.92 / r1, 0, 2)]), round=k)
        thin = w.area(both([(0.297, 0.030), (0.312, 0.050), (0.345, 0.062), (0.46, 0.081), (0.555, 0.090), (0.79, 0.103), (0.88, 0.108), *arc(r1, 6.8 * 0.92 / r1, 0, 2)]), round=k, turn=between)
        small = [(0.486, 0.188), (0.497, 0.168), (0.53, 0.164), (0.90, 0.180), *arc(r1, 11.35, 26.3), (0.79, 0.397), (0.60, 0.276), (0.505, 0.212)]
        return mid | thin | w.area(small, round=k) | w.area([(u, -s) for u, s in small], round=k)

    hole = windows(0.938, 0.030)
    # the broad arms: a flat top a little proud of the thin arms; the rim lies as high, so they run out flush
    broad = w.area([(0.30, 0.097), (0.40, 0.099), (0.90, 0.126), (1.03, 0.132), (1.03, 0.180), (0.90, 0.172), (0.53, 0.155), (0.42, 0.140)], round=0.01, mirror=True)
    seat = w.hole(0.205, 0, 0.053, turn=between)
    w.layer(disc(1.0).cut(hole, 0.004), edge=0.008, wall=lambda r: 0.24 - 0.10 * r, draft=0.14, relief=[lift(broad | ring(0.944, 1.2), 0.012, 0.007), sink(seat, 0.09, 0.008)])
    w.layer(ring(0.868, 0.955), bowl=[(0.0, 0.088), (0.868, 0.088), (0.955, 0.072), (1.05, 0.072)], edge=0.008, wall=0.035, draft=0.05)  # the second ledge
    w.bolts(r=0.205, n=5, turn=between, level=0.085, size=0.030)
    w.cap(r=0.106, height=0.010, dome=0.010)

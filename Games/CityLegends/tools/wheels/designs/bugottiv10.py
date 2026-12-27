"""bugotti_veyron_top: ten kinked spokes in five pairs, gloss orange-red. A narrow raised frame runs round every second
window; from it the metal falls in a broad slope into that window. The bolts sit on the lower hub between the frames.
Photos: https://commons.wikimedia.org/wiki/File:Bugatti_Veyron_16.4_Grand_Sport_Vitesse_WRC_(53269119627).jpg (traced),
https://www.gtspiritmedia.com/gtspirit/gallery/bugatti-veyron-gs-vitesse-wrc-edition/bugatti-veyron-gs-vitesse-14.jpg (second side)"""

import math

import numpy as np
from wheelkit import Shape, disc, sink

INFO = dict(
    name="BugottiV10",
    cars=["bugotti_veyron_top"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=98.6,
    tyre_front=(0.265, 0.680, 0.78),
    tyre_rear=(0.365, 0.710, 0.80),
    deep=0.04,
    paint=((232, 74, 24), 0.05, 0.2),
    cap_rgb=(232, 74, 24),
    bolt_rgb=(200, 201, 205),
    barrel_rgb=(214, 66, 22),
    caliper_rgb=(22, 22, 24),
    photo="BugottiV10",
    tol=0.0022,
)


def arc(r, a0, a1, k=3):
    a = [math.radians(a0 + (a1 - a0) * i / k) for i in range(k + 1)]
    return [(r * math.cos(q), r * math.sin(q)) for q in a]


def both(half):
    return half + [(u, -s) for u, s in reversed(half) if s > 0]


def build(w):
    w.bowl([(0.0, 0.222), (0.12, 0.222), (0.25, 0.190), (0.45, 0.138), (0.60, 0.100), (0.80, 0.045), (0.95, 0.004), (1.0, 0.0)])
    between = w.turn + 36
    # the window outside every bolt
    a_hole = w.area(both([(0.545, 0.0), (0.550, 0.050), (0.600, 0.100), (0.730, 0.194), (0.88, 0.326), *arc(0.950, 20.3, 0, 3)]), round=0.018)
    # the framed window between two bolts: its front edge and, a slope further in, its hole
    b_front = w.area(both([(0.312, 0.0), (0.320, 0.068), (0.355, 0.124), (0.423, 0.182), (0.515, 0.222), (0.60, 0.234), (0.70, 0.228), (0.896, 0.212), *arc(0.950, 13.2, 0, 2)]), round=0.03, turn=between)
    b_hole = w.area(both([(0.378, 0.0), (0.383, 0.034), (0.408, 0.068), (0.481, 0.106), (0.666, 0.142), (0.84, 0.167), *arc(0.885, 11.2, 0, 2)]), round=0.03, turn=between)  # (well inside the barrel: a slope that ends beside it tears)
    frame = w.area(both([(0.270, 0.0), (0.283, 0.090), (0.323, 0.150), (0.400, 0.216), (0.505, 0.262), (0.60, 0.275), (0.70, 0.268), (0.90, 0.252)]), round=0.03, turn=between)
    hub = Shape(lambda y, z: np.maximum(-frame(y, z), np.hypot(y, z) - 0.72))
    w.layer(
        disc(1.0).cut(a_hole, 0.004) - b_hole,
        top=disc(1.0) - b_front,
        flank=0.15,
        curve=0.9,
        edge=0.012,
        wall=lambda r: 0.26 - 0.10 * r if r < 0.862 else 0.03,
        draft=0.12,
        relief=[sink(hub, 0.028, 0.020), sink(w.hole(0.25, 0, 0.064), 0.03, 0.008)],
    )
    w.bolts(r=0.25, n=5, turn=w.turn, level=0.0, size=0.048)
    w.cap(r=0.110, height=0.004, dome=0.004, ring=False)

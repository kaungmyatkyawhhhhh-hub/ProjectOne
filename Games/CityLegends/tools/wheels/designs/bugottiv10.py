"""bugotti_veyron_top: ten softly bent spokes in five pairs, gloss orange-red. A narrow raised frame runs round every second
window; from it the metal falls in a broad slope into that window. The bolts sit on the lower hub between the frames.
Photos: https://commons.wikimedia.org/wiki/File:Bugatti_Veyron_16.4_Grand_Sport_Vitesse_WRC_(53269119627).jpg (traced),
https://www.gtspiritmedia.com/gtspirit/gallery/bugatti-veyron-gs-vitesse-wrc-edition/bugatti-veyron-gs-vitesse-14.jpg (second side)"""

import math

import numpy as np
from wheelkit import Shape, disc, ring, sink, smooth_line

INFO = dict(
    name="BugottiV10",
    cars=["bugotti_veyron_top"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=True,
    lip="none",
    turn=98.6,
    tyre_front=(0.265, 0.680, 0.78),
    tyre_rear=(0.365, 0.710, 0.80),
    deep=0.04,
    paint=((232, 70, 18), 0.05, 0.13),
    bright=((205, 206, 210), 0.95, 0.16),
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

    def soft(half, k=4):
        return [tuple(q) for q in smooth_line(half, k)]

    # the fork's window outside every bolt closes in a round crotch
    a_hole = w.area(both([*soft([(0.478, 0.0), (0.486, 0.034), (0.512, 0.066), (0.575, 0.100), (0.68, 0.166), (0.78, 0.240), (0.872, 0.312)], 3), *arc(0.950, 19.4, 0, 3)]), round=0.016)
    # the framed window between two bolts: its front edge and, a slope further in, its hole
    b_front = w.area(both([*soft([(0.318, 0.0), (0.321, 0.062), (0.347, 0.120), (0.412, 0.176), (0.505, 0.209), (0.62, 0.224), (0.76, 0.222), (0.895, 0.214)], 3), *arc(0.950, 13.0, 0, 2)]), round=0.014, turn=between)
    b_hole = w.area(both([*soft([(0.384, 0.0), (0.387, 0.046), (0.410, 0.086), (0.462, 0.122), (0.540, 0.142), (0.66, 0.154), (0.835, 0.165)], 3), *arc(0.885, 11.2, 0, 2)]), round=0.014, turn=between)  # (well inside the barrel: a slope that ends beside it tears)
    # from the frame's outer line the metal rolls softly down to the hub
    frame = b_front.grow(0.036)
    hub = Shape(lambda y, z: np.maximum(-frame(y, z), np.hypot(y, z) - 0.50))
    w.layer(w.hole(0.25, 0, 0.050), top=w.hole(0.25, 0, 0.010), flank=0.027, curve=0.75, bowl=[(0.0, 0.196 + w.deep), (1.05, 0.196 + w.deep)], edge=0.004, wall=0.03)
    w.layer(
        disc(1.0).cut(a_hole, 0.004) - b_hole,
        top=disc(1.0) - b_front,
        flank=0.15,
        curve=0.9,
        edge=0.014,
        wall=lambda r: 0.26 - 0.10 * r if r < 0.862 else 0.03,
        draft=0.12,
        relief=[sink(hub, 0.030, 0.085, soft=True), sink(w.hole(0.25, 0, 0.066), 0.012, 0.010), sink(ring(0.110, 0.117), 0.006, 0.003)],
    )
    w.machined(w.hole(0.25, 0, 0.052))
    w.bolts(r=0.25, n=5, turn=w.turn, level=0.064, size=0.034)
    w.cap(r=0.110, height=0.0015, dome=0.001, ring=False)

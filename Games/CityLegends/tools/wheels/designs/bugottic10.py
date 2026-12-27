"""bugotti_chiron: five long loops, one round every bolt; their ten arms bend out to the rim. Gloss black with a thin bright
cut line that runs round every loop and round the rim. Between two loops lies a black valley with a fine ridge.
Photos: https://i.pinimg.com/736x/97/48/15/97481590bc88becbf1d0b46a71a1c261.jpg (traced),
https://commons.wikimedia.org/wiki/File:Bugatti_Chiron_1.jpg (from the side, for the depth)"""

import math

from wheelkit import RX, disc, lift, ring, sink

INFO = dict(
    name="BugottiC10",
    cars=["bugotti_chiron"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=True,
    lip="thin",
    turn=-101.5,
    tyre_front=(0.285, 0.679, 0.82),
    tyre_rear=(0.355, 0.711, 0.82),
    deep=0.04,
    paint=((11, 11, 13), 0.1, 0.07),
    bright=((236, 235, 232), 1.0, 0.18),
    cap_rgb=(15, 15, 17),
    bolt_rgb=(24, 24, 27),
    barrel_rgb=(22, 22, 24),
    caliper_rgb=(20, 110, 190),
    valve=78,
    tol=0.0012,
    photo="BugottiC10",
)


def arc(r, a0, a1, k=3):
    a = [math.radians(a0 + (a1 - a0) * i / k) for i in range(k + 1)]
    return [(r * math.cos(q), r * math.sin(q)) for q in a]


def both(half):
    return half + [(u, -s) for u, s in reversed(half) if s > 0]


def domes(w, r, turn, level, size):
    """closed round caps on the maker's six-sided bolts (its bolts end flat). Listed before every other layer"""
    top = float(RX - w.bowl_x(r)) * w.sx + level - 0.031
    k = size * 0.80
    w.layer(w.hole(r, 0, k, n=5, turn=turn), bowl=[(0.0, top - 0.020), (1.05, top - 0.020)], edge=k, wall=0.02, relief=[sink(w.hole(r, 0, k * 0.5, n=5, turn=turn), 0.0, k * 0.3)])  # (a sink of 0 only draws rings, so the mesh has points there)


def build(w):
    w.bowl([(0.0, 0.170), (0.13, 0.170), (0.22, 0.128), (0.30, 0.088), (0.40, 0.055), (0.50, 0.032), (0.62, 0.016), (0.80, 0.005), (0.95, 0.0), (1.0, 0.0)])
    between = w.turn + 36
    outer = w.area(both([(0.141, 0.0), (0.141, 0.058), (0.170, 0.106), (0.20, 0.138), (0.25, 0.173), (0.30, 0.203), (0.40, 0.233), (0.50, 0.248), (0.70, 0.264), (0.90, 0.274), (1.05, 0.282)]), round=0.03)
    inner = w.area(both([(0.160, 0.0), (0.160, 0.052), (0.186, 0.092), (0.21, 0.117), (0.25, 0.147), (0.30, 0.174), (0.40, 0.205), (0.50, 0.218), (0.70, 0.227), (0.80, 0.226), *arc(0.950, 13.6, 0, 3)]), round=0.02)
    # the holes: inside a loop from the bolt's seat outward, and between two loops
    a_hole = w.area(both([(0.288, 0.0), (0.290, 0.090), (0.318, 0.158), (0.40, 0.191), (0.50, 0.205), (0.70, 0.215), (0.80, 0.215), *arc(0.940, 13.0, 0, 3)]), round=0.024)
    b_hole = w.area(both([(0.485, 0.0), (0.495, 0.036), (0.555, 0.092), (0.70, 0.182), (0.88, 0.300), *arc(0.940, 19.5, 0, 3)]), round=0.024, turn=between)
    line = (outer - inner) | ring(0.957, 1.0)
    valley = disc(0.90) - outer
    seat = inner & disc(0.40)  # a closed black pocket round the bolt
    domes(w, 0.227, w.turn, 0.045, 0.053)
    ridge = w.bar([(0.20, 0.0, 0.020), (0.46, 0.0, 0.006)], turn=between)
    w.layer(
        disc(1.0) - a_hole - b_hole,
        edge=0.008,
        wall=lambda r: 0.26 - 0.10 * r,
        draft=0.16,
        relief=[sink(valley, 0.026, 0.014), sink(seat, 0.040, 0.014), lift(ridge, 0.014, 0.010)],
    )
    w.machined(line)
    w.bolts(r=0.227, n=5, turn=w.turn, level=0.045, size=0.053)
    w.cap(r=0.118, height=0.006, dome=0.006, ring=False)

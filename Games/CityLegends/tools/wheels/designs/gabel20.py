"""audy_r8_4s: 20 inch, five V pairs of stems that fork half way into two slim arms each: twenty ends on the rim, not evenly
spread (12 and 24 degrees by turns). All gloss black, five bolts in dark wells between the pairs, a small flat cap.
Traced from commons.wikimedia.org File:2018_Audi_R8_V10_Plus_Quattro_(41962).jpg (rear wheel) and
File:2016_Audi_R8_V10_Plus_Quattro_FSi_S_Tronic_5.2.jpg (front wheel: the same drawing, half as deep)."""

from designs.rete15 import Tuck, finish
from wheelkit import disc, ring, sink

INFO = dict(
    name="Gabel20",
    cars=["audy_r8_4s"],
    repeats=5,
    spokes=20,
    bolts=5,
    machined=False,
    lip="thin",
    turn=26.9,
    tyre_front=(0.245, 0.655, 0.82),  # 245/30 R20: 0.83 by its size
    tyre_rear=(0.305, 0.691, 0.785),  # 305/30 R20
    deep=0.09,
    paint=((21, 21, 23), 0.3, 0.15),
    cap_rgb=(24, 24, 26),
    bolt_rgb=(52, 53, 56),
    barrel_rgb=(24, 24, 26),
    caliper_rgb=(118, 120, 123),
    photo="Gabel20",
    tol=0.0016,
)


def build(w):
    # (front wheel: flat out to the fork, then down into the hub)
    w.bowl([(0.12, 0.150), (0.20, 0.138), (0.30, 0.086), (0.40, 0.040), (0.48, 0.015), (0.62, 0.009), (0.80, 0.006), (1.0, 0.0)])
    stem = w.bar([(0.13, 0.024, 0.062), (0.28, 0.083, 0.062), (0.478, 0.170, 0.056)], mirror=True)
    inner = w.bar([(0.478, 0.170, 0.056), (0.555, 0.159, 0.042), (0.975, 0.105, 0.039)], mirror=True)
    outer = w.bar([(0.478, 0.170, 0.056), (0.555, 0.244, 0.042), (0.85, 0.496, 0.039)], mirror=True)
    root = w.area([(0.10, -0.045), (0.10, 0.045), (0.268, 0.062), (0.268, -0.062)], round=0.004)  # a pair's foot is one solid plate
    net = stem.join(root, 0.008).join(inner, 0.004).join(outer, 0.004).join(disc(0.150), 0.03).join(ring(0.966, 1.0), 0.008)
    w.layer(Tuck(net), edge=0.007, wall=lambda r: 0.20 - 0.11 * r, draft=0.10)
    t2 = w.turn + 36
    well = w.hole(0.212, 0, 0.058, turn=t2)
    w.layer(disc(0.285), level=0.045, edge=0.010, wall=0.10, draft=0.2, relief=[sink(well, 0.055, 0.006)])
    w.layer(ring(0.930, 0.975), level=0.030, edge=0.010, wall=0.05, draft=0.3)
    w.bolts(r=0.212, n=5, turn=t2, level=0.098, size=0.035)
    w.cap(r=0.114, height=0.010, dome=0.006)
    finish(w)

"""lambrini_lp640: 18 inch, gloss black. Five wide main arms that lie level with the rim and flow into it, and under each a
second straight arm that lies deeper, with a sickle-shaped gap between the two. The wheel has a hand: the second arm is always
on the clockwise side. Five deep bolt wells cut into the round middle.
Outline from a straight-on photo of the same wheel in silver, depth from
commons.wikimedia.org File:LAMBORGHINI_MURCIELAGO_China.jpg (the black wheel, three-quarter from the front)."""

from designs.rete15 import Tuck, finish
from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="Artiglio5",
    cars=["lambrini_lp640"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=9.4,
    tyre_front=(0.245, 0.629, 0.78),  # 245/35 R18
    tyre_rear=(0.335, 0.658, 0.78),  # 335/30 R18 (0.75 by the numbers; the kit has no such ratio)
    deep=0.05,
    paint=((21, 21, 23), 0.25, 0.25),
    cap_rgb=(26, 26, 28),
    bolt_rgb=(38, 38, 41),
    barrel_rgb=(24, 24, 26),
    caliper_rgb=(222, 92, 24),
    photo="Artiglio5",
)


def build(w):
    w.bowl([(0.12, 0.098), (0.20, 0.090), (0.25, 0.074), (0.30, 0.052), (0.36, 0.027), (0.42, 0.010), (0.48, 0.002), (0.56, 0.0), (1.0, 0.0)])
    # the main arm with the boss's edge at its foot
    arm = w.area(
        [(0.10, 0.10), (0.225, 0.150), (0.262, 0.140), (0.30, 0.135), (0.40, 0.128), (0.50, 0.124), (0.60, 0.120), (0.70, 0.117), (0.80, 0.115), (0.925, 0.113),
         (0.955, 0.0), (0.930, -0.190), (0.903, -0.156), (0.880, -0.121), (0.850, -0.087), (0.812, -0.053), (0.770, -0.022), (0.720, 0.002), (0.670, 0.022), (0.620, 0.036),
         (0.570, 0.045), (0.520, 0.048), (0.470, 0.046), (0.420, 0.037), (0.380, 0.021), (0.352, 0.001), (0.330, -0.024), (0.300, -0.055), (0.270, -0.090), (0.246, -0.130), (0.230, -0.162), (0.214, -0.192), (0.10, -0.12)],
        round=0.009,
    )
    front = arm.join(disc(0.270), 0.035).join(ring(0.915, 1.0), 0.007)
    # the bolt wells: wide scoops that run out into the arm and open sideways into the big window; between them the middle stands up
    well = w.bar([(0.232, 0.050, 0.150), (0.268, 0.056, 0.130)]).join(w.bar([(0.236, 0.05, 0.10), (0.225, 0.20, 0.13)]), 0.02)
    w.layer(Tuck(front), edge=0.009, wall=lambda r: 0.13 - 0.03 * r, draft=0.2, relief=[lift(disc(0.172), 0.020, 0.014), sink(well, 0.080, 0.016)])
    # the second arm, deeper, from under the boss to the rim's inner wall
    low = w.area(
        [(0.18, 0.015), (0.330, 0.0), (0.350, -0.018), (0.375, -0.034), (0.410, -0.044), (0.45, -0.047), (0.55, -0.052), (0.65, -0.056), (0.738, -0.057), (0.765, -0.049), (0.80, -0.026), (0.95, 0.0),
         (0.95, -0.200), (0.80, -0.190), (0.75, -0.185), (0.65, -0.177), (0.55, -0.171), (0.45, -0.166), (0.35, -0.163), (0.20, -0.158), (0.16, -0.10)],
        round=0.006,
    )
    under = [(0.12, 0.125), (0.25, 0.108), (0.32, 0.092), (0.45, 0.074), (0.60, 0.060), (0.75, 0.046), (0.90, 0.038), (1.0, 0.036)]
    if w.deep:  # (the wide rear wheel: the same extra depth as the main arm gets)
        under = [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in under]
    w.layer(low, bowl=under, edge=0.009, wall=0.085, draft=0.15)
    w.bolts(r=0.240, n=5, turn=w.turn + 12, level=0.066, size=0.046, style="hex")
    w.cap(r=0.112, height=0.026, dome=0.008, ring=True)
    finish(w)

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
    tol=0.0011,
)


def build(w):
    w.bowl([(0.12, 0.098), (0.20, 0.090), (0.25, 0.074), (0.30, 0.052), (0.36, 0.027), (0.42, 0.010), (0.48, 0.002), (0.56, 0.0), (1.0, 0.0)])
    # the main arm with the boss's edge at its foot
    arm = w.area(
        [(0.10, 0.10), (0.225, 0.150), (0.262, 0.140), (0.30, 0.135), (0.40, 0.128), (0.50, 0.124), (0.60, 0.120), (0.70, 0.117), (0.80, 0.115), (0.925, 0.113),
         (0.955, 0.0), (0.930, -0.190), (0.903, -0.156), (0.880, -0.121), (0.850, -0.087), (0.812, -0.053), (0.770, -0.022), (0.720, 0.002), (0.670, 0.022), (0.620, 0.036),
         (0.570, 0.045), (0.520, 0.048), (0.470, 0.046), (0.420, 0.037), (0.380, 0.021), (0.352, 0.001), (0.330, -0.024), (0.300, -0.055), (0.272, -0.092), (0.248, -0.130), (0.231, -0.163), (0.210, -0.194), (0.10, -0.12)],
        round=0.009, soft=0.03,  # (soft: a fillet where the window ends between two arms)
    )
    front = arm.join(disc(0.270), 0.035).join(ring(0.915, 1.0), 0.007)
    # the bolt wells: clean deep tubes, a little longer than wide; between them the round plate in the middle stands up
    well = w.bar([(0.230, 0.049, 0.128), (0.252, 0.053, 0.126)])
    plate = disc(0.206) | well.grow(-0.009)  # (its step crosses a well only on the well's floor)
    w.layer(Tuck(front), edge=0.009, wall=lambda r: 0.13 - 0.03 * r, draft=0.2, relief=[lift(plate, 0.012, 0.006), sink(well, 0.080, 0.007)])
    # the second arm, deeper, from under the boss to the rim's inner wall
    low = w.area(
        [(0.18, 0.015), (0.330, 0.0), (0.352, -0.028), (0.392, -0.0435), (0.745, -0.0575), (0.775, -0.047), (0.80, -0.026), (0.95, 0.0),
         (0.95, -0.1965), (0.16, -0.152), (0.16, -0.10)],  # (both long edges dead straight)
        round=0.016,
    )
    under = [(0.12, 0.125), (0.25, 0.108), (0.32, 0.092), (0.45, 0.074), (0.60, 0.060), (0.75, 0.046), (0.90, 0.038), (1.0, 0.036)]
    if w.deep:  # (the wide rear wheel: the same extra depth as the main arm gets)
        under = [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in under]
    w.layer(low, bowl=under, edge=0.009, wall=0.085, draft=0.15)
    w.bolts(r=0.240, n=5, turn=w.turn + 12, level=0.062, size=0.044, style="hex")
    w.cap(r=0.112, height=0.022, dome=0.006, ring=True)
    finish(w)

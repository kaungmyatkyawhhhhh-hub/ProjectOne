"""Mercedes-Maybach S 680 (Z223): 21 inch forged wheel, gloss black with cut bright lines. 34 thin arms in 17 tulips: the two arms
of a tulip run close together from the hub, bend apart in a soft wave at 0.6 of the radius and reach the thin cut rim edge evenly
spaced. A black dished panel fills every tulip. A cut round cover hides the bolts, a polished cap stands out of it.
Photo (a front wheel, 8 degrees off straight): https://commons.wikimedia.org/wiki/File:Mercedes-Maybach_Z223_S_680_MANUFAKTUR_Rubellite_Red_(12).jpg"""

from wheelkit import disc, ring, sink

INFO = dict(
    name="BentzTulip34",
    cars=["bentz_s680"],
    repeats=17,
    spokes=34,
    bolts=5,
    machined=True,
    lip="none",
    turn=82.2,
    tyre_front=(0.265, 0.719, 0.79),
    tyre_rear=(0.285, 0.733, 0.775),
    deep=0.0,
    paint=((15, 15, 17), 0.35, 0.13),
    bright=((222, 223, 226), 0.88, 0.25),
    cap_rgb=(18, 18, 20),
    bolt_rgb=(60, 60, 62),
    barrel_rgb=(26, 26, 29),
    caliper_rgb=(120, 120, 122),
    valve=-56,
    tol=0.0029,
    photo="BentzTulip34",
)

ARM = [(0.20, 0.0200, 0.0225), (0.50, 0.0265, 0.030), (0.58, 0.0305, 0.031), (0.64, 0.0435, 0.031), (0.71, 0.0640, 0.031), (0.79, 0.0772, 0.031), (0.90, 0.0838, 0.031), (1.0, 0.0860, 0.032)]


def both(pts):
    """a half outline from the inner to the outer end -> the whole one, without a corner on the middle line"""
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def build(w):
    w.bowl([(0.12, 0.230), (0.185, 0.224), (0.268, 0.188), (0.35, 0.161), (0.6, 0.076), (0.8, 0.037), (1.0, 0.0)])
    arms = w.bar(ARM, mirror=True)
    face = (arms | disc(0.296)).join(ring(0.967, 1.0), 0.006)
    # the panel inside a tulip: to the middle of both arms, dished
    panel = w.area(both([(0.26, 0.020), (0.55, 0.028), (0.70, 0.061), (0.80, 0.077), (0.98, 0.085)]), round=0.0)
    dish = w.area(both([(0.62, 0.010), (0.77, 0.043), (0.935, 0.050)]), round=0.009)
    # a polished sleeve rises out of the cover in a hollow curve and carries the cap
    w.layer(disc(0.186), level=-0.060, top=disc(0.122), flank=0.050, curve=2, edge=0.004, wall=0.03, draft=0.1)
    w.layer(face, edge=0.004, wall=lambda r: 0.17 - 0.09 * r, draft=0.08, relief=[sink(ring(0.262, 0.270), 0.006, 0.003)])
    # black: the panels, and between the tulips a shelf inside the rim's edge (one piece: that saves a thousand triangles)
    w.layer((panel | ring(0.880, 1.0)) & disc(0.975), level=0.038, edge=0.006, wall=0.08, draft=0.1, relief=[sink(dish, 0.024, 0.010)])
    w.machined((face.grow(-0.002) & disc(0.994)) - ring(0.2635, 0.2685) - disc(0.1115))  # (the joint is a dark line)
    w.bolts(style="none")
    w.cap(r=0.108, height=0.064, dome=0.006)

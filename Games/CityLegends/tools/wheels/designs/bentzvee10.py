"""Mercedes SLS AMG Black Series (C197): 20 inch forged wheel, satin black with one bright cut line round the rim's edge. Five
wide Vs with slim straight arms, ten arms evenly spaced at the rim; each arm has a flat crest and slanted sides, a small hole
in every V's foot and the bolts sunk between the feet. The outline is traced from the show car (same wheel with cut crests), a
rear wheel nearly straight on: https://commons.wikimedia.org/wiki/File:Mercedes_Benz_AMG_SLS_Black_(8229781090).jpg
The black finish and the sides: https://commons.wikimedia.org/wiki/File:2014_Mercedes-Benz_SLS_AMG_Black_Series.jpg"""

from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="BentzVee10",
    cars=["bentz_sls"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=True,
    lip="none",
    turn=88.6,
    tyre_front=(0.275, 0.675, 0.77),
    tyre_rear=(0.325, 0.703, 0.77),
    deep=0.0,  # traced from the rear wheel
    paint=((27, 27, 30), 0.3, 0.38),
    bright=((210, 211, 214), 0.88, 0.30),
    cap_rgb=(18, 18, 20),
    bolt_rgb=(12, 12, 13),
    barrel_rgb=(30, 30, 33),
    caliper_rgb=(200, 118, 36),
    valve=-55,
    tol=0.0013,
    photo="BentzVee10",
)


def both(pts):
    """a half outline from the inner to the outer end -> the whole one, without a corner on the middle line"""
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def build(w):
    w.bowl([(0.12, 0.215), (0.24, 0.165), (0.35, 0.085), (0.6, 0.040), (0.8, 0.023), (1.0, 0.0)])
    # the flat crests (cut bright on the show car), then the whole V with its slanted sides
    arm = w.bar([(0.29, 0.082, 0.064), (0.40, 0.138, 0.046), (0.50, 0.176, 0.036), (0.70, 0.253, 0.028), (0.93, 0.329, 0.024), (1.0, 0.352, 0.024)], mirror=True)
    foot = w.area(both([(0.172, 0.024), (0.30, 0.105), (0.31, 0.040)]), round=0.012)
    crest = arm.join(foot, 0.02)
    wide = w.bar([(0.29, 0.082, 0.086), (0.40, 0.138, 0.076), (0.50, 0.176, 0.070), (0.70, 0.253, 0.062), (0.93, 0.329, 0.056), (1.0, 0.352, 0.056)], mirror=True)
    vee = wide.join(w.area(both([(0.10, 0.045), (0.172, 0.052), (0.27, 0.110), (0.30, 0.04)]), round=0.02), 0.02)
    t2 = w.turn + 36
    web = w.area(both([(0.10, 0.07), (0.25, 0.135), (0.40, 0.130)]), round=0.0, turn=t2).cut(w.hole(0.458, 0, 0.112, turn=t2), 0.015)
    seats = w.hole(0.209, 0, 0.056, turn=t2)
    small = w.hole(0.225, 0, 0.018)
    # the bolts: a round steel head with a dark hollow (the ring here, the dark hexagon inside it is the bolt piece)
    heads = w.hole(0.209, 0, 0.047, turn=t2) - w.hole(0.209, 0, 0.030, turn=t2)
    crown = ring(0.125, 0.1335)  # (the bright line round the cap: the edge of one solid collar)
    w.layer(disc(0.1335), level=-0.018, edge=0.005, wall=0.07, draft=0.05)
    w.layer(vee & disc(0.968), top=crest, flank=0.035, edge=0.006, wall=lambda r: 0.18 - 0.09 * r, draft=0.12, relief=[sink(small, 0.05, 0.005)])
    w.layer(ring(0.962, 1.0), edge=0.006, wall=0.08, draft=0.1)
    # the hub between the Vs' feet, lower, with the bolts
    w.layer(disc(0.215) | web, level=0.020, edge=0.007, wall=0.13, draft=0.12, relief=[sink(seats, 0.05, 0.008), lift(heads, 0.050, 0.007)])
    w.machined(ring(0.975, 0.995) | crown)
    w.bolts(r=0.209, n=5, turn=t2, level=0.064, size=0.0245)
    w.cap(r=0.1215, height=0.020, dome=0.010)

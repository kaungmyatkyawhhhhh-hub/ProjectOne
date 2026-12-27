"""Mercedes SL65 AMG Black Series (R230): 20 inch forged wheel. Twelve flat cut arms in six pairs that run straight into the cut
rim edge, dark sides, and one round cut cover over the bolts: a fine joint line crosses every arm where the cover ends.
Photo (a rear wheel, nearly straight on, from about 6 m):
https://commons.wikimedia.org/wiki/File:Mercedes-Benz_SL65_AMG_Black_Series_-_Flickr_-_Alexandre_Pr%C3%A9vot_(1).jpg"""

from wheelkit import disc, lift, ring

INFO = dict(
    name="BentzTwin12",
    cars=["bentz_sl65bs"],
    repeats=6,
    spokes=12,
    bolts=5,
    machined=True,
    lip="none",
    turn=-20.0,
    tyre_front=(0.265, 0.668, 0.775),
    tyre_rear=(0.325, 0.703, 0.77),
    deep=0.0,  # traced from the rear wheel
    paint=((36, 37, 42), 0.4, 0.28),
    bright=((218, 219, 222), 0.88, 0.28),
    cap_rgb=(18, 18, 21),
    bolt_rgb=(60, 60, 62),
    barrel_rgb=(48, 50, 57),
    caliper_rgb=(175, 175, 178),
    valve=222,
    tol=0.0007,
    photo="BentzTwin12",
)


def both(pts):
    """a half outline from the inner to the outer end -> the whole one, without a corner on the middle line"""
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def build(w):
    w.bowl([(0.12, 0.150), (0.24, 0.125), (0.35, 0.070), (0.6, 0.020), (0.8, 0.014), (1.0, 0.0)])
    # a whole pair, and the long opening between its arms
    pair = w.area(both([(0.10, 0.092), (0.20, 0.106), (0.50, 0.138), (0.70, 0.160), (0.99, 0.193)]), round=0.0)
    gap = w.area(both([(0.176, 0.028), (0.30, 0.045), (0.50, 0.070), (0.70, 0.099), (0.948, 0.134)]), round=0.026)
    face = disc(0.206).join(pair, 0.022) & disc(0.975)
    face = face.join(ring(0.950, 1.0), 0.022).cut(gap, 0)
    w.layer(disc(0.137), level=-0.044, edge=0.005, wall=0.03, draft=0.05)  # (the ring round the cap, one piece)
    w.layer(face, edge=0.007, wall=lambda r: 0.19 - 0.09 * r, draft=0.10,
            relief=[lift(disc(0.158), 0.030, 0.012)])
    w.machined((face.grow(-0.003) & disc(0.994)) - ring(0.2595, 0.2655) - disc(0.129))  # (the cover's joint is a dark line, no groove: that broke the light on the arms)
    w.bolts(style="none")
    w.cap(r=0.1255, height=0.058, dome=0.008)

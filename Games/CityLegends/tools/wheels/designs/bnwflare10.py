"""BMW M5 (E60): 19 inch style 166M. Ten single spokes, slim in the middle and flaring wide into the rim's edge, each with one
shallow channel down its middle that gets deeper towards the rim. Satin silver. Bolts in every second spoke's foot, small
holes in the others. Photo (nearly straight on): https://commons.wikimedia.org/wiki/File:BMW_E60_M5_Wheel.JPG"""

from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="BnwFlare10",
    cars=["bnw_m5_e60"],
    repeats=10,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=91.9,
    tyre_front=(0.255, 0.687, 0.755),
    tyre_rear=(0.285, 0.682, 0.76),
    deep=0.0,  # front 8.5J ET12 and rear 9.5J ET28 lie equally deep
    paint=((180, 181, 178), 0.55, 0.36),
    bright=((180, 181, 178), 0.55, 0.36),
    cap_rgb=(24, 24, 27),
    bolt_rgb=(15, 15, 17),
    barrel_rgb=(150, 151, 149),
    caliper_rgb=(60, 60, 62),
    valve=69,
    tol=0.0011,
    photo="BnwFlare10",
)


def both(pts):
    """a half outline from the inner to the outer end -> the whole one, without a corner on the middle line"""
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def build(w):
    # (many points: with a few the curve waves between them and the light ripples along the spokes)
    w.bowl([(0.12, 0.247), (0.16, 0.2367), (0.2, 0.2223), (0.24, 0.2039), (0.3, 0.1721), (0.36, 0.1404), (0.42, 0.1088), (0.48, 0.0779), (0.54, 0.0493),
            (0.6, 0.0266), (0.66, 0.0133), (0.72, 0.0075), (0.78, 0.0049), (0.84, 0.0033), (0.9, 0.002), (0.96, 0.0008), (1.0, 0.0)])
    spoke = w.area(both([(0.10, 0.03), (0.26, 0.075), (0.34, 0.057), (0.42, 0.047), (0.50, 0.046), (0.60, 0.050), (0.70, 0.060), (0.80, 0.078), (0.90, 0.104), (1.0, 0.136)]), round=0.04)
    face = (disc(0.285).join(spoke, 0.035) & disc(0.975)).join(ring(0.955, 1.0), 0.012)
    # (it starts at a small hole beside the cap, or right behind a bolt)
    channel = w.bar([(0.226, 0, 0.040), (0.32, 0, 0.044)], n=5, turn=w.turn + 36) | w.bar([(0.296, 0, 0.044), (0.60, 0, 0.043), (0.80, 0, 0.041), (0.950, 0, 0.036)])
    groove = w.bar([(0.56, 0, 0.010), (0.72, 0, 0.017), (0.85, 0, 0.021), (0.945, 0, 0.018)])
    seats = w.hole(0.228, 0, 0.062, n=5)
    hollow = w.hole(0.228, 0, 0.043, n=5)
    small = w.hole(0.226, 0, 0.023, n=5, turn=w.turn + 36)
    w.layer(
        face, edge=0.008, wall=lambda r: 0.17 - 0.08 * r, draft=0.2,
        relief=[sink(channel, 0.009, 0.010), sink(groove, 0.018, 0.008), sink(seats, 0.040, 0.019), sink(hollow, 0.05, 0.004), lift(ring(0.05, 0.133), 0.014, 0.004), sink(small, 0.07, 0.006)],
    )
    w.bolts(r=0.228, n=5, turn=w.turn, level=0.088, size=0.035)
    w.cap(r=0.121, height=0.017, dome=0.012)

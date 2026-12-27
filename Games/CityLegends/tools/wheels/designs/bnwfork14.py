"""BMW M5 CS (F90): 20 inch forged wheel in satin gold bronze. Seven forks that stand a step higher than the flat hub, each with
a fine slot running into its V, fourteen thin arms up to the rim's edge; behind them a lower shelf all round. Five deep bolt
holes. Photo: https://commons.wikimedia.org/wiki/File:BMW_F90_M5_CS_Frozen_Deep_Green_Metallic_(16).jpg (a rear wheel)"""

from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="BnwFork14",
    cars=["bnw_m5_f90"],
    repeats=7,
    spokes=14,
    bolts=5,
    machined=False,
    lip="none",
    turn=-1.0,
    tyre_front=(0.275, 0.700, 0.775),
    tyre_rear=(0.285, 0.707, 0.77),
    deep=0.03,
    paint=((190, 163, 132), 0.5, 0.42),
    bright=((190, 163, 132), 0.5, 0.42),
    cap_rgb=(26, 26, 28),
    bolt_rgb=(17, 16, 16),
    barrel_rgb=(150, 128, 104),
    caliper_rgb=(200, 30, 38),
    valve=-78,
    photo="BnwFork14",
)


def both(pts):
    """a half outline from the inner to the outer end -> the whole one, without a corner on the middle line"""
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def build(w):
    w.bowl([(0.12, 0.235), (0.24, 0.205), (0.35, 0.125), (0.6, 0.020), (0.8, 0.012), (1.0, 0.0)])
    fork = w.area(both([(0.302, 0.028), (0.40, 0.031), (0.50, 0.040), (0.56, 0.054), (0.65, 0.085), (0.75, 0.120), (0.90, 0.163), (1.0, 0.190)]), round=0.012)
    vee = w.area(both([(0.540, 0.003), (0.60, 0.027), (0.70, 0.060), (0.80, 0.090), (0.90, 0.122), (0.962, 0.141)]), round=0.006)
    front = (fork & disc(0.975)).cut(vee & disc(0.958), 0).join(ring(0.958, 1.0), 0.010)
    slot = w.slot(0.412, 0.56, 0.007, 0.012)
    # the flat hub, a step lower, running out under the forks' feet
    foot = w.area(both([(0.10, 0.05), (0.27, 0.075), (0.35, 0.052), (0.45, 0.036), (0.56, 0.030)]), round=0.02)
    hub = disc(0.292).join(foot, 0.05)
    t5 = 28.5
    holes = w.hole(0.205, 0, 0.064, n=5, turn=t5)
    heads = w.hole(0.205, 0, 0.041, n=5, turn=t5) - w.hole(0.205, 0, 0.025, n=5, turn=t5)  # (a round head with a dark hollow)
    small = w.hole(0.228, 0, 0.021, n=5, turn=t5 + 36)
    pads = w.area([(0.128, 0.026), (0.178, 0.026), (0.178, -0.026), (0.128, -0.026)], round=0.004, n=5, turn=t5 + 36)
    w.layer(front, edge=0.008, wall=lambda r: 0.17 - 0.08 * r, draft=0.12, relief=[sink(slot, 0.024, 0.004)])
    w.layer(pads, level=0.021, edge=0.005, wall=0.02, draft=0.05)  # (a piece of their own: as a relief they put creases in the hub)
    w.layer(hub, level=0.027, edge=0.006, wall=0.13, draft=0.15, relief=[sink(holes, 0.063, 0.005), lift(heads, 0.012, 0.004), sink(small, 0.05, 0.005)])
    # the shelf between the arms, just inside the rim's edge
    w.layer(ring(0.895, 0.970), level=0.042, edge=0.010, wall=0.05, draft=0.1)
    w.bolts(r=0.205, n=5, turn=t5, level=0.096, size=0.0215)
    w.cap(r=0.108, height=0.012, dome=0.008)

"""BMW M3 GTS (E92): 19 inch style 359M. Eight Y forks = sixteen thin arms (counted on two photos; the old data said 7 / 14):
a wide foot, the fork at half the radius, arms with a narrow crest and sloping sides that flare into the rim. Hub flat and
deep, then a steep rise to the fork. All satin black.
Photos: https://commons.wikimedia.org/wiki/File:BMW_M3_GTS_-_Flickr_-_Alexandre_Pr%C3%A9vot_(5).jpg and ..._(11).jpg"""

from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="BnwFork16",
    cars=["bnw_m3_e92"],
    repeats=8,
    spokes=16,
    bolts=5,
    machined=False,
    lip="none",
    turn=22.5,  # the middle line of the first Y
    tyre_front=(0.255, 0.661, 0.78),
    tyre_rear=(0.285, 0.654, 0.79),
    deep=0.05,
    paint=((42, 42, 45), 0.4, 0.40),
    bright=((42, 42, 45), 0.4, 0.40),
    cap_rgb=(22, 22, 25),
    bolt_rgb=(128, 130, 136),
    barrel_rgb=(42, 42, 45),
    caliper_rgb=(170, 172, 175),
    valve=97,
    photo="BnwFork16",
)


def both(pts):
    """a half outline that starts and ends on the middle line -> the whole one (so no corner is rounded on the middle)"""
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def build(w):
    w.bowl([(0.12, 0.205), (0.30, 0.180), (0.45, 0.095), (0.6, 0.028), (0.8, 0.014), (1.0, 0.0)])
    # between two Ys: a long U, its sides nearly parallel, its inner end round
    u_win = w.area(
        both([(0.318, 0.045), (0.342, 0.096), (0.395, 0.124), (0.48, 0.134), (0.62, 0.136), (1.05, 0.107)]),
        round=0.03, turn=w.turn + 22.5,
    )
    # inside a Y: a V with a small round foot
    v_win = w.area(both([(0.505, 0.012), (0.62, 0.054), (1.05, 0.264)]), round=0.02)
    metal = disc(1.0).cut(u_win, 0).cut(v_win, 0)
    rim = ring(0.957, 1.0)
    # the crest: broad on the foot, one narrow line down the middle of every arm, on into the rim's edge
    line = w.bar([(0.40, 0.006, 0.03), (0.50, 0.031, 0.022), (0.60, 0.073, 0.015), (0.80, 0.165, 0.012), (0.97, 0.249, 0.013)], curve=True, mirror=True)
    crest = (metal.grow(-0.026) & disc(0.5)).join(line, 0.015) | ring(0.966, 0.992)
    stud = w.hole(0.23, 0, 0.037, n=5, turn=54)  # (long nuts stand far out of wide dark seats)
    seats = w.hole(0.23, 0, 0.054, n=5, turn=54)  # (a bolt stands in the middle of a U)
    small = w.hole(0.21, 0, 0.016, n=5, turn=18)
    w.layer(
        (metal & disc(0.965)).join(rim, 0.035), top=crest, flank=0.034, curve=1.0, edge=0.006, wall=lambda r: 0.17 - 0.08 * r, draft=0.15,
        relief=[sink(seats, 0.065, 0.008), lift(stud, 0.090, 0.004), sink(small, 0.04, 0.006)],
    )
    w.bolts(r=0.23, n=5, turn=54, level=-0.028, size=0.031)
    w.cap(r=0.135, height=0.02, dome=0.012)

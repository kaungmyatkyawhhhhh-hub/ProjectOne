"""BMW M4 (F82): 19 inch style 437M. Five pairs of straight arms with a long slot in every pair. The arms' outer half and the
rim's edge are cut bright; at half the radius the bright face stops with a slanted step and gloss black goes on to the hub.
Bolts between the pairs. Photo (a rear wheel, nearly straight on):
https://commons.wikimedia.org/wiki/File:The_rear_tire_wheel_of_BMW_M4_Coup%C3%A9_(F82).JPG"""

import numpy as np
from wheelkit import disc, lift, ring

INFO = dict(
    name="BnwTwin10",
    cars=["bnw_m4_f82"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=True,
    lip="none",
    turn=100.3,
    tyre_front=(0.255, 0.661, 0.78),
    tyre_rear=(0.275, 0.675, 0.77),
    deep=0.0,  # front 9J ET29 and rear 10J ET40 lie equally deep
    paint=((8, 8, 10), 0.3, 0.12),
    bright=((244, 245, 248), 0.92, 0.24),
    cap_rgb=(20, 20, 22),
    bolt_rgb=(128, 130, 135),
    barrel_rgb=(26, 26, 28),
    caliper_rgb=(26, 46, 130),
    valve=139,
    tol=0.0012,
    photo="BnwTwin10",
)


def both(pts):
    """a half outline from the inner to the outer end -> the whole one, without a corner on the middle line"""
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def build(w):
    w.bowl([(0.12, 0.228), (0.35, 0.170), (0.6, 0.066), (0.8, 0.010), (1.0, 0.0)])
    # the bright part of an arm, with its slanted step at half the radius
    face = w.area([(0.462, 0.127), (0.55, 0.139), (0.70, 0.150), (0.99, 0.160), (0.99, 0.050), (0.93, 0.059), (0.80, 0.076), (0.65, 0.085), (0.503, 0.086)], round=0.006, mirror=True)
    front = (face & disc(0.975)).join(ring(0.957, 1.0), 0.016)
    # the black arms: from the step on each becomes a slim raised rib that runs up to the cap
    arms = w.area(both([(0.10, 0.052), (0.18, 0.062), (0.25, 0.078), (0.33, 0.101), (0.41, 0.120), (0.465, 0.126), (0.51, 0.118), (0.70, 0.128), (0.98, 0.138)]), round=0.02) & disc(0.975)
    opening = w.area(both([(0.10, 0.015), (0.20, 0.022), (0.33, 0.030), (0.50, 0.035), (0.932, 0.040)]), round=0.02)
    pocket = w.area(both([(0.09, 0.023), (0.20, 0.031), (0.30, 0.047), (0.495, 0.083), (0.53, 0.105), (0.97, 0.105)]), round=0.02)
    # the plate deep behind the ribs: it carries the bolts and runs up the arms in a round web; the slot starts at 0.38
    plate = disc(0.330).join(arms.grow(-0.012), 0.16) - w.area(both([(0.368, 0.018), (0.390, 0.055), (0.60, 0.060)]), round=0.01)
    plate = plate & disc(0.50)
    t2 = w.turn + 36
    heads = w.hole(0.224, 0, 0.055, turn=t2) - w.hole(0.224, 0, 0.034, turn=t2)
    small = w.hole(0.240, 0, 0.012)
    w.layer(front, edge=0.005, wall=lambda r: 0.18 - 0.08 * r, draft=0.12)
    w.layer(disc(0.133), level=-0.006, edge=0.004, wall=0.09, draft=0.05)
    w.layer(arms.cut(opening, 0), level=0.018, top=disc(2.0) - pocket, flank=0.075, edge=0.008, wall=lambda r: np.interp(r, [0.27, 0.42], [0.09, 0.14]), draft=0.12)
    w.layer(plate, level=0.072, edge=0.008, wall=0.10, draft=0.12, relief=[lift(heads, 0.038, 0.007), lift(small, 0.020, 0.004)])
    w.machined((front.grow(-0.003) & disc(0.994)) | heads | ring(0.124, 0.134) | small)
    w.bolts(r=0.224, n=5, turn=t2, level=0.074, size=0.0275)
    w.cap(r=0.1205, height=0.016, dome=0.012)

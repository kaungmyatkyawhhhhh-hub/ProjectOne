"""lambrini_lp570: 19 inch forged, five pairs of straight spokes. Each spoke has a ridge near its outer edge, lies level with
the rim to about four tenths of the way in and then turns down to a hub that sits deep; the rim ends in a wide sloped edge.
Outline from commons.wikimedia.org File:Lamborghini_Gallardo_Superleggera_LP_570-4_5204cc_registered_September_2010_03.jpg
(sharp, wide angle taken out) and a straight-on photo of the same wheel in grey."""

import math

import numpy as np
from designs.tasca10 import star_bolts
from wheelkit import disc, sink

INFO = dict(
    name="Doppio10",
    cars=["lambrini_lp570"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=36.53,
    tyre_front=(0.235, 0.647, 0.80),  # 235/35 R19
    tyre_rear=(0.295, 0.660, 0.785),  # 295/30 R19
    deep=0.03,
    paint=((114, 116, 115), 0.85, 0.22),
    cap_rgb=(22, 22, 24),
    bolt_rgb=(66, 62, 59),
    barrel_rgb=(78, 79, 78),
    caliper_rgb=(25, 25, 27),
    photo="Doppio10",
    tol=0.0013,
)


def both(half):
    return half + [(u, -s) for u, s in reversed(half) if s]


def turned(pts, deg):
    """the same points seen from a middle line that lies deg further round"""
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(u * c + v * s, -u * s + v * c) for u, v in pts]


def window(edge, r, wide):
    """the wide window between two pairs, in its own frame: one side from the spoke's outer edge, the outer side on the radius r"""
    side = [(u, -s) for u, s in turned(edge, 36)]
    arc = [(r * math.cos(math.radians(a)), r * math.sin(math.radians(a))) for a in (wide, wide * 0.75, wide * 0.5, wide * 0.25)]
    return both(side + arc + [(r, 0.0)])


def depth(r):
    """the sides below the flank: thin at the rim, deep at the hub (measured on the photo); on the rim's own edge deep enough to meet the barrel"""
    return float(np.interp(r, [0.30, 0.45, 0.60, 0.75, 0.845, 0.872, 1.0], [0.125, 0.125, 0.080, 0.045, 0.028, 0.050, 0.050]))


def build(w):
    # level with the rim, then a hard crease at 0.415 and a straight slope down to the level hub
    w.bowl([(0.12, 0.164), (0.228, 0.163), (0.244, 0.156), (0.30, 0.1065), (0.35, 0.0605), (0.40, 0.0145), (0.4145, 0.0012), (0.419, 0.0), (1.0, 0.0)])
    t2 = w.turn + 36
    # the body's outline ...
    wide = w.area(window([(0.172, 0.098), (0.20, 0.101), (0.40, 0.126), (0.60, 0.157), (0.80, 0.195), (0.84, 0.204)], 0.884, 21.0), round=0.016, turn=t2)
    pocket = w.area(both([(0.280, 0.0), (0.284, 0.019), (0.33, 0.032), (0.42, 0.044), (0.47, 0.054), (0.60, 0.074), (0.80, 0.103), (0.855, 0.110), (0.884, 0.092), (0.887, 0.0)]), round=0.012)
    # ... and the upper face inside its ridges
    wide_top = w.area(window([(0.150, 0.086), (0.22, 0.085), (0.41, 0.102), (0.50, 0.119), (0.70, 0.147), (0.89, 0.172)], 0.943, 23.2), round=0.012, turn=t2)
    pocket_top = w.area(both([(0.268, 0.0), (0.272, 0.022), (0.33, 0.044), (0.42, 0.062), (0.47, 0.063), (0.60, 0.080), (0.80, 0.108), (0.905, 0.122), (0.935, 0.106), (0.938, 0.0)]), round=0.012)
    body, top = disc(1.0) - wide - pocket, disc(1.0) - wide_top - pocket_top
    # the bolt holes: wide scoops that open outwards into the slot between the pair's two spokes
    well = w.bar([(0.206, 0, 0.126), (0.242, 0, 0.118)])
    w.layer(body, top=top, flank=0.045, edge=0.004, wall=depth, draft=0.12, relief=[sink(well, 0.090, 0.006)])
    w.bolts(r=0.212, n=5, turn=w.turn, level=0.060, size=0.034, style="round")
    star_bolts(w)
    w.cap(r=0.115, height=0.012, dome=0.006, ring=False)

"""California: 20 inch, ten slim spokes in five V pairs that run out into a thin bright rim edge. The whole front is cut bright,
every side is painted grey and slants in; drop-shaped bolt wells point outwards.
Photos: 360wheels.com.hk 70001449 (straight on: camera, outline), platinumautohaus 13591/16 (at an angle: depth, colours)."""

import math

from wheelkit import disc, ring, sink

INFO = dict(
    name="Vcoast10",
    cars=["ferrara_california"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=True,
    lip="thin",
    turn=18.4,
    tyre_front=(0.245, 0.679, 0.80),
    tyre_rear=(0.285, 0.708, 0.78),
    deep=0.05,
    paint=((124, 124, 128), 0.6, 0.34),
    bright=((238, 239, 242), 0.72, 0.24),
    cap_rgb=(240, 190, 8),
    bolt_rgb=(170, 171, 174),
    barrel_rgb=(104, 104, 107),
    caliper_rgb=(175, 20, 25),
    photo="Vcoast10",
)


def both(p):
    """a half outline and its mirror image"""
    return p + [(u, -s) for u, s in reversed(p) if s != 0]


def wide(p):
    """points of the wide window, read beside the V: turned so that the window's own middle line is s = 0"""
    c, s = math.cos(math.radians(36)), math.sin(math.radians(36))
    return both([(u * c + v * s, u * s - v * c) for u, v in p])


def rear(w, p):
    """a layer's own depths plus the wide rear wheel's extra depth (the maker adds `deep` to the main bowl only)"""
    return [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in p]


def build(w):
    w.bowl([(0.10, 0.050), (0.24, 0.036), (0.50, 0.010), (0.97, 0.0), (1.0, 0.0)])
    half = w.turn + 36
    # the front edge of the windows
    n1 = w.area(both([(0.4270, 0.006), (0.4310, 0.018), (0.4430, 0.037), (0.4650, 0.058), (0.50, 0.0800), (0.55, 0.1005), (0.60, 0.1195), (0.70, 0.1580), (0.80, 0.1970), (0.90, 0.2350), (0.922, 0.2440), (0.938, 0.2440), (0.949, 0.2330), (0.9560, 0.1950), (0.9700, 0.1000), (0.9750, 0.02)]), round=0.006)
    w1 = w.area(wide([(0.1780, 0.1330), (0.1880, 0.1215), (0.2050, 0.1120), (0.2300, 0.1055), (0.2600, 0.1010), (0.30, 0.0965), (0.35, 0.0950), (0.40, 0.0985), (0.45, 0.1110), (0.50, 0.1275), (0.60, 0.1630), (0.70, 0.2000), (0.80, 0.2360), (0.90, 0.2730), (0.918, 0.2800), (0.9290, 0.2890), (0.9280, 0.3030), (0.9000, 0.3750), (0.8500, 0.4780), (0.8010, 0.5560)]), round=0.006, turn=half)
    # where the slanted sides end
    n2 = w.area(both([(0.5180, 0.010), (0.5230, 0.026), (0.5400, 0.045), (0.5700, 0.063), (0.62, 0.0850), (0.70, 0.1160), (0.78, 0.1450), (0.84, 0.1750), (0.90, 0.2090), (0.932, 0.2250), (0.945, 0.2100), (0.957, 0.1000), (0.961, 0.02)]), round=0.012)
    w2 = w.area(wide([(0.2450, 0.1800), (0.2580, 0.1690), (0.2850, 0.1600), (0.33, 0.1555), (0.38, 0.1570), (0.45, 0.1660), (0.55, 0.1930), (0.65, 0.2210), (0.75, 0.2520), (0.84, 0.2760), (0.90, 0.2880), (0.914, 0.2960), (0.911, 0.3080), (0.8850, 0.3760), (0.8350, 0.4760), (0.7860, 0.5480)]), round=0.012, turn=half)
    face = disc(1.02) - n1 - w1
    well = w.area(both([(0.1370, 0.010), (0.1410, 0.030), (0.1580, 0.056), (0.1850, 0.0715), (0.2150, 0.0745), (0.2480, 0.0650), (0.2820, 0.0430), (0.3040, 0.0190), (0.3150, 0.0030)]), round=0.008)
    w.layer(disc(1.0) - n2 - w2, top=face, flank=0.215, edge=0.006, wall=0.08, draft=0.15, relief=[sink(well, 0.135, 0.010)])
    # the rim's inside: one smooth light slope, then a steep dark end
    w.layer(ring(0.858, 0.985), bowl=rear(w, [(0.858, 0.104), (0.965, 0.022), (0.985, 0.020)]), edge=0.010, wall=0.04, draft=0.05)
    w.layer(ring(0.829, 0.868), bowl=rear(w, [(0.829, 0.190), (0.858, 0.122), (0.868, 0.116)]), edge=0.006, wall=0.05, draft=0.1)
    w.machined((face & disc(1.0)) - well.grow(0.002))
    w.bolts(r=0.2078, n=5, turn=w.turn, level=0.072, size=0.041, style="round")
    w.cap(r=0.100, height=0.006, dome=0.006)

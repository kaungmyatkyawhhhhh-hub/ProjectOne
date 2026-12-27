"""911 GT3 RS (991.2): 20 / 21 inch, centre lock. Ten slim spokes in five pairs; the two of a pair are joined at the rim and at
the hub by one deep scooped pocket with slanted walls, the windows between the pairs show a stepped inner band. A rounded
collar round a black nut with teeth. Satin black all over.
Photos: elferspot chp_4972 (front wheel, outline), brwheel 20 inch 991 II (depth), chicagomotorcars 2019 (same wheel on the car)."""

from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="Zentra10",
    cars=["porsha_gt3"],
    repeats=5,
    spokes=10,
    bolts=0,  # centre lock
    machined=False,
    lip="none",
    turn=-8.97,
    tyre_front=(0.265, 0.692, 0.80),
    tyre_rear=(0.325, 0.728, 0.80),
    deep=0.05,
    paint=((36, 36, 38), 0.5, 0.27),
    cap_rgb=(18, 18, 20),
    bolt_rgb=(30, 30, 33),
    barrel_rgb=(28, 28, 30),
    caliper_rgb=(240, 190, 0),
    photo="Zentra10",
    tol=0.0020,
)


def both(p):
    """a half outline and its mirror image"""
    return p + [(u, -s) for u, s in reversed(p) if s != 0]


def rear(w, p):
    """a layer's own depths plus the wide rear wheel's extra depth (the maker adds `deep` to the main bowl only)"""
    return [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in p]


def build(w):
    w.bowl([(0.10, 0.108), (0.25, 0.100), (0.40, 0.082), (0.60, 0.050), (0.80, 0.020), (0.95, 0.002), (1.0, 0.0)])
    # the nut: a flat black flange, on it a ring with teeth round a blank cap
    w.layer(disc(0.181), bowl=rear(w, [(0.09, 0.100), (0.181, 0.100)]), edge=0.005, wall=0.05, draft=0.0)
    w.centre_lock(r=0.140, teeth=20, height=0.050)
    # a pair of spokes (outside), the pocket between them (top edge) and the opening at its bottom
    pair = w.area(both([(0.10, 0.100), (0.24, 0.100), (0.30, 0.1115), (0.40, 0.143), (0.50, 0.1735), (0.60, 0.2015), (0.70, 0.2275), (0.76, 0.2395), (0.80, 0.2415), (0.85, 0.2395), (0.90, 0.2325), (0.94, 0.2270), (1.02, 0.2270)]), round=0.012)
    pocket = w.area(both([(0.2535, 0.030), (0.259, 0.049), (0.30, 0.0660), (0.40, 0.111), (0.50, 0.1455), (0.60, 0.1765), (0.70, 0.2050), (0.76, 0.2175), (0.80, 0.2190), (0.85, 0.2155), (0.90, 0.2065), (0.932, 0.190), (0.951, 0.163), (0.962, 0.115), (0.968, 0.04)]), round=0.012)
    hole = w.area(both([(0.352, 0.030), (0.366, 0.055), (0.40, 0.076), (0.50, 0.110), (0.60, 0.139), (0.65, 0.151), (0.70, 0.158), (0.75, 0.1545), (0.79, 0.147), (0.813, 0.132), (0.827, 0.10), (0.833, 0.04)]), round=0.012)
    rim = ring(0.963, 1.0)
    top = pair.join(disc(0.248), 0.035) | rim  # (it reaches past the outer outline: a shared line would tremble)
    body = (pair.join(disc(0.310), 0.03) | rim) - hole
    w.layer(body - disc(0.1815), top=top.grow(0.015) - pocket, flank=0.130, edge=0.006, wall=lambda r: 0.17 - 0.07 * r, draft=0.12, relief=[lift(ring(0.176, 0.246), 0.020, 0.030, soft=True)])
    # the inner band behind the windows: slope, groove, ledge
    free = pocket.grow(0.012)
    w.layer(ring(0.905, 0.99) - free, bowl=rear(w, [(0.905, 0.090), (0.964, 0.014), (0.99, 0.010)]), edge=0.004, wall=0.05, draft=0.05)
    w.layer(ring(0.812, 0.915) - free, bowl=rear(w, [(0.812, 0.128), (0.915, 0.112)]), edge=0.006, wall=0.05, draft=0.1, relief=[sink(ring(0.866, 0.899), 0.026, 0.008)])
    w.cap(r=0.086, height=0.006, dome=0.006)

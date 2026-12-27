"""911 GT3 RS (991.2): 20 / 21 inch, centre lock. Ten slim spokes in five pairs; the two of a pair are joined at the rim and at
the hub by one deep scooped pocket with slanted walls, the windows between the pairs show a stepped inner band. A rounded
collar round a black nut with teeth. Satin black all over.
Photos: elferspot chp_4972 (front wheel, outline), brwheel 20 inch 991 II (depth), chicagomotorcars 2019 (same wheel on the car)."""

from wheelkit import disc, ring, sink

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
    paint=((28, 28, 30), 0.40, 0.36),
    cap_rgb=(18, 18, 20),
    bolt_rgb=(30, 30, 33),
    barrel_rgb=(28, 28, 30),
    caliper_rgb=(240, 190, 0),
    photo="Zentra10",
)


def both(p):
    """a half outline and its mirror image"""
    return p + [(u, -s) for u, s in reversed(p) if s != 0]


def build(w):
    w.bowl([(0.10, 0.108), (0.25, 0.100), (0.40, 0.082), (0.60, 0.050), (0.80, 0.020), (0.95, 0.002), (1.0, 0.0)])
    # the nut: flat black flange, teeth round a blank cap
    slot = w.area([(0.139, 0.0085), (0.103, 0.0060), (0.103, -0.0060), (0.139, -0.0085)], round=0.0, n=20, turn=0)
    w.layer(disc(0.181), bowl=[(0.09, 0.060), (0.120, 0.062), (0.138, 0.082), (0.146, 0.100), (0.181, 0.100)], edge=0.004, wall=0.05, draft=0.0, relief=[sink(slot, 0.018, 0.003)])
    # a pair of spokes (outside), the pocket between them (top edge) and the opening at its bottom
    pair = w.area(both([(0.10, 0.100), (0.24, 0.100), (0.30, 0.1115), (0.40, 0.143), (0.50, 0.1735), (0.60, 0.2015), (0.70, 0.2275), (0.76, 0.2395), (0.80, 0.2415), (0.85, 0.2395), (0.90, 0.2325), (0.94, 0.2270), (1.02, 0.2270)]), round=0.012)
    pocket = w.area(both([(0.2535, 0.030), (0.259, 0.049), (0.30, 0.0660), (0.40, 0.111), (0.50, 0.1455), (0.60, 0.1765), (0.70, 0.2050), (0.76, 0.2175), (0.80, 0.2190), (0.85, 0.2155), (0.90, 0.2065), (0.932, 0.190), (0.951, 0.163), (0.962, 0.115), (0.968, 0.04)]), round=0.012)
    hole = w.area(both([(0.352, 0.030), (0.366, 0.055), (0.40, 0.076), (0.50, 0.110), (0.60, 0.139), (0.65, 0.151), (0.70, 0.158), (0.75, 0.1545), (0.79, 0.147), (0.813, 0.132), (0.827, 0.10), (0.833, 0.04)]), round=0.012)
    rim = ring(0.963, 1.0)
    top = pair.join(disc(0.248), 0.035) | rim
    body = (pair.join(disc(0.310), 0.03) | rim) - hole
    w.layer(body - disc(0.1815), top=top - pocket, flank=0.115, edge=0.006, wall=lambda r: 0.17 - 0.07 * r, draft=0.12, relief=[sink(ring(0.198, 0.222), 0.014, 0.010, soft=True)])
    # the inner band behind the windows: slope, groove, ledge
    w.layer(ring(0.812, 0.99) - pocket.grow(0.01), bowl=[(0.812, 0.125), (0.858, 0.118), (0.866, 0.150), (0.900, 0.145), (0.910, 0.095), (0.962, 0.014), (0.99, 0.010)], edge=0.005, wall=0.06, draft=0.1)
    w.cap(r=0.093, height=0.040, dome=0.006)

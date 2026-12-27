"""Huracan STO: 20 inch, centre lock. Eleven slim stems with a rib between two ridges; every stem forks into two arms, two
neighbours' arms meet in a knot at 0.61 and fork again to the rim: a star mesh. Black all over, the nut red with a thin black lip
(as in the photo). Traced from the front photo; depth from a side view of the bare forging.
Photo: ogaraboutique.com/cdn/shop/files/Lamborghini_Huracan_STO_Center_Lock_Rim_Badge.jpg"""

from wheelkit import disc, ring, sink

INFO = dict(
    name="Elevestar",
    cars=["lambrini_sto"],
    repeats=11,
    spokes=11,
    bolts=0,  # centre lock
    machined=True,  # (two colours in one picture: here black and the red nut, no cut metal)
    lip="none",
    turn=270,
    tyre_front=(0.245, 0.655, 0.81),
    tyre_rear=(0.305, 0.691, 0.79),
    deep=0.05,
    paint=((27, 27, 30), 0.5, 0.18),
    bright=((205, 26, 34), 0.5, 0.18),
    cap_rgb=(18, 18, 20),
    bolt_rgb=(34, 34, 37),
    barrel_rgb=(30, 30, 33),
    caliper_rgb=(235, 95, 20),
    photo="Elevestar",
)


def rear(w, p):
    """a layer's own depths plus the wide rear wheel's extra depth (the maker adds `deep` to the main bowl only)"""
    return [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in p]


def build(w):
    w.bowl([(0.12, 0.095), (0.18, 0.088), (0.245, 0.050), (0.45, 0.032), (0.7, 0.014), (1.0, 0.0)])
    # the nut: a smooth outer ring, inside it 18 teeth that grip between 18 others
    nut = disc(0.178)
    slot = w.area([(0.154, 0.0125), (0.119, 0.0195), (0.119, -0.0195), (0.154, -0.0125)], round=0.0, n=18, turn=272)
    tooth = w.area([(0.138, 0.003), (0.110, 0.0155), (0.110, -0.0155), (0.138, -0.003)], round=0.0, n=18, turn=272)
    w.layer(nut, bowl=rear(w, [(0.10, 0.052), (0.135, 0.040), (0.16, 0.036), (0.178, 0.042)]), edge=0.006, wall=0.10, draft=0.0, relief=[sink(slot - tooth, 0.020, 0.003)])
    w.machined(disc(0.1745))
    # the stem: two ridges that run on as the arms, a rib between them that stops before the fork
    stem = w.bar([(0.10, 0, 0.086), (0.25, 0, 0.080), (0.43, 0, 0.070)])
    inner = w.bar([(0.42, 0.0215, 0.028), (0.452, 0.030, 0.028), (0.603, 0.174, 0.026)], mirror=True, soft=0.02)
    outer = w.bar([(0.598, 0.1705, 0.026), (0.94, 0.0765, 0.0215)], mirror=True, soft=0.012)
    rim = ring(0.961, 1.0)
    # the windows behind the stems end earlier (0.93) than the ones between them (0.961)
    foot = w.area([(0.930, -0.085), (0.930, 0.085), (1.0, 0.098), (1.0, -0.098)], round=0.008)
    mesh = stem.join(inner, 0.015).join(outer, 0.02).join(rim, 0.015).join(foot, 0.006)
    groove = w.bar([(0.20, 0.0170, 0.011), (0.425, 0.0155, 0.011)], mirror=True).join(w.bar([(0.428, 0.012, 0.012), (0.428, -0.012, 0.012)]), 0.002)
    w.layer(mesh, edge=0.0088, wall=0.15, draft=0.10, relief=[sink(groove, 0.022, 0.005), sink(ring(0.979, 1.02), 0.008, 0.004)])
    # the hub's body, deep between the stems' feet
    w.layer(disc(0.232), level=0.075, edge=0.02, wall=0.10, draft=0.3)
    w.cap(r=0.097, height=0.030, dome=0.004)

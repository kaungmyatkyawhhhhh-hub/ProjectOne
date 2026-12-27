"""599 GTO: 20 inch. Five stems that fork at 0.43 into two straight thin arms, ten arms in all, hub dished, bolts on low pads
between the stems, a groove in the rim's band, behind the windows a wall and a light shelf. Satin grey, not cut.
Photos: dkeng.co.uk 1588695494_ferrari_599gto_15 (front wheel, outline), carscoops Ferrari-599-GTO-13 (depth)."""

from wheelkit import disc, ring, sink

INFO = dict(
    name="Grigiofork",
    cars=["ferrara_599"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=73.33,
    tyre_front=(0.285, 0.679, 0.82),
    tyre_rear=(0.315, 0.729, 0.78),
    deep=0.05,
    paint=((124, 125, 128), 0.6, 0.32),
    cap_rgb=(236, 190, 10),
    bolt_rgb=(150, 149, 147),
    barrel_rgb=(104, 105, 107),
    caliper_rgb=(175, 25, 30),
    photo="Grigiofork",
)


def both(p):
    """a half outline and its mirror image"""
    return p + [(u, -s) for u, s in reversed(p) if s != 0]


def rear(w, p):
    """a layer's own depths plus the wide rear wheel's extra depth (the maker adds `deep` to the main bowl only)"""
    return [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in p]


def build(w):
    w.bowl([(0.10, 0.108), (0.16, 0.090), (0.22, 0.064), (0.42, 0.030), (0.70, 0.012), (0.93, 0.0), (1.0, 0.0)])
    stem = w.area(both([(0.0, 0.115), (0.100, 0.115), (0.107, 0.090), (0.125, 0.0685), (0.155, 0.0535), (0.20, 0.0475), (0.25, 0.0480), (0.30, 0.0540), (0.35, 0.0665), (0.40, 0.0910), (0.45, 0.1175), (0.55, 0.1675), (0.65, 0.2235), (0.75, 0.2805), (0.858, 0.3420), (0.98, 0.4100)]), round=0.012)
    window = w.area(both([(0.428, 0.012), (0.436, 0.028), (0.456, 0.048), (0.50, 0.0850), (0.55, 0.1155), (0.65, 0.1730), (0.75, 0.2310), (0.842, 0.2850), (0.868, 0.3000)]), round=0.012)
    window = window | (w.area([(0.60, 0.144), (0.86, 0.2945), (1.0, 0.345), (1.0, -0.345), (0.86, -0.2945), (0.60, -0.144)], round=0.0) & disc(1.1))
    rim = ring(0.9275, 1.0)
    face = ((stem & disc(0.99)).cut(window & disc(0.9275), 0.012)).join(rim, 0.016) | disc(0.128)
    w.layer(face, edge=0.007, wall=lambda r: 0.17 - 0.07 * r, draft=0.10, relief=[sink(ring(0.962, 0.977), 0.012, 0.0078)])
    # behind the windows: a wall, then a light shelf
    w.layer(ring(0.826, 0.940), bowl=rear(w, [(0.826, 0.036), (0.895, 0.018), (0.940, 0.012)]), edge=0.008, wall=0.05, draft=0.1, relief=[sink(disc(0.943), 0.112, 0.046)])
    # the seats of the bolts: a collar round each one, from there the metal falls away and runs into the stems
    half = w.turn + 36
    pad = w.area(both([(0.06, 0.12), (0.20, 0.175), (0.338, 0.175), (0.322, 0.125), (0.303, 0.075), (0.292, 0.035), (0.289, 0.01)]), round=0.02, turn=half)
    seat = w.hole(0.205, 0, 0.0655, turn=half)
    w.layer(pad, top=w.hole(0.205, 0, 0.074, turn=half), level=0.034, flank=0.095, edge=0.008, wall=0.05, draft=0.1, relief=[sink(seat, 0.040, 0.005)])
    w.bolts(r=0.205, n=5, turn=half, level=0.062, size=0.044, style="round")
    w.cap(r=0.1015, height=0.012, dome=0.008)

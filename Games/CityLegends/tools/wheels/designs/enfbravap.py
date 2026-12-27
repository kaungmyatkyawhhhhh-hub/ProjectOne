"""Urus Performante: 23 inch forged, seven straight Y spokes, their flat strips parted by thin grooves, five bolts between
bent ridges on a round hub; gloss black (yellow cars wear it black; the same wheel is also sold with cut faces).
Photos: forzaaa.com OEM-STYLE-23-INCH-FORGED-WHEELS...URUS-PERFORMANTE-2022_1 (traced), pegasusautos.com IMG_7061 (hub),
caricos.com 2023_lamborghini_urus_performante_30 (black, depth), amberdrive.de Urus-Performante-Yellow-Side (colours)."""

from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="Enfbravap",
    cars=["lambrini_urusp"],
    repeats=7,
    spokes=7,
    bolts=5,
    machined=False,
    lip="none",
    turn=91,
    tyre_front=(0.285, 0.784, 0.80),
    tyre_rear=(0.325, 0.779, 0.81),
    deep=0.05,
    paint=((17, 17, 19), 0.15, 0.16),
    cap_rgb=(14, 14, 16),
    bolt_rgb=(112, 104, 95),
    barrel_rgb=(20, 20, 22),
    caliper_rgb=(235, 185, 10),
    photo="Enfbravap",
    tol=0.0023,
)


def build(w):
    w.bowl([(0.12, 0.25), (0.255, 0.236), (0.31, 0.2), (0.715, 0.036), (0.9, 0.008), (1.0, 0.0)])
    # the flat strips: stem, two arms, a long piece of rim inside the fork, a short one between two forks
    stem = w.area([(0.312, 0.0265), (0.697, 0.0265), (0.697, -0.0265), (0.312, -0.0265)], round=0.018)
    arm = w.area([(0.713, 0.028), (0.738, 0.014), (0.757, 0.022), (0.945, 0.338), (0.932, 0.366), (0.914, 0.358), (0.716, 0.050)], round=0.012, mirror=True)
    near = arm.grow(0.013)  # the groove round an arm
    band = ring(0.957, 0.9985)
    # inside the fork the band gets wider where it meets the arms
    corner = w.area([(0.905, 0.265), (0.955, 0.205), (1.0, 0.25), (0.97, 0.36), (0.93, 0.33)], round=0.015, mirror=True)
    strips = (stem | arm | (band.join(corner, 0.02)).cut(near, 0.004))
    # the metal under them, with soft corners
    spokes = (stem.grow(0.017) | arm.grow(0.013)).join(ring(0.945, 1.0), 0.02)
    hub = disc(0.288)
    body = spokes.join(hub, 0.05)
    bolt = w.turn - 360 / 7  # one bolt stands in line with a spoke
    ridge = w.area([(0.098, 0.036), (0.112, 0.064), (0.168, 0.128), (0.188, 0.128), (0.262, 0.084), (0.262, 0.058), (0.192, 0.082), (0.172, 0.082), (0.120, 0.036)], round=0.012, mirror=True, n=5, turn=bolt)
    pocket = w.hole(0.2, 0, 0.05, n=5, turn=bolt)
    w.layer(body, top=strips | disc(0.305), flank=0.022, edge=0.008, wall=lambda r: 0.17 - 0.09 * r, draft=0.22,
            relief=[lift(ridge, 0.024, 0.009), sink(pocket, 0.045, 0.01)])
    # behind: the rim's inner slope, and between two forks a wider shelf
    shelf = w.area([(0.80, -0.075), (0.80, 0.075), (0.99, 0.12), (0.99, -0.12)], round=0.01, turn=w.turn + 180 / 7)
    w.layer(ring(0.905, 0.99) | (shelf & ring(0.845, 0.99)), bowl=[(1.0, 0.02), (0.955, 0.03), (0.84, 0.13)], edge=0.006, wall=0.05, draft=0.1)
    w.bolts(r=0.2, n=5, turn=bolt, level=0.068, size=0.035, style="round")
    w.cap(r=0.1, height=0.0, dome=0.006, ring=False)

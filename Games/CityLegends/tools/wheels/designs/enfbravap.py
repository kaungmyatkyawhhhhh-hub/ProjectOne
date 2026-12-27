"""Urus Performante: 23 inch forged, seven straight Y spokes, their flat strips parted by thin grooves, five bolts between
bent ridges on a round hub; gloss black: our yellow car wears it all
black (monzaexotics.com Lamborgini-Urus-1, amberdrive.de), the cut faces of the traced photo belong to a grey car.
Photos: forzaaa.com OEM-STYLE-23-INCH-FORGED-WHEELS...URUS-PERFORMANTE-2022_1 (traced), pegasusautos.com IMG_7061 (hub),
forzaaa.com forged-wheels-urus-perfomante_5 (all black: hub, bolts), caricos.com 2023_lamborghini_urus_performante_30 (depth), amberdrive.de Urus-Performante-Yellow-Side (colours)."""

import math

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
    paint=((16, 16, 18), 0.15, 0.1),
    cap_rgb=(14, 14, 16),
    bolt_rgb=(52, 52, 56),
    barrel_rgb=(20, 20, 22),
    caliper_rgb=(235, 185, 10),
    photo="Enfbravap",
    tol=0.0021,
)


def build(w):
    w.bowl([(0.12, 0.25), (0.255, 0.236), (0.31, 0.2), (0.715, 0.036), (0.9, 0.008), (1.0, 0.0)])
    # the flat strips: stem, two arms, a long piece of rim inside the fork, a short one between two forks
    stem = w.area([(0.312, 0.0265), (0.703, 0.0250), (0.703, -0.0250), (0.312, -0.0265)], round=0.014)
    arm = w.area([(0.711, 0.0285), (0.7345, 0.0065), (0.7475, 0.0065), (0.945, 0.338), (0.932, 0.366), (0.914, 0.358), (0.713, 0.046)], round=0.010, mirror=True)
    near = arm.grow(0.009)  # the groove round an arm
    band = ring(0.957, 0.9985)
    # inside the fork the band gets wider where it meets the arms
    corner = w.area([(0.905, 0.265), (0.955, 0.205), (1.0, 0.25), (0.97, 0.36), (0.93, 0.33)], round=0.015, mirror=True)
    strips = (stem | arm | (band.join(corner, 0.02)).cut(near, 0.004))
    # one body under them, wider than the strips, with soft corners
    spokes = stem.grow(0.024).join(arm.grow(0.015), 0.035).join(ring(0.945, 1.0), 0.02)
    hub = disc(0.288)
    body = spokes.join(hub, 0.05)
    bolt = w.turn - 360 / 7  # one bolt stands in line with a spoke
    # two broad bent bars hold every bolt's well
    ridge = w.area([(0.100, 0.031), (0.100, 0.054), (0.172, 0.100), (0.190, 0.100), (0.264, 0.078), (0.264, 0.046), (0.200, 0.060), (0.172, 0.060)], round=0.008, mirror=True, n=5, turn=bolt)
    pocket = w.hole(0.2, 0, 0.053, n=5, turn=bolt)
    w.layer(body, top=strips | disc(0.305), flank=0.022, edge=0.008, wall=lambda r: 0.17 - 0.09 * r, draft=0.22,
            relief=[lift(ridge, 0.020, 0.0065), sink(pocket, 0.055, 0.008)])
    # behind: the rim's inner slope, all the way round (the small shelves between two forks are left out: they flashed white)
    w.layer(ring(0.905, 0.99), bowl=[(1.0, 0.02), (0.955, 0.03), (0.905, 0.066)], edge=0.006, wall=0.05, draft=0.1)
    w.bolts(r=0.2, n=5, turn=bolt, level=0.060, size=0.037, style="round")
    w.cap(r=0.1, height=0.0, dome=0.006, ring=False)
    own_bolts(w, 0.2, 5, bolt, 0.060, 0.037)


def own_bolts(w, r, n, turn, level, size):
    """round bolts with a six-pointed socket (the kit's round one is a blank button); the valve stays the kit's"""
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return  # (only the drawing is wanted)
    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut(info) if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)

    def nut(info):
        def fill(bm):
            X, s, x = 1 / w.sx, size, float(w.bowl_x(r)) - level / w.sx
            an = [i / 12 * math.tau for i in range(12)]
            # x (rim radii in front of the seat), radius at the star's points, radius between them
            prof = [(-0.03, 1.24, 1.24), (0.003, 1.24, 1.24), (0.007, 1.04, 1.04), (0.007, 1.0, 1.0), (0.025, 1.0, 1.0), (0.031, 0.88, 0.88), (0.031, 0.66, 0.54), (0.010, 0.60, 0.48), (0.010, 0.001, 0.001)]
            for i in range(n):
                a = math.radians(turn) + i / n * math.tau
                at = lib.Matrix.Translation((x, r * math.cos(a), r * math.sin(a))) @ lib.Matrix.Rotation(a, 4, "X")
                lib.sub_mesh(bm, lambda b: lib.lathe(b, [(p * X, q * s) for p, q, _ in prof], 0, angles=an, radius=lambda k, j, q: prof[k][1 + j % 2] * s), at)
            w.lug = None  # (the kit then only draws the valve)
            lib.kit_nuts_piece(w, info)(bm)

        return fill

    w.own_nut = nut

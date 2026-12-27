"""Revuelto: 21 / 22 inch forged. Five straight Y spokes with flat faces, a tapered slot in every stem, wide flat feet on the rim,
a thin groove in the rim's band; behind the flat faces wide flanks, on the arms' outer side with a rib; five deep nuts in
six-sided bosses. Gloss black (caricos.com 2024 Revuelto no. 18, tractionlife.com Lamborghini-Revuelto-wheel.jpg).
Traced from alamy.com 2XFTCMT (front wheel, two-tone: shows where the flat faces end); flanks, bosses and the inner shelf from
or24.de 44389-original-lamborghini-revuelto-felgen-21-22-zoll (straight on)."""

import math

from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="Enf744",
    cars=["lambrini_revuelto"],
    repeats=5,
    spokes=5,
    bolts=5,
    machined=True,  # (only the thin light line along the flat faces)
    lip="none",
    turn=2.4,
    tyre_front=(0.265, 0.692, 0.81),
    tyre_rear=(0.355, 0.736, 0.81),
    deep=0.05,
    paint=((20, 20, 22), 0.2, 0.13),
    bright=((100, 101, 104), 0.7, 0.23),
    cap_rgb=(14, 14, 16),
    bolt_rgb=(38, 38, 40),
    barrel_rgb=(22, 22, 24),
    caliper_rgb=(16, 16, 16),
    photo="Enf744",
    tol=0.0023,
)


def build(w):
    w.bowl([(0.12, 0.137), (0.14, 0.128), (0.20, 0.106), (0.351, 0.064), (0.528, 0.026), (0.75, 0.008), (0.96, 0.002), (1.0, 0.0)])
    boss_at = w.turn + 36
    # the flat faces: stem, arm, foot on the rim (half of it, mirrored)
    stem = w.area([(0.08, 0.029), (0.30, 0.036), (0.40, 0.045), (0.50, 0.055), (0.55, 0.060), (0.55, -0.060), (0.50, -0.055), (0.40, -0.045), (0.30, -0.036), (0.08, -0.029)], round=0.004)
    arm = w.area([(0.48, -0.01), (0.48, 0.052), (0.532, 0.066), (0.56, 0.099), (0.60, 0.150), (0.70, 0.265), (0.79, 0.370), (0.848, 0.436), (0.866, 0.470), (0.938, 0.325),
                  (0.895, 0.325), (0.88, 0.334), (0.815, 0.327), (0.79, 0.298), (0.70, 0.190), (0.60, 0.082), (0.573, 0.038), (0.573, -0.01)], round=0.008, mirror=True)
    flat = stem | arm | ring(0.954, 1.0) | disc(0.125)
    # the metal under them
    under = w.area([(0.08, 0.056), (0.25, 0.061), (0.325, 0.068), (0.45, 0.082), (0.505, 0.096), (0.542, 0.130), (0.574, 0.174), (0.764, 0.394), (0.835, 0.470), (0.88, 0.48), (0.95, 0.30),
                    (0.893, 0.305), (0.875, 0.322), (0.822, 0.315), (0.798, 0.289), (0.708, 0.182), (0.611, 0.076), (0.586, 0.034), (0.586, -0.01), (0.45, -0.01), (0.08, -0.01)], round=0.010, mirror=True)
    # the nuts' bosses grow out of the stems' flanks
    boss = w.area([(0.05, 0.085), (0.16, 0.078), (0.215, 0.073), (0.252, 0.063), (0.277, 0.040), (0.277, -0.040), (0.252, -0.063), (0.215, -0.073), (0.16, -0.078), (0.05, -0.085)], round=0.012, turn=boss_at)
    seat, collar = w.hole(0.205, 0, 0.055, turn=boss_at), w.hole(0.205, 0, 0.069, turn=boss_at)
    body = under.join(ring(0.945, 1.0), 0.006).join(boss, 0.035).join(disc(0.15), 0.02)
    slot = w.area([(0.340, 0.0095), (0.527, 0.0195), (0.527, -0.0195), (0.340, -0.0095)], round=0.0085)
    groove = ring(0.9655, 0.9785) - arm.grow(0.008)
    rib = w.area([(0.568, 0.160), (0.585, 0.153), (0.785, 0.384), (0.772, 0.396)], round=0.006, mirror=True)
    w.layer(body.cut(groove, 0.0), top=flat, flank=0.050, curve=1.0, edge=0.0055, wall=lambda r: 0.15 - 0.07 * r, draft=0.12,
            relief=[sink(slot, 0.015, 0.0035), lift(rib, 0.012, 0.005), lift(collar, 0.012, 0.006), sink(seat, 0.055, 0.006)])
    # the floor of the thin groove round the rim (a slit with a floor: pressed in, its narrow strips came out as dashes)
    w.layer(ring(0.958, 0.986), level=0.012, edge=0.003, wall=0.02, draft=0.0)
    w.machined(flat - flat.grow(-0.006) - ring(0.95, 1.0))
    # the shelf on the rim's inner slope, one piece in every window
    wide = w.area([(0.70, 0.245), (0.90, 0.300), (0.90, -0.300), (0.70, -0.245)], round=0.012)
    slim = w.area([(0.70, 0.100), (0.90, 0.128), (0.90, -0.128), (0.70, -0.100)], round=0.012, turn=boss_at)
    w.layer((wide | slim) & ring(0.822, 0.884), bowl=[(1.0, 0.125), (0.8, 0.140)], edge=0.010, wall=0.04, draft=0.1)
    w.bolts(r=0.205, n=5, turn=boss_at, level=0.088, size=0.036, style="round")
    w.cap(r=0.101, height=0.002, dome=0.006)
    own_bolts(w, 0.205, 5, boss_at, 0.088, 0.036)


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

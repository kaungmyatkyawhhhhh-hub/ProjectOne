"""Revuelto: 21 / 22 inch forged. Five straight Y spokes with flat faces, a tapered slot in every stem, wide flat feet on the rim,
a thin groove in the rim's band; behind the flat faces wide flanks, on the arms' outer side with a rib; five deep nuts in
six-sided bosses. Gloss black (caricos.com 2024 Revuelto no. 18, tractionlife.com Lamborghini-Revuelto-wheel.jpg).
Traced from alamy.com 2XFTCMT (front wheel, two-tone: shows where the flat faces end); flanks, bosses and the inner shelf from
or24.de 44389-original-lamborghini-revuelto-felgen-21-22-zoll (straight on)."""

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
    paint=((24, 24, 26), 0.2, 0.2),
    bright=((100, 101, 104), 0.7, 0.28),
    cap_rgb=(14, 14, 16),
    bolt_rgb=(38, 38, 40),
    barrel_rgb=(22, 22, 24),
    caliper_rgb=(16, 16, 16),
    photo="Enf744",
    tol=0.0019,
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
    body = under.join(ring(0.945, 1.0), 0.006).join(disc(0.132), 0.012)
    slot = w.area([(0.343, 0.0065), (0.525, 0.0175), (0.525, -0.0175), (0.343, -0.0065)], round=0.004)
    groove = ring(0.9655, 0.9785) - arm.grow(0.008)
    rib = w.area([(0.568, 0.160), (0.585, 0.153), (0.785, 0.384), (0.772, 0.396)], round=0.006, mirror=True)
    w.layer(body, top=flat, flank=0.050, curve=1.0, edge=0.0055, wall=lambda r: 0.15 - 0.07 * r, draft=0.12,
            relief=[sink(slot, 0.020, 0.005), sink(groove, 0.008, 0.003), lift(rib, 0.012, 0.005)])
    w.machined(flat - flat.grow(-0.006) - ring(0.95, 1.0))
    # the nuts' bosses, deep between the stems
    boss = w.area([(0.05, 0.085), (0.16, 0.078), (0.215, 0.073), (0.252, 0.063), (0.277, 0.040), (0.277, -0.040), (0.252, -0.063), (0.215, -0.073), (0.16, -0.078), (0.05, -0.085)], round=0.012, turn=boss_at)
    w.layer(boss.join(disc(0.16), 0.03), bowl=[(0.1, 0.150), (0.3, 0.150)], edge=0.012, wall=0.10, draft=0.12, relief=[sink(w.hole(0.205, 0, 0.056, turn=boss_at), 0.045, 0.006)])
    # the shelf on the rim's inner slope, one piece in every window
    wide = w.area([(0.70, 0.245), (0.90, 0.300), (0.90, -0.300), (0.70, -0.245)], round=0.012)
    slim = w.area([(0.70, 0.075), (0.90, 0.100), (0.90, -0.100), (0.70, -0.075)], round=0.012, turn=boss_at)
    w.layer((wide | slim) & ring(0.822, 0.884), bowl=[(1.0, 0.125), (0.8, 0.140)], edge=0.010, wall=0.04, draft=0.1)
    w.bolts(r=0.205, n=5, turn=boss_at, level=0.092, size=0.034, style="round")
    w.cap(r=0.101, height=0.002, dome=0.006)

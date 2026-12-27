"""lambrini_lp750, the hero car: 20 / 21 inch centre-lock mesh. Fifteen slim stems climb out of a deep hub, lie flat from
0.46 on, fork at 0.6, and every arm meets its neighbour's at the rim. Gloss black, bronze nut with 20 teeth, blank dark cap.
Traced from commons.wikimedia.org File:Lamborghini_Aventador_LP750-4_SV_IMG_9103_(cropped).jpg (front wheel; the rear one
is the same drawing), 15 stems counted on both wheels and on File:Yellow_Lamborghini_-_Montecarlo_03.jpg."""

import math

from wheelkit import disc, ring, sink

INFO = dict(
    name="Rete15",
    cars=["lambrini_lp750"],
    repeats=15,
    spokes=15,
    bolts=0,  # centre lock
    machined=False,
    lip="none",
    turn=94,
    tyre_front=(0.255, 0.661, 0.82),  # 255/30 R20: the rim's edge is 543 mm; measured on the photo 0.82
    tyre_rear=(0.355, 0.711, 0.80),  # 355/25 R21: 568 mm
    deep=0.05,
    paint=((21, 21, 23), 0.25, 0.27),
    cap_rgb=(30, 29, 29),
    bolt_rgb=(186, 136, 66),
    barrel_rgb=(24, 24, 26),
    caliper_rgb=(226, 164, 10),
    photo="Rete15",
)


def build(w):
    # (depth read along seven stems of the photo: flat outside, then a steep fall into the hub)
    w.bowl([(0.12, 0.130), (0.20, 0.122), (0.25, 0.101), (0.30, 0.079), (0.35, 0.055), (0.40, 0.034), (0.45, 0.019), (0.51, 0.014), (0.90, 0.012), (0.955, 0.008), (1.0, 0.0)])
    stem = w.bar([(0.15, 0, 0.034), (0.45, 0, 0.034), (0.57, 0, 0.040)])
    arm = w.bar([(0.565, 0.010, 0.026), (0.62, 0.0325, 0.0215), (0.93, 0.160, 0.0215)], mirror=True)
    heel = w.bar([(0.592, -0.013, 0.042), (0.592, 0.013, 0.042)])  # the fork's inner corner is blunt
    # where two neighbours' arms meet, a small web closes the long window just before the rim
    web = w.bar([(0.943, -0.03, 0.034), (0.943, 0.03, 0.034)], turn=w.turn + 12)
    net = stem.join(arm, 0.012).join(heel, 0.006).join(web, 0.012).join(disc(0.209), 0.022).join(ring(0.959, 1.0), 0.016)
    w.layer(net, edge=0.0055, wall=lambda r: 0.155 - 0.09 * r, draft=0.10, relief=[sink(ring(0.969, 0.979), 0.006, 0.003)])
    w.centre_lock(r=0.188, teeth=20, height=0.085)  # (sets where the cap lies; the nut itself is drawn below, the kit's has no flange)
    w.cap(r=0.099, height=0.0, dome=0.006, ring=True)
    own_nut(w)


def own_nut(w):
    """the bronze nut (no valve: it would turn bronze too): a flat flange, on it a crown of 20 square teeth that lean in to a narrow front ring"""
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return  # (only the drawing is wanted)

    def fill(bm):
        n, X = 20, 1 / w.sx
        x0 = float(w.bowl_x(0.15))  # the hub's front
        an = [(i + d) / n * math.tau for i in range(n) for d in (-0.25, 0.25, 0.33, 0.67)]
        # x (rim radii in front of the hub), radius of the teeth, radius of the gaps
        prof = [(-0.02, 0.189, 0.189), (0.006, 0.189, 0.189), (0.010, 0.185, 0.185), (0.010, 0.162, 0.162), (0.011, 0.159, 0.122), (0.036, 0.153, 0.119), (0.046, 0.141, 0.1175), (0.053, 0.119, 0.1165), (0.053, 0.105, 0.105), (0.044, 0.1, 0.1)]
        lib.lathe(bm, [(x0 + x * X, r) for x, r, _ in prof], 0, angles=an, radius=lambda k, i, r: prof[k][1 if i % 4 < 2 else 2])

    w.own_nut = fill
    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)

"""Countach LP5000 QV: 15 inch, a deep dished disc with five round holes, five nuts in round pockets with black collars, a
chrome cap on a raised collar, a stepped rim edge; white. Photos: front img.goodfon.com .../f/79/lamborghini-countach-5000qv
-lamborghini-countach-wheel.jpg, rear (deeper) i.pinimg.com/originals/9c/d3/df/9cd3df88732d02db4f7dbdc33ad359f6.jpg.
Real depth at the nuts: 0.37 rim radii in front, 0.73 behind; ours 0.30 and 0.47, because the game's brake disc and caliper
stand at one fixed place."""

import math

from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="Enfclassico",
    cars=["lambrini_countach"],
    repeats=5,
    spokes=5,  # holes
    bolts=5,
    machined=True,  # only for the black collars round the nuts (the "bright" colour below is black)
    lip="painted, stepped",
    turn=87,
    tyre_front=(0.225, 0.606, 0.69),
    tyre_rear=(0.345, 0.622, 0.67),
    deep=0.19,
    paint=((234, 235, 231), 0.0, 0.28),
    bright=((20, 20, 22), 0.0, 0.45),
    cap_rgb=(205, 208, 213),
    cap_metal=0.9,
    bolt_rgb=(222, 225, 230),
    barrel_rgb=(205, 206, 203),
    caliper_rgb=(70, 71, 74),
    photo="Enfclassico",
    valve=303,
)


def build(w):
    # the cone from the nuts out to the lip's foot
    w.bowl([(0.12, 0.262), (0.185, 0.266), (0.215, 0.292), (0.30, 0.30), (0.51, 0.236), (0.7, 0.178), (0.86, 0.128), (0.907, 0.112), (1.0, 0.0)])
    # the lip: a round bead on the rim's edge, then a flat band (it carries the writing on the real one), then straight down to the dish
    w.layer(ring(0.974, 1.0), bowl=[(1.0, 0.0), (0.9, 0.0)], edge=0.009, wall=0.05, draft=0.0)
    w.layer(ring(0.906, 0.985), bowl=[(1.0, 0.014), (0.9, 0.022)], edge=0.005, wall=0.14, draft=0.15)
    seats_at = w.turn + 36
    holes = w.hole(0.516, 0, 0.176)
    # a black collar stands round every nut, the nut deep inside it
    collar = w.hole(0.291, 0, 0.0885, turn=seats_at)
    well = w.hole(0.291, 0, 0.0565, turn=seats_at)
    line = sink(ring(0.186, 1.3), 0.0, 0.028)  # (no depth: it only puts mesh lines where the bowl bends)

    # the holes' sides run back to just in front of the caliper; the kit's own limit makes a notch at 0.45, this slope hides it
    def wall(r):
        back = 0.102 + 0.052 * min(max((r - 0.35) / 0.1, 0), 1)
        return max((float(w.bowl_x(r)) - back) * w.sx, 0.012)

    w.layer(disc(0.925).cut(holes, 0.0), edge=0.009, wall=wall, draft=0.02, relief=[lift(collar, 0.010, 0.010), sink(well, 0.060, 0.006), line])
    w.machined(w.hole(0.291, 0, 0.0875, turn=seats_at) | w.hole(0.858, 0, 0.026, n=1, turn=303))
    w.bolts(r=0.291, n=5, turn=seats_at, level=0.050, size=0.047)
    w.cap(r=0.134, height=0.012, dome=0.012)
    own_nuts(w, seats_at)


def own_nuts(w, turn):
    """bare six-sided nuts with a domed end (the kit's have a wide flange that cuts through the collars) and the valve in the dish"""
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return  # (only the drawing is wanted)

    def fill(bm):
        X = 1 / w.sx

        def put(prof, seg, r, deg, lean=0.0):
            a = math.radians(deg)
            at = lib.Matrix.Translation((float(w.bowl_x(r)), r * math.cos(a), r * math.sin(a))) @ lib.Matrix.Rotation(a, 4, "X") @ lib.Matrix.Rotation(-lean, 4, "Z")
            lib.sub_mesh(bm, lambda b: lib.lathe(b, [(x * X, q) for x, q in prof], seg), at)

        for i in range(5):
            put([(-0.075, 0.049), (-0.016, 0.049), (-0.008, 0.045), (-0.002, 0.034), (0.002, 0.018), (0.003, 0.001)], 6, 0.291, turn + 72 * i)
        put([(-0.02, 0.022), (0.008, 0.022), (0.011, 0.019), (0.011, 0.012), (0.034, 0.012), (0.036, 0.016), (0.060, 0.015), (0.063, 0.001)], 10, 0.858, 303, 0.35)

    w.own_nut = lambda info: fill
    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut(info) if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)

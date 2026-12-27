"""Countach LP5000 QV: 15 inch, a deep dished disc with five round holes, five nuts in round pockets with black collars, a
chrome cap on a raised collar, a stepped rim edge; white. Photos: front img.goodfon.com .../f/79/lamborghini-countach-5000qv
-lamborghini-countach-wheel.jpg, rear (deeper) i.pinimg.com/originals/9c/d3/df/9cd3df88732d02db4f7dbdc33ad359f6.jpg.
Real depth at the nuts: 0.37 rim radii in front, 0.73 behind; ours 0.30 and 0.47, because the game's brake disc and caliper
stand at one fixed place."""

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
    cap_rgb=(176, 179, 184),
    cap_metal=0.9,
    bolt_rgb=(188, 191, 196),
    barrel_rgb=(205, 206, 203),
    caliper_rgb=(70, 71, 74),
    photo="Enfclassico",
    valve=303,
)


def build(w):
    # the cone from the nuts out to the step, then the step up to the flat rim edge
    w.bowl([(0.12, 0.262), (0.185, 0.266), (0.215, 0.292), (0.30, 0.30), (0.51, 0.236), (0.7, 0.178), (0.86, 0.128), (0.893, 0.108), (0.925, 0.016), (0.955, 0.0), (0.985, 0.0), (1.0, 0.006)])
    seats_at = w.turn + 36
    holes = w.hole(0.516, 0, 0.176)
    pocket = w.hole(0.291, 0, 0.089, turn=seats_at)
    # (reliefs with no depth only put mesh lines where the bowl bends)
    lines = [sink(ring(a, 1.3), 0.0, b - a) for a, b in ((0.186, 0.214), (0.862, 0.893), (0.925, 0.955))]

    # the holes' sides run back to just in front of the caliper; the kit's own limit makes a notch at 0.45, this slope hides it
    def wall(r):
        back = 0.102 + 0.052 * min(max((r - 0.35) / 0.1, 0), 1)
        return max((float(w.bowl_x(r)) - back) * w.sx, 0.012)

    # the valve's stem (the kit's own valve stands behind this closed dish: only its tip looks out)
    stem = lift(w.hole(0.86, 0, 0.021, n=1, turn=303), 0.045, 0.008)
    w.layer(disc(1.0).cut(holes, 0.0), edge=0.009, wall=wall, draft=0.02, relief=[sink(pocket, 0.055, 0.012), stem, *lines])
    w.machined(w.hole(0.291, 0, 0.083, turn=seats_at))
    w.bolts(r=0.291, n=5, turn=seats_at, level=0.050, size=0.044)
    w.cap(r=0.134, height=0.012, dome=0.012)

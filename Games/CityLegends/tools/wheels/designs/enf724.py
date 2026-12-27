"""Huracan EVO: 20 inch. Five straight stems fork at 0.8 into short arms that run along the rim: five big seven-sided windows
and five small closed pockets. Wide cut faces on gloss black, a small step beside them, wide black flanks; a black notch cuts
the rim's edge beside every arm; five black nuts in six-sided bosses.
Traced from 360wheels.com.hk ...a9f54fd1...1920x.jpg (rear wheel on the car); flanks, pockets and shelf from ...1dc73287...1600x.jpg
(straight on) and ...s-l1600_21...webp (bare, at an angle); colours: caricos.com 2019 Huracan EVO no. 21."""

from wheelkit import disc, ring, sink

INFO = dict(
    name="Enf724",
    cars=["lambrini_huracan"],
    repeats=5,
    spokes=5,
    bolts=5,
    machined=True,
    lip="none",
    turn=36.4,
    tyre_front=(0.245, 0.655, 0.82),
    tyre_rear=(0.305, 0.691, 0.80),
    deep=0.05,
    paint=((17, 17, 18), 0.15, 0.17),
    bright=((205, 206, 208), 0.9, 0.24),
    cap_rgb=(14, 14, 15),
    bolt_rgb=(38, 38, 40),
    barrel_rgb=(20, 20, 22),
    caliper_rgb=(10, 10, 10),
    photo="Enf724",
    tol=0.0019,
)


def build(w):
    w.bowl([(0.12, 0.125), (0.14, 0.120), (0.20, 0.102), (0.30, 0.074), (0.50, 0.036), (0.755, 0.013), (0.96, 0.002), (1.0, 0.0)])
    boss_at = w.turn + 36
    # the cut faces
    stem = w.area([(0.08, 0.075), (0.101, 0.0735), (0.128, 0.046), (0.20, 0.034), (0.27, 0.0245), (0.40, 0.0225), (0.62, 0.0225), (0.735, 0.0265), (0.78, 0.02),
                   (0.78, -0.02), (0.735, -0.0265), (0.62, -0.0225), (0.40, -0.0225), (0.27, -0.0245), (0.20, -0.034), (0.128, -0.046), (0.101, -0.0735), (0.08, -0.075)], round=0.006)
    arm = w.area([(0.70, -0.01), (0.70, 0.0245), (0.755, 0.0285), (0.775, 0.046), (0.79, 0.084), (0.85, 0.230), (0.899, 0.352), (0.918, 0.42), (0.945, 0.394),
                  (0.925, 0.335), (0.87, 0.176), (0.826, 0.062), (0.813, 0.024), (0.811, -0.01)], round=0.006, mirror=True)
    notch = w.area([(0.899, 0.258), (0.941, 0.381), (0.972, 0.372), (0.930, 0.247)], round=0.003, mirror=True)
    flat = (stem | arm | disc(0.125) | ring(0.974, 1.0)).cut(notch, 0.0)
    # the metal under them: wide flanks towards the big windows, a narrow bevel in the pockets
    under = w.area([(0.08, 0.085), (0.16, 0.098), (0.27, 0.100), (0.45, 0.088), (0.69, 0.090), (0.722, 0.106), (0.736, 0.138), (0.832, 0.378), (0.842, 0.43), (0.90, 0.42),
                    (0.955, 0.34), (0.944, 0.327), (0.890, 0.170), (0.846, 0.056), (0.833, 0.020), (0.831, -0.01), (0.08, -0.01)], round=0.012, mirror=True)
    body = under.join(ring(0.952, 1.0), 0.010) | disc(0.135)
    ledge = body - flat.grow(0.015)
    w.layer(body, top=flat, flank=0.060, curve=1.0, edge=0.005, wall=lambda r: 0.14 - 0.06 * r, draft=0.12, relief=[sink(ledge, 0.012, 0.004), sink(notch, 0.030, 0.005)])
    w.machined(flat.grow(-0.0015) & disc(0.9985))
    # the pockets' floor, closed
    floor = w.area([(0.75, 0.05), (0.80, 0.16), (0.89, 0.40), (0.96, 0.36), (0.975, 0.0), (0.96, -0.36), (0.89, -0.40), (0.80, -0.16), (0.75, -0.05)], round=0.01)
    w.layer(floor & disc(0.968), bowl=[(1.0, 0.030), (0.955, 0.045), (0.925, 0.115), (0.75, 0.165)], edge=0.004, wall=0.03, draft=0.0)
    # the nuts' bosses, deep between the stems
    boss = w.area([(0.05, 0.085), (0.165, 0.080), (0.222, 0.072), (0.264, 0.044), (0.264, -0.044), (0.222, -0.072), (0.165, -0.080), (0.05, -0.085)], round=0.010, turn=boss_at)
    w.layer(boss | disc(0.15), bowl=[(0.1, 0.140), (0.3, 0.146)], edge=0.012, wall=0.10, draft=0.12, relief=[sink(w.hole(0.19, 0, 0.056, turn=boss_at), 0.040, 0.007)])
    # the clip on the rim's inner slope in every big window
    clip = w.area([(0.842, 0.128), (0.892, 0.135), (0.892, -0.135), (0.842, -0.128)], round=0.006, turn=boss_at)
    w.layer(clip, bowl=[(1.0, 0.13), (0.8, 0.150)], edge=0.008, wall=0.05, draft=0.1)
    w.bolts(r=0.19, n=5, turn=boss_at, level=0.080, size=0.037, style="round")
    w.cap(r=0.106, height=0.002, dome=0.006)

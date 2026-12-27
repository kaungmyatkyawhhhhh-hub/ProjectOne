"""bugotti_chiron_supersport: five twisted arms, gloss black. Each arm is a wide flat bar that runs dead straight past the cap,
and a thin bar beside it that bends off and closes a three-cornered pocket round one bolt; a groove lies between the two.
Seen from the side the arms rise steeply from the hub, stand proud of the rim at half radius and fall back to it.
Photos: https://stimg.cardekho.com/images/carexteriorimages/630x420/Bugatti/Chiron/8451/1633582433934/wheel-42.jpg (traced,
brightened), https://commons.wikimedia.org/wiki/File:Chiron_SS_Black.jpg (bright-cut one from the side, for the depth)"""

from wheelkit import RX, disc, ring, sink

INFO = dict(
    name="BugottiC5",
    cars=["bugotti_chiron_supersport"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=-30,
    tyre_front=(0.285, 0.679, 0.82),
    tyre_rear=(0.355, 0.711, 0.82),
    deep=0.04,
    paint=((11, 11, 12), 0.1, 0.07),
    cap_rgb=(12, 12, 13),
    bolt_rgb=(15, 15, 16),
    barrel_rgb=(15, 15, 16),
    caliper_rgb=(20, 20, 22),
    photo="BugottiC5",
    tol=0.0011,
)


def domes(w, r, turn, level, size):
    """closed round caps on the maker's six-sided bolts (its bolts end flat). Listed before every other layer"""
    top = float(RX - w.bowl_x(r)) * w.sx + level - 0.031
    k = size * 0.80
    w.layer(w.hole(r, 0, k, n=5, turn=turn), bowl=[(0.0, top - 0.020), (1.05, top - 0.020)], edge=k, wall=0.02, relief=[sink(w.hole(r, 0, k * 0.5, n=5, turn=turn), 0.0, k * 0.3)])  # (a sink of 0 only draws rings, so the mesh has points there)


def rings(*rr):
    """circles in the mesh without changing the shape, so a hollow hub mirrors one clean curve"""
    return [sink(disc(b), 0.0, b - a) for a, b in zip(rr[::2], rr[1::2])]


def build(w):
    # depth 0 is the arms' highest place, so the rim's own edge lies 0.028 behind it
    w.bowl([(0.0, 0.168), (0.125, 0.168), (0.155, 0.142), (0.20, 0.100), (0.25, 0.073), (0.30, 0.050), (0.35, 0.031), (0.40, 0.016), (0.45, 0.006), (0.50, 0.001), (0.54, 0.0), (0.60, 0.001), (0.70, 0.006), (0.80, 0.013), (0.90, 0.022), (0.96, 0.027), (1.0, 0.028)])
    arm = w.area([(0.095, 0.137), (0.985, 0.000), (0.985, -0.152), (0.530, -0.076), (0.203, -0.262), (0.120, -0.080)], round=0.010)
    pocket = w.area([(0.162, 0.064), (0.500, 0.010), (0.940, -0.058), (0.940, -0.108), (0.545, -0.042), (0.224, -0.224), (0.197, -0.205), (0.170, -0.050)], round=0.012)
    deep = w.area([(0.378, 0.020), (0.490, 0.000), (0.515, -0.036), (0.325, -0.146)], round=0.012)
    domes(w, 0.237, w.turn - 4.6, 0.070, 0.054)
    # a plain round collar round the cap, so the five arms end on a clean circle
    w.layer(disc(0.153), bowl=[(0.0, 0.148 + w.deep), (1.05, 0.148 + w.deep)], edge=0.007, wall=0.04)
    w.layer(
        arm.join(disc(0.165), 0.03).join(ring(0.968, 1.0), 0.03),
        edge=0.022,
        wall=lambda r: 0.24 - 0.06 * r,
        draft=0.12,
        relief=[sink(pocket, 0.056, 0.010), sink(pocket & disc(0.45), 0.014, 0.020), sink(deep, 0.040, 0.010), *rings(0.18, 0.205, 0.24, 0.29, 0.36, 0.44, 0.56, 0.76)],
    )
    # the rim's face between the arms: two broad flat steps, together a fifth of the radius
    w.layer(ring(0.892, 0.975), bowl=[(0.0, 0.056), (1.05, 0.056)], edge=0.007, wall=0.06, draft=0.05)
    w.layer(ring(0.802, 0.900), bowl=[(0.0, 0.112), (1.05, 0.112)], edge=0.007, wall=0.05, draft=0.05)
    w.bolts(r=0.237, n=5, turn=w.turn - 4.6, level=0.070, size=0.054)
    w.cap(r=0.125, height=0.006, dome=0.006, ring=False)

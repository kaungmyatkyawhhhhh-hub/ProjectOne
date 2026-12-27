"""bugotti_chiron_pursport: one piece, ten straight single spokes that taper to a point at the rim. The front of hub and
spokes is flat; round the cap it falls like a trumpet into a deep funnel, with five rounded holes for the bolts.
Photos: https://commons.wikimedia.org/wiki/File:2021_Bugatti_Chiron_Pur_Sport_in_Atlantic_Blue,_front_left.jpg (front wheel
traced, rear wheel compared; that car's wheel is copper, the blue car's black)"""

import math

from wheelkit import disc, ring, sink

INFO = dict(
    name="BugottiP10",
    cars=["bugotti_chiron_pursport"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=-11.5,
    tyre_front=(0.285, 0.679, 0.82),
    tyre_rear=(0.355, 0.711, 0.82),
    deep=0.04,
    paint=((40, 41, 45), 0.55, 0.16),
    cap_rgb=(12, 12, 13),
    bolt_rgb=(26, 26, 28),
    barrel_rgb=(30, 31, 34),
    caliper_rgb=(20, 110, 190),
    photo="BugottiP10",
    tol=0.0026,
)


def arc(r, a0, a1, k=3):
    a = [math.radians(a0 + (a1 - a0) * i / k) for i in range(k + 1)]
    return [(r * math.cos(q), r * math.sin(q)) for q in a]


def both(half):
    return half + [(u, -s) for u, s in reversed(half) if s > 0]


def from_spoke(pts):
    """points along a spoke's edge, seen from the middle of the window beside it"""
    out = []
    for u, s in pts:
        r, a = math.hypot(u, s), math.radians(18) - math.atan2(s, u)
        out.append((r * math.cos(a), max(r * math.sin(a), 0.0)))
    return out


def rings(*rr):
    """circles in the mesh without changing the shape, so a hollow hub mirrors one clean curve"""
    return [sink(disc(b), 0.0, b - a) for a, b in zip(rr[::2], rr[1::2])]


def build(w):
    w.bowl([(0.0, 0.162), (0.125, 0.162), (0.148, 0.157), (0.170, 0.143), (0.20, 0.110), (0.235, 0.068), (0.265, 0.040), (0.30, 0.021), (0.35, 0.013), (0.45, 0.010), (0.70, 0.005), (0.95, 0.0), (1.0, 0.0)])
    window = w.area(both([(0.372, 0.0), (0.377, 0.052), *from_spoke([(0.44, 0.046), (0.55, 0.037), (0.70, 0.028), (0.85, 0.021), (0.905, 0.018)]), *arc(0.925, 16.7, 0, 5)]), round=0.024, n=10, turn=w.turn + 18)
    holes = w.area(both([(0.152, 0.0), (0.156, 0.040), (0.210, 0.066), (0.280, 0.073), (0.298, 0.0)]), round=0.030)
    w.layer(
        disc(1.0).cut(window, 0.004).cut(holes, 0.003),
        edge=0.012,
        wall=lambda r: 0.30 - 0.09 * r,
        draft=0.24,
        relief=rings(0.142, 0.156, 0.172, 0.188, 0.205, 0.222, 0.240, 0.260, 0.282, 0.310, 0.345, 0.40),
    )
    # a second ledge inside the rim, as wide as the lip
    w.layer(ring(0.848, 0.94), bowl=[(0.0, 0.118), (0.848, 0.118), (0.94, 0.100), (1.05, 0.100)], edge=0.008, wall=0.04, draft=0.05)
    # the wells' floor is flat, not a copy of the funnel above it
    w.layer(disc(0.312), bowl=[(0.0, 0.200 + w.deep), (0.312, 0.200 + w.deep)], edge=0.010, wall=0.03)
    w.bolts(r=0.222, n=5, turn=w.turn, level=0.117, size=0.040)
    w.cap(r=0.118, height=0.004, dome=0.004, ring=False)

"""458 Italia / Spider: 20 inch five-point star. Broad at the hub, narrow at the rim; a round-bottomed groove runs from every bolt
well to the rim (in shadow above, lit below: a groove, not a ridge). The rim slopes inwards behind a thin edge and carries a
sunken slot between two spokes. Painted silver.
Photos: alamy HTJ42A (on the car: camera, outline, depth), autorimshop ALY97387U20 (the bare front wheel, same shape)."""

import math

import numpy as np
from wheelkit import Shape, disc, ring, sink

INFO = dict(
    name="Stellaridge",
    cars=["ferrara_458spider"],
    repeats=5,
    spokes=5,
    bolts=5,
    machined=False,
    lip="none",
    turn=33.66,
    tyre_front=(0.235, 0.673, 0.81),
    tyre_rear=(0.295, 0.715, 0.79),
    deep=0.05,
    paint=((188, 190, 194), 0.55, 0.37),
    cap_rgb=(240, 190, 8),
    bolt_rgb=(226, 227, 230),
    barrel_rgb=(150, 152, 156),
    caliper_rgb=(175, 20, 25),
    photo="Stellaridge",
    tol=0.0017,
)


def both(p):
    """a half outline and its mirror image"""
    return p + [(u, -s) for u, s in reversed(p) if s != 0]


def arc(r0, r1, half, steps=9):
    """a piece of a ring, `half` degrees to either side of the middle line"""
    a = [math.radians(-half + 2 * half * i / (steps - 1)) for i in range(steps)]
    return [(r1 * math.cos(t), r1 * math.sin(t)) for t in a] + [(r0 * math.cos(t), r0 * math.sin(t)) for t in reversed(a)]


def rear(w, p):
    """a layer's own depths plus the wide rear wheel's extra depth (the maker adds `deep` to the main bowl only)"""
    return [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in p]


def hollow(shape, half, slope):
    """the round floor of a groove: `slope` steep at the sides, level in the middle, the same all along. half(r) = half its
    width. (Counted upwards, with a slope of -1: so the kit draws no lines of its own for it)"""

    def f(y, z):
        h = half(np.hypot(y, z))
        t = np.clip(-shape(y, z) / h, 0, 1)
        return 1e-6 + h * slope / 2 * (1 - (1 - t) ** 2)

    return sink(Shape(f), 1.0, -1.0)


def line(shape):
    """a line of points in the mesh along the shape's edge, no change in height"""
    return sink(shape, 0.0, 9.0)


def build(w):
    # one even slope from the hub to the rim: a bend in this curve shows as a kink in the light on every spoke
    w.bowl([(0.10, 0.028), (0.97, 0.0), (1.0, 0.0)])
    half = w.turn + 36
    spoke = w.area(both([(0.0, 0.16), (0.10, 0.158), (0.158, 0.150), (0.185, 0.1235), (0.210, 0.1105), (0.25, 0.1035), (0.30, 0.0975), (0.40, 0.0890), (0.50, 0.0800), (0.60, 0.0695), (0.70, 0.0585), (0.80, 0.0475), (0.90, 0.0400), (0.925, 0.0405), (0.948, 0.0480), (0.968, 0.0660), (0.985, 0.1000), (1.05, 0.1400)]), round=0.012)
    star = (spoke & disc(0.995)) | disc(0.2235) | ring(0.982, 1.0)
    well = sink(w.hole(0.209, 0, 0.069), 0.085, 0.006)
    # Both grooves are layers of their own, set into openings with rounded edges: a crease inside one layer bends the light on
    # the flat faces beside it. The floor leaves the rounded edge at the edge's own angle: a step there bakes in as a black line.
    # The spoke's groove: two dead straight edges from the well to a round end at the rim
    flute = w.area(both([(0.262, 0.0375), (0.985, 0.0165)]), round=0.012)
    side = w.area([(0.20, 0.0), (1.02, 0.0), (1.02, 0.08), (0.20, 0.08)], round=0.0)
    wide = lambda r: np.interp(r, [0.262, 0.985], [0.0435, 0.0225])  # noqa: E731
    w.layer(star - flute, edge=0.009, wall=lambda r: 0.19 - 0.08 * r, draft=0.10, relief=[well])
    w.layer(flute.grow(0.02), level=0.0012, edge=0.004, wall=0.02, draft=0.0, relief=[hollow(flute.grow(0.006), wide, 1.2), line(side & flute.grow(-0.004)), well])
    # the rim's inside: a slope with a broad groove from spoke to spoke
    slot = w.area(arc(0.807, 0.913, 30.5), round=0.050, turn=half)
    slope = [(0.786, 0.140), (0.985, 0.006), (0.992, 0.006)]
    w.layer(ring(0.786, 0.992) - slot, bowl=rear(w, slope), edge=0.009, wall=0.05, draft=0.1)
    w.layer(slot.grow(0.02), bowl=rear(w, [(r, d + 0.0022) for r, d in slope]), edge=0.004, wall=0.02, draft=0.0, relief=[hollow(slot.grow(0.006), lambda r: 0.059, 1.2), line(slot.grow(-0.027))])
    w.bolts(r=0.209, n=5, turn=w.turn, level=0.046, size=0.042, style="round")
    w.cap(r=0.101, height=0.008, dome=0.006)

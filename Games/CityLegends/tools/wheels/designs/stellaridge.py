"""458 Italia / Spider: 20 inch five-point star. Broad at the hub, narrow at the rim; a round-bottomed groove runs from every bolt
well to the rim (in shadow above, lit below: a groove, not a ridge). The rim slopes inwards behind a thin edge and carries a
sunken slot between two spokes. Painted silver.
Photos: alamy HTJ42A (on the car: camera, outline, depth), autorimshop ALY97387U20 (the bare front wheel, same shape)."""

import math

from wheelkit import disc, ring, sink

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


def build(w):
    w.bowl([(0.10, 0.040), (0.24, 0.022), (0.50, 0.010), (0.97, 0.0), (1.0, 0.0)])
    half = w.turn + 36
    spoke = w.area(both([(0.0, 0.16), (0.10, 0.158), (0.158, 0.150), (0.185, 0.1235), (0.210, 0.1105), (0.25, 0.1035), (0.30, 0.0975), (0.40, 0.0890), (0.50, 0.0800), (0.60, 0.0695), (0.70, 0.0585), (0.80, 0.0475), (0.90, 0.0400), (0.925, 0.0405), (0.948, 0.0480), (0.968, 0.0660), (0.985, 0.1000), (1.05, 0.1400)]), round=0.012)
    star = (spoke & disc(0.995)) | disc(0.2235) | ring(0.982, 1.0)
    well = w.hole(0.209, 0, 0.069)
    flute = w.area(both([(0.225, 0.0385), (0.50, 0.0290), (0.80, 0.0170), (0.965, 0.0100), (0.978, 0.0045)]), round=0.004)
    w.layer(star, edge=0.007, wall=lambda r: 0.19 - 0.08 * r, draft=0.10, relief=[sink(flute - well, 0.010, 0.007), sink(flute - well, 0.012, 0.028), sink(well, 0.085, 0.006)])
    # the rim's inside: a slope with a sunken slot between two spokes
    slot = w.area(arc(0.820, 0.914, 27.5), round=0.046, turn=half)
    w.layer(ring(0.801, 0.992), bowl=rear(w, [(0.801, 0.130), (0.985, 0.006), (0.992, 0.006)]), edge=0.008, wall=0.05, draft=0.1, relief=[sink(slot, 0.046, 0.045, soft=True)])
    w.bolts(r=0.209, n=5, turn=w.turn, level=0.046, size=0.042, style="round")
    w.cap(r=0.101, height=0.008, dome=0.006)

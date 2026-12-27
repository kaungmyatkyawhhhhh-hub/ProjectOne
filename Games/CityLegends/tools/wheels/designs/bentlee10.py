"""bentlee_contgt (the 2010 Supersports body): the black 20 inch wheel. Ten straight spokes in five pairs; every pair is a
frame round a window, with a lower step along its inside; between the pairs the opening runs to the rim's edge.
Photo: https://cdn.dealeraccelerate.com/gaa/49/28812/310117/1920x1440/2010-bentley-continental-supersports"""

import math

from wheelkit import RX, disc, lift, ring, sink, smooth_line

INFO = dict(
    tol=0.0023,
    name="Bentlee10",
    cars=["bentlee_contgt"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=103.5,
    tyre_front=(0.275, 0.701, 0.79),
    tyre_rear=(0.275, 0.701, 0.79),
    deep=0.0,
    paint=((98, 99, 104), 0.95, 0.14),
    cap_rgb=(40, 40, 43),
    bolt_rgb=(40, 40, 43),
    barrel_rgb=(40, 40, 43),
    caliper_rgb=(22, 22, 24),
    photo="Bentlee10",
)


def both(half):
    """a closed outline from its upper half (from the middle line out and back to it)"""
    return half + [(u, -s) for u, s in reversed(half) if s > 0]


def arc(r, a0, a1, k=5):
    return [(r * math.cos(math.radians(a0 + (a1 - a0) * i / k)), r * math.sin(math.radians(a0 + (a1 - a0) * i / k))) for i in range(k + 1)]


def domes(w, r, turn, level, size):
    """closed round caps on the maker's six-sided bolts (its bolts end flat). Listed before every other layer"""
    top = float(RX - w.bowl_x(r)) * w.sx + level - 0.031
    k = size * 0.80
    w.layer(w.hole(r, 0, k, n=5, turn=turn), bowl=[(0.0, top - 0.020), (1.05, top - 0.020)], edge=k, wall=0.02, relief=[sink(w.hole(r, 0, k * 0.5, n=5, turn=turn), 0.0, k * 0.3)])  # (a sink of 0 only draws rings, so the mesh has points there)


def build(w):
    w.bowl([(0.12, 0.181), (0.35, 0.134), (0.6, 0.082), (0.8, 0.041), (1.0, 0.0)])
    # the opening between two pairs, a sharp-cornered fan up to the rim's edge
    fan = w.area(both([(0.235, 0.010), (0.45, 0.087), *arc(0.963, 17.6, 0)]), round=0.012, turn=w.turn + 36)
    # the window inside a pair, soft corners
    side = [tuple(q) for q in smooth_line([(0.325, 0.052), (0.54, 0.113), (0.80, 0.149)], 3)]
    win = w.area(both([(0.312, 0.030), *side, (0.832, 0.147), (0.856, 0.120), *arc(0.866, 5, 0, 2)]), round=0.02)
    face = disc(1.0).cut(fan, 0.006).cut(win, 0.004)
    # the step: the ground inside a pair lies lower than the frame's front
    step = w.area(both([(0.11, 0.052), (0.86, 0.245), (0.895, 0.243), (0.915, 0.215), *arc(0.95, 11, 0, 3)]), round=0.02).join(ring(0.08, 0.196), 0.02)
    well = w.hole(0.207, 0, 0.062)
    # a fine raised line along the groove's outer edge and round the rim: there the light catches
    beads = ((step.grow(0.013) - step.grow(0.001)) - disc(0.27)) | ring(0.978, 0.996)
    domes(w, 0.207, w.turn, 0.092, 0.042)
    # (level: the whole face lies as deep as the beads are high, so nothing stands out of the rim's frame)
    w.layer(face, level=0.006, edge=0.011, wall=lambda r: 0.24 - 0.12 * r, draft=0.16, relief=[sink(step, 0.03, 0.022), lift(disc(0.155), 0.012, 0.02), sink(well, 0.07, 0.012), lift(beads, 0.006, 0.004)])
    w.bolts(r=0.207, n=5, turn=w.turn, level=0.092, size=0.042)
    w.cap(r=0.125, height=0.014, dome=0.010)

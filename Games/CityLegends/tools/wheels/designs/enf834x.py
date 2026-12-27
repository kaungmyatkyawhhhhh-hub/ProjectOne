"""Aventador SVJ: 20 / 21 inch forged centre lock. Seven stems, each two thin ridges, between them a step down and a deep V; they
fork at 0.65 into arms with one groove. Satin black, black nut: a flat flange, 20 teeth on a cone.
Traced from baogiaothong.mediacdn.vn .../lamborghini-aventador-svj-roadsterxegiaothong-10-...jpg (front wheel; the rear one is
the same drawing: uncrate.com .../lamborghini-svj-63-4.jpg); colours: caricos.com 2020 SVJ Roadster no. 23."""

import math

import numpy as np
from wheelkit import disc, ring, sink

INFO = dict(
    name="Enf834x",
    cars=["lambrini_svj"],
    repeats=7,
    spokes=7,
    bolts=0,  # centre lock
    machined=False,
    lip="none",
    turn=64.1,
    tyre_front=(0.255, 0.661, 0.82),
    tyre_rear=(0.355, 0.711, 0.80),
    deep=0.05,
    paint=((30, 30, 32), 0.3, 0.2),
    cap_rgb=(18, 18, 20),
    bolt_rgb=(40, 40, 42),
    barrel_rgb=(24, 24, 26),
    caliper_rgb=(16, 16, 16),
    photo="Enf834x",
    tol=0.0024,
)


def vee(w, hw, u0, u1, k=0.03, floor=0.06):
    """a tapered V down a spoke for sink(..., edge=k): hw = its half width at u0 and at u1; blunt ends, a hair of flat floor"""

    def f(u, s):
        h = hw[0] + (hw[1] - hw[0]) * np.clip((u - u0) / (u1 - u0), 0, 1)
        return k / (1 - floor) * np.maximum(np.abs(s) / h, 1 - np.minimum((u - u0) / 0.035, (u1 - u) / 0.012)) - k / (1 - floor)

    return w._rep(f)


def build(w):
    # (measured on the 63's photo, seen 62 degrees from the side: the stems rise from the hub and lie level with the rim from the fork on)
    w.bowl([(0.12, 0.112), (0.22, 0.102), (0.30, 0.078), (0.45, 0.034), (0.649, 0.006), (0.80, 0.002), (0.93, 0.002), (1.0, 0.0)])
    stem = w.area([(0.20, 0.074), (0.27, 0.068), (0.632, 0.051), (0.632, -0.051), (0.27, -0.068), (0.20, -0.074)], round=0.004)
    # (the arms run into the rim's outer bead, level with it: no blocks at their ends)
    arm = w.area([(0.60, -0.01), (0.60, 0.049), (0.630, 0.0525), (0.886, 0.304), (1.02, 0.332), (1.02, 0.286), (0.918, 0.272), (0.692, 0.040), (0.675, 0.014), (0.672, -0.01)], round=0.006, mirror=True)
    spokes = stem | arm
    # the rim's broad flat face frames every window; inside a fork it is wider than between two spokes
    fork = w.area([(0.80, 0.235), (0.80, -0.235), (1.0, -0.30), (1.0, 0.30)], round=0.01)
    band = ring(0.934, 0.967) | (ring(0.922, 0.967) & fork)
    body = (spokes.join(band, 0.014) | ring(0.9835, 1.0)).join(disc(0.240), 0.022)
    # (no depth: a box in every valley that only puts mesh points where the bowl bends, or long triangles light the V crookedly)
    lines = sink(w.area([(0.30, 0.021), (0.45, 0.018), (0.45, -0.018), (0.30, -0.021)], round=0), 0.0, 0.05)
    # the stem's valley: from the ridges a short step down to an inner ridge, from there a deep V; it ends before the fork
    step = w.area([(0.222, 0.045), (0.27, 0.044), (0.625, 0.029), (0.642, 0.020), (0.642, -0.020), (0.625, -0.029), (0.27, -0.044), (0.222, -0.045)], round=0.004)
    deep = vee(w, (0.0365, 0.0215), 0.226, 0.634)
    # every arm carries one groove from the fork to the rim
    groove = w.bar([(0.683, 0.0665, 0.017), (0.897, 0.2805, 0.017)], mirror=True)
    pad = w.area([(0.196, 0.038), (0.217, 0.044), (0.217, -0.044), (0.196, -0.038)], round=0.006, turn=w.turn + 180 / 7)
    w.layer(body, edge=0.006, wall=lambda r: 0.165 - 0.09 * r, draft=0.14,
            relief=[sink(step, 0.011, 0.004), sink(deep, 0.044, 0.03), sink(groove, 0.011, 0.0055), sink(pad, 0.010, 0.005), lines])
    # between two arms' ends a channel runs round the rim, its floor a step lower (a piece of its own: as a groove it came out ragged)
    w.layer(ring(0.9645, 0.9865) - spokes.grow(-0.003), level=0.016, edge=0.002, wall=0.03, draft=0.0)
    # the second line round every window: a ledge a step behind the rim's face
    w.layer((ring(0.910, 0.9375) | (ring(0.898, 0.9255) & fork)) - spokes.grow(-0.003), level=0.016, edge=0.005, wall=0.06, draft=0.1)
    w.centre_lock(r=0.18, teeth=20, height=0.085)  # (sets where the cap lies; the nut itself is drawn below, the kit's has no flange)
    w.cap(r=0.092, height=0.0, dome=0.006, ring=True)
    own_nut(w)


def own_nut(w):
    """a flat flange, on it a crown of 20 teeth that lean in to a narrow front ring (no valve: it would get the nut's colour)"""
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return  # (only the drawing is wanted)

    def fill(bm):
        n, X = 20, 1 / w.sx
        x0 = float(w.bowl_x(0.15))
        an = [(i + d) / n * math.tau for i in range(n) for d in (-0.22, 0.22, 0.32, 0.68)]
        # x (rim radii in front of the hub), radius of the teeth, radius of the gaps
        prof = [(-0.02, 0.182, 0.182), (0.012, 0.182, 0.182), (0.016, 0.178, 0.178), (0.016, 0.156, 0.156), (0.012, 0.152, 0.116), (0.036, 0.143, 0.113), (0.047, 0.127, 0.1105), (0.053, 0.112, 0.1095), (0.053, 0.098, 0.098), (0.044, 0.093, 0.093)]
        lib.lathe(bm, [(x0 + x * X, r) for x, r, _ in prof], 0, angles=an, radius=lambda k, i, r: prof[k][1 if i % 4 < 2 else 2])

    w.own_nut = lambda info: fill
    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut(info) if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)

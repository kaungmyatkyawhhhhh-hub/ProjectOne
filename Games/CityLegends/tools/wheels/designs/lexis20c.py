"""LFA in its circuit version: the 20 inch forged mesh wheel. Ten Y-shaped spokes = twenty slim arms, a round cup sunk deep in the middle
with the five bolts and the cap on its floor. One colour, satin graphite, no separate lip.
Photos: https://images.hgmsites.net/hug/2012-lexus-lfa_100341517_h.jpg (front)
https://cdn.dealeraccelerate.com/bagauction/1/341/11962/1920x1440/2012-lexus-lfa-nurburgring-package (from the side, for the depth)"""

import numpy as np
from wheelkit import Shape, disc, ring, sink

INFO = dict(
    name="Lexis20C",
    cars=["lexis_lfa_circuit"],
    repeats=10,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=89.5,
    tyre_front=(0.265, 0.6935, 0.783),  # 265/35 R20
    tyre_rear=(0.305, 0.691, 0.786),  # 305/30 R20
    deep=0.0,
    paint=((104, 106, 111), 0.7, 0.34),
    cap_rgb=(22, 22, 24),
    bolt_rgb=(150, 151, 154),
    barrel_rgb=(84, 86, 90),
    caliper_rgb=(25, 25, 27),
    photo="Lexis20C",
    valve=269.5,
    tol=0.0034,
)


def polar(pts):
    """(radius, degrees off the middle line) -> (u, s), closed with its mirror half"""
    half = [(r * np.cos(np.radians(a)), r * np.sin(np.radians(a))) for r, a in pts]
    return half + [(u, -s) for u, s in half[::-1] if s > 1e-6]


def whole(shape, slack=0.0014):
    """the maker leaves out a thin triangle whose middle lies a hair outside the drawing, which tears a slit along an edge:
    let those count as metal (only where it asks point by point; the drawing's own line stays)"""

    def f(y, z):
        s = shape(y, z)
        return np.where((s > 0) & (s < slack), 0.0, s) if np.ndim(s) == 1 else s

    return Shape(f)


def build(w):
    w.bowl([(0.10, 0.243), (0.245, 0.243), (0.28, 0.086), (0.312, 0.076), (0.345, 0.069), (0.407, 0.050), (0.485, 0.031), (0.593, 0.024), (0.70, 0.025), (0.76, 0.033), (0.818, 0.045), (0.87, 0.054), (0.937, 0.049), (0.96, 0.030), (0.982, 0.009), (1.0, 0.0)])
    # the two windows, read off the photo unrolled to (radius, degrees)
    inside = w.area(polar([(0.517, 0.0), (0.521, 1.3), (0.532, 2.4), (0.55, 3.2), (0.60, 4.7), (0.65, 6.2), (0.70, 7.5), (0.75, 8.7), (0.80, 9.7), (0.85, 10.5), (0.88, 10.8), (0.918, 10.95), (0.932, 10.4), (0.937, 9.6), (0.937, 5.0)]), round=0.004)
    u = [(0.42, 6.2), (0.38, 6.65), (0.35, 7.6), (0.328, 9.1), (0.316, 11.2), (0.311, 14.0)]
    v = [(0.46, 6.2), (0.50, 6.5), (0.55, 7.2), (0.60, 8.1), (0.65, 9.0), (0.70, 9.9), (0.75, 10.7), (0.80, 11.4), (0.85, 12.0), (0.90, 12.5), (0.92, 12.75), (0.932, 13.3), (0.937, 14.1)]
    outside = w.area(polar([(0.311, 0.0)] + [(r, 18 - a) for r, a in u[::-1] + v] + [(0.937, 0.0)]), round=0.004, turn=w.turn + 18)
    # (three rings without depth, only so that the mesh has an edge where the rim bends)
    w.layer(whole(disc(1.0) - inside - outside - disc(0.280)), edge=0.011, wall=0.15, draft=0.16, relief=[sink(ring(r, 2.0), 0.0, 9.0) for r in (0.960, 0.982)])
    # the floor of the cup: a collar round every bolt, a raised arc between two collars
    k = dict(n=5, turn=w.turn)
    collar = w.hole(0.2105, 0, 0.062, **k)
    w.layer(collar | (ring(0.142, 0.238) - w.hole(0.2105, 0, 0.076, **k)), bowl=[(0.08, 0.243), (0.32, 0.243)], edge=0.009, wall=0.03, draft=0.3, relief=[sink(w.hole(0.2105, 0, 0.044, **k), 0.05, 0.008)])
    w.layer(disc(0.300), bowl=[(0.08, 0.266), (0.32, 0.266)], edge=0.004, wall=0.05, draft=0.1)
    # the second, sloping ring behind the rim's face
    w.layer(ring(0.840, 0.950), bowl=[(0.82, 0.200), (0.847, 0.195), (0.901, 0.147), (0.95, 0.140)], edge=0.008, wall=0.06, draft=0.1)
    w.bolts(r=0.2105, n=5, level=0.022, size=0.030)
    w.cap(r=0.118, height=0.010, dome=0.005, ring=True)

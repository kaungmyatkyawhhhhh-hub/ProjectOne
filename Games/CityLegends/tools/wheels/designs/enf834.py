"""Aventador LP700-4: 19 / 20 inch, five straight spokes, each made of two raised bars with an open channel between them; the
bars open into a Y and frame five big six-sided windows that reach the rim's edge. Gloss black, a thin cut line along every
window. Photo: image.carzy.net .../car_2019062417094856_mMTqdH.jpg (rear wheel, traced); colours: caricos.com LP 700-4 no. 4."""

import math

from wheelkit import Shape, disc, lift, ring, sink

INFO = dict(
    name="Enf834",
    cars=["lambrini_lp700"],
    repeats=5,  # the windows
    spokes=5,
    bolts=5,
    machined=True,
    lip="none",
    turn=96.7,  # the middle of a window
    tyre_front=(0.255, 0.661, 0.76),
    tyre_rear=(0.335, 0.709, 0.78),
    deep=0.05,
    paint=((16, 16, 18), 0.15, 0.1),
    bright=((118, 120, 124), 0.7, 0.2),
    cap_rgb=(14, 14, 16),
    bolt_rgb=(30, 30, 32),
    barrel_rgb=(20, 20, 22),
    caliper_rgb=(16, 16, 16),
    photo="Enf834",
    tol=0.0018,
    valve=96.7 + 72 + 36,
)


def build(w):
    # (0.010 behind the frame everywhere: the lip stands that much in front)
    w.bowl([(0.12, 0.215), (0.14, 0.13), (0.21, 0.108), (0.3, 0.088), (0.5, 0.036), (0.72, 0.010), (1.0, 0.010)])
    mid = w.turn + 36  # the middle of a spoke's channel
    window = w.area([(0.305, 0.05), (0.655, 0.315), (0.932, 0.222), (0.948, 0.11), (0.953, 0.0), (0.948, -0.11), (0.932, -0.222), (0.655, -0.315), (0.305, -0.05)], round=0.012)

    def frame(a, b, c, d):
        """the outline round a window: a half width at the nut, b / c the corner, d half width at the rim"""
        p = [(0.17, a - 0.016), (0.215, a), (b, c), (0.95, d), (1.0, d - 0.004)]
        return w.area(p + [(u, -s) for u, s in p[::-1]], round=0.016)

    nut = w.hole(0.212, 0, 0.064)
    boss = w.hole(0.212, 0, 0.081)
    rim = ring(0.955, 1.0)
    body = (frame(0.100, 0.624, 0.402, 0.282) | w.hole(0.212, 0, 0.092) | rim).cut(window, 0.0) - nut
    # a bar is no flat plate: from a ridge a facet leans in to the window, on the other side a wide flank falls away to the channel
    # (the flank is pressed in, not drawn as a crown: a crown that reaches over the window's edge breaks the light along it)
    face = (frame(0.066, 0.632, 0.362, 0.256) | boss).join(rim, 0.03)
    flank = Shape(lambda y, z: -face(y, z))
    ridge = window.grow(0.029) & disc(0.968)  # (all the way round: a facet that starts halfway breaks the light; well clear of the lip's step)
    # the rim: a raised gloss lip, and over every channel a light line along the band's inner edge
    lip = ring(0.979, 1.2)
    w.layer(body, edge=0.007, wall=lambda r: 0.17 - 0.08 * r, draft=0.12, relief=[sink(flank, 0.075, 0.045), sink(ridge, 0.012, 0.036), lift(lip, 0.010, 0.007)])
    w.machined(((window.grow(0.0095) - window) & disc(0.97)) | (ring(0.955, 0.9615) - frame(0.100, 0.624, 0.402, 0.282)))
    # the five-pointed star round the cap, its points lie in the channels
    star = disc(0.128).join(w.area([(0.09, 0.052), (0.30, 0.02), (0.30, -0.02), (0.09, -0.052)], round=0.012, turn=mid), 0.03)
    w.layer(star, bowl=[(0.12, 0.215), (0.3, 0.165)], edge=0.01, wall=0.05, draft=0.2)
    # between the bars the wheel is open, only round the nuts there is a floor
    w.layer(disc(0.29) - window.grow(0.004), bowl=[(0.12, 0.245), (0.3, 0.2), (0.7, 0.115)], edge=0.012, wall=0.07, draft=0.15)
    w.bolts(r=0.212, n=5, turn=w.turn, level=0.115, size=0.036, style="round")
    w.cap(r=0.108, height=0.004, dome=0.008)
    own_bolts(w, 0.212, 5, w.turn, 0.115, 0.036)


def own_bolts(w, r, n, turn, level, size):
    """round bolts with a six-pointed socket (the kit's round one is a blank button); the valve stays the kit's"""
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return  # (only the drawing is wanted)
    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut(info) if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)

    def nut(info):
        def fill(bm):
            X, s, x = 1 / w.sx, size, float(w.bowl_x(r)) - level / w.sx
            an = [i / 12 * math.tau for i in range(12)]
            # x (rim radii in front of the seat), radius at the star's points, radius between them
            prof = [(-0.03, 1.24, 1.24), (0.003, 1.24, 1.24), (0.007, 1.04, 1.04), (0.007, 1.0, 1.0), (0.025, 1.0, 1.0), (0.031, 0.88, 0.88), (0.031, 0.66, 0.54), (0.010, 0.60, 0.48), (0.010, 0.001, 0.001)]
            for i in range(n):
                a = math.radians(turn) + i / n * math.tau
                at = lib.Matrix.Translation((x, r * math.cos(a), r * math.sin(a))) @ lib.Matrix.Rotation(a, 4, "X")
                lib.sub_mesh(bm, lambda b: lib.lathe(b, [(p * X, q * s) for p, q, _ in prof], 0, angles=an, radius=lambda k, j, q: prof[k][1 + j % 2] * s), at)
            w.lug = None  # (the kit then only draws the valve)
            lib.kit_nuts_piece(w, info)(bm)

        return fill

    w.own_nut = nut

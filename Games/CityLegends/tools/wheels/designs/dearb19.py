"""Focus RS Mk3: the forged 19 inch option wheel. Five pairs of slim bent arms: each pair leaves the hub side by side, spreads at half way
and runs straight to a thin rim. Deep bolt wells between the pairs, small blank cap, dark satin grey.
Photos: picclickimg.com Genuine-Ford-Focus-RS-Mk3-19-Forged-Alloy.webp (front, product photo), redpowermotorsport.ie
M-1096-RS-3-1024x1024.jpg (on the car, 42 degrees from the side; 235/35 ZR19 can be read on its tyre)"""

import numpy as np
from wheelkit import RX, Shape, disc, ring, sink

INFO = dict(
    name="Dearb19",
    cars=["dearb_focus_rs"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="painted",
    turn=89.8,
    tyre_front=(0.235, 0.647, 0.80),  # 235/35 R19
    tyre_rear=(0.235, 0.647, 0.80),
    deep=0.0,
    paint=((47, 48, 51), 0.6, 0.29),
    cap_rgb=(24, 24, 26),
    cap_metal=0.2,
    bolt_rgb=(196, 198, 202),
    barrel_rgb=(44, 46, 49),
    caliper_rgb=(31, 89, 135),
    photo="Dearb19",
    valve=270,
    tol=0.0020,
)


def polar(points, sign=1):
    """(radius, degrees off the middle line) -> (u, s)"""
    return [(r * np.cos(np.radians(a)), sign * r * np.sin(np.radians(a))) for r, a in points]


def press(depth):
    """push the metal back by a depth that changes from place to place (a `sink` whose slope is the drawing itself)"""
    return sink(Shape(lambda y, z: -depth(y, z)), 0.5, 0.5)


def whole(shape, slack=0.0012):
    """the maker leaves out a thin triangle whose middle lies a hair outside the drawing, which tears a slit along an edge:
    let those count as metal (only where it asks point by point; the drawing's own line stays)"""

    def f(y, z):
        s = shape(y, z)
        return np.where((s > 0) & (s < slack), 0.0, s) if np.ndim(s) == 1 else s

    return Shape(f)


def acorn(c, high):
    """a closed six-sided wheel nut, its corners cut round, the top a little domed; c = its corners' radius"""
    return [(-0.02, c * 1.1, c * 1.1), (0.004, c * 1.1, c * 1.1), (0.009, c, c * 0.866), (high - 0.013, c, c * 0.866), (high - 0.006, c * 0.87, c * 0.83), (high - 0.001, c * 0.68, c * 0.68), (high + 0.003, c * 0.3, c * 0.3), (high + 0.004, 0.001, 0.001)]


def own_bolts(w, r, turn, seat, prof, n=5):
    """bolts of the real size and shape (the kit's are a flat hexagon). prof: (height over the seat, radius at the corners, radius
    between them). Only this wheel gets them; the valve and every other wheel stay the kit's"""
    import math
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return  # (only the drawing is wanted)
    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut(info) if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)

    def nut(info):
        def fill(bm):
            x, an = RX - seat / w.sx, [i / 12 * math.tau for i in range(12)]
            for i in range(n):
                a = math.radians(turn) + i / n * math.tau
                at = lib.Matrix.Translation((x, r * math.cos(a), r * math.sin(a))) @ lib.Matrix.Rotation(a, 4, "X")
                lib.sub_mesh(bm, lambda b: lib.lathe(b, [(p[0] / w.sx, p[1]) for p in prof], 0, angles=an, radius=lambda k, j, q: prof[k][1 + j % 2]), at)
            w.lug = None  # (the kit then only draws the valve)
            lib.kit_nuts_piece(w, info)(bm)

        return fill

    w.own_nut = nut


def build(w):
    w.bowl([(0.10, 0.103), (0.21, 0.103), (0.35, 0.085), (0.49, 0.062), (0.75, 0.034), (0.96, 0.014), (0.985, 0.002), (1.0, 0.0)])
    bolt = dict(n=5, turn=w.turn + 36)
    # the big window between two pairs and the slim one inside a pair, read off the unrolled photos
    big = [(0.352, 0.0), (0.353, 6.5), (0.368, 11.0), (0.400, 15.2), (0.445, 18.8), (0.485, 20.8), (0.52, 21.0), (0.60, 19.8), (0.70, 18.3), (0.80, 17.5), (0.90, 16.8), (0.969, 16.2)]
    slim = [(0.214, 9.0), (0.30, 6.7), (0.40, 5.6), (0.455, 5.2), (0.485, 5.5), (0.52, 6.9), (0.56, 8.6), (0.60, 10.2), (0.70, 13.3), (0.80, 15.5), (0.90, 17.1), (0.969, 17.8)]
    arc = [(0.973, 12.0), (0.974, 6.0), (0.974, 0.0)]
    # (close to the rim the outline follows its circle)
    window = w.area(polar(big + arc) + polar((big + arc)[-2:0:-1], -1), round=0.022, **bolt)
    gap = w.area(polar([(0.347, 0.0), (0.349, 5.0)] + slim[2:] + arc) + polar(([(0.349, 5.0)] + slim[2:] + arc)[-2::-1], -1), round=0.012)
    # the web between the two arms of a pair: level with the hub at its foot, falling back towards the gap
    web = w.area(polar(slim[:3]) + polar(slim[:3][::-1], -1), round=0.004)
    face = disc(1.0) - window - gap - w.hole(0.2085, 0, 0.073, **bolt) - disc(0.114)

    def ramp(r, a, b):
        t = np.clip((r - a) / (b - a), 0, 1)
        return t * t * (3 - 2 * t)

    def fall(y, z):
        """how far the web lies back, and the arms' rounded backs"""
        r = np.hypot(y, z)
        back = 0.046 * np.clip((r - 0.212) / 0.135, 0, 1) * np.clip(-web(y, z) / 0.013, 0, 1)
        arm = 0.017 * np.clip(1 + face(y, z) / 0.042, 0, 1) ** 2 * ramp(r, 0.27, 0.40) * (1 - ramp(r, 0.90, 0.965))
        return back + arm - 1e-6

    # a line without depth, so that the mesh follows the round back
    spine = Shape(lambda y, z: np.maximum.reduce([face(y, z) + 0.021, 0.36 - np.hypot(y, z), np.hypot(y, z) - 0.92]))
    # the hub falls back behind the arms, outside the bolt wells
    pad = w.area([(0.225, 0.0), (0.225, 0.070), (0.30, 0.074), (0.37, 0.078), (0.43, 0.120), (0.50, 0.185), (0.50, -0.185), (0.43, -0.120), (0.37, -0.078), (0.30, -0.074), (0.225, -0.070)], round=0.01, **bolt)
    w.layer(whole(face), edge=0.008, wall=0.15, draft=0.10, relief=[sink(pad, 0.034, 0.030), press(fall), sink(web, 0.0, 0.013), sink(spine, 0.0, 9.0)])
    # closes the hair-thin gap between the slim rim edge and the barrel behind it
    w.layer(ring(0.962, 0.986), bowl=[(0.955, 0.030), (0.962, 0.0265), (0.968, 0.0185), (0.99, 0.012)], edge=0.004, wall=0.02, draft=0.0)
    # the bottom of the bolt wells
    w.layer(disc(0.32), bowl=[(0.05, 0.180), (0.33, 0.180)], edge=0.004, wall=0.04, draft=0.1)
    w.bolts(r=0.2085, level=0.075, size=0.0424, **bolt)
    own_bolts(w, 0.2085, w.turn + 36, 0.178, [(-0.02, 0.057, 0.057), (0.005, 0.057, 0.057), (0.008, 0.053, 0.053)] + acorn(0.0424, 0.072)[2:])  # (19 mm, on a bright steel ring)
    w.cap(r=0.108, height=-0.006, dome=0.004, ring=False)

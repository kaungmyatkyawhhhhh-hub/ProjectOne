"""lambrini_lp670: 18 inch forged, gloss black. Five pairs of slim, nearly parallel spokes that swell where they turn down to
the hub; between the spokes and the very thin rim lies a sunk step with round corners, and each pair ends in a small pocket.
The five bolts sit between the pairs.
Outline from a straight-on photo of the bare wheel (245/35 ZR18, cap off), depth from
commons.wikimedia.org File:Lamborghini_Murcielago_SV_2010.jpg (three-quarter from the front)."""

import math

from designs.rete15 import finish
from wheelkit import disc, ring, sink

INFO = dict(
    name="Tasca10",
    cars=["lambrini_lp670"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=26.71,  # (347.1 on the three-quarter photo)
    tyre_front=(0.245, 0.629, 0.78),  # 245/35 R18
    tyre_rear=(0.335, 0.658, 0.78),  # 335/30 R18 (0.75 by the numbers; the kit has no such ratio)
    deep=0.05,
    paint=((102, 102, 104), 0.9, 0.15),
    cap_rgb=(26, 26, 28),
    bolt_rgb=(100, 100, 104),
    barrel_rgb=(24, 24, 26),
    caliper_rgb=(228, 108, 20),
    photo="Tasca10",
    tol=0.0021,
)


def both(half):
    return half + [(u, -s) for u, s in reversed(half) if s]


def turned(pts, deg):
    """the same points seen from a middle line that lies deg further round"""
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(u * c + v * s, -u * s + v * c) for u, v in pts]


def window(edge, r, wide):
    """the wide window between two pairs, in its own frame: its side is the spoke's outer edge, its outer end the radius r"""
    side = [(u, -s) for u, s in turned(edge, 36)]
    arc = [(r * math.cos(math.radians(wide * q)), r * math.sin(math.radians(wide * q))) for q in (1, 0.8, 0.6, 0.4, 0.2)]
    return both(side + arc + [(r, 0.0)])


def build(w):
    w.bowl([(0.12, 0.085), (0.23, 0.084), (0.27, 0.077), (0.33, 0.054), (0.40, 0.027), (0.45, 0.008), (0.472, 0.0015), (0.485, 0.0), (1.0, 0.0)])
    t2 = w.turn + 36
    wide = w.area(
        window([(0.266, 0.190), (0.292, 0.174), (0.325, 0.169), (0.37, 0.176), (0.42, 0.187), (0.47, 0.185), (0.52, 0.178), (0.60, 0.168), (0.70, 0.157), (0.80, 0.144), (0.87, 0.134), (0.94, 0.125)], 0.977, 27.8),
        round=0.014, turn=t2,
    )
    pocket = w.area(
        both([(0.268, 0.0), (0.278, 0.045), (0.30, 0.068), (0.35, 0.094), (0.40, 0.110), (0.45, 0.119), (0.50, 0.1175), (0.55, 0.1125), (0.65, 0.1035), (0.75, 0.0945), (0.85, 0.084), (0.945, 0.073), (0.975, 0.045), (0.977, 0.0)]),
        round=0.014,
    )
    well = w.hole(0.197, 0.142, 0.066)
    seam = ring(0.186, 0.230)
    w.layer(disc(1.0) - wide - pocket, edge=0.008, wall=lambda r: 0.16 - 0.06 * r, draft=0.10, relief=[sink(seam, 0.009, 0.008), sink(well, 0.034, 0.007)])
    # the sunk step along the rim, with round corners where it meets the spokes
    wide2 = w.area(window([(0.60, 0.162), (0.82, 0.135), (0.846, 0.139), (0.868, 0.153), (0.880, 0.174), (0.884, 0.197)], 0.906, 23.2), round=0.008, turn=t2)
    pocket2 = w.area(both([(0.60, 0.112), (0.832, 0.092), (0.866, 0.078), (0.889, 0.069), (0.901, 0.052), (0.905, 0.030), (0.905, 0.0)]), round=0.008)
    # (0.033: just above the lower end of the face's sides at the rim, or a dark slit stays open between the two)
    # a second, narrower ledge deeper inside: one piece with the first, a steep slope between the two
    wide3 = w.area(window([(0.60, 0.162), (0.768, 0.146), (0.790, 0.158), (0.808, 0.184)], 0.836, 21.8), round=0.010, turn=t2)
    pocket3 = w.area(both([(0.60, 0.115), (0.768, 0.097), (0.800, 0.074), (0.824, 0.056), (0.835, 0.034), (0.836, 0.0)]), round=0.010)
    w.layer(ring(0.765, 0.988) - wide3 - pocket3, level=0.033, edge=0.010, wall=0.05, draft=0.12, relief=[sink((wide2 | pocket2).grow(0.004), 0.060, 0.016)])
    w.bolts(r=0.243, n=5, turn=t2, level=0.028, size=0.038, style="round")
    star_bolts(w)
    w.cap(r=0.125, height=0.012, dome=0.008)
    finish(w)


def star_bolts(w):
    """round bolt heads with a six-pointed socket in place of the kit's plain ones (doppio10 uses them too)"""
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return  # (only the drawing is wanted)
    g, X, n = w.lug, 1 / w.sx, 18
    s = g["size"]
    star = [1.0 if i % 3 == 0 else 0.78 for i in range(n)]
    prof = [(-0.03, s * 1.16), (0.004 * X, s * 1.16), (0.007 * X, s), (0.024 * X, s * 0.97), (0.029 * X, s * 0.86), (0.029 * X, s * 0.64), (0.012 * X, s * 0.60)]
    floor = [(0.0135 * X, s * 0.61), (0.0135 * X, 0.001)]  # the socket's bottom goes into the cap's piece: that one is black

    def heads(bm, pr, stars):
        for i in range(g["n"]):
            a = math.radians(g["turn"]) + i / g["n"] * math.tau
            at = (float(w.bowl_x(g["r"])) - g["level"] * X, g["r"] * math.cos(a), g["r"] * math.sin(a))
            lib.sub_mesh(bm, lambda b: lib.lathe(b, pr, n, radius=lambda k, i, r: r * star[i % n] if k in stars else r), lib.Matrix.Translation(at) @ lib.Matrix.Rotation(a, 4, "X"))

    def fill(bm):
        kept, w.lug = w.lug, dict(g, style="none")
        lib.kit_nuts_piece(w, INFO)(bm)  # (the valve only)
        w.lug = kept
        heads(bm, prof, (5, 6))

    def cap(bm):
        lib.kit_cap_piece(w)(bm)
        heads(bm, floor, (0,))

    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)
    if not hasattr(lib, "kit_cap_piece"):
        lib.kit_cap_piece = lib.cap_piece
        lib.cap_piece = lambda w: w.own_cap if hasattr(w, "own_cap") else lib.kit_cap_piece(w)
    w.own_nut, w.own_cap = fill, cap

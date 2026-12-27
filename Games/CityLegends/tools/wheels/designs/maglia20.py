"""lambrini_lp560: 19 inch mesh. Twenty slim arms that cross in ten knots, long windows between them, ten small three-cornered
holes round the hub; the whole face lies flat, only the hub drops away behind it. Satin titanium grey with soft bright edges,
a black hub cover with five black bolts.
Traced from commons.wikimedia.org File:Lamborghini_Gallardo_LP560-4_1230264.jpg (straight on), depth from
File:Lamborghini_Gallardo_LP560-4_1230267.jpg: the same yellow car with yellow calipers as ours."""

import numpy as np
import wheelkit as wk
from designs.rete15 import finish
from wheelkit import disc

INFO = dict(
    name="Maglia20",
    cars=["lambrini_lp560"],
    repeats=10,
    spokes=20,
    bolts=5,
    machined=False,
    lip="none",
    turn=9.4,
    tyre_front=(0.235, 0.647, 0.80),  # 235/35 R19
    tyre_rear=(0.295, 0.660, 0.785),  # 295/30 R19
    deep=0.04,
    paint=((160, 162, 169), 0.85, 0.22),
    cap_rgb=(22, 22, 24),  # the black cover over the hub
    bolt_rgb=(38, 38, 41),
    barrel_rgb=(116, 118, 124),
    caliper_rgb=(235, 178, 14),
    photo="Maglia20",
    tol=0.0010,
)


def both(half):
    """a closed outline from its upper half (points from the inner end to the outer end)"""
    return half + [(u, -s) for u, s in reversed(half) if s]


def side(r):
    """how deep the arms' sides go: thin at the rim, a hard shoulder at 0.655 where the arm has its corner, full depth from there to the knots"""
    return float(np.interp(r, [0.45, 0.655, 0.92], [0.185, 0.175, 0.062]))


def build(w):
    w.bowl([(0.12, 0.150), (0.20, 0.140), (0.245, 0.070), (0.285, 0.022), (0.34, 0.007), (0.42, 0.001), (0.6, 0.0), (1.0, 0.0)])
    t18, t5 = w.turn + 18, w.turn + 18
    wide = w.area(both([(0.563, 0.012), (0.588, 0.029), (0.655, 0.0635), (0.855, 0.179), (0.884, 0.187), (0.905, 0.172), (0.916, 0.120), (0.923, 0.05), (0.924, 0.0)]), round=0.010)
    kite = w.area(both([(0.351, 0.0), (0.362, 0.016), (0.430, 0.092), (0.466, 0.116), (0.515, 0.129), (0.569, 0.1245), (0.655, 0.1055), (0.892, 0.060), (0.917, 0.040), (0.928, 0.0)]), round=0.010, turn=t18)
    tri = w.area(both([(0.284, 0.018), (0.303, 0.055), (0.324, 0.064), (0.346, 0.054), (0.412, 0.018), (0.424, 0.0)]), round=0.004)
    # the hub's opening, wider round the five bolts
    hub = disc(0.250).join(w.hole(0.222, 0, 0.058, n=5, turn=t5), 0.02)
    net = disc(1.0) - wide.grow(-0.003) - kite.grow(-0.003) - tri - hub  # (the arms a touch wider than the line traced)
    w.layer(net, edge=0.005, wall=side, draft=0.13)
    w.bolts(r=0.222, n=5, turn=t5, level=0.030, size=0.036, style="round")
    w.cap(r=0.276, height=0.012, dome=0.004, ring=False)
    middle(w)
    polish(w)
    finish(w)


def polish(w, front=0.9, back=0.05):
    """polished sides: their light direction turns from half forward at the front edge to sideways at the back, so each side
    runs from bright to dark as rounded metal does (no triangles; the kit's own sides look one way only and stay flat grey)"""
    w.polished = (front, back)
    if hasattr(wk, "kit_walls"):
        return
    wk.kit_walls = wk._walls

    def walls(w, mesh, loops):
        tilt = getattr(w, "polished", None)
        if not tilt:
            return wk.kit_walls(w, mesh, loops)

        class Sides:
            def add(self, P, T, N, UV):
                T, N = np.asarray(T), np.array(N)
                N /= np.linalg.norm(N[..., 1:], axis=-1, keepdims=True)
                N[..., 0] = np.where(T < len(P) // 2, *tilt)  # (the first half of the points is the front edge)
                mesh.add(P, T, N / np.linalg.norm(N, axis=-1, keepdims=True), UV)

        return wk.kit_walls(w, Sides(), loops)

    wk._walls = walls


def middle(w):
    """the round cap in the middle of the black cover, drawn into the bolts' piece (both are black)"""
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return
    X = 1 / w.sx

    def fill(bm):
        lib.kit_nuts_piece(w, INFO)(bm)
        x0 = float(w.bowl_x(0.12)) + 0.010 * X
        lib.lathe(bm, [(x0 - 0.01, 0.112), (x0 + 0.022 * X, 0.110), (x0 + 0.027 * X, 0.105), (x0 + 0.031 * X, 0.06), (x0 + 0.032 * X, 0.001)], 32)

    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)
    w.own_nut = fill

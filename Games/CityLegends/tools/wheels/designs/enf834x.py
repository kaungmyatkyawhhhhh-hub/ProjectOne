"""Aventador SVJ: 20 / 21 inch forged centre lock. Seven stems, each two thin ridges with a V valley between them, fork at 0.65;
the ridges and the valley run on in both arms up to the rim. Satin black, black nut: a flat flange, 20 teeth on a cone.
Traced from baogiaothong.mediacdn.vn .../lamborghini-aventador-svj-roadsterxegiaothong-10-...jpg (front wheel; the rear one is
the same drawing: uncrate.com .../lamborghini-svj-63-4.jpg); colours: caricos.com 2020 SVJ Roadster no. 23."""

import math

from wheelkit import disc, lift, ring, sink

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
    paint=((34, 34, 36), 0.3, 0.25),
    cap_rgb=(18, 18, 20),
    bolt_rgb=(40, 40, 42),
    barrel_rgb=(24, 24, 26),
    caliper_rgb=(16, 16, 16),
    photo="Enf834x",
    tol=0.0017,
)


def build(w):
    w.bowl([(0.12, 0.128), (0.22, 0.124), (0.30, 0.114), (0.649, 0.085), (0.80, 0.045), (0.93, 0.017), (1.0, 0.0)])
    stem = w.area([(0.20, 0.074), (0.27, 0.067), (0.632, 0.050), (0.660, 0.0), (0.632, -0.050), (0.27, -0.067), (0.20, -0.074)], round=0.006)
    arm = w.area([(0.628, 0.049), (0.886, 0.303), (0.965, 0.318), (0.965, 0.272), (0.918, 0.272), (0.668, 0.018)], round=0.006, mirror=True)
    spokes = stem.join(arm, 0.006)
    # the rim's flat band is wider inside a fork (0.905) than between two spokes (0.925)
    fork = w.area([(0.80, 0.235), (0.80, -0.235), (1.0, -0.30), (1.0, 0.30)], round=0.01)
    band = ring(0.925, 1.0) | (ring(0.906, 1.0) & fork)
    body = spokes.join(band, 0.014).join(disc(0.240), 0.022)
    # the valley: in the stem and on in the arms
    vstem = w.area([(0.225, 0.050), (0.27, 0.054), (0.632, 0.037), (0.648, 0.0), (0.632, -0.037), (0.27, -0.054), (0.225, -0.050)], round=0.004)
    varm = w.area([(0.632, 0.036), (0.897, 0.296), (0.913, 0.281), (0.655, 0.024)], round=0.003, mirror=True)
    valley = vstem.join(varm, 0.004)
    # two arms' ends, and between them a low step round the rim
    step = ring(0.950, 0.968) - spokes.grow(0.012)
    pad = w.area([(0.196, 0.038), (0.217, 0.044), (0.217, -0.044), (0.196, -0.038)], round=0.006, turn=w.turn + 180 / 7)
    w.layer(body, edge=0.006, wall=lambda r: 0.165 - 0.09 * r, draft=0.14, relief=[sink(valley, 0.032, 0.024), sink(step, 0.009, 0.004), sink(pad, 0.008, 0.005)])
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

    w.own_nut = fill
    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)

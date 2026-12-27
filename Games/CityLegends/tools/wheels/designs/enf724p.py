"""Huracan Performante Spyder: 20 inch forged centre lock, satin black. Five stems with a flat top and wide flanks climb out of the
hub, kink at 0.33 and lie flat from there; at 0.67 they fork into two slim blades that run over the sloping rim band to its very edge.
Black nut: a flat flange, 20 teeth on a cone. Traced from preview.thenewsmarket.com .../lamb/StillAssets/1920x1440/502883.jpg
(front wheel; the rear one is the same drawing); depth and rim band from i.ebayimg.com .../~d8AAOSwwpdnYpmz/s-l1600.jpg (bare)."""

import math

from wheelkit import disc, ring

INFO = dict(
    name="Enf724p",
    cars=["lambrini_performante"],
    repeats=5,
    spokes=5,
    bolts=0,  # centre lock
    machined=False,
    lip="none",
    turn=33.8,
    tyre_front=(0.245, 0.655, 0.82),
    tyre_rear=(0.305, 0.691, 0.80),
    deep=0.05,
    paint=((26, 26, 28), 0.3, 0.25),
    cap_rgb=(18, 18, 20),
    bolt_rgb=(36, 36, 38),
    barrel_rgb=(22, 22, 24),
    caliper_rgb=(240, 180, 0),
    photo="Enf724p",
    tol=0.0018,
)


def build(w):
    w.bowl([(0.12, 0.098), (0.21, 0.092), (0.325, 0.047), (0.345, 0.042), (0.50, 0.018), (0.68, 0.002), (1.0, 0.0)])
    stem = w.area([(0.10, 0.060), (0.205, 0.046), (0.33, 0.027), (0.60, 0.0225), (0.66, 0.03), (0.66, -0.03), (0.60, -0.0225), (0.33, -0.027), (0.205, -0.046), (0.10, -0.060)], round=0.004)
    arm = w.area([(0.57, -0.01), (0.57, 0.0225), (0.608, 0.025), (0.637, 0.036), (0.662, 0.056), (0.70, 0.100), (0.80, 0.222), (0.90, 0.344), (0.922, 0.372),
                  (0.938, 0.346), (0.90, 0.306), (0.80, 0.183), (0.712, 0.072), (0.696, 0.036), (0.690, -0.01)], round=0.004, mirror=True)
    top = stem | arm | disc(0.212) | ring(0.988, 1.0)
    # the metal under them: a wide flank along the stem, next to none along the blades
    under = w.area([(0.10, 0.085), (0.28, 0.080), (0.45, 0.068), (0.60, 0.060), (0.645, 0.068), (0.69, 0.112), (0.792, 0.233), (0.892, 0.354), (0.918, 0.385),
                    (0.945, 0.338), (0.907, 0.299), (0.808, 0.176), (0.722, 0.068), (0.706, 0.034), (0.700, -0.01), (0.10, -0.01)], round=0.008, mirror=True)
    body = under.join(disc(0.250), 0.03) | ring(0.985, 1.0)
    w.layer(body, top=top, flank=0.068, curve=1.0, edge=0.0055, wall=lambda r: 0.15 - 0.06 * r, draft=0.12)
    # the rim's band: a cone behind the blades, from the edge down to 0.905
    w.layer(ring(0.905, 0.99), bowl=[(1.0, 0.0), (0.985, 0.006), (0.905, 0.046)], edge=0.005, wall=0.05, draft=0.1)
    # the shelf on the rim's inner slope, one piece in every window
    wide = w.area([(0.74, 0.150), (0.90, 0.255), (0.90, -0.255), (0.74, -0.150)], round=0.012)
    side = w.area([(0.70, 0.215), (0.90, 0.215), (0.90, -0.215), (0.70, -0.215)], round=0.012, turn=w.turn + 36)
    w.layer((wide | side) & ring(0.814, 0.889), bowl=[(1.0, 0.095), (0.8, 0.118)], edge=0.010, wall=0.04, draft=0.1)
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

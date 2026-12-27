"""audy_r8: the 19 inch wheel of the V10. Five pairs of kinked arms: narrow and close together at the hub, a step outward
half way, then wide onto the rim; bright cut faces, blue-grey sides, a five-armed star over the bolts.
Traced from a straight-on photo of the front wheel; depth from commons.wikimedia.org File:Audi_R8_5.2_V10_(3285551208).jpg."""

import math

from wheelkit import disc, ring, sink

INFO = dict(
    name="Knick10",
    cars=["audy_r8"],
    repeats=5,
    spokes=10,
    bolts=5,  # under the star
    machined=True,
    lip="none",
    turn=179.2,  # (the side photo's; on the straight-on one it is 268.5)
    tyre_front=(0.235, 0.647, 0.80),  # 235/35 R19
    tyre_rear=(0.295, 0.660, 0.785),  # 295/30 R19
    deep=0.05,
    paint=((110, 116, 124), 0.45, 0.38),
    bright=((230, 232, 236), 0.85, 0.26),
    cap_rgb=(140, 138, 141),
    cap_metal=0.6,
    bolt_rgb=(132, 130, 133),  # the star (and the valve)
    barrel_rgb=(112, 117, 123),
    caliper_rgb=(20, 20, 22),
    photo="Knick10",
)


def build(w):
    w.bowl([(0.12, 0.070), (0.21, 0.057), (0.3, 0.036), (0.4, 0.016), (0.5, 0.004), (0.6, 0.0), (1.0, 0.0)])
    arm = w.area(
        [(0.155, 0.050), (0.20, 0.067), (0.30, 0.084), (0.40, 0.097), (0.505, 0.106), (0.550, 0.130), (0.619, 0.260), (0.70, 0.310), (0.862, 0.408), (0.862, 0.44), (0.90, 0.42),
         (0.98, 0.10), (0.98, -0.02), (0.932, -0.02), (0.931, 0.05), (0.927, 0.10), (0.897, 0.250), (0.80, 0.200), (0.70, 0.156), (0.648, 0.112), (0.598, 0.052), (0.56, 0.042), (0.40, 0.034), (0.25, 0.028), (0.25, -0.01), (0.155, -0.01)],
        round=0.012, mirror=True,
    )
    slot = w.area([(0.212, 0.02), (0.232, 0.031), (0.40, 0.0345), (0.40, -0.0345), (0.232, -0.031), (0.212, -0.02)], round=0.01)
    face = arm.join(ring(0.966, 1.0), 0.010).cut(slot, 0.0)
    # the arms' broad grey sides, one piece with the boss that carries the bolts
    side = w.area([(0.10, -0.02), (0.10, 0.09), (0.30, 0.142), (0.50, 0.156), (0.55, 0.172), (0.632, 0.271), (0.66, 0.25), (0.60, 0.075), (0.50, 0.040), (0.30, 0.035), (0.30, -0.02)], round=0.02, mirror=True)
    floor = w.area([(0.20, -0.04), (0.20, 0.04), (0.385, 0.04), (0.385, -0.04)], round=0.005)
    t2 = w.turn + 36
    body = side.join(disc(0.325), 0.03) | floor
    well = w.bar([(0.05, 0, 0.115), (0.228, 0, 0.115)], turn=t2)
    # the cut face, and from its edges one smooth grey slope down to the sides
    w.layer(face, edge=0.007, wall=lambda r: 0.17 - 0.08 * r, draft=0.12)
    w.layer(body, level=0.007, top=face.grow(-0.003), flank=0.070, edge=0.008, wall=0.12, draft=0.2, relief=[sink(well, 0.012, 0.004), sink(slot, 0.05, 0.012)])
    w.machined(face)
    w.bolts(r=0.23, n=5, turn=t2, level=0.1, style="none")
    w.cap(r=0.116, height=0.012, dome=0.010, ring=False)
    star(w, t2)


def star(w, turn):
    """the cap's five arms that hide the bolts: a flat plate with a small bevel, drawn into the nuts' piece (it has its own tint)"""
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return
    X = 1 / w.sx
    top = float(w.bowl_x(0.12)) + 0.004 * X

    def outline(d):
        P = []
        for i in range(5):
            a = math.radians(turn) + i * math.tau / 5
            # one arm (its tip is a part of a circle), then the round part between two arms
            for r, s in ((0.139, -0.058), (0.152, -0.0545), (0.245, -0.052), (0.268, -0.038), (0.281, 0.0), (0.268, 0.038), (0.245, 0.052), (0.152, 0.0545), (0.139, 0.058)):
                r2, s2 = (r - d, s - math.copysign(d, s) if s else 0) if r > 0.145 else (r - d, s + math.copysign(d * 0.2, s))
                P.append((r2 * math.cos(a) - s2 * math.sin(a), r2 * math.sin(a) + s2 * math.cos(a)))
            for k in (1, 2, 3):
                b = a + math.radians(16.5 + k * 9.75)
                P.append(((0.145 - d) * math.cos(b), (0.145 - d) * math.sin(b)))
        return P

    def fill(bm):
        rows = [(top - 0.06 * X, 0.0), (top - 0.005 * X, 0.0), (top, 0.005)]
        vs = [[bm.verts.new((x, y, z)) for y, z in outline(d)] for x, d in rows]
        n = len(vs[0])
        for a, b in zip(vs, vs[1:]):
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
        mid = bm.verts.new((top, 0, 0))
        for i in range(n):
            bm.faces.new((vs[-1][i], vs[-1][(i + 1) % n], mid))
        lib.kit_nuts_piece(w, INFO)(bm)  # the valve

    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)
    w.own_nut = fill

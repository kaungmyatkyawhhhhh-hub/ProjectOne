"""MP4-12C (Spider): 19 / 20 inch, five loops. Each spoke is one bright band that runs round the bolt and back, the legs bend
outwards at 0.7 and flow into a thin bright rim edge. Graphite sides, a dark star between the loops, black sunk bolts.
Photos: alamy P536CH (whole wheel, camera and outline), pearceanddale.co.uk Mclaren-MP4-12C_07.5 (colours and depth)."""

from wheelkit import disc, ring, sink

INFO = dict(
    name="Loopfive",
    cars=["mclaran_12c"],
    repeats=5,
    spokes=5,
    bolts=5,
    machined=True,
    lip="thin",
    turn=105.2,
    tyre_front=(0.235, 0.647, 0.83),
    tyre_rear=(0.305, 0.691, 0.82),
    deep=0.05,
    paint=((86, 86, 91), 0.6, 0.36),
    bright=((200, 201, 206), 0.85, 0.28),
    cap_rgb=(20, 20, 22),
    bolt_rgb=(38, 38, 41),
    barrel_rgb=(74, 74, 78),
    caliper_rgb=(150, 152, 155),
    photo="Loopfive",
)


def both(p):
    """a half outline and its mirror image"""
    return p + [(u, -s) for u, s in reversed(p) if s != 0]


def rear(w, p):
    """a layer's own depths plus the wide rear wheel's extra depth (the maker adds `deep` to the main bowl only)"""
    return [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in p]


def build(w):
    w.bowl([(0.10, 0.108), (0.20, 0.096), (0.42, 0.052), (0.65, 0.027), (0.98, 0.002), (1.0, 0.0)])
    outer = w.area(both([(0.117, 0.018), (0.124, 0.046), (0.146, 0.074), (0.178, 0.092), (0.225, 0.0965), (0.30, 0.0945), (0.45, 0.0855), (0.56, 0.079), (0.655, 0.0755), (0.705, 0.081), (0.75, 0.104), (0.93, 0.2405), (1.05, 0.33)]), round=0.02)
    inner = w.area(both([(0.151, 0.014), (0.158, 0.034), (0.176, 0.054), (0.205, 0.0635), (0.30, 0.0615), (0.45, 0.0515), (0.56, 0.0445), (0.65, 0.0405), (0.70, 0.0425), (0.742, 0.058), (0.835, 0.126), (0.885, 0.156), (0.928, 0.163), (0.965, 0.153), (0.995, 0.110)]), round=0.02)
    pocket = inner.cut(disc(1.2) - disc(0.981), 0.02)
    face = ((outer & disc(1.0)) | ring(0.979, 1.0)) - pocket
    w.layer(face.grow(0.006), top=face, flank=0.012, edge=0.005, wall=lambda r: 0.20 - 0.10 * r, draft=0.22)
    # the sloping inner wall behind the thin rim edge
    w.layer(ring(0.874, 0.992), bowl=rear(w, [(0.874, 0.155), (0.898, 0.112), (0.962, 0.030), (0.985, 0.014), (0.992, 0.014)]), edge=0.004, wall=0.05, draft=0.1)
    # the hub plate: it flares out between the loops, then slants down to two corners; below it the seats of the bolts
    half = w.turn + 36
    wedge = w.area([(0.05, 0.10), (0.15, 0.052), (0.225, 0.046), (0.332, 0.060), (0.305, 0.0), (0.332, -0.060), (0.225, -0.046), (0.15, -0.052), (0.05, -0.10)], round=0.012, turn=half)
    w.layer((wedge | disc(0.135)) - disc(0.09), bowl=rear(w, [(0.09, 0.112), (0.175, 0.116), (0.215, 0.128), (0.355, 0.200)]), edge=0.012, wall=0.10, draft=0.12)
    seat = w.hole(0.217, 0, 0.047)
    w.layer(seat | w.area([(0.23, 0.020), (0.33, 0.034), (0.33, -0.034), (0.23, -0.020)], round=0.01), level=0.150, edge=0.010, wall=0.06, draft=0.1, relief=[sink(w.hole(0.217, 0, 0.040), 0.020, 0.006)])
    w.machined(face)
    w.bolts(r=0.217, n=5, turn=w.turn, level=0.165, size=0.036)
    w.cap(r=0.101, height=-0.046, dome=0.008)

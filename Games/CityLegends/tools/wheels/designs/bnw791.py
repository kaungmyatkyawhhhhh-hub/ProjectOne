"""BMW 330i M Sport (G20): 19 inch style 791M. Five V pairs, the arms kinked at two thirds; bright cut faces that run
round the hub into the next pair, dark grey sides; a thin bright line on the rim's edge that stops beside every pair."""

from wheelkit import disc, ring, sink

INFO = dict(
    name="Bnw791",
    cars=["bnw_330i_g20"],
    repeats=5,  # how many times the design repeats round the wheel
    spokes=10,  # as you count them on the photo
    bolts=5,  # 0 = centre lock
    machined=True,
    lip="none",
    turn=108,  # the first pair's middle line (as on the photo of the front wheel)
    tyre_front=(0.225, 0.663, 0.78),  # width and diameter in metres, rim / tyre
    tyre_rear=(0.255, 0.663, 0.78),
    deep=0.05,  # how much deeper the wide rear wheel's bowl is
    paint=((80, 82, 88), 0.45, 0.36),  # colour, metal, roughness of the painted parts
    bright=((196, 191, 185), 0.85, 0.34),  # the same for the cut faces
    cap_rgb=(26, 27, 30),
    bolt_rgb=(58, 59, 62),
    barrel_rgb=(66, 68, 73),
    caliper_rgb=(25, 50, 130),
    photo="Bnw791",  # build/wheels3/ref/<this>/ (from photo_face.py)
)


def build(w):
    w.bowl([(0.12, 0.121), (0.35, 0.059), (0.6, 0.007), (0.8, 0.003), (1.0, 0.0)])
    # one arm of a pair, traced on photo_front.jpg: along its outer edge to the rim, back along the inner edge
    # (outer edge: one corner at 0.64; inner edge: two, at 0.68 and 0.59, where the arm gets wider)
    arm = w.area(
        [(0.10, 0.045), (0.20, 0.0625), (0.64, 0.166), (0.985, 0.197), (0.985, 0.147), (0.69, 0.122), (0.585, 0.095), (0.21, 0.027), (0.10, 0.010)],
        round=0.014, mirror=True,
    )
    hub = ring(0.09, 0.158)
    # the hub ring is open between the two arms of a pair, and flows softly into the arm of the next pair
    gap = w.bar([(0.05, 0, 0.03), (0.25, 0, 0.034)])
    strips = arm.join(hub, 0.05).cut(gap, 0.004)
    # the bright line on the rim's edge: closed inside a pair, with a small break just outside each arm
    edge = ring(0.962, 0.99)
    brk = w.bar([(0.93, 0.2015, 0.015), (1.02, 0.2095, 0.015)], mirror=True)
    face = strips.join(edge, 0.005).cut(brk, 0.0)
    rim = ring(0.957, 1.0)
    # the dark hub deep between the pairs, with the bolt holes
    turn2 = w.turn + 36
    plate = disc(0.335)
    seats = w.hole(0.232, 0, 0.052, turn=turn2)
    w.layer(strips.grow(0.010).join(rim, 0.02), top=face, flank=0.016, edge=0.006, wall=lambda r: 0.20 - 0.11 * r, draft=0.2)
    w.layer(plate, level=0.085, edge=0.03, wall=0.12, draft=0.3, relief=[sink(seats, 0.07, 0.008)])
    w.machined(face)
    w.bolts(r=0.232, n=5, turn=turn2, level=0.148, size=0.032)
    w.cap(r=0.122, height=0.004, dome=0.012)

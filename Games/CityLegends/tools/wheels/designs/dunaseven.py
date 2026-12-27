"""Huracan Sterrato: 19 inch, seven straight Y spokes (14 ends), a slot in every stem, windows open to the rim's edge with a
small step all round; flat hub with five sunk bolts. Satin black (also sold in bronze). Traced from a straight photo of
the bronze one, depth and camera from an angled photo of the black one.
Photos: lus.so/images/vehicles/2024-lamborghini-huracan-ec0029-07.webp, media.zenfs.com/en/2gamesome_455/11424f1c7b3f23e9dbe5345e94f824fa"""

from wheelkit import disc, sink

INFO = dict(
    name="Dunaseven",
    cars=["lambrini_sterrato"],
    repeats=7,
    spokes=14,
    bolts=5,
    machined=False,
    lip="none",
    turn=280.3,  # a stem's middle line, as on the photo
    tyre_front=(0.235, 0.671, 0.79),
    tyre_rear=(0.285, 0.711, 0.78),
    deep=0.05,
    paint=((29, 29, 31), 0.45, 0.27),
    cap_rgb=(17, 17, 19),
    bolt_rgb=(40, 40, 43),
    barrel_rgb=(32, 32, 34),
    caliper_rgb=(235, 120, 20),
    photo="Dunaseven",
)


def build(w):
    w.bowl([(0.12, 0.165), (0.20, 0.155), (0.28, 0.110), (0.37, 0.058), (0.461, 0.022), (0.6, 0.004), (0.8, 0.002), (1.0, 0.0)])
    half = w.turn + 180 / 7
    # the front's openings: inside a Y, and between two Ys
    a = w.area([(0.506, 0.036), (0.530, 0.0475), (0.935, 0.250), (1.05, 0.300), (1.05, -0.300), (0.935, -0.250), (0.530, -0.0475), (0.506, -0.036)], round=0.012)
    b = w.area([(0.288, 0.050), (0.312, 0.081), (0.436, 0.132), (0.490, 0.1395), (0.935, 0.1585), (1.05, 0.163), (1.05, -0.163), (0.935, -0.1585), (0.490, -0.1395), (0.436, -0.132), (0.312, -0.081), (0.288, -0.050)], round=0.022, turn=half)
    open_ = (a | b).cut(disc(1.2) - disc(0.967), 0.018)
    slot = w.area([(0.280, 0.0165), (0.461, 0.0345), (0.461, -0.0345), (0.280, -0.0165)], round=0.013)
    front = disc(1.0) - open_
    body = (disc(1.0) - open_.grow(-0.011)) - slot
    turn5 = w.turn + 61.7  # (one bolt stands on a stem line, the 5 and the 7 share it)
    seats = w.hole(0.204, 0, 0.056, n=5, turn=turn5)
    w.layer(body, top=front, flank=0.014, edge=0.005, wall=lambda r: 0.17 - 0.06 * r, draft=0.12, relief=[sink(disc(0.186), 0.007, 0.006), sink(seats, 0.055, 0.007)])
    w.bolts(r=0.204, n=5, turn=turn5, level=0.046, size=0.034, style="round")
    w.cap(r=0.107, height=0.002, dome=0.006)

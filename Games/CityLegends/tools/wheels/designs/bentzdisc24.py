"""Mercedes-Maybach GLS 600 (X167): 23 inch forged wheel. 24 straight flat spokes with a brushed front, wider just before the
rim's edge; fine slots at the hub between them, and behind the slots a polished dish that falls away to nearly half the radius.
One flat centre with a fine round joint line covers the bolts, a polished cap stands out of it.
Photo (a front wheel): https://commons.wikimedia.org/wiki/File:Mercedes-Maybach_GLS_600_4MATIC_(X167)_(5).jpg"""

from wheelkit import disc, ring, sink

INFO = dict(
    name="BentzDisc24",
    cars=["bentz_gls"],
    repeats=24,
    spokes=24,
    bolts=5,
    machined=True,
    lip="none",
    turn=1.0,
    tyre_front=(0.285, 0.812, 0.765),
    tyre_rear=(0.325, 0.812, 0.765),
    deep=0.0,
    paint=((112, 113, 116), 1.0, 0.10),  # only the thin circle line round the hub
    # mirror chrome. Over 255 on purpose: the baked shade is multiplied in and the picture stops at 255, so the open faces
    # are full chrome and the narrow gaps between the spokes stay polished metal instead of black
    bright=((420, 421, 426), 1.0, 0.10),
    cap_rgb=(238, 239, 242),
    cap_metal=1.0,
    bolt_rgb=(90, 90, 92),
    barrel_rgb=(236, 237, 241),
    caliper_rgb=(142, 143, 147),
    valve=-114,
    tol=0.0027,
    photo="BentzDisc24",
)


def build(w):
    w.bowl([(0.12, 0.074), (0.24, 0.071), (0.6, 0.038), (0.97, 0.003), (1.0, 0.0)])
    spokes = w.bar([(0.10, 0, 0.037), (0.45, 0, 0.037), (0.82, 0, 0.044), (0.88, 0, 0.065), (1.0, 0, 0.076)])
    # the hub's plate runs out into the spokes: the slots begin as narrow round grooves, no teeth
    face = disc(0.166).join(spokes, 0.012).join(ring(0.975, 1.0), 0.010)
    line = ring(0.2095, 0.2150)
    w.layer(face, edge=0.005, wall=lambda r: 0.20 - 0.10 * r, draft=0.12, relief=[sink(line, 0.006, 0.0022)])
    # the polished cone: closed to nearly half the radius, level with the hub's plate at the slots' ends, then ever deeper
    cone = disc(0.560).cut(w.hole(0.600, 0, 0.130, r2=0.0650, turn=w.turn + 7.5), 0.0)
    w.layer(cone, level=0.004, top=disc(0.165), flank=0.100, edge=0.006, wall=0.06, draft=0.10)
    w.layer(ring(0.935, 0.982), level=0.020, edge=0.010, wall=0.05, draft=0.10)
    w.machined(disc(1.02) - line)
    w.bolts(style="none")
    w.cap(r=0.132, height=0.050, dome=0.008)

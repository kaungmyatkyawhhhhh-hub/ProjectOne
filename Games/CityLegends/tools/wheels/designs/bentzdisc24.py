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
    paint=((224, 225, 228), 0.95, 0.11),  # the polished dish and the spokes' sides
    bright=((206, 207, 211), 0.88, 0.27),  # the brushed fronts
    cap_rgb=(222, 223, 226),
    cap_metal=0.9,
    bolt_rgb=(90, 90, 92),
    barrel_rgb=(212, 213, 217),
    caliper_rgb=(142, 143, 147),
    valve=-114,
    tol=0.0036,
    photo="BentzDisc24",
)


def build(w):
    # (camera found from the 24 even spokes: the wheel is nearly flat)
    w.bowl([(0.12, 0.074), (0.24, 0.071), (0.6, 0.038), (0.97, 0.003), (1.0, 0.0)])
    spokes = w.bar([(0.10, 0, 0.035), (0.45, 0, 0.035), (0.82, 0, 0.044), (0.88, 0, 0.065), (1.0, 0, 0.076)])
    face = (spokes | disc(0.186)).join(ring(0.975, 1.0), 0.010)
    joint = ring(0.227, 0.235)
    w.layer(face, edge=0.005, wall=lambda r: 0.20 - 0.10 * r, draft=0.08, relief=[sink(joint, 0.007, 0.003)])
    # the polished dish between the spokes, its end curves softly into the spokes' sides; then the polished step just inside the rim's edge
    dish = disc(0.600).cut(w.hole(0.600, 0, 0.130, r2=0.0650, turn=w.turn + 7.5), 0.0)
    w.layer(dish, level=0.006, top=disc(0.20), flank=0.115, edge=0.006, wall=0.06, draft=0.10)
    w.layer(ring(0.935, 0.982), level=0.020, edge=0.010, wall=0.05, draft=0.10)
    w.machined((face.grow(-0.002) & disc(0.996)) - disc(0.1355))  # (bright only outside the cap: its side takes the picture's colour there)
    w.bolts(style="none")
    w.cap(r=0.132, height=0.050, dome=0.008)

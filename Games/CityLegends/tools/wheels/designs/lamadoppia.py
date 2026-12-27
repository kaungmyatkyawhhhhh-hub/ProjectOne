"""458 Speciale: 20 inch forged, five spokes, each split into two blades by a long slot. A hollow leads into every slot. The
spokes stand level from 0.45 outwards and drop steeply to a deep hub; the bolts sit between them on a plate further back.
Photos: tomhartleyjnr Ferrari-458-Speciale-055 (almost straight on: outline), theombersleycollection IMG_2770 (at an angle:
depth and the grey paint; both camera solves give 4.5 rim radii distance)."""

from wheelkit import disc, ring, sink

INFO = dict(
    name="Lamadoppia",
    cars=["ferrara_458speciale"],
    repeats=5,
    spokes=10,
    bolts=5,
    machined=False,
    lip="none",
    turn=24.4,
    tyre_front=(0.245, 0.680, 0.82),
    tyre_rear=(0.305, 0.691, 0.81),
    deep=0.05,
    paint=((124, 125, 126), 0.6, 0.35),
    cap_rgb=(240, 190, 8),
    bolt_rgb=(128, 128, 132),
    barrel_rgb=(96, 97, 99),
    caliper_rgb=(175, 20, 25),
    photo="Lamadoppia",
)


def both(p):
    """a half outline and its mirror image"""
    return p + [(u, -s) for u, s in reversed(p) if s != 0]


def rear(w, p):
    """a layer's own depths plus the wide rear wheel's extra depth (the maker adds `deep` to the main bowl only)"""
    return [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in p]


def build(w):
    w.bowl([(0.10, 0.096), (0.17, 0.104), (0.24, 0.112), (0.30, 0.086), (0.36, 0.044), (0.42, 0.014), (0.48, 0.002), (0.97, 0.0), (1.0, 0.0)])
    half = w.turn + 36
    blade = w.area(both([(0.05, 0.075), (0.15, 0.066), (0.21, 0.0630), (0.25, 0.0645), (0.30, 0.0690), (0.35, 0.0750), (0.40, 0.0795), (0.45, 0.0810), (0.50, 0.0805), (0.60, 0.0775), (0.70, 0.0730), (0.80, 0.0675), (0.90, 0.0615), (0.95, 0.0560), (0.984, 0.0490)]), round=0.006)
    slot = w.area(both([(0.398, 0.0040), (0.414, 0.0170), (0.440, 0.0245), (0.470, 0.0275), (0.52, 0.0290), (0.62, 0.0290), (0.70, 0.0280), (0.80, 0.0255), (0.90, 0.0215), (0.945, 0.0165), (0.966, 0.0070)]), round=0.006)
    well = w.hole(0.2105, 0, 0.066, turn=half)
    front = (blade.join(disc(0.155), 0.03) | ring(0.982, 1.0)) - well
    w.layer(front - slot, edge=0.008, wall=lambda r: 0.27 - 0.13 * r, draft=0.10)
    # the scoop: its floor leaves the blade's front without a step and falls away until the slot opens
    w.layer(w.area(both([(0.380, 0.040), (0.610, 0.040), (0.590, 0.024), (0.576, 0.0)]), round=0.008), bowl=rear(w, [(0.380, 0.034), (0.412, 0.022), (0.45, 0.034), (0.50, 0.060), (0.55, 0.098), (0.61, 0.150)]), edge=0.006, wall=0.05, draft=0.1)
    # the plate behind the bolts
    w.layer(disc(0.300), bowl=rear(w, [(0.10, 0.150), (0.21, 0.160), (0.300, 0.190)]), edge=0.014, wall=0.08, draft=0.12)
    # the rim rolls inwards in one smooth curve
    w.layer(ring(0.834, 0.992), bowl=rear(w, [(0.834, 0.030), (0.955, 0.018), (0.992, 0.006)]), edge=0.006, wall=0.05, draft=0.1, relief=[sink(disc(0.966), 0.112, 0.096, soft=True)])
    w.bolts(r=0.2105, n=5, turn=half, level=0.036, size=0.052, style="round")
    w.cap(r=0.101, height=0.008, dome=0.006)

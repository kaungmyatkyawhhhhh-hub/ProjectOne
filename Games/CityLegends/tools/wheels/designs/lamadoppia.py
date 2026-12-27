"""458 Speciale: 20 inch forged, five spokes, each split into two blades by a long slot. A hollow leads into every slot. The
spokes stand level from 0.45 outwards and drop steeply to a deep hub; the bolts sit between them on a plate further back.
Photos: tomhartleyjnr Ferrari-458-Speciale-055 (almost straight on: outline), theombersleycollection IMG_2770 (at an angle:
depth and the grey paint; both camera solves give 4.5 rim radii distance)."""

from wheelkit import disc, ring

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
    slot = w.area(both([(0.412, 0.0185), (0.44, 0.0250), (0.50, 0.0305), (0.60, 0.0325), (0.70, 0.0310), (0.80, 0.0280), (0.90, 0.0220), (0.945, 0.0165), (0.966, 0.0070)]), round=0.006)
    well = w.hole(0.2087, 0, 0.0625, turn=half)
    front = (blade.join(disc(0.155), 0.03) | ring(0.982, 1.0)) - well
    w.layer(front - slot, edge=0.008, wall=lambda r: 0.27 - 0.13 * r, draft=0.10)
    # the hollow at the start of the slot, and the plate behind the bolts
    w.layer(w.area(both([(0.395, 0.040), (0.580, 0.040), (0.566, 0.018)]), round=0.012), bowl=rear(w, [(0.395, 0.024), (0.43, 0.026), (0.50, 0.066), (0.58, 0.150)]), edge=0.008, wall=0.05, draft=0.1)
    w.layer(disc(0.296), bowl=rear(w, [(0.10, 0.150), (0.21, 0.164), (0.296, 0.200)]), edge=0.014, wall=0.08, draft=0.12)
    # the rim rolls inwards: a broad light slope, a steep dark one, a light ledge
    w.layer(ring(0.940, 0.992), bowl=rear(w, [(0.940, 0.030), (0.985, 0.006), (0.992, 0.006)]), edge=0.004, wall=0.04, draft=0.05)
    w.layer(ring(0.902, 0.948), bowl=rear(w, [(0.902, 0.120), (0.940, 0.036), (0.948, 0.030)]), edge=0.006, wall=0.04, draft=0.05)
    w.layer(ring(0.834, 0.910), bowl=rear(w, [(0.834, 0.146), (0.902, 0.124), (0.910, 0.122)]), edge=0.008, wall=0.05, draft=0.1)
    w.bolts(r=0.2087, n=5, turn=half, level=0.056, size=0.040, style="round")
    w.cap(r=0.101, height=0.008, dome=0.006)

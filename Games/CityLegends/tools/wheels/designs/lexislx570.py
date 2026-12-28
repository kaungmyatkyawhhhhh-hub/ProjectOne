"""Lexus LX 570 (J200, 2016 facelift): 21 inch wheel, ten split spokes, dark grey with cut faces, a silver five-armed star over the nuts.
Traced from https://commons.wikimedia.org/wiki/File:Lexus_LX_570_URJ201_FL2_Sport_Starlight_Black_Glass_Flake_01.jpg, checked on
https://commons.wikimedia.org/wiki/File:2016_Lexus_LX_570_(5.7L),_rear_7.7.19.jpg (same wheel, 2016 car)
The dark groove of every spoke runs through the thin bright rim edge; the spokes kink at 0.47 and dive under the star."""
from wheelkit import disc, ring, sink

INFO = dict(
    name="LexisLx570", cars=["lexis_lx570"], repeats=5, spokes=10, bolts=5, machined=True, lip="thin", turn=81.4,
    tyre_front=(0.275, 0.808, 0.68), tyre_rear=(0.275, 0.808, 0.68), deep=0.0,
    paint=((44, 45, 50), 0.4, 0.28), bright=((214, 215, 218), 0.82, 0.29),
    cap_rgb=(70, 71, 76), cap_metal=0.5, bolt_rgb=(60, 60, 62), barrel_rgb=(52, 54, 60), caliper_rgb=(120, 122, 126),
    brakes=(("P", "4B", 0.645), ("P", "1B", 0.63)), valve=293, tol=0.0020, badge=0.12, photo="lexis_lx570",
)


def both(pts):
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def build(w):
    w.bowl([(0.12, 0.030), (0.2, 0.072), (0.3, 0.050), (0.38, 0.025), (0.47, 0.008), (0.6, 0.002), (1.0, 0.0)])
    # the star: five arms with bevelled ends round the cap
    arm = w.area(both([(0.0, 0.058), (0.20, 0.056), (0.352, 0.068)]), round=0.004)
    top = w.area(both([(0.0, 0.047), (0.20, 0.045), (0.328, 0.054)]), round=0.004)
    w.layer(disc(0.150).join(arm, 0.045), top=disc(0.139).join(top, 0.045), flank=0.022, edge=0.004, wall=0.10, draft=0.06,
            bowl=[(0.1, 0.012), (0.16, 0.014), (0.20, 0.026), (0.36, 0.034)])
    # ten spokes: the whole width, and the dark groove down the middle, out through the rim's edge
    spoke = w.area(both([(0.10, 0.030), (0.20, 0.044), (0.38, 0.061), (0.47, 0.077), (0.60, 0.083), (0.70, 0.088), (0.80, 0.095), (0.90, 0.106), (1.10, 0.13)]), round=0.0, n=10)
    groove = w.area(both([(0.10, 0.012), (0.20, 0.020), (0.38, 0.033), (0.60, 0.034), (1.10, 0.034)]), round=0.0, n=10)
    face = (spoke & disc(1.0)).join(ring(0.969, 1.0), 0.014)
    crest = face - groove
    w.layer(face.grow(0.009) & disc(1.0), top=face, flank=0.020, edge=0.004, wall=lambda r: 0.17 - 0.08 * r, draft=0.12,
            relief=[sink(groove, 0.034, 0.010)])
    w.layer(disc(0.24), edge=0.01, wall=0.06, draft=0.05, bowl=[(0.1, 0.11), (0.25, 0.11)])
    # the dark slope behind the rim
    w.layer(ring(0.90, 0.985), edge=0.006, wall=0.05, draft=0.05, bowl=[(0.89, 0.100), (0.945, 0.055), (0.985, 0.035)])
    w.machined((crest & disc(0.996)) | disc(0.150).join(arm, 0.045))
    w.bolts(style="none")
    w.cap(r=0.112, height=0.006, dome=0.008)

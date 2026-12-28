"""Mercedes G 63 AMG (W463, old body) 2015: 20 inch wheel 9.5J x 20 ET50, five twin spokes, titanium grey with cut faces.
Traced from https://commons.wikimedia.org/wiki/File:Mercedes-Benz_W463_G_63_AMG_at_Legendy_2014.JPG
Round every window runs a second bright V, a grey groove parts it from the arms; the cut hub runs through to the cap, bolts deep in the gaps."""
import math

from wheelkit import disc, ring, sink

INFO = dict(
    name="BentzG63", cars=["bentz_g63"], repeats=5, spokes=10, bolts=5, machined=True, lip="none", turn=272.4,
    tyre_front=(0.275, 0.783, 0.669), tyre_rear=(0.275, 0.783, 0.669), deep=0.0,
    paint=((104, 107, 112), 0.55, 0.30), bright=((224, 224, 222), 0.82, 0.28),
    cap_rgb=(196, 198, 200), cap_metal=0.75, bolt_rgb=(190, 192, 194), barrel_rgb=(120, 123, 128), caliper_rgb=(200, 22, 22),
    brakes=(("D", "6B", 0.715), ("D", "4B", 0.63)), caliper_turn=-32, valve=128, tol=0.0015, badge=0.15, photo="bentz_g63",
)


def both(pts):
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def turned(pts, deg):
    c, q = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(u * c + s * q, -u * q + s * c) for u, s in pts]


def build(w):
    w.bowl([(0.12, 0.128), (0.2, 0.118), (0.25, 0.088), (0.3, 0.060), (0.35, 0.036), (0.4, 0.024), (0.5, 0.013), (0.75, 0.008), (1.0, 0.0)])
    t2 = w.turn + 36

    def vee(m0, pts, soft):  # a V-shaped field open to the rim: flat foot at m0, sides through pts (in the pair's frame)
        q = [(m, -t) for m, t in turned(pts, 36)]
        a, b = q[0], q[1]
        t0 = a[1] - (a[0] - m0) * (b[1] - a[1]) / (b[0] - a[0])  # where the side line meets the foot
        return w.area(both([(m0, t0), *q]), round=soft, turn=t2)

    a = vee(0.362, [(0.40, 0.150), (0.55, 0.137), (0.80, 0.117), (0.94, 0.105), (1.5, 0.06)], 0.030)
    b = vee(0.432, [(0.41, 0.197), (0.55, 0.184), (0.70, 0.172), (0.94, 0.152), (1.5, 0.11)], 0.035)
    c = vee(0.517, [(0.465, 0.243), (0.60, 0.222), (0.80, 0.192), (0.93, 0.176), (1.5, 0.10)], 0.040)
    groove = (a - b) & disc(0.945)
    win = c & disc(0.945)
    gap = w.area(both([(0.186, 0.018), (0.20, 0.045), (0.24, 0.066), (0.32, 0.076), (0.5, 0.075), (0.8, 0.072), (0.955, 0.073)]), round=0.012)
    crest = disc(0.998) - win - gap - groove
    solid = disc(1.0) - win.grow(-0.012) - gap.grow(-0.008)
    small = w.hole(0.228, 0, 0.017, turn=t2)
    w.layer(solid, top=disc(0.998) - win - gap, flank=0.022, edge=0.005, wall=lambda r: 0.21 - 0.09 * r, draft=0.10,
            relief=[sink(groove, 0.030, 0.011), sink(small, 0.05, 0.005)])
    # deep in the gaps: the dark mounting plate with the bolts
    w.layer(disc(0.31), edge=0.012, wall=0.05, draft=0.05, bowl=[(0.1, 0.175), (0.32, 0.175)])
    # the grey slope behind the rim
    w.layer(ring(0.845, 0.975), edge=0.008, wall=0.06, draft=0.05, bowl=[(0.84, 0.105), (0.90, 0.075), (0.945, 0.045), (0.98, 0.03)])
    w.machined(crest - small)
    w.bolts(r=0.25, n=5, turn=w.turn, level=0.086, size=0.034)
    w.cap(r=0.128, height=0.012, dome=0.010)

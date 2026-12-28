"""Mercedes CLS 63 AMG (C218) 2014: 19 inch wheel with five twin spokes, titanium grey with cut faces. Traced from
https://commons.wikimedia.org/wiki/File:Front_Wheel_-_2013_Mercedes_CLS_63_AMG_(9267460745).jpg (front, 0.9 m away, wide lens: pose_marks.py)
Five bright boomerangs (one per window) end in the broad cut rim; the hub, the tongues between the arms and the ledge behind the rim are grey."""
import math

from wheelkit import disc, lift, ring, sink

INFO = dict(
    name="BentzCls63s", cars=["bentz_cls63s"], repeats=5, spokes=10, bolts=5, machined=True, lip="none", turn=102.0,
    tyre_front=(0.255, 0.661, 0.75), tyre_rear=(0.285, 0.654, 0.758), deep=0.03,
    paint=((134, 137, 143), 0.5, 0.34), bright=((232, 231, 229), 0.85, 0.27),
    cap_rgb=(140, 143, 148), cap_metal=0.6, bolt_rgb=(176, 180, 180), barrel_rgb=(84, 84, 88), caliper_rgb=(196, 20, 26),
    brakes=(("D", "6A", 0.72), ("D", "4A", 0.72)), valve=-69, tol=0.0015, photo="bentz_cls63s",
)


def both(pts):
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def turned(pts, deg):
    """(u, s) of a pair -> the frame of the window `deg` further round"""
    c, q = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(u * c + s * q, -u * q + s * c) for u, s in pts]


def build(w):
    w.bowl([(0.12, 0.10), (0.2, 0.08), (0.28, 0.040), (0.45, 0.014), (0.7, 0.003), (1.0, 0.0)])
    t2 = w.turn + 36
    # the big window: along the arms' outer edges, straight across at its foot
    side = turned([(0.383, 0.166), (0.5, 0.141), (0.7, 0.115), (0.88, 0.101), (1.5, 0.075)], 36)
    win = w.area(both([(m, -t) for m, t in side]), round=0.035, turn=t2) & disc(0.957)
    # the space inside a pair, and the five-sided hub it opens into
    gap = w.area(both([(0.26, 0.092), (0.40, 0.087), (0.5, 0.085), (0.7, 0.074), (0.88, 0.064), (0.966, 0.061)]), round=0.012)
    pent = w.area(both([(-0.09, 0.01), (0.0, 0.07), (0.278, 0.255)]), round=0.0, turn=t2)
    tab = w.bar([(0.866, 0, 0.026), (1.0, 0, 0.026)])
    inner = pent.join(gap, 0.035)
    crest = (disc(1.0) - win) - (inner - tab)
    solid = (disc(1.0) - win.grow(-0.016)) - (inner.grow(-0.009) - tab.grow(0.003))
    w.layer(solid, top=crest, flank=0.035, edge=0.005, wall=lambda r: 0.17 - 0.09 * r, draft=0.10)
    # pockets beside the little tab at the rim
    pocket = w.area(both([(0.876, 0.07), (0.975, 0.07)]), round=0.0)
    w.layer(pocket, level=0.028, edge=0.006, wall=0.10, draft=0.05)
    # the grey ledge behind the rim in the big windows
    w.layer(ring(0.885, 0.975), edge=0.008, wall=0.06, draft=0.05, bowl=[(0.88, 0.108), (0.92, 0.076), (0.945, 0.060), (0.98, 0.055)])
    # the hub with its tongues
    tongue = w.area(both([(0.10, 0.10), (0.395, 0.10)]), round=0.0)
    seats, small = w.hole(0.213, 0, 0.060), w.hole(0.243, 0, 0.020, turn=t2)
    w.layer(disc(0.32) | tongue, edge=0.016, wall=0.10, draft=0.08, bowl=[(0.12, 0.092), (0.18, 0.088), (0.30, 0.088), (0.42, 0.102)],
            relief=[sink(seats, 0.10, 0.007), sink(w.hole(0.235, 0, 0.055, turn=t2), 0.018, 0.03, soft=True), sink(small, 0.06, 0.005), lift(disc(0.146), 0.020, 0.007)])
    w.machined(crest | ring(0.1285, 0.1385))
    w.bolts(r=0.213, n=5, turn=w.turn, level=0.108, size=0.034)
    w.cap(r=0.128, height=0.030, dome=0.010)

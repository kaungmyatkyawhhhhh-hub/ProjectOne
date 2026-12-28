"""Mercedes CLA 45 AMG (C117) 2015: 18 inch wheel 8J x 18 ET48 (A176 401 00 00), five twin spokes, titanium grey with cut faces.
Traced from https://www.or24.de (36529, the loose rim three-quarter on); on the car: Mercedes-Benz_CLA45_AMG_4MATIC_(C_117)_front.JPG on Commons.
Each window has its own bright frame (two arms and the rim's edge); between the twins the grey runs out to the rim."""
import math

from wheelkit import disc, ring, sink

INFO = dict(
    name="BentzCla45", cars=["bentz_cla45"], repeats=5, spokes=10, bolts=5, machined=True, lip="none", turn=94.0,
    tyre_front=(0.235, 0.645, 0.733), tyre_rear=(0.235, 0.645, 0.733), deep=0.0,
    paint=((96, 99, 107), 0.5, 0.33), bright=((222, 221, 219), 0.82, 0.30),
    cap_rgb=(24, 24, 27), cap_metal=0.2, bolt_rgb=(150, 153, 156), barrel_rgb=(74, 76, 82), caliper_rgb=(196, 20, 26),
    brakes=(("D", "4A", 0.74), ("P", "1A", 0.70)), valve=274, tol=0.0015, badge=0.145, photo="bentz_cla45",
)


def both(pts):
    return pts + [(u, -s) for u, s in reversed(pts) if s > 0]


def turned(pts, deg):
    c, q = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(u * c + s * q, -u * q + s * c) for u, s in pts]


def build(w):
    w.bowl([(0.12, 0.060), (0.25, 0.030), (0.35, 0.010), (0.5, 0.004), (1.0, 0.0)])
    t2 = w.turn + 36
    side = turned([(0.355, 0.172), (0.5, 0.155), (0.6, 0.146), (0.8, 0.131), (0.95, 0.120), (1.5, 0.08)], 36)
    win = w.area(both([(m, -t) for m, t in side]), round=0.05, turn=t2)
    win = win.cut(ring(0.967, 2.0), 0.012)
    gap = w.area(both([(0.20, 0.098), (0.6, 0.092), (0.9, 0.087), (1.2, 0.083)]), round=0.0)
    pent = w.area(both([(-0.09, 0.01), (0.0, 0.07), (0.214, 0.20)]), round=0.0, turn=t2)
    inner = pent.join(gap, 0.02)
    crest = disc(0.996) - win - inner
    solid = disc(1.0) - win.grow(-0.012) - inner.grow(-0.010)
    small = w.hole(0.253, 0, 0.022, turn=t2)
    w.layer(solid, top=crest, flank=0.022, edge=0.005, wall=lambda r: 0.20 - 0.09 * r, draft=0.10, relief=[sink(small, 0.05, 0.005)])
    # the hub with short tongues, the bolts sunk in it
    tongue = w.area(both([(0.10, 0.11), (0.325, 0.11)]), round=0.0)
    w.layer(disc(0.27) | tongue, edge=0.014, wall=0.12, draft=0.08, bowl=[(0.12, 0.062), (0.2, 0.062), (0.34, 0.075)],
            relief=[sink(w.hole(0.232, 0, 0.054), 0.09, 0.007)])
    # the grey slope behind the rim; between the twins it comes up to the rim's edge
    w.layer(gap & ring(0.83, 1.0), edge=0.008, wall=0.06, draft=0.05, bowl=[(0.82, 0.120), (0.90, 0.070), (0.95, 0.036), (1.0, 0.020)])
    w.layer(ring(0.845, 0.985), edge=0.008, wall=0.06, draft=0.05, bowl=[(0.84, 0.135), (0.90, 0.095), (0.95, 0.055), (0.99, 0.04)])
    w.machined(crest - small)
    w.bolts(r=0.232, n=5, turn=w.turn, level=0.095, size=0.032, style="hex")
    w.machined(ring(0.136, 0.143))
    w.cap(r=0.135, height=0.010, dome=0.008)

"""bugotti_veyron: the polished twelve-spoke wheel. Straight spokes that stay flat to half radius and then roll down to the
hub; every second one flows into the hub, the ones between start under the hub's edge. Over the hub a round cover with a dome,
a bar across and six small screws (blank).
Photo: https://commons.wikimedia.org/wiki/File:2008_Bugatti_Veyron_16.4_in_Blue_and_Silver,_front_left_(New_Canaan).jpg"""

import math

import numpy as np
from wheelkit import Shape, disc, lift, ring, sink

INFO = dict(
    name="BugottiV12",
    cars=["bugotti_veyron"],
    repeats=6,
    spokes=12,
    bolts=0,
    machined=True,
    lip="none",
    turn=4.25,
    tyre_front=(0.265, 0.680, 0.78),
    tyre_rear=(0.365, 0.710, 0.80),
    deep=0.04,
    paint=((200, 201, 204), 0.95, 0.12),
    bright=((200, 201, 204), 0.95, 0.12),
    cap_metal=0.95,
    cap_rgb=(200, 201, 204),
    bolt_rgb=(60, 60, 62),
    barrel_rgb=(150, 151, 154),
    caliper_rgb=(25, 25, 28),
    photo="BugottiV12",
    tol=0.0018,
)


def arc(r, a0, a1, k=3):
    a = [math.radians(a0 + (a1 - a0) * i / k) for i in range(k + 1)]
    return [(r * math.cos(q), r * math.sin(q)) for q in a]


def both(half):
    return half + [(u, -s) for u, s in reversed(half) if s > 0]


def from_spoke(pts):
    """points along a spoke's edge, seen from the middle of the window beside it"""
    out = []
    for u, s in pts:
        r, a = math.hypot(u, s), math.radians(15) - math.atan2(s, u)
        out.append((r * math.cos(a), max(r * math.sin(a), 0.0)))
    return out


def build(w):
    w.bowl([(0.0, 0.180), (0.345, 0.180), (0.365, 0.163), (0.42, 0.119), (0.47, 0.075), (0.51, 0.055), (0.56, 0.044), (0.90, 0.020), (1.0, 0.013)])
    window = w.area(both(from_spoke([(0.393, 0.104), (0.42, 0.094), (0.46, 0.080), (0.52, 0.073), (0.87, 0.072)]) + arc(0.898, 10.3, 0, 2)), round=0.022, n=12, turn=w.turn + 15)
    step = math.tau / 6

    def low(y, z):
        """from the hub's edge outward, over the spokes that start under it"""
        r = np.hypot(y, z)
        a = (np.arctan2(z, y) - math.radians(w.turn + 30) + step / 2) % step - step / 2
        u, s = r * np.cos(a), r * np.sin(a)
        return np.where(np.abs(a) < math.radians(16), 0.365 + 1.9 * s * s - u, 0.1)

    root, ramp = Shape(low), Shape(lambda y, z: low(y, z) + 0.006)
    # the cover over the hub
    a45 = 0.275 * math.sqrt(0.5)
    screws = w.hole(0, 0.275, 0.020, n=2) | w.hole(a45, a45, 0.020, n=2) | w.hole(-a45, a45, 0.020, n=2)
    bar = w.area([(0.0, -0.095), (0.32, -0.095), (0.32, 0.095), (0.0, 0.095)], round=0.004, n=2)
    # (the maker's cap has too few rings for a dome this big: the dome is a layer, the cap only its middle. A layer's own
    # bowl does not follow the deeper rear wheel by itself, so `back` moves it along)
    def back(r):
        return w.deep * min(1.0, (1 - r) / 0.8) ** 1.2

    dome = [(0.205 * k / 14, 0.147 - 0.046 * math.sqrt(1 - (k / 14.5) ** 2) + w.deep) for k in range(15)]
    plate = [(0.0, 0.157 + w.deep), (0.2, 0.157 + w.deep), (0.27, 0.157 + back(0.27)), (0.345, 0.157 + back(0.345))]
    w.layer(disc(0.205), bowl=dome, edge=0.008, wall=0.05)
    w.layer(disc(0.342), bowl=plate, edge=0.010, wall=0.05, relief=[sink(disc(0.300) - bar, 0.015, 0.007), sink(screws, 0.012, 0.004)])

    # the rim's raised edge, and behind it the twelve spokes
    w.layer(ring(0.946, 1.0), level=-0.013, edge=0.006, wall=0.03, draft=0.3)
    w.layer(disc(1.0).cut(window, 0.004), edge=0.014, wall=lambda r: 0.23 - 0.09 * r, draft=0.13, relief=[sink(root, 0.018, 0.007), lift(ramp, 0.018, 0.17)])
    # (polished, not turned: the maker draws fine turning lines on everything `machined`, so only a spot under the cap is)
    w.machined(disc(0.05))
    w.bolts(style="none")
    w.cap(r=0.108, height=0.0962, dome=0.0058, ring=False)

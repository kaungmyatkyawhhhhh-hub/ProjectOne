"""bentlee_bentayga: the 22 inch directional wheel. Five wide blades that lean one way round, each with a crest where the
flat outer part begins, a steep chamfer along its back edge, a narrow slot and a slim lower strip; between the blades the
rim is a broad band that slopes inwards. All one flowing piece. Polished metal, as on most cars seen (dark with the black trim).
Photos: https://wheel-boys.com/wp-content/uploads/2025/06/57-21588.jpg (traced), 57-21589.jpg (the depths)"""

import math

import numpy as np
from wheelkit import Shape, _poly, disc, ring, round_corners, sink, smin

INFO = dict(
    name="Bentlee5",
    cars=["bentlee_bentayga"],
    repeats=5,
    spokes=5,
    bolts=5,
    machined=False,
    lip="none",
    turn=90,
    valve=337,
    tyre_front=(0.285, 0.787, 0.78),
    tyre_rear=(0.285, 0.787, 0.78),
    deep=0.0,
    paint=((186, 185, 183), 1.0, 0.13),
    cap_rgb=(60, 60, 62),
    bolt_rgb=(26, 26, 28),
    barrel_rgb=(58, 58, 60),
    caliper_rgb=(25, 25, 27),
    tol=0.0031,
    photo="Bentlee5",
)


# the blade in its own frame: u outward, s across. Its back (trailing) edge and its straight leading edge
BACK = [(0.08, -0.102), (0.50, -0.107), (0.747, -0.113), (0.87, -0.200), (0.935, -0.252), (1.03, -0.28)]
FRONT = [(1.03, 0.175), (0.945, 0.160), (0.08, -0.012)]


def smooth(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


def crest(u, s):
    """how far a point lies outside the crest line, which runs slanting over the blade (not round the wheel)"""
    return 0.938 * u - 0.347 * s - 0.738 + 2.5 * np.maximum(np.hypot(u, s) - 0.84, 0)


class Field:
    """how deep the metal lies: one surface for blades, hub, chamfers and rim, so nothing is put together from pieces"""

    def __init__(self, w):
        self.w, self.last = w, None
        self.back = _poly(round_corners(BACK + [(1.03, 1.5), (0.08, 1.5)], 0.02))

    def __call__(self, y, z):
        if self.last is None or self.last[0] is not y or self.last[1] is not z:
            self.last = (y, z, self.depth(y, z))
        return self.last[2]

    def fall(self, u, s, r):
        # from the crest evenly down to the hub, rounded at the crest; round the cap the five blades become one dish
        own = 0.445 * 0.022 * np.logaddexp(0, -crest(u, s) / 0.022)
        dish = 0.445 * (0.738 - 0.92 * r)
        k = smooth((0.42 - r) / 0.20)
        return own * (1 - k) + dish * k

    def ridge(self, y, z):
        """0 where the chamfer behind a blade meets the rim's band"""
        self.depth(y, z)
        return self.meet

    def depth(self, y, z):
        step = math.tau / self.w.n
        r, a = np.hypot(y, z), (np.arctan2(z, y) - math.radians(self.w.turn)) % step
        u1, s1, u2, s2 = r * np.cos(a), r * np.sin(a), r * np.cos(a - step), r * np.sin(a - step)
        ahead = 0.981 * (s1 + 0.012) - 0.195 * (u1 - 0.08)  # beyond the leading edge of the blade before
        behind = self.back(u2, s2)  # behind the back edge of the next one
        lead, trail = self.fall(u1, s1, r), self.fall(u2, s2, r)
        rim = np.interp(r, [0.0, 0.83, 0.955, 0.985, 1.05], [0.872, 0.125, 0.012, 0.0, 0.0])
        self.meet = trail + 0.53 * np.maximum(behind, 0) - rim
        out = np.maximum(smin(trail + 0.53 * np.maximum(behind, 0), rim, 0.03), 0)
        out = np.where(behind < 0, trail, out)
        d = np.where(ahead < 0, lead, lead + np.clip(out - lead, -7.0 * np.maximum(ahead, 0), 7.0 * np.maximum(ahead, 0)))
        return np.minimum(d, 0.272)  # (the brake disc's hat stands right behind)


def build(w):
    w.bowl([(0.12, 0.262), (0.21, 0.242), (0.45, 0.14), (0.75, 0.0), (1.0, 0.0)])  # (only the bolts and the cap ask for it)
    flat = [(0.0, 0.0), (1.05, 0.0)]
    deep = Field(w)
    blade = w.area([*BACK, *FRONT], round=0.012)
    # the slim lower strip behind the back edge; its far end runs into the rim
    strip = w.area([(0.08, -0.05), (0.90, -0.10), (0.90, -0.33), (0.80, -0.392), (0.745, -0.346), (0.69, -0.298), (0.55, -0.245), (0.40, -0.207), (0.26, -0.186), (0.16, -0.20)], round=0.030)
    slot = w.area([(0.35, -0.151), (0.722, -0.148), (0.772, -0.186), (0.735, -0.212), (0.70, -0.230), (0.35, -0.177)], round=0.010)
    pocket = w.area([(0.29, -0.138), (0.728, -0.137), (0.832, -0.230), (0.70, -0.252), (0.29, -0.178)], round=0.014)
    well = w.hole(0.2, 0.065, 0.057)
    # lines only, so the mesh bends where the surface bends. The rim's flat band between two blades: from the foot of the
    # step in front of a blade to the ridge where the next blade's chamfer comes up out of it
    ridge = []
    for r in (1.03, 0.98, 0.93, 0.88, 0.835, 0.79):
        a = np.radians(np.linspace(30, 62, 321)) + math.radians(w.turn)
        m = deep.ridge(r * np.cos(a), r * np.sin(a))
        t = (a[np.argmax(m < -0.015)] - math.radians(w.turn)) if m.min() < -0.015 else math.radians(57.6)
        ridge.append((r * math.cos(t), r * math.sin(t)))
    band = w.area([(0.79, 0.1520), (0.83, 0.1557), (0.955, 0.1642), (1.03, 0.1770), (0.95, 0.45), *ridge, (0.72, 0.325)])
    # up to the crest that runs slanting over the blade
    below = w.area([(0.664, -0.45), (0.893, 0.17), (0.70, 0.32), (0.45, 0.20), (0.36, -0.05), (0.30, -0.25)])
    # the blade's own edges, but not along the window: there the outline is the edge already
    edges = w.area([*BACK, (1.03, 0.175), (0.945, 0.160), (0.80, 0.1312), (0.79, 0.20), (0.08, 0.06)])
    solid = blade.join(strip, 0.02).join(disc(0.285), 0.04).join(ring(0.832, 1.0), 0.025).cut(slot, 0.003)
    w.layer(
        solid,
        bowl=flat,
        edge=0.010,
        wall=lambda r: 0.24 - 0.10 * r,
        draft=0.1,
        relief=[
            sink(Shape(lambda y, z: -deep(y, z) / 0.30 - 0.01), 0.30, 1.0),  # (- 0.01: no line on the flat rim edge)
            sink(edges, 0.0, 0.02),
            sink(band, 0.0, 0.02),
            sink(below, 0.0, 0.08),
            sink(disc(0.30), 0.0, 0.10),
            sink(disc(0.970), 0.0, 0.015),
            sink(pocket, 0.016, 0.010),
            sink(well, 0.012, 0.007),
        ],
    )
    w.bolts(r=0.21, n=5, turn=w.turn + 18, level=0.022, size=0.042)
    w.cap(r=0.105, height=0.012, dome=0.008)

"""audy_r8_lw, the lightweight one: 19 inch, five groups of four. In front a close pair of slim straight arms that runs
onto the rim's edge; behind it, on each side, a broad curved arm that swings away and lands lower on the rim. All one satin
titanium grey, five open bolts, a flat cap with a silver ring.
Traced from commons.wikimedia.org File:2011_Audi_R8_GT_2.jpg (front wheel); both depths worked out from the same photo,
because every group shows its lines from another side."""

from designs.rete15 import Tuck, finish
from wheelkit import disc, ring, sink

INFO = dict(
    name="Gruppe20",
    cars=["audy_r8_lw"],
    repeats=5,
    spokes=20,
    bolts=5,
    machined=False,
    lip="thin",
    turn=353.4,
    tyre_front=(0.235, 0.647, 0.80),  # 235/35 R19
    tyre_rear=(0.295, 0.660, 0.785),  # 295/30 R19
    deep=0.05,
    paint=((134, 134, 130), 0.55, 0.38),
    cap_rgb=(140, 140, 136),
    bolt_rgb=(104, 104, 101),
    barrel_rgb=(116, 117, 114),
    caliper_rgb=(190, 44, 36),
    photo="Gruppe20",
    tol=0.0021,
)


def build(w):
    # the front pair: deep at the hub, a quick climb, level from half way on
    w.bowl([(0.12, 0.145), (0.20, 0.145), (0.25, 0.112), (0.30, 0.075), (0.35, 0.045), (0.40, 0.021), (0.45, 0.007), (0.5, 0.002), (0.6, 0.0), (1.0, 0.0)])
    pair = w.bar([(0.20, 0.046, 0.032), (0.30, 0.054, 0.032), (0.40, 0.062, 0.033), (0.50, 0.070, 0.033), (0.65, 0.079, 0.033), (0.80, 0.083, 0.033), (0.975, 0.087, 0.034)], mirror=True)
    foot = w.area([(0.08, -0.058), (0.08, 0.058), (0.225, 0.060), (0.225, -0.060)], round=0.004)
    front = pair.join(foot, 0.012).join(ring(0.958, 1.0), 0.010)
    w.layer(Tuck(front), edge=0.0065, wall=lambda r: 0.15 - 0.05 * r, draft=0.16)
    # the curved arms behind, with the boss that carries the bolts
    side = w.area(
        [(0.10, 0.02), (0.10, 0.15), (0.25, 0.158), (0.40, 0.165), (0.50, 0.176), (0.60, 0.196), (0.65, 0.213), (0.70, 0.243), (0.76, 0.289), (0.83, 0.348), (0.87, 0.385),
         (0.93, 0.30), (0.868, 0.273), (0.78, 0.203), (0.71, 0.155), (0.64, 0.118), (0.58, 0.100), (0.50, 0.080), (0.30, 0.055), (0.24, 0.02)],
        round=0.012, mirror=True,
    )
    t2 = w.turn + 36
    # (the rim's second step is one ring with the curved arms that land on it)
    boss = side.join(disc(0.262), 0.02).join(ring(0.905, 0.972), 0.014).cut(w.area([(0.235, -0.034), (0.235, 0.034), (0.5, 0.055), (0.5, -0.055)], round=0.008), 0.004)
    well = w.hole(0.211, 0, 0.056, turn=t2)
    arms = [(0.12, 0.150), (0.20, 0.155), (0.30, 0.135), (0.40, 0.100), (0.50, 0.074), (0.60, 0.053), (0.70, 0.039), (0.80, 0.033), (1.0, 0.030)]
    if w.deep:  # (the wide rear wheel: the same extra depth as the front pair gets)
        arms = [(r, d + w.deep * min(1.0, (1 - r) / 0.8) ** 1.2) for r, d in arms]
    w.layer(boss, bowl=arms, edge=0.010, wall=lambda r: 0.13 - 0.05 * r, draft=0.2, relief=[sink(well, 0.055, 0.006)])
    w.bolts(r=0.211, n=5, turn=t2, level=0.055, size=0.036, style="round")
    w.cap(r=0.128, height=0.010, dome=0.010)
    finish(w)

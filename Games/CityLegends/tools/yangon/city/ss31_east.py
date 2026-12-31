"""ss31_east.py (31 Dec 2026): Shwedagon's EAST gate: red-brown carved porch, steep tower with three golden tiers, two lions on the raised court, 13 steps down to the
market street. From photos of Sept 2014, June 2017 and 24 March 2018 (build/swarm31/shwedagon/real). Metres in the frame of ss31_geo. Called by shwedagon_stairs31.py"""
from ss31_yard import *  # noqa: F403
from ss31_body import small_tower, LOOK
LIONS = [(6.55, -5.7, 0, .70), (-6.55, -5.7, 0, .70)]
TIERS = [(3.7, 9.5, .48, 2.5), (2.65, 11.3, .42, 1.9), (2.0, 12.9, .38, 1.45), (1.65, 14.2, .34, 1.2), (1.4, 15.4, .30, 1.0)]
GOLDT = [(1.2, 16.5, .27, .85), (1.0, 17.45, .24, .72), (.88, 18.3, .22, .56)]
CD = -13.6; FOOT = (82.72 - 89.0) / 3; F = -2.6; PW = 9.7; W = 3.75


def build(k, p):
    f, c = p.f, LOOK["E"]; k.to("GAT"); gate(k, f, c); k.tint, k.mute = (1, 1, 1), None; court(k, p, f)


def gate(k, f, c):
    k.tint, k.mute = c["wood"], c["mute"]
    for sg in (1, -1):
        arm(k, f, sg, (.9, 6.45), (4.75, 4.4), -6.75, .52, -10.4, side_eave=.42, end=1.1); arm(k, f, sg, (0, 9.05), (2.95, 6.55), -6.3, .55, -11.4, side_eave=.40, end=1.1)
        for d in (-7.0, -9.9): pillar(k, f, sg * 2.75, d, 0, 5.2, .30, .2)
        for d in (-7.3, -9.9): lathe(k, f, sg * 4.1, d, [(.2, 0), (.2, 4.9)], 6, "pillar", wrap=.25)
        a, b = sorted((sg * 3.05, sg * 4.1)); front(k, f, a, b, -7.1, 3.1, 4.6, cut("lace", .5, .5 if sg > 0 else 0), cutout=True)
        x = f.turned(0, sg * 6.6, 0); archwall(k, x, -2.0, 1.8, -9.2, 0, 4.75, 0, 1.15, 2.3, 3.7, "wood", 1.4, .5, 3); front(k, x, -1.15, 1.15, -9.72, 0, 3.75, sw("dark")); trim(k, x, arch(1.15, 2.3, 3.7, 3), -9.12, .2)
        side(k, f, sg * 8.4, -21, -9.2, -.6, 4.7, row("wood", 11.8, 1.6), sg > 0); side(k, f, sg * 5.6, -21, -9.2, 0, 5.4, row("wood", 11.8, 1.6), sg < 0)
        for d in (-12.2, -15.2, -18.2): pillar(k, f, sg * 4.6, d, 0, 5.4, .24, .2, 6)
        gable(k, f.turned(1 if sg > 0 else 3, 0, CD), 1.7, 6.9, 1.5, 5.3, .34, 2.8)
        k.tint = c["roof"]; small_tower(k, f.turned(0, sg * 7.3, -10.3), 5.5, .62, n=2); k.tint = c["wood"]
    front(k, f, -2.45, 2.45, -7.05, 2.75, 4.95, cut("lace", 1), cutout=True)
    r = row("wood", 8, 1.2); k.face(f, [(-4.4, -7.0, 4.5), (4.4, -7.0, 4.5), (0, -7.0, 6.9)], (0, 1, 0), [r[0], r[1], (.5 * (r[0][0] + r[1][0]), r[2][1])])
    r = row("wood", 5, 1.2); k.face(f, [(-2.85, -6.6, 6.5), (2.85, -6.6, 6.5), (0, -6.6, 8.95)], (0, 1, 0), [r[0], r[1], (.5 * (r[0][0] + r[1][0]), r[2][1])])
    m = k.mute; k.mute = None; box(k, f, -2.9, 2.9, -6.98, -6.88, 4.86, 5.14, "bead", "fbt"); front(k, f, -1.0, 1.0, -6.55, 5.55, 6.45, row("scroll", 2.0, .9)); box(k, f, -1.1, 1.1, -6.62, -6.45, 6.45, 6.6, "bead", "fbt"); k.to("GAU"); front(k, f, -.72, .72, -6.48, 6.6, 8.3, cut("niche"), cutout=True); front(k, f, -.36, .36, -6.42, 6.6, 7.8, cut("anti"), cutout=True); front(k, f, -1.15, 1.15, -6.40, 4.75, 5.6, cut("anti"), cutout=True); k.to("GAT"); k.mute = m
    level(k, f, -5.6, 5.6, -21, -6.9, 5.35, row("plank", 11, 6), False); front(k, f, -5.6, 5.6, -9.15, 5.3, 6.4, row("wood", 11, 1.1))
    k.tint = c["roof"]; eave(k, f, -8.95, 8.95, -21.2, -8.8, 4.7, .42, (-3.4, 3.4, -20.9, -10.2), 6.7, "frl"); eave(k, f, -4.7, 4.7, -18.2, -9.6, 6.75, .42, (-2.4, 2.4, CD - 2.4, CD + 2.4), 9.52)
    post(k, f, 0, -6.4, 9.6, 1.8, .15); t = f.turned(0, 0, CD); tower(k, t, TIERS, "wood", 9); k.mute = None; k.tint = c["wood"]; k.to("GAU"); tower(k, t, GOLDT, "wood", 9); spire(k, t, 18.85, .55, 6.3)


def court(k, p, f):
    k.to("GAU"); n = 13; D1 = 1.5; ST = lambda L: row("stone", L, 3)
    level(k, f, -W, W, -21, F, 0, row("stone", 2 * W, 3)); [level(k, f, *sorted((s * W, s * PW)), -21, F, 0, row("stone", PW - W, 3)) for s in (1, -1)]; steps(k, f, W, W, F, D1, FOOT, n)
    for sg in (1, -1):
        e0, e1 = sorted((sg * W, sg * (W + .55))); m = sg * (W + .27); prism(k, f, (e0, e1), (FOOT - 1, .35, FOOT + .45), F + .3, D1 - .1, "white"); x = m + sg * .32
        k.face(f, [(x, D1 - .5, FOOT + .15), (x, F + .5, .0), (x, F + .5, .34), (x, D1 - .5, FOOT + .5)], (sg, 0, 0), row("wcarve", 4, .5)); y = sg * (W - .04)
        lathe(k, f, m, D1 - .05, [(.34, FOOT - .6), (.34, FOOT + .7), (.42, FOOT + .75), (.42, FOOT + .95), (0, FOOT + 1.3)], 8, "white"); stand(k, f, m, F + .1, FOOT - .8, .42, 1.05, True)
        a, b = sorted((sg * (W + .55), sg * PW)); front(k, f, a, b, F, FOOT - 1, .55, row("white", b - a, 3)); front(k, f, a, b, F - .3, 0, .55, row("white", b - a, .6), True); level(k, f, a, b, F - .3, F, .55, row("white", b - a, .5)); box(k, f, a, b, F, F + .09, -.35, -.05, "wcarve", "ftb"); front(k, f, a, b, F - .15, .53, 1.35, cut("merlon", (b - a) / 7), cutout=True)
        for q in (6.0, 7.9, PW - .2): stand(k, f, sg * q, F - .1, FOOT - .8, .30, .95, False)
        side(k, f, sg * PW, -21, F, -3.4, 1.2, row("white", 18.4, 3.4), sg > 0); side(k, f, sg * (PW - .28), -21, F - .3, 0, 1.2, row("white", 18, 1.4), sg < 0); a, b = sorted((sg * PW, sg * (PW - .28))); level(k, f, a, b, -21, F, 1.2, row("white", .3, .3))
        front(k, f, *sorted((sg * 8.4, sg * PW)), -20.98, -1, 1.2, row("white", 1.3, 2))
        # street level in front of the wall: stone floor, low wall and green fence against the bank beside the street
        level(k, f, *sorted((sg * W, sg * PW)), F, 1.5, FOOT + .10, ST(6)); fence(k, f, [(sg * 5.6, 1.45, FOOT + .1), (sg * 7.7, 1.45, FOOT + .1), (sg * PW, 1.45, FOOT + .1)], down=1.4, wall=.8, high=1.5); fence(k, f, [(sg * PW, F, FOOT + .1), (sg * PW, 1.45, FOOT + .1)], down=1.4, wall=.8, high=1.5, posts=False)
    for d0, d1, fl in ((-77.4, -70, 29.6 / 3), (-96, -90.4, 29.8 / 3)):      # stone floor on both sides of Arzani Street
        for i in range(6): a, b = -8.4 + i * 2.8, -5.6 + i * 2.8; da = -76.7 + (a + 14) * .06 if d1 == -70 else d0; db = -91.5 - (a + 14) * .035 if d0 == -96 else d1; level(k, f, a, b, da, db, fl - .02, row("stone", 2.8, 2)); front(k, f, a, b, da if d1 == -70 else db, fl - 1.4, fl - .02, row("stone", 2.8, 1.2), d1 == -70)
        for s in (1, -1): side(k, f, s * 8.4, -77.2 if d1 == -70 else d0, d1 if d1 == -70 else -91.6, fl - 1.4, fl - .02, row("stone", 6, 1.2), s > 0)


def zones(p):
    """the ground under it: e0, e1, d0, d1 (metres), height (studs), cut or set, how high the bank may start beside it"""
    y = p.y; return [(-10, 10, -21, F, y - 1.6, "cut", 2.4), (-10, 10, F, 1.7, y + FOOT * 3 - .9, "set", 1.6), (-9, 9, -77.5, -70, 117.4, "set", 1.0), (-9, 9, -96, -90.4, 117.6, "set", 1.0)]

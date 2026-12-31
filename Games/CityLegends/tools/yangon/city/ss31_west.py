"""ss31_west.py (31 Dec 2026): Shwedagon's WEST gate: cream front with a tall pointed arch and a golden flame gable, slanted side wings, two small shrines, broad pale steps,
green dragons on the cheeks, golden tower with two small ones, two very large lions on blue-grey plinths, forecourt. From photos of 2013, 2015 (three) and 2016. Called by shwedagon_stairs31.py"""
from ss31_yard import *  # noqa: F403
LIONS = [(14.6, -2.4, -.62, 1.26), (-14.6, -2.4, -.62, 1.26)]
G = (101.3 - 107.6) / 3; CREAM = (1.0, .93, .80); S1 = 5.0; C = 4.25; WE, WD = 7.7, -3.6; TOPC, TOPW = 11.0, 9.6
T3 = [(3.1, 14.6, .42, 2.3), (2.45, 16.4, .38, 1.8), (1.9, 18.0, .34, 1.35), (1.45, 19.4, .30, 1.0), (1.1, 20.6, .25, .74)]


def build(k, p): f = p.f; k.to("GAT"); face(k, f); body(k, f, p); foot(k, f); beasts(k, f); k.tint = (1, 1, 1)


def flames(k, f, A, d, h):
    """a crest of gold flames that stands on the line A"""
    L = sum(math.dist(a, b) for a, b in zip(A, A[1:])); u = 0; c = np.mean(np.array(A), 0); m = max(1, round(L / (h * 6.4) * 2)) / 2
    for i, (a, b) in enumerate(zip(A, A[1:])):
        q = math.dist(a, b); t = np.subtract(b, a) / q; n = np.array([-t[1], t[0]]); n = n if n @ (np.add(a, b) / 2 - c) > 0 else -n; r = cut("crest", m * q / L, u); u += m * q / L; z = d + .02 * (i % 2); k.face(f, [(a[0], z, a[1]), (b[0], z, b[1]), (b[0] + n[0] * h, z, b[1] + n[1] * h), (a[0] + n[0] * h, z, a[1] + n[1] * h)], (0, 1, 0), r, True)


def face(k, f):
    # middle bay: arch, golden frame, flame gable over it
    k.tint = CREAM; top = lambda e: TOPC + 5.4 * max(0, 1 - abs(e) / C) ** .85; A = archwall(k, f, -C, C, 0, 0, top, 0, 2.25, 5.4, 9.1, deep=1.6, n=6); trim(k, f, A, .10, .55, "scroll"); flames(k, f, [(x * 1.24, y + (.45 if abs(x) < 2.2 else 0)) for x, y in A], .16, .95)
    front(k, f, -1.0, 1.0, .22, 9.0, 11.6, cut("anti"), cutout=True)
    GL = [(-C - .3, TOPC - .1), (-C * .62, TOPC + 2.3), (-C * .3, TOPC + 3.9), (0, TOPC + 6.1), (C * .3, TOPC + 3.9), (C * .62, TOPC + 2.3), (C + .3, TOPC - .1)]; trim(k, f, GL, .14, .85, "scroll"); trim(k, f, GL, .22, .28, "bead"); flames(k, f, [(x * 1.07, y + .72) for x, y in GL], .10, 1.5); front(k, f, -.95, .95, .30, TOPC + 5.7, TOPC + 8.2, cut("anti"), cutout=True)
    for s in (1, -1):
        x = s * (C - .42); box(k, f, x - .42, x + .42, 0, .34, 1.35, TOPC, "plain", "flr", 3); box(k, f, x - .5, x + .5, 0, .42, 0, 1.35, "red", "flrt"); box(k, f, x - .56, x + .56, 0, .5, TOPC - .1, TOPC + .5, "band", "flrtb"); front(k, f, x - .9, x + .9, .56, TOPC - .1, TOPC + 2.5, cut("anti"), cutout=True)
        x = s * 2.62; box(k, f, x - .24, x + .24, 0, .2, 0, 5.5, "plain", "flr", 3); box(k, f, x - .34, x + .34, 0, .32, 5.4, 5.75, "bead", "flrtb")
        shrine(k, f.turned(0, s * 3.0, 1.15))
        # wing that leans back, with a smaller window and a dark door
        a, b = ((C, 0), (WE, WD)) if s > 0 else ((-WE, WD), (-C, 0)); g, q = line(f, a, b); k.tint = CREAM; m = q / 2; Q = archwall(k, g, 0, q, 0, 0, TOPW, m, .95, 5.0, 6.7, deep=.5, n=4); front(k, g, m - .95, m + .95, -.45, 3.4, 6.6, sw("green")); k.tint = (1, 1, 1); front(k, g, m - .95, m + .95, -.45, 0, 2.6, sw("dark")); box(k, g, m - 1.0, m + 1.0, -.45, .12, 2.6, 3.4, "scroll", "fbt")
        trim(k, g, Q, .08, .36, "scroll"); flames(k, g, [(m + (x - m) * 1.25, y + .3) for x, y in Q], .13, .75); front(k, g, m - .7, m + .7, .18, 6.9, 8.8, cut("anti"), cutout=True); box(k, g, -.1, q + .1, 0, .22, TOPW - .55, TOPW, "band", "fbt"); front(k, g, -.1, q + .1, .16, TOPW - .03, TOPW + .85, cut("crest", 1), cutout=True)
        for z in (.35, q - .3): box(k, g, z - .26, z + .26, 0, .24, 1.2, TOPW - .55, "plain", "flr", 3); box(k, g, z - .32, z + .32, 0, .3, 0, 1.2, "red", "flrt")
        # carved gold leaf that closes the front at its outer edge
        h = f.turned(1 if s > 0 else 3); k.tint = CREAM; side(k, f, s * WE, -18, WD, -3.2, TOPW - 1, row("white", 14.4, 6), s > 0); front(k, f, *sorted((s * WE, s * (WE + .9))), WD - .1, 0, TOPW, row("scroll", .9, .9)); front(k, f, *sorted((s * (WE + .05), s * (WE + 1.9))), WD - .05, TOPW - 2.2, TOPW + .8, cut("anti"), cutout=True)
        for z in (-7.0, -10.8, -14.6): x = s * z if s < 0 else -z; w = f.turned(1 if s > 0 else 3); e = -z * s; front(k, w, *sorted((e - .75, e + .75)), WE + .05, 2.2, 5.4, sw("dark")); trim(k, w, [(e + a_, b_) for a_, b_ in arch(.75, 4.3, 5.5, 3)], WE + .09, .3, "scroll")


def body(k, f, p):
    """behind the front: hall with green roofs, golden tower, two small towers"""
    k.tint = CREAM; box(k, f, -C - .2, C + .2, -9.5, -.12, TOPW - 1, 12.6, "white", "lrk", 5); h = p.secs[0][0][3] + 4.3; W = p.WALL
    for s in (1, -1): a, b = sorted((s * (W - .3), s * WE)); front(k, f, a, b, -17.55, 0, 8.5, row("white", 2, 6)); front(k, f, *sorted((s * W, s * WE)), -18, -.8, TOPW - 1, row("white", 2, 6), True)
    front(k, f, -W + .3, W - .3, -17.55, h - .1, 8.5, row("white", 12, 3)); front(k, f, -W, W, -18, h + 1.6, TOPW - 1, row("white", 12, 3), True)
    k.tint = (.9, 1.08, 1.0); eave(k, f, -WE - .7, WE + .7, -18.6, WD - .15, TOPW - 1.05, .42, (-3.0, 3.0, -16.5, -6.0), 11.7, "rkl"); eave(k, f, -C - .7, C + .7, -9.9, -.55, 12.4, .42, (-2.1, 2.1, -8.0, -2.6), 13.6, "rkl"); k.tint = CREAM
    t = f.turned(0, 0, -5.4); tower(k, t, T3, "white", 0); spire(k, t, 21.4, .68, 6.6); box(k, t, -2.3, 2.3, -2.3, 2.3, 12.4, 14.62, "white", "flrk", 5)
    for s in (1, -1):
        v = f.turned(0, s * 6.15, -5.6, 1.5); box(k, v, -1.35, 1.35, -1.35, 1.35, TOPW - 2.5, 11.0, "white", "flrk", 4); [front(k, v.turned(i), -.7, .7, 1.4, 9.2, 10.6, sw("dark")) for i in range(4)]; tower(k, v, [(1.75, 11.0, .32, 1.15), (1.3, 12.2, .28, .85), (.95, 13.2, .24, .6)], "white", 0); spire(k, v, 13.9, .5, 3.6, n=6)
        for d in (-5, -9, -13, -17): pillar(k, f, s * 3.6, d, 0, 8.4, .30, .15, 6)
        side(k, f, s * (WE - .3), -18, -3.9, 0, 8.6, row("white", 14, 6), s < 0)
    k.tint = (1, 1, 1); level(k, f, -WE, WE, -18, -.2, 8.5, row("plank", 15, 8), False); level(k, f, -WE, WE, -18, .02, 0, row("stone", 15, 3)); front(k, f, -2.25, 2.25, -4.0, 5.2, 8.5, row("wood", 4.5, 1)); box(k, f, -2.4, 2.4, -4.05, -3.9, 4.9, 5.2, "band", "fb")


def shrine(k, f):
    """small golden shrine with a niche, beside the great arch"""
    box(k, f, -.72, .72, -1.0, .4, 0, .95, "band", "flrt", .5); box(k, f, -.5, .5, -1.0, .1, .95, 2.9, "plain", "flr", 2); front(k, f, -.34, .34, .13, 1.0, 2.5, sw("maroon")); front(k, f, -.62, .62, .2, .95, 3.0, cut("niche"), cutout=True); eave(k, f, -.72, .72, -1.0, .34, 2.9, .18, (-.3, .3, -.7, 0), 3.5, "frl", horn=0, skin="plain"); front(k, f, -.6, .6, .38, 3.05, 4.3, cut("anti"), cutout=True)


def foot(k, f):
    k.tint = (1.1, 1.06, 1.0); level(k, f, -9, 9, .02, .5, 0, row("stone", 18, .6)); steps(k, f, 7.4, 8.9, .5, S1, G, 13)
    k.tint = (.52, .52, .54); pave(k, f, "W", -20.5, 20.5, lambda e: (S1 - .02 if abs(e) < 9.7 else -7.6 if abs(e) > 10 else 1.0, G), "stone"); k.tint = CREAM
    for s in (1, -1):
        # cheek: plinth in red, cream wall with gold scroll, green dragon on it, its tail at the gate
        P = [(s * WE, WD - .2), (s * 8.9, S1 + .1)]; o = [(s * 9.7, WD - .2), (s * 9.7, S1 + .1)]; T0, T1 = 1.5, G + 1.5
        for q, r, tt in ((o, s, 1), (P, -s, 0)): k.face(f, [(q[1][0], q[1][1], G - .8), (q[0][0], q[0][1], G - .8), (q[0][0], q[0][1], T0), (q[1][0], q[1][1], T1)], (r, 0, 0), row("white", 8, 4))
        k.face(f, [(P[1][0], P[1][1], G - .8), (o[1][0], o[1][1], G - .8), (o[1][0], o[1][1], T1), (P[1][0], P[1][1], T1)], (0, 1, 0), row("white", 1, 3)); k.face(f, [(*P[0], T0), (*o[0], T0), (*o[1], T1), (*P[1], T1)], (0, .3, 1), row("white", 8, 2)); x = s * 9.76
        k.face(f, [(x, S1 - .4, G + .75), (x, WD + .4, .35), (x, WD + .4, 1.3), (x, S1 - .4, G + 1.4)], (s, 0, 0), row("scroll", 7, .9)); box(k, f, *sorted((s * 8.85, s * 9.85)), S1 - 1.4, S1 + .2, G - .8, G + .62, "red", "flrt")
        k.tint = (.8, 1.25, 1.1); m = 9.3; B = [(s * 8.6, WD + .2, 3.0), (s * 8.8, WD + 1.5, 2.0), (s * 9.0, -.6, 1.35), (s * 9.15, 1.0, .72), (s * 9.25, 2.4, .1), (s * 9.3, 3.7, -.15), (s * 9.3, 4.6, .65), (s * 9.3, 4.9, 1.6)]; tube(k, f, B, [.05, .2, .34, .42, .44, .4, .33, .26], "roof"); k.tint = CREAM
        z = f.turned(1 if s > 0 else 3); e = (lambda d: -d * s); a, b = sorted((e(4.3), e(5.8))); front(k, z, a, b, 9.3, .9, 3.3, cut("anti"), cutout=True); front(k, f, s * 9.3 - .55, s * 9.3 + .55, 5.0, 1.1, 2.9, cut("anti"), cutout=True)
    k.tint = (1, 1, 1)


def beasts(k, f):
    """blue-grey plinths under the lions, a yellow scalloped edge, a brass plate"""
    for s in (1, -1):
        x = s * 14.6; e0, e1, d0, d1 = x - 4.3, x + 4.3, -7.8, 2.35; k.tint = (.42, .46, .52); box(k, f, e0, e1, d0, d1, G - 1.0, -.66, "white", "flrkt", 3); k.tint = (1, 1, 1); box(k, f, e0 - .07, e1 + .07, d0 - .07, d1 + .07, -1.02, -.70, "bead", "flrkb"); front(k, f, x - .55, x + .55, d1 + .05, G + .25, G + 1.0, row("plain", 1.1, .8))


def zones(p):
    y = p.y; o = [(-WE - .6, WE + .6, -18, .5, y - 1.6, "cut", 1.5), (-9.9, 9.9, WD, S1, 101.3 - 1.2, "cut", 1.2)]
    for e in range(-21, 21): de, ye = edge("W", e + .5); a = S1 if abs(e + .5) < 9.7 else -8.0; o.append((e, e + 1, a, de, min(101.3, y + ye * 3) - 1.1, "set", 1.0))
    return o

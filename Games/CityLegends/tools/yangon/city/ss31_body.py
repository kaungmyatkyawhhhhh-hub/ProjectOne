"""ss31_body.py (31 Dec 2026): the covered stairs behind the west, north and east gates: steps, outer walls that go down INTO the ground, stepped roofs, lamps that come
closer together on the way up. The same pieces as the south stair (sg30_stair.py), with their own widths. Called by shwedagon_stairs31.py"""
import os
import numpy as np
from holy_kit30 import *  # noqa: F403
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
_L = np.load(ROOT + "/build/swarm31/shwedagon/work/live27.npz"); LH, LX, LZ = _L["H"], float(_L["x0"]), float(_L["z0"])
LOOK = dict(E=dict(wall=(.93, .90, .84), wood=(.95, .78, .70), roof=(1.0, .80, .86), mute=(.64, .40, .32)), N=dict(wall=(1, .97, .90), wood=(1, .9, .85), roof=(.92, 1.02, .95), mute=None), W=dict(wall=(1, .93, .80), wood=(1, .95, .85), roof=(.90, 1.08, 1.0), mute=None))
ground = lambda x, z: float(LH[int((x - LX) // 4), int((z - LZ) // 4)])


def foot(p, e, a, b, fl):
    """how deep the outer wall must go (metres): under the ground and under the floor"""
    g = min((ground(*p.xz(e + o, d)) - p.y) / 3 for d in np.linspace(a, b, 7) for o in (-1.2, 0, 1.2)); return max(min(g - .5, fl - 2.0), fl - 7.0)


def build(k, p):
    k.to("COR"); f, c, IN = p.f, LOOK[p.k], p.IN; y0 = None
    for a, b, l in p.steps:
        a = max(a, -p.start)
        if y0 is not None and l - y0 > .01: front(k, f, -IN, IN, -a, y0, l, row("stone", 2 * IN, .5))
        level(k, f, -IN, IN, -b, -a, l, row("stone", 2 * IN, 1.0)); y0 = l
    for r, run in enumerate(p.secs):
        for i, s in enumerate(run): roof(k, p, c, *s, first=i == 0, last=i == len(run) - 1)
    lamps(k, p); k.tint, k.mute = (1, 1, 1), None


def roof(k, p, c, d1, d0, low, top, first, last):
    """one length of the stair, d1 nearer the road; its roof is level and sits on the height of its upper end"""
    f, IN, WALL = p.f, p.IN, p.WALL; y = top + 4.3; L = d1 - d0; mi = IN - .1; h2 = 2.6 * IN / 6.4; eo = WALL + .6; n = max(2, round(L / 6)); dd = np.linspace(d1, d0, n + 1)
    if not first:                                   # wall between the roof below and this one
        yp = low + 4.3; k.tint = c["wood"]; front(k, f, -mi, mi, d1 - .02, yp + 1.9, y + .02, row("wood", 2 * mi, 1))
        for sg in (1, -1): a, b = sorted((sg * mi, sg * WALL)); front(k, f, a, b, d1 - .02, yp - .1, y + .02, row("wood", WALL - mi, 1))
    for sg in (1, -1):
        k.tint = c["wall"]
        for a, b in zip(dd, dd[1:]): z = foot(p, sg * WALL, b, a, p.floor(a - .1)); side(k, f, sg * WALL, b, a, z, y + .1, row("white", a - b, 6.0), sg > 0)
        k.tint = c["wood"]; side(k, f, sg * (WALL - .18), d0, d1, low, y + .1, row("wood", L, 2.4), sg < 0)
        k.tint = c["wall"]; side(k, f, sg * (WALL + .05), d0, d1, y - .75, y - .2, row("wcarve", L, .55), sg > 0)
        for a, b in zip(dd, dd[1:]):                   # floors beside the walk; pillars; windows
            k.tint = (1, 1, 1); h = p.floor(b + .1) + .12; lo = p.floor(a - .1) - .05; m = (a + b) / 2; e0, e1 = sorted((sg * IN, sg * (WALL - .18))); W = WALL - IN; level(k, f, e0, e1, b, a, h, row("stone", W, 1)); side(k, f, sg * IN, b, a, lo, h, row("stone", a - b, .5), sg < 0); front(k, f, e0, e1, a, lo - .8, h, row("stone", W, .5))
            lathe(k, f, sg * IN, a - .6, [(.24, lo - .1), (.24, lo + 1.1)], 4, "red", .785); lathe(k, f, sg * IN, a - .6, [(.24, lo + 1.1), (.24, y)], 4, "pillar", .785, wrap=.2)
            w = 1.05; side(k, f, sg * (WALL + .04), m - w - .12, m + w + .12, h + .85, h + 2.95, sw("cream"), sg > 0); side(k, f, sg * (WALL + .08), m - w, m - .05, h + .95, h + 2.85, sw("dark"), sg > 0); side(k, f, sg * (WALL + .08), m + .05, m + w, h + .95, h + 2.85, sw("dark"), sg > 0)
        for e, h, ei, hi in ((eo, y, mi, y + 1.7), (IN + .2, y + 2.0, 0, y + 2 + h2)):      # two leaning roofs, the upper one over the walk
            A = (sg * e, d1, h + .3); D = (sg * e, d0, h + .3); C = (sg * ei, d0, hi); Z = (sg * ei, d1, hi); k.tint = c["roof"]; slope(k, f, A, D, C, Z, (sg, 0, 1.5)); k.mute = c["mute"]; side(k, f, sg * e, d0, d1, h, h + .36, row("band", L, .36), sg > 0); k.mute = None; m = max(1, round(L / 3.4 * 2)) / 2
            k.face(f, [(sg * (e - .04), d1, h + .33), (sg * (e - .04), d0, h + .33), (sg * (e - .04), d0, h + .88), (sg * (e - .04), d1, h + .88)], (sg, 0, 0), cut("crest", m, .25), True)
            k.tint = c["wood"]; k.face(f, [(sg * e, d1, h), (sg * e, d0, h), (sg * max(0, ei - .02), d0, h), (sg * max(0, ei - .02), d1, h)], (0, 0, -1), row("plank", L, 4.0))
        side(k, f, sg * (mi + .04), d0, d1, y + 1.4, y + 2.02, row("wood", L, .7), sg > 0); side(k, f, sg * (mi - .02), d0, d1, y - .01, y + 2.02, row("wood", L, 2.0), sg < 0)
        k.mute = c["mute"]; arm(k, f, sg, (0, y + 1.95 + h2), (IN + .35, y + 2.0), d1 + .35, .42, d1 - .3, .9, 1.0, skin=False, end_post=False); arm(k, f, sg, (mi - .1, y + 1.9), (eo + .15, y + .05), d1 + .30, .40, d1 - .3, .9, 1.1, skin=False, end_post=False); k.mute = None
        k.tint = c["wood"]; r = row("wood", WALL - mi, 1); k.face(f, [(sg * mi, d1, y), (sg * eo, d1, y), (sg * mi, d1, y + 1.7)], (0, 1, 0), [r[0], r[1], r[3]])
        if last: k.face(f, [(sg * mi, d0, y), (sg * eo, d0, y), (sg * mi, d0, y + 1.7)], (0, -1, 0), [r[0], r[1], r[3]])
        if first or last:
            for d, back in (((d1, False),) if first else ()) + (((d0, True),) if last else ()): a, b = sorted((sg * IN, sg * WALL)); fl = p.floor(d - .1 if not back else d + .1); front(k, f, a, b, d + (.02 if not back else -.02), fl - 1.2, y + .05, row("white", WALL - IN, 4), back)
    r = row("wood", 2 * IN, 1); P = [(-IN - .1, y + 2.0), (IN + .1, y + 2.0), (0, y + 1.9 + h2)]; T = [r[0], r[1], ((r[0][0] + r[1][0]) / 2, r[3][1])]; k.tint = c["wood"]
    k.face(f, [(e, d1, h) for e, h in P], (0, 1, 0), T); k.mute = c["mute"]; front(k, f, -mi, mi, d1, y, y + 1.99, row("scroll", 2 * mi, 2.0)); k.mute = None
    if last: k.face(f, [(e, d0, h) for e, h in P], (0, -1, 0), T); front(k, f, -mi, mi, d0, y, y + 1.99, row("wood", 2 * mi, 1.0), True)
    if not first: post(k, f, 0, d1 + .2, y + 2.3 + h2, 1.5, .14)
    k.tint = (1, 1, 1)


def lamps(k, p):
    """gold lamps under the ceiling: 14 m apart at the bottom, 5 m at the top"""
    for run in p.secs:
        for d1, d0, low, top in run:
            q = (-d1) / p.L; n = max(1, round((d1 - d0) / (14 - 9 * q)))
            for i in range(n): d = d1 + (d0 - d1) * (i + .5) / n; y = top + 4.3; lathe(k, p.f, 0, d, [(0, y - 1.15), (.34, y - .85), (.26, y - .45), (.03, y - .3), (.02, y - .01)], 4, "plain", .785)


def small_tower(k, f, y, s, sheet="wood", n=3):
    """a small stepped tower on a roof ridge"""
    t = f.turned(0, 0, 0, y, s); T = [(1.9, .0, .26, 1.25), (1.4, 1.35, .22, .95), (1.05, 2.5, .2, .7), (.78, 3.5, .17, .5)][:n]
    end = [2.5, 3.5, 4.2][n - 2]
    for (w, h, th, nk), nx in zip(T, T[1:] + [(0, end, 0, 0)]):
        eave(k, t, -w, w, -w, w, h, th, (-nk, nk, -nk, nk), h + th + .55 * (nx[1] - h - th), finials=False, horn=0)
        for i in range(4): u = t.turned(i); front(k, u, -nk, nk, nk, h - .5 if h == 0 else h + th + .5 * (nx[1] - h - th), nx[1] + .02, row(sheet, 2 * nk, 1)); g = w * .42; k.face(u, [(-g, w + .06, h + th * .4), (g, w + .06, h + th * .4), (g, w + .06, h + th * .4 + g * 1.7), (-g, w + .06, h + th * .4 + g * 1.7)], (0, 1, 0), cut("anti"), True)
    spire(k, t, end - .2, .46, 4.0, n=5)

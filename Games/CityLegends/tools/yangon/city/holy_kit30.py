"""holy_kit30.py (31 Dec 2026): carved Burmese roofs as building blocks, for every holy place (Shwedagon's gate first; Botataung, Kaba Aye,
Ngahtatgyi next). METRES in a Frame: e = to the right for somebody who looks at the front, d = out of the front, y = up.
    k = Kit(); f = Frame((33314.9, 110.1, 38058.8), out=(.2656, .9641))      world studs of the frame's zero, where its front looks
    eave(k, f, ...)  arm(k, f, ...)  tower(k, f, TIERS)  spire(k, f, ...)     pictures: main.png / cut.png (tex_main.py, tex_cut.py)
The lion is in holy_lion30.py. A mesh is named by the caller: k.to("GAT") sends stone, wood and roofs to GAT, gold and red-gold to GATG,
see-through cards to GATC. Roblox ignores corner colours (baked shadow) under a SurfaceAppearance: GAT gets a TextureID, GATG and GATC a SurfaceAppearance."""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from holy_kit30_base import *  # noqa: E402,F403


def eave(k, f, e0, e1, d0, d1, y, th, top, yi, sides="frkl", crest=1.0, horn=1.0, under="wood", finials=True, skin="roof"):
    """hipped roof: gold band round the edge (e0..e1, d0..d1) at y, crest of flames on it, green sheet up to `top` (e0, e1, d0, d1) at yi"""
    E = [(e0, d1), (e1, d1), (e1, d0), (e0, d0)]; I = [(top[0], top[3]), (top[1], top[3]), (top[1], top[2]), (top[0], top[2])]; NN = [(0, 1), (1, 0), (0, -1), (-1, 0)]
    for i, s in enumerate("frkl"):
        a, b, p, q = E[i], E[(i + 1) % 4], I[(i + 1) % 4], I[i]; n = NN[i]; L = math.dist(a, b); In = lambda z, g=.05: (z[0] - n[0] * g, z[1] - n[1] * g)
        slope(k, f, (*a, y + th), (*b, y + th), (*p, yi), (*q, yi), (*n, 1.2), skin)
        if s not in sides: continue
        k.face(f, [(*a, y), (*b, y), (*b, y + th), (*a, y + th)], (*n, 0), row("band", L, th))
        if crest:
            h = th * 1.45 * crest; m = max(1, round(L / (h * 6.4) * 2)) / 2; u = -.25 if (m * 2) % 2 == 0 else 0; P = [In(a), In(b)]
            k.face(f, [(*P[0], y + th - .04), (*P[1], y + th - .04), (*P[1], y + th + h), (*P[0], y + th + h)], (*n, 0), cut("crest", m, u + .25), True)
        if horn:
            w, h = th * 2.5 * horn, th * 3.0 * horn; t = np.subtract(b, a) / L
            for c, g in ((a, 1), (b, -1)):
                o = np.array(c) + np.array(n) * .03 - t * g * .04; z = o + t * g * w; k.face(f, [(*o, y + th * .25), (*z, y + th * .25), (*z, y + th * .25 + h), (*o, y + th * .25 + h)], (*n, 0), cut("horn"), True)
    if horn and finials:
        for c, g in zip(E, ((1, -1), (-1, -1), (-1, 1), (1, 1))): post(k, f, c[0] + g[0] * .06, c[1] + g[1] * .06, y + th * .6, th * 3.9 * horn, th * .30 * horn)
    level(k, f, e0, e1, d0, d1, y, row(under, (e1 - e0), 1.0) if under in ROWS else sw(under), False)


def arm(k, f, sg, a, b, d, th, back, pick=1.0, end=1.0, under="plank", skin=True, side_eave=0.0, end_post=True):
    """one leaning gable board on the side sg (1 right, -1 left): from a (e, y, high end) down to b (low end), front at d, roof running back to `back`"""
    (ea, ya), (eb, yb) = a, b; ea, eb = ea * sg, eb * sg; L = math.dist(a, b); D = d - .22; t = np.array([eb - ea, yb - ya]) / L; n = np.array([-t[1], t[0]]) * (1 if sg > 0 else -1)      # n = up out of the roof
    P = lambda q, h: (ea + (eb - ea) * q + n[0] * h, d, ya + (yb - ya) * q + n[1] * h); B = lambda p, z: (p[0], z, p[2]); lo0, lo1, hi0, hi1 = P(0, 0), P(1, 0), P(0, th), P(1, th)
    k.face(f, [lo0, lo1, hi1, hi0], (0, 1, 0), row("band", L, th))
    k.face(f, [hi0, hi1, B(hi1, D), B(hi0, D)], (n[0], 0, n[1]), row("bead", L, .22)); k.face(f, [lo0, lo1, B(lo1, D), B(lo0, D)], (-n[0], 0, -n[1]), row("bead", L, .22)); k.face(f, [lo1, hi1, B(hi1, D), B(lo1, D)], (sg, 0, -.2), row("plain", th, .3))
    k.face(f, [lo0, hi0, B(hi0, back if skin else D), B(lo0, back if skin else D)], (-sg, 0, 0), row("plain", th, .3))
    if pick:
        h = th * 1.05 * pick; z = d - .10 - (.03 if sg < 0 else 0); q = [B(P(0, th - .03), z), B(P(1, th - .03), z), B(P(1, th + h), z), B(P(0, th + h), z)]; k.face(f, q, (0, 1, 0), cut("picket", max(.25, L / (h * 9.1))), True)
    if end:
        w = th * 2.2 * end; h = th * 2.0 * end; c = P(1, -th * .1); z = d + .05; e2 = np.array([t[0], t[1]]); q = [(c[0] - e2[0] * w * .75, z, c[2] - e2[1] * w * .75), (c[0] + e2[0] * w * .25, z, c[2] + e2[1] * w * .25)]
        k.face(f, q + [(q[1][0] + n[0] * h, z, q[1][2] + n[1] * h), (q[0][0] + n[0] * h, z, q[0][2] + n[1] * h)], (0, 1, 0), cut("end"), True)
        if end_post: post(k, f, eb - sg * .05, d - .1, yb + th * .8, th * 2.9 * end, th * .22)
    if skin:
        o = n * (th - .08); A = (eb + o[0], D, yb + o[1]); C = (ea + o[0], D, ya + o[1]); slope(k, f, A, (A[0], back, A[2]), (C[0], back, C[2]), C, (n[0], 0, n[1]))
        u = n * .02; A = (eb + u[0], D, yb + u[1]); C = (ea + u[0], D, ya + u[1]); k.face(f, [A, (A[0], back, A[2]), (C[0], back, C[2]), C], (-n[0], 0, -n[1]), row(under, D - back, 1.4))
    if side_eave:                                   # the gold edge that runs back along the low side, with its crest
        h = side_eave; e = eb + sg * .04; y0 = yb + .03; W = D - back; side(k, f, e, back, D, y0, y0 + h, row("band", W, h), sg > 0); c = h * 1.45; m = max(1, round(W / (c * 6.4) * 2)) / 2
        k.face(f, [(e - sg * .05, D, y0 + h - .04), (e - sg * .05, back, y0 + h - .04), (e - sg * .05, back, y0 + h + c), (e - sg * .05, D, y0 + h + c)], (sg, 0, 0), cut("crest", m, .25), True)


def gable(k, f, hw, y, h, d, th, back, panel="wood", pick=1.0, end=1.0, top=1.0):
    """a small gable that looks out of the front: half width hw at height y, h high"""
    front_y = d - .24; k.face(f, [(-hw, front_y, y), (hw, front_y, y), (0, front_y, y + h)], (0, 1, 0), [row(panel, 2 * hw, 1)[0], row(panel, 2 * hw, 1)[1], (row(panel, hw, 1)[1][0], row(panel, 1, 1)[2][1])])
    for sg in (1, -1): arm(k, f, sg, (0, y + h), (hw, y), d, th, back, pick, end, end_post=False)
    if top: post(k, f, 0, d - .1, y + h + th * .7, th * 3.6 * top, th * .32)


def tower(k, f, T, neck="wood", gold=1):
    """stepped tiers, smaller and smaller, from tier number `gold` on the walls between are carved gold. T = [(half width of the eave, y of its under edge, band height, half width of the neck above)], from the bottom.
    On every side of every tier: carved band, flame crest, corner flames, a small gable with a leaf before it."""
    S4 = [f.turned(i) for i in range(4)]
    for i, (w, y, th, nk) in enumerate(T):
        yn = T[i + 1][1] if i + 1 < len(T) else y + th * 2.4; rise = min(yn - y - th, (w - nk) * .75); yi = y + th + rise * .95
        eave(k, f, -w, w, -w, w, y, th, (-nk, nk, -nk, nk), yi, horn=1.0 if i else 1.1)
        for s in S4:
            if yn - yi > .02: front(k, s, -nk, nk, nk, yi - .02, yn + .02, row(neck, 2 * nk, 1.0) if i < gold else row("scroll", 2 * nk, yn - yi + .04))
            g = w * .34; hg = min(yn - y - th * .4, th * 3.3)
            if i < 3:
                for sg in (1, -1): arm(k, s, sg, (0, y + th * .5 + hg), (g * 1.25, y + th * .75), w + .10, th * .62, nk, .8, .9, skin=i < 2, end_post=False)
                k.face(s, [(-g * 1.1, w + .02, y + th * .8), (g * 1.1, w + .02, y + th * .8), (0, w + .02, y + th * .5 + hg)], (0, 1, 0), [sw("maroon")[0], sw("maroon")[1], sw("maroon")[2]])
                post(k, s, 0, w + .06, y + th * .5 + hg, th * 2.3, th * .26)
            else: post(k, s, 0, w + .06, y + th * .6, th * 3.1, th * .30)
            a = g * 1.2; q = min(a * 1.7, (yn - y) * 1.05); k.face(s, [(-a, w + .20, y + th * .5), (a, w + .20, y + th * .5), (a, w + .20, y + th * .5 + q), (-a, w + .20, y + th * .5 + q)], (0, 1, 0), cut("anti"), True)


def spire(k, f, y, w, h, hti=True, n=8):
    """what stands on the last tier: small roof, square waisted shaft, umbrella crown, rod. w = half width at the foot, h = height to the tip"""
    q = math.pi / 4; R = 1.414
    lathe(k, f, 0, 0, [(0, y - .02), (w * R, y), (w * R, y + h * .02), (w * .62 * R, y + h * .055), (w * .62 * R, y + h * .09), (w * .80 * R, y + h * .10), (w * .46 * R, y + h * .13)], 4, "plain", q)
    lathe(k, f, 0, 0, [(w * .46 * R, y + h * .13), (w * .50 * R, y + h * .22), (w * .24 * R, y + h * .46)], 4, "plain", q)
    lathe(k, f, 0, 0, [(w * .24, y + h * .45), (w * .52, y + h * .475), (w * .50, y + h * .50), (w * .34, y + h * .52), (w * .42, y + h * .55), (w * .26, y + h * .60), (w * .12, y + h * .68), (w * .06, y + h * .74)], n, "rust" if hti else "plain")
    lathe(k, f, 0, 0, [(.035, y + h * .73), (.028, y + h * .985), (0, y + h)], 3, "rust" if hti else "plain")
    for t in (.80, .87, .93): lathe(k, f, 0, 0, [(.0, y + h * (t - .012)), (w * .12, y + h * t), (.0, y + h * (t + .012))], 4, "rust" if hti else "plain")


def pillar(k, f, e, d, y0, y1, r=.27, red=.22, n=8):
    """red and gold hall pillar: plain red foot, gold net above, two gold rings"""
    a = y0 + (y1 - y0) * red; lathe(k, f, e, d, [(r, y0 - .15), (r, a)], n, "red"); rr = row("pillar", 1, 1); m = max(1, round((y1 - a) / (r * 5))); st = (y1 - a) / m
    for i in range(m): lathe(k, f, e, d, [(r, a + st * i), (r, a + st * (i + 1))], n, "pillar", wrap=.1875 * round(r / .27 + .3))
    for z in (a, y1 - .22): lathe(k, f, e, d, [(r + .05, z), (r + .05, z + .2)], n, "bead", wrap=.5)

"""station30_cut.py: the see-through picture of the station (balustrades, gold crests, leaves) and the call that paints all pictures"""
import math, numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt
from station30_tex import *


def gold_shape(s, P, w=0, c=GOLD): s.poly(P, c)


def cuts(s):
    W, D, H = (184, 183, 176, 255), (120, 88, 36, 255), (*GOLD, 255); L = (206, 172, 88, 255)
    s.cell("bal").rect(0, 0, 1, .09, W); s.rect(0, .90, 1, 1, W); s.rect(0, .18, 1, .23, W); s.rect(0, .78, 1, .83, W)            # pierced concrete: long six-sided rings side by side
    for i in range(17):
        x = (i + .5) / 17; s.line([(x, .20), (x - .024, .34), (x - .024, .66), (x, .80), (x + .024, .66), (x + .024, .34), (x, .20)], W, 3.4); s.rect(x + .0275, .1, x + .0315, .9, W)
    def flame(cx, base, w, h, c=H):
        P = [(cx - w * .5, base), (cx - w * .46, base - h * .22), (cx - w * .60, base - h * .40), (cx - w * .28, base - h * .40), (cx - w * .34, base - h * .62), (cx - w * .10, base - h * .62), (cx, base - h)]; P += [(2 * cx - x, y) for x, y in P[::-1]]
        s.poly(P, c); s.poly([(cx, base - h * .8), (cx - w * .16, base - h * .30), (cx, base - h * .10), (cx + w * .16, base - h * .30)], D); s.poly([(cx, base - h * .62), (cx - w * .07, base - h * .32), (cx, base - h * .18), (cx + w * .07, base - h * .32)], L)
    s.cell("crest").rect(0, .78, 1, 1, H); s.rect(0, .84, 1, .90, D); [flame((i + .5) / 8, .80, .115, .78 if i % 2 else .60) for i in range(8)]; [flame(i / 8, .80, .06, .34, D) for i in range(1, 8)]
    s.cell("flame"); flame(.5, 1, .82, .98); s.cell("knob"); s.ell(.5, .62, .36, .34, H); s.poly([(.2, .5), (.5, .02), (.8, .5)], H); [s.line([(.5, .2), (.5 + k * .2, .5), (.5 + k * .24, .82)], D, 4) for k in (-1, 0, 1)]
    s.cell("horn"); P = [(0, 1), (0, .72), (.30, .70), (.52, .56), (.62, .34), (.60, .10), (.72, .24), (.88, .04), (.88, .30), (1, .40), (.88, .52), (.86, .72), (.70, .90), (.44, 1)]; s.poly(P, H); s.line([(.05, .86), (.42, .84), (.68, .62), (.76, .34)], D, 6)
    s.cell("rail"); G_ = (74, 80, 80, 255); s.rect(0, 0, 1, .06, G_); s.rect(0, .9, 1, .96, G_); [s.rect(i / 20, 0, i / 20 + .012, 1, G_) for i in range(20)]; s.rect(.985, 0, 1, 1, G_)
    s.cell("grid"); Rr, w = (166, 46, 42, 255), (186, 186, 180, 255); [s.rect(i / 14, .1, i / 14 + .010, .66, w) for i in range(15)]; [s.rect(0, .1 + .11 * j, 1, .118 + .11 * j, w) for j in range(6)]; s.rect(0, .06, 1, .12, Rr); s.rect(0, .62, 1, .68, Rr); [(s.rect(x, .06, x + .02, 1, Rr), s.rect(x - .05, .96, x + .07, 1, Rr)) for x in (.06, .9)]
    s.cell("lamp"); s.rect(.46, 0, .54, .3, D); s.poly([(.2, .3), (.8, .3), (.7, .9), (.3, .9)], (196, 186, 150, 255)); [s.line([(x, .3), (.5 + (x - .5) * .66, .9)], D, 4) for x in (.2, .4, .6, .8)]; s.rect(.16, .26, .84, .32, D); s.rect(.36, .9, .64, .97, D)


def green(s):
    r = s.r
    def leaf(x, y, a, l, c, ar, w=.26): u, v = math.cos(a) * l, math.sin(a) * l; s.poly([(x, y), (x + u * .5 - v * w, y + (v * .5 + u * w) * ar), (x + u, y + v * ar), (x + u * .5 + v * w, y + (v * .5 - u * w) * ar)], (*c, 255))
    for n, lo, hi in (("leaf", 60, 104), ("leafB", 42, 78)):
        s.cell(n)
        for i in range(1000):                                      # a full clump, light on top, ragged edge
            a, d = r.random() * 6.283, r.random() ** .55 * .41; x, y = .5 + d * math.cos(a), .5 + d * math.sin(a); g = lo + (hi - lo) * (r.random() * .55 + .45 * (1 - y)); leaf(x, y, r.random() * 6.283, r.uniform(.045, .075), (int(g * .72), int(g), int(g * .42)), 1)
    s.cell("frond"); [leaf(.02 + .96 * i / 44, .5 + .12 * (i / 44) ** 2, (1 if i % 2 else -1) * (1.25 - .9 * i / 44), .24 * math.sin(math.pi * (.12 + .86 * i / 44)), (52 + i % 20, 82 + i % 23, 34), 2.3, .07) for i in range(44)]; s.line([(0, .5), (1, .62)], (96, 104, 56, 255), 4)
    s.cell("tuft")
    for i in range(420): x = r.random(); h = r.uniform(.35, .95); g = r.uniform(50, 96); s.poly([(x - .012, 1), (x + r.uniform(-.07, .07), 1 - h), (x + .012, 1)], (int(g * .75), int(g), int(g * .4), 255)); 
    s.cell("flower")
    for i in range(700):
        a, d = r.random() * 6.283, r.random() ** .55 * .41; x, y = .5 + d * math.cos(a), .5 + d * math.sin(a); g = r.uniform(48, 92); leaf(x, y, r.random() * 6.283, .07, (int(g * .7), int(g), int(g * .4)), .72) if r.random() < .74 else s.ell(x, y, .022, .016, (174, 60, 88, 255))


def bleed(a):
    """colour runs on under the clear parts, so no light rim shows"""
    m = a[..., 3] > 100; i = distance_transform_edt(~m, return_distances=False, return_indices=True); o = a.copy(); o[..., :3] = a[i[0], i[1], :3]; return o


if __name__ == "__main__":
    wall(); roof(); yard(); s = Sheet(ART, 1024, 1024, "RGB", WALL); windows(s); rooms(s); small(s)
    a = np.asarray(s.im.resize((1024, 1024), Image.LANCZOS), float); m = np.asarray(s.g.resize((1024, 1024), Image.LANCZOS), float)[..., None] / 255; save("art", a * (1 + .025 * noise((1024, 1024), ((24, 1), (3, .5)), 31))[..., None])
    warm = np.clip((a * .55 + 74) * np.array((1.22, 1.02, .70)), 0, 235); save("lit", a * .3 * (1 - m) + warm * m); save("litE", 255 * np.repeat(m, 3, 2))
    s = Sheet(CUT, 1024, 512, "RGBA", (0, 0, 0, 0)); cuts(s); green(s); save("cut", bleed(np.asarray(s.im.resize((1024, 512), Image.LANCZOS)).astype(float)))

"""station30_tex.py: our own painted pictures of the station -> build/famous30/station/tex. Colours: NOTES.md, wall paint under 200 (our sun lifts it)"""
import os, math, random, numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter as G, gaussian_filter1d as G1
from station30_maps import ART, CUT
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../build/famous30/station/tex"); os.makedirs(OUT, exist_ok=True); S = 3
WHITE, WALL, GLASS, GOLD, INK = (190, 188, 178), (194, 190, 177), (40, 48, 52), (184, 156, 82), (26, 26, 27)


def noise(sh, sc, seed):
    r = np.random.RandomState(seed); o = np.zeros(sh)
    for s, a in sc: g = G(r.randn(*sh), s, mode="wrap"); o += a * g / g.std()
    return o


def save(n, a): Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(f"{OUT}/{n}.png")


def wall(n=1024):
    """v 0 = cornice: black rain runs start there and fade; repainted clean strips between them"""
    y = np.arange(n)[:, None] / n; c = np.array(WALL, float) * (1 + .02 * noise((n, n), ((90, 1), (25, .7)), 1) + .012 * noise((n, n), ((1, 1), (3, 1)), 2))[..., None]; r = np.random.RandomState(4)
    a = G1(r.randn(n), 9, mode="wrap"); b = G1(r.randn(n), 2.2, mode="wrap"); w = a / a.std() + .7 * b / b.std(); big = G1(r.randn(n), 60, mode="wrap"); w = w + 1.0 * big / big.std(); L = np.clip(w * .15 + .13, .015, .7)      # how far each run reaches down
    k = np.clip(1 - y / L[None], 0, 1) ** .8 * np.clip(.42 + .24 * w, .12, .92)[None]; k *= np.clip(1 + .30 * noise((n, n), (((14, 2), 1),), 6), .2, 1.4); k = G(k, (3, .8), mode="wrap")
    damp = np.clip(noise((n, n), (((40, 10), 1), ((9, 3), .5)), 8) - 1.1, 0, 1.6) * .16; k = np.clip(k + damp, 0, .9)[..., None]; save("wal", c * (1 - k) + np.array((68, 66, 60.)) * k)


def roof(n=512):
    y, x = np.mgrid[0:n, 0:n] / n; wave = np.cos(2 * np.pi * x * 24); lap = np.exp(-((y * 2) % 1) * 55); m = np.clip(noise((n, n), (((46, 9), 1), ((12, 4), .7)), 11) * .5 + .5, 0, 1)[..., None]
    c = (np.array((94, 100, 60.)) * (1 - m) + np.array((134, 124, 78.)) * m) * (1 + .11 * wave - .26 * lap + .03 * noise((n, n), ((2, 1),), 12))[..., None]; save("rof", c)


def yard(n=1024):
    c = np.array((134, 121, 102.)) * (1 + .05 * noise((n, n), ((80, 1), (22, .8)), 21) + .05 * noise((n, n), ((.8, 1), (2, .8)), 22))[..., None]; im = Image.new("L", (n, n), 0); d = ImageDraw.Draw(im); r = random.Random(3)
    for _ in range(9):                                       # cracks
        x, y, a = r.random() * n, r.random() * n, r.random() * 6.3; p = [(x, y)]
        for _ in range(26): a += r.uniform(-.5, .5); x += 13 * math.cos(a); y += 13 * math.sin(a); p.append((x, y))
        for ox in (-n, 0, n):
            for oy in (-n, 0, n): d.line([(q[0] + ox, q[1] + oy) for q in p], fill=130, width=2)
    k = np.asarray(im, float)[..., None] / 255; c = c * (1 - k * .55); m = Image.new("L", (n, n), 0); d = ImageDraw.Draw(m)
    for x, y, w, h in ((90, 610, 230, 120), (600, 180, 150, 210)): d.rectangle((x, y, x + w, y + h), fill=255)      # patches of newer tar
    k = G(np.asarray(m, float), 2)[..., None] / 255 * .18; c = c * (1 - k); o = np.clip(noise((n, n), ((9, 1),), 25) - 2.5, 0, 1)[..., None] * .5; save("yrd", c * (1 - o))


class Sheet:
    def __init__(s, C, w, h, mode, bg): s.C, s.im, s.g = C, Image.new(mode, (w * S, h * S), bg), Image.new("L", (w * S, h * S), 0); s.d, s.m, s.r = ImageDraw.Draw(s.im), ImageDraw.Draw(s.g), random.Random(5)
    def cell(s, n): s.x, s.y, s.w, s.h = s.C[n]; return s
    def q(s, a, b): return (int((s.x + a * s.w) * S), int((s.y + b * s.h) * S))
    def rect(s, x0, y0, x1, y1, c, glow=0): b = [*s.q(x0, y0), *s.q(x1, y1)]; s.d.rectangle(b, fill=c); s.m.rectangle(b, fill=glow)
    def ell(s, x, y, rx, ry, c, glow=0): b = [*s.q(x - rx, y - ry), *s.q(x + rx, y + ry)]; s.d.ellipse(b, fill=c); s.m.ellipse(b, fill=glow)
    def line(s, P, c, w): s.d.line([s.q(*p) for p in P], fill=c, width=int(w * S), joint="curve")
    def poly(s, P, c): s.d.polygon([s.q(*p) for p in P], fill=c)


def panes(s, x0, y0, x1, y1, nx, ny, lit=255, bar=.12, dark=()):
    """small panes with slightly different glass, so no two windows look stamped"""
    s.rect(x0, y0, x1, y1, WHITE); w, h = (x1 - x0) / nx, (y1 - y0) / ny
    for i in range(nx):
        for j in range(ny): t = s.r.uniform(.7, 1.35); s.rect(x0 + w * (i + bar), y0 + h * (j + bar), x0 + w * (i + 1 - bar), y0 + h * (j + 1 - bar), INK if (i, j) in dark else tuple(int(c * t) for c in GLASS), lit)


def windows(s):
    F = (118, 114, 106)
    for n, o in (("win", 0), ("win2", 1)):
        s.cell(n).rect(0, 0, 1, 1, F); panes(s, .04, .03, .96, .27, 8, 2); s.rect(.04, .30, .96, .97, INK, 90)
        if o: panes(s, .04, .30, .27, .97, 2, 4); panes(s, .73, .30, .96, .97, 2, 4); s.rect(.30, .34, .70, .60, (58, 56, 52), 200)
        else: [panes(s, .04 + .23 * i, .30, .265 + .23 * i, .97, 2, 4) for i in range(4)]
    s.cell("winN").rect(0, 0, 1, 1, F); panes(s, .06, .03, .94, .27, 3, 2); panes(s, .06, .30, .94, .97, 3, 4)
    s.cell("low").rect(0, 0, 1, 1, WALL); s.rect(0, 0, 1, .28, F); panes(s, .04, .03, .96, .25, 8, 2); s.rect(0, .38, 1, 1, F); [panes(s, .04 + .23 * i, .42, .265 + .23 * i, 1, 2, 4) for i in range(4)]
    s.cell("lowN").rect(0, 0, 1, 1, WALL); s.rect(0, 0, 1, .28, F); panes(s, .06, .03, .94, .25, 3, 2); s.rect(0, .38, 1, 1, F); panes(s, .06, .42, .94, 1, 3, 4)
    s.cell("slot").rect(0, 0, 1, 1, INK); s.rect(0, 0, .12, 1, (90, 88, 82)); s.rect(.5, 0, .58, 1, (62, 60, 56)); s.cell("louv").rect(0, 0, 1, 1, INK); [s.rect(0, i / 16, 1, (i + .5) / 16, (92, 90, 84)) for i in range(16)]
    s.cell("back").rect(0, 0, 1, 1, WALL); [(s.rect(x, 0, x + .44, 1, F), panes(s, x + .02, .04, x + .42, .96, 3, 4)) for x in (.03, .53)]
    s.cell("backd").rect(0, 0, 1, 1, INK, 40); s.rect(0, 0, 1, .16, F); panes(s, .03, .02, .97, .14, 8, 1); s.rect(.06, .3, .5, 1, (60, 74, 66)); s.rect(.55, .3, .94, .8, (70, 66, 58), 190)


def rooms(s):
    s.cell("hall").rect(0, 0, 1, 1, (30, 29, 28), 25)
    for i in range(6): x = .03 + .165 * i; s.rect(x, .12, x + .035, 1, (84, 80, 72), 60); s.rect(x + .05, .25, x + .13, .72, (44, 44, 44), 70); s.rect(x + .06, .10, x + .12, .125, (150, 150, 136), 255); s.rect(x + .05, .78, x + .13, .86, s.r.choice([(70, 60, 44), (44, 62, 66)]), 60)
    s.cell("ver").rect(0, 0, 1, 1, (62, 59, 54), 20); s.rect(0, 0, 1, .16, (38, 36, 34), 10); s.rect(.10, .32, .30, 1, (38, 36, 34), 60); s.rect(.40, .34, .62, .74, (44, 48, 50), 210); [s.rect(.40 + .073 * i, .34, .413 + .073 * i, .74, (120, 116, 106)) for i in range(4)]; s.rect(.74, .32, .93, 1, (46, 42, 38), 60); s.rect(.46, .06, .60, .09, (150, 148, 132), 255)
    s.cell("bar").rect(0, 0, 1, 1, (24, 24, 24)); s.rect(0, .0, 1, .2, (16, 16, 16)); s.rect(0, .84, 1, 1, (52, 50, 46))
    s.cell("gate").rect(0, 0, 1, 1, (22, 21, 21), 40); s.rect(0, 0, 1, .20, (58, 52, 48))
    for i in range(18):
        x = i / 17
        if abs(x - .5) > .05: s.line([(x, .2), (x, 1)], (92, 84, 78), 1.7); [s.line([(x, .2 + .1 * j), (min(1, x + .06), .25 + .1 * j), (x, .3 + .1 * j)], (74, 67, 62), .9) for j in range(8)]
    s.cell("door").rect(0, 0, 1, 1, (110, 106, 98)); panes(s, .12, .04, .88, .22, 4, 2); s.rect(.12, .27, .88, .38, GOLD); s.rect(.18, .29, .82, .36, (120, 88, 36)); s.rect(.12, .42, .88, 1, (40, 40, 40), 120); [s.line([(.12, y), (.88, y + .22)], (96, 94, 88), 1.6) for y in (.42, .62, .78)]; [s.line([(.88, y), (.12, y + .22)], (96, 94, 88), 1.6) for y in (.42, .62, .78)]; s.rect(.48, .42, .52, 1, (110, 106, 98))


def small(s):
    s.cell("clock").ell(.5, .5, .5, .5, (120, 88, 36)); s.ell(.5, .5, .47, .47, GOLD); s.ell(.5, .5, .37, .37, (110, 80, 34)); s.ell(.5, .5, .34, .34, (176, 184, 182), 255)
    for i in range(12): a = math.pi * i / 6; s.line([(.5 + .26 * math.sin(a), .5 - .26 * math.cos(a)), (.5 + .31 * math.sin(a), .5 - .31 * math.cos(a))], INK, 4)
    s.line([(.5, .5), (.62, .43)], INK, 6); s.line([(.5, .5), (.44, .25)], INK, 4)
    s.cell("scal").rect(0, 0, 1, 1, (54, 49, 42)); [(s.ell((i + .5) / 11, .42, .041, .40, (168, 130, 52)), s.ell((i + .5) / 11, .38, .026, .24, (92, 68, 32)), s.ell((i + .5) / 11, .32, .012, .10, GOLD)) for i in range(11)]
    s.cell("band").rect(0, 0, 1, 1, (106, 102, 92)); [(s.ell((i + .5) / 9, .62, .030, .34, GOLD), s.ell((i + .5) / 9 - .028, .78, .018, .18, (150, 116, 46)), s.ell((i + .5) / 9 + .028, .78, .018, .18, (150, 116, 46)), s.ell((i + .5) / 9, .28, .010, .2, GOLD)) for i in range(9)]
    for n, c in dict(gold=GOLD, pink=(176, 150, 130), green=(52, 122, 72), red=(168, 44, 40), white=WHITE, black=INK, soil=(74, 62, 48), conc=(150, 146, 136), iron=(74, 78, 78), wall=WALL, blue=(62, 92, 128), stone=(146, 142, 132), bark=(84, 74, 62)).items(): s.cell(n).rect(0, 0, 1, 1, c)
    for i in range(6): s.cell("bark").line([(i / 6 + .05, 0), (i / 6 + .12, .5), (i / 6 + .04, 1)], (62, 54, 46), 4)
    [s.cell("stone").rect(0, i / 5, 1, i / 5 + .012, (104, 100, 92)) for i in range(5)]
    s.cell("train").rect(0, 0, 1, 1, (180, 164, 116)); s.rect(0, .0, 1, .10, (108, 110, 106)); s.rect(0, .60, 1, .88, (146, 52, 40)); s.rect(0, .88, 1, 1, (30, 30, 30))
    for i in range(12): x = .06 + .076 * i; s.rect(x, .22, x + .05, .52, (34, 38, 40), 235); s.rect(x, .36, x + .05, .38, (150, 140, 110))
    for x in (.012, .966): s.rect(x, .16, x + .03, .88, (92, 86, 66)); s.rect(x + .006, .22, x + .024, .5, (30, 34, 36), 150)
    s.cell("nose").rect(0, 0, 1, 1, (180, 164, 116)); s.rect(0, .6, 1, .88, (146, 52, 40)); [s.rect(x, .2, x + .36, .5, (34, 40, 44)) for x in (.1, .54)]; s.rect(0, .88, 1, 1, (30, 30, 30)); [s.ell(x, .73, .06, .06, (198, 196, 176), 255) for x in (.2, .8)]
    s.cell("glass").rect(0, 0, 1, 1, GLASS)

"""bg30_tex.py: our own drawn pictures for bogyoke30.py -> build/famous30/bogyoke/tex/. Colours from NOTES.md (plaster 231 224 218), roof 188 144 137 (owner's side)"""
import os, math, random, numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter as G
from bg30_maps import ART, RAL
B = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../build/famous30"); OUT = B + "/bogyoke/tex"; os.makedirs(OUT, exist_ok=True)
S = 3; WHITE, WALL, INK, REDB = (222, 222, 218), (231, 224, 218), (30, 29, 29), (150, 50, 44)


def noise(shape, scales, seed):
    r = np.random.RandomState(seed); o = np.zeros(shape)
    for s, a in scales: g = G(r.randn(*shape), s, mode="wrap"); o += a * g / g.std()
    return o


def save(name, a): Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(os.path.join(OUT, name + ".png"))


def tiles():
    n = 512; big = noise((n, n), ((70, 1), (18, .6)), 2); fine = noise((n, n), ((1, 1), (3, .6)), 3); s = noise((n, n), (((60, 2.2), 1),), 4)
    c = np.array(WALL) * (1 + .012 * big + .008 * fine)[..., None]; k = np.clip(s - .9, 0, 2)[..., None] * .10; save("wall", c * (1 - k) + np.array((150, 138, 126.)) * k)
    y, x = np.mgrid[0:n, 0:n] / n; wave = np.cos(2 * np.pi * x * 24); row = (y * 2) % 1; lap = np.exp(-row * 60); sh = np.random.RandomState(5).rand(2, 6)[(y * 2).astype(int), (x * 6).astype(int)]; st = noise((n, n), (((50, 2), 1),), 6)
    f = 1 + .085 * wave - .20 * lap + .05 * (sh - .5) + .018 * noise((n, n), ((40, 1), (2, .5)), 7); c = np.array((188, 144, 137.)) * f[..., None]; k = np.clip(st - .7, 0, 2)[..., None] * .16; save("roof", c * (1 - k) + np.array((150, 88, 74.)) * k)


class Sheet:
    def __init__(s, cells, w, h, mode, bg): s.C = cells; s.im = Image.new(mode, (w * S, h * S), bg); s.g = Image.new("L", (w * S, h * S), 0); s.d, s.m, s.r = ImageDraw.Draw(s.im), ImageDraw.Draw(s.g), random.Random(9)
    def cell(s, n): s.x, s.y, s.w, s.h = s.C[n]; return s
    def b(s, *q): return [int((s.x + q[0] * s.w) * S), int((s.y + q[1] * s.h) * S), int((s.x + q[2] * s.w) * S), int((s.y + q[3] * s.h) * S)]
    def rect(s, x0, y0, x1, y1, c, glow=0): s.d.rectangle(s.b(x0, y0, x1, y1), fill=c); s.m.rectangle(s.b(x0, y0, x1, y1), fill=glow)
    def ell(s, x, y, rx, ry, c, glow=0): s.d.ellipse(s.b(x - rx, y - ry, x + rx, y + ry), fill=c); s.m.ellipse(s.b(x - rx, y - ry, x + rx, y + ry), fill=glow)
    def line(s, pts, c, w): s.d.line([(int((s.x + a * s.w) * S), int((s.y + b * s.h) * S)) for a, b in pts], fill=c, width=int(w * S), joint="curve")


def louvres(s, x0, y0, x1, y1, n, a=(186, 188, 186), b=(92, 94, 94)):
    s.rect(x0, y0, x1, y1, a); [s.rect(x0, y0 + (y1 - y0) * (i + .62) / n, x1, y0 + (y1 - y0) * (i + 1) / n, b) for i in range(n)]


def small(s):
    s.cell("louv").rect(0, 0, 1, 1, (112, 106, 100)); s.rect(.05, .10, .95, .94, WHITE); louvres(s, .09, .15, .485, .90, 8); louvres(s, .515, .15, .91, .90, 8)
    s.cell("win").rect(0, 0, 1, 1, (112, 106, 100)); s.rect(.05, .10, .95, .94, WHITE)
    for i in range(4): [s.rect(.09 + .21 * i, .15 + .25 * j, .26 + .21 * i, .37 + .25 * j, (62 + 8 * ((i + j) % 3), 72, 78), 255) for j in range(3)]
    louvres(s.cell("louT"), 0, 0, 1, 1, 8, (206, 207, 206), (84, 86, 88))
    s.cell("dark").rect(0, 0, 1, 1, (34, 31, 30)); s.cell("port").rect(0, 0, 1, 1, (40, 36, 34)); [s.rect(0, .2 * i, 1, .2 * i + .05, (70, 64, 60)) for i in range(5)]
    s.cell("vent").rect(0, 0, 1, 1, (232, 230, 226))                    # pierced plaster: leaves round a small hole, in a loose half-step pattern
    for j in range(4):
        for i in range(6 - j % 2):
            x, y = (i + .5 + .5 * (j % 2)) / 6, (j + .5) / 4
            for a in range(4): t = math.pi / 4 + a * math.pi / 2; s.ell(x + .047 * math.cos(t), y + .07 * math.sin(t), .024, .036, (62, 58, 56))
    s.cell("grill").rect(0, 0, 1, 1, (74, 74, 76)); W = (232, 234, 234)   # white iron scrolls on dark
    for sx in (-1, 1):
        for cx, cy, r in ((.13, .80, .11), (.36, .84, .10), (.24, .52, .13), (.10, .30, .08), (.30, .22, .11), (.12, .08, .07)):
            s.line([(.5 + sx * (cx + r * (1 - t / 34) * math.cos(t / 3.2)), cy + r * (1 - t / 34) * math.sin(t / 3.2)) for t in range(30)], W, 5.5)
        s.line([(.5 + sx * (.02 + .10 * math.sin(t / 5)), 1 - t / 30) for t in range(31)], W, 5)
    s.line([(.5, 0), (.5, 1)], W, 6); s.line([(0, .985), (1, .985)], W, 7)


def goods(s, x0, x1, y0, y1, n, rows, lit):
    """cloth and boxes on shelves, blurred by distance: plain colours, no signs"""
    P = [(78, 52, 50), (58, 64, 74), (104, 90, 68), (66, 74, 62), (90, 68, 74), (118, 110, 98), (72, 56, 46)]
    for j in range(rows):
        a, b = y0 + (y1 - y0) * j / rows, y0 + (y1 - y0) * (j + 1) / rows; x = x0
        while x < x1 - .01: w = min(x1 - x, (x1 - x0) / n * s.r.uniform(.7, 1.4)); s.rect(x, a + (b - a) * s.r.uniform(.12, .4), x + w * .92, b - .012, s.r.choice(P), lit); x += w
        s.rect(x0, b - .012, x1, b, (66, 54, 46), 60)


def shops(s):
    s.cell("shopA").rect(0, 0, 1, 1, INK, 20); s.rect(0, 0, 1, .12, (92, 84, 76), 90); s.rect(.06, .16, .94, .82, (58, 50, 45), 150); goods(s, .08, .60, .22, .80, 6, 3, 210); s.rect(.62, .20, .90, 1, (76, 60, 50), 170); s.rect(.60, .16, .63, 1, (120, 92, 64), 90); s.rect(.06, .82, .60, 1, (108, 84, 60), 120)
    s.cell("shopB").rect(0, 0, 1, 1, INK, 10); s.rect(0, 0, 1, .10, (84, 78, 72), 40); s.rect(.05, .14, .95, 1, (112, 112, 110), 25); [s.rect(.05, .14 + .0287 * i, .95, .152 + .0287 * i, (84, 85, 84), 15) for i in range(30)]; s.rect(.48, .14, .52, 1, (70, 66, 62))
    s.cell("shopC").rect(0, 0, 1, 1, INK, 20); s.rect(0, 0, 1, .12, (80, 88, 84), 90); s.rect(.05, .16, .95, .80, (84, 79, 72), 235); goods(s, .08, .92, .24, .78, 9, 2, 230); s.rect(.05, .80, .95, 1, (120, 88, 58), 140); [s.rect(x, .14, x + .025, 1, (70, 58, 50), 40) for x in (.05, .34, .64, .93)]
    s.cell("door").rect(0, 0, 1, 1, INK, 20); s.rect(0, 0, 1, .16, (72, 68, 64), 60); s.rect(.10, .20, .90, 1, (60, 52, 47), 150); goods(s, .16, .84, .26, .74, 3, 3, 200); s.rect(.10, .76, .90, 1, (96, 74, 54), 110)


def verandas(s):
    """back wall of the upper walk seen between the posts, in shade"""
    for n, k in (("verA", 0), ("verB", 1), ("verC", 2)):
        s.cell(n).rect(0, 0, 1, 1, (138, 126, 108)); s.rect(0, 0, 1, .10, (66, 58, 52)); s.rect(0, .86, 1, 1, (116, 88, 76))
        if k == 0: s.rect(.08, .30, .34, 1, (44, 38, 35), 170); goods(s, .10, .32, .38, .92, 3, 3, 190); s.rect(.46, .34, .90, .80, (96, 84, 72)); [s.rect(.48 + .105 * i, .37 + .14 * j, .57 + .105 * i, .49 + .14 * j, (52, 56, 58), 200) for i in range(4) for j in range(3)]
        if k == 1: s.rect(.10, .26, .90, 1, (48, 41, 38), 150); goods(s, .14, .86, .34, .96, 8, 3, 180); s.rect(.48, .26, .52, 1, (108, 90, 72))
        if k == 2: s.rect(.34, .30, .66, 1, (74, 56, 46)); s.rect(.36, .34, .49, 1, (40, 34, 32), 60); s.rect(.51, .34, .64, .7, (98, 74, 58)); s.rect(.76, .40, .94, .72, (56, 60, 62), 160); s.rect(.06, .40, .24, .72, (56, 60, 62), 160); [s.rect(x, .40, x + .012, .72, (120, 108, 92)) for x in (.145, .845)]


def signs(s):
    mm = Image.open(B + "/bogyoke/work/mm.png").convert("L"); mm = mm.crop(mm.getbbox()); x, y, w, h = ART["sign"]
    s.cell("sign").rect(0, 0, 1, 1, (222, 216, 176), 255); s.rect(0, .655, 1, 1, (196, 28, 36), 255); t = mm.resize((int(w * .92 * S), int(h * .54 * S)), Image.LANCZOS)
    for o, c in ((5, (116, 104, 78)), (0, (166, 30, 40))): s.im.paste(c, (int((x + w * .04) * S) + o, int((y + h * .06) * S) + o), t)
    f = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 200); a = Image.new("L", (3600, 260), 0); ImageDraw.Draw(a).text((10, 10), "BOGYOKE AUNG SAN MARKET", font=f, fill=255); a = a.crop(a.getbbox()).resize((int(w * .94 * S), int(h * .22 * S)), Image.LANCZOS)
    for o, c in ((5, (96, 10, 16)), (0, (244, 206, 40))): s.im.paste(c, (int((x + w * .03) * S) + o, int((y + h * .72) * S) + o), a)
    q = Image.open(B + "/highcourt/tex/win.png").convert("RGB").crop((28, 28, 356, 356)); x, y, w, h = ART["clock"]; s.im.paste(q.resize((w * S, h * S), Image.LANCZOS), (x * S, y * S)); s.m.ellipse((x * S, y * S, (x + w) * S, (y + h) * S), fill=255)
    return mm


def rails(mm):
    s = Sheet(RAL, 1024, 512, "RGBA", (226, 227, 224, 0)); W, T = (226, 227, 224, 255), (226, 227, 224, 0)
    for n, u in (("railA", 16.4), ("railD", 11.1)):
        s.cell(n); s.rect(0, 0, 1, .07, W); s.rect(0, .90, 1, .97, W); N = round(u * 2.1); X = (.33, .67) if n == "railA" else (2, 2)
        for i in range(N + 1):
            x = i / N * .992
            if not X[0] < x < X[1]: s.rect(x, 0, x + .13 / u, .97, W)
        if n == "railA":                                                 # the crossed panel in the middle
            [s.rect(x, 0, x + .012, .97, W) for x in X]
            for p in (((.33, .06), (.44, .48), (.33, .92)), ((.682, .06), (.572, .48), (.682, .92)), ((.42, .06), (.506, .28), (.592, .06)), ((.42, .92), (.506, .69), (.592, .92)), ((.44, .48), (.506, .28), (.572, .48), (.506, .69), (.44, .48))): s.line(p, W, 5)
    s.cell("post"); s.rect(0, 0, .13, 1, W); s.rect(.87, 0, 1, 1, W); s.rect(0, 0, 1, .04, W)
    for i in range(9): x, y, r = s.x + s.w / 2, s.y + s.h * (i + .92) / 9.6, s.w * .37; s.d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], outline=W, width=5 * S)
    x, y, w, h = RAL["name"]; s.im.paste((150, 54, 46, 255), ((x + 4) * S, (y + 4) * S), mm.resize(((w - 8) * S, (h - 8) * S), Image.LANCZOS))
    a = np.asarray(s.im.resize((1024, 512), Image.LANCZOS)).copy(); a[:330, :, :3] = (226, 227, 224); a[330:, :920, :3] = (150, 54, 46); a[330:, 920:, :3] = (226, 227, 224); save("rail", a)


if __name__ == "__main__":
    tiles(); s = Sheet(ART, 1024, 1024, "RGB", (138, 126, 108)); small(s); shops(s); verandas(s); mm = signs(s); rails(mm)
    a = np.asarray(s.im.resize((1024, 1024), Image.LANCZOS), float); m = np.asarray(s.g.resize((1024, 1024), Image.LANCZOS), float) / 255; n = noise((1024, 1024), ((30, 1), (4, .4)), 21); save("art", a * (1 + .02 * n)[..., None])
    warm = (a * .6 + 60) * np.array((1.12, .98, .74)); t = m[..., None]; save("lit", a * .35 * (1 - t) + np.clip(warm * 1.25, 0, 255) * t); save("litE", 255 * np.repeat(t, 3, 2))

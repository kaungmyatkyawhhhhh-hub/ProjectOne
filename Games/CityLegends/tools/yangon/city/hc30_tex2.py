"""hc30_tex2.py: windows, clock, side bays, courtyard bays of the High Court, and their night twins"""
import math, random, numpy as np
from PIL import Image, ImageDraw
from hc30_maps import PIC
from hc30_tex import save, noise, brick, RED, CREAM, WHITE, DARK
S = 3; N = 1024
R, C, SH = tuple(RED.astype(int)), tuple(CREAM.astype(int)), (150, 132, 104)


class Sheet:
    def __init__(s): s.im = Image.new("RGB", (N * S, N * S), R); s.g = Image.new("L", (N * S, N * S), 0); s.d = ImageDraw.Draw(s.im); s.m = ImageDraw.Draw(s.g); s.r = random.Random(7)
    def cell(s, name): x, y, w, h = PIC[name]; s.x, s.y, s.w, s.h = x, y, w, h; return s
    def b(s, x0, y0, x1, y1): return [int((s.x + x0 * s.w) * S), int((s.y + y0 * s.h) * S), int((s.x + x1 * s.w) * S), int((s.y + y1 * s.h) * S)]
    def rect(s, x0, y0, x1, y1, c, glass=0): s.d.rectangle(s.b(x0, y0, x1, y1), fill=c); s.m.rectangle(s.b(x0, y0, x1, y1), fill=glass)
    def ell(s, cx, cy, rx, ry, c, glass=0, a=None):
        q = s.b(cx - rx, cy - ry, cx + rx, cy + ry)
        for d, f in ((s.d, c), (s.m, glass)): d.ellipse(q, fill=f) if a is None else d.pieslice(q, a[0], a[1], fill=f)
    def pane(s, x0, y0, x1, y1): v = s.r.randint(-9, 14); s.rect(x0, y0, x1, y1, (88 + v, 101 + v, 109 + v), 255)
    def leaf(s, x0, y0, x1, y1, rows, louv=False):
        s.rect(x0, y0, x1, y1, WHITE); f = .036; g = f * s.w / s.h
        if louv:
            n = 26; [s.rect(x0 + f, y0 + g + (y1 - y0 - 2 * g) * i / n, x1 - f, y0 + g + (y1 - y0 - 2 * g) * (i + .45) / n, (158, 163, 166)) for i in range(n)]; return
        for i in range(rows): a, b = y0 + g + (y1 - y0 - g) * i / rows, y0 + (y1 - y0 - g) * (i + 1) / rows; s.pane(x0 + f, a, x1 - f, b)
    def frame(s, c=(232, 234, 234)): s.rect(0, 0, 1, 1, c)
    def cas(s, y0, y1, rows, op=0, louv=False):
        s.rect(.05, y0, .95, y1, (122, 127, 129)); s.leaf(.06, y0, .495, y1 - .01, rows, louv); s.leaf(.505, y0, .94, y1 - .01, rows, louv)
        if op & 1: s.rect(.10, y0 + .01, .495, y1 - .02, DARK, 120); s.leaf(.0, y0, .11, y1, rows)
        if op & 2: s.rect(.505, y0 + .01, .90, y1 - .02, DARK, 120); s.leaf(.89, y0, 1, y1, rows)


def windows(s):
    for n, op in (("casA", 0), ("casB", 3), ("casC", 2)): s.cell(n).frame(); s.cas(.03, 1, 4, op)
    s.cell("tall").frame(); s.pane(.09, .03, .49, .30); s.pane(.53, .03, .91, .30); s.cas(.34, 1, 3)
    s.cell("tallO").frame(); s.pane(.09, .03, .49, .30); s.pane(.53, .03, .91, .30); s.cas(.34, 1, 3, 2)
    s.cell("grd").frame(); s.cas(.03, 1, 5); [s.rect(x, .02, x + .014, 1, (120, 124, 126)) for x in (.18, .30, .67, .79)]
    s.cell("louv").frame(); s.pane(.10, .03, .90, .19); s.cas(.22, 1, 3, 0, True)
    s.cell("sq").frame(); s.pane(.12, .06, .88, .94)
    s.cell("ver").rect(0, 0, 1, 1, (38, 52, 49), 60); s.rect(0, .0, 1, .16, (26, 35, 34)); s.rect(.12, .30, .60, 1, (54, 66, 62), 90); s.rect(.66, .18, .95, .70, (72, 84, 80), 200); s.rect(0, .88, 1, 1, (29, 36, 34))
    s.cell("twin").frame(R); s.rect(.04, .5, .96, 1, WHITE); s.ell(.5, .5, .46, .25, WHITE); s.ell(.5, .5, .38, .205, (56, 66, 70), 255); s.rect(.04, .5, .96, .53, WHITE); s.cas(.53, 1, 3)
    s.cell("arch").rect(0, 0, 1, 1, R); s.rect(.02, .27, .98, 1, WHITE); s.ell(.5, .27, .48, .264, WHITE); s.ell(.5, .27, .40, .22, (60, 70, 74), 255); s.rect(.02, .26, .98, .29, WHITE); s.cas(.29, 1, 4)
    s.cell("slim").frame(); s.cas(.02, 1, 5)
    s.cell("lun").rect(0, 0, 1, 1, (28, 38, 37), 40); s.rect(0, .72, 1, 1, (42, 54, 51), 40); s.cell("dark").rect(0, 0, 1, 1, (26, 24, 23))
    s.cell("porch").rect(0, 0, 1, 1, (40, 34, 31), 30); s.rect(.16, .30, .84, 1, (48, 66, 58), 60); s.rect(.49, .30, .51, 1, (30, 40, 36)); [s.rect(x, .38, x + .20, .62, (84, 96, 88), 220) for x in (.23, .57)]


def bays(s):
    """flat pictures of a whole bay, for the sides nobody photographed and for the courtyard; 10 studs wide"""
    s.cell("side1"); s.ell(.5, .45, .415, .30, (108, 42, 40)); s.ell(.5, .45, .37, .27, (32, 42, 40), 60); s.rect(.13, .45, .87, .80, (32, 42, 40), 60); s.ell(.5, .33, .15, .108, C); s.ell(.5, .33, .10, .072, (24, 32, 31))
    s.rect(.05, .43, .95, .485, C); s.rect(.46, .485, .54, .8, R); s.rect(.05, .80, .95, .975, C); [s.rect(x / 40, .83, x / 40 + .012, .955, SH) for x in range(4, 37)]; s.rect(.46, .06, .54, .20, C)
    s.cell("side2")
    for c in (.27, .73):
        s.ell(c, .34, .205, .215, (108, 42, 40)); s.ell(c, .34, .155, .165, C); s.rect(c - .155, .34, c + .155, .70, WHITE); s.rect(c - .003, .36, c + .003, .7, (122, 127, 129)); [s.pane(c + sg * .012 + (0 if sg > 0 else -.125), .375 + .108 * i, c + sg * .012 + (.125 if sg > 0 else 0), .468 + .108 * i) for sg in (-1, 1) for i in range(3)]
        s.rect(c - .2, .72, c + .2, .97, C); [s.rect(c - .18 + .036 * i, .77, c - .168 + .036 * i, .94, SH) for i in range(11)]; s.rect(c - .03, 0, c + .03, .13, C)
    [s.rect(a, .32, b, .37, C) for a, b in ((0, .10), (.44, .56), (.90, 1))]
    s.cell("side0"); s.rect(.09, .02, .91, .33, C); s.rect(.47, .02, .53, .33, SH); s.rect(.07, .33, .93, .375, (226, 208, 172))
    for c in (.29, .71): s.rect(c - .14, .40, c + .14, .77, WHITE); [s.pane(c + sg * .012 + (0 if sg > 0 else -.11), .42 + .086 * i, c + sg * .012 + (.11 if sg > 0 else 0), .492 + .086 * i) for sg in (-1, 1) for i in range(4)]; s.rect(c - .17, .775, c + .17, .81, C)
    s.rect(0, .90, 1, 1, SH)
    s.cell("court1"); s.ell(.5, .42, .40, .29, (108, 42, 40)); s.ell(.5, .42, .355, .258, (70, 80, 78), 60); s.rect(.145, .42, .855, .82, (70, 80, 78), 60); s.rect(.145, .44, .855, .56, (32, 40, 39)); s.rect(.3, .6, .5, .82, (30, 36, 35))
    for i in range(1, 8): x = .145 + .71 * i / 8; h = math.sqrt(max(0, .355 ** 2 - (x - .5) ** 2)) * .258 / .355; s.rect(x - .006, .42 - h, x + .006, .42, WHITE)
    s.rect(.17, .33, .83, .34, WHITE); s.rect(.145, .41, .855, .43, WHITE); s.rect(0, .39, .14, .435, C); s.rect(.86, .39, 1, .435, C); s.rect(.1, .82, .9, .86, C); s.rect(.46, .02, .54, .15, C)
    s.cell("court2")
    for c in (.27, .73): s.ell(c, .36, .20, .21, (108, 42, 40)); s.ell(c, .36, .165, .18, (62, 72, 70), 60); s.rect(c - .165, .36, c + .165, .80, (62, 72, 70), 60); s.rect(c - .165, .36, c + .165, .50, (32, 39, 38)); s.rect(c - .06, .55, c + .05, .8, (30, 36, 35)); s.rect(c - .19, .80, c + .19, .85, C); s.rect(c - .03, .02, c + .03, .15, C)
    [s.rect(a, .33, b, .38, C) for a, b in ((0, .105), (.435, .565), (.895, 1))]


def clock(s):
    """white face, black Roman numerals and hands, web of glazing bars; no name on it"""
    x, y, w, h = PIC["clock"]; cx, cy = (x + w / 2) * S, (y + h / 2) * S; r = w / 2 * S; d = s.d; K = (20, 21, 23); P = lambda a, q: (cx + math.sin(a) * q * r, cy - math.cos(a) * q * r)
    d.rectangle([x * S, y * S, (x + w) * S, (y + h) * S], fill=(206, 206, 200)); E = lambda q, c: d.ellipse([cx - q * r, cy - q * r, cx + q * r, cy + q * r], fill=c)
    E(.83, K); E(.755, (232, 231, 224)); s.m.ellipse([cx - .765 * r, cy - .765 * r, cx + .765 * r, cy + .765 * r], fill=235)
    for i in range(60): d.line([P(i * math.pi / 30, .76), P(i * math.pi / 30, .725)], fill=K, width=5)
    NUM = "XII I II III IIII V VI VII VIII IX X XI".split(); WD = dict(I=.05, V=.095, X=.10)
    for i, t in enumerate(NUM):
        a = i * math.pi / 6; tot = sum(WD[c] for c in t); u = -tot / 2; q0, q1 = .47, .69
        def T(px, q): return (cx + (math.sin(a) * q + math.cos(a) * px) * r, cy - (math.cos(a) * q - math.sin(a) * px) * r)
        for c in t:
            m = u + WD[c] / 2; e = WD[c] / 2 - .014
            for p0, p1, wd in (((m, q0), (m, q1), 21),) if c == "I" else (((m - e, q1), (m, q0), 21), ((m + e, q1), (m, q0), 12)) if c == "V" else (((m - e, q1), (m + e, q0), 21), ((m + e, q1), (m - e, q0), 12)): d.line([T(*p0), T(*p1)], fill=K, width=wd); s.m.line([T(*p0), T(*p1)], fill=0, width=wd)
            u += WD[c]
    for i in range(6): a = i * math.pi / 3; d.line([P(a, .24), P(a + math.pi / 3, .24)], fill=(110, 112, 112), width=4); d.line([P(a, .24), P(a, .46)], fill=(110, 112, 112), width=4)
    d.arc([cx - .455 * r, cy - .455 * r, cx + .455 * r, cy + .455 * r], 0, 360, fill=K, width=6)
    for a, L, wd in ((math.radians(305), .40, 30), (math.radians(60), .66, 20)): q = P(a, L); b = P(a + math.pi, .12); d.line([b, q], fill=K, width=wd); s.m.line([b, q], fill=0, width=wd)
    E(.045, K)


def run():
    s = Sheet(); windows(s); bays(s); clock(s); a = np.asarray(s.im.resize((N, N), Image.LANCZOS), float); m = np.asarray(s.g.resize((N, N), Image.LANCZOS), float) / 255; n = noise((N, N), ((2, 1), (25, 1.2)), 21); y = np.arange(N)
    a = a * (1 + .025 * n)[..., None]; save("win", a); save("win_r", 170 - 130 * (m > .5) * 1.0, "L")
    warm = np.array((255, 206, 138.)) * (.76 + .010 * n)[..., None]; x, yy, w, h = PIC["clock"]; warm[yy:yy + h, x:x + w] = (255, 240, 206); t = (m ** .8)[..., None]
    save("lit", a * .35 * (1 - t) + warm * t); save("litE", 255 * np.repeat(m[..., None] ** 1.2, 3, 2))

"""The small instruments of the cars that keep their model's own dials (27 Dec 2026): the Gallardos, the Countach, the Focus
and the Chirons had painted needles that never moved. Clean faces without needles, the needles beside them, and where each
sits in the car (measured on the models: metres from the middle of the steering wheel, right / up / back).

    python tools/moves/own_dials.py [chiron mask.png]     -> imports/sync/moves/own_*.png and src/client/OwnDialsArt.lua
    python tools/moves/own_dials.py look <out.jpg>        -> every panel with its needles half way (to judge by eye)

No maker names: the words on the real small dials (the instrument maker's) are left out.
"""
import json
import math
import os
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "lambo"))
from cluster_art import ARIAL_B, TECH  # noqa: E402

ROOT = os.path.join(HERE, "..", "..")
OUT = os.path.join(ROOT, "imports", "sync", "moves")
Q = 4
WIN = "C:/Windows/Fonts/"
CAL_BI, CAL_I, CAL_B = WIN + "calibriz.ttf", WIN + "calibrii.ttf", WIN + "calibrib.ttf"
LAMPS = ["left", "right", "high", "low", "hand", "brake", "tc", "tcoff", "fuel", "engine", "battery", "oil", "abs", "airbag", "belt", "temp"]


class Pad:
    """a drawing in its own pixels, made Q times as big"""

    def __init__(self, w, h, col=(0, 0, 0, 0)):
        self.w, self.h = w, h
        self.im = Image.new("RGBA", (round(w * Q), round(h * Q)), col)
        self.d = ImageDraw.Draw(self.im)

    def line(self, pts, w, col):
        self.d.line([(x * Q, y * Q) for x, y in pts], fill=col, width=max(1, round(w * Q)), joint="curve")

    def poly(self, pts, col):
        self.d.polygon([(x * Q, y * Q) for x, y in pts], fill=col)

    def disc(self, x, y, r, col, edge=None, w=0):
        self.d.ellipse([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], fill=col, outline=edge, width=round(w * Q))

    def box(self, x0, y0, x1, y1, r, col, edge=None, w=0):
        self.d.rounded_rectangle([x0 * Q, y0 * Q, x1 * Q, y1 * Q], radius=r * Q, fill=col, outline=edge, width=round(w * Q))

    def text(self, x, y, s, size, col, path=ARIAL_B, anchor="mm", edge=None, ew=0.0):
        self.d.text((x * Q, y * Q), s, font=ImageFont.truetype(path, round(size * Q)), fill=col, anchor=anchor, stroke_width=round(ew * Q), stroke_fill=edge)

    def arc(self, x, y, r, a0, a1, w, col):
        n = max(8, int(abs(a1 - a0)))
        self.line([pol(x, y, r, a0 + (a1 - a0) * i / n) for i in range(n + 1)], w, col)

    def band(self, x, y, r0, r1, a0, a1, col):
        n = max(4, int(abs(a1 - a0) / 2))
        a = [a0 + (a1 - a0) * i / n for i in range(n + 1)]
        self.poly([pol(x, y, r1, v) for v in a] + [pol(x, y, r0, v) for v in reversed(a)], col)

    def tick(self, x, y, a, r0, r1, w, col):
        self.line([pol(x, y, r0, a), pol(x, y, r1, a)], w, col)

    def icon(self, name, x, y, size, col):
        sheet = Image.open(os.path.join(OUT, "dash_lamps.png")).getchannel("A")
        i, s = LAMPS.index(name), round(size * Q)
        m = sheet.crop((i % 8 * 64, i // 8 * 64, i % 8 * 64 + 64, i // 8 * 64 + 64)).resize((s, s), Image.LANCZOS)
        self.im.paste(Image.new("RGBA", (s, s), col + (255,) if len(col) == 3 else col), (round(x * Q - s / 2), round(y * Q - s / 2)), m)

    def done(self):
        return self.im.resize((round(self.w), round(self.h)), Image.LANCZOS)


def pol(x, y, r, a):
    t = math.radians(a)
    return x + r * math.sin(t), y - r * math.cos(t)


def at(pts, v):
    for (v0, a0), (v1, a1) in zip(pts, pts[1:]):
        if v <= v1:
            return a0 + (a1 - a0) * (v - v0) / (v1 - v0)
    return pts[-1][1]


def needle(length, tail, w0, w1, col, hub, hubcol, ring=None, light=None):
    """pointing up, its pivot in the middle of the picture"""
    s = math.ceil(2 * max(length, tail, hub) + 6)
    s += s % 2
    p = Pad(s, s)
    c = s / 2
    p.poly([(c - w0 / 2, c + tail), (c + w0 / 2, c + tail), (c + w1 / 2, c - length), (c - w1 / 2, c - length)], col)
    if light:
        p.line([(c, c + tail * 0.6), (c, c - length + 1)], w1 * 0.45, light)
    if hub:
        p.disc(c, c, hub, hubcol, ring, 1.2 if ring else 0)
    return p.done()


# ------------------------------------------------------------------ the Gallardos: white faces, orange scales
ORANGE, EDGE, DRED = (214, 104, 8), (92, 44, 6), (206, 22, 34)
SMALL = {
    "oilp": ([(0, -50), (4, 0), (10, 51)], ["0", "4", "10"], "press.olio", "bar", "oil", 7.8, 10),
    "oilt": ([(50, -50), (130, 0), (170, 51)], ["50", "130", "170"], "temp.olio", "°C", "oil", 150, 170),
    "volt": ([(10, -50), (13, 0), (16, 51)], ["10", "13", "16"], "batteria", "V", "battery", 15, 16),
    "fuel": ([(0, -50), (0.5, 0), (1, 51)], ["0", "50", "100"], "benzina", "%", "fuel", 0, 0.12),
    "water": ([(50, -50), (90, 0), (130, 51)], ["50", "90", "130"], "acqua", "°C", "temp", 117, 130),
}


def gallardo_small(key, black=False):
    """black: the LP560's (28 Dec 2026, real photos: black faces, grey-white print); the light ones are the Superleggera's"""
    ORANGE, EDGE, DRED = ((222, 224, 226), (90, 92, 96), (214, 34, 30)) if black else (globals()["ORANGE"], globals()["EDGE"], globals()["DRED"])
    pts, marks, name, unit, icon, r0, r1 = SMALL[key]
    p = Pad(200, 200)
    p.disc(100, 100, 99, (13, 13, 15, 255) if black else (240, 238, 232, 255))
    hx, hy, r = 100, 135, 93
    p.arc(hx, hy, r, -51, 51, 3.2, ORANGE)
    for i in range(9):  # (four steps to the middle, four after it)
        v = pts[0][0] + (pts[1][0] - pts[0][0]) * i / 4 if i <= 4 else pts[1][0] + (pts[2][0] - pts[1][0]) * (i - 4) / 4
        a, big = at(pts, v), i % 4 == 0
        col = DRED if r0 <= v <= r1 else ORANGE
        p.tick(hx, hy, a, r - (11 if big else 7), r + (9 if big else 7), 5.6 if big else 3, col)
    p.arc(hx, hy, r, at(pts, r0), at(pts, r1), 4.2, DRED)
    for (v, a), s, (x, y) in zip(pts, marks, ((40, 96), (100, 74), (160, 96))):
        red = r0 <= v <= r1
        p.text(x, y, s, 21, DRED if red else ORANGE, TECH, edge=(96, 8, 16) if red else EDGE, ew=0.45)
    p.text(100, 21, name, 14, ORANGE, TECH, edge=EDGE, ew=0.3)
    p.icon(icon, 42, 122, 30, ORANGE)
    p.text(158, 122, unit, 16, ORANGE, TECH, edge=EDGE, ew=0.3)
    return p.done()


def gallardo_screen():
    """the display between the big dials: outside air, how far the tank goes, the gears"""
    p = Pad(200, 276)
    p.box(0.5, 0.5, 199.5, 275.5, 9, (32, 36, 40, 255), (96, 100, 106, 255), 1.4)
    shade = Image.new("L", (1, 276))
    for y in range(276):
        shade.putpixel((0, y), round(34 * abs(y / 276 - 0.45)))
    p.im = ImageChops.add(p.im, Image.merge("RGBA", [shade.resize(p.im.size)] * 3 + [Image.new("L", p.im.size, 0)]))
    p.d = ImageDraw.Draw(p.im)
    for y in (74, 156, 234):
        p.line([(4, y), (196, y)], 3, (240, 92, 58))
    p.text(100, 40, "ESC-SPORT", 25, (246, 236, 96), CAL_B)
    p.icon("fuel", 20, 198, 34, (236, 238, 242))
    return p.done()


def plate(w, h):
    p = Pad(w, h)
    p.box(0.5, 0.5, w - 0.5, h - 0.5, 6, (150, 18, 22, 255), (96, 10, 14, 255), 1.6)
    return p.done()


def strip(w, h, col):
    p = Pad(w, h)
    p.box(0, 0, w, h, 4, col)
    return p.done()


# ------------------------------------------------------------------ the Countach: black, white marks, half a scale each
CW = (240, 240, 238)
COUNTACH = {
    "volt": [(10, -113), (12, -73), (14, -53), (16, -38)],
    "oilt": [(50, -121), (90, -74), (150, -35)],
    "fuel": [(0, -121), (0.25, -101), (0.5, -83), (0.75, -59), (1, -35)],
    "water": [(40, -121), (80, -83), (120, -36)],
    "oilp": [(0, -121), (5, -83), (10, -35)],
}


def countach(key):
    p = Pad(200, 200)
    p.disc(100, 100, 99, (26, 26, 27, 255), (52, 52, 54, 255), 2)
    p.disc(100, 100, 88, (31, 31, 32, 255), (46, 46, 48, 255), 1.6)
    # the scale's half is a shade darker, its edge runs straight down
    dark = Image.new("L", p.im.size, 0)
    ImageDraw.Draw(dark).ellipse([13 * Q, 13 * Q, 187 * Q, 187 * Q], fill=255)
    ImageDraw.Draw(dark).rectangle([120 * Q, 0, 200 * Q, 200 * Q], fill=0)
    p.im.paste((18, 18, 19, 255), (0, 0), dark)
    p.d = ImageDraw.Draw(p.im)
    pts, hx, hy, r = COUNTACH[key], 119, 123, 88
    red = (206, 48, 48)
    if key == "volt":
        p.band(hx, hy, r - 21, r - 1, -118, -73, red)
        p.band(hx, hy, r - 21, r - 1, -73, -50, CW)
        p.band(hx, hy, r - 21, r - 1, -50, -36, red)
        for v, s in ((10, "10"), (12, "12"), (14, "14"), (16, "16")):
            x, y = pol(hx, hy, r - 33, at(pts, v) + (3 if v == 10 else 0))
            p.text(x, y, s, 12.5, CW)
    else:
        big = [v for v, _ in pts]
        minor = {"oilt": [70, 110, 130], "fuel": [], "water": [50, 60, 70, 90, 100, 110], "oilp": [2.5, 6.67, 8.33]}[key]
        for v in minor:
            p.tick(hx, hy, at(pts, v), r - 20, r - 1, 1.6, (170, 170, 170))
        for v in big:
            thin = key == "fuel" and v in (0.25, 0.75)
            p.tick(hx, hy, at(pts, v), r - 21, r - 1, 1.8 if thin else 3.6, CW)
        if key in ("oilt", "water"):
            p.tick(hx, hy, pts[-1][1] - 3.4, r - 21, r - 1, 3.2, (220, 40, 40))
        for v, s in {"oilt": ((50, "50"), (90, "90"), (150, "150")), "fuel": ((0, "0"), (0.5, "1/2"), (1, "1")), "water": ((40, "40"), (80, "80"), (120, "120")), "oilp": ((0, "0"), (5, "5"), (10, "10"))}[key]:
            x, y = pol(hx, hy, r - 37, at(pts, v))
            p.text(x + (3 if len(s) > 2 else 0), y, s, 14.5, CW)
    unit = {"volt": "volt", "oilt": "°C", "water": "°C", "oilp": "bar"}.get(key)
    if unit:
        p.text(98, 26, unit, 13, CW)
    p.icon({"volt": "battery", "oilt": "oil", "fuel": "fuel", "water": "temp", "oilp": "oil"}[key], 157, 100, 42, CW)
    return p.done()


# ------------------------------------------------------------------ the Focus: blue and white rings on black, red needles
FB, FW, FR = (62, 92, 196), (246, 248, 252), (226, 20, 30)
F_RPM = [(v, -127.3 + v * 32.35) for v in range(9)]
F_MPH = [(v, -131.0 + v * 1.4495) for v in range(0, 181, 20)]
FK = 3.25  # drawn pixels a millimetre


def focus_ring(p, x, y, r, pts, step, minor, red=None):
    a0, a1 = pts[0][1], pts[-1][1]
    p.arc(x, y, r, a0, a1, 3.2, FW)
    if red:
        p.arc(x, y, r, at(pts, red), a1, 3.4, FR)
    p.band(x, y, r - 12, r - 4, a0, a1, FB)
    if red:
        p.band(x, y, r - 13, r - 1.6, at(pts, red), a1, FR)
    v, top = 0, pts[-1][0]
    while v <= top + 1e-6:
        big = abs(v / step - round(v / step)) < 1e-6
        a = at(pts, v)
        p.tick(x, y, a, r - (19 if big else 13), r - 2, 3.4 if big else 1.8, FW if big else (0, 0, 0))
        v += minor


def soft(w, h, shapes, blur):
    """black with soft edges: over the model's own dial without a border of its own"""
    m = Image.new("L", (round(w * 2), round(h * 2)), 0)
    d = ImageDraw.Draw(m)
    for s in shapes:
        if s[0] == "disc":
            d.ellipse([2 * (s[1] - s[3]), 2 * (s[2] - s[3]), 2 * (s[1] + s[3]), 2 * (s[2] + s[3])], fill=255)
        else:
            d.rounded_rectangle([2 * v for v in s[1:5]], radius=2 * s[5], fill=255)
    return m.filter(ImageFilter.GaussianBlur(blur * 2)).resize((round(w), round(h)), Image.LANCZOS)


FOCUS_W, FOCUS_H = 1012, 430
FC = (506, 0)  # x of the car's middle in the drawing; y grows down the dash


def fxy(x, y):
    """millimetres on the binnacle's plane (right, up from the big dials' middles) -> drawing"""
    return 506 + x * FK, 262 - y * FK


def focus_main():
    w, h = FOCUS_W, FOCUS_H
    (rx, ry), (sx, sy) = fxy(-104.1, 0), fxy(102.8, 0.6)
    p = Pad(w, h, (0, 0, 0, 255))
    R = 41.5 * FK
    focus_ring(p, rx, ry, R, F_RPM, 1, 0.25, 6.8)
    for v in range(1, 9):
        x, y = pol(rx, ry, R - 34, F_RPM[v][1])
        p.text(x, y, str(v), 27, FW)
    p.text(rx - 78, ry + 62, "x1000", 11, FW)
    p.text(rx - 78, ry + 74, "rpm", 11, FW)
    focus_ring(p, sx, sy, R, F_MPH, 20, 5)
    for v in range(20, 181, 20):
        x, y = pol(sx, sy, R - 35, at(F_MPH, v))
        p.text(x, y, str(v), 21, FW)
    p.text(sx - 84, sy + 66, "MPH", 11, FW)
    r2 = R * 0.555
    p.arc(sx, sy, r2, at(F_MPH, 30 / 1.609), at(F_MPH, 270 / 1.609), 1.8, FR)
    for v in range(30, 271, 10):
        a = at(F_MPH, v / 1.609)
        p.tick(sx, sy, a, r2 - (0 if v % 30 else 1), r2 + (4 if v % 30 else 7), 1.5, FR)
        if v % 30 == 0:
            x, y = pol(sx, sy, r2 + 15, a)
            p.text(x, y, str(v), 9.5, FR)
    # fuel and water: a quarter each
    (fx, fy), (tx, ty) = FUEL_HUB, WATER_HUB
    q = FQ * FK
    for hx, hy, a0, a1, red in ((fx, fy, 0, 90, (80, 90)), (tx, ty, -90, 0, (-9, 0))):
        p.arc(hx, hy, q, a0, a1, 4, FW)
        p.band(hx, hy, q - 13, q - 5, a0, a1, FB)
        p.band(hx, hy, q - 15, q - 3, red[0], red[1], FR)
        for i in range(9):
            a = a0 + (a1 - a0) * i / 8
            p.tick(hx, hy, a, q - (18 if i == 4 else 14), q - 3, 5 if i == 4 else 2, FW if i == 4 else (0, 0, 0))
    p.text(fx - 13, fy - q + 14, "F", 22, FW)
    p.text(fx + q - 27, fy + 13, "E", 22, FW)
    p.icon("fuel", fx + q * 0.42, fy - q * 0.42, 34, FW)
    p.text(tx - q + 27, ty + 13, "C", 22, FW)
    p.text(tx + 13, ty - q + 14, "H", 22, FW)
    p.icon("temp", tx - q * 0.42, ty - q * 0.42, 34, FW)
    # the screen: blue, brighter to the bottom; its words and numbers are the game's
    (x0, y0), (x1, y1) = SCREEN_BOX
    grad = Image.new("RGBA", (1, 64))
    for i in range(64):
        t = (i / 63) ** 1.5
        grad.putpixel((0, i), (round(4 + 54 * t), round(6 + 86 * t), round(14 + 160 * t), 255))
    p.im.paste(grad.resize((round((x1 - x0) * Q), round((y1 - y0 - 28) * Q))), (round(x0 * Q), round(y0 * Q)))
    p.d = ImageDraw.Draw(p.im)
    cx = (x0 + x1) / 2
    p.text(cx - 12, y0 + 38, "Speed", 17, FW)
    # the little car seen from above, on the right
    bx, by = x1 - 34, (y0 + y1) / 2 - 12
    p.box(bx - 15, by - 34, bx + 15, by + 34, 11, (232, 236, 244, 255), (90, 100, 130, 255), 1)
    p.box(bx - 11.5, by - 18, bx + 11.5, by - 8, 4, (24, 28, 40, 255))
    p.box(bx - 11, by - 6, bx + 11, by + 16, 3, (206, 212, 224, 255))
    p.box(bx - 11, by + 18, bx + 11, by + 25, 3, (24, 28, 40, 255))
    im = p.done()
    x0, y0, x1, y1 = SCREEN_BOX[0] + SCREEN_BOX[1]
    display = im.crop(tuple(round(v) for v in (x0 - 8, y0 - 8, x1 + 8, y1 + 8)))
    display.putalpha(soft(display.width, display.height, [("box", 2, 3, display.width - 2, display.height - 3, 6)], 2.2))
    im.putalpha(soft(w, h, [("disc", rx, ry, R + 13), ("disc", sx, sy, R + 13), ("box", fx - 30, fy - q - 9, tx + 30, fy + 27, 16)], 2.2))
    return im, display


def focus_pod(lo, hi, unit, icon):
    """32 x 21 mm, only the top of the dial shows"""
    p = Pad(200, 130, (0, 0, 0, 255))
    hx, hy, r = 100, 121, 112
    p.arc(hx, hy, r, -48, 48, 5.5, FW)
    p.band(hx, hy, r - 21, r - 7, -48, 48, FB)
    p.band(hx, hy, r - 25, r - 4, 43.5, 48.5, FR)
    for i in range(9):
        a = -48 + 12 * i
        big = i in (0, 4)
        if i < 8:
            p.tick(hx, hy, a, r - (28 if big else 22), r - 5, 7 if big else 3, FW if big else (0, 0, 0))
    p.text(34, 105, lo, 25, FW)
    p.text(166, 105, hi, 25, FW)
    if icon == "turbo":  # (a snail: the housing, the wheel in it and the pipe out)
        p.disc(82, 64, 11.5, (0, 0, 0, 255), FW, 3.4)
        p.disc(82, 64, 4, FW)
        p.line([(82, 52.6), (100, 52.6), (100, 59)], 3.4, FW)
        p.line([(72, 58), (66, 58)], 3.2, FW)
    else:
        p.icon(icon, 84, 62, 34, FW)
    p.text(120, 62, unit, 19, FW)
    im = p.done()
    im.putalpha(soft(200, 130, [("box", 3, 3, 197, 127, 14)], 1.5))
    return im


# where the small ones sit on the binnacle's plane, in millimetres (tools: measured from the model's own picture)
FUEL_HUB, WATER_HUB, FQ = fxy(-26.6, -26.2), fxy(27.2, -26.6), 22.6
SCREEN_BOX = (fxy(-41, 65.5), fxy(41, 19.5))


# ------------------------------------------------------------------ the Chirons: two dark screens beside the big dial
KC = 2.9  # drawn pixels per pixel of the model's own picture
CX0, CX1, CY0, CY1 = 158, 330, 12, 178  # the left screen in that picture (y upwards)
DX0, DX1 = 339, 507
ICE, BLUE, DIM = (236, 242, 255), (52, 74, 236), (118, 142, 226)


def cl(px, py):
    return (px - CX0) * KC, (CY1 - py) * KC


def cr(px, py):
    return (px - DX0) * KC, (CY1 - py) * KC


def dark(w, h):
    g = Image.new("RGBA", (1, 64))
    for i in range(64):
        t = i / 63
        g.putpixel((0, i), (round(7 + 3 * t), round(9 + 5 * t), round(15 + 11 * t), 255))
    p = Pad(w, h)
    p.im = g.resize(p.im.size)
    p.d = ImageDraw.Draw(p.im)
    return p


def fade_arc(p, x, y, r0, r1, a0, a1, col, dim):
    n = 90
    for i in range(n):
        t = i / n
        c = tuple(round(dim[k] + (col[k] - dim[k]) * t) for k in range(3)) + (255,)
        p.band(x, y, r0, r1, a0 + (a1 - a0) * t, a0 + (a1 - a0) * (t + 1.5 / n), c)


C_REV = (285, 58.5)
C_PS = (285, 66)


def chiron_left():
    w, h = (CX1 - CX0) * KC, (CY1 - CY0) * KC
    p = dark(w, h)
    x, y = cl(*C_REV)
    fade_arc(p, x, y, 88 * KC, 100 * KC, -62, 0, (44, 58, 214), (9, 12, 24))
    p.arc(x, y, 88 * KC, -90, 0, 2.2, DIM)
    p.arc(x, y, 88 * KC, -40, 0, 2.6, ICE)
    for i in range(17):
        a = -90 + 90 * i / 16
        big = i % 4 == 0
        p.tick(x, y, a, (81 if big else 85) * KC, 88 * KC, 3 if big else 1.6, ICE if big else DIM)
    for v in (0, 2, 4, 6, 8):
        a = -90 + 11.25 * v
        tx, ty = pol(x, y, 94.5 * KC, min(a, -2.6))
        p.text(tx, ty, str(v), 27, ICE, CAL_BI)
    tx, ty = cl(191, 44)
    p.text(tx + 6, ty, "x1000 1/min", 15, DIM, CAL_I)
    x, y = cl(*C_PS)
    fade_arc(p, x, y, 57 * KC, 72 * KC, -60, 0, (38, 50, 190), (9, 12, 24))
    p.arc(x, y, 57 * KC, -90, 0, 2, DIM)
    p.arc(x, y, 57 * KC, -30, 0, 2.4, ICE)
    for i in range(16):
        a = -90 + 90 * i / 15
        big = i % 5 == 0
        p.tick(x, y, a, (51 if big else 54.5) * KC, 57 * KC, 2.6 if big else 1.4, ICE if big else DIM)
    for v in (0, 500, 1000, 1500):
        a = -90 + 90 * v / 1500
        tx, ty = pol(x, y, 65 * KC, a if v < 1500 else -9)
        p.text(tx, ty, str(v), 21, ICE, CAL_BI)
    tx, ty = cl(216, 57)
    p.text(tx, ty, "PS", 15, DIM, CAL_I)
    # oil (below) and fuel (above) along the big dial's edge
    for a, b, bend in (((305, 65), (297, 109), -3.2), ((296.5, 115), (302, 155), -2.6)):
        pts = []
        for i in range(21):
            t = i / 20
            pts.append(cl(a[0] + (b[0] - a[0]) * t + bend * 4 * t * (1 - t) / 2, a[1] + (b[1] - a[1]) * t))
        p.line(pts, 2.4, DIM)
        for i in range(0, 21, 2):
            ex, ey = pts[i]
            p.line([(ex - (12 if i % 10 == 0 else 7), ey), (ex, ey)], 2 if i % 10 == 0 else 1.2, ICE if i % 10 == 0 else DIM)
    for s, px, py in (("150", 286, 108), ("100", 285, 88), ("50", 291, 67), ("1", 293, 154), ("1/2", 287, 136), ("0", 289, 117)):
        tx, ty = cl(px, py)
        p.text(tx, ty, s, 15, ICE, CAL_BI)
    tx, ty = cl(288.5, 98)
    p.icon("oil", tx, ty, 24, DIM)
    tx, ty = cl(290.5, 126.5)
    p.icon("fuel", tx, ty, 19, DIM)
    # a fine line above the two counters
    p.line([cl(198 + i * 5.2, 48 + 9 * math.sin(i / 19 * math.pi / 2)) for i in range(20)], 1.6, (60, 74, 160))
    for s, px in (("Total", 226), ("Trip", 283)):
        tx, ty = cl(px, 39)
        p.text(tx, ty, s, 16, DIM, CAL_I)
    return p.done()


def chiron_right():
    w, h = (DX1 - DX0) * KC, (CY1 - CY0) * KC
    p = dark(w, h)
    p.line([cr(366 + i * 5.2, 57 - 9 * (i / 19) ** 2) for i in range(20)], 1.6, (60, 74, 160))
    p.line([cr(366 + i * 3.6, 96) for i in range(20)], 1.2, (40, 50, 110))
    p.icon("fuel", 104, cr(0, 30)[1], 26, DIM)
    return p.done()


def cut(im, mask, x0, x1):
    """to the outline of the model's own screen"""
    m = Image.open(mask).convert("L")
    m = m.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.MinFilter(9))
    y0 = CY0 * 2
    m = m.crop((x0 * 2, y0, x1 * 2, CY1 * 2)).transpose(Image.FLIP_TOP_BOTTOM).resize(im.size, Image.LANCZOS)
    m = m.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.GaussianBlur(1.6))
    im.putalpha(ImageChops.multiply(im.getchannel("A"), m))
    return im


# ------------------------------------------------------------------ the sheets and the table
class Sheet:
    def __init__(self, name, w, h):
        self.name, self.im = name, Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.x = self.y = self.row = 0

    def put(self, im):
        if self.x + im.width > self.im.width:
            self.x, self.y, self.row = 0, self.y + self.row + 2, 0
        assert self.y + im.height <= self.im.height and self.x + im.width <= self.im.width, (self.name, self.x, self.y, im.size)
        r = (self.x, self.y, im.width, im.height)
        self.im.paste(im, r[:2])
        self.x += im.width + 2
        self.row = max(self.row, im.height)
        return r


def bleed(im):
    """the colour goes on under the see-through edge, so no dark or light rim shows when it is drawn small"""
    a = im.getchannel("A")
    back = im.copy()
    for _ in range(4):
        blur = back.filter(ImageFilter.GaussianBlur(2))
        solid = blur.getchannel("A").point(lambda v: 255 if v > 3 else 0)
        lift = blur.convert("RGB")
        near = Image.composite(lift, back.convert("RGB"), ImageChops.subtract(solid, a.point(lambda v: 255 if v > 0 else 0)))
        back = near.convert("RGBA")
        back.putalpha(ImageChops.lighter(a, solid.point(lambda v: 1 if v else 0)))
    out = back.convert("RGB").convert("RGBA")
    out.putalpha(a)
    return out


def flat(pts):
    return [v for p in pts for v in p]


def lua(v):
    if isinstance(v, dict):
        return "{ " + ", ".join(f"{k} = {lua(x)}" for k, x in v.items() if x is not None) + " }"
    if isinstance(v, (list, tuple)):
        return "{ " + ", ".join(lua(x) for x in v) + " }"
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, str):
        return '"' + v + '"'
    return f"{v:.4f}".rstrip("0").rstrip(".") if isinstance(v, float) else str(v)


def make(mask):
    os.makedirs(OUT, exist_ok=True)
    cars, sheets = {}, {}
    # Gallardos
    s = sheets["own_gallardo"] = Sheet("own_gallardo", 1024, 512)
    face = {k: s.put(gallardo_small(k)) for k in SMALL}
    scr = s.put(gallardo_screen())
    ndl = s.put(needle(82, 26, 6.4, 4.4, (30, 32, 36, 255), 0, None, light=(226, 40, 36)))
    cap = s.put(needle(1, 1, 1, 1, (0, 0, 0, 0), 22, (40, 43, 50, 255), (66, 70, 78, 255)))
    lcd = s.put(plate(138, 50))
    bar = s.put(strip(400, 34, (6, 6, 8, 255)))
    # the LP560's own sheet: the same places, other colours, so the light one can stand in for it until it is uploaded
    k = sheets["own_lp560"] = Sheet("own_lp560", 1024, 512)
    same = [k.put(gallardo_small(q, True)) for q in SMALL] + [k.put(gallardo_screen()), k.put(needle(82, 26, 6.4, 4.4, (226, 48, 30, 255), 0, None)), k.put(needle(1, 1, 1, 1, (0, 0, 0, 0), 22, (30, 31, 34, 255), (74, 78, 86, 255))),
                                                              k.put(plate(138, 50)), k.put(strip(400, 34, (6, 6, 8, 255)))]
    assert same == list(face.values()) + [scr, ndl, cap, lcd, bar]
    bind = {"oilp": "oilBar", "oilt": "oilC", "volt": "volt", "fuel": "fuel", "water": "waterC"}

    def small(k, at_, f, roll, w):
        return {"at": at_, "face": f, "roll": roll, "w": w, "h": w, "gap": 1.5, "src": face[k], "needles": [{"src": ndl, "cap": cap, "x": 100, "y": 135, "bind": bind[k], "pts": flat(SMALL[k][0])}]}

    TXT = (236, 238, 242)
    for car, dy, dz, pods in (
        ("lambrini_lp570", 0.0, 0.0, [("oilp", (0.2803, 0.0583, -0.4405), (0, 0.3072, 0.9516), 0.0514), ("oilt", (0.3607, 0.0586, -0.441), (0, 0.3041, 0.9526), 0.0504), ("volt", (0.4413, 0.0586, -0.4406), (0, 0.3072, 0.9516), 0.051)]),
        ("lambrini_lp560", -0.0172, -0.0257, [("volt", (0.2846, 0.0517, -0.4538), (0, 0.3903, 0.9207), 0.0524), ("oilt", (0.3656, 0.0519, -0.4535), (0, 0.3903, 0.9207), 0.0524), ("oilp", (0.4466, 0.0517, -0.4538), (0, 0.3903, 0.9207), 0.0524)]),
    ):
        panels = [small(k, a, f, 0, w) for k, a, f, w in pods]
        panels.append(small("fuel", (-0.1464, -0.0048 + dy, -0.1823 + dz), (0.0044, 0.5177, 0.8555), 1.9, 0.0366))
        panels.append(small("water", (0.1463, -0.0048 + dy, -0.1823 + dz), (-0.0044, 0.5177, 0.8555), -1.9, 0.037))
        panels.append({"at": (0.0007, 0.0304 + dy, -0.2192 + dz), "face": (0, 0.6177, 0.7864), "roll": 0, "w": 0.0623, "h": 0.0861, "gap": 4.2, "src": scr, "screen": True, "wake": "up",
                       "texts": [(14, 115, 172, 34, "outside", TXT, "SourceSansBold", "r"), (44, 196, 142, 34, "range", TXT, "SourceSansBold", "r"), (6, 255, 188, 34, "gears", TXT, "SourceSansBold", "m")]})
        panels.append({"at": (0, 0.0649 - 0.0172 * (0 if car.endswith("560") else -1), -0.2781 + 0.0257 * (0 if car.endswith("560") else 1)), "face": (0, 0.4002, 0.9164), "roll": 0, "w": 0.152, "h": 0.0129, "gap": 1.5, "src": bar, "screen": True,
                       "lamps": {k: (90 + 82 * i, 500, 820) for i, k in enumerate(["left", "tc", "engine", "high", "low", "hand", "abs", "oil", "battery", "airbag", "right"])}})
        cars[car] = {**({"pic": "own_lp560", "was": "own_gallardo"} if car.endswith("560") else {"pic": "own_gallardo"}), "hide": [3], "pale": True, "panels": panels, "dials": [
            {"n": 1, "src": lcd, "x": 0.5, "y": 0.8, "w": 0.35, "h": 0.128, "color": (255, 186, 110), "top": "clock", "low": "date"},
            {"n": 2, "src": lcd, "x": 0.5, "y": 0.8, "w": 0.35, "h": 0.128, "color": (255, 186, 110), "top": "trip", "low": "odo"}]}
    # Countach
    s = sheets["own_countach"] = Sheet("own_countach", 1024, 512)
    face = {k: s.put(countach(k)) for k in COUNTACH}
    ndl = s.put(needle(74, 3, 6, 3.6, (240, 172, 30, 255), 0, None))
    cars["lambrini_countach"] = {"pic": "own_countach", "panels": [
        {"at": a, "face": f, "roll": 0, "w": w, "h": w, "gap": 1.5, "src": face[k], "needles": [{"src": ndl, "x": 119, "y": 123, "bind": bind[k], "pts": flat(COUNTACH[k])}]}
        for k, a, f, w in (("volt", (-0.2343, 0.0322, -0.1917), (-0.009, 0.1833, 0.983), 0.0446), ("oilt", (-0.1755, 0.033, -0.1913), (-0.009, 0.1833, 0.983), 0.0462), ("oilp", (-0.0005, 0.0454, -0.1921), (-0.009, 0.1833, 0.983), 0.0452), ("water", (0.1756, 0.0331, -0.1909), (-0.0018, 0.1846, 0.9828), 0.0445), ("fuel", (0.2342, 0.0334, -0.1908), (-0.0018, 0.1846, 0.9828), 0.0446))
    ] + [{"at": (-0.0005, 0.024, -0.1881), "face": (-0.009, 0.1833, 0.983), "roll": 0, "w": 0.1, "h": 0.012, "gap": 3, "size": (400, 48),  # beside the oil gauge's foot
          "lamps": {"left": (120, 500, 900), "high": (240, 500, 850), "hand": (760, 500, 850), "right": (880, 500, 900)}}]}
    for k, lamp in ((0, "battery"), (2, "oil"), (4, "fuel")):  # each over its gauge's own white symbol
        cars["lambrini_countach"]["panels"][k]["lamps"] = {lamp: (770, 500, 190)}
    # Focus
    s = sheets["own_focus"] = Sheet("own_focus", 1024, 1024)
    main, display = focus_main()
    main, display = s.put(main), s.put(display)
    pods = {"oilt": s.put(focus_pod("120", "300", "°F", "oil")), "boost": s.put(focus_pod("0", "30", "psi", "turbo")), "oilp": s.put(focus_pod("0", "70", "psi", "oil"))}
    big = s.put(needle(118, 20, 9, 4, (236, 26, 36, 255), 17, (16, 16, 18, 255), (40, 40, 44, 255), light=(255, 120, 120)))
    lit = s.put(needle(64, 6, 7, 3.4, (236, 26, 36, 255), 10, (16, 16, 18, 255), (40, 40, 44, 255)))
    pod = s.put(needle(92, 4, 9, 4.6, (236, 26, 36, 255), 0, None))
    (rx, ry), (sx, sy) = fxy(-104.1, 0), fxy(102.8, 0.6)
    (x0, y0), (x1, y1) = SCREEN_BOX
    cx = (x0 + x1) / 2 - 12
    WH = (246, 248, 252)
    deep = 31.5  # in front of the model's cluster glass (29 mm before the dials): a picture behind glass is not drawn at all
    c0 = (-0.0002, 0.0344 + (262 - FOCUS_H / 2) / FK / 1000 * 0.949, -0.2567 - (262 - FOCUS_H / 2) / FK / 1000 * 0.315)
    def on_dash(x, y):  # a point of the drawing -> metres in the car
        return ((x - 506) / FK / 1000 - 0.0002, 0.0344 + (262 - y) / FK / 1000 * 0.949, -0.2567 - (262 - y) / FK / 1000 * 0.315)

    bx, by = x0 - 8, y0 - 8  # (the display's own corner)
    cars["dearb_focus_rs"] = {"pic": "own_focus", "hide": [1, 2, 3], "panels": [
        {"at": on_dash((x0 + x1) / 2, (y0 + y1) / 2), "face": (0, 0.315, 0.949), "roll": 0, "w": display[2] / FK / 1000, "h": display[3] / FK / 1000, "gap": deep + 0.8, "src": display, "screen": True, "wake": "up",
         "texts": [(a - bx, b - by, *rest) for a, b, *rest in [(cx - 70, y0 + 72, 140, 46, "speed", WH, "ArialBold", "m"), (cx - 40, y0 + 104, 80, 15, "unit", WH, "ArialBold", "m"), (x0 + 6, y0 + 14, 76, 15, "outside", WH, "ArialBold", "l"), (cx - 46, y0 + 14, 92, 15, "trip", WH, "ArialBold", "m"), (x0 + 6, y1 - 13, 130, 17, "odo", WH, "ArialBold", "l"), (x1 - 80, y1 - 13, 76, 17, "clock", WH, "ArialBold", "r"), (x0 + 6, y0 + 72, 40, 34, "gear", WH, "ArialBold", "m")]]},
        {"at": c0, "face": (0, 0.315, 0.949), "roll": 0, "w": FOCUS_W / FK / 1000, "h": FOCUS_H / FK / 1000, "gap": deep, "src": main, "needles": [
            {"src": big, "x": rx, "y": ry, "bind": "rpm", "pts": flat([(v * 1000, a) for v, a in F_RPM])},
            {"src": big, "x": sx, "y": sy, "bind": "mph", "pts": flat(F_MPH)},
            {"src": lit, "x": FUEL_HUB[0], "y": FUEL_HUB[1], "bind": "fuel", "pts": [0, 90, 1, 0]},
            {"src": lit, "x": WATER_HUB[0], "y": WATER_HUB[1], "bind": "waterCH", "pts": [0, -90, 1, 0]}],
         "lamps": {"left": (round(1000 * (rx + 176) / 1012), 330, 75), "right": (round(1000 * (sx - 176) / 1012), 330, 75), **{k: (round(1000 * (rx + dx) / 1012), round(1000 * (ry + dyy) / FOCUS_H), 62) for k, dx, dyy in (("engine", -44, 44), ("battery", -15, 56), ("oil", 15, 56), ("fuel", 44, 44), ("tc", -30, -52), ("tcoff", 30, -52))}, **{k: (round(1000 * (sx + dx) / 1012), round(1000 * (sy + dyy) / FOCUS_H), 56) for k, dx, dyy in (("hand", -30, 34), ("abs", 30, 34), ("airbag", 0, 48), ("high", -18, -36), ("low", 18, -36))}}},
        *({"at": a, "face": (-0.3612, 0.2769, 0.8904), "roll": -1.6, "w": 0.0322, "h": 0.0209, "gap": 8.0, "src": pods[k], "needles": [{"src": pod, "x": 100, "y": 121, "bind": b, "pts": pt}]}
          for k, a, b, pt in (("oilt", (0.3014, 0.1552, -0.3494), "oilF", [120, -48, 210, 0, 300, 48]), ("boost", (0.3428, 0.1547, -0.3324), "boostPsi", [0, -48, 30, 48]), ("oilp", (0.3844, 0.1556, -0.3158), "oilPsi", [0, -48, 70, 48])))]}
    # (28 Dec, seen in a Play: the wheel's middle has moved since these were measured; the three little ones on top
    # are drawn by CarScreens, in their pods)
    F = cars["dearb_focus_rs"]
    F["panels"] = F["panels"][:2]
    for q in F["panels"]:
        q["at"] = (q["at"][0], q["at"][1] - 0.0378, q["at"][2] + 0.0467)
    F["panels"][1]["w"], F["panels"][1]["h"] = F["panels"][1]["w"] * 0.972, F["panels"][1]["h"] * 0.972
    # Chirons
    s = sheets["own_chiron"] = Sheet("own_chiron", 1024, 1024)
    left, right = s.put(cut(chiron_left(), mask, CX0, CX1)), s.put(cut(chiron_right(), mask, DX0, DX1))
    def pointer(r0, r1, w, col):
        n = 2 * math.ceil(r1 + 3)
        p = Pad(n, n)
        p.poly([(n / 2 - w * 0.35, n / 2 - r0), (n / 2 + w * 0.35, n / 2 - r0), (n / 2 + w / 2, n / 2 - r1), (n / 2 - w / 2, n / 2 - r1)], col)
        im = p.done()
        return im.crop((n // 2 - 8, 0, n // 2 + 8, n // 2)), n
    # (only the outer end of these pointers shows: half their picture is kept, `half` turns it about the far middle)
    prev, _ = pointer(70 * KC, 99 * KC, 5.5, (255, 255, 255, 255))
    pps, _ = pointer(42 * KC, 70 * KC, 5, (255, 255, 255, 255))
    prev, pps = s.put(prev), s.put(pps)
    tri = Pad(16, 16)
    tri.poly([(15, 1), (1, 8), (15, 15)], (255, 255, 255, 255))
    tri = s.put(tri.done())
    ice, dim = (236, 242, 255), (150, 170, 240)
    (ax, ay), (bx, by) = cl(*C_REV), cl(*C_PS)
    def slide(pts):
        return flat([(v,) + cl(px, py) for v, px, py in pts])
    P0 = {"bugotti_chiron_pursport": ((-0.1074, 0.0196, -0.2224), (0.2823, 0.3518, 0.8925), (0.1073, 0.0181, -0.2242), (-0.2637, 0.3535, 0.8975)), "bugotti_chiron_supersport": ((-0.1073, 0.0188, -0.2297), (0.2832, 0.348, 0.8937), (0.1078, 0.0173, -0.2316), (-0.2628, 0.3498, 0.8992)), "bugotti_chiron": ((-0.1074, 0.02, -0.234), (0.2823, 0.3518, 0.8925), (0.1073, 0.0185, -0.2358), (-0.2637, 0.3535, 0.8975))}
    for car, (la, lf, ra, rf) in P0.items():
        cars[car] = {"pic": "own_chiron", "panels": [
            {"at": la, "face": lf, "roll": -4.2, "w": 0.125, "h": 0.1155, "gap": 5.6, "src": left, "screen": True, "wake": "left", "needles": [
                {"src": prev, "x": ax, "y": ay, "outer": 1, "bind": "rpm", "pts": [0, -90, 8000, 0]},
                {"src": pps, "x": bx, "y": by, "outer": 1, "bind": "power", "top": 1500, "pts": [0, -90, 1500, 0]}],
             "slides": [{"src": tri, "bind": "oilC", "pts": slide([(50, 305.5, 67), (100, 299, 88), (150, 297.8, 108)])}, {"src": tri, "bind": "fuel", "pts": slide([(0, 297.3, 116), (0.5, 297.4, 135), (1, 302.5, 154)])}],
             "texts": [(*[a + b for a, b in zip(cl(226, 28), (-75, 0))], 150, 30, "odo", ice, "SourceSansItalic", "m"), (*[a + b for a, b in zip(cl(283, 28), (-55, 0))], 110, 30, "trip", ice, "SourceSansItalic", "m")],
             "lamps": {k: (round(1000 * cl(px, py)[0] / 499), round(1000 * cl(px, py)[1] / 481), 60) for k, px, py in (("left", 257, 97), ("engine", 250, 70), ("oil", 264, 70), ("battery", 278, 70), ("tc", 257, 83.5), ("fuel", 271, 83.5), ("tcoff", 271, 97))}},
            {"at": ra, "face": rf, "roll": 3.8, "w": 0.1255, "h": 0.119, "gap": 5.6, "src": right, "screen": True, "wake": "right",
             "texts": [(*cr(372, 136), 150, 46, "clock", ice, "SourceSansItalic", "m"), (*cr(372, 112), 150, 30, "outside", dim, "SourceSansItalic", "m"), (*cr(362, 30), 210, 30, "range", ice, "SourceSansItalic", "m")],
             "lamps": {k: (round(1000 * cr(px, py)[0] / 487), round(1000 * cr(px, py)[1] / 481), 60) for k, px, py in (("right", 420, 78), ("hand", 372, 78), ("abs", 388, 78), ("airbag", 404, 78), ("high", 440, 78), ("low", 456, 78))}}]}
    # the Veyrons turn their model's own needles; the window under the rev counter's hub shows the gear and the lamps
    for car, a, f in (("bugotti_veyron", (0.001, 0.0337, -0.2241), (0, 0.3105, 0.9506)), ("bugotti_veyron_sport", (0.0037, 0.0297, -0.1901), (0, 0.2749, 0.9615)), ("bugotti_veyron_top", (0.005, 0.0301, -0.1848), (0, 0.2748, 0.9615))):
        cars[car] = {"panels": [{"at": a, "face": f, "roll": 0, "w": 0.044, "h": 0.03, "gap": 2.5, "size": (220, 150), "screen": True,
                                 "texts": [(70, 78, 80, 66, "gear", ice, "SourceSansSemibold", "m"), (30, 133, 160, 24, "odo", ice, "SourceSansSemibold", "m")],
                                 "lamps": {"left": (90, 130, 190), "high": (254, 130, 170), "low": (418, 130, 170), "hand": (582, 130, 170), "abs": (746, 130, 170), "right": (910, 130, 190), "engine": (90, 430, 170), "tc": (235, 430, 170), "oil": (90, 690, 170), "airbag": (765, 430, 170), "battery": (910, 430, 170), "fuel": (910, 690, 170)}}]}
    # cars with a new inside and needles of their own (tools/cabins): only their warning lamps; written by tools/cabins/rhd_hooks.py
    new = os.path.join(HERE, "own_dials_cabins.json")
    if os.path.exists(new):
        cars.update(json.load(open(new, encoding="utf-8")))
    for name, s in sheets.items():
        im = s.im
        used = s.y + s.row
        if used <= im.height // 2:
            im = im.crop((0, 0, im.width, im.height // 2))
            if used <= im.height // 2:
                im = im.crop((0, 0, im.width, im.height // 2))
        s.im = bleed(im)
        s.im.save(os.path.join(OUT, name + ".png"))
        print(name, s.im.size, "used", used)
    return cars, sheets


def write(cars):
    out = ["-- Made by tools/moves/own_dials.py (27 Dec 2026): the small instruments of the cars that keep their model's own dials.",
           "-- Change the tool, not this file. client/OwnDials.lua builds them; the pictures' ids are in DashGauges/Live.lua (Live.IDS).",
           "-- at / face / w / h: metres from the steering wheel's middle, right / up / back; gap: millimetres in front of it",
           "return {"]
    for car, c in cars.items():
        out.append(f"\t{car} = {{")
        for k, v in c.items():
            if k in ("panels", "dials"):
                out.append(f"\t\t{k} = {{")
                out += [f"\t\t\t{lua(p)}," for p in v]
                out.append("\t\t},")
            else:
                out.append(f"\t\t{k} = {lua(v)},")
        out.append("\t},")
    out.append("}")
    with open(os.path.join(ROOT, "src", "client", "OwnDialsArt.lua"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")


SHOW = {"outside": "31.5 °C", "range": "412 km", "gears": "R N 1 2 3 4 5 6", "speed": "112", "unit": "km/h", "trip": "12.4 km", "odo": "018204 km", "clock": "21:45", "date": "27.12.2026", "gear": "4"}


def look(cars, sheets, path):
    rows = []
    for car, c in cars.items():
        if car in ("lambrini_lp560", "bugotti_chiron", "bugotti_chiron_supersport", "bugotti_veyron_sport", "bugotti_veyron_top"):
            continue
        sh = sheets[c["pic"]].im if "pic" in c else None
        for p in c["panels"]:
            x, y, w, h = p["src"] if "src" in p else (0, 0, *p["size"])
            im = Image.new("RGBA", (w, h), (90, 90, 96, 255) if "src" in p else (24, 24, 28, 255))
            if "src" in p:
                im.alpha_composite(sh.crop((x, y, x + w, y + h)))
            for key, (lx, ly, ls) in p.get("lamps", {}).items():
                m = Image.open(os.path.join(OUT, "dash_lamps.png")).getchannel("A")
                i, q = LAMPS.index(key), max(6, round(ls / 1000 * h))
                m = m.crop((i % 8 * 64, i // 8 * 64, i % 8 * 64 + 64, i // 8 * 64 + 64)).resize((q, q), Image.LANCZOS)
                im.paste(Image.new("RGBA", (q, q), (255, 170, 40, 255)), (round(lx / 1000 * w - q / 2), round(ly / 1000 * h - q / 2)), m)
            for t in p.get("texts", []):
                f = ImageFont.truetype(CAL_B if "Arial" not in t[6] else ARIAL_B, round(t[3] * 0.8))
                ax = t[0] if t[7] == "l" else t[0] + t[2] if t[7] == "r" else t[0] + t[2] / 2
                ImageDraw.Draw(im).text((ax, t[1]), SHOW[t[4]], font=f, fill=tuple(t[5]), anchor=t[7] + "m")
            for n in p.get("needles", []):
                a = at(list(zip(n["pts"][::2], n["pts"][1::2])), n["pts"][0] + (n["pts"][-2] - n["pts"][0]) * 0.62)
                for part in ("src", "cap"):
                    if part not in n:
                        continue
                    nx, ny, nw, nh = n[part]
                    k = sh.crop((nx, ny, nx + nw, ny + nh))
                    if n.get("outer"):
                        full = Image.new("RGBA", (nh * 2, nh * 2), (0, 0, 0, 0))
                        full.paste(k, (nh - nw // 2, 0))
                        k = full
                    k = k.rotate(-a, Image.BICUBIC)
                    im.alpha_composite(k, (max(0, round(n["x"] - k.width / 2)), max(0, round(n["y"] - k.height / 2))), (max(0, -round(n["x"] - k.width / 2)), max(0, -round(n["y"] - k.height / 2))))
            for sl in p.get("slides", []):
                q = sl["pts"]
                nx, ny, nw, nh = sl["src"]
                im.alpha_composite(sh.crop((nx, ny, nx + nw, ny + nh)), (round(q[4]), round(q[5] - nh / 2)))
            rows.append(im.convert("RGB"))
    W = 1030
    o, x, y, rh = Image.new("RGB", (W, 2600), (50, 50, 54)), 0, 0, 0
    for im in rows:
        if x + im.width > W:
            x, y, rh = 0, y + rh + 6, 0
        o.paste(im, (x, y))
        x += im.width + 6
        rh = max(rh, im.height)
    o.crop((0, 0, W, y + rh)).save(path, quality=92)


if __name__ == "__main__":
    args = sys.argv[1:]
    mask = next((a for a in args if a.endswith("mask_chiron.png")), os.path.join(HERE, "chiron_screens_mask.png"))
    cars, sheets = make(mask)
    write(cars)
    if args and args[0] == "look":
        look(cars, sheets, args[1])

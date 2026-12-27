"""One small picture (512 x 256) with every warning lamp of the dashboards, white on nothing, 64 x 64 each: the usual road
car symbols, drawn here. DashGauges/Live.lua colours them (red, amber, green, blue) and knows the order.

    python tools/moves/dash_lamps.py [preview.png]
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "imports", "sync", "moves", "dash_lamps.png")
S = 8  # drawn 8 times as big
ORDER = ["left", "right", "high", "low", "hand", "brake", "tc", "tcoff", "fuel", "engine", "battery", "oil", "abs", "airbag", "belt", "temp",
         "cruise", "glow", "streak", "led"]


def cell():
    im = Image.new("L", (64 * S, 64 * S), 0)
    return im, ImageDraw.Draw(im)


def P(*xy):
    return [(xy[i] * S, xy[i + 1] * S) for i in range(0, len(xy), 2)]


def line(d, pts, w, fill=255):
    p = P(*pts)
    d.line(p, fill=fill, width=round(w * S), joint="curve")
    r = w * S / 2
    for x, y in (p[0], p[-1]):
        d.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def ring(d, cx, cy, r, w, a0=0, a1=360):
    d.arc([(cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S], a0, a1, fill=255, width=round(w * S))


def text(d, x, y, s, size, fill=255, sx=1.0):
    f = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", round(size * S))
    d.text((x * S, y * S), s, font=f, fill=fill, anchor="mm")


def wave(d, x0, x1, y, amp, n, w):
    pts = []
    for i in range(n * 8 + 1):
        t = i / (n * 8)
        pts += [x0 + (x1 - x0) * t, y + amp * math.sin(t * n * 2 * math.pi)]
    line(d, pts, w)


def arrow(flip):
    im, d = cell()
    x = (lambda v: 64 - v) if flip else (lambda v: v)
    d.polygon(P(x(5), 32, x(31), 9, x(31), 22, x(58), 22, x(58), 42, x(31), 42, x(31), 55), fill=255)
    return im


def lamp(high):
    im, d = cell()
    d.pieslice([26 * S, 12 * S, 74 * S, 52 * S], 90, 270, fill=255)
    d.rectangle([50 * S, 0, 64 * S, 64 * S], fill=0)
    d.chord([40 * S, 12 * S, 60 * S, 52 * S], -90, 90, fill=255)
    d.pieslice([31 * S, 17 * S, 69 * S, 47 * S], 90, 270, fill=0)
    d.rectangle([49.5 * S, 17 * S, 64 * S, 47 * S], fill=0)
    d.chord([43 * S, 16 * S, 60 * S, 48 * S], -90, 90, fill=255)
    d.chord([38 * S, 17 * S, 56 * S, 47 * S], -90, 90, fill=0)
    for i in range(5):
        y = 14 + i * 9
        line(d, (4, y, 22, y) if high else (4, y + 6, 22, y), 3.4)
    return im


def brackets(d):
    ring(d, 32, 32, 19, 4)
    ring(d, 32, 32, 28, 4, 130, 230)
    ring(d, 32, 32, 28, 4, -50, 50)


def hand():
    im, d = cell()
    brackets(d)
    text(d, 32.5, 32.5, "P", 27)
    return im


def brake():
    im, d = cell()
    brackets(d)
    line(d, (32, 21, 32, 34), 5)
    d.ellipse([29 * S, 39 * S, 35 * S, 45 * S], fill=255)
    return im


def skid(off):
    im, d = cell()
    k = 0 if not off else -7
    # the car from behind
    d.polygon(P(20, 18 + k, 24, 8 + k, 40, 8 + k, 44, 18 + k, 47, 22 + k, 47, 33 + k, 17, 33 + k, 17, 22 + k), fill=255)
    d.polygon(P(24.5, 18 + k, 27, 11.5 + k, 37, 11.5 + k, 39.5, 18 + k), fill=0)
    for x in (20, 39):
        d.rounded_rectangle([x * S, (23.5 + k) * S, (x + 5) * S, (27 + k) * S], radius=S, fill=0)
        d.rectangle([(x - 1) * S, (33 + k) * S, (x + 5) * S, (38 + k) * S], fill=255)
    # the two snaking tyre marks
    for x in (17, 37):
        pts = []
        for i in range(25):
            t = i / 24
            pts += [x + 4 + 5.0 * math.sin(t * 2 * math.pi), 42 + k + 15 * t]
        line(d, pts, 3.6)
    if off:
        d.rectangle([0, 53 * S, 64 * S, 64 * S], fill=0)
        text(d, 32, 57.5, "OFF", 15)
    return im


def fuel():
    im, d = cell()
    d.rounded_rectangle([13 * S, 8 * S, 39 * S, 54 * S], radius=3 * S, fill=255)
    d.rounded_rectangle([18 * S, 13 * S, 34 * S, 27 * S], radius=2 * S, fill=0)
    line(d, (9, 56, 43, 56), 4)
    line(d, (40, 32, 45, 33, 46.5, 38, 46.5, 46, 50, 49.5, 53.5, 46, 53.5, 25, 45, 14), 3.4)
    d.polygon(P(48, 22, 56, 24, 56, 32, 50, 31), fill=255)
    return im


def engine():
    im, d = cell()
    line(d, (24, 13, 42, 13), 4)
    line(d, (33, 13, 33, 20), 4)
    body = (17, 21, 41, 21, 46, 27, 51, 27, 51, 47, 45, 50, 27, 50, 20, 43, 17, 43)
    d.line(P(*body, 17, 21, 41, 21), fill=255, width=round(4.2 * S), joint="curve")
    line(d, (8, 25, 8, 41), 4)
    line(d, (8, 33, 17, 33), 4)
    line(d, (57, 30, 57, 46), 4.4)
    line(d, (51, 38, 57, 38), 4)
    return im


def battery():
    im, d = cell()
    d.rounded_rectangle([8 * S, 18 * S, 56 * S, 52 * S], radius=3 * S, outline=255, width=round(4 * S))
    d.rectangle([14 * S, 11 * S, 24 * S, 18 * S], fill=255)
    d.rectangle([40 * S, 11 * S, 50 * S, 18 * S], fill=255)
    line(d, (15, 35, 26, 35), 4)
    line(d, (38, 35, 49, 35), 4)
    line(d, (43.5, 29.5, 43.5, 40.5), 4)
    return im


def oil():
    im, d = cell()
    d.polygon(P(15, 29, 41, 29, 46, 33, 58, 25, 60, 29, 46, 46, 18, 46, 15, 43), fill=255)
    d.polygon(P(20, 33.5, 40, 33.5, 45, 37.5, 47.5, 37, 43.5, 41.8, 20, 41.8), fill=0)
    line(d, (24, 21, 34, 21), 4)
    line(d, (29, 21, 29, 29), 4)
    line(d, (15, 31, 6, 26, 5, 33, 15, 40), 3.6)
    d.ellipse([54.5 * S, 37 * S, 60.5 * S, 44 * S], fill=255)
    d.polygon(P(57.5, 32, 60, 39, 55, 39), fill=255)
    return im


def abs_():
    im, d = cell()
    brackets(d)
    text(d, 32, 32.5, "ABS", 14.5)
    return im


def airbag():
    im, d = cell()
    d.ellipse([9 * S, 6 * S, 20 * S, 17 * S], fill=255)
    line(d, (15, 24, 21, 42, 38, 44, 46, 56), 7)
    line(d, (19, 28, 30, 36), 4.6)
    ring(d, 41, 24, 14, 4)
    line(d, (10, 26, 15, 47, 24, 56), 4)
    return im


def belt():
    im, d = cell()
    d.ellipse([25 * S, 5 * S, 39 * S, 19 * S], fill=255)
    d.polygon(P(23, 22, 41, 22, 46, 28, 49, 44, 43, 45, 40, 33, 40, 57, 24, 57, 24, 33, 21, 45, 15, 44, 18, 28), fill=255)
    line(d, (22, 24, 42, 48), 4.4, 0)
    line(d, (45, 50, 53, 56), 4)
    return im


def temp():
    im, d = cell()
    line(d, (30, 8, 30, 34), 6)
    d.ellipse([24 * S, 30 * S, 36 * S, 42 * S], fill=255)
    for y in (11, 19, 27):
        line(d, (33, y, 43, y), 3.4)
    wave(d, 6, 22, 40, 2.4, 1, 3.4)
    wave(d, 38, 56, 40, 2.4, 1, 3.4)
    wave(d, 6, 56, 52, 2.6, 3, 3.4)
    return im


def cruise():
    im, d = cell()
    ring(d, 32, 36, 23, 4, 160, 380)
    for a in (180, 216, 252, 288, 324, 360):
        t = math.radians(a)
        line(d, (32 + 16 * math.cos(t), 36 + 16 * math.sin(t), 32 + 20 * math.cos(t), 36 + 20 * math.sin(t)), 2.8)
    line(d, (32, 38, 42, 24), 4.4)
    d.ellipse([28 * S, 34 * S, 36 * S, 42 * S], fill=255)
    d.polygon(P(44, 2, 56, 9, 44, 16), fill=255)
    line(d, (34, 9, 46, 9), 3.6)
    return im


def soft(kind):
    """light without an edge: a round glow, a long streak, an LED seen through its lens"""
    im = Image.new("L", (64 * S, 64 * S), 0)
    px = im.load()
    for y in range(64 * S):
        for x in range(64 * S):
            u, v = (x + 0.5) / (32 * S) - 1, (y + 0.5) / (32 * S) - 1
            if kind == "glow":
                a = max(0, 1 - math.hypot(u, v)) ** 2.2
            elif kind == "streak":
                a = max(0, 1 - abs(u)) ** 1.6 * (0.55 * math.exp(-((v * 6) ** 2)) + 0.45 * math.exp(-((v * 26) ** 2)))
            else:
                r = max(abs(u) ** 3.2 + abs(v) ** 3.2, 0) ** (1 / 3.2)
                a = min(1, max(0, (0.62 - r) / 0.04)) * (0.8 + 0.2 * math.exp(-4 * (u * u + v * v))) + 0.5 * max(0, 1 - r) ** 2
            px[x, y] = min(255, int(255 * a))
    return im


DRAW = {"left": lambda: arrow(False), "right": lambda: arrow(True), "high": lambda: lamp(True), "low": lambda: lamp(False), "hand": hand, "brake": brake,
        "tc": lambda: skid(False), "tcoff": lambda: skid(True), "fuel": fuel, "engine": engine, "battery": battery, "oil": oil, "abs": abs_, "airbag": airbag,
        "belt": belt, "temp": temp, "cruise": cruise, "glow": lambda: soft("glow"), "streak": lambda: soft("streak"), "led": lambda: soft("led")}

sheet = Image.new("L", (512, 256), 0)
for i, name in enumerate(ORDER):
    c = DRAW[name]().resize((64, 64), Image.LANCZOS)
    if name in ("glow", "streak", "led"):
        sheet.paste(c, (i % 8 * 64, i // 8 * 64))
    else:  # 3 px of air round a symbol, so its neighbour never bleeds in
        sheet.paste(c.resize((58, 58), Image.LANCZOS), (i % 8 * 64 + 3, i // 8 * 64 + 3))
out = Image.new("RGBA", sheet.size, (255, 255, 255, 0))
out.putalpha(sheet)
out.save(os.path.abspath(OUT), optimize=True)
print("wrote", os.path.abspath(OUT))
if len(sys.argv) > 1:
    COL = {"left": (60, 220, 90), "right": (60, 220, 90), "high": (60, 130, 255), "low": (60, 220, 90), "hand": (255, 50, 40), "brake": (255, 50, 40), "battery": (255, 50, 40), "oil": (255, 50, 40),
           "airbag": (255, 50, 40), "belt": (255, 50, 40), "temp": (255, 50, 40), "cruise": (60, 220, 90)}
    p = Image.new("RGB", (1024, 640), (14, 14, 16))
    for i, name in enumerate(ORDER):
        a = sheet.crop((i % 8 * 64, i // 8 * 64, i % 8 * 64 + 64, i // 8 * 64 + 64))
        c = Image.new("RGB", (128, 128), COL.get(name, (255, 170, 40)))
        p.paste(c, (i % 8 * 128, i // 8 * 160), a.resize((128, 128), Image.LANCZOS))
        c = Image.new("RGB", (18, 18), COL.get(name, (255, 170, 40)))
        p.paste(c, (i % 8 * 128 + 4, i // 8 * 160 + 132), a.resize((18, 18), Image.LANCZOS))
    p.save(sys.argv[1])

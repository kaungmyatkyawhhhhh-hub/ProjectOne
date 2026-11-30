"""Facade tiles for the Yangon malls (30 Nov 2026): Junction Square, Hledan Centre + M-Tower, Times City.
Drawn from the dated photos in build/landmarks/<junction_square|hledan_centre|times_city>/refs/ (Dec 2025 - Sep 2026;
see build/landmarks/malls_research.md).

  mall_junction_band   2 floors x 30 studs (each floor 15): white aluminium cladding over a teal glass strip window
                       with thin mullions (the Junction Square drum and main block)
  mall_carpark         2 decks x 30 studs (each deck 10): grey concrete spandrel, dark open deck, columns
  mall_hledan_panel    2 floors x 30 studs: silver-white aluminium panels with a row of small dark slots per floor
  mall_hledan_teal     2 floors x 30 studs: teal glass curtain wall in a grey grid (Hledan's low band)
  mall_mtower          2 floors x 24 studs: blue glass under a white diamond lattice (M-Tower)
  mall_times_band      2 floors x 30 studs: blue-green glass with a white band at every floor (Times City low blocks)
  mall_times_res       2 floors x 24 studs: white balcony edges with glass rails over dark blue glass (Times residences)
  mall_led             4 x 1: the Times office LED face, vertical light strips showing a soft picture

    cd tools/yangon/city && python landmark_textures_malls.py
"""
import os
import random

from PIL import Image, ImageDraw, ImageFilter

import landmark_textures as LT

S = LT.S
OUT = os.path.join(LT.HERE, "..", "..", "..", "imports", "textures", "malls")


def panel_joints(d, x0, y0, x1, y1, col, step_x, width=4):
    for x in range(x0, x1 + 1, step_x):
        d.rectangle([x - width // 2, y0, x + width // 2, y1], fill=col)


def strip_window(img, x0, y0, x1, y1, top, bottom, frame, step):
    d = ImageDraw.Draw(img)
    g = LT.vgrad(x1 - x0, y1 - y0, top, bottom)
    img.paste(g, (x0, y0))
    d = ImageDraw.Draw(img)
    # a soft sky streak
    streak = Image.new("RGB", (x1 - x0, y1 - y0), LT.mul(top, 1.25))
    m = Image.new("L", streak.size, 0)
    md = ImageDraw.Draw(m)
    for k in range(0, x1 - x0, 520):
        md.polygon([(k + 40, 0), (k + 200, 0), (k + 60, y1 - y0), (k - 100, y1 - y0)], fill=60)
    img.paste(streak, (x0, y0), m.filter(ImageFilter.GaussianBlur(14)))
    d = ImageDraw.Draw(img)
    for x in range(x0, x1 + 1, step):
        d.rectangle([x - 5, y0, x + 5, y1], fill=frame)
    d.rectangle([x0, y0, x1, y0 + 10], fill=frame)
    d.rectangle([x0, y1 - 10, x1, y1], fill=frame)


def junction_band():
    random.seed(21)
    WHITE = (232, 232, 228)
    img = LT.weather(Image.new("RGB", (S, S), WHITE), 14, 40)
    d = ImageDraw.Draw(img)
    fh = S // 2
    for f in range(2):
        y = f * fh
        # cladding: horizontal panel joints, vertical joints every 2.5 studs
        top_end = y + int(fh * 0.52)
        panel_joints(d, 0, y, S, top_end, LT.mul(WHITE, 0.86), S // 12, 4)
        d.rectangle([0, y + int(fh * 0.26) - 2, S, y + int(fh * 0.26) + 2], fill=LT.mul(WHITE, 0.86))
        # the teal strip window, a white sill under it
        strip_window(img, 0, top_end + 16, S, y + int(fh * 0.9), (96, 168, 170), (40, 96, 102), (196, 200, 200), S // 12)
        d = ImageDraw.Draw(img)
        d.rectangle([0, top_end, S, top_end + 16], fill=LT.mul(WHITE, 0.7))
        d.rectangle([0, y + int(fh * 0.9), S, y + int(fh * 0.9) + 26], fill=LT.mul(WHITE, 1.02))
        d.rectangle([0, y + int(fh * 0.9) + 26, S, y + int(fh * 0.9) + 40], fill=LT.mul(WHITE, 0.62))
    LT.save(LT.grain(img, 7), OUT, "mall_junction_band")


def carpark():
    random.seed(22)
    CON = (176, 174, 168)
    img = LT.weather(Image.new("RGB", (S, S), CON), 26, 20)
    d = ImageDraw.Draw(img)
    fh = S // 2
    for f in range(2):
        y = f * fh
        # the open deck: dark, the ceiling a little lighter with a strip light, parked car shapes far inside
        oy0, oy1 = y + int(fh * 0.36), y + fh
        d.rectangle([0, oy0, S, oy1], fill=(34, 34, 36))
        d.rectangle([0, oy0, S, oy0 + 40], fill=(70, 70, 72))
        for x in range(120, S, 340):
            d.rectangle([x, oy0 + 44, x + 140, oy0 + 56], fill=(220, 226, 230))
            if random.random() < 0.7:
                c = random.choice([(150, 150, 154), (200, 200, 204), (70, 74, 90), (120, 30, 30), (40, 40, 44)])
                d.rounded_rectangle([x - 40, oy1 - 170, x + 200, oy1 - 60], 30, fill=LT.mul(c, 0.55))
        # spandrel (the solid parapet band) with a darker drip edge
        d.rectangle([0, y, S, oy0], fill=CON)
        d.rectangle([0, oy0 - 18, S, oy0], fill=LT.mul(CON, 0.66))
        # columns
        for x in range(0, S + 1, S // 3):
            d.rectangle([x - 34, oy0, x + 34, oy1], fill=LT.mul(CON, 0.9))
            d.rectangle([x + 20, oy0, x + 34, oy1], fill=LT.mul(CON, 0.68))
    LT.save(LT.grain(img, 9), OUT, "mall_carpark")


def hledan_panel():
    random.seed(23)
    SIL = (214, 216, 218)
    img = LT.weather(Image.new("RGB", (S, S), SIL), 12, 30)
    d = ImageDraw.Draw(img)
    fh = S // 2
    for f in range(2):
        y = f * fh
        panel_joints(d, 0, y, S, y + fh, LT.mul(SIL, 0.82), S // 8, 6)
        d.rectangle([0, y + fh - 14, S, y + fh], fill=LT.mul(SIL, 0.72))
        d.rectangle([0, y + int(fh * 0.5) - 3, S, y + int(fh * 0.5) + 3], fill=LT.mul(SIL, 0.84))
        # a row of small slots (louvred windows) in the middle of every panel
        for i in range(8):
            cx = i * (S // 8) + S // 16
            x0, x1 = cx - 70, cx + 70
            y0, y1 = y + int(fh * 0.3), y + int(fh * 0.66)
            d.rectangle([x0 - 8, y0 - 8, x1 + 8, y1 + 8], fill=LT.mul(SIL, 0.7))
            LT.glass(img, x0, y0, x1, y1, (92, 120, 132), (36, 52, 62), (150, 154, 158), panes=1, fw=8, reveal=False)
            d = ImageDraw.Draw(img)
            for yy in range(y0 + 30, y1, 44):
                d.rectangle([x0, yy, x1, yy + 10], fill=(170, 174, 178))
    LT.save(LT.grain(img, 7), OUT, "mall_hledan_panel")


def hledan_teal():
    random.seed(24)
    img = Image.new("RGB", (S, S), (70, 140, 140))
    fh = S // 2
    for f in range(2):
        y = f * fh
        strip_window(img, 0, y, S, y + fh, (110, 186, 184), (44, 104, 108), (120, 126, 128), S // 8)
        d = ImageDraw.Draw(img)
        d.rectangle([0, y + int(fh * 0.5) - 6, S, y + int(fh * 0.5) + 6], fill=(120, 126, 128))
        d.rectangle([0, y + fh - 30, S, y + fh], fill=(140, 146, 148))
    LT.save(LT.grain(img, 6), OUT, "mall_hledan_teal")


def mtower():
    random.seed(25)
    img = LT.vgrad(S, S, (96, 150, 200), (40, 82, 140))
    d = ImageDraw.Draw(img)
    # glass panes per floor
    fh = S // 2
    for f in range(2):
        y = f * fh
        for x in range(0, S + 1, S // 6):
            d.rectangle([x - 4, y, x + 4, y + fh], fill=(60, 90, 120))
        d.rectangle([0, y + fh - 26, S, y + fh], fill=(54, 80, 110))
    # the white diamond lattice over the glass
    step = S // 2
    W = 30
    for k in range(-2, 4):
        x = k * step
        d.line([(x, 0), (x + S, S)], fill=(236, 240, 244), width=W)
        d.line([(x + S, 0), (x, S)], fill=(236, 240, 244), width=W)
    LT.save(LT.grain(img, 6), OUT, "mall_mtower")


def times_band():
    random.seed(26)
    img = Image.new("RGB", (S, S), (240, 240, 236))
    fh = S // 2
    for f in range(2):
        y = f * fh
        strip_window(img, 0, y + int(fh * 0.24), S, y + fh, (120, 170, 180), (50, 92, 108), (200, 204, 206), S // 10)
        d = ImageDraw.Draw(img)
        d.rectangle([0, y, S, y + int(fh * 0.24)], fill=(242, 242, 238))
        d.rectangle([0, y + int(fh * 0.24) - 12, S, y + int(fh * 0.24)], fill=(196, 198, 198))
    LT.save(LT.grain(img, 6), OUT, "mall_times_band")


def times_res():
    random.seed(27)
    img = Image.new("RGB", (S, S), (40, 62, 104))
    fh = S // 2
    for f in range(2):
        y = f * fh
        strip_window(img, 0, y + 150, S, y + fh, (70, 100, 150), (24, 40, 76), (40, 48, 64), S // 6)
        d = ImageDraw.Draw(img)
        # the balcony slab edge, white, and a glass rail on it
        d.rectangle([0, y, S, y + 150], fill=(244, 244, 240))
        d.rectangle([0, y + 150, S, y + 170], fill=(170, 172, 172))
        rail = Image.new("RGB", (S, 230), (170, 196, 210))
        img.paste(rail, (0, y + fh - 230), Image.new("L", rail.size, 70))
        d = ImageDraw.Draw(img)
        d.rectangle([0, y + fh - 236, S, y + fh - 226], fill=(220, 224, 226))
    LT.save(LT.grain(img, 6), OUT, "mall_times_res")


def led():
    random.seed(28)
    pic = Image.new("RGB", (S, S), (20, 30, 60))
    d = ImageDraw.Draw(pic)
    for _ in range(40):
        x, y, r = random.randint(0, S), random.randint(0, S), random.randint(200, 600)
        c = random.choice([(250, 120, 40), (240, 200, 60), (60, 160, 250), (230, 60, 120), (255, 255, 255)])
        for xx in (x - S, x, x + S):
            d.ellipse([xx - r, y - r, xx + r, y + r], fill=c)
    pic = pic.filter(ImageFilter.GaussianBlur(110))
    img = Image.new("RGB", (S, S), (14, 16, 20))
    m = Image.new("L", (S, S), 0)
    md = ImageDraw.Draw(m)
    n = 40
    for i in range(n):
        x = int((i + 0.5) * S / n)
        md.rectangle([x - 14, 0, x + 14, S], fill=255)
    img.paste(pic, (0, 0), m)
    LT.save(img, OUT, "mall_led")


if __name__ == "__main__":
    junction_band()
    carpark()
    hledan_panel()
    hledan_teal()
    mtower()
    times_band()
    times_res()
    led()
    LT.sheet(OUT, ["mall_junction_band", "mall_carpark", "mall_hledan_panel", "mall_hledan_teal", "mall_mtower", "mall_times_band", "mall_times_res", "mall_led"])
    print("ok")

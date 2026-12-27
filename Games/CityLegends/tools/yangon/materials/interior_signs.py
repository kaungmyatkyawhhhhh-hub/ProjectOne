"""interior_signs.py (2026-12-24): the pictures for Myanmar Plaza's 2026 inside (city/mc_int2026.py): two sheets of shop
sign bands (plain text only, no logos: names readable in the 2026 clips), the LED ribbon round the 1F void edge and the
magenta ribbon round the 3F edge.

    YANGON_SCALE=1to1 python interior_signs.py -> imports/interior_2026/{signs1,signs2,ribbon1,ribbon3}.png
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "city"))
os.environ.setdefault("YANGON_SCALE", "1to1")
import mc_int2026 as I26  # noqa: E402

OUT = os.path.join(HERE, "..", "..", "..", "imports", "interior_2026")
F = "C:/Windows/Fonts/"
FACE = {"The Coffee Bean & Tea Leaf": "georgiab.ttf", "L'OCCITANE EN PROVENCE": "georgiab.ttf", "FOREVER GEMS": "georgiab.ttf",
        "The Manhattan FISH MARKET": "georgiab.ttf", "Fragrance Gallery": "georgiab.ttf", "The Pizza Company": "georgiab.ttf",
        "Timberland": "georgiab.ttf", "CLINIQUE": "segoeui.ttf", "bossini": "calibrib.ttf", "crocs": "calibrib.ttf",
        "KFC": "ariblk.ttf", "UNDER ARMOUR": "ariblk.ttf", "THAI EXPRESS": "ariblk.ttf", "SKECHERS": "ariblk.ttf"}
SS = 2


def fit(d, box, text, rgb, face="arialbd.ttf", hmax=0.62, wmax=0.86, sx=1.0):
    """Text in the middle of box, as large as hmax / wmax of it allow; sx: how much the wall will stretch it sideways."""
    x0, y0, x1, y1 = box
    W, H = x1 - x0, y1 - y0
    size = int(H * hmax * 1.3)
    while size > 8:
        f = ImageFont.truetype(F + face, size)
        b = f.getbbox(text)
        if (b[2] - b[0]) / sx <= W * wmax and b[3] - b[1] <= H * hmax:
            break
        size -= 2
    b = f.getbbox(text)
    w, h = b[2] - b[0], b[3] - b[1]
    m = Image.new("L", (w + 8, h + 8), 0)
    ImageDraw.Draw(m).text((4 - b[0], 4 - b[1]), text, font=f, fill=255)
    if sx != 1.0:
        m = m.resize((max(1, int(m.width / sx)), m.height), Image.LANCZOS)
    d._image.paste(rgb, (int((x0 + x1) / 2 - m.width / 2), int((y0 + y1) / 2 - m.height / 2)), m)


def grad(im, box, a, b, vertical=False):
    x0, y0, x1, y1 = [int(v) for v in box]
    W, H = x1 - x0, y1 - y0
    g = Image.linear_gradient("L").resize((W, H)) if vertical else Image.linear_gradient("L").rotate(90, expand=True).resize((W, H))
    im.paste(Image.composite(Image.new("RGB", (W, H), b), Image.new("RGB", (W, H), a), g), (x0, y0))


def signs(floors):
    im = Image.new("RGB", (1024 * SS, 1024 * SS), (28, 28, 31))
    d = ImageDraw.Draw(im)
    for c, k in enumerate(floors):
        for u in range(12):
            text, bg, fg = I26.SHOPS.get((k, u), (None, I26.DK, None))
            x0, x1 = c * 512 * SS, (c + 1) * 512 * SS
            y0, y1 = u / 13 * 1024 * SS, (u + 1) / 13 * 1024 * SS
            d.rectangle((x0, y0, x1, y1), fill=bg)
            lum = 0.3 * bg[0] + 0.59 * bg[1] + 0.11 * bg[2]                  # a soft light from above, a lip below
            hi = tuple(min(255, int(v + (14 if lum < 128 else 6))) for v in bg)
            lo = tuple(int(v * 0.82) for v in bg)
            d.rectangle((x0, y0, x1, y0 + 5 * SS), fill=hi)
            d.rectangle((x0, y1 - 5 * SS, x1, y1), fill=lo)
            if text:
                fit(d, (x0, y0 + 5 * SS, x1, y1 - 5 * SS), text, fg, FACE.get(text, "arialbd.ttf"))
    if floors[0] == 2:                                                       # the black hanging floor signs
        for i, s in enumerate(I26.FLOOR_SIGNS):
            x0, y0 = i * 256 * SS, 12 / 13 * 1024 * SS
            d.rectangle((x0, y0, x0 + 256 * SS, 1024 * SS), fill=(20, 20, 23))
            fit(d, (x0, y0, x0 + 96 * SS, y0 + 26 * SS), "FLOOR", (236, 236, 238), "segoeui.ttf", 0.8)
            fit(d, (x0, y0 + 22 * SS, x0 + 96 * SS, 1022 * SS), s.split()[1], (250, 250, 250), "arialbd.ttf", 0.86)
            d.line((x0 + 104 * SS, y0 + 10 * SS, x0 + 104 * SS, 1016 * SS), fill=(120, 120, 126), width=2 * SS)
            for r, w in enumerate((120, 96)):                                # the small print's place, unreadable in the clips
                d.rectangle((x0 + 116 * SS, y0 + (22 + r * 22) * SS, x0 + (116 + w) * SS, y0 + (28 + r * 22) * SS), fill=(176, 178, 184))
    return im.resize((1024, 1024), Image.LANCZOS)


def ribbon1():
    """1F: an LED band of advert panels, light blue-white and near-black in turn (June 2026: a phone maker's series; since 27 Dec the mall's own words, no real product is advertised)."""
    im = Image.new("RGB", (1024 * SS, 1024 * SS))
    d = ImageDraw.Draw(im)
    rng = random.Random(5)
    H = 128 * SS
    for r in range(8):
        y0 = r * H
        cuts = [0, 380, 700, 1024] if r % 2 else [0, 330, 672, 1024]
        for i in range(3):
            x0, x1 = cuts[i] * SS, cuts[i + 1] * SS
            dark = (r + i) % 3 == 1
            if dark:
                grad(im, (x0, y0, x1, y0 + H), (14, 16, 30), (34, 40, 78))
            else:
                grad(im, (x0, y0, x1, y0 + H), (206, 226, 248), (150, 190, 240))
            cx = x0 + (x1 - x0) * (0.76 if i % 2 else 0.2)                  # the product: a plain slab on a slant
            for q in range(2):
                ox = (q * 58 - 20) * SS
                pts = [(cx + ox + a * SS, y0 + b * SS) for a, b in ((-34, 96), (6, 22), (44, 34), (6, 108))]
                d.polygon(pts, fill=(44, 72, 190) if not dark else (96, 110, 200))
                d.polygon([(px + 5 * SS, py - 5 * SS) for px, py in pts], fill=(92, 134, 232) if not dark else (150, 160, 236))
            tx = (x0 + (x1 - x0) * 0.02, x0 + (x1 - x0) * 0.56) if i % 2 else (x0 + (x1 - x0) * 0.47, x1 - 6 * SS)
            fg = (246, 248, 252) if dark else (24, 40, 104)
            fit(d, (tx[0], y0 + 24 * SS, tx[1], y0 + 76 * SS), "MYANMAR PLAZA" if not dark else "NEW PHONES", fg, "arialbd.ttf", 0.6, 0.9, 1.3)
            fit(d, (tx[0], y0 + 80 * SS, tx[1], y0 + 104 * SS), "Ground floor" if dark else "Phones and tablets", fg, "segoeui.ttf", 0.8, 0.8, 1.3)
        for x in cuts[1:-1]:
            d.rectangle(((x - 1) * SS, y0, (x + 1) * SS, y0 + H), fill=(10, 12, 18))
    return im.resize((1024, 1024), Image.LANCZOS)


def ribbon3():
    """3F: a magenta printed band with cyan screens: in the clips a school's adverts (Mar and June 2026); since 27 Dec the mall's own words, no real school is advertised."""
    im = Image.new("RGB", (1024 * SS, 1024 * SS))
    d = ImageDraw.Draw(im)
    H = 128 * SS
    MG, CY, TL = (222, 24, 132), (150, 222, 236), (20, 116, 122)
    rows = [[(0, 560, "M", ("MYANMAR PLAZA", "FOOD AND FUN ON 3F")), (560, 1024, "C", ("Story Time", "Drawing Club"))],
            [(0, 440, "T", ("Weekend Market", "")), (440, 1024, "M", ("Family Day", "EVERY SATURDAY ON 3F"))],
            [(0, 520, "C", ("Kids Play Corner", "")), (520, 1024, "M", ("MYANMAR PLAZA", "FOOD AND FUN ON 3F"))],
            [(0, 620, "M", ("Family Day", "")), (620, 1024, "T", ("Weekend Market", ""))]]
    for r in range(8):
        y0 = r * H
        for a, b, kind, (t1, t2) in rows[r % 4]:
            x0, x1 = a * SS, b * SS
            c = {"M": MG, "C": CY, "T": TL}[kind]
            grad(im, (x0, y0, x1, y0 + H), c, tuple(int(v * 0.86) for v in c))
            fg = (252, 250, 252) if kind != "C" else (30, 74, 112)
            if kind == "M":                                                  # the soft rounded cards beside the text
                for q in range(2):
                    d.rounded_rectangle((x0 + (22 + q * 52) * SS, y0 + (34 + q * 12) * SS, x0 + (62 + q * 52) * SS, y0 + (92 - q * 6) * SS), 8 * SS, fill=(250, 226, 238) if q else (255, 255, 255))
            tx0 = x0 + (130 * SS if kind == "M" else 14 * SS)
            face = "georgiab.ttf" if kind == "T" or "Family" in t1 else "arialbd.ttf"
            if kind == "C" and t2:
                m = (x0 + x1) / 2
                fit(d, (x0, y0 + 40 * SS, m, y0 + 98 * SS), t1, fg, "georgiab.ttf", 0.5, 0.86, 1.3)
                fit(d, (m, y0 + 40 * SS, x1, y0 + 98 * SS), t2, fg, "georgiab.ttf", 0.5, 0.86, 1.3)
            elif t2:
                fit(d, (tx0, y0 + 20 * SS, x1, y0 + 68 * SS), t1, fg, face, 0.8, 0.9, 1.3)
                fit(d, (tx0, y0 + 74 * SS, x1, y0 + 108 * SS), t2, fg, "arialbd.ttf", 0.72, 0.9, 1.3)
            else:
                fit(d, (tx0, y0 + 26 * SS, x1, y0 + 102 * SS), t1, fg, face, 0.62, 0.9, 1.3)
    return im.resize((1024, 1024), Image.LANCZOS)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for name, im in (("signs1", signs((0, 1))), ("signs2", signs((2, 3))), ("ribbon1", ribbon1()), ("ribbon3", ribbon3())):
        im.save(os.path.join(OUT, name + ".png"), optimize=True)
        print(name, os.path.getsize(os.path.join(OUT, name + ".png")))
    W = Image.new("RGB", (2048, 2048))
    for i, n in enumerate(("signs1", "signs2", "ribbon1", "ribbon3")):
        W.paste(Image.open(os.path.join(OUT, n + ".png")), ((i % 2) * 1024, (i // 2) * 1024))
    P = os.path.join(HERE, "..", "..", "..", "build", "materials", "interior_2026_signs.jpg")
    W.save(P, quality=88)

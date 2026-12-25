"""shop_sign_atlas.py (2026-12-26): the shop-sign pictures of the ordinary buildings, 2 atlases of 1024 x 1024.

    python shop_sign_atlas.py [check_dir]
In:  shop_signs_words.json (every sign: Burmese line, English line, look, icon; and the word table for the reader)
Out: imports/sync/signs/shop_signs_1.png, shop_signs_2.png; with check_dir also contact sheets (2x and quarter size)

Each atlas: 36 fascia signs (336 x 73 px, 4.6 : 1), 5 blade signs (62 x 227 px, 1 : 3.66) and a plain dark strip along the
bottom edge for the sides of the sign boxes. cells(atlas) gives the pixel boxes; shop_signs.py makes the UVs from it.
Burmese is shaped by burmese_text.ps1 (WPF / DirectWrite, "Myanmar Text" Bold), never by Pillow. Needs Windows.
"""
import json
import math
import os
import subprocess
import sys
import tempfile
import zlib

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
OUT = os.path.join(ROOT, "imports", "sync", "signs")
N = 1024
W, H = 336, 73            # a fascia sign
BW, BH = 62, 227          # a blade sign
Q = 4                     # drawn 4 times as big, then scaled down
DARK = (300, 1016, 700, 1022)   # px box inside the plain dark strip (sides of the boxes)

RED, YEL, BLU, GRN, WHT = (190, 40, 36), (240, 190, 28), (26, 72, 156), (18, 104, 66), (238, 236, 228)
GOLD, INK = (255, 214, 64), (34, 34, 38)
GROUND = {"red": RED, "yellow": YEL, "blue": BLU, "green": GRN, "white": WHT}
SECOND = {"red": YEL, "yellow": RED, "blue": WHT, "green": YEL, "white": RED}   # the band / block colour
FONTS = ["ariblk.ttf", "arialbd.ttf", "seguibl.ttf", "framd.ttf", "trebucbd.ttf", "tahomabd.ttf"]


def table():
    return json.load(open(os.path.join(HERE, "shop_signs_words.json"), encoding="utf-8"))


def cells(atlas):
    """[(sign, (x0, y0, x1, y1) px)] of one atlas"""
    out, k, b = [], 0, 0
    for s in table()["signs"]:
        if s["atlas"] != atlas:
            continue
        if s.get("blade"):
            x, y = 3 + b * 68, 783
            out.append((s, (x, y, x + BW, y + BH)))
            b += 1
        else:
            c, r = (k % 3, k // 3) if k < 30 else (1 + (k - 30) % 2, 10 + (k - 30) // 2)
            x, y = 3 + c * 341, 3 + r * 78
            out.append((s, (x, y, x + W, y + H)))
            k += 1
    assert k == 36 and b == 5, (atlas, k, b)
    return out


def check_words(t):
    """every Burmese word of every sign is in the table; every table word comes from a checked source; no kinzi"""
    import re
    known = {w["my"] for w in json.load(open(os.path.join(HERE, "burmese_words.json"), encoding="utf-8"))["words"]}
    lines = []
    for f in ("Strings.lua", "StringsMore.lua"):
        lines += open(os.path.join(ROOT, "src", "shared", f), encoding="utf-8").read().splitlines()
    ok = "\n".join(q for q in lines if not re.search(r",\s*true\s*\},?\s*$", q))   # not the lines still to be reviewed
    have = {w["my"] for w in t["words"]}
    for w in t["words"]:
        assert "\u1004\u103a\u1039" not in w["my"], "kinzi: " + w["en"]
        if w["from"].startswith("burmese_words"):
            assert w["my"] in known, w["en"]
        else:
            for p in w["parts"]:
                assert p in ok or p in known, (w["en"], "part not in a checked string")
            assert "".join(w["parts"]) == w["my"], w["en"]
    for s in t["signs"]:
        for p in s["my"].split():
            assert p in have, (s["id"], "word not in the table")
    used = {p for s in t["signs"] for p in s["my"].split()}
    assert used == have, have - used


def burmese(signs):
    """{sign id: L mask cropped to its ink}"""
    tmp = tempfile.mkdtemp(prefix="shopsigns_")
    lst = os.path.join(tmp, "list.json")
    json.dump([{"id": s["id"], "text": s["my"]} for s in signs if s["my"]], open(lst, "w", encoding="utf-8"), ensure_ascii=False)
    r = subprocess.run(["powershell.exe", "-NoProfile", "-STA", "-ExecutionPolicy", "Bypass", "-File",
                        os.path.join(HERE, "burmese_text.ps1"), "-In", lst, "-Out", tmp, "-Size", "200", "-Bold"],
                       capture_output=True, text=True)
    assert r.returncode == 0, r.stdout + r.stderr
    out = {}
    for s in signs:
        if s["my"]:
            a = Image.open(os.path.join(tmp, s["id"] + "_raw.png")).convert("RGBA").getchannel("A")
            out[s["id"]] = a.crop(a.point(lambda v: 255 if v > 6 else 0).getbbox())
    return out


def latin(text, font):
    f = ImageFont.truetype(font, 200)
    b = f.getbbox(text)
    m = Image.new("L", (b[2] - b[0] + 8, b[3] - b[1] + 8), 0)
    ImageDraw.Draw(m).text((4 - b[0], 4 - b[1]), text, font=f, fill=255)
    return m.crop(m.getbbox())


def put(img, mask, box, colour, outline=None):
    """a text mask as big as fits in the middle of box (px)"""
    x0, y0, x1, y1 = box
    k = min((x1 - x0) / mask.width, (y1 - y0) / mask.height)
    m = mask.resize((max(1, round(mask.width * k)), max(1, round(mask.height * k))), Image.LANCZOS)
    at = (round((x0 + x1 - m.width) / 2), round((y0 + y1 - m.height) / 2))
    if outline:
        big = Image.new("L", (m.width + 20, m.height + 20), 0)
        big.paste(m, (10, 10))
        img.paste(outline, (at[0] - 10, at[1] - 10), big.filter(ImageFilter.MaxFilter(11)))
    img.paste(colour, at, m)


def icon(name, size, fg, bg):
    """a plain trade picture, size x size, on bg"""
    im = Image.new("RGB", (400, 400), bg)
    d = ImageDraw.Draw(im)
    L = lambda pts, w=26: d.line(pts, fill=fg, width=w, joint="curve")   # noqa: E731
    if name == "cup":
        d.rounded_rectangle((80, 150, 270, 310), 50, fill=fg)
        d.rectangle((80, 150, 270, 210), fill=fg)
        d.ellipse((235, 170, 335, 270), outline=fg, width=24)
        d.rounded_rectangle((50, 325, 310, 350), 12, fill=fg)
        for x in (130, 175, 220):
            L([(x, 125), (x + 14, 100), (x - 6, 75), (x + 8, 50)], 14)
    elif name == "cross":
        d.rectangle((150, 50, 250, 350), fill=fg)
        d.rectangle((50, 150, 350, 250), fill=fg)
    elif name == "phone":
        d.rounded_rectangle((115, 35, 285, 365), 30, fill=fg)
        d.rectangle((135, 75, 265, 305), fill=bg)
        d.ellipse((185, 318, 215, 348), fill=bg)
    elif name == "ring":
        d.ellipse((90, 130, 310, 350), outline=fg, width=30)
        d.polygon([(150, 80), (175, 45), (225, 45), (250, 80), (200, 140)], fill=fg)
    elif name == "bowl":
        d.pieslice((60, 70, 340, 340), 0, 180, fill=fg)
        d.rectangle((140, 325, 260, 352), fill=fg)
        L([(215, 190), (330, 45)], 16)
        L([(175, 190), (275, 45)], 16)
    elif name == "basket":
        d.polygon([(50, 170), (350, 170), (305, 345), (95, 345)], fill=fg)
        L([(110, 170), (170, 60)], 22)
        L([(290, 170), (230, 60)], 22)
        for x in (130, 200, 270):
            d.line([(x, 200), (x, 320)], fill=bg, width=16)
    elif name == "scissors":
        L([(110, 40), (255, 275)], 28)
        L([(290, 40), (145, 275)], 28)
        d.ellipse((70, 255, 175, 360), outline=fg, width=24)
        d.ellipse((225, 255, 330, 360), outline=fg, width=24)
    elif name == "page":
        d.rectangle((130, 40, 330, 290), fill=fg)
        d.rectangle((70, 100, 270, 360), fill=bg)
        d.rectangle((82, 112, 258, 348), fill=fg)
        for y in (160, 210, 260, 305):
            d.line([(108, y), (232, y)], fill=bg, width=14)
    elif name == "spanner":
        L([(120, 280), (270, 130)], 50)
        for cx, cy, a in ((285, 115, 0), (105, 295, 180)):
            d.ellipse((cx - 72, cy - 72, cx + 72, cy + 72), fill=fg)
            s_ = 1 if a == 0 else -1
            d.polygon([(cx - 5 * s_, cy - 25 * s_), (cx + 25 * s_, cy + 5 * s_), (cx + 90 * s_, cy - 40 * s_),
                       (cx + 40 * s_, cy - 90 * s_)], fill=bg)
    elif name == "bolt":
        d.polygon([(235, 30), (95, 225), (190, 225), (150, 370), (310, 160), (210, 160)], fill=fg)
    elif name == "gear":
        for k in range(8):
            a = k * math.pi / 4
            d.line([(200, 200), (200 + 155 * math.cos(a), 200 + 155 * math.sin(a))], fill=fg, width=54)
        d.ellipse((90, 90, 310, 310), fill=fg)
        d.ellipse((150, 150, 250, 250), fill=bg)
    elif name == "tyre":
        d.ellipse((45, 45, 355, 355), fill=fg)
        d.ellipse((115, 115, 285, 285), fill=bg)
        d.ellipse((165, 165, 235, 235), fill=fg)
        for k in range(5):
            a = k * math.tau / 5 - math.pi / 2
            d.line([(200, 200), (200 + 95 * math.cos(a), 200 + 95 * math.sin(a))], fill=fg, width=26)
    elif name == "loaf":
        d.rounded_rectangle((45, 120, 355, 310), 70, fill=fg)
        for x in (130, 200, 270):
            d.line([(x + 18, 150), (x - 18, 225)], fill=bg, width=18)
    elif name == "glasses":
        for x in (45, 220):
            d.ellipse((x, 140, x + 135, 275), outline=fg, width=26)
        L([(175, 195), (225, 195)], 22)
        L([(50, 185), (30, 120)], 20)
        L([(350, 185), (370, 120)], 20)
    elif name == "book":
        d.polygon([(40, 95), (190, 125), (190, 330), (40, 300)], fill=fg)
        d.polygon([(360, 95), (210, 125), (210, 330), (360, 300)], fill=fg)
    elif name == "shirt":
        d.polygon([(130, 60), (160, 60), (200, 95), (240, 60), (270, 60), (365, 130), (315, 195), (285, 170), (285, 345),
                   (115, 345), (115, 170), (85, 195), (35, 130)], fill=fg)
    elif name == "shoe":
        d.polygon([(50, 130), (150, 130), (215, 205), (320, 235), (352, 290), (50, 290)], fill=fg)
        d.rectangle((50, 303, 352, 328), fill=fg)
    elif name == "chair":
        d.rounded_rectangle((85, 60, 315, 220), 34, fill=fg)
        d.rounded_rectangle((40, 170, 110, 310), 26, fill=fg)
        d.rounded_rectangle((290, 170, 360, 310), 26, fill=fg)
        d.rectangle((100, 235, 300, 310), fill=fg)
        d.rectangle((80, 310, 110, 345), fill=fg)
        d.rectangle((290, 310, 320, 345), fill=fg)
    elif name == "bus":
        d.rounded_rectangle((35, 95, 365, 295), 34, fill=fg)
        for x in (65, 160, 255):
            d.rectangle((x, 130, x + 75, 200), fill=bg)
        for x in (110, 290):
            d.ellipse((x - 42, 255, x + 42, 339), fill=bg)
            d.ellipse((x - 30, 267, x + 30, 327), fill=fg)
    elif name == "screen":
        d.rounded_rectangle((45, 60, 355, 275), 18, fill=fg)
        d.rectangle((70, 85, 330, 250), fill=bg)
        d.rectangle((175, 275, 225, 320), fill=fg)
        d.rectangle((115, 320, 285, 345), fill=fg)
    elif name == "camera":
        d.rounded_rectangle((40, 115, 360, 330), 28, fill=fg)
        d.rectangle((140, 75, 260, 125), fill=fg)
        d.ellipse((130, 150, 270, 290), fill=bg)
        d.ellipse((160, 180, 240, 260), fill=fg)
    else:
        raise ValueError(name)
    return im.resize((size, size), Image.LANCZOS)


def draw(s, masks):
    """one sign at its final pixel size, clean"""
    seed = zlib.crc32(s["id"].encode())
    base, kind = s["look"].split()
    font = FONTS[seed % len(FONTS)]
    w, h = ((BW, BH) if s.get("blade") else (W, H))
    w, h = w * Q, h * Q
    g = GROUND[base]
    img = Image.new("RGB", (w, h), g)
    d = ImageDraw.Draw(img)
    second = SECOND[base]
    if base == "white":
        second = (RED, BLU, GRN)[seed // 7 % 3]
        if s["icon"] == "cross":
            second = GRN        # (a pharmacy's cross is green: the red cross is a protected sign)
    # ink of the big and the small line
    big = {"red": (GOLD, WHT)[seed // 5 % 2], "blue": (WHT, GOLD)[seed // 5 % 2], "green": (WHT, GOLD)[seed // 5 % 2],
           "yellow": (RED, BLU, (120, 20, 24))[seed // 5 % 3], "white": second}[base]
    small = {"red": WHT, "blue": WHT, "green": WHT, "yellow": INK, "white": INK}[base]
    outline = None
    if kind == "gold":
        big, small, outline = GOLD, GOLD, tuple(int(v * 0.35) for v in g)
        d.rectangle((10, 10, w - 11, h - 11), outline=GOLD, width=7)
    elif base == "red" and kind == "plain":
        outline = (92, 12, 14)
    en = latin(s.get("sub") or s["en"], font)          # the small line
    my = masks.get(s["id"]) or latin(s["en"], font)    # the big line (English-only signs: the trade, `sub` under it)
    if s.get("blade"):
        m = 18
        if kind == "box":
            d.rectangle((0, 0, w - 1, h - 1), outline=second, width=14)
            m = 26
        a = w - 2 * m - 20
        img.paste(icon(s["icon"], a, big, g), ((w - a) // 2, m + 8))
        y = m + a + 24
        put(img, my.transpose(Image.ROTATE_270), (m + 14, y, w - m - 14, h - m - 78), big, outline)
        put(img, en, (m, h - m - 62, w - m, h - m - 6), small)
    else:
        x0, x1, y0, y1 = 26, w - 26, 16, h - 16
        if kind == "band":
            yb = int(h * 0.69)
            d.rectangle((0, yb, w, h), fill=second)
            small = {RED: WHT, YEL: INK, WHT: BLU, BLU: WHT, GRN: WHT}[second]
        elif kind == "block":
            d.rectangle((0, 0, int(h * 1.05), h), fill=second)
        elif kind == "box":
            d.rectangle((0, 0, w - 1, h - 1), outline=(second if base == "white" else WHT), width=14)
            x0, x1, y0, y1 = x0 + 14, x1 - 14, y0 + 12, y1 - 12
        elif kind == "gold":
            x0, x1, y0, y1 = x0 + 10, x1 - 10, y0 + 12, y1 - 16
        if s["icon"]:
            if kind == "block":
                a = int(h * 0.76)
                c = {RED: WHT, YEL: INK, WHT: g, BLU: WHT, GRN: WHT}[second]
                img.paste(icon(s["icon"], a, c, second), ((int(h * 1.05) - a) // 2, (h - a) // 2))
                x0 = int(h * 1.05) + 24
            else:
                room = int(h * 0.69) if kind == "band" else y1 - y0
                a = int(min(room * (0.86 if kind == "band" else 0.80), h * 0.72))
                yc = (int(h * 0.69) // 2) if kind == "band" else (y0 + y1) // 2
                img.paste(icon(s["icon"], a, big, g), (x0 + 6, yc - a // 2))
                if kind != "band":
                    x0 += a + 26
        if kind == "band":
            yb = int(h * 0.69)
            tx0 = x0 + (int(yb * 0.86) + 24 if s["icon"] else 0)
            t, b = (12, yb - 10) if s["my"] else (30, yb - 26)    # (Latin capitals: no marks above or below, a bit smaller)
            put(img, my, (tx0, t, x1, b), big, outline)
            put(img, en, (x0, yb + 16, x1, h - 16), small)
        else:
            ym = y1 - int((y1 - y0) * 0.25)
            t, b, k = (y0, ym - 14, 0) if s["my"] else (y0 + 14, ym - 30, 24)
            put(img, my, (x0 + k, t, x1 - k, b), big, outline)
            put(img, en, (x0, ym + 4, x1, y1), small)
    return img.resize((w // Q, h // Q), Image.LANCZOS)


def age(img, seed):
    """a little used: sun-fading (stronger at the top), a few faint rain streaks, dust along the lower edge"""
    r = np.random.default_rng(seed)
    a = np.asarray(img, float)
    h, w = a.shape[:2]
    y = np.linspace(0, 1, h)[:, None]
    low = np.asarray(Image.fromarray(r.uniform(0, 255, (3, 8)).astype(np.uint8)).resize((w, h), Image.BICUBIC), float) / 255
    fade = (0.05 + 0.05 * r.random()) * (1.15 - 0.5 * y) * (0.7 + 0.6 * low)
    a = a * (1 - fade[..., None]) + np.array([222, 214, 198.0]) * fade[..., None]
    col = np.interp(np.arange(w), np.arange(0, w + 6, 6), r.random(len(np.arange(0, w + 6, 6))))
    streak = np.clip(col - 0.72, 0, 1) / 0.28 * 0.06 * (0.4 + 0.6 * y)
    a *= (1 - streak)[..., None]
    dust = np.clip((y - 0.72) / 0.28, 0, 1) ** 1.5 * r.uniform(0.07, 0.10) * (0.8 + 0.4 * low)
    a = a * (1 - dust[..., None]) + np.array([134, 116, 92.0]) * dust[..., None]
    for e in (a[0], a[-1], a[:, 0], a[:, -1]):   # the thin metal edge
        e[:] = e * 0.45 + 60
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def build():
    t = table()
    check_words(t)
    masks = burmese(t["signs"])
    os.makedirs(OUT, exist_ok=True)
    res = []
    for n in (1, 2):
        at = Image.new("RGB", (N, N), (44, 46, 50))
        for s, (x0, y0, x1, y1) in cells(n):
            im = age(draw(s, masks), zlib.crc32(("age" + s["id"]).encode()))
            # the gutter repeats the edge, so small mip levels don't mix two signs
            for dx, dy in ((-2, 0), (2, 0), (0, -2), (0, 2), (-1, 0), (1, 0), (0, -1), (0, 1)):
                at.paste(im, (x0 + dx, y0 + dy))
            at.paste(im, (x0, y0))
        p = os.path.join(OUT, "shop_signs_%d.png" % n)
        at.save(p, optimize=True)
        res.append((p, at))
    return res


if __name__ == "__main__":
    for p, at in build():
        print(p, at.size, os.path.getsize(p) // 1024, "KB")
        if len(sys.argv) > 1:
            os.makedirs(sys.argv[1], exist_ok=True)
            b = os.path.join(sys.argv[1], os.path.basename(p)[:-4])
            at.crop((0, 0, N, 512)).resize((2048, 1024), Image.LANCZOS).save(b + "_top2x.png")
            at.crop((0, 512, N, N)).resize((2048, 1024), Image.LANCZOS).save(b + "_low2x.png")
            at.resize((N // 4, N // 4), Image.LANCZOS).save(b + "_quarter.png")

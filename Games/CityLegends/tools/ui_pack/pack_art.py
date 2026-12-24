"""pack_art.py: the pictures of the "3D Ui Pack" look (owner, 24 Dec 2026: "Pack GUI's beat yours").
Colours, highlights, lips and outlines are the values read from the pack file ("FREE KIT, made by SLICE", shared by CYBER),
drawn into ONE sheet, so that a button stays one picture and phones draw all of them in one batch.
The icons are the "Free Icon Pack v3.1" by gvesster (commercial use allowed, no reselling), read from its zip.
Usage: python tools/ui_pack/pack_art.py ["C:/Users/<you>/Downloads"]   -> imports/ui_pack/ui_pack3.png, ui_picons.png,
ui_picons2.png and the tables for client/PackKit.lua on the screen."""
import io
import os
import re
import sys
import zipfile

import numpy as np
from PIL import Image, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import art  # (its Chrome camera and the rays)

OUT = art.OUT
K = 8  # the outline in the sheet
INK = "#000"
C = lambda *s: ",".join("rgb%s %s%%" % (str(c).replace(" ", ""), p) for c, p in zip(s, (0, 50, 100)))
# the pack's own fades: top, middle, foot
BUTTONS = {
    "green": C((201, 255, 146), (102, 230, 60), (47, 178, 31)),
    "red": C((255, 69, 69), (255, 31, 31), (224, 0, 0)),
    "gold": C((255, 240, 138), (255, 201, 58), (245, 154, 18)),
    "blue": C((134, 220, 255), (63, 168, 242), (34, 118, 212)),
    "orange": C((255, 208, 138), (255, 154, 48), (224, 96, 26)),
    "purple": C((226, 184, 255), (166, 92, 245), (106, 40, 200)),
    "cyan": C((166, 251, 255), (61, 205, 214), (15, 140, 158)),
    "grey": C((201, 211, 224), (138, 155, 180), (90, 106, 134)),
    "pink": C((255, 184, 232), (255, 95, 191), (210, 30, 136)),
    "tab": C((46, 111, 196), (31, 87, 168), (23, 65, 138)),  # a tab that is not picked, a second-choice button
    "off": C((90, 102, 128), (67, 78, 102), (50, 59, 80)),  # locked, not now, a countdown
    "tile": C((58, 74, 102), (44, 58, 84), (34, 45, 68)),  # a row, a counter, a dark tile
}
HEADS = {
    "orange": BUTTONS["orange"],
    "blue": C((166, 242, 255), (56, 187, 248), (22, 112, 216)),
    "cyan": BUTTONS["cyan"],
    "green": C((194, 255, 150), (92, 214, 58), (35, 154, 26)),
    "purple": BUTTONS["purple"],
    "grey": BUTTONS["grey"],
    "pink": BUTTONS["pink"],
    "red": C((255, 154, 154), (242, 58, 64), (176, 16, 26)),
}
art.SHEET.clear()
art.PIECES.clear()
add = art.add


def box(fade, hi, lip, extra=""):
    """outline, fade, the light over the top 45%, the dark lip at the foot"""
    light = "linear-gradient(180deg,rgba(255,255,255,%.2f) 0,rgba(255,255,255,0) 45%%)" % hi
    foot = "linear-gradient(180deg,transparent calc(100%% - %dpx),rgba(0,0,0,.28) calc(100%% - %dpx))" % (lip, lip) if lip else "none"
    return '<div class=a style="inset:0;border:%dpx solid %s;background:%s%s,linear-gradient(180deg,%s);background-clip:padding-box;background-origin:padding-box%s"></div>' % (K, INK, foot + "," if lip else "", light, fade, extra)


x = 2
for name, fade in BUTTONS.items():
    row = name in ("tile", "off")
    add("b_" + name, x, 2, 48, 128, (20, 20, 28, 98), box(fade, .12 if row else .3, 0 if name == "tile" else 13))
    x += 52
x = 2
for name, fade in HEADS.items():
    # the title bar: a white line on top and the gloss over its upper half
    bar = '<div class=a style="inset:0;border:%dpx solid %s;background:linear-gradient(180deg,rgba(255,255,255,.75) 0 4px,transparent 4px),linear-gradient(180deg,rgba(255,255,255,.42) 0,rgba(255,255,255,0) 50%%),linear-gradient(180deg,%s);background-clip:padding-box;background-origin:padding-box"></div>' % (K, INK, fade)
    add("h_" + name, x, 134, 48, 112, (20, 20, 28, 92), bar)
    x += 52
add("panel", 422, 134, 112, 112, (30, 30, 82, 82), box(C((42, 63, 98), (31, 48, 80), (22, 35, 61)), 0, 0))
add("badge", 538, 134, 48, 48, (18, 18, 30, 30), box(BUTTONS["red"], .3, 0))
add("edge", 590, 134, 48, 48, (18, 18, 30, 30), '<div class=a style="inset:0;border:%dpx solid %s"></div>' % (K, INK))
# the light bands of the title bar: they slide, so they are a picture of their own (clipped by the bar)
add("bands", 538, 190, 100, 56, None, '<svg width=100 height=56 style="display:block"><g fill="#fff"><polygon points="24,0 70,0 52,56 6,56" /><polygon points="80,0 98,0 80,56 62,56" /></g></svg>')
W = 176
add("vip", 2, 250, W, 128, (40, 40, 136, 88), '<div class=a style="inset:4px;background:linear-gradient(180deg,#24262c,#0c0d10);border:9px solid #f3f3ef;outline:4px solid %s;border-radius:18px"></div>' % INK)
SVG = '<svg width=%d height=%d viewBox="0 0 %d %d" style="display:block">%s</svg>'
add("x", 182, 250, 112, 112, None, box(BUTTONS["red"], .3, 13) + '<svg class=a style="inset:0" width=112 height=112 viewBox="0 0 112 112"><path d="M36 33L76 73M76 33L36 73" stroke="#000" stroke-width=27 /><path d="M38.500 35.500L73.500 70.500M73.500 35.500L38.500 70.500" stroke="#fff" stroke-width=15 /></svg>')
add("spark", 298, 250, 64, 64, None, SVG % (64, 64, 64, 64, '<path fill="#fff" d="M32 0C34.500 21 43 29.500 64 32C43 34.500 34.500 43 32 64C29.500 43 21 34.500 0 32C21 29.500 29.500 21 32 0z"/>'))
add("rim", 758, 2, 256, 256, None, '<div class=a style="inset:0;border-radius:50%%;border:13px solid %s;box-shadow:inset 0 0 0 7px #ffffff55"></div>' % INK)
art.PIECES["rays"] = (758, 262, 248, 248, None)
art.PIECES["shadow"] = (640, 262, 114, 114, (50, 50, 64, 64))


def sheet():
    a = art.shoot("ui_pack3.png", 1024, 512, "".join(art.SHEET))
    art.rays(a)
    # the soft shadow under windows and buttons (its colour comes from the game)
    x, y, w, h, _ = art.PIECES["shadow"]
    s = np.zeros((h, w), np.uint8)
    s[27:h - 27, 27:w - 27] = 255
    s = np.asarray(Image.fromarray(s).filter(ImageFilter.GaussianBlur(11)))
    a[y:y + h, x:x + w, :3] = 255
    a[y:y + h, x:x + w, 3] = s
    for n in ("bands", "spark"):  # (white shapes: no dark fringe when they are scaled)
        x, y, w, h, _ = art.PIECES[n]
        a[y:y + h, x:x + w, :3] = 255
    Image.fromarray(a).save(os.path.join(OUT, "ui_pack3.png"), optimize=True)


ICONS = [
    ("cars", None), ("shop", "Golden Shopping Bag 1st"), ("jobs", "Green Cash 1st"), ("house", "Blue House 1st"),
    ("gift", "Red Gift 1st"), ("gear", "Settings 1 1st"), ("trophy", "Golden Trophy 1st"), ("star", "Golden Star 1st"),
    ("pin", "Location Pin 1st"), ("crate", "Chest 1st"), ("bag", "Purple Gift 1st"), ("key", "Golden Key 1st"),
    ("day", "Calendar 1st"), ("clock", "Golden Clock 1st"), ("coin", "Golden Coin 1st"), ("cash", "Green Cash 2nd"),
    ("gem", "Blue Diamond 1st"), ("crown", "Crown 1st"), ("lock", "Lock 1st"), ("bolt", "Lighting 1st"),
    ("flame", "Fire 1st_1"), ("flag", "Target 1st"), ("parcel", "Golden Box 1st"), ("garage", "Yellow House 1st"),
    ("swap", "Trade 1st"), ("check", "Checkmark 1st"), ("vip", "VIP 1st"), ("wheel", "Wheel 1st"),
    ("stats", "Stats 1st"), ("medal", "Golden Medal 1st"), ("info", "Info 1st"), ("warn", "Warning 1st"),
]
ICONS2 = [
    ("mystery", "Lucky Block 1st"), ("ticket", "Golden Ticket 1st"), ("card", "Credit Card 1st"), ("shield", "Shield 1st"),
    ("scroll", "Scroll 1st"), ("upgrade", "Green Upgrade 1st"), ("sound", "Sound ON"), ("music", "Music ON 1st"),
    ("chat", "Chat 1st"), ("player", "Player 1st"), ("hammer", "Hammer 1st"), ("find", "Magnifying Glass 1st"),
    ("rocket", "Rocket 1st"), ("ask", "Question Mark 1st"), ("skip", "Skip 1st"), ("news", "Newspaper 1st"),
]


def fit(im, box):
    im = im.crop(im.getchannel("A").getbbox())
    k = box / max(im.size)
    return im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)


def car():
    """our own car (tools/ui_pack/render_shop_car.py) with the icons' dark blue outline"""
    im = fit(Image.open(os.path.join(OUT, "starter_z33.png")).convert("RGBA"), 480)
    big = Image.new("RGBA", (512, im.height + 32))
    big.paste(im, (16, 16), im)
    edge = big.getchannel("A").point(lambda v: 255 if v > 60 else 0).filter(ImageFilter.MaxFilter(21)).filter(ImageFilter.GaussianBlur(2))
    line = Image.new("RGBA", big.size, (13, 12, 48, 255))
    line.putalpha(edge)
    line.alpha_composite(big)
    return line


def icons(name, table, downloads, rows):
    z = zipfile.ZipFile(os.path.join(downloads, "Free Icon Pack v3.1 (Basic).zip"))
    at = {}
    for i in z.infolist():
        n = i.filename.split("/")[-1]
        if "/256" in i.filename and "Outline" in n:
            at[re.sub(r" ?(256px|256w)?\.png$", "", n).replace(" Outline", "")] = i
    s = Image.new("RGBA", (1024, rows * 128))
    for k, (kind, pic) in enumerate(table):
        im = fit(car() if pic is None else Image.open(io.BytesIO(z.read(at[pic]))).convert("RGBA"), 122)
        x, y = k % 8 * 128, k // 8 * 128
        s.paste(im, (x + (128 - im.width) // 2, y + (128 - im.height) // 2), im)
    a = np.array(s)
    a[a[..., 3] == 0, :3] = (13, 12, 48)
    Image.fromarray(a).save(os.path.join(OUT, name), optimize=True)


if __name__ == "__main__":
    sheet()
    down = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.expanduser("~"), "Downloads")
    icons("ui_picons.png", ICONS, down, 4)
    icons("ui_picons2.png", ICONS2, down, 2)
    for n, p in art.PIECES.items():
        print("\t%s = { %d, %d, %d, %d%s }," % (n, *p[:4], ", Rect.new(%d, %d, %d, %d)" % p[4] if p[4] else ""))
    for t, no in ((ICONS, 1), (ICONS2, 2)):
        print("\t" + ", ".join("%s = { %d, %d, %d }" % (n, k % 8 * 128, k // 8 * 128, no) for k, (n, _) in enumerate(t)))

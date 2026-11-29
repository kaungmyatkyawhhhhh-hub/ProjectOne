"""Facade tiles for The Central (Yangon), drawn from the dated photos in build/landmarks/central/refs/ (The Irrawaddy,
Oct 2026: the towers behind the copper THE CENTRAL letters; the round glass corner building with its LED band; the grey
shop row). Run through landmark_textures.py:  python tools/yangon/city/landmark_textures.py central

  central_tower_grey   2 bays x 2 floors (24 x 19.8 studs): light grey panels, a balcony bay (dark recess, blue-green
                       glass doors, glass balustrade) and a window bay, white slab edges and a white fin
  central_tower_beige  the same wall in the bare beige concrete of the towers seen from the corner
  central_shop         one shop unit, 2 storeys (26 x 26): stone piers, dark-framed shopfront, steel canopy, sign
                       fascia, a wide upper window, parapet
  central_led          the LED band on the round building (a soft violet-blue picture), 4 x 1
"""
import os
import random

from PIL import Image, ImageDraw, ImageFilter

import landmark_textures as LT

S = LT.S


def tower(out, name, wall, slab, fin):
    random.seed(5)
    img = LT.weather(Image.new("RGB", (S, S), wall), 22)
    bw, fh = S // 2, S // 2
    for f in range(2):
        y = f * fh
        d = ImageDraw.Draw(img)
        # balcony bay (left): a dark recess, doors of blue-green glass, a glass balustrade with a rail
        x0, x1 = 60, bw - 40
        d.rectangle([x0, y + 70, x1, y + fh - 10], fill=(36, 42, 48))
        LT.glass(img, x0 + 30, y + 110, x1 - 30, y + fh - 60, (112, 150, 160), (46, 70, 80), (58, 62, 68), panes=4, fw=10, reveal=False,
                 curtain=random.choice([0.0, 0.3, 0.6]), curtain_col=(220, 216, 204))
        bal = Image.new("RGB", (x1 - x0, 300), (150, 176, 184))
        img.paste(bal, (x0, y + fh - 310), Image.new("L", bal.size, 120))
        d = ImageDraw.Draw(img)
        d.rectangle([x0, y + fh - 316, x1, y + fh - 302], fill=(210, 214, 216))  # rail
        d.rectangle([x0 - 14, y + 70, x0, y + fh], fill=LT.mul(wall, 0.72))
        # window bay (right): a tall window in the panel wall, a darker spandrel under it
        wx0, wx1 = bw + 230, S - 230
        d.rectangle([wx0 - 40, y + 60, wx1 + 40, y + fh - 20], fill=LT.mul(wall, 0.86))
        LT.glass(img, wx0, y + 150, wx1, y + fh - 260, (118, 152, 166), (50, 72, 86), (64, 68, 74), panes=2, fw=10, transom=0.3,
                 curtain=random.choice([0.0, 0.4]))
        d = ImageDraw.Draw(img)
        # panel joints
        for xx in (bw + 110, S - 110):
            d.rectangle([xx - 3, y, xx + 3, y + fh], fill=LT.mul(wall, 0.8))
        # the white fin between the bays and the slab edge on top of the floor
        d.rectangle([bw - 40, y, bw + 30, y + fh], fill=fin)
        d.rectangle([bw + 30, y, bw + 44, y + fh], fill=LT.mul(fin, 0.6))
        d.rectangle([0, y, S, y + 44], fill=slab)
        d.rectangle([0, y + 44, S, y + 62], fill=LT.mul(slab, 0.55))
    LT.save(LT.grain(img), out, name)


def shop(out):
    random.seed(9)
    STONE, CHAR = (172, 170, 164), (50, 52, 56)
    img = LT.weather(Image.new("RGB", (S, S), STONE), 24, 20)
    d = ImageDraw.Draw(img)
    # stone panel joints on the upper storey
    for yy in range(160, 1000, 210):
        d.rectangle([0, yy - 3, S, yy + 3], fill=LT.mul(STONE, 0.78))
    for xx in range(0, S + 1, 512):
        d.rectangle([xx - 3, 110, xx + 3, 1010], fill=LT.mul(STONE, 0.78))
    # parapet coping
    d.rectangle([0, 0, S, 70], fill=CHAR)
    d.rectangle([0, 70, S, 96], fill=LT.mul(STONE, 0.6))
    # the wide upper window in a dark frame
    LT.glass(img, 260, 300, S - 260, 860, (124, 156, 168), (54, 74, 86), CHAR, panes=4, fw=18, transom=0.3, curtain=0.0)
    d = ImageDraw.Draw(img)
    # the steel canopy over the shopfront: a dark slab with a hard shadow under it
    d.rectangle([0, 1010, S, 1070], fill=(34, 36, 40))
    d.rectangle([0, 1070, S, 1150], fill=(20, 22, 24))
    # the sign fascia and the shopfront: stone piers at both ends, glass with a door in the middle
    d.rectangle([150, 1150, S - 150, 1300], fill=CHAR)
    d.rectangle([190, 1186, S - 190, 1264], fill=(226, 224, 216))  # a blank light sign panel
    LT.glass(img, 150, 1300, S - 150, S - 70, (150, 176, 184), (58, 78, 86), CHAR, panes=5, fw=16, transom=0.22, reveal=False)
    # warm light low inside the shop
    glow = Image.new("RGB", (S - 380, 300), (255, 214, 150))
    img.paste(glow, (190, S - 430), Image.new("L", glow.size, 46).filter(ImageFilter.GaussianBlur(30)))
    d = ImageDraw.Draw(img)
    for xx in (0, S - 150):
        d.rectangle([xx, 1150, xx + 150, S], fill=LT.mul(STONE, 0.94))
    d.rectangle([150, 1150, 166, S], fill=(24, 26, 28))
    d.rectangle([0, S - 70, S, S], fill=(120, 118, 112))  # plinth
    LT.save(LT.grain(img, 10), out, "central_shop")


def led(out):
    random.seed(3)
    img = Image.new("RGB", (S, S), (60, 40, 150))
    d = ImageDraw.Draw(img)
    for i in range(60):
        x, y, r = random.randint(0, S), random.randint(0, S), random.randint(140, 520)
        col = random.choice([(120, 90, 255), (60, 140, 255), (190, 110, 255), (40, 80, 220), (150, 200, 255)])
        for xx in (x - S, x, x + S):
            d.ellipse([xx - r, y - r, xx + r, y + r], fill=col)
    img = img.filter(ImageFilter.GaussianBlur(120))
    LT.save(img, out, "central_led")


def central():
    out = os.path.join(LT.HERE, "..", "..", "..", "imports", "textures", "central")
    tower(out, "central_tower_grey", (190, 194, 196), (238, 238, 234), (244, 244, 240))
    tower(out, "central_tower_beige", (198, 182, 156), (222, 208, 184), (226, 214, 192))
    shop(out)
    led(out)
    LT.sheet(out, ["central_tower_grey", "central_tower_beige", "central_shop", "central_led"])


def shop2(out):
    """One shop unit as on the 2025-2026 photos: dark grey metal panels above with a big window and a brick-red reveal,
    a dark canopy line, a black sign fascia, full-height shop glass in slim grey frames below (26 x 26 studs)."""
    random.seed(13)
    METAL, FRAME = (62, 64, 70), (150, 154, 160)
    img = LT.weather(Image.new("RGB", (S, S), METAL), 14, 18)
    d = ImageDraw.Draw(img)
    for xx in range(0, S + 1, 256):          # panel joints
        d.rectangle([xx - 3, 70, xx + 3, 1010], fill=(40, 42, 46))
    for yy in (360, 700):
        d.rectangle([0, yy - 3, S, yy + 3], fill=(40, 42, 46))
    d.rectangle([0, 0, S, 70], fill=(36, 38, 42))                 # parapet
    d.rectangle([0, 70, S, 86], fill=(96, 98, 104))
    d.rectangle([1500, 150, 1700, 960], fill=(150, 64, 48))       # a brick-red reveal
    LT.glass(img, 300, 250, 1400, 900, (130, 160, 172), (58, 78, 90), FRAME, panes=4, fw=16, transom=0.3)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 1010, S, 1060], fill=(30, 32, 36))            # canopy line
    d.rectangle([0, 1060, S, 1120], fill=(16, 18, 20))
    d.rectangle([0, 1120, S, 1290], fill=(14, 14, 16))            # black fascia (the name goes on it in the game)
    LT.glass(img, 40, 1290, S - 40, S - 50, (160, 184, 190), (64, 84, 92), FRAME, panes=5, fw=12, transom=0.2, reveal=False)
    glow = Image.new("RGB", (S - 200, 340), (255, 220, 160))
    img.paste(glow, (100, S - 420), Image.new("L", glow.size, 60).filter(ImageFilter.GaussianBlur(30)))
    d = ImageDraw.Draw(img)
    for xx in (0, S - 40):
        d.rectangle([xx, 1120, xx + 40, S], fill=(52, 54, 60))
    d.rectangle([0, S - 50, S, S], fill=(96, 96, 100))
    LT.save(LT.grain(img, 8), out, "central_shop2")


if __name__ == "__main__":
    shop2(os.path.join(LT.HERE, "..", "..", "..", "imports", "textures", "central"))

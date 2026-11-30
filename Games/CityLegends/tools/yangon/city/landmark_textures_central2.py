"""The Central towers, second tile (30 Nov 2026), from the Irrawaddy photo of Oct 2026
(build/landmarks/central/refs/2026-10_corner_sign_round_building_irrawaddy.jpg): the towers are a bare grey-beige
concrete frame; nearly every bay of every floor is a deep balcony, so the face reads as a grid of thin slab edges and
columns round dark recesses, with a thin rail across each recess and glass doors far back.
Measured on the photo: lit concrete about (182, 184, 170), the same concrete in shade (124, 124, 116), recess (27, 23, 20).

  central_tower_frame   2 bays x 2 floors (24 x 19.8 studs, same mapping as central_tower_grey)

    cd tools/yangon/city && python landmark_textures_central2.py
"""
import os
import random

from PIL import Image, ImageDraw, ImageFilter

import landmark_textures as LT

S = LT.S


def tower_frame(out):
    random.seed(11)
    CON = (184, 182, 168)
    img = LT.weather(Image.new("RGB", (S, S), CON), 26, 18)
    d = ImageDraw.Draw(img)
    bw, fh = S // 2, S // 2
    col = 105  # half the width of a column between bays
    slab = 150  # slab edge height
    for f in range(2):
        y = f * fh
        for b in range(2):
            x0, x1 = b * bw + col, (b + 1) * bw - col
            top, bot = y + slab, y + fh
            # the recess: dark, a little lighter low down (the floor of the balcony catches the sky)
            rec = Image.new("RGB", (x1 - x0, bot - top), (44, 40, 35))
            rd = ImageDraw.Draw(rec)
            h = bot - top
            for i in range(h):
                k = i / h
                c = int(40 + 24 * max(0.0, k - 0.55) / 0.45)
                rd.line([(0, i), (x1 - x0, i)], fill=(c, c - 2, c - 5))
            # glass doors far back: dim panes with a faint sky reflection, sometimes a curtain
            gx0, gx1 = 60, (x1 - x0) - 60
            gy0, gy1 = 90, h - 40
            panes = 4
            pw = (gx1 - gx0) / panes
            for p in range(panes):
                px0 = int(gx0 + p * pw + 6)
                px1 = int(gx0 + (p + 1) * pw - 6)
                curtain = random.random() < 0.35
                base = (96, 98, 92) if curtain else (62, 72, 78)
                rd.rectangle([px0, gy0, px1, gy1], fill=base)
                if not curtain:
                    rd.polygon([(px0, gy0), (px0 + (px1 - px0) * 0.5, gy0), (px0, gy0 + (gy1 - gy0) * 0.4)], fill=(84, 98, 106))
            img.paste(rec, (x0, top))
            d = ImageDraw.Draw(img)
            # the shadow the slab casts into the recess
            sh = Image.new("RGB", (x1 - x0, 70), (12, 10, 9))
            img.paste(sh, (x0, top), Image.new("L", sh.size, 150))
            d = ImageDraw.Draw(img)
            # the balcony's solid concrete upstand, then the rail on it
            d.rectangle([x0, bot - 120, x1, bot], fill=LT.mul(CON, 0.9))
            d.rectangle([x0, bot - 120, x1, bot - 108], fill=LT.mul(CON, 1.05))
            bot = bot - 120
            ry = bot - 150
            d.rectangle([x0, ry, x1, ry + 12], fill=(92, 94, 92))
            gl = Image.new("RGB", (x1 - x0, 138), (120, 134, 138))
            img.paste(gl, (x0, ry + 12), Image.new("L", gl.size, 50))
            d = ImageDraw.Draw(img)
            for xx in range(x0, x1 + 1, (x1 - x0) // 4):
                d.rectangle([xx - 4, ry, xx + 4, bot], fill=(70, 72, 70))
            # the inner face of the columns (in shade)
            d.rectangle([x0, top, x0 + 26, bot], fill=LT.mul(CON, 0.66))
            d.rectangle([x1 - 12, top, x1, bot], fill=LT.mul(CON, 0.8))
        # the slab edge: lit top, a shade line under it
        d.rectangle([0, y, S, y + slab - 18], fill=LT.mul(CON, 1.03))
        d.rectangle([0, y + slab - 18, S, y + slab], fill=LT.mul(CON, 0.62))
    # stains running down from the slab edges
    stain = Image.new("L", (S, S), 0)
    sd = ImageDraw.Draw(stain)
    for _ in range(40):
        x = random.randint(0, S)
        y = random.choice([0, fh]) + slab
        sd.line([(x, y), (x + random.randint(-6, 6), y + random.randint(40, 160))], fill=random.randint(20, 50), width=random.randint(3, 9))
    stain = stain.filter(ImageFilter.GaussianBlur(4))
    img.paste(Image.new("RGB", (S, S), (90, 86, 76)), (0, 0), stain)
    LT.save(LT.grain(img, 9), out, "central_tower_frame")


if __name__ == "__main__":
    out = os.path.join(LT.HERE, "..", "..", "..", "imports", "textures", "central")
    tower_frame(out)
    print("ok")


def tower_frame_night(out):
    """the same frame at night (30 Nov): dark concrete, about 40 % of the balcony rooms lit warm behind their doors.
    It covers 2 x 2 day tiles (4 bays x 4 floors) so the lit rooms do not repeat as a checkerboard."""
    random.seed(13)
    CON = (58, 56, 54)
    img = Image.new("RGB", (S, S), CON)
    d = ImageDraw.Draw(img)
    n = 4
    bw, fh = S // n, S // n
    col, slab, up = 105 // 2, 150 // 2, 120 // 2
    for f in range(n):
        y = f * fh
        for b in range(n):
            x0, x1 = b * bw + col, (b + 1) * bw - col
            top, bot = y + slab, y + fh - up
            r = random.random()
            if r < 0.32:
                c0, c1 = (255, 210, 150), (210, 150, 90)
            elif r < 0.42:
                c0, c1 = (226, 230, 236), (180, 188, 198)
            else:
                c0, c1 = (24, 22, 24), (16, 14, 16)
            img.paste(LT.vgrad(x1 - x0, bot - top, c0, c1), (x0, top))
            d = ImageDraw.Draw(img)
            if r < 0.42:
                for k in range(1, 4):
                    xx = x0 + (x1 - x0) * k // 4
                    d.rectangle([xx - 3, top, xx + 3, bot], fill=LT.mul(c1, 0.45))
            d.rectangle([x0, y + fh - up, x1, y + fh], fill=LT.mul(CON, 0.9))
            d.rectangle([x0, bot - 75, x1, bot - 69], fill=(70, 68, 66))
        d.rectangle([0, y, S, y + slab], fill=LT.mul(CON, 1.05))
    LT.save(img, out, "central_tower_frame_night")


if __name__ == "__main__" and "night" in __import__("sys").argv:
    tower_frame_night(os.path.join(LT.HERE, "..", "..", "..", "imports", "textures", "central"))

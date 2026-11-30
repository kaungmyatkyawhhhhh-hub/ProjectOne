"""Facade tiles for the real Lotte Hotel Yangon and Kantharyar Centre towers (30 Nov 2026).
From build/landmarks/venues2_research.md (dated video frames Jan 2025 - Nov 2026; Google Maps satellite 2026).

  tower_lotte      2 floors x 30 studs (each floor 13): light blue-grey reflective glass with dense thin vertical
                   silver mullions about 1.5 m (4.5 studs) apart, a faint floor line (both Lotte towers)
  tower_kty_a      2 floors x 30 studs: blue-grey glass with dark vertical spandrel stripes running full height
                   (Kantharyar towers A and the office tower)
  tower_kty_b      2 floors x 30 studs: pale blue glass with dark vertical strips and a white slab edge per floor
                   (Kantharyar tower B, the one with stacked corner balconies)

    cd tools/yangon/city && python landmark_textures_towers.py
"""
import os

from PIL import Image, ImageDraw, ImageFilter

import landmark_textures as LT

S = LT.S
OUT = os.path.join(LT.HERE, "..", "..", "..", "imports", "textures", "towers")


def sky_streaks(img, top):
    w, h = img.size
    streak = Image.new("RGB", (w, h), LT.mul(top, 1.22))
    m = Image.new("L", (w, h), 0)
    md = ImageDraw.Draw(m)
    for k in range(0, w + 600, 700):
        md.polygon([(k + 60, 0), (k + 260, 0), (k + 40, h), (k - 160, h)], fill=55)
    img.paste(streak, (0, 0), m.filter(ImageFilter.GaussianBlur(20)))


def lotte():
    top, bottom = (176, 196, 210), (130, 152, 170)
    img = LT.vgrad(S, S, top, bottom)
    sky_streaks(img, top)
    d = ImageDraw.Draw(img)
    fh = S // 2
    step = int(S * 4.5 / 30)  # a mullion every 4.5 studs
    for f in range(2):
        y = f * fh
        d.rectangle([0, y, S, y + 12], fill=(150, 158, 166))  # floor line
        d.rectangle([0, y + fh - 70, S, y + fh], fill=(118, 136, 152))  # spandrel under the next floor
    for x in range(0, S + 1, step):
        d.rectangle([x - 6, 0, x + 6, S], fill=(214, 220, 226))  # silver mullion
        d.rectangle([x + 6, 0, x + 9, S], fill=(150, 160, 170))  # its shadow side
    LT.save(LT.grain(img, 5), OUT, "tower_lotte")


def kty_a():
    top, bottom = (120, 146, 170), (86, 110, 136)
    img = LT.vgrad(S, S, top, bottom)
    sky_streaks(img, top)
    d = ImageDraw.Draw(img)
    fh = S // 2
    stripe = int(S * 7.5 / 30)
    for f in range(2):
        y = f * fh
        d.rectangle([0, y + fh - 40, S, y + fh], fill=(70, 86, 104))
    for x in range(0, S + 1, stripe):
        d.rectangle([x - 34, 0, x + 34, S], fill=(44, 54, 66))  # dark spandrel stripe
    for x in range(stripe // 2, S + 1, stripe):
        d.rectangle([x - 4, 0, x + 4, S], fill=(160, 172, 184))
    LT.save(LT.grain(img, 5), OUT, "tower_kty_a")


def kty_b():
    top, bottom = (184, 210, 228), (140, 172, 196)
    img = LT.vgrad(S, S, top, bottom)
    sky_streaks(img, top)
    d = ImageDraw.Draw(img)
    fh = S // 2
    for f in range(2):
        y = f * fh
        d.rectangle([0, y, S, y + 28], fill=(236, 238, 240))  # white slab edge
    for x in range(int(S * 5 / 30), S, int(S * 10 / 30)):
        d.rectangle([x - 22, 0, x + 22, S], fill=(64, 78, 92))  # dark vertical strip
    LT.save(LT.grain(img, 5), OUT, "tower_kty_b")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    lotte()
    kty_a()
    kty_b()

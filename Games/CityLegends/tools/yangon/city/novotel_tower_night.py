"""Novotel Yangon Max towers at night (30 Nov 2026). The day tiles tower_white / tower_taupe (novotel_textures.py) have
one window per bay per floor at 20-80 % across and 20-70 % down. This picture covers 4 bays x 4 floors (2 x 2 day tiles)
with the same windows: a dark wall, about a third of the rooms lit warm, a few cool white, the rest dark (the owner's
dusk photo and guest night photos: the tower is dark with scattered lit rooms, not blue).
    cd tools/yangon/city && python novotel_tower_night.py   -> imports/textures/novotel/tower_night.png
"""
import os, random
from PIL import Image, ImageDraw, ImageFilter
import landmark_textures as LT
S = LT.S
random.seed(31)
WALL = (40, 38, 44)
img = LT.weather(Image.new("RGB", (S, S), WALL), 18, 40)
d = ImageDraw.Draw(img)
n = 4
bw, fh = S // n, S // n
for f in range(n):
    y = f * fh
    d.rectangle([0, y + fh - 14, S, y + fh - 6], fill=(30, 28, 32))
    for b in range(n):
        x = b * bw
        x0, x1 = x + int(bw * 0.2), x + int(bw * 0.8)
        y0, y1 = y + int(fh * 0.2), y + int(fh * 0.7)
        r = random.random()
        if r < 0.34:
            top, bot = (255, 206, 140), (226, 150, 80)
        elif r < 0.44:
            top, bot = (226, 232, 238), (180, 190, 200)
        elif r < 0.52:
            top, bot = (120, 92, 70), (90, 66, 50)  # curtain drawn, a lamp behind it
        else:
            top, bot = (22, 26, 34), (16, 18, 24)
        g = LT.vgrad(x1 - x0, y1 - y0, top, bot)
        img.paste(g, (x0, y0))
        d = ImageDraw.Draw(img)
        if r < 0.52:
            # curtains at the sides, a frame
            cw = int((x1 - x0) * random.choice([0.12, 0.2, 0.3]))
            d.rectangle([x0, y0, x0 + cw, y1], fill=LT.mul(top, 0.62))
            d.rectangle([x1 - cw, y0, x1, y1], fill=LT.mul(top, 0.62))
        d.rectangle([x0 - 6, y0 - 6, x1 + 6, y0], fill=(56, 54, 60))
        d.rectangle([x0 - 6, y1, x1 + 6, y1 + 10], fill=(64, 62, 68))
        d.rectangle([(x0 + x1) // 2 - 4, y0, (x0 + x1) // 2 + 4, y1], fill=(40, 40, 46))
LT.save(LT.grain(img, 6), os.path.join(LT.HERE, "..", "..", "..", "imports", "textures", "novotel"), "tower_night")
print("ok")

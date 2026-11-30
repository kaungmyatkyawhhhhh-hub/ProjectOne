"""Night versions of the mall facade tiles (30 Nov 2026), drawn on exactly the same grid as the day tiles in
landmark_textures_malls.py, so a SurfaceGui tiled over the wall at night lines up: solid parts go dark, glass shows lit
rooms (mostly warm white shop / office light, some dark sections).
    cd tools/yangon/city && python landmark_textures_malls_night.py -> imports/textures/malls/*_night.png
"""
import os, random
from PIL import Image, ImageDraw
import landmark_textures as LT
S = LT.S
OUT = os.path.join(LT.HERE, "..", "..", "..", "imports", "textures", "malls")
LIT = [((255, 236, 200), (240, 200, 140)), ((236, 242, 248), (196, 210, 222)), ((255, 214, 160), (230, 170, 100))]
DARK = ((26, 34, 44), (18, 22, 30))


def lit_strip(img, x0, y0, x1, y1, seg, p_lit=0.7, frame=(44, 46, 52)):
    d = ImageDraw.Draw(img)
    for x in range(x0, x1, seg):
        top, bot = random.choice(LIT) if random.random() < p_lit else DARK
        img.paste(LT.vgrad(min(seg, x1 - x), y1 - y0, top, bot), (x, y0))
    d = ImageDraw.Draw(img)
    for x in range(x0, x1 + 1, seg):
        d.rectangle([x - 5, y0, x + 5, y1], fill=frame)


def tile(name, solid, glass_fn):
    random.seed(hash(name) % 1000)
    img = Image.new("RGB", (S, S), solid)
    fh = S // 2
    for f in range(2):
        glass_fn(img, f * fh, fh)
    LT.save(img, OUT, name)


def junction(img, y, fh):
    lit_strip(img, 0, y + int(fh * 0.52) + 16, S, y + int(fh * 0.9), S // 12, 0.85)

def times_band(img, y, fh):
    lit_strip(img, 0, y + int(fh * 0.24), S, y + fh, S // 10, 0.65)

def hteal(img, y, fh):
    lit_strip(img, 0, y, S, y + fh - 30, S // 8, 0.6)
    ImageDraw.Draw(img).rectangle([0, y + int(fh * 0.5) - 6, S, y + int(fh * 0.5) + 6], fill=(40, 42, 46))

def hpanel(img, y, fh):
    d = ImageDraw.Draw(img)
    for i in range(8):
        cx = i * (S // 8) + S // 16
        top, bot = random.choice(LIT) if random.random() < 0.45 else DARK
        img.paste(LT.vgrad(140, int(fh * 0.36), top, bot), (cx - 70, y + int(fh * 0.3)))
        d = ImageDraw.Draw(img)
        for yy in range(y + int(fh * 0.3) + 30, y + int(fh * 0.66), 44):
            d.rectangle([cx - 70, yy, cx + 70, yy + 10], fill=(60, 62, 66))

def mtower(img, y, fh):
    lit_strip(img, 0, y, S, y + fh - 26, S // 6, 0.55, frame=(30, 40, 56))

def tres(img, y, fh):
    lit_strip(img, 0, y + 170, S, y + fh, S // 6, 0.5, frame=(24, 28, 40))
    d = ImageDraw.Draw(img)
    d.rectangle([0, y, S, y + 150], fill=(70, 72, 78))
    d.rectangle([0, y + fh - 236, S, y + fh - 226], fill=(90, 94, 100))


tile("mall_junction_band_night", (52, 54, 58), junction)
tile("mall_times_band_night", (56, 58, 62), times_band)
tile("mall_hledan_teal_night", (36, 40, 44), hteal)
tile("mall_hledan_panel_night", (54, 56, 60), hpanel)
tile("mall_mtower_night", (24, 34, 52), mtower)
tile("mall_times_res_night", (24, 30, 46), tres)
LT.sheet(OUT, ["mall_junction_band_night", "mall_times_band_night", "mall_hledan_teal_night", "mall_hledan_panel_night", "mall_mtower_night", "mall_times_res_night"])
print("ok")

"""product_icons.py: the 512 px picture of every product / pass for Roblox's own buy window and shop (25 Dec 2026).
Our studio photos (shopphotos, menuphotos) on the shop cards' dark blue with light rays. Roblox cuts the picture to a
circle: everything that matters stays inside it. Out: imports/sync/product_icons/<key>.png (the folder Studio may upload from).
python tools/ui_pack/product_icons.py"""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

N = 512
S, G = 'imports/ui_pack/shopphotos/', 'imports/ui_pack/menuphotos/'
OUT = 'imports/sync/product_icons/'
BLUE, GOLD, GREEN, PURPLE, ORANGE = (62, 104, 172), (190, 142, 58), (58, 138, 84), (112, 74, 176), (190, 100, 44)
ITEMS = { # key: (photo, light behind it, how much of the circle it fills, a word at the foot)
    'cash1': (S + 'cash_4.png', GREEN, .86, None), 'cash2': (S + 'cash_13.png', GREEN, .92, None),
    'cash3': (S + 'cash_38.png', GREEN, .96, None), 'cash4': (S + 'cash_80.png', GREEN, .99, None),
    'cash5': (S + 'cash_180.png', GOLD, 1.02, None),
    'boost': (S + 'boost.png', BLUE, 1.02, None), 'passes3': (S + 'passes3.png', GOLD, 1.06, None),
    'launch': (S + 'launch.png', PURPLE, 1.06, None), 'starter': (S + 'starter3.png', BLUE, 1.08, None),
    'garage': (G + 'garage_space.png', BLUE, 1.0, None),
    'cash2x': (S + 'cash2x.png', GREEN, 1.04, None), 'doublepay': (S + 'doublepay.png', BLUE, .98, None), 'vip': (S + 'vip.png', GOLD, 1.06, None),
    'sky': ('tools/market/crates_sheet.png', ORANGE, 1.04, None),
    'sky3': ('tools/market/crates_sheet.png', ORANGE, .94, '3x'), 'sky10': ('tools/market/crates_sheet.png', ORANGE, .94, '10x'),
    'gift_cash2x': (S + 'cash2x.png', GREEN, .94, 'GIFT'), 'gift_doublepay': (S + 'doublepay.png', BLUE, .74, 'GIFT'), 'gift_vip': (S + 'vip.png', GOLD, .94, 'GIFT'),
}

def ground(c):
    y, x = np.mgrid[0:N, 0:N].astype(float)
    dx, dy = x - N / 2, y - N * .47
    r, a = np.hypot(dx, dy) / (N / 2), np.arctan2(dy, dx)
    ray = np.clip(np.sin(a * 14 + .3) * 3 + .5, 0, 1) * np.clip(r * 1.6, 0, 1) * np.clip(1.35 - r, 0, 1) # (soft-edged, gone at the middle and the rim)
    glow = np.exp(-(r / .62) ** 2)
    base = np.array([17, 21, 32.])
    im = base + (np.array(c) * .95 - base) * (glow * .85 + ray * .2)[..., None]
    return Image.fromarray(np.clip(im, 0, 255).astype('uint8')).convert('RGBA')

os.makedirs(OUT, exist_ok=True)
for key, (src, c, fill, word) in ITEMS.items():
    im = Image.open(src).convert('RGBA')
    if key.startswith('sky'):
        im = im.crop((0, 336, 512, 668)) # (its place on the sheet: crate_art.AT)
    im = im.crop(im.getbbox())
    k = (N - 26) * fill / math.hypot(*im.size)
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    bg = ground(c)
    at = ((N - im.width) // 2, round(N * (.44 if word else .5) - im.height / 2))
    sh = Image.new('RGBA', (N, N))
    sh.paste((0, 0, 0, 150), (at[0], at[1] + 12), im.getchannel('A'))
    bg.alpha_composite(sh.filter(ImageFilter.GaussianBlur(12)))
    bg.alpha_composite(im, at)
    if word:
        f = ImageFont.truetype('C:/Windows/Fonts/bahnschrift.ttf', 118 if key.startswith('sky') else 82)
        f.set_variation_by_axes([700, 100])
        ImageDraw.Draw(bg).text((N / 2, N * .8), word, font=f, fill='white', anchor='mm', stroke_width=7, stroke_fill=(12, 15, 22))
    bg.convert('RGB').save(OUT + key + '.png')
# a sheet, cut to the circle as Roblox shows them, big and small
keys, W = list(ITEMS), 230
sheet = Image.new('RGB', (W * 9, 3 * (W + 80)), (236, 238, 240))
m = Image.new('L', (N, N))
ImageDraw.Draw(m).ellipse((0, 0, N - 1, N - 1), fill=255)
for i, k in enumerate(keys):
    im = Image.open(OUT + k + '.png').convert('RGBA'); im.putalpha(m)
    x, y = i % 9 * W, i // 9 * (W + 80)
    a, b = im.resize((W - 14, W - 14), Image.LANCZOS), im.resize((56, 56), Image.LANCZOS)
    sheet.paste(a, (x + 7, y + 4), a); sheet.paste(b, (x + 7, y + W + 4), b)
    ImageDraw.Draw(sheet).text((x + 72, y + W + 24), k, fill=(20, 20, 20))
sheet.save(OUT + '_sheet.jpg', quality=88)

"""shop_art.py: the printed things in the Robux shop's photos (shop_photos.py), all drawn here: our made-up banknote (no words, no numbers,
no real country's note), the paper band, number plates (as Plates.draw makes them in the game), the clock's dial, the pay envelope's print.
  python tools/ui_pack/shop_art.py <out folder>"""
import glob
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

INK, MID, PALE, WARM = (22, 58, 40), (64, 110, 80), (120, 160, 126), (176, 150, 96)


def rosette(d, x, y, R, col, w=2, n=11, k=0.32, turns=1, r0=0.0, petals=5):
    """an engraver's rosette: n wavy rings, each turned a little"""
    for j in range(n):
        q = r0 + (1 - r0) * (j + 1) / n
        p = [(x + R * q * (1 + k * 0.35 * math.sin(petals * a + j * 0.55)) * math.cos(a), y + R * q * (1 + k * 0.35 * math.sin(petals * a + j * 0.55)) * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 361)]
        d.line(p, fill=col, width=w, joint='curve')


def spiro(d, x, y, R, col, w=2, a=7, b=3, ry=None):
    p = []
    for t in np.linspace(0, 2 * math.pi * b, 1800):
        r = 0.62 + 0.38 * math.cos(a * t / b)
        p.append((x + R * r * math.cos(t), y + (ry or R) * r * math.sin(t)))
    d.line(p, fill=col, width=w, joint='curve')


def pagoda(d, x, y, h, col):
    """a bell-shaped stupa: terraces, bell, rings, bud, spire; (x, y) = the middle of its foot"""
    prof = [(0.46, 0), (0.46, 0.05), (0.40, 0.05), (0.40, 0.10), (0.34, 0.10), (0.34, 0.155), (0.28, 0.155), (0.28, 0.20), (0.245, 0.21), (0.215, 0.26), (0.185, 0.33), (0.165, 0.39),
            (0.125, 0.43), (0.13, 0.445), (0.105, 0.47), (0.11, 0.485), (0.085, 0.51), (0.09, 0.525), (0.066, 0.55), (0.066, 0.57), (0.078, 0.60), (0.062, 0.65), (0.034, 0.70), (0.022, 0.78), (0.040, 0.80), (0.012, 0.86), (0.006, 1.0)]
    d.polygon([(x + a * h, y - b * h) for a, b in prof] + [(x - a * h, y - b * h) for a, b in reversed(prof)], fill=col)


def note(out, k=2):
    W, H = 1500 * k, 720 * k
    rng = np.random.default_rng(4)
    im = Image.new('RGB', (W, H), (196, 208, 182))
    d = ImageDraw.Draw(im)
    m = 46 * k
    # the soft colour under the print: green to a little warm and back
    x = np.linspace(0, 1, W)[None, :, None]; y = np.linspace(0, 1, H)[:, None, None]
    g = np.array((138, 176, 140)) * (1 - np.exp(-((x - 0.72) / 0.20) ** 2)) + np.array((184, 180, 128)) * np.exp(-((x - 0.72) / 0.20) ** 2)
    g = g + (np.array((112, 162, 128)) - g) * np.exp(-((x - 0.2) / 0.22) ** 2) * (0.6 + 0.4 * np.sin(y * 9))
    tint = Image.fromarray(np.clip(np.broadcast_to(g, (H, W, 3)), 0, 255).astype(np.uint8))
    mask = Image.new('L', (W, H), 0); ImageDraw.Draw(mask).rectangle((m, m, W - m, H - m), fill=235)
    im.paste(tint, (0, 0), mask)
    # fine waves all over
    for j in range(-6, 96):
        p = [(X, m + (j + 0.5) * (H - 2 * m) / 90 + 9 * k * math.sin(X / (62 * k) + j * 0.22) + 5 * k * math.sin(X / (23 * k) - j * 0.13)) for X in range(m, W - m + 1, 6 * k)]
        p = [(a, min(max(b, m), H - m)) for a, b in p]
        d.line(p, fill=PALE if j % 3 else (134, 160, 118), width=k)
    # the frame: a woven band
    fw = 58 * k
    for ph in range(6):
        for y0 in (m + fw / 2, H - m - fw / 2):
            d.line([(X, y0 + fw * 0.44 * math.sin(X / (15 * k) + ph * math.pi / 3)) for X in range(m, W - m + 1, 2 * k)], fill=INK if ph % 2 else MID, width=2 * k)
        for x0 in (m + fw / 2, W - m - fw / 2):
            d.line([(x0 + fw * 0.44 * math.sin(Y / (15 * k) + ph * math.pi / 3), Y) for Y in range(m, H - m + 1, 2 * k)], fill=INK if ph % 2 else MID, width=2 * k)
    for q, w in ((0, 5), (fw, 4), (fw + 9 * k, 2)):
        d.rectangle((m + q, m + q, W - m - q, H - m - q), outline=INK, width=w * k)
    # the four corners: a flower, never a number
    for cx in (m + 62 * k, W - m - 62 * k):
        for cy in (m + 62 * k, H - m - 62 * k):
            d.ellipse((cx - 60 * k, cy - 60 * k, cx + 60 * k, cy + 60 * k), fill=(192, 206, 180), outline=INK, width=4 * k)
            rosette(d, cx, cy, 44 * k, INK, 2 * k, 7, 0.9, petals=8)
    # left: a big rosette
    cx, cy = 385 * k, H // 2
    d.ellipse((cx - 205 * k, cy - 205 * k, cx + 205 * k, cy + 205 * k), fill=(186, 204, 176))
    rosette(d, cx, cy, 196 * k, MID, 2 * k, 26, 0.55, petals=12)
    for a in (7, 11):
        spiro(d, cx, cy, 186 * k, INK, 2 * k, a, 3)
    rosette(d, cx, cy, 66 * k, INK, 3 * k, 9, 0.9, petals=6)
    # right: the pagoda in its oval
    cx, rx, ry = 1105 * k, 232 * k, 236 * k
    d.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=(208, 214, 186), outline=INK, width=6 * k)
    for j in range(70):  # the sky: engraved lines, closer toward the ground
        yy = cy - ry + (j / 70) ** 0.8 * 2 * ry
        q = 1 - ((yy - cy) / ry) ** 2
        if q > 0.002:
            hw = rx * math.sqrt(q) - 5 * k
            d.line((cx - hw, yy, cx + hw, yy), fill=(140, 166, 132), width=max(1, int((1 + j / 40) * k)))
    base = cy + 128 * k
    for dx, h in ((-134, 96), (134, 96), (-92, 150), (92, 150)):
        pagoda(d, cx + dx * k, base, h * k, MID)
    pagoda(d, cx, base, 336 * k, INK)
    lay = Image.new('RGB', (W, H), INK); o = Image.new('L', (W, H), 0); q = ImageDraw.Draw(o)
    for j in range(60):  # light side of the bell: thin cuts
        q.line((cx - 130 * k, base - j * 6.2 * k, cx - 12 * k, base - j * 6.2 * k), fill=95, width=2 * k)
    s = Image.new('L', (W, H), 0); pagoda(ImageDraw.Draw(s), cx - 3 * k, base, 330 * k, 255)
    o = Image.fromarray((np.array(o).astype(int) * np.array(s) // 255).astype(np.uint8))
    im.paste(Image.new('RGB', (W, H), (176, 196, 166)), (0, 0), o)
    d.rectangle((cx - 186 * k, base, cx + 186 * k, base + 7 * k), fill=INK)
    d.arc((cx - rx - 12 * k, cy - ry - 12 * k, cx + rx + 12 * k, cy + ry + 12 * k), 0, 360, fill=WARM, width=4 * k)
    # middle: plain bars of engraved lines (the band sits on it)
    for j in range(36):
        yy = cy - 150 * k + j * 8.6 * k
        d.line((640 * k, yy, 838 * k, yy), fill=MID if j % 4 else INK, width=2 * k)
    # paper: fibres and a little wear, fold in the middle
    a = np.array(im.resize((W // 2, H // 2), Image.LANCZOS)).astype(np.float32)
    h, w = a.shape[:2]
    n = np.array(Image.fromarray((rng.random((h // 40 + 1, w // 40 + 1)) * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)).astype(np.float32) / 255 - 0.5
    a *= (1 + 0.10 * n + 0.035 * (rng.random((h, w)) - 0.5))[..., None]
    a[:, int(w * 0.5) - 1:int(w * 0.5) + 1] *= 0.96
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(out)


def band(out):
    """the strap round the middle: 300 x 720 = the top face; a tiny stamp"""
    k = 2
    im = Image.new('RGB', (300 * k, 720 * k), (238, 233, 218)); d = ImageDraw.Draw(im)
    for x in (22, 278):
        d.line((x * k, 0, x * k, 720 * k), fill=(178, 142, 66), width=9 * k)
    cx, cy = 150 * k, 360 * k
    d.ellipse((cx - 74 * k, cy - 74 * k, cx + 74 * k, cy + 74 * k), outline=(40, 84, 66), width=8 * k)
    pagoda(d, cx, cy + 46 * k, 96 * k, (40, 84, 66))
    im.resize((300, 720), Image.LANCZOS).save(out)


def plate(out, text, top=None, taxi=False):
    """as Plates.draw: black (taxi: red) with a white rim, Oswald Bold"""
    f = sorted(glob.glob(os.path.expandvars('%LOCALAPPDATA%/Roblox/Versions/*/content/fonts/Oswald-Bold.ttf')))[0]
    W, H = 960, 460
    im = Image.new('RGB', (W * 2, H * 2), (150, 14, 20) if taxi else (10, 10, 12)); d = ImageDraw.Draw(im)
    fg = (246, 246, 242)
    d.rounded_rectangle((26, 26, W * 2 - 27, H * 2 - 27), 70, outline=fg, width=18)

    def line(t, y0, y1, wide=0.86):
        s = 1200
        while True:
            q = ImageFont.truetype(f, s); b = q.getbbox(t)
            if b[3] - b[1] <= (y1 - y0) * H * 2 and b[2] - b[0] <= wide * W * 2:
                break
            s -= 6
        d.text((W - (b[0] + b[2]) / 2, (y0 + y1) * H - (b[1] + b[3]) / 2), t, font=q, fill=fg)
    if top:
        line(top, 0.12, 0.27); line(text, 0.36, 0.86)
    else:
        line(text, 0.15, 0.85)
    im.resize((W, H), Image.LANCZOS).save(out)


def dial(out):
    """a rally clock: white, plain strokes, no numbers, no name; the first quarter in our gold"""
    k, R = 2, 500
    im = Image.new('RGB', (1000 * k, 1000 * k), (236, 236, 230)); d = ImageDraw.Draw(im)
    c = R * k
    at = lambda r, a: (c + r * k * math.sin(a), c - r * k * math.cos(a))
    d.ellipse((c - 470 * k, c - 470 * k, c + 470 * k, c + 470 * k), outline=(30, 32, 36), width=5 * k)
    for i in range(60):
        a = i * math.pi / 30
        big = i % 5 == 0
        d.line((*at(455, a), *at(370 if big else 418, a)), fill=(22, 24, 28), width=(26 if i % 15 == 0 else 18 if big else 7) * k)
    d.ellipse((c - 250 * k, c - 250 * k, c + 250 * k, c + 250 * k), outline=(196, 196, 190), width=3 * k)
    im.resize((1000, 1000), Image.LANCZOS).save(out)


def envelope(out):
    """brown kraft, two ruled lines for a name"""
    rng = np.random.default_rng(9)
    W, H = 700, 1200
    a = np.ones((H, W, 3), np.float32) * np.array((184, 138, 92), np.float32)
    soft = lambda n: np.array(Image.fromarray((rng.random((H // n, W // n)) * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)).astype(np.float32) / 255 - 0.5
    a *= (1 + 0.05 * soft(90) + 0.04 * soft(12) + 0.05 * (rng.random((H, W)) - 0.5))[..., None]
    x, y = np.arange(W)[None, :], np.arange(H)[:, None]
    line = lambda d, w: np.exp(-(d / w) ** 2)
    a *= (1 - 0.30 * line(y - 1085, 5) + 0.10 * line(y - 1096, 6) - 0.22 * line(np.minimum(x, W - 1 - x), 22) - 0.10 * line(y - 300 - 0.10 * x, 5) + 0.06 * line(y - 309 - 0.10 * x, 5))[..., None]  # the folded foot, the side folds, one crease
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)); d = ImageDraw.Draw(im)
    for _ in range(350):  # fibres
        x, y, t, L = rng.random() * W, rng.random() * H, rng.random() * 3.14, 4 + rng.random() * 14
        d.line((x, y, x + L * math.cos(t), y + L * math.sin(t)), fill=(150, 104, 60) if rng.random() < 0.6 else (212, 168, 116), width=1)
    ink = (74, 50, 30)
    d.rounded_rectangle((120, 520, 580, 800), 18, fill=(232, 226, 208), outline=ink, width=8)
    d.line((165, 640, 535, 640), fill=ink, width=7); d.line((165, 730, 430, 730), fill=ink, width=7)
    im.filter(ImageFilter.GaussianBlur(0.6)).save(out)


def all_of(o):
    os.makedirs(o, exist_ok=True)
    note(o + '/note.png'); band(o + '/band.png'); dial(o + '/dial.png'); envelope(o + '/envelope.png')
    plate(o + '/plate_vip.png', 'VIP'); plate(o + '/plate_launch.png', 'LAUNCH 1'); plate(o + '/plate_taxi.png', 'AA-4271', 'YGN', True)


if __name__ == '__main__':
    all_of(sys.argv[1])

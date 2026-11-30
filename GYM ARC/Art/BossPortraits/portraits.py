# portraits.py: boss portrait tiles for the objective card (30 Nov 2026, overhaul).
# raw/<Name>.jpg = a Play capture of the boss's copy on a flat key wall (magenta, or green for pink / violet bosses),
# head and shoulders, HUD in the corners. Out: out/<Name>.png, 256 px: a rounded navy tile, the boss cut out inside it.
#   python portraits.py
import glob, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
here = os.path.dirname(os.path.abspath(__file__))
CROP = (360, 92, 860, 592)          # the head-and-shoulders square, clear of the HUD (review r6: 10% tighter)
SIZE = 256
done = []
for path in sorted(glob.glob(os.path.join(here, "raw", "*.jpg"))):
    name = os.path.splitext(os.path.basename(path))[0]
    im = Image.open(path).convert("RGB").crop(CROP)
    a = np.asarray(im).astype(np.float32)
    bg = np.median(a[5:60, 5:60].reshape(-1, 3), axis=0)           # the wall's colour (top-left corner)
    dist = np.sqrt(((a - bg) ** 2).sum(axis=2))
    # soft key: fully out under 38, fully in over 80
    alpha = np.clip((dist - 38) / 42, 0, 1)
    # despill: pull the wall's hue out of the half-transparent edge
    edge = (alpha > 0) & (alpha < 1)
    grey = a.mean(axis=2, keepdims=True)
    a[edge] = a[edge] * 0.55 + np.repeat(grey, 3, axis=2)[edge] * 0.45
    cut = Image.fromarray(np.dstack([a, alpha * 255]).astype(np.uint8), "RGBA")
    al = cut.getchannel("A").filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    cut.putalpha(al)
    big = 512
    cut = cut.resize((big, big), Image.LANCZOS)
    # the tile: a navy gradient, a lighter edge, the boss inside (clipped by the rounded corners)
    tile = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    grad = Image.new("RGBA", (big, big))
    gd = ImageDraw.Draw(grad)
    top, bot = (58, 61, 70), (16, 17, 21)  # (30 Nov, owner: black glass, not the blue tile)
    for y in range(big):
        k = y / (big - 1)
        gd.line([(0, y), (big, y)], fill=tuple(int(top[i] + (bot[i] - top[i]) * k) for i in range(3)) + (255,))
    # a navy outline round the boss so he pops off the tile
    grown = cut.getchannel("A").filter(ImageFilter.MaxFilter(11)).filter(ImageFilter.GaussianBlur(1.2)).point(lambda v: 255 if v > 110 else 0)
    line = Image.new("RGBA", (big, big), (2, 3, 4, 0)); line.putalpha(grown)
    body = Image.alpha_composite(Image.alpha_composite(grad, line), cut)
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle([6, 6, big - 7, big - 7], 92, fill=255)
    tile.paste(body, (0, 0), mask)
    ImageDraw.Draw(tile).rounded_rectangle([6, 6, big - 7, big - 7], 92, outline=(176, 182, 196, 255), width=6)
    final = tile.resize((SIZE, SIZE), Image.LANCZOS)
    final.save(os.path.join(here, "out", name + ".png"))
    done.append((name, final))
sheet = Image.new("RGB", (len(done) * 270 + 10, 360), (34, 54, 83))
d = ImageDraw.Draw(sheet)
for i, (name, im) in enumerate(done):
    sheet.paste(im, (i * 270 + 10, 10), im)
    small = im.resize((56, 56), Image.LANCZOS)
    sheet.paste(small, (i * 270 + 110, 280), small)
    d.text((i * 270 + 14, 345), name, fill=(245, 247, 252))
sheet.save(os.path.join(here, "out", "sheet.png"))
print("ok", len(done))

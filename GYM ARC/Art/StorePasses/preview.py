"""Preview every out/*.png on dark navy and light grey, at 256 and 64 px. usage: python preview.py [keys...]"""
import sys, os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
keys = sys.argv[1:] or sorted(f[:-4] for f in os.listdir(os.path.join(HERE, "out")) if f.endswith(".png"))
BGS = [(16, 22, 40), (236, 238, 242)]
cell = 280
W = cell * len(keys)
sheet = Image.new("RGB", (W, cell * 2 + 100), (0, 0, 0))
for r, bg in enumerate(BGS):
    ImageDraw.Draw(sheet).rectangle([0, r * (cell + 50), W, r * (cell + 50) + cell + 50], fill=bg)
    for i, k in enumerate(keys):
        im = Image.open(os.path.join(HERE, "out", k + ".png")).convert("RGBA")
        big = im.resize((256, 256), Image.LANCZOS)
        sheet.paste(big, (i * cell + 12, r * (cell + 50) + 8), big)
        sm = im.resize((48, 48), Image.LANCZOS)
        sheet.paste(sm, (i * cell + 220, r * (cell + 50) + 270), sm)
        ImageDraw.Draw(sheet).text((i * cell + 12, r * (cell + 50) + 285), k, fill=(255, 255, 255) if r == 0 else (20, 20, 20))
p = os.path.join(HERE, "preview_check.png")
sheet.save(p)
print(p)

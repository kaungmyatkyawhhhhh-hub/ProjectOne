"""Silver's frame | ours, one row per beat of the join sequence (17 Dec, parent: "make a side-by-side sheet for each beat").
Usage: python side_by_side.py <silver_dir> <ours_dir> <out.jpg>
Beats (file names in both dirs): 1_loading, 2_ready, 3_walk, 4_hall, 5_title
"""
import sys, os
from PIL import Image, ImageDraw, ImageFont

S, O, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
BEATS = [("1_loading", "Loading"), ("2_ready", "READY! / gym fades in"), ("3_walk", "Walk-in (letterbox, Skip)"),
         ("4_hall", "Into the hall"), ("5_title", "Title: logo + Play")]
W, H = 800, 450
f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", 26)
sheet = Image.new("RGB", (W * 2 + 30, (H + 44) * len(BEATS) + 50), (22, 22, 24))
d = ImageDraw.Draw(sheet)
d.text((10, 12), "SILVER'S GYM", font=f, fill=(200, 200, 200))
d.text((W + 30, 12), "GYM ARC (ours)", font=f, fill=(246, 199, 90))
for i, (key, label) in enumerate(BEATS):
    y = 50 + i * (H + 44)
    d.text((10, y + 4), f"{i + 1}. {label}", font=f, fill=(255, 255, 255))
    for j, folder in enumerate((S, O)):
        p = next((os.path.join(folder, n) for n in os.listdir(folder) if n.startswith(key)), None)
        x = 10 + j * (W + 10)
        if p:
            im = Image.open(p).convert("RGB")
            im = im.resize((W, round(im.height * W / im.width)))
            im = im.crop((0, 0, W, min(H, im.height)))
            sheet.paste(im, (x, y + 38))
        else:
            d.text((x + 20, y + 200), "(missing)", font=f, fill=(255, 80, 80))
sheet.save(OUT, quality=90)
print(OUT, sheet.size)

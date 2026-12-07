# Contact sheet of every rich look as it reads ON THE BODY: a 450 x 300 band of the lit preview stretched back to
# square (limb UVs stretch the tile ~1.5x along the limb, measured). Output: sheet_body_view.png
import os, json
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
names = sorted(d for d in os.listdir(HERE) if os.path.isfile(os.path.join(HERE, d, d + "_preview_lit.png")))
C, S = 8, 220
sheet = Image.new("RGB", (C * S, ((len(names) + C - 1) // C) * (S + 18)), (20, 20, 24))
dr = ImageDraw.Draw(sheet)
for i, n in enumerate(names):
    a = Image.open(os.path.join(HERE, n, n + "_preview_lit.png")).convert("RGB")
    b = a.crop((0, 0, 450, 300)).resize((S, S), Image.LANCZOS)  # v4: 450 px around x 300 px along (x1.5 on the body)
    x, y = (i % C) * S, (i // C) * (S + 18)
    sheet.paste(b, (x, y + 18)); dr.text((x + 4, y + 3), n, fill=(230, 230, 230))
sheet.save(os.path.join(HERE, "sheet_body_view.png")); print(len(names), "looks")

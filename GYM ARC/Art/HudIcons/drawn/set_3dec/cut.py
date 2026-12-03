# cut.py: cut the 3 Dec ChatGPT sheet (STATS, MENU, NEXT GOAL, DAILY GIFT + 2 alternatives) with cut_blocky.py's keying.
import os, numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, "..", "cut_blocky.py"), encoding="utf-8").read()
exec(src.split("done = []")[0])  # key(), pieces(), finish(), SIZE
names = ["stats", "menu", "nextgoal", "gift", "stats_tape", "menu_locker"]
rgba = key(Image.open(os.path.join(HERE, "sheet_raw.png")))
boxes, lab = pieces(rgba, len(names))
assert len(boxes) == len(names), len(boxes)
check = Image.new("RGB", (len(names) * 140 + 20, 160), (24, 26, 34))
for n, ((x0, y0, x1, y1, i), name) in enumerate(zip(boxes, names)):
    cut = rgba[y0:y1, x0:x1].copy()
    own = ndimage.binary_dilation(lab[y0:y1, x0:x1] == i, iterations=4)
    cut[..., 3] = np.where(own, cut[..., 3], 0)
    icon = finish(Image.fromarray(cut, "RGBA"))
    icon.save(os.path.join(HERE, "out", name + ".png"))
    small = icon.resize((120, 120), Image.LANCZOS)
    check.paste(small, (20 + n * 140, 20), small)
check.save(os.path.join(HERE, "out", "check.png"))
print("ok", [b[:4] for b in boxes])

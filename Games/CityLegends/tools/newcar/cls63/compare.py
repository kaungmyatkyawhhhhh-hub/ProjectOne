"""Real photo and our render next to each other:  python compare.py <folder with p_<view>.png> <out.jpg>   (stays in build/: the photos show the maker's sign and plates)"""
import sys, os
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); REF = os.path.join(HERE, "../../../build/new4/bentz_cls63s/ref/"); W, H = 900, 600; L = ["front34_red", "front", "side", "rear", "rear34_white", "lamp"]
def crop(i):
    a = np.asarray(i.convert("L")).astype(float) > 30; r, c = np.flatnonzero(a.mean(1) > .25), np.flatnonzero(a.mean(0) > .25); return i.crop((c[0] + 3, r[0] + 3, c[-1] - 2, r[-1] - 2))
def fit(i): k = max(W / i.width, H / i.height); i = i.resize((round(i.width * k), round(i.height * k)), Image.LANCZOS); x, y = (i.width - W) // 2, (i.height - H) // 2; return i.crop((x, y, x + W, y + H))
o = Image.new("RGB", (2 * W + 10, len(L) * (H + 10)), (20, 20, 20))
for k, n in enumerate(L): o.paste(fit(crop(Image.open(REF + n + ".jpg").convert("RGB"))), (0, k * (H + 10))); o.paste(fit(Image.open(os.path.join(sys.argv[1], "p_%s.png" % n)).convert("RGB")), (W + 10, k * (H + 10)))
o.save(sys.argv[2], quality=90); print(o.size)

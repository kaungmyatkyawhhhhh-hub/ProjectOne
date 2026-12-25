"""shop_signs_glow.py (26 Dec 2026): which shop signs are lit boxes at night. Reads the sign cells of shop_sign_atlas.py and writes
imports/sync/signs/shop_signs_glow_1/2.png (512 px): lit signs bright (a little brighter in the middle, where the tubes are), the rest black."""
import os, random, numpy as np
from PIL import Image
import shop_sign_atlas as A
random.seed(26)
for atlas in (1, 2):
    im = np.zeros((1024, 1024), np.float32)
    n = 0
    got = A.cells(atlas)
    for sign, (x0, y0, x1, y1) in got:
        if "box" not in sign["look"] and random.random() > .5: continue
        n += 1
        h = np.linspace(-1, 1, y1 - y0)[:, None]; w = np.linspace(-1, 1, x1 - x0)[None]
        im[y0:y1, x0:x1] = (1 - .3 * h * h) * (1 - .18 * w * w) * random.uniform(.7, 1)
    Image.fromarray(np.uint8(im * 255)).resize((512, 512), Image.LANCZOS).convert("RGB").save(os.path.join(A.OUT, f"shop_signs_glow_{atlas}.png"))
    print(atlas, n, "lit of", len(got))

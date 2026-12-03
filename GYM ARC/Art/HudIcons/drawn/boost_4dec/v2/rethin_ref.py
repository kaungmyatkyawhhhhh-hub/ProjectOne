# rethin_ref.py: shop.png / trainers.png have no raw source left; strip their thick navy halo (pixels close to the
# navy) and give them the same thin ring as cut.py. Writes out/shop_thin.png, out/trainers_thin.png.
import os, numpy as np
from PIL import Image
from scipy import ndimage
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, "cut.py"), encoding="utf-8").read()
exec(src.split("def cut_sheet")[0])  # finish(), NAVY, SIZE, OUTLINE_PX
for n in ("shop", "trainers"):
    im = np.asarray(Image.open(os.path.join(HERE, "..", "out", n + ".png")).convert("RGBA")).astype(np.float32)
    d = np.sqrt(((im[..., :3] - np.array(NAVY)) ** 2).sum(axis=2))
    obj = (d > 60) & (im[..., 3] > 200)
    obj = ndimage.binary_opening(obj, iterations=1)
    lab, k = ndimage.label(obj)
    sizes = ndimage.sum(obj, lab, range(1, k + 1))
    keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s > 80])
    keep = ndimage.binary_fill_holes(keep) | keep
    a = np.where(keep, 255, 0).astype(np.uint8)
    a = np.asarray(Image.fromarray(a).filter(ImageFilter.GaussianBlur(0.7)))
    out = np.dstack([im[..., :3].astype(np.uint8), np.minimum(a, im[..., 3].astype(np.uint8))])
    ys, xs = np.where(keep)
    piece = Image.fromarray(out, "RGBA").crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    finish(piece).save(os.path.join(HERE, "out", n + "_thin.png"))
print("ok")

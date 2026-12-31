"""clump_atlas.py (31 Dec 2026): packs clump_render.py's four leaf clumps and the old bark strip into one 1024 picture.
  python tools/trees/clump_atlas.py  -> imports/trees/clump_atlas.png + .json"""
import json, os
import numpy as np
from PIL import Image
from scipy.ndimage import uniform_filter
R = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(R, "imports", "trees")
P = {"rain": (0, 0), "rain2": (512, 0), "broad": (0, 435), "loose": (512, 435)}
atlas = Image.new("RGBA", (1024, 1024))
for k, at in P.items():
    im = Image.open(os.path.join(R, "build", "trees", "v3", "clump_%s.png" % k)).convert("RGBA").resize((512, 435), Image.LANCZOS)
    a = np.asarray(im).copy(); a[:4], a[-4:], a[:, :4], a[:, -4:] = 0, 0, 0, 0      # nothing touches the next cell
    atlas.paste(Image.fromarray(a), at)
atlas.paste(Image.open(os.path.join(OUT, "tree_atlas.png")).convert("RGBA").crop((0, 872, 1024, 1024)), (0, 872))
a = np.asarray(atlas).astype(float); rgb, al = a[..., :3], a[..., 3:] / 255
fill, done = rgb.copy(), al[..., 0] > .5                                   # leaf colour runs on under the clear pixels
f = lambda z, s: uniform_filter(z, (2 * s + 1, 2 * s + 1, 1), mode="nearest")
for s in (2, 4, 8, 16, 32, 64):
    B = f(al, s); m = (~done) & (B[..., 0] > .01); fill[m] = (f(rgb * al, s) / np.maximum(B, 1e-4))[m]; done |= m
leaf = fill[:870]; blur = f(leaf, 2); leaf = np.clip(leaf + .7 * (leaf - blur), 0, 255); fill[:870] = 255 * (leaf / 255) ** .78 * .96; grey = fill[:870].mean(-1, keepdims=True); fill[:870] = (fill[:870] * .82 + grey * .18) * [1.03, .97, 1.0]; fill = fill.clip(0, 255)   # crisper, and the shade dark green, not black
sharp = np.clip((al - .5) * 1.4 + .56, 0, 1); sharp[al == 0] = 0            # thin leaves survive when the picture shrinks
Image.fromarray(np.dstack([fill.clip(0, 255), sharp[..., 0] * 255]).astype("uint8"), "RGBA").save(os.path.join(OUT, "clump_atlas.png"))
json.dump({k: [x, y, 512, 435] for k, (x, y) in P.items()}, open(os.path.join(OUT, "clump_atlas.json"), "w"))
for k, (x, y) in P.items(): print(k, "filled %.0f%%" % ((sharp[y:y + 435, x:x + 512, 0] > .5).mean() * 100))

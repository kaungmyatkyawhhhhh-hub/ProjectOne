# key the magenta, find each piece's side/top silhouette box, save masks for the gates (8 Dec, worker lift-fx)
import numpy as np, json
from PIL import Image
from scipy import ndimage
im = np.asarray(Image.open("sheet_chatgpt.png").convert("RGB")).astype(int)
r, g, b = im[..., 0], im[..., 1], im[..., 2]
fg = ~((r > 200) & (b > 180) & (g < 90))  # not magenta
fg[:200] = False  # title + labels
# columns per piece (x ranges from the sheet), rows: side 200-560, top 570-930
cols = {"ICE_SPIKE": (110, 380), "FROST_RING": (400, 720), "SHARD": (760, 900), "CHIPS": (940, 1200), "FREEZE_FLASH": (1210, 1536)}
rows = {"side": (200, 570), "top": (570, 960)}
out = {}
for k, (x0, x1) in cols.items():
    for v, (y0, y1) in rows.items():
        m = fg[y0:y1, x0:x1]
        m = ndimage.binary_opening(m, iterations=1)
        lab, n = ndimage.label(m)
        if n == 0: continue
        sizes = ndimage.sum(m, lab, range(1, n + 1))
        keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s > 150])
        ys, xs = np.nonzero(keep)
        if len(xs) == 0: continue
        bx = [int(xs.min() + x0), int(ys.min() + y0), int(xs.max() + x0), int(ys.max() + y0)]
        Image.fromarray((keep[bx[1]-y0:bx[3]-y0+1, bx[0]-x0:bx[2]-x0+1] * 255).astype(np.uint8)).save(f"mask_{k}_{v}.png")
        out[f"{k}_{v}"] = {"box": bx, "w": bx[2] - bx[0] + 1, "h": bx[3] - bx[1] + 1}
json.dump(out, open("trace.json", "w"), indent=1)
for k, v in out.items(): print(k, v["box"], v["w"], v["h"])

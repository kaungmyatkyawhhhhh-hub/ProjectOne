# silhouette IoU: sheet masks (sheet/mask_*.png) vs Blender renders (gate/az_*.png), both cropped to their bbox and
# resized to the sheet crop's size (aspect from the sheet). Writes gate/az_iou.json + gate/az_cmp.png (sheet | render | diff)
import numpy as np, json, glob, os
from PIL import Image
out, tiles = {}, []
for f in sorted(glob.glob("sheet/mask_*.png")):
    key = os.path.basename(f)[5:-4]
    if key.startswith("FREEZE"): continue
    r = f"gate/az_{key}.png"
    if not os.path.exists(r): continue
    S = np.asarray(Image.open(f).convert("L")) > 127
    R = np.asarray(Image.open(r).convert("L")) > 40
    ys, xs = np.nonzero(R); R = R[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    Rr = np.asarray(Image.fromarray((R * 255).astype(np.uint8)).resize((S.shape[1], S.shape[0]))) > 127
    iou = (S & Rr).sum() / max((S | Rr).sum(), 1)
    aspS, aspR = S.shape[1] / S.shape[0], R.shape[1] / R.shape[0]
    out[key] = {"iou": round(float(iou), 3), "aspect_sheet": round(aspS, 3), "aspect_render": round(aspR, 3)}
    h = 160; w = lambda a: max(int(a.shape[1] * h / a.shape[0]), 8)
    def im(a, c): z = np.zeros(a.shape + (3,), np.uint8); z[a] = c; return Image.fromarray(z).resize((w(a), h))
    d = np.zeros(S.shape + (3,), np.uint8); d[S & ~Rr] = (255, 60, 60); d[Rr & ~S] = (60, 160, 255); d[S & Rr] = (230, 230, 230)
    tiles.append([im(S, (255, 255, 255)), im(R, (120, 220, 255)), Image.fromarray(d).resize((w(S), h))])
json.dump(out, open("gate/az_iou.json", "w"), indent=1)
W = max(sum(t.size[0] for t in row) + 40 for row in tiles); cmp = Image.new("RGB", (W, 170 * len(tiles)), (20, 20, 30))
for i, row in enumerate(tiles):
    x = 0
    for t in row: cmp.paste(t, (x, i * 170)); x += t.size[0] + 20
cmp.save("gate/az_cmp.png")
for k, v in out.items(): print(k, v)

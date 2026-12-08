# silhouette IoU: sheet masks vs Blender ortho renders (both cropped to bbox; the render is resized to the sheet crop)
import numpy as np, json, os
from PIL import Image
out = {}
for k in ["ANVIL_side", "ANVIL_top", "ANVIL_front", "HAMMER_side", "SPARK_side"]:
    S = np.asarray(Image.open(f"sheet/mask_{k}.png").convert("L")) > 127
    R = np.asarray(Image.open(f"gate/{k}.png").split()[-1]) > 40
    ys, xs = np.nonzero(R); R = R[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    Rr = np.asarray(Image.fromarray((R * 255).astype(np.uint8)).resize((S.shape[1], S.shape[0]))) > 127
    out[k] = {"iou": round(float((S & Rr).sum() / (S | Rr).sum()), 3), "aspect_sheet": round(S.shape[1] / S.shape[0], 2), "aspect_render": round(R.shape[1] / R.shape[0], 2)}
    d = np.zeros(S.shape + (3,), np.uint8); d[S & ~Rr] = (255, 60, 60); d[Rr & ~S] = (60, 160, 255); d[S & Rr] = (230, 230, 230)
    Image.fromarray(d).save(f"gate/cmp_{k}.png")
json.dump(out, open("gate/iou.json", "w"), indent=1)
for k, v in out.items(): print(k, v)

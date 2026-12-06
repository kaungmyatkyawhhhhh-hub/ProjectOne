# IoU gate for the smooth hat: Gemini sheet (santahat_smooth_sheet.png) vs gate_smooth renders. Normalise each mask by its
# bbox height (front) / bbox width (top), anchor at the bbox bottom-centre / centre, then IoU. Front render is mirrored
# (the sheet's front view has the droop on the viewer's right; the Blender camera on +Y sees it on the left).
import json, os, numpy as np
from PIL import Image, ImageOps
H_ = os.path.dirname(os.path.abspath(__file__)); G = os.path.join(H_, "gate_smooth")
sheet = Image.open(os.path.join(H_, "santahat_smooth_sheet.png")).convert("RGB")
CROPS = {"front": (720, 40, 1180, 380), "top": (120, 430, 590, 810)}
def sheet_mask(im):
    a = np.asarray(im).astype(int); return ~((a[..., 0] > 170) & (a[..., 2] > 170) & (a[..., 1] < 110)) & (a.sum(-1) > 60)
def norm(m, mode, S=400):
    ys, xs = np.nonzero(m); m = m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    h, w = m.shape; k = (S * 0.8) / (h if mode == "front" else w)
    im = Image.fromarray((m * 255).astype(np.uint8)).resize((max(1, round(w * k)), max(1, round(h * k))))
    c = Image.new("L", (S, S), 0); c.paste(im, ((S - im.width) // 2, (S - im.height) // 2)); return np.asarray(c) > 127
res = {}; rows = []
for v, box in CROPS.items():
    A = norm(sheet_mask(sheet.crop(box)), v)
    r = Image.open(os.path.join(G, f"sil_{v}.png")).convert("RGBA")
    if v == "front": r = ImageOps.mirror(r)
    B = norm(np.asarray(r)[..., 3] > 127, v)
    res[v] = round(float((A & B).sum() / (A | B).sum()), 4)
    mm = np.full(A.shape + (3,), 255, np.uint8); mm[A & B] = 200; mm[A & ~B] = (220, 30, 30); mm[B & ~A] = (30, 60, 220); rows.append(mm)
Image.fromarray(np.concatenate(rows, 1)).save(os.path.join(G, "iou_mismatch.png"))
json.dump(res, open(os.path.join(G, "iou.json"), "w")); print("IoU", res)

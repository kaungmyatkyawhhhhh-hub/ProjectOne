# Silhouette IoU of the gate renders vs the Gemini sheet (FRONT, SIDE, TOP), width-normalised, bottom-aligned.
import numpy as np, json
from PIL import Image
def mask(img, box=None):
    a = np.asarray(img.convert("RGB")).astype(int)
    if box: a = a[box[1]:box[3], box[0]:box[2]]
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    m = ~((r > 150) & (b > 150) & (g < 110))          # not magenta
    m &= ~((r < 80) & (g < 80) & (b < 80))             # drop the labels' dark text
    ys, xs = np.nonzero(m)
    return m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
def norm(m, W=400):
    h = int(round(m.shape[0] * W / m.shape[1]))
    return np.asarray(Image.fromarray((m * 255).astype(np.uint8)).resize((W, h))) > 127
def iou(a, b, center=False):
    a, b = norm(a), norm(b)
    H = max(a.shape[0], b.shape[0])
    A = np.zeros((H, 400), bool); B = np.zeros((H, 400), bool)
    if center:
        oa, ob = (H - a.shape[0]) // 2, (H - b.shape[0]) // 2
        A[oa:oa + a.shape[0]] = a; B[ob:ob + b.shape[0]] = b
    else:
        A[H - a.shape[0]:] = a; B[H - b.shape[0]:] = b       # bottom-aligned
    return float((A & B).sum() / (A | B).sum())
sheet = Image.open("blizzardcrown_turnaround.jpg")
views = {"side": (420, 30, 820, 380), "front": (760, 400, 1130, 760), "top": (150, 420, 540, 765)}
res = {}
for v, box in views.items():
    res[v] = round(iou(mask(sheet, box), mask(Image.open(f"gate/{v}.png")), v == "top"), 3)
print(json.dumps(res)); json.dump(res, open("gate/iou.json", "w"))

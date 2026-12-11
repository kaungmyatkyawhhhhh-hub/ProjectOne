# Silhouette gate: each Gemini sheet cell (magenta keyed, label cut off) vs the ortho front render of our prop.
# Both masks cropped to their bbox and fitted into 128x128 (aspect kept, centred). Reports aspect ratio + IoU.
import numpy as np, json, os
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
sheet = np.asarray(Image.open(os.path.join(HERE, "propsheet_gemini.png")).convert("RGB")).astype(int)
H, W, _ = sheet.shape
CELLS = [["PegboardGear", "PegHook", "Bands", "Gloves"], ["ChalkBucket", "Scoop", "SampleTray", "TipJar"],
         ["Scale", "DisplayCase", "KickPlate", "MenuBoard"]]
def key(a):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    mag = (r > 180) & (b > 180) & (g < 110)
    return ~mag
def fit(m):
    ys, xs = np.nonzero(m)
    if len(xs) == 0: return None, 0
    c = m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    h, w = c.shape; s = 120 / max(h, w)
    im = Image.fromarray((c * 255).astype(np.uint8)).resize((max(1, int(w * s)), max(1, int(h * s))))
    out = np.zeros((128, 128), bool); a = np.asarray(im) > 127
    oy, ox = (128 - a.shape[0]) // 2, (128 - a.shape[1]) // 2; out[oy:oy + a.shape[0], ox:ox + a.shape[1]] = a
    return out, w / h
res = {}
for r, row in enumerate(CELLS):
    for c, prop in enumerate(row):
        cell = sheet[int(r * H / 3) + (28 if r else 0): int((r + 1) * H / 3) - 50, int(c * W / 4): int((c + 1) * W / 4)]
        m = key(cell)
        # keep the biggest blob region only (drop stray label bits)
        sm, sa = fit(m)
        rm, ra = fit(key(np.asarray(Image.open(os.path.join(HERE, "gate", "r_" + prop + ".png")).convert("RGB")).astype(int)))
        iou = (sm & rm).sum() / max(1, (sm | rm).sum())
        res[prop] = {"sheet_aspect": round(sa, 2), "model_aspect": round(ra, 2), "iou": round(float(iou), 2)}
        side = np.concatenate([sm, rm], 1).astype(np.uint8) * 255
        Image.fromarray(side).save(os.path.join(HERE, "gate", "sil_" + prop + ".png"))
        print("%-13s sheet aspect %.2f  model %.2f  IoU %.2f" % (prop, sa, ra, iou))
json.dump(res, open(os.path.join(HERE, "gate", "silhouette.json"), "w"), indent=1)

# key the magenta, cut each labelled view by its box, keep the biggest blob, save masks + simplified outlines (trace.json)
import numpy as np, cv2, json
from PIL import Image
im = np.asarray(Image.open("sheet_gemini.jpg").convert("RGB")).astype(int)
r, g, b = im[..., 0], im[..., 1], im[..., 2]
fg = ~((r > 180) & (b > 180) & (g < 110))          # not magenta
fg = cv2.morphologyEx(fg.astype(np.uint8) * 255, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
BOX = {"ANVIL_side": (50, 110, 600, 390), "HAMMER_side": (685, 125, 1165, 360), "ANVIL_top": (45, 505, 495, 705),
       "ANVIL_front": (520, 475, 725, 722), "SPARK_side": (740, 415, 1180, 478), "CHIPS": (780, 580, 950, 705)}
out = {}
for k, (x0, y0, x1, y1) in BOX.items():
    m = fg[y0:y1, x0:x1].copy()
    n, lab, st, _ = cv2.connectedComponentsWithStats(m)
    keep = 1 + np.argsort(-st[1:, cv2.CC_STAT_AREA])
    nkeep = 3 if k == "CHIPS" else 1
    mm = np.isin(lab, keep[:nkeep]).astype(np.uint8) * 255
    mm = cv2.morphologyEx(mm, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
    ys, xs = np.nonzero(mm); mm = mm[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    Image.fromarray(mm).save(f"mask_{k}.png")
    cs, _ = cv2.findContours(mm, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    polys = []
    for c in sorted(cs, key=cv2.contourArea, reverse=True)[:nkeep]:
        p = cv2.approxPolyDP(c, 0.008 * cv2.arcLength(c, True), True)[:, 0, :]
        polys.append(p.tolist())
    out[k] = {"w": int(mm.shape[1]), "h": int(mm.shape[0]), "polys": polys}
    print(k, mm.shape, [len(p) for p in polys])
json.dump(out, open("trace.json", "w"))

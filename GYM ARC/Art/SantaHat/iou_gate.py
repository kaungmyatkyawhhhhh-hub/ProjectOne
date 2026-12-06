# Silhouette IoU gate (skill step 4): Gemini sheet views vs the untilted ortho renders (gate/sil_*.png).
# Both are normalised the same way: scale so the BRIM width = 400 px, then anchor the brim
# (side/front: brim centre x + brim bottom; top: brim ring bbox centre) at a fixed canvas point.
# Writes gate/iou.json and gate/compare_sheet_vs_render.png (sheet | render | mismatch: red = sheet only, blue = render only).
import json, os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__)); G = os.path.join(HERE, "gate")
CROPS = {"side": (100, 60, 560, 385), "front": (720, 60, 1170, 385), "top": (160, 440, 620, 790)}
CW, BW = 1000, 400

def masks_sheet(rgb):
    a = rgb.astype(int); R, Gc, B = a[..., 0], a[..., 1], a[..., 2]
    bg = (R > 180) & (B > 180) & (Gc < 120)
    sil = ~bg
    lab, n = ndimage.label(sil); sizes = ndimage.sum(sil, lab, range(1, n + 1))
    keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s > 0.02 * sizes.max()])
    fur = keep & (R > 170) & (Gc > 160) & (B > 150)
    return keep, fur
def masks_render(rgba):
    a = rgba.astype(int); sil = a[..., 3] > 127
    mx, mn = a[..., :3].max(-1), a[..., :3].min(-1)
    fur = sil & ((mx - mn) < 45) & (mx > 80)
    return sil, fur
def brim_ref(sil, fur, view):
    if view == "top":
        lab, n = ndimage.label(fur); sizes = ndimage.sum(fur, lab, range(1, n + 1)); big = lab == (int(np.argmax(sizes)) + 1)
        ys, xs = np.nonzero(big); return (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2, xs.max() - xs.min()
    ys, xs = np.nonzero(sil); ybot, H = ys.max(), ys.max() - ys.min()
    band = sil[int(ybot - 0.10 * H): int(ybot - 0.03 * H)]
    bx = np.nonzero(band.any(0))[0]
    return (bx.min() + bx.max()) / 2, ybot, bx.max() - bx.min()
def normalise(img, cx, cy, w, view):
    s = BW / w; im = img.resize((max(1, round(img.width * s)), max(1, round(img.height * s))), Image.NEAREST)
    ax, ay = (CW / 2, CW / 2) if view == "top" else (CW / 2, 0.8 * CW)
    canvas = Image.new(img.mode, (CW, CW), {"RGB": (255, 0, 255), "L": 0}.get(img.mode, (0, 0, 0, 0)))
    canvas.paste(im, (round(ax - cx * s), round(ay - cy * s))); return canvas

sheet = Image.open(os.path.join(HERE, "santahat_turnaround.png")).convert("RGB")
res = {}; panels = []
for v, box in CROPS.items():
    sc = sheet.crop(box); ssil, sfur = masks_sheet(np.asarray(sc))
    rr = Image.open(os.path.join(G, f"sil_{v}.png")).convert("RGBA"); rsil, rfur = masks_render(np.asarray(rr))
    scx, scy, sw = brim_ref(ssil, sfur, v); rcx, rcy, rw = brim_ref(rsil, rfur, v)
    A = np.asarray(normalise(Image.fromarray((ssil * 255).astype(np.uint8)), scx, scy, sw, v)) > 127
    B = np.asarray(normalise(Image.fromarray((rsil * 255).astype(np.uint8)), rcx, rcy, rw, v)) > 127
    iou = (A & B).sum() / max(1, (A | B).sum()); res[v] = round(float(iou), 4)
    sc_n = normalise(sc, scx, scy, sw, v)
    rb = Image.new("RGBA", rr.size, (255, 0, 255, 255)); rb.alpha_composite(rr); rc_n = normalise(rb.convert("RGB"), rcx, rcy, rw, v)
    mm = np.full((CW, CW, 3), 255, np.uint8); mm[A & B] = (200, 200, 200); mm[A & ~B] = (220, 30, 30); mm[B & ~A] = (30, 60, 220)
    panels.append((v, sc_n, rc_n, Image.fromarray(mm), iou))
P = 420
W = Image.new("RGB", (3 * P, len(panels) * P), (255, 255, 255)); d = ImageDraw.Draw(W)
for i, (v, a, b, m, iou) in enumerate(panels):
    for j, im in enumerate((a, b, m)): W.paste(im.resize((P, P)), (j * P, i * P))
    d.text((8, i * P + 6), f"GEMINI {v.upper()}", fill=(0, 0, 0)); d.text((P + 8, i * P + 6), f"RENDER {v.upper()}", fill=(0, 0, 0))
    d.text((2 * P + 8, i * P + 6), f"IoU {iou:.3f}  red=sheet only  blue=render only", fill=(0, 0, 0))
W.save(os.path.join(G, "compare_sheet_vs_render.png"))
json.dump(res, open(os.path.join(G, "iou.json"), "w"), indent=1); print("IoU", res)

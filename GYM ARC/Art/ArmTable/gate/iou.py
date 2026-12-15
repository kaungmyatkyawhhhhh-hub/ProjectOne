import sys, numpy as np
from PIL import Image
def mask_sheet(img, box):
    a = np.asarray(img.crop(box).convert("RGB")).astype(int)
    mag = (a[...,0] > 180) & (a[...,1] < 110) & (a[...,2] > 180)
    m = ~mag
    # drop text rows: keep the largest connected band by bbox of dense pixels
    return m
def mask_render(p):
    a = np.asarray(Image.open(p).convert("RGB")).astype(int)
    return ~((a[...,0] > 200) & (a[...,1] < 60) & (a[...,2] > 200))
def crop(m):
    ys, xs = np.where(m); return m[ys.min():ys.max()+1, xs.min():xs.max()+1]
def iou(a, b, name):
    a, b = crop(a), crop(b)
    H = 400; sa = H / a.shape[0]; sb = H / b.shape[0]
    A = np.asarray(Image.fromarray((a*255).astype(np.uint8)).resize((max(1,int(a.shape[1]*sa)), H))) > 127
    Bm = np.asarray(Image.fromarray((b*255).astype(np.uint8)).resize((max(1,int(b.shape[1]*sb)), H))) > 127
    W = max(A.shape[1], Bm.shape[1]); pa = np.zeros((H, W), bool); pb = np.zeros((H, W), bool)
    pa[:, (W-A.shape[1])//2:(W-A.shape[1])//2+A.shape[1]] = A; pb[:, (W-Bm.shape[1])//2:(W-Bm.shape[1])//2+Bm.shape[1]] = Bm
    i = (pa & pb).sum() / (pa | pb).sum()
    vis = np.zeros((H, W, 3), np.uint8); vis[pa & pb] = (255,255,255); vis[pa & ~pb] = (255,60,60); vis[~pa & pb] = (60,160,255)
    Image.fromarray(vis).save(f"gate/iou_{name}.png")
    print(name, "IoU %.3f" % i, "sheet aspect %.2f render aspect %.2f" % (A.shape[1]/H, Bm.shape[1]/H))
sh = Image.open("sheet_gemini.png")
iou(mask_sheet(sh, (95, 80, 555, 420)), mask_render("gate/sil_long.png"), "long")
iou(mask_sheet(sh, (655, 80, 930, 420)), mask_render("gate/sil_short.png"), "short")
iou(mask_sheet(sh, (1005, 180, 1150, 420)), mask_render("gate/sil_stool.png"), "stool")

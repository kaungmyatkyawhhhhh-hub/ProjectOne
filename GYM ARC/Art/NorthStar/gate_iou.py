# Silhouette IoU: crown FRONT render vs the sheet's STAR CROWN front view (same long-point radius, centred; skill gate >= 0.90)
import json, sys, numpy as np
from PIL import Image
def sheet_mask():
    im = np.asarray(Image.open("sheet/northstar_vfx_sheet_gemini.jpg").convert("RGB")).astype(int)[60:360, 30:330]
    return np.abs(im - im[2, 2]).sum(-1) > 90
def render_mask(path):
    im = np.asarray(Image.open(path).convert("RGB")).astype(int)
    return ~((im[..., 0] > 200) & (im[..., 1] < 60) & (im[..., 2] > 200))
def norm(m, R):  # centre on the centroid, scale so the long radius (half the height) = R px, 300x300 canvas
    ys, xs = np.nonzero(m); cy, cx = ys.mean(), xs.mean()
    h = (ys.max() - ys.min()) / 2
    k = R / h
    out = np.zeros((300, 300), bool)
    yy, xx = np.mgrid[0:300, 0:300]
    sy = np.clip(((yy - 150) / k + cy).astype(int), 0, m.shape[0] - 1); sx = np.clip(((xx - 150) / k + cx).astype(int), 0, m.shape[1] - 1)
    return m[sy, sx]
a = norm(sheet_mask(), 130); b = norm(render_mask(sys.argv[1] if len(sys.argv) > 1 else "gate/crown_front.png"), 130)
iou = (a & b).sum() / (a | b).sum()
print("IOU", round(float(iou), 3))
vis = np.zeros((300, 300, 3), np.uint8); vis[a & b] = (255, 255, 255); vis[a & ~b] = (255, 60, 60); vis[b & ~a] = (60, 160, 255)
Image.fromarray(vis).save("gate/iou_crown_front.png")

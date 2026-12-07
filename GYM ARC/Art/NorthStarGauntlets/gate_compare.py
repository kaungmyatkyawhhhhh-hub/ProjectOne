# SHEET | RENDER per view on magenta + silhouette IoU (render scaled to the sheet view's bbox HEIGHT, aspect kept).
import numpy as np, json
from PIL import Image
from scipy import ndimage
sheet = Image.open('sheet/turnaround_gemini.png').convert('RGB')
boxes = {'outer': (53, 34, 592, 334), 'front': (87, 421, 418, 790), 'top': (477, 427, 787, 792)}
def sheet_mask(im):
    a = np.asarray(im).astype(int); m = ~((a[..., 0] > 200) & (a[..., 2] > 200) & (a[..., 1] < 90))
    return ndimage.binary_fill_holes(ndimage.binary_opening(m, iterations=2))
res = {}; tiles = []
for name, (x0, y0, x1, y1) in boxes.items():
    s = sheet.crop((x0 - 10, y0 - 10, x1 + 10, y1 + 10)); sm = sheet_mask(s)
    r = Image.open('gate/render_%s.png' % name).convert('RGBA'); a = np.asarray(r)[..., 3] > 30
    ys, xs = np.where(a); r = r.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    h = y1 - y0; w = round(r.width * h / r.height)
    r = r.resize((w, h), Image.LANCZOS)
    canvas = Image.new('RGBA', s.size, (255, 0, 255, 255)); canvas.alpha_composite(r, ((s.width - w) // 2, 10))
    rm = np.asarray(canvas)[..., 1] > 0  # magenta has G=0
    rm = sheet_mask(canvas.convert('RGB'))
    iou = (sm & rm).sum() / max(1, (sm | rm).sum())
    res[name] = round(float(iou), 3)
    pair = Image.new('RGB', (s.width * 2 + 20, s.height + 40), (30, 30, 36)); pair.paste(s, (0, 40)); pair.paste(canvas.convert('RGB'), (s.width + 20, 40))
    from PIL import ImageDraw
    ImageDraw.Draw(pair).text((8, 10), '%s  SHEET | RENDER   IoU %.3f' % (name.upper(), iou), fill=(255, 255, 255))
    tiles.append(pair)
H = sum(t.height for t in tiles); W = max(t.width for t in tiles)
out = Image.new('RGB', (W, H), (30, 30, 36)); y = 0
for t in tiles: out.paste(t, (0, y)); y += t.height
out.save('gate/sheet_vs_render.png'); json.dump(res, open('gate/iou.json', 'w')); print(res)

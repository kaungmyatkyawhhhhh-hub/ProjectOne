# SHEET | RENDER per view + silhouette IoU (render scaled to the sheet view's bbox height, aspect kept, centred).
import numpy as np, json
from PIL import Image, ImageDraw
from scipy import ndimage
sheet = Image.open('../sheet/turnaround_v2_chatgpt.png').convert('RGB')
boxes = {'outer': (51, 32, 713, 411), 'front': (82, 480, 486, 931), 'fronttilt': (82, 480, 486, 931), 'top': (566, 481, 963, 935)}
def mask(im):
    a = np.asarray(im).astype(int); m = ~((a[..., 0] > 190) & (a[..., 2] > 190) & (a[..., 1] < 110))
    m = ndimage.binary_opening(m, iterations=2); lab, n = ndimage.label(m)
    if n > 1:
        sizes = ndimage.sum(m, lab, range(1, n + 1)); m = lab == (1 + int(np.argmax(sizes)))
    return ndimage.binary_fill_holes(m)
res = {}; tiles = []
PX_PER_H = 358.0
ORTHO = json.load(open('gate/ortho.json'))
for name, (x0, y0, x1, y1) in boxes.items():
    s = sheet.crop((x0 - 10, y0 - 10, x1 + 10, y1 + 10)); sm = mask(s)
    r = Image.open('gate/render_%s.png' % name).convert('RGBA'); a = np.asarray(r)[..., 3] > 30
    ys, xs = np.where(a); r = r.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    # (skill: render at the sheet's EXACT pixel scale) H = 358 px in the sheet; the render has 900 px per ortho_scale units
    k = PX_PER_H / (900.0 / ORTHO[name])
    w, h = max(1, round(r.width * k)), max(1, round(r.height * k)); r = r.resize((w, h), Image.LANCZOS)
    best = (-1, 0, 0)
    for dx in range(-40, 41, 4):
        for dy in range(-40, 41, 4):
            cv = Image.new('RGBA', s.size, (255, 0, 255, 255)); cv.alpha_composite(r, ((s.width - w) // 2 + dx, (s.height - h) // 2 + dy))
            rm = mask(cv.convert('RGB')); iou = (sm & rm).sum() / max(1, (sm | rm).sum())
            if iou > best[0]: best = (iou, dx, dy)
    iou, dx, dy = best
    cv = Image.new('RGBA', s.size, (255, 0, 255, 255)); cv.alpha_composite(r, ((s.width - w) // 2 + dx, (s.height - h) // 2 + dy))
    rm = mask(cv.convert('RGB')); res[name] = round(float(iou), 3)
    mis = np.zeros(sm.shape + (3,), np.uint8); mis[sm & ~rm] = (255, 60, 60); mis[rm & ~sm] = (60, 120, 255); mis[sm & rm] = (200, 200, 200)
    Image.fromarray(mis).save('gate/mismatch_%s.png' % name)
    pair = Image.new('RGB', (s.width * 2 + 20, s.height + 40), (30, 30, 36)); pair.paste(s, (0, 40)); pair.paste(cv.convert('RGB'), (s.width + 20, 40))
    ImageDraw.Draw(pair).text((8, 10), '%s  SHEET | RENDER   IoU %.3f' % (name.upper(), iou), fill=(255, 255, 255)); tiles.append(pair)
W = max(t.width for t in tiles); out = Image.new('RGB', (W, sum(t.height for t in tiles)), (30, 30, 36)); y = 0
for t in tiles: out.paste(t, (0, y)); y += t.height
out.save('gate/sheet_vs_render.png'); json.dump(res, open('gate/iou.json', 'w')); print(res)

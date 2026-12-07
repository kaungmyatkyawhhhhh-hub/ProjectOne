# IoU of the gate silhouettes vs the sheet masks, each cropped to its own bbox and scaled to the mask's bbox size
import cv2, numpy as np, json, os
H = os.path.dirname(os.path.abspath(__file__)); res = {}; tiles = []
def crop(img):
    ys, xs = np.nonzero(img > 127); return img[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
for name, mask in (('shell_front', 'mask_shell_front_holes'), ('shell_side', 'mask_shell_side'), ('sigil_top', 'mask_sigil_top')):
    m = crop(cv2.imread(os.path.join(H, 'sheet', mask + '.png'), 0)); r = crop(cv2.imread(os.path.join(H, 'gate', 'render_%s.png' % name), 0))
    r = cv2.resize(r, (m.shape[1], m.shape[0]), interpolation=cv2.INTER_AREA)
    a = m > 127; best = (0, 0, 0)
    for dy in range(-12, 13, 2):
        for dx in range(-12, 13, 2):
            bb = np.roll(np.roll(r > 127, dy, 0), dx, 1); v = (a & bb).sum() / (a | bb).sum()
            if v > best[0]: best = (v, dy, dx)
    b = np.roll(np.roll(r > 127, best[1], 0), best[2], 1); res[name] = round(float((a & b).sum() / (a | b).sum()), 3)
    res[name + '_render_w_over_h'] = round(crop(cv2.imread(os.path.join(H, 'gate', 'render_%s.png' % name), 0)).shape[1] / crop(cv2.imread(os.path.join(H, 'gate', 'render_%s.png' % name), 0)).shape[0], 3)
    res[name + '_sheet_w_over_h'] = round(m.shape[1] / m.shape[0], 3)
    t = np.zeros((m.shape[0], m.shape[1], 3), np.uint8); t[a] = (255, 120, 0); t[b] += np.array((0, 120, 255), np.uint8)
    tiles.append(cv2.resize(t, (300, 300)))
cv2.imwrite(os.path.join(H, 'gate', 'sheet_vs_render.png'), np.hstack(tiles))
json.dump(res, open(os.path.join(H, 'gate', 'iou.json'), 'w'), indent=1); print(res)

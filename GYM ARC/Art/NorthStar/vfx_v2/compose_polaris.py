# GEMINI | RENDER review sheets for the founder: gate/compare_parts.png, gate/compare_assembled.png (+ gate/r_phone.png).
import cv2, numpy as np, os, json
H = os.path.dirname(os.path.abspath(__file__))
G = os.path.join(H, 'gate')
iou = json.load(open(os.path.join(G, 'iou.json')))
MAG = (255, 0, 255)


def lab(img, text, s=0.7, y=28):
    cv2.rectangle(img, (0, 0), (img.shape[1], y + 10), (80, 20, 90), -1)
    cv2.putText(img, text, (10, y), cv2.FONT_HERSHEY_DUPLEX, s, (255, 255, 255), 1, cv2.LINE_AA)
    return img


def rd(n, w, h):
    return cv2.resize(cv2.imread(os.path.join(G, n)), (w, h), interpolation=cv2.INTER_AREA)


# parts: 3 x 2 panels like the sheet, each FRONT | SIDE + its IoU
panels = []
for k in ['STAR', 'CORE', 'RING_A', 'RING_B', 'SHARD', 'SIGIL']:
    f, s = rd('r_part_%s_front.png' % k, 200, 200), rd('r_part_%s_side.png' % k, 200, 200)
    if k == 'SIGIL':  # the top-down camera came out turned 180 deg: north up like the sheet
        f = cv2.rotate(f, cv2.ROTATE_180)
    p = np.hstack([f, s])
    p = cv2.copyMakeBorder(p, 44, 30, 6, 6, cv2.BORDER_CONSTANT, value=MAG)
    lab(p, k.replace('_', ' '), 0.75)
    side = 'IoU vs sheet: front %.2f' % iou[k]['iou'] + (', side %.2f' % iou[k + '_SIDE']['iou'] if k + '_SIDE' in iou else '')
    cv2.putText(p, side, (10, p.shape[0] - 10), cv2.FONT_HERSHEY_SIMPLEX, 0.5, (255, 255, 255), 1, cv2.LINE_AA)
    panels.append(cv2.copyMakeBorder(p, 3, 3, 3, 3, cv2.BORDER_CONSTANT, value=(255, 255, 255)))
grid = np.vstack([np.hstack(panels[0:3]), np.hstack(panels[3:6])])
grid = cv2.copyMakeBorder(grid, 40, 0, 0, 0, cv2.BORDER_CONSTANT, value=MAG)
gem = cv2.imread(os.path.join(H, 'sheet', 'polaris_sheet_gemini_v1.jpg'))
gem = cv2.resize(gem, (int(gem.shape[1] * grid.shape[0] / gem.shape[0]), grid.shape[0]))
out = np.hstack([lab(gem.copy(), 'GEMINI (sheet)'), np.full((grid.shape[0], 12, 3), 40, np.uint8), lab(grid.copy(), 'BLENDER RENDER (1,286 tris, closed solids)')])
cv2.imwrite(os.path.join(G, 'compare_parts.png'), out)

# assembled: views on top, the 4 states below
top = [lab(rd('r_%s.png' % v, 300, 375), v.upper().replace('_', ' '), 0.6) for v in ['behind', 'side', 'front', 'three_quarter']]
st = [lab(rd('r_state_%s.png' % s, 300, 375), s, 0.6) for s in ['IDLE', 'LIFTING', 'UNLEASH', 'CRITICAL']]
grid = np.vstack([np.full((40, 1200, 3), 255, np.uint8)[:, :, :] * 0 + np.array(MAG, np.uint8), np.hstack(top), np.hstack(st)])
gem = cv2.imread(os.path.join(H, 'sheet', 'polaris_assembled_gemini_v1.jpg'))
gem = cv2.resize(gem, (int(gem.shape[1] * grid.shape[0] / gem.shape[0]), grid.shape[0]))
out = np.hstack([lab(gem.copy(), 'GEMINI (assembled + timing)'), np.full((grid.shape[0], 12, 3), 40, np.uint8), lab(grid.copy(), 'BLENDER RENDER (star 0.9x torso, CRIT halo 60% see-through)')])
cv2.imwrite(os.path.join(G, 'compare_assembled.png'), out)
print('ok')

# Gate: rasterise each part's projected silhouette (gate/proj.json from build_polaris.py) at the sheet mask's size and
# score IoU vs gate/mask_<PART>.png (the Gemini sheet, keyed). Writes gate/iou.json + gate/iou_compare.png.
import cv2, numpy as np, json, os
H = os.path.dirname(os.path.abspath(__file__))
proj = json.load(open(os.path.join(H, 'gate', 'proj.json')))
GROUPS = {'STAR': ['NSC_StarLight', 'NSC_StarMain'], 'CORE': ['NSC_Core', 'NSC_CoreGlow'], 'RING_A': ['NSC_RingA', 'NSC_RingANotch'],
          'RING_B': ['NSC_RingB', 'NSC_RingBNotch'], 'SHARD': ['NSC_Shard', 'NSC_ShardCore'], 'SIGIL': ['NSC_Sigil', 'NSC_SigilN'],
          'STAR_SIDE': ['NSC_StarLight|side', 'NSC_StarMain|side'], 'SHARD_SIDE': ['NSC_Shard|side', 'NSC_ShardCore|side']}
res, tiles = {}, []
for g, names in GROUPS.items():
    m = cv2.imread(os.path.join(H, 'gate', 'mask_%s.png' % g), 0)
    h, w = m.shape
    tris = [t for n in names for t in proj[n]]
    pts = np.array([p for t in tris for p in t])
    lo, hi = pts.min(0), pts.max(0)
    S = 4
    img = np.zeros((h * S, w * S), np.uint8)
    for t in tris:
        q = [((x - lo[0]) / (hi[0] - lo[0]) * (w * S - 1), (1 - (y - lo[1]) / (hi[1] - lo[1])) * (h * S - 1)) for x, y in t]
        cv2.fillPoly(img, [np.round(np.array(q)).astype(np.int32)], 255)
    img = cv2.resize(img, (w, h), interpolation=cv2.INTER_AREA) > 127
    mm = m > 127
    iou = (img & mm).sum() / max((img | mm).sum(), 1)
    res[g] = {'iou': round(float(iou), 3), 'aspect_model': round(float((hi[0] - lo[0]) / (hi[1] - lo[1])), 3), 'aspect_sheet': round(w / h, 3)}
    tile = np.zeros((h, w, 3), np.uint8)
    tile[mm] = (255, 0, 255)
    tile[img] = (255, 255, 255)
    tile[img & mm] = (90, 200, 90)
    tiles.append(cv2.copyMakeBorder(tile, 4, 24, 4, 4, 0, value=(60, 60, 60)))
    cv2.putText(tiles[-1], '%s %.2f' % (g, iou), (6, h + 20), 0, 0.42, (255, 255, 255), 1)
hh = max(t.shape[0] for t in tiles)
tiles = [cv2.copyMakeBorder(t, 0, hh - t.shape[0], 0, 0, 0, value=(60, 60, 60)) for t in tiles]
cv2.imwrite(os.path.join(H, 'gate', 'iou_compare.png'), np.hstack(tiles))
json.dump(res, open(os.path.join(H, 'gate', 'iou.json'), 'w'), indent=1)
print(json.dumps(res))

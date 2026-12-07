# North Star sheet analysis (roblox-3d-model-from-sheet step 2): key the magenta, measure the STAR CROWN front view
# (long / short point radii, core gem size, colours) and write sheet/landmarks.json.
import json, math, numpy as np
from PIL import Image
im = np.asarray(Image.open("sheet/northstar_vfx_sheet_gemini.jpg").convert("RGB")).astype(int)
bg = np.array([196, 56, 132])
def mask(x0, y0, x1, y1):
    c = im[y0:y1, x0:x1]
    d = np.abs(c - c[2, 2]).sum(-1)
    return d > 90, c
m, c = mask(30, 60, 330, 360)
ys, xs = np.nonzero(m)
cx, cy = xs.mean(), ys.mean()
# radius per angle
prof = []
for a in range(0, 360, 2):
    r = 0
    for rr in range(1, 160):
        x = int(cx + rr * math.cos(math.radians(a))); y = int(cy - rr * math.sin(math.radians(a)))
        if 0 <= x < m.shape[1] and 0 <= y < m.shape[0] and m[y, x]: r = rr
    prof.append((a, r))
rs = dict(prof)
longs = [rs[a] for a in (0, 90, 180, 270)]
shorts = [max(rs.get(a + d, 0) for d in (-4, -2, 0, 2, 4)) for a in (44, 134, 224, 314)]
# gold core: yellow-ish pixels
gold = (c[..., 0] > 200) & (c[..., 1] > 140) & (c[..., 2] < 120)
gy, gx = np.nonzero(gold)
core_r = max(np.hypot(gx - cx, gy - cy)) if len(gx) else 0
ice = (c[..., 2] > 200) & (c[..., 1] > 190) & (c[..., 0] > 150) & ~gold
def med(sel): return "#%02X%02X%02X" % tuple(np.median(c[sel], axis=0).astype(int))
L = np.mean(longs)
out = {"star_crown_front": {"centre_px": [round(cx + 30), round(cy + 60)], "long_px": longs, "short_px": shorts,
       "short_over_long": round(np.mean(shorts) / L, 3), "core_over_long": round(core_r / L, 3),
       "gold_median": med(gold), "ice_median": med(ice)}}
json.dump(out, open("sheet/landmarks.json", "w"), indent=1)
print(json.dumps(out, indent=1))

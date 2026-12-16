"""v3 logo (17 Dec, owner: "the loading screen is still not like silvers gym"): ChatGPT ornate liquid-chrome GYM / ARC
on magenta (prompt in Progress note), captured in two halves, stitched, magenta keyed (border flood + soft edge + un-mix)."""
import numpy as np
from PIL import Image
from scipy import ndimage
top = np.asarray(Image.open('v3/raw_top.png').convert('RGB')).astype(np.float32)
bot = np.asarray(Image.open('v3/raw_bottom.png').convert('RGB')).astype(np.float32)
# find the vertical offset by matching
best = min(range(270, 310), key=lambda s: np.mean((top[s:s + 300] - bot[:300]) ** 2))
print('offset', best, np.mean((top[best:best + 300] - bot[:300]) ** 2))
img = np.concatenate([top[:best], bot], 0)
M = np.array([255, 0, 255], np.float32)
d = np.linalg.norm(img - M, axis=-1)
bgc = d < 90
lab, n = ndimage.label(bgc)
border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
bg = np.isin(lab, list(border))
alpha = np.where(bg, 0.0, 1.0)
band = ndimage.binary_dilation(bg, iterations=3) & ~bg
alpha = np.where(band, np.clip((d - 45) / 110, 0, 1), alpha)
# soft global pass for enclosed pockets (inside loops)
alpha = np.minimum(alpha, np.where(d < 150, np.clip((d - 40) / 110, 0, 1), 1))
a = alpha[..., None]
rgb = np.where(a > 0.02, (img - (1 - a) * M) / np.maximum(a, 0.02), 0)
rgb = np.clip(rgb, 0, 255)
# despill: no magenta tint left in edge pixels (silver/red art has no strong magenta: clamp B and R relative to G on edges)
edge = (alpha < 0.98) & (alpha > 0)
spill = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1]
fix = edge & (spill > 20)
rgb[..., 2] = np.where(fix, np.minimum(rgb[..., 2], rgb[..., 1] + 10), rgb[..., 2])
out = Image.fromarray(np.dstack([rgb, alpha * 255]).astype(np.uint8), 'RGBA')
out = out.crop(out.getbbox())
c = Image.new('RGBA', (out.width + 16, out.height + 16), (0, 0, 0, 0)); c.alpha_composite(out, (8, 8))
W = 1024; final = c.resize((W, round(c.height * W / c.width)), Image.LANCZOS)
final.save('v3/logo_v3.png'); print(final.size)
for name, bgcol in (('black', (0, 0, 0)), ('grey', (60, 55, 50))):
    p = Image.new('RGBA', (1300, final.height + 120), bgcol + (255,)); p.alpha_composite(final, ((1300 - W) // 2, 60)); p.convert('RGB').save(f'v3/logo_v3_on_{name}.jpg', quality=92)
m = Image.new('RGBA', final.size, (255, 255, 255, 0)); m.putalpha(final.split()[3]); m.save('v3/logo_v3_mask.png')

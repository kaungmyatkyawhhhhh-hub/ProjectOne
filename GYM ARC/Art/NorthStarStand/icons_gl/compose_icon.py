# GL-style limited icon: dark red nebula + soft glow + the item filling the tile. 512x512, sharp (only ever downscaled).
import sys, random, numpy as np
from PIL import Image, ImageFilter, ImageDraw
src, out = sys.argv[1], sys.argv[2]
fill = float(sys.argv[3]) if len(sys.argv) > 3 else 0.9   # subject width share
top = float(sys.argv[4]) if len(sys.argv) > 4 else 0.06    # top margin share
N, S = 512, 1024  # build at 1024, Lanczos to 512
rng = random.Random(7)
# nebula: radial dark red + blurred noise clouds + a few sparkles
y, x = np.mgrid[0:S, 0:S] / S
r = np.sqrt((x - 0.5) ** 2 + (y - 0.45) ** 2)
base = np.clip(1 - r * 1.35, 0, 1)
noise = Image.fromarray((np.random.default_rng(3).random((64, 64)) * 255).astype('uint8')).resize((S, S), Image.BICUBIC).filter(ImageFilter.GaussianBlur(40))
n = np.asarray(noise) / 255.0
k = np.clip(base * 0.8 + (n - 0.5) * 0.55 * base, 0, 1)[..., None]
dark, mid, hot = np.array([14, 2, 6]), np.array([92, 8, 22]), np.array([210, 36, 52])
col = dark + (mid - dark) * np.clip(k * 1.6, 0, 1) + (hot - mid) * np.clip(k * 1.6 - 1, 0, 1) * 0.55
bg = Image.fromarray(col.astype('uint8'), 'RGB').convert('RGBA')
d = ImageDraw.Draw(bg)
for _ in range(26):
    px, py, s = rng.random() * S, rng.random() * S, rng.choice([2, 2, 3, 4])
    a = rng.randint(90, 200)
    d.ellipse([px - s, py - s, px + s, py + s], fill=(255, 220, 220, a))
# subject: crop to alpha bbox, scale to fill
im = Image.open(src).convert('RGBA')
bb = im.getchannel('A').point(lambda v: 255 if v > 8 else 0).getbbox()
im = im.crop(bb)
w = int(S * fill); h = int(im.height * w / im.width)
if h > S * (1 - top - 0.04): h = int(S * (1 - top - 0.04)); w = int(im.width * h / im.height)
im = im.resize((w, h), Image.LANCZOS)
ox = (S - w) // 2
oy = int(S * top + max(0, (S * (1 - top - 0.12) - h) / 2))
# glow behind: the silhouette blurred, red outer + gold inner
a = Image.new('L', (S, S), 0); a.paste(im.getchannel('A'), (ox, oy))
for rad, c, gain in ((70, (255, 40, 60), 1.0), (28, (255, 200, 90), 0.7)):
    g = a.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(rad)).point(lambda v, g=gain: int(min(255, v * 1.4 * g)))
    layer = Image.new('RGBA', (S, S), c + (0,)); layer.putalpha(g)
    bg = Image.alpha_composite(bg, layer)
bg.alpha_composite(im, (ox, oy))
bg.convert('RGB').resize((N, N), Image.LANCZOS).save(out)
print('wrote', out, (w, h))

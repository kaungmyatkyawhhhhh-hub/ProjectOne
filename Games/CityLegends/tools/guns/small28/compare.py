"""python compare.py <name> <real photo> [crop l,t,r,b]: real photo left, ours right, same height -> build/guns28/<name>/compare.jpg. Ours gets what a phone adds (soft lens, noise, JPEG)."""
import sys, os, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
name, real = sys.argv[1:3]; W = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'build', 'guns28', name)
a = Image.open(real).convert('RGB')
if len(sys.argv) > 3: a = a.crop([int(v) for v in sys.argv[3].split(',')])
o = Image.open(W + '/photo.png').convert('RGB'); o = Image.blend(o, o.filter(ImageFilter.GaussianBlur(1.1)), .55).filter(ImageFilter.UnsharpMask(2, 45, 2)); q = np.asarray(o, np.float32); h, w = q.shape[:2]; r = np.random.default_rng(3)
y, x = np.mgrid[0:h, 0:w]; v = 1 - .12 * (((x - w / 2) / (w / 2)) ** 2 + ((y - h / 2) / (h / 2)) ** 2) / 2; n = r.normal(0, 1, (h // 2 + 1, w // 2 + 1, 3)); n = n.repeat(2, 0).repeat(2, 1)[:h, :w] * .9 + r.normal(0, 1.6, (h, w, 1)); o = Image.fromarray(np.clip(q * v[..., None] + n, 0, 255).astype(np.uint8)); o.save(W + '/phone.jpg', quality=88)
H = 860; f = lambda i: i.resize((round(i.width * H / i.height), H), Image.LANCZOS); a, o = f(a), f(o); s = Image.new('RGB', (a.width + o.width + 12, H + 40), 'white'); s.paste(a, (0, 40)); s.paste(o, (a.width + 12, 40)); d = ImageDraw.Draw(s); t = ImageFont.truetype('arial.ttf', 24); d.text((8, 6), 'Real photo', 'black', t); d.text((a.width + 20, 6), 'Ours', 'black', t); s.save(W + '/compare.jpg', quality=92); print(s.size)

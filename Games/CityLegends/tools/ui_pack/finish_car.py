"""finish_car.py: a studio_car.py photo -> the picture for the game: maker marks painted out, the shadow faded to the sides, cut to the
car, a little crisper, at most 1000 x 500.  python finish_car.py in.png out.png [x0,y0,x1,y1 of a mark in the photo ...]"""
import sys
import cv2
import numpy as np
from PIL import Image, ImageEnhance, ImageFilter

src, out = sys.argv[1:3]
a = np.array(Image.open(src).convert('RGBA'))
for b in sys.argv[3:]:
    x0, y0, x1, y1 = [int(v) for v in b.split(',')]
    m = np.zeros(a.shape[:2], np.uint8); m[y0:y1, x0:x1] = 255
    a[..., :3] = cv2.inpaint(a[..., :3].copy(), m, 4, cv2.INPAINT_TELEA)
rgb, al = a[..., :3].astype(int), a[..., 3].astype(float)
car = (al > 200) & (rgb.max(2) > 14)
car = cv2.morphologyEx(car.astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)) > 0
ys, xs = np.nonzero(car)
x0, x1, y0, y1 = xs.min() - 4, xs.max() + 5, ys.min() - 4, ys.max() + 18
shadow = rgb.max(2) <= 6
w = x1 - x0
X = (np.arange(a.shape[1]) - x0) / w
side = np.clip(np.minimum(X, 1 - X) / 0.12, 0, 1)
Y = np.clip((y1 - np.arange(a.shape[0])) / 20.0, 0, 1)
al = np.where(shadow & (al < 250), al * side[None, :], al)
al = np.where(shadow, al * Y[:, None], al)
a[..., 3] = np.clip(al, 0, 255)
im = Image.fromarray(a).crop((x0, y0, x1, y1))
k = min(1000 / im.width, 500 / im.height, 1)
im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
r, g, b, al = im.split()
c = Image.merge('RGB', (r, g, b))
c = ImageEnhance.Color(ImageEnhance.Contrast(c).enhance(1.06)).enhance(1.10).filter(ImageFilter.UnsharpMask(1.2, 70, 2))
im = Image.merge('RGBA', (*c.split(), al))
im.save(out)
print(out, im.size)

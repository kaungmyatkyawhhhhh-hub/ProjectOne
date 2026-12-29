"""Night picture for a hotel's ribbon windows (29 Dec 2026): 16 rooms of one pane pair, most of them dark, like the real front at night.
One tile = 134.4 x 15 studs. python tools/yangon/city/hotel_night29.py -> imports/sync/places29/hotel_night.png"""
import numpy as np
from PIL import Image, ImageFilter
W, H, N = 2048, 256, 16
r = np.random.default_rng(29)
img = np.zeros((H, W, 3), np.float32)
kinds = [0, 1, 0, 0, 2, 0, 3, 0, 1, 0, 0, 0, 2, 4, 0, 1]
rw = W // N
yy = np.linspace(0, 1, H)[:, None]
for i, k in enumerate(kinds):
    xx = np.linspace(0, 1, rw)[None, :]
    base = np.array([[13, 16, 21], [150, 104, 56], [206, 156, 92], [92, 104, 112], [66, 46, 30]][k], np.float32)
    fold = 1 + .13 * np.sin(xx * 6.283 * (9 + i % 4) + i) * np.sin(xx * 6.283 * 3.3 + 2 * i) + r.normal(0, .02, (1, rw))
    lamp = 1 if k == 0 else .45 + .75 * np.exp(-((xx - .3 - .4 * r.random()) ** 2 / .09 + (yy - .15 - .3 * r.random()) ** 2 / .35))
    cell = base * (fold * lamp * np.ones((H, 1)))[..., None]
    if k in (1, 2):  # the gap between two curtains, sometimes open
        c = .3 + .4 * r.random(); g = np.abs(xx - c) < .02 + .1 * r.random() * (k == 2)
        cell = np.where((g * np.ones((H, 1)))[..., None] > 0, cell * .45, cell)
    if k == 0: cell = cell + 5 * (1 - yy)[..., None]
    img[:, i * rw:(i + 1) * rw] = cell
im = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.1))
a = np.asarray(im).astype(np.float32)
for i in range(2 * N):  # window bars
    x = i * rw // 2; a[:, max(0, x - 1):x + 2] = (9, 10, 12)
a[172:177] = (9, 10, 12); a[:3] = a[-3:] = (9, 10, 12)
Image.fromarray(np.clip(a + r.normal(0, 1.2, a.shape), 0, 255).astype(np.uint8)).resize((1024, 256)).save('imports/sync/places29/hotel_night.png')

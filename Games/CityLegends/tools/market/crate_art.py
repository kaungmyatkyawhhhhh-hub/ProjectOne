"""crate_art.py (24 Dec 2026): the one picture sheet of the crates, tools/market/crates_sheet.png, 1024 x 1024 (places: client/CrateArt.lua).
  * the three containers: real renders of our own model (container/render_cards.py), cut to size
  * the dark car of the "?" tiles: the render of a car of the game (build/shop_cars), only its rim light left
  * the light of the opening, drawn here, white (tinted in the game): glow, flare (a headlight), spill (light on the ground), dust, spark
Usage: python tools/market/crate_art.py <folder with Basic.png Premium.png Skyfreight.png>"""
import os, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); SRC = sys.argv[1]
AT = dict(Basic=(0, 0, 512, 332), Premium=(512, 0, 512, 332), Skyfreight=(0, 336, 512, 332), Car=(516, 340, 504, 290), Glow=(0, 672, 352, 352),
          Flare=(356, 672, 320, 320), Spill=(680, 672, 344, 180), Dust=(680, 856, 200, 168), Spark=(884, 856, 140, 24))
sheet = Image.new('RGBA', (1024, 1024), (255, 255, 255, 0))
def put(name, im):
    x, y, w, h = AT[name]; im = im.convert('RGBA')
    im.thumbnail((w - 4, h - 4), Image.LANCZOS); sheet.paste(im, (x + (w - im.width) // 2, y + (h - im.height) // 2))
for n in ('Basic', 'Premium', 'Skyfreight'):
    im = Image.open(f'{SRC}/{n}.png').convert('RGBA'); a = np.asarray(im)[..., 3]
    ys, xs = np.where(a > 200); x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()                # the container itself ...
    b = np.asarray(im).astype(float); m = 48                                                            # ... and its shadow, gone m px from it
    Y, X = np.mgrid[0:a.shape[0], 0:a.shape[1]]
    far = np.hypot(np.maximum(0, np.maximum(x0 - X, X - x1)), np.maximum(0, np.maximum(y0 - Y, Y - y1))) / m
    k = np.clip(1 - far, 0, 1); b[..., 3] *= np.where(a > 200, 1, k * k * (3 - 2 * k))
    im = Image.fromarray(b.astype('uint8')).crop((x0 - m, y0 - 4, x1 + m, y1 + m))
    # (24 Dec, seen in the game: the shadow was cut at the picture's border) at least 6 % of the cell is empty on every side
    x, y, w, h = AT[n]; im.thumbnail((int(w * .87), int(h * .87)), Image.LANCZOS); sheet.paste(im, (x + (w - im.width) // 2, y + (h - im.height) // 2))
car = np.asarray(Image.open(HERE + '/../../build/shop_cars/r34_b.png').convert('RGBA')).astype(float)
lum = car[..., :3].max(-1) / 255; k = np.clip(lum - .42, 0, 1) ** 1.6 * 1.5
out = np.zeros_like(car); out[..., 0] = 9 + 70 * k; out[..., 1] = 10 + 74 * k; out[..., 2] = 15 + 86 * k; out[..., 3] = car[..., 3]
im = Image.fromarray(np.clip(out, 0, 255).astype('uint8')); put('Car', im.crop(im.getbbox()))
def soft(name, f):
    x, y, w, h = AT[name]; v, u = np.mgrid[0:h, 0:w]; a = np.clip(f((u + .5) / w * 2 - 1, (v + .5) / h * 2 - 1), 0, 1)
    edge = np.minimum(np.minimum(u, w - 1 - u), np.minimum(v, h - 1 - v)); a = a * np.clip(edge / 4, 0, 1)
    px = np.full((h, w, 4), 255, 'uint8'); px[..., 3] = (a * 255).astype('uint8'); sheet.paste(Image.fromarray(px), (x, y))
R = lambda u, v: np.sqrt(u * u + v * v)
soft('Glow', lambda u, v: np.clip(1 - R(u, v), 0, 1) ** 2.2)
soft('Flare', lambda u, v: np.clip(1 - R(u, v) / .16, 0, 1) ** .7 + .8 * np.clip(1 - R(u, v), 0, 1) ** 4 + .75 * np.clip(1 - np.abs(u), 0, 1) ** 2 * np.exp(-(v / .016) ** 2))
soft('Spill', lambda u, v: np.clip(1 - (v + 1) / 2, 0, 1) ** 1.5 * np.clip((.5 + .5 * (v + 1) / 2 - np.abs(u)) / (.1 + .3 * (v + 1) / 2), 0, 1))
rng = np.random.default_rng(3)
def cloud(u, v):
    n = 0
    for _ in range(26):
        t, r = rng.uniform(0, 6.283), rng.uniform(0, .46); s = rng.uniform(.18, .42); n = n + rng.uniform(.1, .3) * np.exp(-(((u - np.cos(t) * r * 1.3) ** 2 + (v - np.sin(t) * r) ** 2) / s ** 2))
    return n / n.max() * .9 * np.clip(1.15 - R(u, v), 0, 1) ** .7
soft('Dust', cloud)
soft('Spark', lambda u, v: np.clip(1 - np.abs(u), 0, 1) ** .8 * np.exp(-(v / .34) ** 2))
sheet.save(HERE + '/crates_sheet.png', optimize=True); print('crates_sheet.png', os.path.getsize(HERE + '/crates_sheet.png'))
for n, (x, y, w, h) in AT.items():                                                                 # no soft picture may end at its border
    e = np.asarray(sheet)[y:y + h, x:x + w, 3]; rim = max(e[:1].max(), e[-1:].max(), e[:, :1].max(), e[:, -1:].max())
    ys, xs = np.where(e > 1); gap = min(xs.min() / w, 1 - (xs.max() + 1) / w, ys.min() / h, 1 - (ys.max() + 1) / h)
    print(f'{n}: alpha at the border {rim}, empty round it {gap:.1%}'); assert rim <= 1 and (gap >= .06 or n not in ('Basic', 'Premium', 'Skyfreight'))
print('CrateArt.at:', ', '.join(f'{k} = {{ {", ".join(map(str, v))} }}' for k, v in AT.items()))

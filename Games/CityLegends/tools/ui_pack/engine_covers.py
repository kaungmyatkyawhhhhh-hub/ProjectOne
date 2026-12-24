"""One engine photo per layout made every swap of that layout look the same in EXTRAS (judge, 24 Dec 2026).
This paints the valve cover of each photo in other colours, as real engines differ (no new render: the red paint is
found by its hue, its light and shade stay).

  python tools/ui_pack/engine_covers.py      -> imports/ui_pack/partphotos/covers/<layout>_<colour>.png + _sheet.jpg
"""
import os
import numpy as np
from PIL import Image, ImageDraw

HERE = 'imports/ui_pack/partphotos/'
OUT = HERE + 'covers/'
# colour: (r, g, b) of the paint in full light; None = keep the red one
COLOURS = {'blue': (28, 92, 214), 'gold': (226, 158, 28), 'black': (52, 55, 62), 'green': (24, 146, 78), 'silver': (188, 194, 204), 'orange': (236, 96, 18)}
WANT = {'inline': ['blue', 'gold', 'black', 'green', 'silver', 'orange'], 'v': ['blue', 'gold', 'black', 'orange'], 'flat': ['blue']}


def paint(im, rgb):
    a = np.asarray(im.convert('RGBA')).astype(np.float32) / 255
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    hi, lo = a[..., :3].max(-1), a[..., :3].min(-1)
    sat = (hi - lo) / np.maximum(hi, 1e-4)
    # red paint: red is the highest, green and blue close to each other and far below it
    red = np.clip((sat - 0.16) / 0.18, 0, 1) * np.clip((r - np.maximum(g, b)) / 0.06, 0, 1) * np.clip(1.9 - np.abs(g - b) / np.maximum(r, 1e-4) / 0.2, 0, 1)
    light = hi / 0.80                                     # the paint's shade, 1 = full light
    shine = np.clip(lo / np.maximum(hi, 1e-4), 0, 1)       # how white the glint on it is
    new = np.stack([(c / 255) * light for c in rgb], -1)
    new = new * (1 - shine[..., None]) + hi[..., None] * shine[..., None]
    k = red[..., None]
    a[..., :3] = np.clip(a[..., :3] * (1 - k) + new * k, 0, 1)
    return Image.fromarray((a * 255 + 0.5).astype(np.uint8), 'RGBA')


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    made = []
    for lay, cols in WANT.items():
        im = Image.open(HERE + 'engine_%s.png' % lay)
        made.append((lay + ' red', im.convert('RGBA')))
        for c in cols:
            p = paint(im, COLOURS[c])
            p.save(OUT + '%s_%s.png' % (lay, c), optimize=True)
            made.append((lay + ' ' + c, p))
    s = Image.new('RGB', (7 * 260, 3 * 270), (27, 34, 52))
    d = ImageDraw.Draw(s)
    row = {'inline': 0, 'v': 1, 'flat': 2}
    n = {}
    for name, p in made:
        lay = name.split()[0]
        i = n.get(lay, 0)
        n[lay] = i + 1
        p = p.copy()
        p.thumbnail((250, 240))
        s.paste(p, (i * 260 + 5, row[lay] * 270 + 5), p)
        d.text((i * 260 + 8, row[lay] * 270 + 250), name, fill='white')
    s.save(OUT + '_sheet.jpg', quality=90)
    print(len(made), 'pictures')

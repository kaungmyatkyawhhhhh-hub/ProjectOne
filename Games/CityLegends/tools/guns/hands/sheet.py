"""One sheet for the hand games: python tools/guns/hands/sheet.py [look]  -> imports/gun_kit/hands_sheet.png (1024) and its cells"""
import os, sys
from PIL import Image
D = os.path.dirname(os.path.abspath(__file__)); O = lambda n: Image.open(os.path.join(D, 'out', n + '.png')).convert('RGBA')
CELL = {'ring': (0, 0, 448, 448), 'wheel': (448, 0, 448, 448), 'cutter': (896, 0, 128, 410), 'note1': (0, 448, 256, 160), 'note2': (256, 448, 256, 160), 'dye': (512, 448, 256, 160), 'bundle': (768, 448, 256, 160), 'bag': (0, 608, 288, 240), 'cctv': (288, 608, 288, 264), 'gem': (576, 608, 224, 224), 'crack': (800, 608, 224, 224)}
def crack():            # where the cutter slipped
    import random, math
    from PIL import ImageDraw, ImageFilter
    random.seed(8); im = Image.new('RGBA', (880, 880)); d = ImageDraw.Draw(im); arms = []
    for i in range(11):
        a = i / 11 * 2 * math.pi + random.uniform(-.2, .2); L = random.uniform(230, 425); p = [(440, 440)]; r = 0
        while r < L: r += random.uniform(38, 80); a += random.uniform(-.2, .2); p.append((440 + r * math.cos(a), 440 + r * math.sin(a)))
        arms.append(p)
        for j in range(len(p) - 1): d.line(p[j:j + 2], fill=(255, 255, 255, 245), width=max(3, int(15 * (1 - j / len(p)))))
    for k in (2, 3):
        for a, b in zip(arms, arms[1:] + arms[:1]):
            if len(a) > k and len(b) > k and random.random() < .8: d.line([a[k], b[k]], fill=(235, 248, 255, 205), width=5)
    g = im.filter(ImageFilter.GaussianBlur(9)); g.alpha_composite(im); return g
def bleed(im):          # the colour goes on under the see-through edge: no dark rim when Roblox makes it smaller
    import numpy as np
    from PIL import ImageFilter
    a = np.asarray(im, float); rgb, al = a[..., :3], a[..., 3:] / 255; k = Image.fromarray((np.concatenate([rgb * al, al * 255], -1)).astype('uint8')); out, w = rgb * (al > .5), (al > .5).astype(float)
    for r in (2, 4, 8, 16):
        b = np.asarray(k.filter(ImageFilter.GaussianBlur(r)), float); bw = b[..., 3:] / 255; f = np.where(bw > .004, b[..., :3] / np.maximum(bw, .004), 0); out = np.where(w > 0, out, f); w = np.maximum(w, (bw > .004) * 1.0)
    return Image.fromarray(np.concatenate([np.clip(out, 0, 255), a[..., 3:]], -1).astype('uint8'))
sh = Image.new('RGBA', (1024, 1024))
for n, (x, y, w, h) in CELL.items(): sh.paste(bleed((crack() if n == 'crack' else O(n)).resize((w - 4, h - 4), Image.LANCZOS)), (x + 2, y + 2))
sh.save(os.path.join(D, '..', '..', '..', 'imports', 'gun_kit', 'hands_sheet.png'))
if 'look' in sys.argv: bg = Image.new('RGBA', sh.size, (52, 60, 72, 255)); bg.alpha_composite(sh); bg.save(sys.argv[2])

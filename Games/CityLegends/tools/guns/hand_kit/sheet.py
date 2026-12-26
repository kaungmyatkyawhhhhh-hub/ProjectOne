"""python tools/guns/hand_kit/sheet.py -> hand_kit_tex.png (the one texture of the kit, uploaded) and sheet_hand_kit.png (the design:
our own renders of every piece, tools/guns/hands/art.py)."""
import os, sys
import numpy as np
from PIL import Image, ImageFilter, ImageDraw
D = os.path.dirname(os.path.abspath(__file__)); H = os.path.join(D, '..', 'hands')
def solid(im, under):       # nothing see-through: the colour runs on under the edge
    a = np.asarray(im.convert('RGBA'), float); rgb, al = a[..., :3], a[..., 3:] / 255; k = Image.fromarray(np.concatenate([rgb * al, al * 255], -1).astype('uint8')); out, w = rgb.copy(), al[..., :1].copy(); w[w < .98] = 0
    for r in (2, 5, 12):
        b = np.asarray(k.filter(ImageFilter.GaussianBlur(r)), float); bw = b[..., 3:] / 255; f = b[..., :3] / np.maximum(bw, .01) * 1.0; use = (w == 0) & (bw > .06); out = np.where(use, f, out); w = np.where(use, 1, w)
    return Image.fromarray(np.clip(np.where(w == 0, under, out), 0, 255).astype('uint8'))
O = lambda n: Image.open(os.path.join(H, 'out', n + '.png'))
# cells: x, y, w, h of the 1024 sheet (build.py has the same)
s = Image.new('RGB', (1024, 1024), (255, 255, 255))
s.paste(solid(O('ring'), (70, 74, 80)), (0, 0)); s.paste(solid(O('wheel'), (70, 74, 80)), (512, 0))
n = Image.open(os.path.join(H, 'note.png')).convert('RGB'); s.paste(n.resize((640, 280), Image.LANCZOS), (0, 520)); s.paste(Image.open(os.path.join(H, 'bundle_side.png')).convert('RGB').resize((320, 160), Image.LANCZOS), (660, 520))
s.save(os.path.join(D, 'hand_kit_tex.png'), optimize=True)
names = ['ring', 'wheel', 'note1', 'note2', 'bundle', 'dye', 'cctv', 'cutter', 'gem', 'bag']; g = Image.new('RGB', (1500, 640), (150, 156, 164)); d = ImageDraw.Draw(g)
for i, k in enumerate(names): im = O(k); im.thumbnail((270, 270)); x, y = i % 5 * 300 + 15, i // 5 * 320 + 15; g.paste(im, (x + (270 - im.width) // 2, y + (270 - im.height) // 2), im); d.text((x, y + 276), k, fill=(20, 22, 26))
g.save(os.path.join(D, 'sheet_hand_kit.png'))

# Compose build_body_stages_v3 renders: cmp_front_v3.png (sheet on top, our 6 stages on magenta below, same crop and
# ground line as cmp_front_v2) and stage5_closeup_v3.png (sheet fig 6 front | our front | three-quarter | back | sheet fig 6 back).
import os
from PIL import Image
D = os.path.dirname(os.path.abspath(__file__)); FRONT_CX = [90, 264, 454, 688, 970, 1321]; PX = 40.8

def mag(im):
    m = Image.new('RGBA', im.size, (255, 0, 255, 255)); m.alpha_composite(im.convert('RGBA')); return m

tiles = [os.path.join(D, f'v3_front_s{k}.png') for k in range(6)]
if all(os.path.exists(t) for t in tiles):
    lay = Image.new('RGBA', (1536, 1024), (0, 0, 0, 0))
    for k, t in enumerate(tiles): lay.alpha_composite(Image.open(t).convert('RGBA'), (FRONT_CX[k] - 260, 735 - 500))
    sheet = Image.open(os.path.join(D, 'sheets/gymarc_body_front_v1.png')).convert('RGB'); y0 = 735 - 500
    c = Image.new('RGB', (1536, 1024)); c.paste(sheet.crop((0, y0, 1536, y0 + 512)), (0, 0))
    c.paste(mag(lay).convert('RGB').crop((0, y0, 1536, y0 + 512)), (0, 512)); c.save(os.path.join(D, 'cmp_front_v3.png'))

views = [os.path.join(D, f'v3_s5_{n}.png') for n in ('front', 'three4', 'back')]
if all(os.path.exists(v) for v in views):
    def crop(path, cx, ground):
        im = mag(Image.open(os.path.join(D, path))).convert('RGB'); return im.crop((cx - 260, ground - 496, cx + 260, ground + 24)).resize((640, 640), Image.LANCZOS)
    pan = [crop('sheets/gymarc_body_front_v1.png', 1321, 735)] + [mag(Image.open(v)).convert('RGB') for v in views] + [crop('sheets/gymarc_body_back_v1.png', 1321, 730)]
    out = Image.new('RGB', (640 * 5, 640))
    for i, p in enumerate(pan): out.paste(p, (640 * i, 0))
    out.save(os.path.join(D, 'stage5_closeup_v3.png'))
print('ok')

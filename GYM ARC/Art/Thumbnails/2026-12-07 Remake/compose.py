# compose.py raw.jpg out.png mode text   (mode: number | logo)
import os
import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
raw, out, mode = sys.argv[1], sys.argv[2], sys.argv[3]
text = sys.argv[4] if len(sys.argv) > 4 else ''
pos = sys.argv[5] if len(sys.argv) > 5 else 'tl'
W, H = 1920, 1080
im = Image.open(raw).convert('RGB')
import os
if os.environ.get('CROP'):
    im = im.crop(tuple(int(v) for v in os.environ['CROP'].split(',')))
# crop to 16:9 then scale
w, h = im.size; th = round(w * 9 / 16)
if th <= h: im = im.crop((0, (h - th) // 2, w, (h - th) // 2 + th))
im = im.resize((W, H), Image.LANCZOS).filter(ImageFilter.UnsharpMask(1.2, 40, 2))
canvas = im.convert('RGBA')
LOGO = os.environ.get('LOGO', r'D:/ObsidianOne/Claude+Obsidian/GYM ARC/Assets/icon_render_25nov/gymarc_logo_v10_blue_simple.png')
FONT = r'C:/Windows/Fonts/ariblk.ttf'
def sticker(txt, size):
    f = ImageFont.truetype(FONT, size)
    try: f.set_variation_by_axes([700, 112])
    except Exception:
        try: f.set_variation_by_axes([700])
        except Exception: pass
    pad = 60
    bb = f.getbbox(txt)
    tw, tht = bb[2] - bb[0], bb[3] - bb[1]
    L = Image.new('RGBA', (tw + pad * 2, tht + pad * 2), (0, 0, 0, 0))
    def layer(stroke, fill):
        d = ImageDraw.Draw(L)
        d.text((pad - bb[0], pad - bb[1]), txt, font=f, fill=fill, stroke_width=stroke, stroke_fill=fill)
    layer(int(size * .13), (255, 210, 40, 255))   # yellow outer border
    layer(int(size * .075), (14, 22, 52, 255))     # navy outline
    # white fill with a soft light-blue bottom fade
    m = Image.new('L', L.size, 0); ImageDraw.Draw(m).text((pad - bb[0], pad - bb[1]), txt, font=f, fill=255)
    grad = Image.new('RGBA', L.size)
    gd = ImageDraw.Draw(grad)
    for y in range(L.size[1]):
        t = max(0, min(1, (y - pad) / max(1, tht)))
        c = (int(255 - 40 * t), int(255 - 25 * t), 255, 255)
        gd.line([(0, y), (L.size[0], y)], fill=c)
    # open the letter holes (B, 0, 8...) that the thick outline filled: keep a thin navy ring only
    from PIL import ImageChops
    fl = m.point(lambda a: 255 if a > 127 else 0).copy()
    ImageDraw.floodfill(fl, (0, 0), 128)
    holes = fl.point(lambda a: 255 if a == 0 else 0)
    inner = holes.filter(ImageFilter.MinFilter(max(3, int(size * .035) | 1)))
    a = L.split()[3]; a = ImageChops.subtract(a, inner); L.putalpha(a)
    L.paste(grad, (0, 0), m)
    # drop shadow
    sh = Image.new('RGBA', L.size, (0, 0, 0, 0)); sh.putalpha(L.split()[3].point(lambda a: int(a * .55)))
    sh = sh.filter(ImageFilter.GaussianBlur(10))
    out = Image.new('RGBA', (L.size[0] + 20, L.size[1] + 20), (0, 0, 0, 0))
    out.alpha_composite(sh, (14, 16)); out.alpha_composite(L, (0, 0))
    return out.transform(out.size, Image.AFFINE, (1, 0.18, -0.18 * out.size[1] * 0.5, 0, 1, 0), Image.BICUBIC).rotate(4, expand=True, resample=Image.BICUBIC)
if mode == 'logo':
    lg = Image.open(LOGO).convert('RGBA'); s = 0.30 * W / lg.size[0]
    lg = lg.resize((int(lg.size[0] * s), int(lg.size[1] * s)), Image.LANCZOS)
    canvas.alpha_composite(lg, (40, 30))
elif mode == 'number':
    st = sticker(text, int(sys.argv[6]) if len(sys.argv) > 6 else 230)
    x = 30 if pos == 'tl' else W - st.size[0] - 20
    canvas.alpha_composite(st, (x, 20))
canvas.convert('RGB').save(out)
print(out, canvas.size)

# side-by-side: Blade Ball crop | ours now | new flat kit, same height
import numpy as np, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
FONT = sys.argv[1]
def font(sz):
    f = ImageFont.truetype(FONT, sz); f.set_variation_by_name('Bold'); return f
def grad(w, h, c0, c1):
    t = np.linspace(0, 1, h)[:, None, None]
    a = np.array(c0, float)[None, None] * (1 - t) + np.array(c1, float)[None, None] * t
    return np.repeat(a, w, axis=1)
def hexc(s): s = s.lstrip('#'); return tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
def nine(src, w, h, l, r, scale):
    """9-slice horizontally only (art height == slab height after scale)"""
    im = src.resize((round(src.width * scale), h), Image.LANCZOS)
    L, R = round(l * scale), round((src.width - r) * scale)
    out = Image.new('RGBA', (w, h))
    out.paste(im.crop((0, 0, L, h)), (0, 0))
    out.paste(im.crop((im.width - R, 0, im.width, h)), (w - R, 0))
    mid = im.crop((L, 0, L + 1, h)).resize((w - L - R, h))
    out.paste(mid, (L, 0))
    return out
def tinted(alpha_img, c0, c1):
    a = np.array(alpha_img)[..., 3].astype(float) / 255
    g = grad(alpha_img.width, alpha_img.height, hexc(c0), hexc(c1))
    out = np.dstack([g, a * 255]).astype(np.uint8)
    return Image.fromarray(out, 'RGBA')
def text_st(d, xy, s, f, ink, sw):
    d.text(xy, s, font=f, fill='white', stroke_width=sw, stroke_fill=ink, anchor='lm')
def icon(name, size, ink, sw):
    fill = Image.open(f'{name}_fill.png').resize((size, size), Image.LANCZOS)
    pad = sw * 2
    canvas = Image.new('RGBA', (size + pad * 2, size + pad * 2))
    a = np.array(fill)[..., 3]
    from scipy import ndimage
    grown = ndimage.grey_dilation(a, footprint=np.fromfunction(lambda y, x: (x - sw) ** 2 + (y - sw) ** 2 <= sw * sw, (2 * sw + 1, 2 * sw + 1)))
    o = np.zeros((size, size, 4), np.uint8); o[..., :3] = hexc(ink); o[..., 3] = grown
    canvas.alpha_composite(Image.fromarray(o, 'RGBA').resize((size, size)), (pad, pad))
    canvas.alpha_composite(fill, (pad, pad))
    return canvas, pad
def slab(w, h, style):
    c0, c1, ink = style
    body = nine(Image.open('slab15_body.png'), w, h, 300, 724, h / 256)
    stripes = nine(Image.open('slab15_stripes.png'), w, h, 300, 724, h / 256)
    im = tinted(body, c0, c1)
    im.alpha_composite(stripes)
    d = ImageDraw.Draw(im)
    ts = round(h * 0.58); f = font(ts); sw = max(2, round(ts * 0.09))
    words = 'Buy'; price = '315'
    isz = round(ts * 0.9)
    wb = d.textlength(words, font=f); wp = d.textlength(price, font=f)
    gap = round(h * 0.1)
    total = wb + gap + isz + gap + wp
    x = (w - total) / 2 + h * 0.06; cy = h / 2 - 1
    text_st(d, (x, cy), words, f, ink, sw)
    ic, pad = icon('robux', isz, ink, sw)
    im.alpha_composite(ic, (round(x + wb + gap - pad), round(cy - isz / 2 - pad)))
    text_st(d, (x + wb + gap + isz + gap, cy), price, f, ink, sw)
    return im
def gift(h, style):
    c0, c1, ink = style
    t = tinted(Image.open('tile5_body.png').resize((h, h), Image.LANCZOS), c0, c1)
    sw = max(2, round(h * 0.03))
    ic, pad = icon('gift', round(h * 0.5), ink, sw)
    t.alpha_composite(ic, (round(h / 2 - h * 0.25 - pad), round(h * 0.1 - pad)))
    d = ImageDraw.Draw(t); f = font(round(h * 0.26))
    d.text((h / 2, h * 0.8), 'Gift', font=f, fill='white', stroke_width=max(2, round(h * 0.026)), stroke_fill=ink, anchor='mm')
    return t
def bar(w, h, c0, c1, ink, price):
    body = nine(Image.open('bar5_body.png'), w, h, 300, 724, h / 256)
    st = nine(Image.open('bar5_stripes.png'), w, h, 300, 724, h / 256)
    im = tinted(body, c0, c1); im.alpha_composite(st)
    d = ImageDraw.Draw(im); ts = round(h * 0.65); f = font(ts); sw = max(2, round(ts * 0.09)); isz = round(ts * 0.9)
    wp = d.textlength(price, font=f); gap = round(h * 0.12); x = (w - (isz + gap + wp)) / 2
    ic, pad = icon('robux', isz, ink, sw); im.alpha_composite(ic, (round(x - pad), round(h / 2 - isz / 2 - pad)))
    text_st(d, (x + isz + gap, h / 2 - 1), price, f, ink, sw)
    return im
GOLD = ('#FFE654', '#FFC000', '#452300'); BLUE = ('#3FA2FF', '#1C6FE0', '#06204A')
H = 92
bg = (16, 16, 25)
ref = Image.open(sys.argv[2]).convert('RGBA'); rc = ref.crop((18, 185, 352, 282)); rc = rc.resize((round(rc.width * H / rc.height), H))
ours = Image.open(sys.argv[3]).convert('RGBA'); ours = ours.resize((round(ours.width * H / ours.height), H))
s1 = slab(300, 80, GOLD); g1 = gift(80, GOLD)
s2 = slab(300, 80, BLUE); g2 = gift(80, BLUE)
b1 = bar(150, 34, '#65ED32', '#23B817', '#10270B', '225')
Wd = max(rc.width, ours.width, 420) + 40
canvas = Image.new('RGBA', (Wd, 40 + (H + 30) * 4 + 80), bg + (255,))
d = ImageDraw.Draw(canvas); lf = font(18)
y = 10
for label, im in [('BLADE BALL (reference)', rc), ('OURS NOW', ours)]:
    d.text((20, y), label, font=lf, fill=(200, 200, 210)); canvas.alpha_composite(im, (20, y + 22)); y += H + 30
d.text((20, y), 'NEW FLAT KIT (gold pack / feature)', font=lf, fill=(200, 200, 210)); canvas.alpha_composite(s1, (20, y + 28)); canvas.alpha_composite(g1, (332, y + 28)); y += H + 30
d.text((20, y), 'NEW FLAT KIT (blue single)', font=lf, fill=(200, 200, 210)); canvas.alpha_composite(s2, (20, y + 28)); canvas.alpha_composite(g2, (332, y + 28)); y += H + 30
d.text((20, y), 'card price bar', font=lf, fill=(200, 200, 210)); canvas.alpha_composite(b1, (20, y + 26))
canvas.convert('RGB').save('mock_vs_bladeball.png'); print(canvas.size)

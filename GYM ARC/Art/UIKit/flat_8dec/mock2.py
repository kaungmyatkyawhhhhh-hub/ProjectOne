# v2 mock (owner sketch): side by side with owner_sketch_blue_TARGET.png at the same size
import numpy as np, sys
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage
FONT = sys.argv[1]
def font(sz):
    f = ImageFont.truetype(FONT, sz); f.set_variation_by_name('Bold'); return f
def hexc(s): s = s.lstrip('#'); return np.array([int(s[i:i+2], 16) for i in (0, 2, 4)], float)
def nine(src, w, h, l=300, r=724):
    sc = h / src.height
    im = src.resize((round(src.width * sc), h), Image.LANCZOS)
    L, R = round(l * sc), round((src.width - r) * sc)
    out = Image.new('RGBA', (w, h)); out.paste(im.crop((0, 0, L, h)), (0, 0))
    out.paste(im.crop((im.width - R, 0, im.width, h)), (w - R, 0))
    out.paste(im.crop((L, 0, L + 1, h)).resize((w - L - R, h)), (L, 0)); return out
def diag(w, h, c0, c1, rot=25):
    # Roblox UIGradient at Rotation=rot over the box (0..1 space): t = projection on the rotated axis
    import math
    yy, xx = np.mgrid[0:h, 0:w]; u = xx / max(w - 1, 1) - 0.5; v = yy / max(h - 1, 1) - 0.5
    a = math.radians(rot); t = np.clip(u * math.cos(a) + v * math.sin(a) + 0.5, 0, 1)[..., None]
    return hexc(c0) * (1 - t) + hexc(c1) * t
def tint(img, rgb):
    a = np.array(img)[..., 3:4].astype(float)
    col = rgb if rgb.ndim == 3 else np.broadcast_to(rgb, a.shape[:2] + (3,))
    return Image.fromarray(np.dstack([col, a]).astype(np.uint8), 'RGBA')
def ink_icon(name, size, ink, edge_white=True):
    fill = Image.open(f'{name}_fill.png').resize((size, size), Image.LANCZOS)
    out = Image.open(f'{name}_outline.png').resize((size, size), Image.LANCZOS)
    c = tint(out, hexc(ink)); c.alpha_composite(fill); return c
def slab(w, h, st, robux='robux2', ts_k=0.65):
    c0, c1, deep, ink = st
    body = nine(Image.open('slab15v2_body.png'), w, h)
    im = tint(body, diag(w, h, c0, c1))
    im.alpha_composite(tint(nine(Image.open('slab15v2_wedge.png'), w, h), hexc(deep)))
    im.alpha_composite(nine(Image.open('slab15v2_bands.png'), w, h))
    d = ImageDraw.Draw(im); ts = round(h * ts_k); f = font(ts); sw = max(2, round(ts * 0.1))
    isz = round(ts * 1.0); gap = round(ts * 0.08)
    wb, wp = d.textlength('Buy', font=f), d.textlength('315', font=f)
    x = (w - (wb + gap + isz + gap + wp)) / 2 - h * 0.02; cy = h / 2 + 1
    d.text((x, cy), 'Buy', font=f, fill='white', stroke_width=sw, stroke_fill=tuple(int(c) for c in hexc(ink)), anchor='lm')
    im.alpha_composite(ink_icon(robux, isz, ink), (round(x + wb + gap), round(cy - isz / 2 - 1)))
    d.text((x + wb + gap + isz + gap, cy), '315', font=f, fill='white', stroke_width=sw, stroke_fill=tuple(int(c) for c in hexc(ink)), anchor='lm')
    return im
def gift(h, st):
    c0, c1, deep, ink = st
    t = tint(Image.open('tile5_body.png').resize((h, h), Image.LANCZOS), diag(h, h, c0, c1, 60))
    ic = ink_icon('gift', round(h * 0.5), ink); t.alpha_composite(ic, (round(h * 0.25), round(h * 0.1)))
    d = ImageDraw.Draw(t)
    d.text((h / 2, h * 0.8), 'Gift', font=font(round(h * 0.26)), fill='white', stroke_width=max(2, round(h * 0.03)), stroke_fill=tuple(int(c) for c in hexc(ink)), anchor='mm')
    return t
def bar(w, h, c0, c1, ink, price):
    body = nine(Image.open('bar5_body.png'), w, h); im = tint(body, diag(w, h, c0, c1))
    im.alpha_composite(nine(Image.open('bar5v2_bands.png'), w, h))
    d = ImageDraw.Draw(im); ts = round(h * 0.72); f = font(ts); sw = max(2, round(ts * 0.1)); isz = ts; gap = round(ts * 0.1)
    wp = d.textlength(price, font=f); x = (w - (isz + gap + wp)) / 2
    im.alpha_composite(ink_icon('robux2', isz, ink), (round(x), round(h / 2 - isz / 2)))
    d.text((x + isz + gap, h / 2 + 1), price, font=f, fill='white', stroke_width=sw, stroke_fill=tuple(int(c) for c in hexc(ink)), anchor='lm')
    return im
BLUE = ('#4AA6FF', '#1466E0', '#0A4FE0', '#06204A')
GOLD = ('#FFEE6A', '#FFB800', '#F29A00', '#452300')
bg = (16, 16, 25, 255)
# same geometry as the v1 mock (460 wide), then scaled to the sketch's 381
cv = Image.new('RGBA', (460, 608), bg); d = ImageDraw.Draw(cv); lf = font(18)
d.text((20, 10 + 122 * 2), 'NEW FLAT KIT v2 (gold pack / feature)', font=lf, fill=(200, 200, 210))
cv.alpha_composite(slab(300, 80, GOLD), (20, 10 + 122 * 2 + 28)); cv.alpha_composite(gift(80, GOLD), (332, 10 + 122 * 2 + 28))
d.text((20, 10 + 122 * 3), 'NEW FLAT KIT v2 (blue single)', font=lf, fill=(200, 200, 210))
cv.alpha_composite(slab(300, 80, BLUE), (20, 10 + 122 * 3 + 28)); cv.alpha_composite(gift(80, BLUE), (332, 10 + 122 * 3 + 28))
d.text((20, 10 + 122 * 4), 'card price bar v2', font=lf, fill=(200, 200, 210))
cv.alpha_composite(bar(150, 34, '#6CF23A', '#1FAE14', '#10270B', '225'), (20, 10 + 122 * 4 + 26))
cv = cv.resize((381, 498), Image.LANCZOS).convert('RGB')
sk = Image.open('owner_sketch_blue_TARGET.png').convert('RGB')
out = Image.new('RGB', (381 * 2 + 20, 300), (40, 40, 48))
out.paste(sk.crop((0, 200, 381, 480)), (0, 0)); out.paste(cv.crop((0, 200, 381, 480)), (401, 0))
ImageDraw.Draw(out).text((300, 282), 'owner sketch | ours v2', font=font(14), fill=(230, 230, 230))
out = out.resize((out.width * 2, out.height * 2), Image.LANCZOS); out.save('v2_vs_owner_sketch.png'); print(out.size)

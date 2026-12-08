# v3 mock (owner 8 Dec): keep the current rich gradient + heavy italic outlined font, v2 slant/wedge/bands/ring Robux,
# and real padding: >= 10% of the width each side (+ the slant on the slanted end), >= 15% top and bottom; text shrinks to fit.
import numpy as np, sys, math
from PIL import Image, ImageDraw, ImageFont
FONT = sys.argv[1]
def font(sz):
    f = ImageFont.truetype(FONT, max(6, sz)); f.set_variation_by_name('Bold'); return f
def hexc(s): s = s.lstrip('#'); return np.array([int(s[i:i+2], 16) for i in (0, 2, 4)], float)
def nine(src, w, h, l=300, r=724):
    sc = h / src.height; im = src.resize((round(src.width * sc), h), Image.LANCZOS)
    L, R = round(l * sc), round((src.width - r) * sc)
    out = Image.new('RGBA', (w, h)); out.paste(im.crop((0, 0, L, h)), (0, 0)); out.paste(im.crop((im.width - R, 0, im.width, h)), (w - R, 0))
    out.paste(im.crop((L, 0, L + 1, h)).resize((w - L - R, h)), (L, 0)); return out
def vgrad(w, h, stops):
    t = np.linspace(0, 1, h); cols = np.zeros((h, 3))
    for i in range(len(stops) - 1):
        (p0, c0), (p1, c1) = stops[i], stops[i + 1]
        m = (t >= p0) & (t <= p1); k = ((t[m] - p0) / max(p1 - p0, 1e-6))[:, None]
        cols[m] = hexc(c0) * (1 - k) + hexc(c1) * k
    return np.repeat(cols[:, None, :], w, axis=1)
def tint(img, rgb):
    a = np.array(img)[..., 3:4].astype(float)
    col = rgb if np.ndim(rgb) == 3 else np.broadcast_to(rgb, a.shape[:2] + (3,))
    return Image.fromarray(np.dstack([col, a]).astype(np.uint8), 'RGBA')
def italic_text(s, ts, ink, sw):
    """white->light grey words, dark outline, sheared 12 deg like the game's heavy italic"""
    f = font(ts); pad = sw * 2 + ts // 3
    tmp = ImageDraw.Draw(Image.new('L', (1, 1))); w = int(tmp.textlength(s, font=f)) + pad * 2; h = ts + pad * 2
    stroke = Image.new('L', (w, h)); ImageDraw.Draw(stroke).text((pad, h // 2), s, font=f, fill=255, stroke_width=sw, anchor='lm')
    fill = Image.new('L', (w, h)); ImageDraw.Draw(fill).text((pad, h // 2), s, font=f, fill=255, anchor='lm')
    g = vgrad(w, h, [(0, '#FFFFFF'), (0.55, '#FFFFFF'), (1, '#C9CBD2')])
    out = Image.fromarray(np.dstack([np.broadcast_to(hexc(ink), (h, w, 3)), np.array(stroke)]).astype(np.uint8), 'RGBA')
    out.alpha_composite(Image.fromarray(np.dstack([g, np.array(fill)]).astype(np.uint8), 'RGBA'))
    sh = math.tan(math.radians(12))
    out = out.transform((w + int(h * sh), h), Image.AFFINE, (1, sh, -h * sh, 0, 1, 0), Image.BICUBIC)
    bb = out.getbbox(); return out.crop(bb) if bb else out
def ring(size, ink):
    fill = Image.open('robux2_fill.png').resize((size, size), Image.LANCZOS)
    c = tint(Image.open('robux2_outline.png').resize((size, size), Image.LANCZOS), hexc(ink)); c.alpha_composite(fill); return c
def slab(w, h, st, price, fit=True):
    stops, deep, ink = st
    im = tint(nine(Image.open('slab15v2_body.png'), w, h), vgrad(w, h, stops))
    # (owner: the sketch was the SHAPE only: no right-end panel, no new bands; the current gradient stays; v1's faint stripes)
    im.alpha_composite(nine(Image.open('slab15v3_stripes.png'), w, h))
    dx = h * math.tan(math.radians(15)); wedge = 0
    padL, padR = w * 0.10 + dx * 0.6, w * 0.10 + wedge * 0.5
    box_w, box_h = w - padL - padR, h * 0.70           # 15% top and bottom
    ts = round(h * 0.62)
    while True:
        sw = max(2, round(ts * 0.11)); words = italic_text('Buy', ts, ink, sw); num = italic_text(price, ts, ink, sw)
        isz = round(ts * 0.92); gap = max(2, round(ts * 0.1))
        tw = words.width + gap + isz + gap + num.width; th = max(words.height, num.height)
        if not fit or (tw <= box_w and th <= box_h) or ts <= 8: break
        ts -= 1
    x = padL + (box_w - tw) / 2; cy = h / 2
    im.alpha_composite(words, (round(x), round(cy - words.height / 2)))
    im.alpha_composite(ring(isz, ink), (round(x + words.width + gap), round(cy - isz / 2)))
    im.alpha_composite(num, (round(x + words.width + gap + isz + gap), round(cy - num.height / 2)))
    return im
def gift(h, st):
    stops, deep, ink = st
    t = tint(Image.open('tile5_body.png').resize((h, h), Image.LANCZOS), vgrad(h, h, stops))
    isz = round(h * 0.44)
    ic = tint(Image.open('gift_outline.png').resize((isz, isz), Image.LANCZOS), hexc(ink)); ic.alpha_composite(Image.open('gift_fill.png').resize((isz, isz), Image.LANCZOS))
    t.alpha_composite(ic, (round((h - isz) / 2), round(h * 0.13)))
    word = italic_text('Gift', round(h * 0.22), ink, max(2, round(h * 0.028)))
    if word.width > h * 0.8: word = word.resize((round(h * 0.8), round(word.height * h * 0.8 / word.width)), Image.LANCZOS)
    t.alpha_composite(word, (round((h - word.width) / 2), round(h * 0.86 - word.height)))
    return t
GOLD = ([(0, '#FFF45A'), (0.45, '#FFE11C'), (1, '#C88A00')], '#E89400', '#2A1400')
BLUE = ([(0, '#62B8FF'), (0.45, '#2C8BF5'), (1, '#0E55C8')], '#0A43B8', '#06204A')
cur = Image.open('owner_current_gold_KEEP_gradient_font.png').convert('RGBA')
rows = []
for label, H in [('844 (slab 40 px)', 40), ('1920 (slab 91 px)', 91)]:
    W = round(H * 4.6)
    sk = Image.open('owner_sketch_blue_TARGET.png').convert('RGBA').crop((0, 333, 360, 412))
    rowimgs = [('CURRENT (game now, 315)', cur.resize((round(cur.width * (H + 12) / cur.height), H + 12), Image.LANCZOS)),
               ('OWNER SKETCH (shape only)', sk.resize((round(sk.width * (H + 12) / sk.height), H + 12), Image.LANCZOS))]
    for nm, st in [('NEW gold', GOLD), ('NEW blue', BLUE)]:
        for p in ['36', '315', '1,299', '2,199']:
            s = slab(W, H, st, p); g = gift(H, st)
            pair = Image.new('RGBA', (W + round(H * 0.18) + H, H)); pair.alpha_composite(s, (0, 0)); pair.alpha_composite(g, (W + round(H * 0.18), 0))
            rowimgs.append((f'{nm} {p}', pair))
    rows.append((label, rowimgs))
# layout: per size a block; items in a grid of 4 per line
blocks = []
lf = font(16)
for label, items in rows:
    cw = max(i.width for _, i in items) + 24; ch = max(i.height for _, i in items) + 30; cols = 2 if cw > 500 else 4
    n = len(items); r = math.ceil(n / cols)
    b = Image.new('RGBA', (cw * cols, 34 + ch * r), (16, 16, 25, 255)); d = ImageDraw.Draw(b)
    d.text((10, 8), label, font=font(20), fill=(255, 220, 120))
    for k, (nm, im) in enumerate(items):
        x, y = (k % cols) * cw + 12, 34 + (k // cols) * ch
        d.text((x, y), nm, font=lf, fill=(200, 200, 210)); b.alpha_composite(im, (x, y + 22))
    blocks.append(b)
Wd = max(b.width for b in blocks); out = Image.new('RGBA', (Wd, sum(b.height for b in blocks) + 10), (16, 16, 25, 255)); y = 0
for b in blocks: out.alpha_composite(b, (0, y)); y += b.height + 10
out.convert('RGB').save('v3_current_sketch_new.png'); print(out.size)

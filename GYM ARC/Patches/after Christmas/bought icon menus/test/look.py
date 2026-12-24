# python look.py <json folder> <out folder> <icon folders...>: draws every screen draw.luau made and measures it: words that shrink or are cut, buttons under 44 px, things outside the screen, buttons on top of each other
import json, sys, glob, os, io, math, re
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageColor
src, out, icons = sys.argv[1], sys.argv[2], sys.argv[3:]
HERE = os.path.dirname(os.path.abspath(__file__))
FONT = os.path.join(HERE, '../../../../Art/UIKit/icons_24dec/own/lucky.ttf') # LuckiestGuy (Apache licence), the game's own letters
fonts = {}; LINE = 1.0
def font(px):
    px = max(4, round(px * 2) / 2)
    if px not in fonts: fonts[px] = ImageFont.truetype(FONT, px)
    return fonts[px]
# Roblox's TextSize is the whole line: for LuckiestGuy as high as its letters are wide apart (LINE 1)
def width(t, size): return max((font(size / LINE * 4).getlength(l) / 4 for l in t.split('\n')), default=0)
def wraps(t, size, w):
    rows = []
    for part in t.split('\n'):
        line = ''
        for word in part.split(' '):
            if line and width(line + ' ' + word, size) > w: rows.append(line); line = word
            else: line = (line + ' ' + word).strip()
        rows.append(line)
    return rows
def grad(im, g, color):
    # colour x UIGradient (colour and transparency along its angle) x the picture's own alpha
    w, h = im.size; a = np.asarray(im).astype(float); t = math.radians(g['turn'] if g else 0); y, x = np.mgrid[0:h, 0:w]
    c = np.array(ImageColor.getrgb('#' + color)) / 255; a[..., :3] *= c
    if g:
        p = ((x - w / 2) * math.cos(t) + (y - h / 2) * math.sin(t)) / max(1, abs(w * math.cos(t)) + abs(h * math.sin(t))) + .5
        at = [q[0] for q in g['colors']]; cs = [ImageColor.getrgb('#' + q[1]) for q in g['colors']]
        for i in range(3): a[..., i] *= np.interp(p, at, [q[i] / 255 for q in cs])
        a[..., 3] *= 1 - np.interp(p, [q[0] for q in g['clear']], [q[1] for q in g['clear']])
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
def nine(src, mid, k, w, h):
    # Roblox's 9-slice: the corners keep their size (x k), the middle stretches
    out = Image.new('RGBA', (max(1, w), max(1, h))); W, H = src.size; k = min(k, w / max(1, mid[0] + W - mid[2]), h / max(1, mid[1] + H - mid[3]))
    xs, ys = [0, mid[0], mid[2], W], [0, mid[1], mid[3], H]; l, t, rr, b = [round(v * k) for v in (mid[0], mid[1], W - mid[2], H - mid[3])]
    xd, yd = [0, l, w - rr, w], [0, t, h - b, h]
    for i in range(3):
        for j in range(3):
            sw, sh = xd[i + 1] - xd[i], yd[j + 1] - yd[j]
            if sw > 0 and sh > 0: out.paste(src.crop((xs[i], ys[j], xs[i + 1], ys[j + 1])).resize((sw, sh), Image.BILINEAR), (xd[i], yd[j]))
    return out
cache = {}
def pic(name):
    if name not in cache:
        cache[name] = None
        for d in icons:
            p = os.path.join(d, name + '.png')
            if os.path.exists(p):
                im = Image.open(p).convert('RGBA'); im = im.crop(im.getbbox()); s = max(im.size); sq = Image.new('RGBA', (s, s)); sq.paste(im, ((s - im.width) // 2, (s - im.height) // 2)); cache[name] = sq; break
    return cache[name]
GLOW = json.load(open(os.path.join(src, 'glow.json'))) if os.path.exists(os.path.join(src, 'glow.json')) else {}
total = {}
def note(kind, name, what): total.setdefault(kind, []).append(f'{name}: {what}')
FACE = {'panel': '#171a21', 'green': '#22b060', 'red': '#e0404e', 'solid': None, 'pill': None}
for f in sorted(glob.glob(src + '/*_*.json')):
    d = json.load(open(f)); name = os.path.basename(f)[:-5]; W, H = d['w'], d['h']
    if name == 'glow': continue
    im = Image.new('RGBA', (round(W), round(H)), '#3a4250'); taps = []; words = []; solid = []; plates = {}; near = []
    # (what is drawn first: Roblox goes by ZIndex among the children of one parent)
    kids = {}; order = []; stack = []
    for it in d['items']:
        while stack and stack[-1]['depth'] >= it['depth']: stack.pop()
        (stack[-1].setdefault('kids', []) if stack else order).append(it); stack.append(it)
    flat = []
    def put(l):
        for it in sorted(l, key=lambda q: q.get('z', 1)): flat.append(it); put(it.get('kids', []))
    put(order)
    for it in flat:
        x, y, w, h = it['x'], it['y'], it['w'], it['h']; leaf = it['path'].split('/')[-1]
        c = it.get('clip')
        if leaf == 'Ink' and w > 0: plates[it['path'][:-4]] = plates.get(it['path'][:-4], []) + [(x + 16 * it['slice'], y + 16 * it['slice'], w - 32 * it['slice'], h - 32 * it['slice'])]
        lay = Image.new('RGBA', im.size); dr = ImageDraw.Draw(lay); box = [x, y, x + max(w, 1), y + max(h, 1)]
        def col(hexa, clear): return ImageColor.getrgb('#' + hexa) + (round(255 * (1 - (clear or 0))),)
        img = it.get('image'); art = GLOW.get(img or '')
        if art == 'panel' and w > 0: # a plate drawn over a word that was already there
            q = 60 * (it.get('slice') or 0) # (the picture's own empty edge)
            for t in words:
                ox = min(t[1] + t[3], x + w - q) - max(t[1], x + q); oy = min(t[2] + t[4], y + h - q) - max(t[2], y + q)
                if ox > 1.5 and oy > 1.5 and t[5] == it.get('clip'): note('covered word', name, f'"{t[0]}" by {it["path"].split("/")[-2]} {ox:.0f}x{oy:.0f}')
        if it.get('back') and it.get('grad') and w > 0 and h > 0:
            q = grad(Image.new('RGBA', (max(1, round(w)), max(1, round(h))), 'white'), it['grad'], it['back']); q.putalpha(q.getchannel('A').point(lambda v: round(v * (1 - it['backClear'])))); lay.paste(q, (round(x), round(y)))
        elif it.get('back'): dr.rectangle(box, fill=col(it['back'], it['backClear']))
        shape = 'shape_' in (img or ''); round_ = it.get('round')
        if shape or (img and it.get('grad') and art == 'solid'):
            n = img.split('/')[-1]; W1, H1 = max(1, round(w)), max(1, round(h))
            p = Image.open(os.path.join(icons[0], n + '.png')).convert('RGBA') if shape else Image.new('RGBA', (160, 160), 'white')
            if it['scale'] == 'Slice': q = nine(p, [int(float(v)) for v in re.findall(r'[-\d.]+', it['mid'])], it['slice'], W1, H1)
            elif it['scale'] == 'Tile':
                s = max(1, it['tile']); q = Image.new('RGBA', (W1, H1)); dot = p.resize((round(s),) * 2, Image.LANCZOS)
                for gx in range(0, W1, 1):
                    if gx * s >= W1: break
                    for gy in range(0, H1):
                        if gy * s >= H1: break
                        q.paste(dot, (round(gx * s), round(gy * s)))
            else:
                a, b, c1, d1 = it['rect']
                if not c1: a, b, c1, d1 = 0, 0, p.width, p.height
                if a < -.6 or b < -.6 or a + c1 > 1024.6 or b + d1 > 1024.6: note('outside its picture', name, f'{leaf} {it["rect"]}')
                q = p.crop((round(a), round(b), round(a + c1), round(b + d1))).resize((W1, H1), Image.LANCZOS)
            q = grad(q, it.get('grad'), it['color'])
            A = np.asarray(q.getchannel('A')).astype(float) * (1 - it['clear'])
            if round_:
                m = Image.new('L', q.size); ImageDraw.Draw(m).rounded_rectangle([0, 0, W1 - 1, H1 - 1], round_[1] + round_[0] * min(W1, H1), fill=255); A *= np.asarray(m) / 255
            q.putalpha(Image.fromarray(A.astype(np.uint8)))
            if it.get('lean'): # (turned round its middle)
                q = q.rotate(-it['lean'], expand=True, resample=Image.BICUBIC); lay.paste(q, (round(x + w / 2 - q.width / 2), round(y + h / 2 - q.height / 2)))
            else: lay.paste(q, (round(x), round(y)))
        elif img and art and w > 0 and h > 0:
            if it.get('slice') and art in ('panel', 'ring', 'halo', 'green', 'red', 'ember'):
                k = it['slice'] * 2; p = 30 * k; b = [x + p, y + p, x + w - p, y + h - p]; r = 16 * k
                if b[2] > b[0] and b[3] > b[1]:
                    if art == 'ring': dr.rounded_rectangle(b, r, outline=col(it['color'], it['clear']), width=max(1, round(2 * k)))
                    elif art == 'halo':
                        for q in range(8): dr.rounded_rectangle([b[0] - q, b[1] - q, b[2] + q, b[3] + q], r + q, outline=col(it['color'], 1 - (1 - it['clear']) * .28 * (1 - q / 8)))
                    else: dr.rounded_rectangle(b, r, fill=ImageColor.getrgb(FACE.get(art) or '#ffb35c') + (round(255 * (1 - it['clear']) * (.9 if art == 'panel' else 1)),))
            elif art in ('solid', 'pill'): dr.rounded_rectangle(box, min(w, h) / 2 if art == 'pill' else min(w, h) * .25, fill=col(it['color'], it['clear']))
            elif art == 'soft':
                g = Image.radial_gradient('L').resize((max(1, round(w)), max(1, round(h)))); g = g.point(lambda v: max(0, 255 - round(v * 1.45)) * (1 - it['clear']) * .6)
                lay.paste(Image.new('RGBA', g.size, col(it['color'], 0)), (round(x), round(y)), g)
            elif art == 'x': dr.line([x, y, x + w, y + h], fill='white', width=4); dr.line([x + w, y, x, y + h], fill='white', width=4)
        elif img:
            n = img.split('/')[-1].replace('own_', '').replace('pack_', ''); p = pic(n)
            if p is None:
                if n not in ('gear', 'aura', 'bar', 'trainer', 'art', 'robux') and 'thumb' not in img: note('no picture', name, n)
                if n == 'robux': dr.regular_polygon((x + w / 2, y + h / 2, w / 2), 6, outline='white', width=3)
                else: dr.ellipse(box, fill=(150, 150, 170, 255))
            else:
                s = min(w, h); q = p.resize((max(1, round(s)), max(1, round(s))), Image.LANCZOS)
                if it['clear']: q.putalpha(q.getchannel('A').point(lambda v: round(v * (1 - it['clear']))))
                lay.paste(q, (round(x + (w - s) / 2), round(y + (h - s) / 2)), q); solid.append((x + (w - s) / 2, y + (h - s) / 2, np.asarray(q.getchannel('A')) > 128, it['path'], c))
        elif it.get('text') and leaf != 'Deep':
            t, size = it['text'], it['size']; rows = wraps(t, size, w) if it['wrap'] else t.split('\n'); real = size
            while real > 6 and (max(width(r, real) for r in rows) > w or len(rows) * real > h * 1.02 + 1.5):
                real -= .5; rows = wraps(t, real, w) if it['wrap'] else t.split('\n')
            if c is None or (x + w > c[0] and x < c[0] + c[2] and y + h > c[1] and y < c[1] + c[3]):
                if real < size * .8 and real / LINE < 13: note('shrunk', name, f'"{t}" {size/LINE:.1f} -> {real/LINE:.1f} px')
                if real / LINE < 9.5: note('tiny', name, f'"{t}" {real/LINE:.1f} px')
            if (it['clear'] or 0) < .6: words.append((t, x if it['align'] == 'Left' else x + w - max(width(r, real) for r in rows) if it['align'] == 'Right' else x + (w - max(width(r, real) for r in rows)) / 2, y + (h - len(rows) * real) / 2 + real * .15, max(width(r, real) for r in rows), len(rows) * real - real * .3, c))
            near.append((*words[-1][:5], it['path'], c)) if words and words[-1][0] == t else None
            for i, r in enumerate(rows):
                rw = width(r, real); tx = x if it['align'] == 'Left' else x + w - rw if it['align'] == 'Right' else x + (w - rw) / 2
                ty = y + (h - len(rows) * real) / 2 + i * real + real * .5
                # (drawn 4 x as big and made smaller: at its own size the letters' widths round up to whole pixels and a word looks wider than it is)
                sw = real * it['edge'][1] if it.get('edge') else 0 if it['color'].lower() in ('12151c', '0f1115', '101216') or it.get('ink', ['', 0])[1] >= 1 else 1; tw_ = math.ceil(rw + 2 * sw + 8); th_ = math.ceil(real * 1.6)
                q = Image.new('RGBA', (tw_ * 4, th_ * 4)); ImageDraw.Draw(q).text((((tx % 1) + sw + 2) * 4, (th_ / 2 + ty % 1) * 4), r, font=font(real / LINE * 4), fill=col(it['color'], it['clear']), anchor='lm', stroke_width=round(sw * 4), stroke_fill=(11, 13, 18, 255) if it.get('edge') else (10, 12, 18, 200))
                q = q.resize((tw_, th_), Image.LANCZOS); X, Y = math.floor(tx) - round(sw + 2), math.floor(ty) - th_ // 2
                lay.alpha_composite(q.crop((max(0, -X), max(0, -Y), tw_, th_)), (max(0, X), max(0, Y))) if X < W and Y < H and X + tw_ > 0 and Y + th_ > 0 else None
            if c is None and (x < -1 or x + w > W + 1 or y < -4 or y + h > H + 4): note('outside', name, f'word "{t}"')
        if c:
            m = Image.new('L', im.size); ImageDraw.Draw(m).rectangle([c[0], c[1], c[0] + c[2], c[1] + c[3]], fill=255); lay = Image.composite(lay, Image.new('RGBA', im.size), m)
        im.alpha_composite(lay)
        if it.get('tap') and leaf not in ('Shade', 'Floor') and w > 0:
            if name.split('_')[-1] in ('small', 'phone', 'wide') and (w < 43.5 or h < 43.5) and not any(o['path'].startswith(it['path'] + '/') and o.get('tap') and o['w'] >= 43.5 and o['h'] >= 43.5 for o in d['items']): note('small button', name, f'{leaf} {w:.0f}x{h:.0f}')
            if c is None: 
                if x < -8 or x + w > W + 8 or y < -8 or y + h > H + 8: note('outside', name, f'button {leaf} {x:.0f},{y:.0f} {w:.0f}x{h:.0f}')
            taps.append((it['path'], x, y, w, h))
    for i, a in enumerate(taps):
        for b in taps[i + 1:]:
            if b[0].startswith(a[0] + '/') or a[0].startswith(b[0] + '/'): continue
            ox = min(a[1] + a[3], b[1] + b[3]) - max(a[1], b[1]); oy = min(a[2] + a[4], b[2] + b[4]) - max(a[2], b[2])
            if ox > 0 and oy > 0 and ox * oy > .12 * min(a[3] * a[4], b[3] * b[4]): note('overlap', name, f'{a[0].split("/")[-1]} / {b[0].split("/")[-1]} {ox:.0f}x{oy:.0f}')
    for t, x, y, w, h, path, c in near: # (bright look) 4 px free inside its plate's 3.5 px edge; in the Shop no word on a picture
        up = path.rsplit('/', 1)[0]
        while up and up not in plates: up = up.rsplit('/', 1)[0]
        k = min(W / 844, 1.4) if W > 700 else W / 844
        for p in plates.get(up, []):
            if p[0] <= x + w / 2 <= p[0] + p[2] and p[1] <= y + h / 2 <= p[1] + p[3]:
                room = min(x - p[0], p[0] + p[2] - x - w)
                if room < 7.3 * k and t not in ('!', '?'): note('touches the edge', name, f'"{t}" {room / k - 3.5:.1f} px free')
        if name.startswith('shop') and '/Body/' in path:
            for a, b, m, q, c1 in solid:
                if q.split('/Body/')[-1].split('/')[:2] != path.split('/Body/')[-1].split('/')[:2] or c1 != c: continue
                x0, y0 = max(0, round(x - a)), max(0, round(y - b)); hit = m[y0:max(0, round(y + h - b)), x0:max(0, round(x + w - a))].sum()
                if hit > 6: note('word on a picture', name, f'"{t}" {hit} px')
    for i, a in enumerate(words): # words on top of other words
        for b in words[i + 1:]:
            ox = min(a[1] + a[3], b[1] + b[3]) - max(a[1], b[1]); oy = min(a[2] + a[4], b[2] + b[4]) - max(a[2], b[2])
            if ox > 1.5 and oy > 1.5 and a[5] == b[5]: note('word on word', name, f'"{a[0]}" / "{b[0]}" {ox:.0f}x{oy:.0f}')
    im.convert('RGB').save(os.path.join(out, name + '.png'))
for k, v in total.items():
    print(f'== {k}: {len(v)}')
    for l in sorted(set(v)): print('  ', l)
print('PASS' if not total else 'LOOK')

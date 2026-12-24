"""atlas.py (24 Dec 2026): the pictures of the Gems Museum inside, drawn by code from colours measured in the photos.
  python atlas.py  -> imports/gems/gems_atlas.png (1024), gems_terrazzo.png (512), gems_granite.png (512), gems_ceiling.png (512), gems_rough.png (256)
                      atlas.json: the places (pixels) of the pieces in the atlas
mural_src.png (own painting, same subject as the lobby mural) is put in when it is there. Shop names are made up."""
import json, math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.normpath(os.path.join(HERE, '..', '..', '..', 'imports', 'gems')); os.makedirs(OUT, exist_ok=True)
F = 'C:/Windows/Fonts/'; rng = np.random.default_rng(7); random.seed(7)
S = 2
R = {}
A = Image.new('RGB', (1024 * S, 1024 * S), (255, 255, 255))


def font(n, s): return ImageFont.truetype(F + n, int(s))
def noise(w, h, cell, seed=0, oct=3):
    """seamless soft noise, 0..1"""
    g = np.random.default_rng(seed); out = np.zeros((h, w)); amp = 1; tot = 0
    for o in range(oct):
        cy, cx = max(1, int(h / cell)), max(1, int(w / cell)); a = g.random((cy, cx)); a = np.pad(a, ((0, 1), (0, 1)), mode='wrap')
        y = np.arange(h) / h * cy; x = np.arange(w) / w * cx; y0, x0 = y.astype(int), x.astype(int); fy, fx = y - y0, x - x0
        fy = (fy * fy * (3 - 2 * fy))[:, None]; fx = (fx * fx * (3 - 2 * fx))[None]
        out += amp * ((a[y0][:, x0] * (1 - fx) + a[y0][:, x0 + 1] * fx) * (1 - fy) + (a[y0 + 1][:, x0] * (1 - fx) + a[y0 + 1][:, x0 + 1] * fx) * fy)
        tot += amp; amp *= .5; cell = max(2, cell / 2)
    return out / tot
def tint(n, a, b): return Image.fromarray(np.clip(np.array(a)[None, None] + (np.array(b) - np.array(a))[None, None] * n[..., None], 0, 255).astype('uint8'))
def put(name, x, y, im):
    R[name] = [x, y, x + im.width // S, y + im.height // S]; A.paste(im, (x * S, y * S))
def new(w, h, c): return Image.new('RGB', (w * S, h * S), c)
def words(d, box, t, f, col, shade=None, track=0):
    """text centred in box (in atlas pixels), shrunk to fit"""
    x0, y0, x1, y1 = [v * S for v in box]; s = y1 - y0
    while True:
        ft = font(f, s); w = d.textlength(t, font=ft)
        if w <= (x1 - x0) or s < 8: break
        s -= 1
    b = d.textbbox((0, 0), t, font=ft); px, py = (x0 + x1 - w) / 2, (y0 + y1 - (b[3] - b[1])) / 2 - b[1]
    if shade: d.text((px + S, py + S), t, font=ft, fill=shade)
    d.text((px, py), t, font=ft, fill=col)


# ---- the lobby mural: green and red drape over a black ground (photo Jul 2024). Our own painting.
src = os.path.join(HERE, 'mural_src.png')
if os.path.exists(src):
    m = Image.open(src).convert('RGB'); k = 512 / 432
    w, h = m.size; cw, ch = (w, int(w / k)) if w / h < k else (int(h * k), h)
    m = m.crop(((w - cw) // 2, (h - ch) // 2, (w + cw) // 2, (h + ch) // 2)).resize((1024, 864), Image.LANCZOS)
    a = np.asarray(m).astype(float); wear = noise(1024, 864, 24, 3, 4); a = a * .93 + 4; a[wear > .80] = a[wear > .80] * .9 + 22
    m = Image.fromarray(np.clip(a, 0, 255).astype('uint8'))
else:
    W, H = 1024, 864; y, x = np.mgrid[0:H, 0:W]; a = np.zeros((H, W, 3)) + np.array((34, 32, 33)); a += (noise(W, H, 90, 5) - .5)[..., None] * 16
    e1 = 270 - 120 * (y / H) ** 1.5 * (1 - y / H * .3); e2 = 640 - 480 * np.clip(y / 520, 0, 1) ** 1.7
    fold = .75 + .35 * np.sin((x + y * .25) / 26) * np.exp(-y / 900); red = (x > e1) & (x < e2) & (y < 520)
    a[red] = np.array((128, 30, 36)) * fold[red][:, None]; g = x < e1; a[g] = np.array((28, 74, 66)) * fold[g][:, None]
    fl = y > 760 - .1 * x * 0; a[fl] = a[fl] * .4 + np.array((36, 92, 78)) * .6
    m = Image.fromarray(np.clip(a, 0, 255).astype('uint8'))
put('mural', 0, 0, m)

# ---- twelve shop signs (names made up; the green one with gold letters and the white one with blue and red are how the real ones look)
NAMES = ['PAN THAZIN', 'NGWE SAN', 'MYA NANDAR', 'SHWE LET SAUNG', 'PADAMYAR LANN', 'KYAUK SEIN GYI', 'SEIN GAMONE', 'NILAR MYAING', 'PULEH THWE', 'THAZIN MYAY', 'YADANAR SWE', 'MOGOK THAR']
STY = [((8, 62, 34), (226, 186, 70), (30, 160, 62)), ((238, 240, 242), (28, 40, 120), None), ((238, 240, 242), (24, 92, 56), None)]
for i, n in enumerate(NAMES):
    bg, fg, low = STY[[0, 1, 0, 2, 0, 1, 0, 0, 1, 0, 2, 0][i]]; im = new(256, 72, bg); d = ImageDraw.Draw(im)
    if low: d.rectangle((0, 44 * S, 256 * S, 72 * S), fill=low)
    words(d, (12, 7, 244, 42), n, 'georgiab.ttf', fg, tuple(int(v * .45) for v in bg) if low else None)
    words(d, (44, 47, 212, 67), 'Gems & Jewellery', 'georgiab.ttf', (232, 206, 84) if low else (184, 30, 40), (10, 70, 26) if low else None)
    d.rectangle((0, 0, 256 * S - 1, 72 * S - 1), outline=(196, 200, 204), width=3 * S)
    put('sign%d' % (i + 1), 512 + 256 * (i % 2), 72 * (i // 2), im)

# ---- the floor plan board (photo Jul 2024: gold letters on black)
im = new(320, 216, (30, 27, 28)); d = ImageDraw.Draw(im); g, gd = (212, 184, 96), (12, 10, 10)
words(d, (18, 16, 302, 46), 'MYANMA GEMS MUSEUM', 'arialbd.ttf', g, gd); words(d, (100, 58, 220, 80), 'FLOOR PLAN', 'arialbd.ttf', g, gd)
for k, (a, b) in enumerate((('GROUND FLOOR', 'Gems & Jewellery Shops'), ('FIRST FLOOR', 'Gems & Jewellery Shops'), ('SECOND FLOOR', 'Gems & Jewellery Shops'), ('TOP FLOOR', 'GEMS MUSEUM'))):
    y = 98 + k * 27; ft = font('arialbd.ttf', 15.5 * S)
    for x, t, w_ in ((14, a, 122), (142, '-', 10), (156, b, 152)):
        z = 15.5 * S; ft = font('arialbd.ttf', z)
        while d.textlength(t, font=ft) > w_ * S: z -= 1; ft = font('arialbd.ttf', z)
        d.text((x * S + 2, y * S + 2), t, font=ft, fill=gd); d.text((x * S, y * S), t, font=ft, fill=g)
put('board', 0, 432, im)

# ---- the monitor: the entrance seen by the security camera (own drawing)
im = new(192, 112, (150, 178, 190)); d = ImageDraw.Draw(im); q = lambda *p: [(a * S, b * S) for a, b in p]
d.polygon(q((0, 112), (52, 46), (140, 46), (192, 112)), fill=(136, 154, 186)); d.polygon(q((0, 0), (58, 0), (52, 46), (0, 112)), fill=(142, 196, 190)); d.polygon(q((192, 0), (134, 0), (140, 46), (192, 112)), fill=(150, 204, 198))
d.polygon(q((58, 0), (134, 0), (140, 46), (52, 46)), fill=(238, 246, 252)); d.polygon(q((52, 46), (58, 0), (68, 0), (64, 52)), fill=(92, 104, 118)); d.polygon(q((140, 46), (134, 0), (124, 0), (128, 52)), fill=(92, 104, 118))
for k in range(5):
    for (xa, xb) in ((57, 66), (126, 135)): d.line(q((xa, 6 + k * 9), (xb, 9 + k * 9)), fill=(190, 206, 216), width=S)
d.polygon(q((46, 112), (62, 84), (128, 84), (146, 112)), fill=(72, 80, 100)); d.line(q((78, 84), (70, 112)), fill=(92, 100, 120), width=S); d.line(q((112, 84), (120, 112)), fill=(92, 100, 120), width=S)
for sx in (0, 1):                                         # a desk with somebody sitting behind it on each side
    f = lambda *p: q(*[((192 - a) if sx else a, b) for a, b in p]); d.polygon(f((0, 66), (30, 48), (38, 52), (38, 66), (0, 96)), fill=(126, 62, 52)); d.polygon(f((0, 62), (30, 45), (38, 50), (0, 72)), fill=(196, 190, 180))
    d.polygon(f((14, 50), (18, 36), (28, 35), (31, 46)), fill=(226, 232, 238)); X = 167 if sx else 17; d.ellipse([(X * S, 22 * S), ((X + 8) * S, 34 * S)], fill=(58, 46, 44))
im = im.filter(ImageFilter.GaussianBlur(1.6)); d = ImageDraw.Draw(im)
d.text((6 * S, 3 * S), 'CAM 01', font=font('arialbd.ttf', 9 * S), fill=(255, 255, 255)); d.rectangle((0, 0, 192 * S - 1, 112 * S - 1), outline=(14, 14, 16), width=4 * S); put('tv', 320, 432, im)

# ---- two framed pictures of a jade boulder (own drawings)
for k in range(2):
    im = new(96, 104, (150, 122, 84)); d = ImageDraw.Draw(im); d.rectangle((5 * S, 5 * S, 91 * S, 99 * S), fill=(240, 240, 234))
    n = noise(86 * S, 74 * S, 30, 20 + k); rock = tint(n, (108, 168, 140), (176, 214, 192)) if k == 0 else tint(n, (52, 44, 38), (110, 84, 62)); ms = Image.new('L', rock.size, 0); md = ImageDraw.Draw(ms)
    c = [(30, 8), (52, 5), (66, 18), (72, 44), (60, 60), (34, 64), (16, 50), (18, 26)] if k == 0 else [(12, 30), (24, 12), (52, 8), (74, 20), (78, 46), (60, 56), (24, 58), (10, 48)]
    md.polygon([(a * S, b * S) for a, b in c], fill=255); im.paste(rock, (5 * S, 5 * S), ms.filter(ImageFilter.GaussianBlur(2)))
    for i in range(3): d.line((18 * S, (80 + i * 5) * S, (78 - i * 12) * S, (80 + i * 5) * S), fill=(120, 120, 118), width=S)
    put('poster%d' % (k + 1), 320 + 96 * k, 544, im)

# ---- metal lattice in front of old gold curtains (photo Jul 2024: long six-sided links)
w, h = 128 * S, 216 * S; x = np.arange(w) / w; n = noise(w, h, 40, 9); fold = .74 + .2 * np.sin(x * math.pi * 2 * 6) + .06 * np.sin(x * math.pi * 2 * 14 + 1)
cur = np.array((176, 150, 88))[None, None] * (fold[None, :, None] * (.86 + .22 * n[..., None])); im = Image.fromarray(np.clip(cur, 0, 255).astype('uint8')); d = ImageDraw.Draw(im)
def bars(off, col, wd):
    for i in range(-1, 5):                                     # 4 chains of links across, 2 links high
        cx = i * 32 + 16
        for s in (-1, 1):
            p = []
            for k in range(-1, 3): p += [(cx + s * 15.6, k * 108 + 14), (cx + s * 15.6, k * 108 + 62), (cx + s * 5, k * 108 + 78), (cx + s * 5, k * 108 + 106), (cx + s * 15.6, k * 108 + 122)]
            d.line([((a + off) * S, (b + off) * S) for a, b in p], fill=col, width=int(wd * S), joint='curve')
sh = im.copy(); bars(2.2, (84, 68, 42), 2.2); im = Image.blend(sh, im.filter(ImageFilter.GaussianBlur(3)), .75); d = ImageDraw.Draw(im); bars(0, (44, 42, 42), 1.7)
put('lattice', 512, 432, im)

# ---- jade mosaic of the round columns: small upright tiles, pale green to white, some dark (photo Jul 2024)
w, h = 192, 216; im = new(w, h, (206, 214, 206)); d = ImageDraw.Draw(im); C = [(176, 208, 196), (150, 190, 178), (196, 216, 206), (218, 226, 218), (128, 168, 154), (166, 200, 190), (188, 210, 208), (112, 146, 126), (140, 140, 112), (206, 220, 214)]; P = [20, 16, 20, 18, 7, 16, 14, 3, 1.2, 18]
for i in range(16):
    off = random.random() * 24
    for j in range(-1, 10):
        c = np.array(random.choices(C, P)[0]) + rng.integers(-7, 8); y0 = j * 24 + off
        for yy in (y0, y0 - 216, y0 + 216): d.rectangle(((i * 12 + .7) * S, (yy + .7) * S, (i * 12 + 11.3) * S, (yy + 23.2) * S), fill=tuple(int(v) for v in c))
n = noise(w * S, h * S, 14, 31, 3); a = np.asarray(im) * (.9 + .2 * n[..., None]); put('mosaic', 640, 432, Image.fromarray(np.clip(a, 0, 255).astype('uint8')))

# ---- a leaf of the cane folding screen (photo Jun 2026)
w, h = 96, 216; im = new(w, h, (88, 60, 38)); d = ImageDraw.Draw(im); cane = (150, 104, 62)
for y0, y1 in ((26, 104), (118, 206)):
    d.rounded_rectangle((20 * S, y0 * S, 76 * S, y1 * S), 26 * S, fill=(112, 84, 56))
    for k in range(-20, 40): d.line(((20 + k * 5) * S, y0 * S, (20 + k * 5 + 60) * S, y1 * S), fill=(134, 102, 68), width=S); d.line(((76 - k * 5) * S, y0 * S, (16 - k * 5) * S, y1 * S), fill=(92, 66, 42), width=S)
    d.rounded_rectangle((18 * S, (y0 - 2) * S, 78 * S, (y1 + 2) * S), 27 * S, outline=cane, width=4 * S)
    for a, b in ((8, y0), (88, y0), (8, y1 - 8), (88, y1 - 8)): d.ellipse(((a - 7) * S, b * S, (a + 7) * S, (b + 14) * S), outline=cane, width=2 * S); d.ellipse(((a - 3) * S, (b + 4) * S, (a + 3) * S, (b + 10) * S), fill=(48, 32, 22))
for a in (0, 91): d.rectangle((a * S, 0, (a + 5) * S, h * S), fill=(120, 80, 48))
for b in (0, 12, 108, 211): d.rectangle((0, b * S, w * S, (b + 4) * S), fill=(120, 80, 48))
im = im.filter(ImageFilter.GaussianBlur(.8)); put('cane', 832, 432, im)
im = tint(noise(96 * S, 216 * S, 50, 88), (60, 52, 44), (74, 64, 54)); put('spare', 928, 432, im)

# ---- trays: rings in slots; loose stones in little white boxes with labels; jade (photos 2017, 2019, 2023, 2026)
GEM = [(176, 18, 48), (24, 60, 168), (22, 132, 78), (226, 160, 34), (150, 88, 196), (120, 190, 60), (214, 96, 130), (70, 170, 190)]
def gemdot(d, x, y, r, c):
    d.ellipse(((x - r) * S, (y - r * .85) * S, (x + r) * S, (y + r * .85) * S), fill=c, outline=tuple(int(v * .5) for v in c)); lt = tuple(min(255, v + 90) for v in c)
    d.polygon([((x - r * .5) * S, (y - r * .1) * S), ((x - r * .1) * S, (y - r * .6) * S), ((x + r * .2) * S, (y - r * .2) * S)], fill=lt)
def rings(w, h, nx, ny, cols, bg=(240, 240, 238)):
    im = new(w, h, bg); d = ImageDraw.Draw(im); a, b = w / nx, h / ny
    for j in range(ny):
        d.rectangle((0, (j * b + b * .62) * S, w * S, (j * b + b * .82) * S), fill=tuple(int(v * .86) for v in bg))
        for i in range(nx):
            x, y = (i + .5) * a, (j + .42) * b; r = min(a, b) * .22; d.ellipse(((x - r * 1.1) * S, (y - r * .2) * S, (x + r * 1.1) * S, (y + r * 2) * S), outline=(196, 158, 78) if (i + j) % 3 else (176, 182, 190), width=2 * S); gemdot(d, x, y - r * .1, r * .8, cols[(i * 3 + j * 5) % len(cols)])
    d.rectangle((0, 0, w * S - 1, h * S - 1), outline=(252, 252, 252), width=4 * S); return im
def boxes(w, h, nx, ny, cols, bg=(228, 226, 214)):
    im = new(w, h, (250, 250, 250)); d = ImageDraw.Draw(im); a, b = w / nx, h / ny
    for j in range(ny):
        for i in range(nx):
            x, y = i * a, j * b; d.rectangle(((x + 2.5) * S, (y + 2.5) * S, (x + a - 2.5) * S, (y + b - 2.5) * S), fill=(206, 206, 204)); d.rectangle(((x + 4) * S, (y + 4) * S, (x + a - 3) * S, (y + b - 3) * S), fill=bg)
            c = cols[(i + j * 2) % len(cols)]; k = 1 + (i * j) % 3
            for t in range(k): gemdot(d, x + a / 2 + (t - (k - 1) / 2) * a * .2, y + b * .42, min(a, b) * (.17 if k == 1 else .1), c)
            d.rectangle(((x + a * .28) * S, (y + b * .74) * S, (x + a * .72) * S, (y + b * .84) * S), fill=(150, 150, 146))
    return im
def jade(w, h):
    im = new(w, h, (236, 238, 234)); d = ImageDraw.Draw(im); J = [(96, 168, 112), (150, 200, 160), (206, 224, 206), (54, 130, 78), (182, 170, 206)]
    for i in range(4):
        x, y, r = 20 + i * 40, 28, 15; c = J[i % 5]; d.ellipse(((x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S), outline=c, width=6 * S); d.arc(((x - r + 1) * S, (y - r + 1) * S, (x + r - 2) * S, (y + r - 2) * S), 200, 260, fill=(255, 255, 255), width=2 * S)
    for j in range(3):
        for i in range(9): gemdot(d, 14 + i * 16.5, 60 + j * 20, 6, J[(i * 2 + j) % 5])
    d.rectangle((0, 0, w * S - 1, h * S - 1), outline=(252, 252, 252), width=4 * S); return im
put('trayA', 0, 648, rings(160, 120, 7, 5, GEM)); put('trayB', 160, 648, boxes(160, 120, 5, 4, [(150, 88, 196), (120, 190, 60), (226, 160, 34), (214, 96, 130), (70, 170, 190)]))
put('trayC', 320, 648, jade(160, 120)); put('trayD', 480, 648, boxes(160, 120, 4, 3, [(176, 18, 48), (24, 60, 168), (176, 18, 48), (22, 132, 78)]))
im = new(128, 56, (30, 30, 34)); d = ImageDraw.Draw(im)
for i in range(16):
    c = [(214, 90, 60), (240, 236, 224), (70, 150, 96), (150, 88, 196), (40, 40, 44), (226, 170, 60)][i % 6]
    for j in range(9): d.ellipse(((i * 8 + 1) * S, (j * 6.4) * S, (i * 8 + 7) * S, (j * 6.4 + 6) * S), fill=tuple(int(v * (.8 + .25 * random.random())) for v in c) if max(c) < 200 else c)
put('bracelets', 640, 648, im)
im = new(128, 64, (222, 224, 222)); d = ImageDraw.Draw(im)
for k in range(9): d.rectangle((6 * S, (5 + k * 6.4) * S, 122 * S, (8 + k * 6.4) * S), fill=(128, 132, 132))
put('grille', 640, 704, im)
w, h = 64, 120; im = new(w, h, (60, 60, 60)); d = ImageDraw.Draw(im); BC = [(60, 150, 96), (236, 230, 214), (206, 108, 44), (118, 178, 150), (40, 46, 50), (170, 40, 60), (222, 176, 80), (134, 98, 190)]
for i in range(8):
    for j in range(20): c = np.array(BC[i]) * (.78 + .3 * random.random()); d.ellipse(((i * 8) * S, (j * 6) * S, (i * 8 + 8) * S, (j * 6 + 6) * S), fill=tuple(int(min(255, v)) for v in c))
put('beads', 768, 648, im)
im = tint(noise(64 * S, 60 * S, 18, 77), (34, 84, 36), (92, 146, 60)); put('leaf', 832, 648, im)
im = new(64, 60, (150, 60, 44)); put('spare2', 832, 708, im)
put('white', 896, 648, new(64, 60, (255, 255, 255))); put('spare3', 896, 708, new(64, 60, (255, 255, 255))); put('spare4', 960, 648, new(64, 120, (200, 200, 200)))

# ---- red-brown varnished wood, straight grain (posts, board, planks, trims: photo Jul 2024)
w, h = 192 * S, 256 * S; g = noise(w, h, 9, 41, 3); y = np.arange(h) / h; long = np.stack([np.interp((y * 14 + i * 0) % 14, np.arange(15), np.append(v := rng.random(14), v[0])) for i in range(1)], 0)[0]
col = noise(w, 8, 6, 42, 3)[0]; grain = .55 * col[None] + .25 * noise(w, h, 60, 43, 2) + .2 * noise(w, h, 5, 44, 2); put('wood', 0, 768, tint(grain, (196, 178, 168), (255, 252, 248)))
# ---- the grooved dark front of the counters (photo Jul 2024: ribs about 2.5 cm apart)
w = 128 * S; x = (np.arange(w) / w * 40) % 1; rib = np.where(x < .34, .52, 1) * (.92 + .16 * np.sin(np.clip((x - .34) / .66, 0, 1) * math.pi)); n = noise(w, w, 40, 45, 3); col = noise(w, 6, 5, 46, 2)[0]
put('ribs', 192, 768, tint(np.clip(rib[None] * (.72 + .3 * n) * (.8 + .4 * col[None]), 0, 1.1), (18, 14, 12), (112, 86, 62)))
# ---- carved scroll work (board frame, lotus bands): leaves turning up and down
def carve(w, h, n, lo, hi):
    q = 3; im = Image.new('L', (w * S * q, h * S * q), 70); d = ImageDraw.Draw(im); p = w * S * q / n; H = h * S * q
    for i in range(-1, n + 1):
        cx = (i + .5) * p; s = 1 if i % 2 else -1
        for k in range(26):
            t = k / 25 * 4.6; r = p * .44 * (1 - k / 32); X = cx + math.cos(t + (0 if s > 0 else math.pi)) * r; Y = H / 2 + math.sin(t + (0 if s > 0 else math.pi)) * r * min(1, H / p * 1.02); z = p * .085 * (1.3 - k / 40)
            d.ellipse((X - z, Y - z, X + z, Y + z), fill=int(150 + 100 * k / 26))
        for k in range(5):
            a = (k / 4 - .5) * 2.2 + (math.pi / 2 if s > 0 else -math.pi / 2); X, Y = cx + p * .5, H / 2 - s * H * .1; d.polygon([(X, Y), (X + math.cos(a - .2) * p * .34, Y + math.sin(a - .2) * H * .36), (X + math.cos(a) * p * .4, Y + math.sin(a) * H * .42), (X + math.cos(a + .2) * p * .34, Y + math.sin(a + .2) * H * .36)], fill=205)
    im = im.filter(ImageFilter.GaussianBlur(4)); e = np.asarray(im).astype(float); gy = np.gradient(e, axis=0) - .5 * np.gradient(e, axis=1); a = Image.fromarray(np.clip(e / 255 * 150 + 60 + gy * 7, 0, 255).astype('uint8')).resize((w * S, h * S), Image.LANCZOS)
    v = np.asarray(a) / 255.; return tint(v, lo, hi)
put('carve', 192, 896, carve(320, 64, 10, (70, 24, 18), (214, 118, 92))); put('gilt', 192, 960, carve(320, 64, 10, (92, 56, 14), (255, 214, 104)))
# ---- blossom of the potted trees: small pink and orange flowers between leaves
im = tint(noise(128 * S, 128 * S, 12, 51), (40, 56, 30), (84, 100, 52)); d = ImageDraw.Draw(im)
for i in range(210):
    X, Y = random.random() * 128, random.random() * 128; c = random.choice([(214, 132, 104), (226, 160, 132), (196, 108, 88), (150, 160, 86), (232, 178, 150)]); r = 2 + random.random() * 2.2
    for ox in (-128, 0, 128):
        for oy in (-128, 0, 128): d.ellipse(((X + ox - r) * S, (Y + oy - r) * S, (X + ox + r) * S, (Y + oy + r) * S), fill=c); d.ellipse(((X + ox - r * .3) * S, (Y + oy - r * .3) * S, (X + ox + r * .3) * S, (Y + oy + r * .3) * S), fill=tuple(int(v * .7) for v in c))
put('blossom', 320, 768, im)
# ---- rough-cast wall between the wood trims (photo Oct 2019)
n = noise(128 * S, 128 * S, 3.2, 61, 2); e = np.gradient(n, axis=0) * 1.5; put('plaster', 448, 768, tint(np.clip(.72 + e + (noise(128 * S, 128 * S, 50, 62) - .5) * .2, 0, 1), (206, 200, 184), (255, 254, 248)))
put('spare5', 576, 768, new(64, 128, (120, 90, 60)))
# ---- panelled wooden door and the glazed cabinet at the back wall (photo Jun 2026)
def door(glass):
    im = tint(np.tile(noise(128 * S, 8, 6, 71)[0], (256 * S, 1)), (74, 34, 22), (112, 56, 38)); d = ImageDraw.Draw(im)
    def pan(x0, y0, x1, y1, f):
        d.rectangle((x0 * S, y0 * S, x1 * S, y1 * S), fill=(48, 20, 14)); d.rectangle(((x0 + 2) * S, (y0 + 2) * S, x1 * S, y1 * S), fill=(132, 72, 50)); d.rectangle(((x0 + 2) * S, (y0 + 2) * S, (x1 - 2) * S, (y1 - 2) * S), fill=f)
    for x0, x1 in ((10, 60), (68, 118)):
        if glass: pan(x0, 12, x1, 150, (20, 20, 24)); pan(x0, 164, x1, 244, (92, 44, 30)); d.polygon([(a * S, b * S) for a, b in ((x0 + 8, 146), (x0 + 30, 16), (x0 + 40, 16), (x0 + 18, 146))], fill=(38, 40, 46))
        else:
            for y0, y1 in ((12, 84), (94, 166), (176, 244)): pan(x0, y0, x1, y1, (92, 44, 30))
    d.rectangle((63.4 * S, 0, 64.6 * S, 256 * S), fill=(30, 12, 8)); return im
put('door', 640, 768, door(False)); put('cabinet', 768, 768, door(True))
# ---- small plates
def plate(name, x, y, w, h, bg, lines, fg, f='georgiab.ttf', rim=None):
    im = new(w, h, bg); d = ImageDraw.Draw(im); k = h / len(lines)
    if rim: d.rectangle((0, 0, w * S - 1, h * S - 1), outline=rim, width=2 * S)
    for i, t in enumerate(lines): words(d, (6, i * k + k * .16, w - 6, i * k + k * .84), t, f, fg)
    put(name, x, y, im)
plate('deskA', 896, 768, 128, 40, (36, 28, 24), ['JEWELLERY SHOP'], (222, 190, 104), rim=(150, 96, 60)); plate('deskB', 896, 808, 128, 40, (36, 28, 24), ['VIP MEMBERSHIP'], (222, 190, 104), rim=(150, 96, 60))
plate('title', 896, 848, 128, 28, (150, 158, 160), ["MOTHER MYANMAR'S GLORIOUS", 'GIFT OF LOVE'], (26, 28, 30), 'arialbd.ttf'); plate('heart', 896, 876, 128, 36, (240, 236, 224), ['THE LEGENDS HEART', 'NOT FOR SALE'], (70, 48, 24))
plate('number', 896, 912, 64, 48, (170, 22, 30), ['12'], (255, 255, 255), 'arialbd.ttf'); put('paper', 960, 912, new(64, 48, (244, 242, 234)))
put('metal', 896, 960, tint(noise(128 * S, 64 * S, 30, 81), (196, 200, 204), (222, 226, 228))); put('screen', 512, 896, tint(noise(128 * S, 128 * S, 30, 82), (60, 40, 28), (74, 50, 34)))

A = A.resize((1024, 1024), Image.LANCZOS); A.save(os.path.join(OUT, 'gems_atlas.png'), optimize=True); json.dump(R, open(os.path.join(HERE, 'atlas.json'), 'w'), indent=0)

# ---- tiling maps (the mesh corner colours give the green, pink and brown)
def terrazzo(n=512, count=9000):
    k = 2; im = Image.new('L', (n * k, n * k), 150); d = ImageDraw.Draw(im); g = random.Random(5)
    for i in range(count):
        x, y = g.random() * n * k, g.random() * n * k; r = g.choice([2.2, 3, 3.8, 4.6, 6]) * k * .5 * 1.25; v = g.choice([206, 222, 236, 246, 180, 196, 120, 104]); a0 = g.random() * 6.3; m = g.choice([4, 5, 6])
        p = [(math.cos(a0 + t * 2 * math.pi / m) * r * (.75 + .5 * g.random()), math.sin(a0 + t * 2 * math.pi / m) * r * (.75 + .5 * g.random())) for t in range(m)]
        for ox in (-n * k, 0, n * k):
            for oy in (-n * k, 0, n * k):
                if -20 < x + ox < n * k + 20 and -20 < y + oy < n * k + 20: d.polygon([(x + ox + a, y + oy + b) for a, b in p], fill=v)
    a = np.asarray(im.resize((n, n), Image.LANCZOS)).astype(float) * (.95 + .1 * noise(n, n, 120, 90, 3)); return Image.fromarray(np.clip(a * 1.12, 0, 255).astype('uint8')).convert('RGB')
terrazzo().save(os.path.join(OUT, 'gems_terrazzo.png'), optimize=True)
n = 512; m = .5 * noise(n, n, 64, 91, 4) + .3 * noise(n, n, 18, 92, 3) + .2 * noise(n, n, 5, 93, 2); m = (m - m.min()) / (m.max() - m.min()); a = np.asarray(tint(m, (150, 138, 136), (255, 250, 250))).astype(float)
v = np.abs(noise(n, n, 90, 94, 3) - .5); a[v < .006] = a[v < .006] * .86 + 34                       # thin pale veins
for i in (0, 256): a[i:i + 1] *= .7; a[:, i:i + 1] *= .7
Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save(os.path.join(OUT, 'gems_granite.png'), optimize=True)
n = 512; a = np.full((n, n), 238.) + (noise(n, n, 5, 95, 2) - .5) * 12                               # two ceiling tiles of 1.2 x 0.6 m
for i in range(n):
    e = min(i % 256, 255 - i % 256)
    if e < 5: a[i] *= (.62, .74, .9, 1.02, 1.03)[e]
    e = min(i, 511 - i)
    if e < 5: a[:, i] *= (.62, .74, .9, 1.02, 1.03)[e]
Image.fromarray(np.clip(a, 0, 255).astype('uint8')).convert('RGB').save(os.path.join(OUT, 'gems_ceiling.png'), optimize=True)
r = 62 + (noise(256, 256, 40, 96, 3) - .5) * 46; Image.fromarray(np.clip(r, 0, 255).astype('uint8')).save(os.path.join(OUT, 'gems_rough.png'), optimize=True)

"""The made-up banknote's two sides: python tools/guns/hands/note_art.py  -> note.png, bundle_side.png (textures for art.py).
Our own: a kite in a rosette, "100", no country, no person, no real money's layout."""
import os, math
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
D = os.path.dirname(os.path.abspath(__file__)); S = 2; W, H = 1024 * S, 448 * S
def font(size, bold=True):
    for f in ('georgiab.ttf' if bold else 'georgia.ttf', 'timesbd.ttf', 'arialbd.ttf'):
        try: return ImageFont.truetype(f, size * S)
        except OSError: pass
paper, ink, soft = (214, 226, 200), (24, 78, 52), (112, 152, 118)
im = Image.new('RGB', (W, H), paper); d = ImageDraw.Draw(im, 'RGBA')
yy, xx = np.mgrid[0:H, 0:W]; wash = np.asarray(im, float); k = np.exp(-((xx - W * .5) / (W * .3)) ** 2 - ((yy - H * .5) / (H * .6)) ** 2)[..., None]
im = Image.fromarray(np.clip(wash * (1 - .16 * k) + np.array([120, 190, 140]) * .16 * k, 0, 255).astype('uint8')); d = ImageDraw.Draw(im, 'RGBA')
def curve(f, n, w, c):
    p = [f(i / n) for i in range(n + 1)]; d.line(p, fill=c, width=w, joint='curve')
for j in range(26):       # the fine waves behind everything
    curve(lambda t, j=j: (t * W, H * (.06 + .035 * j) + 16 * S * math.sin(t * 18 + j * .5) * math.sin(t * 3.1)), 500, S, soft + (120,))
def rosette(cx, cy, R, a, n, m, c, w=S):
    for j in range(m):
        ph = j * 2 * math.pi / m / n
        curve(lambda t: (cx + R * (1 + a * math.cos(n * 2 * math.pi * t + ph * n)) * math.cos(2 * math.pi * t), cy + R * (1 + a * math.cos(n * 2 * math.pi * t + ph * n)) * math.sin(2 * math.pi * t)), 720, w, c)
for R, a, n in ((150, .10, 24), (118, .16, 18), (84, .2, 12)): rosette(W / 2, H / 2, R * S, a, n, 6, ink + (170,))
d.ellipse([W / 2 - 74 * S, H / 2 - 74 * S, W / 2 + 74 * S, H / 2 + 74 * S], fill=(226, 236, 214, 255), outline=ink, width=4 * S)
kx, ky = W / 2, H / 2 - 6 * S          # the kite (the mark on our first gun)
P = [(kx, ky - 56 * S), (kx + 36 * S, ky - 8 * S), (kx, ky + 46 * S), (kx - 36 * S, ky - 8 * S)]
d.polygon(P, fill=ink); d.line([P[0], P[2]], fill=(226, 236, 214), width=3 * S); d.line([P[1], P[3]], fill=(226, 236, 214), width=3 * S)
curve(lambda t: (kx + 9 * S * math.sin(t * 9), ky + 46 * S + t * 24 * S), 40, 3 * S, ink)
for cx in (W * .16, W * .84): rosette(cx, H * .5, 74 * S, .22, 10, 5, ink + (110,))
for b, w in ((14, 7), (28, 2), (36, 2)): d.rectangle([b * S, b * S, W - b * S, H - b * S], outline=ink, width=w * S)
def word(t, x, y, s, c=ink, halo=True):
    f = font(s); bb = d.textbbox((0, 0), t, font=f); p = (x - (bb[2] + bb[0]) / 2, y - (bb[3] + bb[1]) / 2)
    d.text(p, t, font=f, fill=c, stroke_width=(7 * S if halo else 0), stroke_fill=(222, 233, 210))
word('100', W * .16, H * .5, 104); word('100', W * .84, H * .5, 104)
for x, y in ((.075, .17), (.925, .17), (.075, .83), (.925, .83)): word('100', W * x, H * y, 42)
word('MYANMAR CITY', W / 2, H * .125, 34, halo=True); word('ONE HUNDRED', W / 2, H * .88, 32)
rng = np.random.default_rng(3); a = np.asarray(im.resize((1024, 448), Image.LANCZOS), float) + rng.normal(0, 2.2, (448, 1024, 1))
Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save(os.path.join(D, 'note.png'))
row = rng.normal(0, 1, (256, 1)); row = row * 13 + rng.normal(0, 4, (256, 512)); base = np.array([196, 210, 184])   # the edges of a hundred notes
side = np.clip(base[None, None] + row[..., None] - (np.arange(256) % 9 == 0)[:, None, None] * 34, 0, 255).astype('uint8'); Image.fromarray(side).filter(ImageFilter.GaussianBlur(.5)).save(os.path.join(D, 'bundle_side.png'))
print('ok')

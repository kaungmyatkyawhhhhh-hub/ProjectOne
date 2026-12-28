"""python compare.py <gun>: the renders with a phone's grain, sharpening and jpeg, next to the real photos (build/guns28/refs_long) -> compare.jpg"""
import sys, os, io, numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..')); n = sys.argv[1]; O = os.path.join(R, 'build', 'guns28', n); REF = os.path.join(R, 'build', 'guns28', 'refs_long')
PAIR = dict(padauk=(('_bench', 'rifle_bench'), ('_close', 'rifle_close')), monsoon=(('_bench', 'pump_table'), ('_close', 'rifle_close')), cicada=(('_bench', 'smg_floor'), ('_close', 'rifle_close')))[n]
def phone(p):
    a = np.asarray(Image.open(p).convert('RGB')).astype(np.float32); h, w = a.shape[:2]; r = np.random.default_rng(3); g = r.normal(0, 1, (h, w, 1)) * 3.2 + r.normal(0, 1, (h, w, 3)) * 1.6; y, x = np.mgrid[-1:1:h * 1j, -1:1:w * 1j]; a = a * (1 - .16 * (x * x + y * y)[..., None] ** 1.3) + g
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(.6)).filter(ImageFilter.UnsharpMask(1.4, 60, 2)); im.save(p.replace('_', 'photo_').replace('.png', '.jpg'), quality=90); return im
W = 760; rows = []
for a, b in PAIR:
    if not os.path.exists(os.path.join(O, a + '.png')): continue
    A = phone(os.path.join(O, a + '.png')); B = Image.open(os.path.join(REF, b + '.jpg')).convert('RGB'); h = lambda i: int(W * i.height / i.width); rows.append((A.resize((W, h(A)), Image.LANCZOS), B.resize((W, h(B)), Image.LANCZOS)))
H = sum(max(a.height, b.height) + 34 for a, b in rows); S = Image.new('RGB', (W * 2 + 10, H), (24, 24, 26)); d = ImageDraw.Draw(S); f = ImageFont.load_default(size=18); y = 0
for a, b in rows: d.text((8, y + 7), 'OURS (the .glb with its 1024 pictures)', (240, 240, 240), f); d.text((W + 18, y + 7), 'REAL PHOTO', (240, 240, 240), f); S.paste(a, (0, y + 34)); S.paste(b, (W + 10, y + 34)); y += max(a.height, b.height) + 34
S.save(os.path.join(O, 'compare.jpg'), quality=92); print(S.size)

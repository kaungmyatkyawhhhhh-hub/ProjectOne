"""Item icon from a magenta-keyed Studio shot: transparent cut-out + thick navy outline (house icon style), no background.
(29 Nov, review ITEMS-1: "make the icons match the actual remodelled items") the hotbar / shop / offer pictures of the held
supplements are re-shot from the new low-poly models so the picture and the thing in your hand are the same.
usage: python make_item_icon.py shot.jpg out.png [x0,y0,x1,y1] [size]
"""
import sys
import numpy as np
from PIL import Image, ImageFilter
from scipy.ndimage import label

src, out = sys.argv[1:3]
box = tuple(int(v) for v in sys.argv[3].split(",")) if len(sys.argv) > 3 else None
S = int(sys.argv[4]) if len(sys.argv) > 4 else 512
im = np.asarray(Image.open(src).convert("RGB").crop(box) if box else Image.open(src).convert("RGB")).astype(float)
r, g, b = im[..., 0], im[..., 1], im[..., 2]
# same key as make_shop_card.py: magenta incl. dark shadowed magenta and light pink gaps
key = np.clip(((np.minimum(r, b) - g) - 25) / 45, 0, 1) * (g < 0.25 * np.minimum(r, b))
key = np.maximum(key, ((r - g > 50) & (b - g > 50) & (np.abs(r - b) < 70) & (np.minimum(r, b) > 200)).astype(float))
im[..., 0] = np.where(key > 0.05, np.minimum(r, g + (r - g) * (1 - key)), r)
im[..., 2] = np.where(key > 0.05, np.minimum(b, g + (b - g) * (1 - key)), b)
a = Image.fromarray(((1 - key) * 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(3))
a = a.point(lambda v: 255 if v > 128 else 0).filter(ImageFilter.MinFilter(3))
lab, n = label(np.asarray(a) > 0)
if n > 1:  # keep the item, drop specks
    sizes = np.bincount(lab.ravel())[1:]
    keep = [i + 1 for i, s in enumerate(sizes) if s > sizes.max() * 0.02]
    a = Image.fromarray((np.isin(lab, keep) * 255).astype(np.uint8))
fig = Image.fromarray(im.astype(np.uint8)).convert("RGBA")
fig.putalpha(a.filter(ImageFilter.GaussianBlur(0.6)))
fig = fig.crop(a.getbbox())
pad = int(S * 0.09)
k = min((S - 2 * pad) / fig.width, (S - 2 * pad) / fig.height)
fig = fig.resize((max(1, int(fig.width * k)), max(1, int(fig.height * k))), Image.LANCZOS)
canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))
x0, y0 = (S - fig.width) // 2, (S - fig.height) // 2
canvas.alpha_composite(fig, (x0, y0))
# thick navy outline: dilate the alpha
al = canvas.getchannel("A").point(lambda v: 255 if v > 60 else 0)
ring = al.filter(ImageFilter.MaxFilter(15)).filter(ImageFilter.GaussianBlur(1.2))
outline = Image.new("RGBA", (S, S), (16, 22, 44, 0))
outline.putalpha(ring)
outline.alpha_composite(canvas)
outline.save(out)
assert outline.getchannel("A").getextrema()[1] == 255 and outline.getpixel((0, 0))[3] == 0, "empty or no transparency"
print("ok", out)

"""Starter Pack offer art (7 Dec 2026): hero cluster from the cut content icons, light rays, pedestal.
Run: python -I make_art.py  -> out/hero_cluster.png, out/rays.png, out/pedestal.png, preview.png"""
import os, math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
H = os.path.dirname(os.path.abspath(__file__)); O = os.path.join(H, "out")
def L(n): return Image.open(os.path.join(O, n)).convert("RGBA")
def trim(im):
    return im.crop(im.getbbox())
roll, coins, shakes = trim(L("roll.png")), trim(L("coins.png")), trim(L("shakes.png"))
W, Ht = 900, 600
c = Image.new("RGBA", (W, Ht), (0, 0, 0, 0))
def put(im, h, cx, cy):
    s = h / im.height; im2 = im.resize((round(im.width * s), round(h)), Image.LANCZOS)
    c.alpha_composite(im2, (round(cx - im2.width / 2), round(cy - im2.height / 2)))
put(roll, 400, 450, 215)      # the roll token: back, centre, biggest (the headline item)
put(coins, 300, 230, 410)     # coins front left
put(shakes, 320, 680, 405)    # shakes front right
c = c.crop(c.getbbox())
pad = 12; out = Image.new("RGBA", (c.width + 2 * pad, c.height + 2 * pad)); out.alpha_composite(c, (pad, pad))
out.save(os.path.join(O, "hero_cluster.png")); print("cluster", out.size)

# light rays: 10 soft white wedges from the centre, fading out radially (tint with ImageColor3)
S = 512; y, x = np.mgrid[0:S, 0:S]; dx, dy = x - S / 2 + 0.5, y - S / 2 + 0.5
r = np.hypot(dx, dy) / (S / 2); a = np.arctan2(dy, dx)
wedge = (0.5 + 0.5 * np.cos(a * 10)) ** 6
fall = np.clip(1 - r, 0, 1) ** 1.6 * np.clip(r / 0.12, 0, 1)
alpha = (wedge * fall * 255).astype(np.uint8)
im = Image.fromarray(np.dstack([np.full((S, S), 255, np.uint8)] * 3 + [alpha]), "RGBA").filter(ImageFilter.GaussianBlur(2))
im.save(os.path.join(O, "rays.png"))

# soft radial glow (core bright, smooth falloff)
g = (np.clip(1 - r, 0, 1) ** 2.2 * 255).astype(np.uint8)
Image.fromarray(np.dstack([np.full((S, S), 255, np.uint8)] * 3 + [g]), "RGBA").save(os.path.join(O, "glow.png"))

# pedestal: a dark steel disc seen from the front (top ellipse + side band), gold rim on the top edge
PW, PH = 640, 200; p = Image.new("RGBA", (PW, PH)); d = ImageDraw.Draw(p)
top = (20, 20, PW - 20, 120)
d.rectangle((20, 70, PW - 20, 160), fill=(30, 33, 40, 255))
d.ellipse((20, 110, PW - 20, 190), fill=(22, 25, 31, 255))
for i in range(40):  # side band shading: lighter in the middle
    t = i / 39; col = tuple(int(v) for v in (np.array([30, 33, 40]) * (1 - 0.5 * abs(t - 0.5) * 2) + np.array([60, 66, 78]) * (0.5 - abs(t - 0.5))))
d.ellipse((14, 14, PW - 14, 126), fill=(255, 210, 91, 255))      # gold rim
d.ellipse((24, 22, PW - 24, 118), fill=(69, 75, 85, 255))        # top face #454B55
d.ellipse((60, 34, PW - 60, 106), fill=(58, 63, 72, 255))
hl = Image.new("L", (PW, PH)); ImageDraw.Draw(hl).ellipse((120, 36, PW - 120, 80), fill=70)
p.alpha_composite(Image.merge("RGBA", (Image.new("L", (PW, PH), 255),) * 3 + (hl.filter(ImageFilter.GaussianBlur(14)),)))
d = ImageDraw.Draw(p); d.arc((20, 110, PW - 20, 190), 0, 180, fill=(10, 12, 16, 255), width=4)
p.save(os.path.join(O, "pedestal.png"))

# preview on dark
pv = Image.new("RGBA", (1100, 420), (16, 19, 25, 255))
ry = Image.open(os.path.join(O, "rays.png")).resize((400, 400)); tint = Image.new("RGBA", ry.size, (255, 180, 45, 0)); tint.putalpha(ry.getchannel("A").point(lambda v: v * 0.5))
pv.alpha_composite(tint, (20, 10)); pv.alpha_composite(out.resize((360, round(360 * out.height / out.width))), (40, 120))
pv.alpha_composite(p.resize((320, 100)), (500, 250))
pv.convert("RGB").save(os.path.join(H, "preview.png"))

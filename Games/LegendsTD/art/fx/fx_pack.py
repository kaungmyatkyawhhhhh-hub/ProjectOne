# glow, sheets and one preview picture from the renders of fx.py
import os
from PIL import Image, ImageFilter, ImageChops
R = "raw/"; os.makedirs("out", exist_ok=True)
def white(a): # white shape with this alpha, colour also outside the shape: no dark edge in Roblox
    im = Image.new("RGBA", a.size, (255, 255, 255, 0)); im.putalpha(a); return im
def lum(n): return Image.open(R + n + ".png").convert("RGBA").getchannel("A")
def add(*L):
    o = L[0]
    for l in L[1:]: o = ImageChops.add(o, l)
    return o
def soft(a, r, k): return a.filter(ImageFilter.GaussianBlur(r)).point(lambda v: min(255, int(v * k)))
def bleed(im): # colour of shaded pictures spreads under the clear pixels
    base = im.convert("RGB"); a = im.getchannel("A"); g = Image.new("RGB", im.size, (215, 215, 222)); g.paste(base, (0, 0), a.point(lambda v: 255 if v > 200 else 0)); g = g.filter(ImageFilter.GaussianBlur(3)); g.paste(base, (0, 0), a.point(lambda v: 255 if v > 200 else 0)); g = g.convert("RGBA"); g.putalpha(a); return g
s = lum("star"); white(add(s.filter(ImageFilter.GaussianBlur(1)), soft(s, 14, .9), soft(s, 40, .8))).resize((256, 256), 3).save("out/star.png")
g = lum("glow"); white(add(soft(g, 26, .55), soft(g, 60, .8))).resize((256, 256), 3).save("out/glow.png")
w = lum("wave"); white(add(w.filter(ImageFilter.GaussianBlur(3)).point(lambda v: int(v * .85)), soft(w, 14, .5))).save("out/wave.png")
c = lum("claw"); white(add(c.filter(ImageFilter.GaussianBlur(1)), soft(c, 12, .55))).save("out/claw.png")
white(lum("splat").filter(ImageFilter.GaussianBlur(1))).resize((256, 256), 3).save("out/splat.png")
white(lum("crack").filter(ImageFilter.GaussianBlur(1))).save("out/crack.png")
k = lum("snow"); white(add(k, soft(k, 8, .4))).save("out/snow.png")
o = lum("sound"); white(add(o.filter(ImageFilter.GaussianBlur(1)), soft(o, 9, .7), soft(o, 26, .5))).resize((512, 512), 3).save("out/sound.png")
t = lum("gust"); white(add(t.filter(ImageFilter.GaussianBlur(4)), soft(t, 16, .4))).save("out/gust.png")
h = lum("shaft"); white(add(soft(h, 6, .5), soft(h, 22, .4)).point(lambda v: max(0, v - 10))).save("out/shaft.png") # really nothing at the sides: the beam is drawn 5x brighter
for n in ("note", "feather"): bleed(Image.open(R + n + ".png").convert("RGBA")).save(f"out/{n}.png")
p = Image.new("RGBA", (1024, 1024), (215, 215, 222, 0))
for f in range(16): p.paste(bleed(Image.open(R + f"puff_{f:02d}.png").convert("RGBA")), (f % 4 * 256, f // 4 * 256))
p.save("out/puff.png")
h = Image.new("RGBA", (512, 512), (215, 215, 222, 0))
for f in range(4): h.paste(bleed(Image.open(R + f"chip_{f:02d}.png").convert("RGBA")), (f % 2 * 256, f // 2 * 256))
h.save("out/chip.png")
N = sorted(f for f in os.listdir("out") if f.endswith(".png")); v = Image.new("RGBA", (7 * 260, 2 * 260), (44, 34, 58, 255))
for i, f in enumerate(N): x = Image.open("out/" + f).resize((250, 250), 3); v.alpha_composite(x, (i % 7 * 260 + 5, i // 7 * 260 + 5))
v.convert("RGB").save("fx_preview.jpg", quality=90); print(N)

"""North Star v4: the compass star as light through a cracked floor (criticals and set end). One RGBA texture, colours baked."""
import math, random
from PIL import Image, ImageDraw, ImageFilter, ImageChops
import numpy as np
random.seed(22)
N, C = 2048, 1024
core, slab = Image.new("L", (N, N)), Image.new("L", (N, N))
dc, ds = ImageDraw.Draw(core), ImageDraw.Draw(slab)

def crack(a, r0, r1, w0, jag, steps, d):
    """tapered jagged crack along angle a; returns its points"""
    pts = []
    for i in range(steps + 1):
        x = i / steps
        r = r0 + (r1 - r0) * x
        off = 0 if i in (0, steps) else random.uniform(0.45, 1) * jag * (-1) ** i
        pts.append((C + r * math.cos(a) - off * math.sin(a), C + r * math.sin(a) + off * math.cos(a), w0 * (1 - x) ** 0.8))
    L, R = [], []
    for i, (x, y, w) in enumerate(pts):
        p, q = pts[max(i - 1, 0)], pts[min(i + 1, steps)]
        t = math.atan2(q[1] - p[1], q[0] - p[0])
        L.append((x - math.sin(t) * w, y + math.cos(t) * w)); R.append((x + math.sin(t) * w, y - math.cos(t) * w))
    d.polygon(L + R[::-1], fill=255)
    return pts

mains = []
for i in range(8):
    a = math.radians(i * 45 - 90)
    long = i % 2 == 0
    pts = crack(a, 0, 960 if long else 600, 40 if long else 25, 17 if long else 13, 11 if long else 7, dc); mains.append(pts)
    for j, side in (((3, 1), (5, -1), (8, 1)) if long else ((3, 1), (5, -1))):   # alternate forks, thin and bent
        x, y, w = pts[j]
        b, ln = a + side * math.radians(random.uniform(28, 50)), random.uniform(90, 210)
        mx, my = x + ln * .55 * math.cos(b), y + ln * .55 * math.sin(b); b2 = b - side * .5
        dc.polygon([(x - math.sin(b) * w * .5, y + math.cos(b) * w * .5), (mx - math.sin(b) * w * .3, my + math.cos(b) * w * .3), (mx + ln * .45 * math.cos(b2), my + ln * .45 * math.sin(b2)),
                    (mx + math.sin(b) * w * .3, my - math.cos(b) * w * .3), (x + math.sin(b) * w * .5, y - math.cos(b) * w * .5)], fill=255)
for i in range(8):                                  # hairline fractures from ray to ray: the floor broke in slabs
    for (fa, fb) in ((.34, .5), (.56, .86)):
        p, q = mains[i], mains[(i + 1) % 8]
        if i % 2: fa, fb = fb, fa
        (x0, y0, _), (x1, y1, _) = p[round(fa * (len(p) - 1))], q[round(fb * (len(q) - 1))]
        line = [(x0 + (x1 - x0) * k / 5 + (random.uniform(-26, 26) if 0 < k < 5 else 0), y0 + (y1 - y0) * k / 5 + (random.uniform(-26, 26) if 0 < k < 5 else 0)) for k in range(6)]
        cut = random.randint(3, 5)                  # some stop short
        ds.line(line[:cut + 1], fill=255, width=13, joint="curve")
light = ImageChops.lighter(core, slab)
dark = light.filter(ImageFilter.MaxFilter(25)).filter(ImageFilter.GaussianBlur(9))
glow = light.filter(ImageFilter.GaussianBlur(60)).point(lambda v: min(255, int(v * 2.1)))
yy, xx = np.mgrid[0:N, 0:N]
r = np.hypot(xx - C, yy - C) / 960
ramp = lambda stops: np.stack([np.interp(r, [s[0] for s in stops], [s[1][k] for s in stops]) for k in range(3)], -1)
hot = ramp([(0, (255, 252, 240)), (.22, (255, 236, 176)), (.5, (255, 196, 84)), (.78, (190, 232, 255)), (1, (150, 215, 255))])
f = lambda im: np.asarray(im, float)[..., None] / 255
inner = f(core.filter(ImageFilter.MinFilter(11)).filter(ImageFilter.GaussianBlur(5)))
hot = hot + (255 - hot) * inner * .75
L, D, G = f(light.filter(ImageFilter.GaussianBlur(1.5))), f(dark) * .8, f(glow) * .8
rgb, al = hot * .95, G                              # glow under, dark lip, light on top
def over(rgb, al, c, a):
    o = a + al * (1 - a); return np.where(o > 0, (c * a + rgb * al * (1 - a)) / np.maximum(o, 1e-6), 0), o
rgb, al = over(rgb, al, np.array([34., 22., 12.]), D)
rgb, al = over(rgb, al, hot, L)
im = Image.fromarray(np.concatenate([rgb, al * 255], -1).clip(0, 255).astype("uint8"), "RGBA").resize((1024, 1024), Image.LANCZOS)
im.save("starcrack.png")
# chalk pushed out along the floor: a soft noisy ring, thick inside, torn outside (no outline: outlined puffs read as stickers)
rng, M = np.random.default_rng(7), 512
def noise(cells):
    g = Image.fromarray((rng.random((cells, cells)) * 255).astype("uint8")).resize((M, M), Image.BICUBIC); return np.asarray(g, float) / 255
fbm = sum(noise(c) * w for c, w in ((5, .4), (11, .28), (24, .2), (52, .12)))
yy, xx = np.mgrid[0:M, 0:M]; d = np.hypot(xx - M / 2, yy - M / 2) / (M / 2) + (fbm - .5) * .5
band = np.clip((d - .3) / .3, 0, 1) * np.clip((.92 - d) / .3, 0, 1) * np.clip((1 - np.hypot(xx - M / 2, yy - M / 2) / (M / 2)) / .08, 0, 1)
da = np.clip(band * (.35 + 1.1 * fbm), 0, 1) * 230
dust = Image.fromarray(np.dstack([np.full((M, M), 255), np.full((M, M), 250), np.full((M, M), 240), da]).astype("uint8"), "RGBA"); dust.save("dustring.png")
bg = Image.new("RGBA", im.size, (72, 58, 50, 255)); bg.alpha_composite(im)
s = Image.new("RGB", (1300, 1024), (72, 58, 50)); s.paste(bg.convert("RGB"), (0, 0)); s.paste(bg.resize((200, 110)).convert("RGB"), (1060, 400)); s.paste(dust.resize((230, 230)), (1050, 700), dust.resize((230, 230))); s.save(r"C:/Users/kaung/AppData/Local/Temp/claude/s/297536294006/scratchpad/starcrack_prev.png")

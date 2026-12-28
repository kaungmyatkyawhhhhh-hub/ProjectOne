"""footway_paint.py (28 Dec 2026): how the footway sheet's own surfaces are painted (numpy, no photo): each gives
(rgb 0-1, alpha or None, height, roughness). Used by footway_sheet.py."""
import numpy as np
from scipy.ndimage import gaussian_filter, zoom

RG = np.random.default_rng(28)


def noise(h, w, cell, octs=4):
    out = np.zeros((h, w)); amp = 1.; tot = 0
    for o in range(octs):
        c = max(cell / 2 ** o, 1.5)
        g = RG.random((int(h / c) + 4, int(w / c) + 4))
        z = zoom(g, (max(1, c), max(1, c)), order=3)[:h, :w]
        if z.shape != (h, w):
            z = np.pad(z, ((0, h - z.shape[0]), (0, w - z.shape[1])), 'edge')
        out += z * amp; tot += amp; amp *= .55
    return np.clip(out / tot, 0, 1)


def runs(h, w, n, long=.6, width=2.5):
    """stains that run down from the top edge or from a spot"""
    a = np.zeros((h, w)); y = np.arange(h)[:, None]; x = np.arange(w)[None]
    for _ in range(n):
        x0, y0, L, s = RG.uniform(0, w), RG.uniform(-.1, .5) * h, RG.uniform(.2, 1) * long * h, RG.uniform(.5, 1.5) * width
        t = (y - y0) / L
        a = np.maximum(a, np.exp(-((x - x0 - 1.5 * np.sin(y / 23 + x0)) / s) ** 2) * np.clip(1 - t, 0, 1) * (t > 0) * RG.uniform(.4, 1))
    return a


def scratch(h, w, n, L=40):
    from PIL import Image, ImageDraw
    im = Image.new('L', (w, h)); d = ImageDraw.Draw(im)
    for _ in range(n):
        x, y, a, q = RG.uniform(0, w), RG.uniform(0, h), RG.uniform(0, 6.3), RG.uniform(.2, 1) * L
        d.line((x, y, x + np.cos(a) * q, y + np.sin(a) * q), fill=int(RG.uniform(60, 220)))
    return np.asarray(im, float) / 255


mix = lambda a, b, t: a * (1 - t[..., None]) + np.asarray(b, float) * t[..., None]
c = lambda *v: np.array(v, float) / 255
flat = lambda h, w, col: np.ones((h, w, 3)) * col


def dirt(rgb, foot=.35, spots=.25, top=0.):
    """dust that climbs from the foot, soft spots all over"""
    h, w = rgb.shape[:2]; y = np.linspace(0, 1, h)[:, None]; n = noise(h, w, 40)
    rgb = mix(rgb, c(120, 106, 88), np.clip((y - .62 + (n - .5) * .5) * 2.2, 0, 1) * foot)
    rgb = mix(rgb, c(88, 80, 70), np.clip((n - .55) * 4, 0, 1) * spots)
    if top:
        rgb = mix(rgb, c(70, 64, 56), np.clip(1 - y * 3 + (n - .5), 0, 1) * top)
    return rgb


def plastic(h, w, col, fade=.3):
    n = noise(h, w, 60)
    rgb = mix(flat(h, w, col), (col * .55 + .42), np.clip(n * 1.3 - .35, 0, 1) * fade)
    s = scratch(h, w, h * w // 700)
    return dirt(mix(rgb, (.8, .78, .72), s * .25)), None, -s * .2, .42 + .3 * n


def stool(h, w, col):
    """one side of a plastic stool: two legs, an arch, a rail with slots; the rest is cut away"""
    rgb, _, hg, ro = plastic(h, w, col)
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None]
    u = np.abs(x - .5) * 2
    arch = (y > .30 + .16 * u ** 2.6) & (u < .74)                                     # open between the legs
    slot = (np.abs(y - .155) < .028) & (u < .62) & (np.abs((u * 5) % 1 - .5) < .36)
    a = ~(arch | slot)
    e = gaussian_filter(a.astype(float), 3)
    rgb = rgb * (.62 + .45 * np.clip(e * 1.6 - .5, 0, 1))[..., None]                       # rounded, darker rims
    rgb *= (1 - .35 * np.exp(-((y - .05) / .03) ** 2))[..., None]                       # the shadow under the seat's lip
    rib = np.exp(-((u - .87) / .03) ** 2)
    rgb *= (1 + .10 * rib - .16 * np.exp(-((u - .80) / .03) ** 2))[..., None]
    return rgb, a, hg + e * 3 + rib, ro


def seat(h, w, col):
    rgb, _, hg, ro = plastic(h, w, col, .45)
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None] - .5
    r = np.hypot(x, y); hole = np.clip(1 - np.abs(r - .0) / .07, 0, 1) > 0
    rg = np.exp(-((np.maximum(np.abs(x), np.abs(y)) - .40) / .02) ** 2)
    rgb = np.where(hole[..., None], rgb * .22, rgb) * (1 - .22 * rg)[..., None]
    return mix(rgb, c(150, 138, 118), np.clip(noise(h, w, 30) - .45, 0, 1) * .8), None, hg - rg * 2, ro


def wood(h, w, col, plank=0, grey=.4):
    y, x = np.mgrid[0:h, 0:w].astype(float)
    n = noise(h, w, 70); g = noise(h, w * 6, 26)[:, ::6]
    line = .5 + .5 * np.sin(y * .55 + 9 * n + 3 * noise(h, w, 160))
    rgb = flat(h, w, col) * (.72 + .34 * line * g + .12 * n)[..., None]
    hg = line * .4
    if plank:
        k = np.abs((y / plank) % 1 - .5) > .47
        tone = RG.uniform(.84, 1.12, 99)[(y // plank).astype(int)]
        rgb = rgb * tone[..., None]; rgb[k] *= .28; hg = hg - k * 3
    rgb = mix(rgb, c(150, 144, 134), np.clip(n - .35, 0, 1) * grey)
    return dirt(rgb, .2, .35), None, hg, .75 + .15 * n


def metal(h, w, col, rust=.3, worn=.3):
    n = noise(h, w, 50); s = scratch(h, w, h * w // 500)
    rgb = mix(flat(h, w, col) * (.86 + .24 * noise(h, w, 90))[..., None], (.78, .77, .74), np.clip(s * .5 + (n - .62) * 2, 0, 1) * worn)
    q = np.clip((noise(h, w, 34) - .60) * 7, 0, 1) * rust + runs(h, w, max(3, w // 40)) * rust * .7
    rgb = mix(rgb, c(112, 64, 36), np.clip(q, 0, .95))
    return dirt(rgb, .4, .2), None, -s * .4 + q * .8, np.clip(.45 + .4 * q + .15 * n, 0, 1)


def tarp(h, w):
    """a sagging grey-blue sheet: folds that run to the corners, seams, sun-bleached, water stains"""
    y, x = np.mgrid[0:h, 0:w] / float(h)
    f = np.zeros((h, w))
    for cx, cy in ((0, 0), (1, 0), (0, 1), (1, 1)):
        a, r = np.arctan2(y - cy, x - cx), np.hypot(y - cy, x - cx)
        f += np.sin(a * 23 + 2.5 * noise(h, w, 120)) * np.exp(-r * 2.6) * 1.2
    f += .5 * np.sin(x * 21 + 6 * noise(h, w, 170)) * (.35 + .65 * np.abs(y - .5) * 2) + 1.4 * (noise(h, w, 90) - .5)
    base = mix(flat(h, w, c(104, 122, 134)), c(152, 158, 158), np.clip(noise(h, w, 190) * 1.6 - .5, 0, 1))
    gx, gy = np.gradient(gaussian_filter(f, 1.5))
    rgb = base * (1 - np.clip((gx + gy) * 4, -.18, .24))[..., None]
    we = (np.sin(np.arange(w) * 2.1)[None] * np.sin(np.arange(h) * 2.1)[:, None])
    rgb *= (1 + .035 * we)[..., None]
    for p in (.333, .667):
        rgb *= (1 - .3 * np.exp(-((x - p) / .004) ** 2) + .12 * np.exp(-((x - p - .008) / .004) ** 2))[..., None]
    hem = np.minimum(np.minimum(x, 1 - x), np.minimum(y, 1 - y))
    rgb *= np.where(hem < .022, 1.12, 1 - .25 * np.exp(-((hem - .026) / .005) ** 2))[..., None]
    n = noise(h, w, 110); ring = np.exp(-((n - .56) / .018) ** 2) + .6 * np.clip(n - .56, 0, 1) * 4
    return mix(mix(rgb, c(92, 82, 68), gaussian_filter(np.clip(ring, 0, 1), 3) * .16), c(70, 66, 58), np.clip(noise(h, w, 30) - .62, 0, 1) * 1.5), None, f * 2.5, .6 + .2 * n


def umbrella(h, w):
    """from above: eight faded panels, two colours, the ribs, dust in the middle"""
    y, x = np.mgrid[0:h, 0:w] / float(h) - .5
    r, a = np.hypot(x, y) * 2, np.arctan2(y, x)
    k = np.floor((a / (2 * np.pi) + .5) * 8).astype(int) % 2
    n = noise(h, w, 100)
    rgb = np.where(k[..., None] == 0, c(168, 78, 66), c(198, 186, 158))
    rgb = mix(rgb, c(214, 200, 180), np.clip((1 - r) * .55 + n * .35 - .1, 0, 1) * .6)
    s = np.abs(((a / (2 * np.pi) + .5) * 8 + .5) % 1 - .5) * r
    fold = np.sin(a * 40 + 5 * n) * r
    rgb *= (1 - .35 * np.exp(-(s / .018) ** 2) + .05 * fold)[..., None]
    rgb *= (1 - .16 * np.exp(-((r - .8) / .012) ** 2))[..., None]
    return mix(rgb, c(96, 84, 68), np.clip(noise(h, w, 46) - .5, 0, 1) * 1.3), None, fold + np.exp(-(s / .03) ** 2) * 2, .75 + .1 * n

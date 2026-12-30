"""ch30_tex.py: our own drawn pictures for cityhall30.py (nothing copied from photos). python ch30_tex.py -> build/famous30/cityhall/tex/"""
import os, math, random, numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter as G
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../build/famous30/cityhall/tex")
os.makedirs(OUT, exist_ok=True)
SS = 3


def noise(n, scales, seed, wrap=True):
    r = np.random.RandomState(seed); o = np.zeros((n, n))
    for s, a in scales:
        g = G(r.randn(n, n), s, mode="wrap"); o += a * g / g.std()
    return o


def save(name, a, mode="RGB"): Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(os.path.join(OUT, name + ".png"))


def normal(h, k, wrap=True):
    m = "wrap" if wrap else "nearest"
    p = np.pad(h, 1, mode="wrap" if wrap else "edge")
    dx, dy = (p[1:-1, 2:] - p[1:-1, :-2]) * k, (p[2:, 1:-1] - p[:-2, 1:-1]) * k
    l = np.sqrt(dx * dx + dy * dy + 1)
    return np.dstack([(-dx / l + 1) * 127.5, (dy / l + 1) * 127.5, (1 / l + 1) * 127.5])


def canvas(w, h):
    im = Image.new("L", (w * SS, h * SS), 0); return im, ImageDraw.Draw(im)


def down(im, w, h): return np.asarray(im.resize((w, h), Image.LANCZOS), float) / 255


def carve(h, white, deep, hole=None, grime=0.0, seed=3):
    """height 0..1 -> painted plaster: white on top, `deep` colour in the hollows, soft contact shade, a little dirt"""
    a = np.array(white, float), np.array(deep, float)
    t = np.clip(h * 1.5, 0, 1)[..., None]
    c = a[1] * (1 - t) + a[0] * t
    ao = np.clip(1 - 1.0 * np.clip(G(h, 7) - h, 0, 1), .45, 1)
    n = np.resize(noise(256, ((2, .5), (14, 1)), seed), h.shape)
    c = c * ao[..., None] * (1 + .018 * n[..., None])
    if grime:
        H = np.linspace(1, 0, h.shape[0])[:, None]
        r = np.random.RandomState(seed); s = np.repeat(G(r.rand(1, h.shape[1]), (0, 5), mode="wrap"), h.shape[0], 0); s = (s - s.min()) / np.ptp(s)
        c *= (1 - grime * np.clip(H * 1.5 - .5, 0, 1) * s ** 1.4)[..., None]
    if hole is not None: c = c * (1 - hole[..., None]) + np.array((26, 27, 29.)) * hole[..., None]
    return c


WHITE, DEEP = (226, 227, 223), (158, 161, 166)


# ------------------------------------------------ tiles: plaster, weathered crest stone, roof sheets, bronze scales
def tiles():
    n = 1024
    big = noise(n, ((90, 1), (30, .5)), 1); fine = noise(n, ((1.1, 1), (3, .6)), 2)
    r = np.random.RandomState(4); col = G(r.randn(1, n), (0, 4), mode="wrap"); col = col / col.std()
    run = G(np.repeat(col, n, 0) * (.5 + .5 * np.tanh(noise(n, ((70, 1),), 5))), (20, 0), mode="wrap")
    v = 224 + 2.6 * big + 1.5 * fine - 3.2 * np.clip(run, 0, 3)
    warm = noise(n, ((60, 1),), 6)
    c = np.dstack([v + .8 * warm, v, v - 3 - 1.2 * warm])
    crack = np.abs(noise(n, ((26, 1), (9, .35)), 7)); mask = noise(n, ((70, 1),), 8) > 1.0
    k = G(((crack < .012) & mask).astype(float), .7, mode="wrap")
    save("plaster", c * (1 - .22 * k[..., None])); save("plaster_n", normal(G(fine, 1, mode="wrap") * .5 + big * .3 - 2 * k, .35))
    save("plaster_r", np.clip(205 + 8 * fine + 6 * big, 0, 255), "L")
    n = 512
    b = noise(n, ((40, 1), (10, .7)), 11); f = noise(n, ((1.2, 1), (4, 1)), 12)
    t = 1 / (1 + np.exp(-1.7 * (b + .35 * f + .1)))[..., None]
    c = np.array((190, 187, 178.)) * (1 - t) + np.array((112, 108, 100.)) * t
    moss = np.clip(noise(n, ((14, 1),), 13) - 1.3, 0, 1)[..., None]
    save("crest", c * (1 + .06 * f[..., None]) * (1 - .3 * moss) + moss * np.array((-14, 2, -22))); save("crest_n", normal(f + b * .6, .5))
    x = np.arange(n) / n; y = np.arange(n)[:, None] / n
    rib = np.clip(1 - np.abs(((x * 8) % 1) - .5) * 9, 0, 1) ** .6; h = np.repeat(rib[None], n, 0)
    lap = np.exp(-((y * 2) % 1) * 40); h = h + .35 * lap
    w = noise(n, ((50, 1), (12, .5)), 21); s = G(np.random.RandomState(9).randn(n, n), (40, 1.5), mode="wrap"); s /= s.std()
    c = np.array((150, 172, 160.)) * (1 + .03 * w + .025 * s - .16 * (lap * np.ones((1, n))) + .07 * h)[..., None]
    rust = np.clip(s - 1.7, 0, 1)[..., None]; save("roof", c * (1 - .3 * rust) + rust * np.array((40, 18, 0))); save("roof_n", normal(G(h, 1.2, mode="wrap"), 3.2))
    n = 256; yy, xx = np.mgrid[0:n, 0:n] / n * 8
    row = np.floor(yy); fx = (xx + .5 * (row % 2)) % 1 - .5; fy = yy % 1
    d = np.sqrt((fx * 1.6) ** 2 + (fy * .85) ** 2); h = np.clip(1 - d, 0, 1)
    c = np.array((58, 92, 72.)) * (.5 + .75 * h)[..., None] * (1 + .06 * noise(n, ((9, 1),), 31))[..., None]
    save("scale", c); save("scale_n", normal(h, 4))


if __name__ == "__main__":
    tiles()
    import ch30_tex2, ch30_tex3
    ch30_tex2.run(); ch30_tex3.run()

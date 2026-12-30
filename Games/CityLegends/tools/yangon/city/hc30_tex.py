"""hc30_tex.py: our own drawn pictures for highcourt30.py, colours measured in the photos (NOTES.md). -> build/famous30/highcourt/tex/"""
import os, math, random, numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter as G
from hc30_maps import ROWS, PIC
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../build/famous30/highcourt/tex"); os.makedirs(OUT, exist_ok=True)
RED, CREAM, WHITE, DARK = np.array((134, 54, 51.)), np.array((220, 196, 156.)), (214, 217, 218), (24, 27, 27)


def noise(shape, scales, seed):
    r = np.random.RandomState(seed); o = np.zeros(shape)
    for s, a in scales: g = G(r.randn(*shape), s, mode="wrap"); o += a * g / g.std()
    return o


def save(name, a, mode="RGB"): Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(os.path.join(OUT, name + ".png"))


def normal(h, k):
    p = np.pad(h, 1, mode="wrap"); dx, dy = (p[1:-1, 2:] - p[1:-1, :-2]) * k, (p[2:, 1:-1] - p[:-2, 1:-1]) * k; l = np.sqrt(dx * dx + dy * dy + 1)
    return np.dstack([(-dx / l + 1) * 127.5, (dy / l + 1) * 127.5, (1 / l + 1) * 127.5])


def brick(w, h, course, seed=1, stud=1024 / 11.25):
    """painted brickwork: colour factor (h, w) and height; course in px"""
    ch, bw = course, course * 3.0; n = round(h / ch); m = max(1, round(w / bw)); y, x = np.mgrid[0:h, 0:w]; r = np.minimum((y * n / h).astype(int), n - 1); fx = (x * m / w + .5 * (r % 2)) % m; c = fx.astype(int)
    ex = np.minimum(fx % 1, 1 - fx % 1) * bw; ey = np.minimum((y * n / h) % 1, 1 - (y * n / h) % 1) * ch; j = np.clip(np.minimum(ex, ey) / max(1.0, course * .09), 0, 1)
    v = np.random.RandomState(seed).randn(n, m)[r, c]; return .80 + .20 * j + .035 * v * j, j + .06 * v


def tiles():
    n = 1024; b, h = brick(n, n, n / 48); big = noise((n, n), ((90, 1), (26, .6)), 2); fine = noise((n, n), ((1, 1), (3, .5)), 3); s = G(np.random.RandomState(4).randn(n, n), (60, 3), mode="wrap"); s /= s.std()
    c = RED * (b * (1 + .035 * big + .02 * fine - .045 * np.clip(s, 0, 3)))[..., None]; pale = np.clip(big - 1.1, 0, 1)[..., None] * .16; c = c * (1 - pale) + np.array((166, 96, 90.)) * pale
    save("brick", c); save("brick_n", normal(G(h, .8, mode="wrap") + .03 * fine, 1.5)); save("brick_r", 188 + 10 * fine + 6 * big, "L")
    n = 512; big = noise((n, n), ((60, 1), (14, .5)), 5); fine = noise((n, n), ((1, 1), (3, .7)), 6); s = G(np.random.RandomState(7).randn(n, n), (45, 2), mode="wrap"); s /= s.std()
    c = CREAM * (1 + .02 * big + .012 * fine - .05 * np.clip(s - .4, 0, 3))[..., None]; save("cream", c); save("cream_n", normal(fine * .3 + big * .3, .14))
    y, x = np.mgrid[0:n, 0:n] / n                                    # roof: sheet pressed like tiles, pale seams, darker patches
    row = (y * 16) % 1; wave = np.cos(2 * np.pi * x * 24); h = .5 * wave + (1 - row) * 1.2; seam = np.exp(-(((x * 3) % 1 - .5) * 3 * 9 / 3) ** 2 * 60)
    patch = np.random.RandomState(8).rand(4, 6)[(y * 4).astype(int), (x * 6).astype(int)]; f = 1 + .05 * wave - .16 * np.exp(-row * 9) + .03 * noise((n, n), ((40, 1), (2, .5)), 9) - .05 * (patch > .82) + .04 * (patch < .15)
    c = np.array((178, 112, 104.)) * f[..., None]; c = c * (1 - .28 * seam[..., None]) + np.array((214, 186, 176.)) * .28 * seam[..., None]; save("roof", c); save("roof_n", normal(G(h, 1, mode="wrap"), 1.4))


def orn():
    W = 1024; C = np.zeros((W, W, 3)); C[:] = CREAM; H = np.zeros((W, W))
    def put(name, c, h):
        y, hh = ROWS[name]; C[y:y + hh] = c; H[y:y + hh] = h; C[y - 3:y] = c[:1]; C[y + hh:y + hh + 3] = c[-1:]; H[y - 3:y] = h[:1]; H[y + hh:y + hh + 3] = h[-1:]
    hh = ROWS["stripe"][1]; y, x = np.mgrid[0:hh, 0:W]; k = (y * 13 / hh).astype(int); f = (y * 13 / hh) % 1; crm = k % 2 == 0; b, bh = brick(W, hh, hh / 52, 11); r = np.random.RandomState(12)
    worm = G(np.where(G(r.randn(hh, W), 1.8, mode="wrap") > 0, 1.0, 0.0), .7, mode="wrap"); edge = np.clip(np.minimum(f, 1 - f) * 9, 0, 1); pit = 1 - .17 * (1 - worm) * (edge > .9)
    c = np.where(crm[..., None], CREAM * (pit * (.62 + .38 * edge))[..., None], RED * b[..., None]); put("stripe", c * (1 - .16 * np.clip((y / hh - .75) * 4, 0, 1) * (.6 + .4 * noise((hh, W), ((20, 1),), 13)))[..., None], np.where(crm, .9 * edge + .5 * worm, .25 * bh))
    hh = ROWS["dent"][1]; y, x = np.mgrid[0:hh, 0:W]; t = y / hh; d = (np.abs(((x * 26 / W) % 1) - .5) < .27) & (t > .34) & (t < .86); h = np.where(d, 1.0, np.where(t < .34, 1.3, .1))
    c = CREAM * np.where(d, .98, np.where(t < .34, .9, np.where(t > .86, .95, .60)))[..., None]; m = np.clip(.95 - t * 2.1 + .34 * noise((hh, W), ((9, 1), (2, .4)), 14), 0, 1)[..., None]; put("dent", c * (1 - .80 * m) + np.array((52, 48, 44.)) * .8 * m, G(h, 1))
    hh = ROWS["bal"][1]; y, x = np.mgrid[0:hh, 0:W]; t = y / hh; px = np.abs(((x * 36 / W) % 1) - .5); prof = .16 + .17 * np.exp(-((t - .62) / .13) ** 2) + .16 * np.exp(-((t - .23) / .03) ** 2) + .16 * np.exp(-((t - .83) / .03) ** 2); on = px < prof; rail = (t < .17) | (t > .87)
    sh = np.where(rail, .97, np.where(on, 1 - .32 * (px / prof) ** 2, .36)); m = np.clip(.9 - t * 7 + .3 * noise((hh, W), ((8, 1),), 15), 0, 1)[..., None]; put("bal", CREAM * sh[..., None] * (1 - .6 * m) + 40 * .6 * m, G(np.where(rail, 1.1, np.where(on, 1 - px, -1)), 1))
    hh = ROWS["garl"][1]; y, x = np.mgrid[0:hh, 0:W]; t = y / hh; u = (x * 5 / W) % 1; sag = .25 + .42 * np.sin(np.pi * u) ** .8; lum = .5 + .5 * np.sin(x * .55 + y * .3) * np.sin(y * .5); h = np.exp(-((t - sag) / .09) ** 2) * (.7 + .5 * lum) + np.exp(-((np.minimum(u, 1 - u) / .035) ** 2) - ((t - .32) / .2) ** 2)
    g = G(h, 1.2); put("garl", CREAM * np.clip(.90 + .16 * h - .5 * np.clip(np.roll(g, 3, 0) - g, 0, 1), .4, 1.08)[..., None], h * 1.6)
    hh = ROWS["cap"][1]; y, x = np.mgrid[0:hh, 0:W]; t = 1 - y / hh; u = (x / 98.46) % 1; h = np.zeros_like(t)                       # leaves in two rows, a scroll in each corner
    for y0, n, ph in ((0, 3, 0), (.30, 3, .5)): v = np.abs((u * n + ph) % 1 - .5) * 2; q = np.clip((t - y0) / .46, 0, 1); h = np.maximum(h, ((t > y0) & (t < y0 + .46) & (v < 1 - q ** 3 * .75)) * (1 - .55 * v - .25 * np.abs(np.sin(q * 14))))
    for cx in (.14, .86): rr = np.hypot((u - cx) * 98.46, (t - .74) * hh); h = np.maximum(h, (rr < 17) * (.7 + .4 * np.cos(rr * .75)))
    h = np.where(t > .92, 1.1, h); g = G(h, 1); put("cap", CREAM * np.clip(.60 + .46 * g + .25 * (g - G(h, 4)), .3, 1.05)[..., None], h * 2)
    hh = ROWS["tym"][1]; S = 3; im = Image.new("L", (690 * S, hh * S), 0); D = ImageDraw.Draw(im); cx, cy = 345 * S, 66 * S     # a plain oval and garlands: no badge
    D.ellipse((cx - 66 * S, cy - 54 * S, cx + 66 * S, cy + 54 * S), fill=235); D.ellipse((cx - 44 * S, cy - 38 * S, cx + 44 * S, cy + 38 * S), fill=165)
    for sg in (-1, 1):
        for i in range(17): f = i / 16; X = cx + sg * (60 + 190 * f) * S; Y = cy + (34 * math.sin(math.pi * min(1, f * 1.25)) - 14 + 26 * max(0, f - .8) * 5) * S; q = (15 + 6 * math.sin(i * 2.1)) * S * (1 - .3 * f); D.ellipse((X - q, Y - q, X + q, Y + q), fill=190 + 40 * (i % 2))
    a = np.asarray(im.resize((690, hh), Image.LANCZOS), float) / 255; A = np.zeros((hh, W)); A[:, :690] = a; b, bh = brick(W, hh, 11.5, 17); mk = np.clip(A * 3, 0, 1)[..., None]; g = G(A, 2); put("tym", RED * b[..., None] * (1 - mk) + mk * CREAM * np.clip(.55 + .5 * A + .8 * (A - np.roll(g, 2, 0)), .4, 1.06)[..., None], A * 3 + .15 * bh)
    hh = ROWS["small"][1]; y, x = np.mgrid[0:hh, 0:W]; t = y / hh; o = (np.abs((x * 8 / W) % 1 - .5) < .24) & (t > .3) & (t < .8); put("small", np.where(o[..., None], 34, CREAM * .97), np.where(o, -1.5, 0))
    n = noise((W, W), ((1.2, 1), (12, 1)), 18); save("orn", C * (1 + .018 * n)[..., None]); save("orn_n", normal(G(H, .8), 1.7))


if __name__ == "__main__":
    import hc30_tex2
    tiles(); orn(); hc30_tex2.run()

"""ch30_tex2.py: the carved bands (orn, tiles in U: 20.8 studs) and carved panels (pan) of City Hall, drawn as heights"""
import math, random, numpy as np
from PIL import Image, ImageDraw
from ch30_tex import *
from ch30_maps import ROWS, PAN


def disc(d, x, y, r, f): d.ellipse([x - r, y - r, x + r, y + r], fill=f)


def bands():
    n = 1024; H = np.zeros((n, n)); C = np.zeros((n, n, 3)); C[:] = (215, 216, 212)
    def put(name, h, c): y, t = ROWS[name][0], h.shape[0]; H[y:y + t] = h; C[y:y + t] = c
    def strip(name, per, fn):
        t = ROWS[name][1]; w = n // per; im, d = canvas(n, t)
        for k in range(-1, per + 1): fn(d, k * n / per * SS, n / per * SS, t * SS)
        return down(im, n, t)

    def frieze(d, x, P, t):
        m = x + P / 2; cy = t * .47
        d.rectangle([x, 0, x + P + 1, t * .05], fill=255); d.rectangle([x, t * .93, x + P + 1, t], fill=255)
        for s in (0, 1):                                     # the wave of scrolls between the cups
            c = x + s * P
            d.arc([c - P * .36, t * .02, c + P * .36, t * .62], 0, 180, fill=235, width=int(P * .10))
            disc(d, c, t * .20, P * .15, 225); disc(d, c, t * .20, P * .06, 60)
        disc(d, m, cy, P * .34, 255); disc(d, m, cy - P * .19, P * .29, 0)      # the cup
        disc(d, m, t * .17, P * .10, 255)
        d.polygon([(m - P * .10, t * .68), (m + P * .10, t * .68), (m, t * .92)], fill=235)
        disc(d, x + P * .02, t * .78, P * .07, 200); disc(d, x + P * .98, t * .78, P * .07, 200)
    h = strip("frieze", 8, frieze); put("frieze", h, carve(h, WHITE, DEEP, grime=.38, seed=5))

    def petal(d, x, P, t):
        a, b = x + P * .10, x + P * .90
        d.rounded_rectangle([a, t * .10, b, t * 1.2], radius=int(P * .38), fill=255)
        d.rounded_rectangle([a + P * .17, t * .24, b - P * .17, t * 1.2], radius=int(P * .22), fill=130)
        d.rectangle([x, 0, x + P + 1, t * .05], fill=255); d.rectangle([x, t * .9, x + P + 1, t], fill=255)
    h = strip("petal", 18, petal); put("petal", h, carve(h, WHITE, DEEP, grime=.22, seed=6))

    def crown(d, x, P, t):
        m = x + P / 2
        d.rectangle([x, t * .8, x + P + 1, t], fill=255)
        d.pieslice([m - P * .42, t * .08, m + P * .42, t * 1.5], 180, 360, fill=255)
        disc(d, m, t * .55, P * .25, 40); disc(d, m, t * .62, P * .15, 255); disc(d, m - P * .2, t * .3, P * .07, 60); disc(d, m + P * .2, t * .3, P * .07, 60)
    h = strip("crown", 10, crown); put("crown", h, carve(h, WHITE, DEEP, grime=.4, seed=7))

    t = ROWS["slab"][1]; yy = np.linspace(0, 1, t)[:, None] * np.ones((1, n)); h = np.where(yy < .16, 1, np.where(yy < .3, .55, .85))
    c = carve(h, WHITE, DEEP, seed=8); r = np.random.RandomState(8)
    s = G(r.randn(1, n), (0, 7), mode="wrap"); s = np.clip(s / s.std() * .5 + .55, 0, 1.6); f = G(r.randn(1, n), (0, 1.6), mode="wrap"); f = np.clip(f / f.std(), 0, 2)
    g = np.clip((s * .55 + .16 * f) - yy * .95, 0, .7) + .75 * np.clip(.13 - yy, 0, .13) / .13 * np.clip(s, 0, 1)
    put("slab", h, c * (1 - np.clip(g, 0, .72)[..., None]) + np.clip(g, 0, .72)[..., None] * np.array((52, 50, 42)))

    def mould(d, x, P, t):
        d.rectangle([x, 0, x + P + 1, t * .22], fill=255); d.rectangle([x, t * .34, x + P + 1, t * .46], fill=170); d.rectangle([x, t * .62, x + P + 1, t], fill=225)
        disc(d, x + P / 2, t * .52, t * .17, 255)
    h = strip("mould", 6, mould); put("mould", h, carve(h, WHITE, (140, 142, 144), grime=.3, seed=9))
    t = ROWS["plinth"][1]; nn = np.resize(noise(256, ((3, 1), (18, 1.2)), 10), (t, n)); yy = np.linspace(0, 1, t)[:, None]
    c = np.array((104, 80, 72.)) * (1 + .045 * nn - .28 * np.clip(yy - .72, 0, 1) * 2)[..., None]; h = np.ones((t, n)); h[:6] = .5
    put("plinth", h, c)
    def hood(d, x, P, t): d.rounded_rectangle([x + P * .14, t * .3, x + P * .86, t], radius=int(P * .3), fill=230); d.rectangle([x, 0, x + P + 1, t * .24], fill=255)
    h = strip("hood", 40, hood); put("hood", h, carve(h, WHITE, DEEP, grime=.3, seed=11))
    t = ROWS["lil"][1]; nn = np.resize(noise(256, ((3, 1), (20, 1)), 12), (t, n)); put("lil", np.ones((t, n)), np.array((186, 188, 194.)) * (1 + .014 * nn)[..., None])
    save("orn", C); save("orn_n", normal(G(H, 1.1), 5.5, False))


def curls(w, h, seed, step, wd, half=True):
    """pierced foliage: spirals that hang on to each other; 1 = plaster, 0 = hole"""
    r = random.Random(seed); W = w // 2 + 2 if half else w; im, d = canvas(W, h)
    k = 0
    for j in range(-1, int(h / step) + 2):
        for i in range(-1, int(W / step) + 2):
            cx, cy = (i + .5 * (j % 2)) * step * SS, j * step * SS * .92; s = 1 if (i + j) % 2 else -1; a0 = r.uniform(0, 6.28); R0 = step * .60 * SS; P = []
            for q in range(26):
                f = q / 25; R = R0 * (1 - .86 * f); a = a0 + s * f * 8.2; P.append((cx + R * math.cos(a), cy + R * math.sin(a)))
            d.line(P, fill=255, width=int(wd * SS), joint="curve"); disc(d, *P[-1], wd * .95 * SS, 255)
            for q in (3, 9): a = a0 + s * q / 25 * 8.2; disc(d, P[q][0] + wd * 1.1 * SS * math.cos(a), P[q][1] + wd * 1.1 * SS * math.sin(a), wd * .75 * SS, 255)
    m = down(im, W, h)
    return np.hstack([m[:, :w // 2], m[:, :w // 2][:, ::-1]])[:, :w] if half else m


def panels():
    n = 1024; H = np.ones((n, n)); C = np.zeros((n, n, 3)); C[:] = (218, 219, 215)
    def put(name, h, c): x, y, w, t = PAN[name]; H[y:y + t, x:x + w] = h[:t, :w]; C[y:y + t, x:x + w] = c[:t, :w]
    def pierced(name, seed, step, wd, edge):
        x, y, w, t = PAN[name]; m = curls(w, t, seed, step, wd)
        e = np.zeros((t, w)); e[:edge] = e[-edge:] = 1; e[:, :edge] = e[:, -edge:] = 1; m = np.maximum(m, e)
        hole = np.clip(1 - m * 1.8, 0, 1); c = carve(np.clip(G(m, 1) * 1.05, 0, 1), WHITE, (150, 153, 160), hole=hole, seed=seed); put(name, m, c)
    pierced("lat", 3, 44, 9.5, 9); pierced("scr", 8, 52, 10, 9); pierced("grl", 5, 40, 9, 9)
    x, y, w, t = PAN["lot"]; im, d = canvas(w, t); cx, cy = w * SS / 2, t * SS / 2
    d.rectangle([0, 0, w * SS, t * SS], fill=255); d.rectangle([w * .07 * SS, t * .07 * SS, w * .93 * SS, t * .93 * SS], fill=60)
    for R, k, v, o in ((.40, 14, 150, 0), (.33, 12, 190, .5), (.24, 10, 220, 0), (.15, 8, 250, .5)):
        for q in range(k):
            a = (q + o) * 2 * math.pi / k; r1 = R * w * SS; pr = r1 * math.sin(math.pi / k) * 1.12
            disc(d, cx + (r1 - pr) * math.cos(a), cy + (r1 - pr) * math.sin(a), pr, max(20, v - 90)); disc(d, cx + (r1 - pr) * math.cos(a), cy + (r1 - pr) * math.sin(a), pr * .8, v)
    disc(d, cx, cy, w * .06 * SS, 255); h = down(im, w, t); put("lot", h, carve(h, WHITE, DEEP, seed=14))
    for name in ("cof", "bpa", "bpb"):
        x, y, w, t = PAN[name]; im, d = canvas(w, t); q = min(w, t); d.rectangle([0, 0, w * SS, t * SS], fill=255)
        d.rounded_rectangle([q * .13 * SS, q * .13 * SS, (w - q * .13) * SS, (t - q * .13) * SS], radius=int(q * .16 * SS), fill=70)
        d.rounded_rectangle([q * .19 * SS, q * .19 * SS, (w - q * .19) * SS, (t - q * .19) * SS], radius=int(q * .13 * SS), fill=190 if name != "cof" else 60)
        h = down(im, w, t); put(name, h, carve(h, WHITE, DEEP, grime=.1, seed=15))
    save("pan", C); save("pan_n", normal(G(H, 1.0), 5, False))


def run(): bands(); panels()

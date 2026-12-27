"""Our own tileable cabin surfaces (512 px, seeded, all code, no photos) + four small pictures + a check sheet.
Sizes, colours and shine come from "City Legends/2026-12-27 Real SV inside against ours - study.md", parts 1, 2, 6.

    python tools/lambo/cabin_tex.py            everything
    python tools/lambo/cabin_tex.py sets|pictures|json|sheet|check

The part's colour is multiplied with the colour map, so those maps are neutral and light (mean 235-245).
Normal maps are OpenGL (green = up), like all our other sets. Out: imports/sync/cabin, sheet: build/cabin_lp750/v2.
"""

import json
import os
import sys
import time

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as nd
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "imports", "sync", "cabin")
SHEET = os.path.join(ROOT, "build", "cabin_lp750", "v2", "textures_sheet.png")
N = 512
FONTS = "C:/Windows/Fonts/"

# name: tile in cm (3 studs = 1 m), start colours per use (study, part 2)
SETS = {
    "suede": dict(cm=40.0, uses={
        "roof, pillars": [30, 30, 31], "dash top": [52, 52, 53], "tunnel sides": [34, 34, 35],
        "seat middle": [36, 36, 37], "wheel rim top and bottom": [30, 30, 31], "sun visor": [32, 32, 33]}),
    "leather": dict(cm=30.0, uses={
        "dash face, tunnel top, console cheeks": [46, 47, 49], "seat sides": [26, 26, 27],
        "wheel rim sides": [28, 28, 29]}),
    "hard": dict(cm=20.0, uses={
        "wheel hub": [44, 44, 46], "column, cover behind the wheel": [24, 24, 25], "vent slats": [22, 22, 23],
        "flat buttons, wheel pods": [24, 25, 26]}),
    "carpet": dict(cm=20.0, uses={"floor, mats": [30, 30, 31]}),
    "metal": dict(cm=20.0, uses={
        "paddles, pedals": [95, 96, 98], "vent tabs": [95, 96, 98], "flip switch tips": [170, 172, 175]}),
    "carbon": dict(cm=12.8, uses={
        "door panel, screen hood, console plate": [20, 20, 22], "sills, tub": [22, 22, 24]}),
    "piano": dict(cm=20.0, uses={"console middle, switch base": [8, 8, 9], "wheel spokes": [8, 8, 9]}),
}


# ---------- helpers: everything wraps round, so every map tiles ----------
def blur(a, su, sv=None, deg=0.0):
    """Wrap-around gaussian blur; su/sv = sigma along/across the direction deg."""
    sv = su if sv is None else sv
    fy = np.fft.fftfreq(a.shape[0])[:, None]
    fx = np.fft.rfftfreq(a.shape[1])[None, :]
    c, s = np.cos(np.radians(deg)), np.sin(np.radians(deg))
    u, v = fx * c + fy * s, -fx * s + fy * c
    g = np.exp(-2 * np.pi ** 2 * ((u * su) ** 2 + (v * sv) ** 2))
    return np.fft.irfft2(np.fft.rfft2(a) * g, s=a.shape)


def unit(a):
    return (a - a.mean()) / (a.std() + 1e-9)


def noise(rng, su, sv=None, deg=0.0, n=N):
    return unit(blur(rng.standard_normal((n, n)), su, sv, deg))


def band(rng, lo, hi, n=N):
    """Clouds between two sizes only: nothing bigger than hi, so no blotch stands out in the repeat."""
    a = rng.standard_normal((n, n))
    return unit(blur(a, lo) - blur(a, hi))


def warp(a, rng, px, size):
    n = a.shape[0]
    yy, xx = np.mgrid[0:n, 0:n].astype(float)
    return nd.map_coordinates(a, [yy + px * noise(rng, size, n=n), xx + px * noise(rng, size, n=n)],
                              order=1, mode="grid-wrap")


def soft(a, k=2.0):
    return np.tanh(a / k) * k


def normal(h, strength):
    """OpenGL normal from a height map (pixels), as float x, y, z."""
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5 * strength
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5 * strength
    n = np.dstack([-dx, dy, np.ones_like(dx)])
    return n / np.linalg.norm(n, axis=2, keepdims=True)


def half(a):
    """2x bigger work size down to N: clean small grain without stairs."""
    return (a[0::2, 0::2] + a[1::2, 0::2] + a[0::2, 1::2] + a[1::2, 1::2]) / 4


def put(name, col, nor, rough, metal=None, tint=(1.0, 1.0, 1.0), mean=240.0):
    col = col * mean / col.mean()
    for _ in range(12):  # clipping at 255 pulls the mean down a little
        col = np.clip(col, 0, 255)
        col = col + (mean - col.mean())
    rgb = np.clip(np.dstack([col * t for t in tint]), 0, 255)
    save = lambda a, k: Image.fromarray(np.round(a).astype("uint8")).save(os.path.join(OUT, f"{name}_{k}.png"))
    save(rgb, "c")
    save((nor / np.linalg.norm(nor, axis=2, keepdims=True) * 0.5 + 0.5) * 255, "n")
    save(np.clip(rough, 0, 1) * 255, "r")
    if metal is not None:
        save(np.full((N, N), metal * 255.0), "m")


def cells(rng, size, n, jitter=0.45, stretch=1.0):
    """Leather-like grain: distance to the two nearest of many wrapped points. Returns valley 0..1 and a cell number."""
    k = max(4, int(round(n / size)))
    gy, gx = np.mgrid[0:k, 0:k]
    p = np.stack([gx + 0.5 * (gy % 2), gy], -1).reshape(-1, 2) + 0.5
    p = ((p + rng.uniform(-jitter, jitter, p.shape)) / k) % 1.0
    yy, xx = np.mgrid[0:n, 0:n]
    q = (np.stack([xx, yy], -1).reshape(-1, 2) + 0.5) / n
    d, i = cKDTree(p, boxsize=1.0).query(q, k=2, workers=-1)
    edge = (d[:, 1] - d[:, 0]) * k  # 0 on the border between two cells
    return edge.reshape(n, n), i[:, 0].reshape(n, n), len(p)


# ---------- the seven sets ----------
def suede():
    """Nap: tiny speckle, clouds of 3-8 cm and brushed strokes with one crisp side (hand marks in the pile)."""
    rng = np.random.default_rng(4101)
    acc = np.zeros((N, N))
    for _ in range(760):  # more of them melt into a camouflage pattern
        L, w = rng.uniform(40, 140), rng.uniform(10, 34)  # 3-11 cm long, 1-3 cm wide
        a = np.radians(rng.normal(28, 28))
        r = int(L / 2 + w) + 2
        cy, cx = rng.uniform(0, N, 2)
        iy, ix = int(cy), int(cx)
        yy, xx = np.mgrid[-r:r + 1, -r:r + 1].astype(float)
        yy, xx = yy - (cy - iy), xx - (cx - ix)
        u, v = xx * np.cos(a) + yy * np.sin(a), -xx * np.sin(a) + yy * np.cos(a)
        v = v + (u / L) ** 2 * w * rng.uniform(-1, 1)  # a slight bend
        lon = np.clip(1 - (2 * u / L) ** 2, 0, 1)
        v = v * rng.choice([-1, 1])
        acr = np.clip(v / 1.6, 0, 1) * np.clip(1 - v / w, 0, 1)  # crisp on one side, fading on the other
        acc[np.ix_((np.arange(-r, r + 1) + iy) % N, (np.arange(-r, r + 1) + ix) % N)] += (
            lon * acr * rng.choice([-1, 1]) * rng.uniform(0.5, 1))
    strokes = soft(unit(warp(acc, rng, 3.0, 22)), 1.8)
    clouds = soft(unit(warp(noise(rng, 16, 9, 28), rng, 9, 14)), 1.6)
    nap = noise(rng, 1.3, 0.55, 28)
    lay = unit(0.85 * clouds + 0.7 * strokes)
    lay = soft(unit(lay - blur(lay, 42)), 1.7)  # nothing bigger than about 10 cm, or the tile shows
    col = 237 + 7.0 * lay + 3.8 * nap + 1.6 * noise(rng, 0.5)
    nor = normal(noise(rng, 0.55) * 0.018, 1.0)  # suede has tone, no relief
    put("suede", col, nor, 0.925 - 0.026 * lay + 0.010 * nap, mean=237)


def leather():
    """Fine pebble grain; the main cells are 1.8 mm because a phone cannot show smaller ones, with finer ones inside."""
    rng = np.random.default_rng(4102)
    n = N * 2
    px = n / 300.0  # px per mm
    e, idx, m = cells(rng, 1.55 * px, n, 0.50)
    e2, _, _ = cells(rng, 0.85 * px, n, 0.50)
    big = np.clip(warp(e, rng, 1.8, 5) / 0.42, 0, 1) ** 0.7
    small = np.clip(warp(e2, rng, 1.0, 4) / 0.6, 0, 1) ** 0.7
    tall = rng.uniform(0.75, 1.0, m)[idx]
    h = blur(big * tall * (0.86 + 0.10 * soft(noise(rng, 16, n=n))) + 0.4 * small, 0.8)
    cloud = soft(band(rng, 22, 44, n), 1.2)
    col = half(h) * 25 + half(cloud) * 1.5
    nor = normal(h, 0.52)
    rough = 0.655 - 0.07 * half(h) + 0.010 * half(cloud)
    put("leather", 200 + col, np.dstack([half(nor[..., i]) for i in range(3)]), rough, mean=239)


def hard():
    """Moulded plastic: flat-topped pebbles of 1.3 mm with narrow valleys, even everywhere."""
    rng = np.random.default_rng(4103)
    n = N * 2
    px = n / 200.0
    e, idx, m = cells(rng, 1.35 * px, n, 0.40)
    top = np.clip(warp(e, rng, 1.3, 6) / 0.34, 0, 1)
    h = blur(top * rng.uniform(0.85, 1.0, m)[idx], 1.0)
    fine = noise(rng, 1.4, n=n)
    col = half(h) * 24 + half(band(rng, 30, 80, n)) * 1.0
    nor = normal(h * 1.0 + fine * 0.05, 0.85)
    put("hard", 200 + col, np.dstack([half(nor[..., i]) for i in range(3)]), 0.725 - 0.07 * half(h) + 0.006 * half(fine),
        mean=240)


def carpet():
    """Low loop pile: staggered rows of small yarn loops, 2.5 x 2.9 mm, each a little different."""
    rng = np.random.default_rng(4104)
    n = N * 2
    cols, rows = 80, 70  # loops across 20 cm; rows even so the stagger wraps
    gy, gx = np.mgrid[0:rows, 0:cols]
    cx = (gx + 0.5 * (gy % 2) + 0.5 + rng.uniform(-0.48, 0.48, gx.shape)) / cols * n
    cy = (gy + 0.5 + rng.uniform(-0.48, 0.48, gx.shape)) / rows * n
    h = np.zeros((n, n))
    tone = np.zeros((n, n))
    twist = np.zeros((n, n))
    r = 11
    yy0, xx0 = np.mgrid[-r:r + 1, -r:r + 1].astype(float)
    for x, y in zip(cx.ravel(), cy.ravel()):
        ix, iy = int(x), int(y)
        a = rng.uniform(0, np.pi)
        xx, yy = xx0 - (x - ix), yy0 - (y - iy)
        u, v = xx * np.cos(a) + yy * np.sin(a), -xx * np.sin(a) + yy * np.cos(a)
        d = (u / 5.6) ** 2 + (v / rng.uniform(7.0, 9.5)) ** 2
        b = np.sqrt(np.clip(1 - d, 0, 1)) * rng.uniform(0.65, 1.0)
        at = np.ix_((np.arange(-r, r + 1) + iy) % n, (np.arange(-r, r + 1) + ix) % n)
        on = b > h[at]
        h[at] = np.where(on, b, h[at])
        tone[at] = np.where(on, rng.normal(0, 1), tone[at])
        twist[at] = np.where(on, np.sin((u + v * 0.8) * 1.5), twist[at])
    h = blur(h, 0.8)
    fuzz = noise(rng, 1.3, n=n)
    col = 184 + half(np.sqrt(np.clip(h, 0, 1))) * 50 + half(tone) * 4 + half(twist * h) * 7 + half(fuzz) * 8 + half(soft(band(rng, 24, 48, n), 1.2)) * 1.6
    nor = normal(h * 0.75 + twist * h * 0.40 + fuzz * 0.30, 0.42)
    put("carpet", col, np.dstack([half(nor[..., i]) for i in range(3)]), 0.985 - 0.025 * half(h), mean=236)


def metal():
    """Satin cast metal like the paddles: fine sparkle and only a hint of a brush direction."""
    rng = np.random.default_rng(4105)
    brush = noise(rng, 38, 0.55)
    grain = noise(rng, 0.6)
    broad = soft(band(rng, 10, 22), 1.2)
    col = 241 + 2.6 * brush + 2.6 * grain + 0.6 * broad
    nor = normal(brush * 0.008 + grain * 0.009, 1.0)
    put("metal", col, nor, 0.45 + 0.016 * brush + 0.014 * grain + 0.006 * broad, metal=1.0, mean=241)


TOW = 8  # px per carbon thread: 64 threads in 12.8 cm = 2 mm each, one diagonal line every 5.7 mm


def carbon(name="carbon", dark=0.70, gap=0.72, mean=235.0):
    """2 x 2 twill under flat clear lacquer. One thread family is lighter, as if a window lies to the side."""
    rng = np.random.default_rng(4106)
    k = 4  # work size
    n, t = N * k, TOW * k
    yy, xx = np.mgrid[0:n, 0:n] + 0.5
    i, j = (xx // t).astype(int), (yy // t).astype(int)
    up = ((i + j) % 4) < 2  # the upright thread lies on top
    fx, fy = xx / t - i - 0.5, yy / t - j - 0.5
    # place along the visible float of two cells, -1..1
    first = np.where(up, (i + j) % 4 == 0, (i + j) % 4 == 2)
    along = np.where(first, -0.5, 0.5) + np.where(up, fy, fx)
    across = np.where(up, fx, fy)
    roof = np.clip(1 - (np.abs(across) * 2) ** 5, 0, 1) * np.clip(1 - np.abs(along) ** 7, 0, 1)
    fib = np.where(up, noise(rng, 60, 1.6, 90, n), noise(rng, 60, 1.6, 0, n))
    m = N // TOW
    per = rng.normal(0, 1, (2, m, m))  # each thread piece its own small tone
    start = np.where(first, 0, 1)
    tone = np.where(up, per[0][(j - start) % m, i % m], per[1][j % m, (i - start) % m])
    light = np.where(up, 1.0, dark)
    light = light * (1 + np.where(up, 0.10, 0.16) * along)  # sheen runs along the thread
    a = light * (1 + 0.018 * tone + 0.022 * fib) * (gap + (1 - gap) * roof)
    small = lambda q: q.reshape(N, k, N, k).mean(axis=(1, 3))
    h = small(roof)
    nor = normal(blur(h, 1.2), 0.05)
    put(name, small(a) * 250, nor, 0.125 + 0.015 * (1 - h), tint=(0.995, 0.997, 1.0), mean=mean)


def carbon_strong():
    carbon("carbon_strong", 0.52, 0.42, 172.0)
    for k in "nr":  # the same as carbon_n and carbon_r
        os.remove(os.path.join(OUT, f"carbon_strong_{k}.png"))


def piano():
    """Black lacquer: flat. Only tiny dust: a touch lighter and dull, seen as pin pricks in a reflection."""
    rng = np.random.default_rng(4107)
    col = np.full((N, N), 238.0) + noise(rng, 30) * 0.6
    rough = np.full((N, N), 0.14) + noise(rng, 24) * 0.006
    k = 520  # about 1.3 specks per square cm
    y, x = rng.integers(0, N, (2, k))
    s = rng.uniform(0.35, 1.0, k) ** 1.5
    col[y, x] += 17 * s
    rough[y, x] += 0.42 * s
    x2 = (x[:60] + rng.integers(0, 2, 60)) % N  # a few are two pixels long
    y2 = (y[:60] + 1) % N
    col[y2, x2] += 12 * s[:60]
    rough[y2, x2] += 0.3 * s[:60]
    nor = np.zeros((N, N, 3))
    nor[..., 2] = 1.0
    put("piano", col, nor, rough, mean=238)


# ---------- pictures ----------
def font(name, size):
    return ImageFont.truetype(FONTS + name, size)


def lin(c):
    return (np.asarray(c, float) / 255) ** 2.2


def emblem():
    """Our own badge: dark satin six-sided plate, gold line, angular ZV. Read at 30 x 34 px on a phone, so bold."""
    k = 4
    W, H = 256 * k, 288 * k
    cx, cy = W / 2, H / 2

    def six(r):  # upright six-sided plate, longer than wide
        return [(cx + r * x, cy + r * y) for x, y in
                [(0, -1.12), (0.98, -0.60), (0.98, 0.60), (0, 1.12), (-0.98, 0.60), (-0.98, -0.60)]]

    def mask(polys):
        im = Image.new("L", (W, H), 0)
        d = ImageDraw.Draw(im)
        for p in polys:
            d.polygon(p, fill=255)
        return nd.gaussian_filter(np.asarray(im, float) / 255, 1.2)

    z = [(3, 6), (49, 6), (46, 18), (22, 45), (43, 45), (40, 57), (-3, 57), (0, 45), (25, 18), (0, 18)]
    v = [(55, 6), (69, 6), (72, 37), (91, 6), (106, 6), (74, 57), (61, 57)]
    s, ox, oy = 1.60 * k, cx - 1.60 * k * 51.5, cy - 1.60 * k * 31.5 * 1.18
    pt = lambda p: [(ox + x * s, oy + y * s * 1.18) for x, y in p]
    plate, line, inner = mask([six(125 * k)]), mask([six(113 * k)]), mask([six(105.5 * k)])
    gold = np.clip(line - inner, 0, 1)
    letters = mask([pt(z), pt(v)])
    yy, xx = np.mgrid[0:H, 0:W] / float(H)
    rng = np.random.default_rng(4110)
    satin = nd.gaussian_filter1d(rng.standard_normal((H, W)), 60, axis=1)
    satin /= satin.std()

    def relief(m, depth, soft_px):
        g = nd.gaussian_filter(m, soft_px * k) * depth * k
        gy, gx = np.gradient(g)
        return np.clip((-gx * 0.5 - gy * 0.85) * -1, -0.9, 0.9)  # light from the upper left

    base = np.ones((H, W, 3)) * np.array([44, 44, 46.0])  # the hub's colour round the badge
    dark = np.array([21, 21, 23.0]) + ((0.62 - yy - 0.35 * xx) * 26)[..., None] + satin[..., None] * 1.2
    out = base * (1 - plate[..., None]) + dark * plate[..., None]
    out = out + (relief(plate, 10, 1.3) * 40)[..., None]
    g = np.array([206, 164, 84.0]) * (1.0 + 0.30 * (0.5 - yy) + satin * 0.012)[..., None]
    for m, dep in ((gold, 7), (letters, 9)):
        shade = 1 + relief(m, dep, 0.9) * 0.55
        sh = np.roll(np.roll(nd.gaussian_filter(m, 2.2 * k), 2 * k, 0), k, 1)
        out = out * (1 - 0.55 * (sh * (1 - m))[..., None])
        out = out * (1 - m[..., None]) + g * shade[..., None] * m[..., None]
    im = Image.fromarray(np.clip(out, 0, 255).astype("uint8")).resize((256, 288), Image.LANCZOS)
    im.save(os.path.join(OUT, "emblem.png"))


def screen_radio():
    """Centre screen, radio page: amber list, chosen line white, blue-grey round corner tabs, clock and warmth below."""
    k = 2
    W, H = 1024 * k, 576 * k
    im = Image.new("RGB", (W, H), (5, 6, 8))
    glow = np.asarray(im, float)
    yy, xx = np.mgrid[0:H, 0:W]
    r = np.hypot((xx / W - 0.5) * 1.1, yy / H - 0.45)
    glow = glow + np.clip(1 - r * 1.7, 0, 1)[..., None] * np.array([7, 8, 11.0])
    im = Image.fromarray(np.clip(glow, 0, 255).astype("uint8"))
    d = ImageDraw.Draw(im)
    amber, dim, white, tab = (246, 170, 44), (150, 104, 30), (246, 248, 250), (74, 94, 118)
    P = lambda *a: tuple(v * k for v in a)
    # corner tabs: quarter discs with a lighter rim and a darker heart
    for cx, cy, a0 in ((0, 0, 0), (1024, 0, 90), (1024, 576, 180), (0, 576, 270)):
        for rad, c in ((168, (128, 152, 178)), (164, tab), (150, (56, 73, 94)), (112, (30, 40, 54)), (108, (14, 19, 26))):
            d.pieslice(P(cx - rad * 1.25, cy - rad * 0.86, cx + rad * 1.25, cy + rad * 0.86), a0, a0 + 90, fill=c)
    f = font("bahnschrift.ttf", 27 * k)
    f.set_variation_by_name("SemiBold")
    for x, y, t, anc in ((20, 26, "PRESET", "lm"), (1004, 26, "BAND", "rm"), (1004, 550, "SOUND", "rm"), (20, 550, "TUNE", "lm")):
        d.text(P(x, y), t, font=f, fill=(188, 204, 220), anchor=anc)
    head = font("bahnschrift.ttf", 44 * k)
    head.set_variation_by_name("SemiBold")
    d.text(P(512, 45), "FM RADIO", font=head, fill=amber, anchor="mm")
    d.line(P(262, 82, 762, 82), fill=dim, width=3 * k)
    row = font("bahnschrift.ttf", 47 * k)
    row.set_variation_by_name("SemiBold")
    rows = [("89.8", "Inya FM"), ("92.4", "Kandawgyi Gold"), ("94.6", "Pansodan Jazz"), ("97.1", "Hledan Hits"),
            ("99.5", "Thanlyin Talk"), ("103.3", "Kamayut Night")]
    for n, (mhz, name) in enumerate(rows):
        y = 122 + n * 63
        on = n == 0
        if on:
            d.rounded_rectangle(P(214, y - 29, 810, y + 29), 10 * k, fill=(33, 41, 52), outline=(96, 116, 140), width=2 * k)
            d.polygon([P(192, y - 13), P(192, y + 13), P(207, y)], fill=white)
        d.text(P(366, y + 1), mhz, font=row, fill=white if on else amber, anchor="rm")
        d.text(P(406, y + 1), name, font=row, fill=white if on else amber, anchor="lm")
    d.line(P(262, 494, 762, 494), fill=dim, width=3 * k)
    foot = font("bahnschrift.ttf", 42 * k)
    foot.set_variation_by_name("SemiBold")
    d.text(P(452, 535), "10:32", font=foot, fill=white, anchor="rm")
    d.text(P(572, 535), "31\u00b0C", font=foot, fill=white, anchor="lm")
    d.line(P(512, 516, 512, 554), fill=dim, width=3 * k)
    im.resize((1024, 576), Image.LANCZOS).save(os.path.join(OUT, "screen_radio.png"))


def dash_script():
    """Our own word in gloss black script, raised: a light upper edge, a dark body, a thin lower gleam."""
    k = 4
    W, H = 512 * k, 128 * k
    im = Image.new("L", (W * 2, H * 2), 0)
    d = ImageDraw.Draw(im)
    f = font("segoescb.ttf", 88 * k)
    d.text((W, H), "Enfurecido", font=f, fill=255, anchor="mm")
    sh = 0.22  # lean
    im = im.transform(im.size, Image.AFFINE, (1, sh, -sh * H, 0, 1, 0), Image.BICUBIC)
    im = im.crop(im.getbbox())
    pad = 9 * k
    fw, fh = W - 2 * pad, H - 2 * pad - 6 * k
    s = min(fw / im.width, fh / im.height)
    im = im.resize((int(fw), int(im.height * s)), Image.LANCZOS)
    m = Image.new("L", (W, H), 0)
    m.paste(im, (pad, (H - 6 * k - im.height) // 2))
    a = np.asarray(m, float) / 255
    # one swinging line under the word, thick in the middle, out of the last letter
    yy, xx = np.mgrid[0:H, 0:W]
    t = np.clip((xx / k - 96) / 372, 0, 1)
    mid = (117 - 9 * np.sin(t * np.pi * 0.95) * (0.4 + t)) * k
    thick = 2.6 * k * np.sin(np.pi * t) ** 0.6
    a = np.maximum(a, np.clip((thick - np.abs(yy - mid)) / k + 0.5, 0, 1) * (t > 0) * (t < 1))
    a = nd.gaussian_filter(a, 0.8)
    h = np.sqrt(nd.distance_transform_edt(a > 0.5))
    h = nd.gaussian_filter(h, 1.1 * k)
    gy, gx = np.gradient(h)
    ny = -gy * 6.0
    nz = 1 / np.sqrt(1 + (gx * 6) ** 2 + (gy * 6) ** 2)
    up = np.clip(ny * nz * -1, -1, 1)  # > 0 where the surface looks up
    gleam = np.clip((-up - 0.35) / 0.35, 0, 1) ** 1.5
    sky = np.clip((up - 0.42) / 0.30, 0, 1) ** 1.3
    v = 9 + 10 * nz + gleam * 26 + sky * 150
    rgb = np.dstack([v, v * 1.01, v * 1.05, a * 255])
    im = Image.fromarray(np.clip(rgb, 0, 255).astype("uint8"), "RGBA")
    # colour under the clear pixels = black, so small copies get no light edge
    im.resize((512, 128), Image.LANCZOS).save(os.path.join(OUT, "dash_script.png"))


def airbag_strip():
    k = 4
    im = Image.new("RGB", (512 * k, 64 * k), (8, 8, 9))
    d = ImageDraw.Draw(im)
    f = font("bahnschrift.ttf", 33 * k)
    f.set_variation_by_name("SemiBold")
    words, off = "PASSENGER AIR BAG", "OFF"
    a, b = d.textlength(words, font=f), d.textlength(off, font=f)
    x = (512 * k - a - b - 22 * k) / 2
    d.text((x, 33 * k), words, font=f, fill=(104, 106, 108), anchor="lm")
    d.text((x + a + 22 * k, 33 * k), off, font=f, fill=(255, 134, 26), anchor="lm")
    im.resize((512, 64), Image.LANCZOS).save(os.path.join(OUT, "airbag_strip.png"))


# ---------- the list for the uploader ----------
def variants():
    out = {}
    for name, s in SETS.items():
        files = {"ColorMap": f"{name}_c.png", "NormalMap": f"{name}_n.png", "RoughnessMap": f"{name}_r.png"}
        if name == "metal":
            files["MetalnessMap"] = "metal_m.png"
        extra = {}
        if name == "carbon":  # the weave needs more contrast than a mean of 235 can hold
            q = (np.asarray(Image.open(os.path.join(OUT, "carbon_strong_c.png")).convert("RGB"), float) ** 2.2).mean(axis=(0, 1)) ** (1 / 2.2)
            extra = {"strongerWeave": {
                "ColorMap": "carbon_strong_c.png", "colourMapMean": [round(float(v)) for v in q],
                "why": "same weave, darker gaps; on the check sheet only this one still reads as carbon at 60 cm on a phone",
                "partColour": {u: [round(v * 255 / k) for v, k in zip(rgb, q)] for u, rgb in s["uses"].items()},
                "partColourOnSheet": [round(v * 255 / k) for v, k in zip((27, 27, 29), q)]}}
        c = np.asarray(Image.open(os.path.join(OUT, f"{name}_c.png")).convert("RGB"), float)
        avg = (c ** 2.2).mean(axis=(0, 1)) ** (1 / 2.2)
        out["CL_Cabin" + name.capitalize()] = {
            "files": files,
            "StudsPerTile": round(s["cm"] * 0.03, 4),
            "BaseMaterial": "SmoothPlastic",
            "MaterialPattern": "Regular",
            "colourMapMean": [round(float(v)) for v in avg],
            "startColour": s["uses"],
            # part colour that gives the study's colour on screen after the map is multiplied in
            "partColour": {u: [min(255, round(v * 255 / m)) for v, m in zip(rgb, avg)] for u, rgb in s["uses"].items()},
            **extra,
        }
    out["_note"] = ("startColour = the look wanted (study, part 2). partColour = startColour divided by the map's mean: "
                    "set this one on the part. BaseMaterial must stay SmoothPlastic, CarSkin's cabinMaterial changes others.")
    with open(os.path.join(OUT, "variants.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, indent=1)


# ---------- check sheet ----------
def load(name):
    of = lambda k: name if k == "c" else name.replace("_strong", "")
    g = lambda k: np.asarray(Image.open(os.path.join(OUT, f"{of(k)}_{k}.png")).convert("RGB" if k in "cn" else "L"), float) / 255
    n = g("n") * 2 - 1
    return np.dstack([g("c") ** 2.2, n, g("r")])  # 3 colour (linear), 3 normal, 1 roughness


def shade(m, V, B, base, metal):
    """Small light model: one sun from the upper left, a dim sky, and a bright window that glossy things mirror."""
    alb = m[..., :3] * lin(base)
    nx, ny = m[..., 3], m[..., 4]
    n = B + np.dstack([nx, ny, np.zeros_like(nx)])
    n = n / np.linalg.norm(n, axis=2, keepdims=True)
    r = np.clip(m[..., 6], 0.05, 1)
    dot = lambda a, b: np.clip((a * b).sum(-1), 0, 1)
    L = np.array([-0.62, 0.52, 0.58])
    L = L / np.linalg.norm(L)
    h = V + L
    h = h / np.linalg.norm(h, axis=2, keepdims=True)
    nl, nv, nh, vh = dot(n, L), dot(n, V) + 1e-3, dot(n, h), dot(V, h)
    f0 = alb if metal else np.full_like(alb, 0.04)
    a2 = r ** 4
    D = a2 / (np.pi * (nh ** 2 * (a2 - 1) + 1) ** 2 + 1e-7)
    k = (r + 1) ** 2 / 8
    G = 1 / ((nl * (1 - k) + k) * (nv * (1 - k) + k) * 4)
    F = f0 + (1 - f0) * ((1 - vh) ** 5)[..., None]
    sun = 3.0
    R = 2 * (n * V).sum(-1)[..., None] * n - V
    w = 0.03 + 0.55 * r  # softer window with roughness
    sm = lambda x: 1 / (1 + np.exp(-np.clip(x / (w * 0.25), -40, 40)))
    window = sm(R[..., 1] - 0.10) * sm(0.34 - R[..., 1])
    env = 0.10 + 0.25 * np.clip(R[..., 1] * 0.5 + 0.5, 0, 1) + 1.5 * window
    Fe = f0 + (np.maximum(1 - r[..., None], f0) - f0) * ((1 - nv) ** 5)[..., None]
    out = (0 if metal else 1) * alb * (nl * sun + 0.55)[..., None] + (D * G * nl * sun)[..., None] * F + Fe * env[..., None]
    return np.clip(out * 1.35, 0, 1) ** (1 / 2.2) * 255


def flat_panel(m, cm, pxcm, w, h, base, metal, bend=0.16):
    """Straight on, at a real size of pxcm screen pixels per cm; the maps are averaged first, like small copies."""
    t = max(8, int(round(cm * pxcm)))
    s = np.dstack([np.asarray(Image.fromarray(np.tile(m[..., i], (3, 3)).astype("float32")).resize((3 * t, 3 * t), Image.BILINEAR))
                   [t:2 * t, t:2 * t] for i in range(7)])
    reps = (h // t + 1, w // t + 1, 1)
    p = np.tile(s, reps)[:h, :w]
    yy, xx = np.mgrid[0:h, 0:w]
    B = np.dstack([(xx / w - 0.5) * 2 * bend, (0.5 - yy / h) * 2 * bend, np.ones((h, w))])
    V = np.zeros((h, w, 3)) + [0, 0, 1.0]
    return shade(p, V, B, base, metal)


def low_panel(m, cm, w, h, base, metal, shift=0.0):
    """Seen at a flat angle (a dash top): eye 16 cm above it, looking from 25 cm to 1.5 m away, phone pixels."""
    pyr = [m]
    while pyr[-1].shape[0] > 1:
        q = pyr[-1]
        pyr.append((q[0::2, 0::2] + q[1::2, 0::2] + q[0::2, 1::2] + q[1::2, 1::2]) / 4)
    foc, eye = 600.0, 16.0  # 10 px per cm at 60 cm
    yy, xx = np.mgrid[0:h, 0:w]
    down = (yy + 64.0) / foc
    dist = eye / down
    X, Z = (xx - w / 2) / foc * dist + shift, dist
    tex = N / cm
    fx, fz = dist / foc * tex, dist ** 2 / (eye * foc) * tex  # texture px per screen px, sideways and in depth
    lod = np.clip(np.log2(np.maximum(np.maximum(fx, fz / 4), 1e-3)), 0, len(pyr) - 1.001)  # 4x sideways filter
    out = np.zeros((h, w, 7))
    lo = lod.astype(int)
    for l in np.unique(np.r_[lo.ravel(), lo.ravel() + 1]):
        wt = np.where(lo == l, 1 - (lod - lo), np.where(lo + 1 == l, lod - lo, 0))
        n = pyr[l].shape[0]
        for tap in (-0.375, -0.125, 0.125, 0.375):
            c = [(-(Z + tap * dist ** 2 / (eye * foc)) / cm * n - 0.5), X / cm * n - 0.5]
            for i in range(7):
                out[..., i] += 0.25 * wt * nd.map_coordinates(pyr[l][..., i], c, order=1, mode="grid-wrap")
    d = np.dstack([-(xx - w / 2) / foc, down, np.ones((h, w))])
    V = d / np.linalg.norm(d, axis=2, keepdims=True)
    # the board lies flat: turn its own x, y, z (y = away) into the picture's
    nx, ny, nz = out[..., 3].copy(), out[..., 4].copy(), out[..., 5]
    q = out.copy()
    q[..., 3], q[..., 4] = nx, 0
    B = np.dstack([np.zeros((h, w)), nz, -ny])
    return shade(q, V, B, base, metal)


def sheet():
    show = {"suede": [52, 52, 53], "leather": [46, 47, 49], "hard": [44, 44, 46], "carpet": [30, 30, 31],
            "metal": [95, 96, 98], "carbon": [27, 27, 29], "carbon_strong": [27, 27, 29], "piano": [8, 8, 9]}
    f, fs = font("bahnschrift.ttf", 26), font("bahnschrift.ttf", 18)
    H = {"suede": 800, "leather": 600}
    pics = 330
    rows = dict(SETS)
    rows = {**{n: rows[n] for n in list(rows)[:6]}, "carbon_strong": rows["carbon"], "piano": rows["piano"]}
    total = 60 + sum(H.get(n, 400) + 44 for n in rows) + pics
    im = Image.new("RGB", (2240, total), (96, 97, 99))
    d = ImageDraw.Draw(im)
    for x, t in ((20, "phone at 60 cm: 10 px per cm, at least 2 x 2 tiles"), (840, "3x closer: 30 px per cm"),
                 (1660, "flat angle, phone px / map 1:1 / roughness")):
        d.text((x, 16), t, font=f, fill="white")
    y = 60
    for n, s in rows.items():
        m, cm, h, metal = load(n), s["cm"], H.get(n, 400), n == "metal"
        # study colour = what must be seen, so divide the map's mean out
        base = np.asarray(show[n]) / ((m[..., :3].mean(axis=(0, 1))) ** (1 / 2.2))
        put_im = lambda a, x, yy: im.paste(Image.fromarray(np.clip(a, 0, 255).astype("uint8")), (x, yy))
        d.text((20, y), f"{n}   tile {cm:g} cm = {cm * 0.03:.3g} studs   colour {show[n]}", font=fs, fill="white")
        put_im(flat_panel(m, cm, 10, 800, h, base, metal), 20, y + 26)
        put_im(flat_panel(m, cm, 30, 800, h, base, metal), 840, y + 26)
        put_im(low_panel(m, cm, 560, 200, base, metal), 1660, y + 26)
        c = np.asarray(Image.open(os.path.join(OUT, f"{n}_c.png")).convert("RGB"))
        r = np.asarray(Image.open(os.path.join(OUT, f"{n.replace('_strong', '')}_r.png")).convert("RGB"))
        put_im(c[:190, :275], 1660, y + 26 + 210)
        put_im(r[:190, :275], 1945, y + 26 + 210)
        y += h + 44
    d.text((20, y), "pictures: large (screen and strip at half size), then the size on a phone at 60 cm", font=fs, fill="white")
    x = 20
    for name, real in (("emblem", 30), ("screen_radio", 150), ("dash_script", 135), ("airbag_strip", 65)):
        p = Image.open(os.path.join(OUT, name + ".png")).convert("RGBA")
        back = Image.new("RGBA", p.size, (92, 94, 97, 255) if name == "dash_script" else (0, 0, 0, 255))
        p = Image.alpha_composite(back, p).convert("RGB")
        big = p.resize((int(p.width * 0.5), int(p.height * 0.5)), Image.LANCZOS) if name in ("screen_radio", "airbag_strip") else p
        big = big.crop((0, 0, big.width, min(big.height, 290)))
        im.paste(big, (x, y + 28))
        im.paste(p.resize((real, round(real * p.height / p.width)), Image.LANCZOS), (x + big.width + 10, y + 28))
        x += big.width + real + 30
    im.save(SHEET)
    print("sheet", im.size, SHEET)


def check():
    """Seams, mean, neutrality, normal length. A seam = the step over the edge is bigger than steps inside."""
    bad = 0
    for n in SETS:
        for k in "cnr" + ("m" if n == "metal" else ""):
            a = np.asarray(Image.open(os.path.join(OUT, f"{n}_{k}.png")), float)
            a = a if a.ndim == 3 else a[..., None]
            assert a.shape[:2] == (N, N)
            worst = 0.0
            for ax in (0, 1):
                step = np.abs(a - np.roll(a, 1, ax)).mean(axis=(1 - ax, 2))
                same = step[TOW::TOW] if n == "carbon" else step[1:]  # carbon: compare thread edges with thread edges
                worst = max(worst, step[0] / (same.max() + 1e-6))
            line = f"{n}_{k}  mean {a.mean():6.1f}  std {a.std():5.2f}  1-99% {np.percentile(a, 1):.0f}-{np.percentile(a, 99):.0f}  seam {worst:.2f}"
            fail = worst > 1.15 or (k == "c" and not 234 <= a.mean() <= 246)
            if k == "n":
                v = a / 127.5 - 1
                line += f"  length {np.linalg.norm(v, axis=2).mean():.3f}  tilt max {np.degrees(np.arccos(np.clip(v[..., 2], -1, 1))).max():.0f} deg"
                fail |= abs(v[..., :2].mean()) > 0.01
            print(line, " FAIL" if fail else "")
            bad += fail
    print("check:", "FAIL" if bad else "PASS")


if __name__ == "__main__":
    what = sys.argv[1:] or ["sets", "pictures", "json", "sheet", "check"]
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(os.path.dirname(SHEET), exist_ok=True)
    jobs = []
    if "sets" in what:
        jobs += [suede, leather, hard, carpet, metal, carbon, carbon_strong, piano]
    jobs += [globals()[w] for w in what if w in SETS]
    if "pictures" in what:
        jobs += [emblem, screen_radio, dash_script, airbag_strip]
    jobs += [j for w, j in (("json", variants), ("sheet", sheet), ("check", check)) if w in what]
    for j in jobs:
        t0 = time.time()
        j()
        print(f"{j.__name__} {time.time() - t0:.1f} s")

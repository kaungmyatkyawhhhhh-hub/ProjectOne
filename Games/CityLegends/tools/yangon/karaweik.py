"""karaweik.py (2026-12-26): Karaweik Palace on Kandawgyi lake, 1:1 (3 studs a metre, geo.py at YANGON_SCALE=1to1).

Run from Games/CityLegends (about a minute in all):
    python tools/yangon/karaweik.py            atlas + geometry + corner shadows + GLB + checks
    python tools/yangon/karaweik.py --shots    preview pictures (Blender 3.6 in the background, never the live one)
Writes imports/sync/karaweik/: karaweik.glb (6 meshes), karaweik_atlas.png (1024), karaweik_metal / _rough / _glow.png (512),
karaweik_place.json (box centre and size of every mesh), prev_*.jpg.

Sizes: vault "City Legends/2026-12-26 Karaweik - study and model.md". They come from four dated photos solved together
(camera fit, most points within 4 px) with the hull spacing of the satellite pictures as the scale.

Build frame, metres: x = along the hulls to the stern (east), y = to the north, z = up from the water.
Everything of one hull is built once at y = +C (the north hull; "o" = offset from the hull's own middle, + = lake side) and
mirrored for the south hull. Roblox frame of the model, studs: X = 3y, Y = 3z, Z = 3x (the birds look along -Z).
"""
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "imports", "sync", "karaweik")
WORK = os.path.join(ROOT, "build", "landmarks", "karaweik")
BLENDER = r"C:\Program Files\Blender Foundation\Blender 3.6\blender.exe"
SPM = 3.0            # studs a metre
C = 13.6             # hull middle from the barge's middle line
TS = 1024            # atlas size

# ------------------------------------------------------------------------------------------------ the atlas (trim sheet)
# full-width strips repeat in U; "X" is a row of single pictures. name -> height in px
STRIPS = [("scales", 108), ("petal", 40), ("feather", 40), ("carve", 64), ("band", 44), ("fascia", 28), ("gold", 40),
          ("rail", 40), ("column", 40), ("tail", 48), ("red", 44), ("roof", 72), ("medal", 64), ("grid", 28), ("arcade", 120),
          ("X", 148)]
PADY = 3
V0 = {}
_y = 2
for _n, _h in STRIPS:
    V0[_n] = (_y, _h)
    _y += _h + PADY + (1 if _n in ("tail", "red", "roof", "medal", "grid", "arcade", "rail", "column") else 0)
assert _y <= TS + 2, _y
# single pictures in the X row: name -> x, w
PIC = {}
_x = 2
for _n, _w in (("wing", 300), ("face", 200), ("eye", 80), ("ball", 80), ("rosette", 64), ("glass", 64), ("white", 84),
               ("deck", 72), ("dark", 20), ("silver", 24)):
    PIC[_n] = (_x, _w)
    _x += _w + 3
assert _x <= TS + 2, _x


def sv(name, f):
    """atlas V (0 = top of the picture) at fraction f down the strip."""
    y, h = V0[name]
    return (y + 0.6 + f * (h - 1.2)) / TS


def pic(name, u, v):
    x, w = PIC[name]
    y, h = V0["X"]
    return ((x + 0.8 + u * (w - 1.6)) / TS, (y + 0.8 + v * (h - 1.6)) / TS)


def make_atlas():
    from PIL import Image, ImageDraw
    from scipy.ndimage import gaussian_filter
    SS = 2
    W = TS * SS
    rng = np.random.default_rng(1974)
    col = np.zeros((W, W, 3), np.float32)
    met = np.zeros((W, W), np.float32)
    rou = np.full((W, W), 0.7, np.float32)
    glo = np.zeros((W, W), np.float32)

    def noise(h, w, sig):
        n = gaussian_filter(rng.standard_normal((h, w)), sig, mode="wrap")
        return (n - n.mean()) / (n.std() + 1e-6)

    STOPS = np.array([0, .3, .55, .78, 1.0])
    GOLD = np.array([(98, 62, 22), (163, 114, 42), (211, 165, 70), (236, 197, 101), (252, 230, 160)], np.float32)

    def gold(h, k=1.0, base=.56, ao=.5, leaf=.035):
        """height field (px) -> gold leaf relief lit softly from above."""
        gy, gx = np.gradient(np.pad(h, 4, mode="wrap"))
        gy, gx = gy[4:-4, 4:-4], gx[4:-4, 4:-4]
        t = base + k * np.clip(.28 * gx + .55 * gy, -.5, .5) * .55
        t += ao * np.clip((h - gaussian_filter(h, 7, mode="wrap")) / 9.0, -.45, .3)
        t += leaf * noise(*h.shape, 14) + leaf * .5 * noise(*h.shape, 3)
        t = np.clip(t, 0, 1)
        return np.stack([np.interp(t, STOPS, GOLD[:, c]) for c in range(3)], -1)

    def put(name, rgb, m=0.0, r=.7, g=0.0, x=None, w=None):
        y, h = V0[name]
        y0, y1 = y * SS, (y + h) * SS
        xs = slice(0, W) if x is None else slice(x * SS, (x + w) * SS)
        col[y0:y1, xs] = rgb
        for M, v in ((met, m), (rou, r), (glo, g)):
            M[y0:y1, xs] = v
        # the padding rows carry on the edge (or the other side, for the scales, which also repeat in V)
        n = 2 * SS
        if name == "scales":
            col[y0 - n:y0, xs], col[y1:y1 + n, xs] = rgb[-n:], rgb[:n]
        else:
            col[max(0, y0 - n):y0, xs], col[y1:y1 + n, xs] = rgb[:1], rgb[-1:]
        for M in (met, rou, glo):
            M[max(0, y0 - n):y0, xs], M[y1:y1 + n, xs] = M[y0:y0 + 1, xs], M[y1 - 1:y1, xs]

    def size(name):
        return V0[name][1] * SS, W

    def draw_mask(h, w, fn, wrap=True, blur=2.2):
        """fn(draw, dx) draws white on black; drawn three times so that it repeats sideways."""
        im = Image.new("L", (w, h), 0)
        d = ImageDraw.Draw(im)
        for dx in ((-w, 0, w) if wrap else (0,)):
            fn(d, dx)
        a = np.asarray(im, np.float32) / 255
        return gaussian_filter(a, blur, mode="wrap") * 6 + gaussian_filter(a, blur * .45, mode="wrap") * 3

    def spiral(d, cx, cy, r, turns, start, sgn, w0, w1, n=44):
        P = []
        for i in range(n + 1):
            t = i / n
            a = start + sgn * turns * 2 * math.pi * t
            q = r * (1 - t) ** .8
            P.append((cx + q * math.cos(a), cy + q * math.sin(a), w0 + (w1 - w0) * t))
        for a, b in zip(P, P[1:]):
            ww = max(1, a[2])
            d.line((a[0], a[1], b[0], b[1]), fill=255, width=int(round(ww)))
            d.ellipse((b[0] - ww / 2, b[1] - ww / 2, b[0] + ww / 2, b[1] + ww / 2), fill=255)
        e = P[-1]
        d.ellipse((e[0] - w0 * .8, e[1] - w0 * .8, e[0] + w0 * .8, e[1] + w0 * .8), fill=255)

    def leaf(d, x, y, a, L, B):
        P = []
        for i in range(13):
            t = i / 12
            P.append((t * L, B * math.sin(math.pi * t ** .7)))
        P += [(p[0], -p[1]) for p in P[::-1]]
        ca, sa = math.cos(a), math.sin(a)
        d.polygon([(x + p[0] * ca - p[1] * sa, y + p[0] * sa + p[1] * ca) for p in P], fill=255)

    def scroll_strip(h, w, n, thick, border):
        """a wavy stem with a curl in every bend, leaves between (the carving on the hull band and the gable boards)."""
        L = w / n
        def fn(d, dx):
            for i in range(n):
                x0 = dx + i * L
                up = 1 if i % 2 else -1
                r = h * .33
                cy = h / 2 + up * h * .05
                spiral(d, x0 + L / 2, cy, r, 1.35, math.pi / 2 * (1 if up > 0 else -1) + math.pi, up, thick, thick * .6)
                for k in range(4):
                    a = -up * math.pi / 2 + (k - 1.5) * .55
                    leaf(d, x0 + (L * .02 if k < 2 else L * .98), h / 2 + up * h * .1, a, h * .34, thick * .75)
                d.ellipse((x0 - thick, h / 2 - thick, x0 + thick, h / 2 + thick), fill=255)
            if border:
                d.rectangle((0, 0, w, border), fill=255)
                d.rectangle((0, h - border, w, h), fill=255)
        return fn

    X, _ = np.meshgrid(np.arange(W), np.arange(2))
    X = X[0].astype(np.float32)

    # --- scales: 6 rows of 20 (one strip = 2.8 m high, 14 m long), round lower edges, each row over the next
    h, w = size("scales")
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    nr, nc = 6, 20
    Hr, Wc = h / nr, w / nc
    best = np.zeros((h, w), np.float32)
    done = np.zeros((h, w), bool)
    tone = np.zeros((h, w), np.float32)
    rt = rng.uniform(-1, 1, (nr, nc))
    for k in range(-2, nr + 1):
        dx = ((xx / Wc + (.5 if k % 2 else 0)) % 1) - .5
        ci = np.floor(xx / Wc + (.5 if k % 2 else 0)).astype(int) % nc
        bot = (k + .5) * Hr + Hr * .98 * np.sqrt(np.clip(1 - (2 * dx) ** 2, 0, 1))
        here = (~done) & (yy <= bot)
        t = np.clip((yy - (k - .4) * Hr) / (bot - (k - .4) * Hr), 0, 1)
        best[here] = (2 + 7 * t ** 1.6 - 2.5 * (2 * dx) ** 2)[here]
        tone[here] = rt[k % nr][ci][here]
        done |= here
    c = gold(best, k=1.15, base=.55, ao=.75)
    put("scales", np.clip(c * (1 + .045 * tone[..., None]), 0, 255), m=.55, r=.34, g=1)

    # --- petal: one row of long neck feathers, free ends down (v = 1)
    h, w = size("petal")
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    n = 22
    dx = ((xx / (w / n)) % 1) - .5
    edge = h * (.60 + .40 * np.sqrt(np.clip(1 - (2.02 * dx) ** 2, 0, 1)))
    f = 7 * (1 - (2 * dx) ** 2) * (.4 + .6 * yy / h) + 1.6 * np.cos(yy / 3.2 + 9 * np.abs(dx)) * (np.abs(dx) > .06) + 3 * (np.abs(dx) < .05)
    f = np.where(yy > edge, -3, f)
    put("petal", gold(gaussian_filter(f, 1, mode="wrap"), k=1.0, base=.55, ao=.7), m=.55, r=.34, g=1)

    # --- feather: one long wing quill lying along the hull, slanted barbs, shadow under its lower edge
    h, w = size("feather")
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    t = yy / h
    f = 8 * np.clip(np.sin(np.pi * np.clip(t * 1.05, 0, 1)), 0, 1) ** .6 + .9 * np.sin((xx * np.pi * 2 * 64 / w) + np.abs(t - .45) * 9) * np.sin(np.pi * t)
    f += 2.2 * np.exp(-((t - .45) / .05) ** 2)
    c = gold(f, k=1.0, base=.57, ao=.4)
    c *= (1 - .42 * np.clip((t - .86) / .14, 0, 1))[..., None]
    put("feather", c, m=.55, r=.36, g=1)

    # --- carve: open scroll carving, dark behind
    h, w = size("carve")
    m = draw_mask(h, w, scroll_strip(h, w, 14, 9, 7))
    c = gold(m, k=1.0, base=.60, ao=.9)
    dark = np.clip(1 - m / 2.6, 0, 1)[..., None]
    put("carve", c * (1 - dark * .62), m=.5, r=.4, g=.8)

    # --- band: the carved band along the hull
    h, w = size("band")
    m = draw_mask(h, w, scroll_strip(h, w, 22, 6, 6), blur=1.7)
    c = gold(m, k=1.0, base=.58, ao=.9)
    dark = np.clip(1 - m / 2.4, 0, 1)[..., None]
    put("band", c * (1 - dark * .60), m=.5, r=.4, g=.8)

    # --- fascia: eave board with a row of small lotus petals
    h, w = size("fascia")
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    n = 72
    dx = ((xx / (w / n)) % 1) - .5
    pet = (yy > h * .3) & (yy < h * (.45 + .33 * np.sqrt(np.clip(1 - (2.1 * dx) ** 2, 0, 1))))
    f = 6 * pet + 6 * (yy < h * .2) + 4 * (yy > h * .86)
    put("fascia", gold(gaussian_filter(f.astype(np.float32), 1.3, mode="wrap"), k=1.0, base=.57, ao=.9), m=.5, r=.38, g=1)

    # --- gold: plain leaf with soft clouds
    h, w = size("gold")
    put("gold", gold(1.6 * noise(h, w, 22) + .5 * noise(h, w, 6), k=.8, base=.62, ao=.2, leaf=.03), m=.6, r=.3, g=1)

    # --- rail: 4 panels, gold frame, small balusters
    h, w = size("rail")
    im = Image.new("RGB", (w, h), (214, 170, 78))
    d = ImageDraw.Draw(im)
    for i in range(4):
        x0 = i * w / 4
        d.rectangle((x0 + 16, h * .27, x0 + w / 4 - 16, h * .80), fill=(150, 104, 42))
        d.rectangle((x0 + 26, h * .33, x0 + w / 4 - 26, h * .76), fill=(46, 25, 18))
        for k in range(22):
            x = x0 + 34 + k * (w / 4 - 68) / 21
            d.rectangle((x - 4, h * .33, x + 4, h * .76), fill=(150, 78, 40))
            d.ellipse((x - 7, h * .47, x + 7, h * .62), fill=(188, 128, 56))
        d.line((x0, h * .14, x0 + w / 4, h * .14), fill=(246, 214, 130), width=6)
    put("rail", np.asarray(im, np.float32) * (1 + .03 * noise(h, w, 8))[..., None], m=.4, r=.42, g=.8)

    # --- column: gold foot and lotus head, dark red lacquer shaft (v = 0 is the head)
    h, w = size("column")
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    t = yy / h
    ph = np.cos(xx * 2 * np.pi * 24 / w)
    shaft = np.stack([np.full_like(t, 122), np.full_like(t, 44), np.full_like(t, 50)], -1) * (1 + .06 * noise(h, w, 10))[..., None]
    g_ = gold(5 * np.cos(xx * 2 * np.pi * 48 / w) * np.sin(t * 60), k=1, base=.58, ao=.6)
    isg = (t < .13) | (t > .90)
    put("column", np.where(isg[..., None], g_, shaft * (1 + .05 * ph)[..., None]), m=np.where(isg, .5, .05), r=np.where(isg, .4, .45), g=np.where(isg, .8, .45))

    # --- tail: red panels in gold frames, carved borders; u = 0 at the deck, 1 at the tip; v across the blade
    h, w = size("tail")
    im = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(im)
    red = Image.new("L", (w, h), 0)
    dr = ImageDraw.Draw(red)
    dr.rectangle((0, h * .17, w, h * .83), fill=255)
    d.rectangle((0, h * .155, w, h * .185), fill=255)
    d.rectangle((0, h * .815, w, h * .845), fill=255)
    xs = [0, .15, .29, .42, .54, .65, .75, .84, 1.0]
    for a, b in zip(xs, xs[1:]):
        x0, x1 = a * w + 12, b * w - 12
        for k, (i0, q) in enumerate(((0, 255), (9, 0), (20, 255), (26, 0))):
            box = (x0 + i0, h * .24 + i0 * .55, x1 - i0, h * .76 - i0 * .55)
            d.rounded_rectangle(box, radius=max(4, 26 - i0), fill=q)
        d.rectangle((b * w - 4, h * .17, b * w + 4, h * .83), fill=255)
    fr = gaussian_filter(np.asarray(im, np.float32) / 255, 1.2)
    rm = np.asarray(red, np.float32) / 255
    side = draw_mask(h, w, scroll_strip(int(h * .16), w, 70, 3, 0), blur=1.0)
    g_ = gold(fr * 8 + side * (1 - rm), k=1, base=.60, ao=.5)
    r_ = np.array([142, 34, 36], np.float32) * (1 + .05 * noise(h, w, 16))[..., None]
    a = np.clip(rm * (1 - fr), 0, 1)[..., None]
    put("tail", g_ * (1 - a) + r_ * a, m=.5 * (1 - a[..., 0]) + .05, r=.4, g=.9 - .4 * a[..., 0])

    # --- red lacquer hull: soft boards and upright tone changes
    h, w = size("red")
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    up = gaussian_filter(rng.standard_normal((1, w)), (0, 12), mode="wrap")
    up = up / up.std()
    t = 1 + .055 * up + .035 * noise(h, w, 18) - .10 * (yy / h) ** 3
    t -= .10 * (np.abs(((xx / (w / 12)) % 1) - .5) > .492)
    put("red", np.array([138, 33, 36], np.float32) * t[..., None], m=.05, r=.42, g=.45)

    # --- roof: green sheet tiles, courses along the ridge, soft two-tone patches (v = 0 at the ridge)
    h, w = size("roof")
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    n = 12
    f = (yy / (h / n)) % 1
    row = np.floor(yy / (h / n)).astype(int)
    ci = np.floor(xx / (w / 48) + (row % 2) * .5).astype(int) % 48
    tv = rng.uniform(-1, 1, (n + 1, 48))[np.clip(row, 0, n), ci]
    pa = np.clip(noise(h, w, 26) * 1.2, -1, 1)
    base = np.array([42, 104, 76], np.float32) + pa[..., None] * np.array([9, 13, 13], np.float32) + tv[..., None] * 5
    sh = 1 + .20 * (f - .5) - .42 * np.clip((f - .84) / .16, 0, 1) + .14 * np.exp(-((f - .74) / .08) ** 2)
    joint = np.abs(((xx / (w / 48) + (row % 2) * .5) % 1) - .5) > .47
    put("roof", base * (sh - .12 * joint)[..., None], m=.05, r=.55, g=.35)

    # --- medal: white upper wall, one gold rosette in a carved eight-sided frame per bay, a pair of pilasters between
    h, w = size("medal")
    nb = 8
    bw = w // nb
    im = Image.new("RGB", (w, h), (232, 226, 208))
    d = ImageDraw.Draw(im)
    gm = Image.new("L", (w, h), 0)
    dg = ImageDraw.Draw(gm)
    for i in range(nb):
        x0 = i * bw
        d.rectangle((x0, 0, x0 + bw * .12, h), fill=(244, 239, 224))
        d.rectangle((x0 + bw * .88, 0, x0 + bw, h), fill=(244, 239, 224))
        for q in (.12, .88):
            d.line((x0 + bw * q, 0, x0 + bw * q, h), fill=(182, 172, 150), width=4)
        dg.rectangle((x0 + bw * .155, h * .05, x0 + bw * .845, h * .95), fill=255)
        cx, cy = x0 + bw * .5, h * .5
        O = []
        for k in range(48):
            a = 2 * math.pi * k / 48
            q = 1 + .06 * math.cos(8 * a)
            O.append((cx + bw * .325 * q * math.copysign(abs(math.cos(a)) ** .7, math.cos(a)), cy + h * .435 * q * math.copysign(abs(math.sin(a)) ** .7, math.sin(a))))
        dg.polygon(O, fill=0)
    car = draw_mask(h, w, scroll_strip(h // 3, w, 64, 4, 0), blur=1.0)
    car = np.maximum(car, np.roll(np.roll(car, h // 3, 0), 11, 1) + np.roll(np.roll(car, 2 * h // 3, 0), 5, 1))
    gmask = gaussian_filter(np.asarray(gm, np.float32) / 255, .8)
    ros = np.zeros((h, w), np.float32)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    for i in range(nb):
        dx, dy = xx - (i + .5) * bw, yy - h * .5
        r = np.hypot(dx, dy) / (h * .20)
        a = np.arctan2(dy, dx)
        q = r / (.84 + .16 * np.abs(np.cos(5 * a)))
        ros = np.maximum(ros, np.where(q < 1, 5 + 4 * np.cos(q * 9), 0))
    is_g = np.clip(gmask + gaussian_filter((ros > 0).astype(np.float32), .8), 0, 1)[..., None]
    g_ = gold(car * gmask + ros, k=1, base=.58, ao=.7)
    wh = np.asarray(im, np.float32) * (1 + .018 * noise(h, w, 20))[..., None]
    wh *= (1 - .16 * np.exp(-yy / (h * .10)))[..., None]
    put("medal", wh * (1 - is_g) + g_ * is_g, m=.5 * is_g[..., 0], r=.65 - .25 * is_g[..., 0], g=.75)

    # --- grid: white tower wall with small square lattice windows (v 0..1 = 1.5 m, 24 m round)
    h, w = size("grid")
    im = Image.new("RGB", (w, h), (234, 228, 210))
    d = ImageDraw.Draw(im)
    for i in range(12):
        x0 = i * w / 12
        d.rectangle((x0, 0, x0 + w / 12 * .10, h), fill=(246, 241, 226))
        for a in range(6):
            for b in range(2):
                x = x0 + w / 12 * (.20 + a * .123)
                y = h * (.22 + b * .33)
                d.rectangle((x, y, x + w / 12 * .082, y + h * .23), fill=(70, 74, 72))
    put("grid", np.asarray(im, np.float32) * (1 + .015 * noise(h, w, 16))[..., None], r=.7, g=.6)

    # --- arcade: one bay = carved gold arch between the columns, red-brown glazed doors in shade behind
    h, w = size("arcade")
    nb = 6
    bw = w // nb
    im = Image.new("RGB", (w, h), (60, 32, 26))
    d = ImageDraw.Draw(im)
    op = Image.new("L", (w, h), 0)
    do = ImageDraw.Draw(op)
    warm = np.zeros((h, w), np.float32)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    for i in range(nb):
        x0 = i * bw
        fx = lambda q: x0 + bw * q
        d.rectangle((fx(.13), 0, fx(.87), h), fill=(36, 24, 22))
        for a, b in ((.17, .33), (.35, .49), (.51, .65), (.67, .83)):
            d.rectangle((fx(a), h * .40, fx(b), h), fill=(30, 27, 28))
            d.rectangle((fx(a), h * .22, fx(b), h * .37), fill=(52, 58, 60))
        for q in (.16, .34, .50, .66, .84):
            d.rectangle((fx(q) - 5, h * .16, fx(q) + 5, h), fill=(126, 52, 38))
        d.rectangle((fx(.13), h * .365, fx(.87), h * .40), fill=(136, 58, 42))
        d.rectangle((fx(.13), h * .90, fx(.87), h), fill=(104, 42, 32))
        # the opening: flat narrow top, stepped cusps, wide at the foot
        L = [(.30, .13), (.30, .20), (.25, .22), (.245, .29), (.20, .32), (.195, .42), (.165, .48), (.16, .66), (.125, .72), (.12, 1.01)]
        P = [(fx(a), h * b) for a, b in L]
        P = P + [(fx(1 - a), h * b) for a, b in L[::-1]]
        do.polygon(P, fill=255)
        wx = np.exp(-(((xx - fx(.5)) / (bw * .26)) ** 2)) * np.exp(-(((yy - h * .52) / (h * .22)) ** 2))
        warm = np.maximum(warm, wx * (.55 + .45 * ((i * 7) % 3) / 2))
    o = gaussian_filter(np.asarray(op, np.float32) / 255, .8)
    car = draw_mask(h, w, scroll_strip(h // 5, w, 40, 5, 0), blur=1.2)
    S = np.zeros_like(car)
    for k in range(5):
        S += np.roll(np.roll(car, k * (h // 5), 0), k * 23, 1)
    rim = np.clip(gaussian_filter(o, 3) * 2, 0, 1) - o
    g_ = gold(S * (1 - o) + 7 * np.clip(rim, 0, 1), k=1, base=.55, ao=.7) * (1 - .30 * np.clip(1 - S / 2.2, 0, 1))[..., None]
    inn = np.asarray(im, np.float32) + warm[..., None] * np.array([62, 38, 14], np.float32)
    inn *= (1 - .45 * np.exp(-(yy - h * .13) / (h * .13)))[..., None]
    a = o[..., None]
    put("arcade", g_ * (1 - a) + inn * a, m=.45 * (1 - o), r=.45, g=.75 * (1 - o) + o * (.25 + .75 * warm))

    # --- single pictures
    H = V0["X"][1] * SS

    def putp(name, rgb, m=0.0, r=.7, g=0.0):
        x, w_ = PIC[name]
        put("X", rgb, m, r, g, x=x, w=w_)

    # wing: scales at the front (left), a big round scroll medallion, quills starting on the right
    w = PIC["wing"][1] * SS
    yy, xx = np.mgrid[0:H, 0:w].astype(np.float32)
    f = np.zeros((H, w), np.float32)
    done = np.zeros((H, w), bool)
    Hr, Wc = 26., 34.
    for k in range(-2, int(H / Hr) + 2):
        q = xx / Wc + (.5 if k % 2 else 0)
        dx = (q % 1) - .5
        bot = (k + .5) * Hr + Hr * .98 * np.sqrt(np.clip(1 - (2 * dx) ** 2, 0, 1))
        here = (~done) & (yy <= bot)
        f[here] = (1 + 5 * np.clip((yy - (k - .4) * Hr) / (bot - (k - .4) * Hr), 0, 1) ** 1.6)[here]
        done |= here

    def med(d, dx):
        cx, cy = w * .52, H * .52
        for r, q in ((H * .40, 255), (H * .375, 0)):
            d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=q)
        spiral(d, cx, cy, H * .20, 1.6, 0, 1, 11, 7)
        for k in range(9):
            a = 2 * math.pi * k / 9
            spiral(d, cx + H * .285 * math.cos(a), cy + H * .285 * math.sin(a), H * .075, 1.1, a + 2, 1, 8, 5)
            leaf(d, cx + H * .38 * math.cos(a + .3), cy + H * .38 * math.sin(a + .3), a + .75, H * .16, 9)
        for sx, sy, s0 in ((.14, .84, 1), (.30, .92, -1), (.80, .86, 1), (.93, .90, -1), (.84, .16, -1), (.70, .08, 1)):
            spiral(d, w * sx, H * sy, H * .085, 1.3, 1 + sx * 9, s0, 9, 5)
    m = draw_mask(H, w, med, wrap=False)
    inside = np.hypot(xx - w * .52, yy - H * .52) < H * .40
    f = np.where(inside, 0, f * (1 - np.clip((xx / w - .55) / .2, 0, 1)))
    quill = 5 * np.abs(np.sin(yy * math.pi / (H / 6))) ** .7 * np.clip((xx / w - .72) / .12, 0, 1)
    c = gold(np.maximum(f + quill, m * 1.15), k=1.05, base=.55, ao=.8)
    putp("wing", c, m=.55, r=.35, g=1)

    # face: gold leaf with swirls behind the eye (u = 0 at the beak, v = 0 at the brow)
    w = PIC["face"][1] * SS

    def swirls(d, dx):
        spiral(d, w * .74, H * .42, H * .24, 1.5, -2.2, 1, 17, 9)
        spiral(d, w * .52, H * .80, H * .13, 1.2, 0, -1, 12, 7)
        spiral(d, w * .90, H * .80, H * .14, 1.2, 1, 1, 12, 7)
        for k in range(5):
            leaf(d, w * (.36 + k * .09), H * (.10 + .015 * k), .25 + k * .12, w * .16, 8)
        for k in range(4):
            leaf(d, w * .60, H * (.62 + k * .09), .5 - k * .1, w * .15, 7)
    m = draw_mask(H, w, swirls, wrap=False, blur=3)
    putp("face", gold(m, k=1.0, base=.60, ao=.7, leaf=.03), m=.55, r=.32, g=1)

    # eye: dark rim, pale gold ball, dark iris ring, light spot
    w = PIC["eye"][1] * SS
    yy, xx = np.mgrid[0:H, 0:w].astype(np.float32)
    r = np.hypot((xx - w / 2) / (w / 2), (yy - H / 2) / (H / 2))
    e = np.empty((H, w, 3), np.float32)
    e[:] = (226, 190, 112)
    e[r > .80] = (74, 42, 18)
    e[(r < .52) & (r > .40)] = (122, 76, 26)
    e[r <= .40] = (36, 24, 18)
    e[np.hypot((xx - w * .42) / (w / 2), (yy - H * .40) / (H / 2)) < .13] = (250, 246, 232)
    putp("eye", np.stack([gaussian_filter(e[..., k], 1.2) for k in range(3)], -1), m=.2, r=.25, g=.7)

    # ball: mirror tiles
    w = PIC["ball"][1] * SS
    n = 10
    t = rng.uniform(.45, 1.0, (n, n))
    t = np.kron(t, np.ones((H // n + 1, w // n + 1)))[:H, :w]
    yy, xx = np.mgrid[0:H, 0:w].astype(np.float32)
    line = (((yy / (H / n)) % 1) < .10) | (((xx / (w / n)) % 1) < .10)
    putp("ball", np.array([246, 216, 142], np.float32) * np.where(line, .34, t)[..., None], m=.85, r=.15, g=1)

    w = PIC["rosette"][1] * SS
    yy, xx = np.mgrid[0:H, 0:w].astype(np.float32)
    dx, dy = (xx - w / 2) / (w / 2), (yy - H / 2) / (H / 2)
    q = np.hypot(dx, dy) / (.84 + .16 * np.abs(np.cos(5 * np.arctan2(dy, dx))))
    putp("rosette", gold((5 + 5 * np.cos(q * 9)).astype(np.float32), k=1, base=.58, ao=.6), m=.55, r=.35, g=1)

    w = PIC["glass"][1] * SS
    yy, xx = np.mgrid[0:H, 0:w].astype(np.float32)
    gl = np.array([44, 58, 76], np.float32) * (1.25 - .5 * yy / H + .10 * np.sin((xx + yy * .6) / 38))[..., None]
    gl[:, :8] = gl[:, -8:] = (196, 148, 64)
    gl[:8] = gl[-8:] = (196, 148, 64)
    putp("glass", gl, m=.1, r=.18, g=.35)
    w = PIC["white"][1] * SS
    putp("white", np.array([236, 230, 212], np.float32) * (1 + .02 * noise(H, w, 26) + .008 * noise(H, w, 4))[..., None], r=.7, g=.6)
    w = PIC["deck"][1] * SS
    yy, xx = np.mgrid[0:H, 0:w].astype(np.float32)
    jo = (((yy / (H / 8)) % 1) < .05) | (((xx / (w / 4)) % 1) < .05)
    putp("deck", np.array([190, 172, 146], np.float32) * (1 + .03 * noise(H, w, 12) - .16 * jo)[..., None], r=.7, g=.3)
    w = PIC["dark"][1] * SS
    putp("dark", np.array([42, 28, 24], np.float32) * (1 + .06 * noise(H, w, 10))[..., None], r=.8, g=.05)
    w = PIC["silver"][1] * SS
    putp("silver", np.array([168, 158, 138], np.float32) * (1 + .07 * noise(H, w, 9))[..., None], m=.6, r=.3, g=.5)

    os.makedirs(OUT, exist_ok=True)
    im = Image.fromarray(np.clip(col, 0, 255).astype(np.uint8)).resize((TS, TS), Image.LANCZOS)
    im.save(os.path.join(OUT, "karaweik_atlas.png"), optimize=True)
    for nme, M in (("metal", met), ("rough", rou), ("glow", glo)):
        Image.fromarray((np.clip(M, 0, 1) * 255).astype(np.uint8)).resize((TS // 2, TS // 2), Image.BOX).save(
            os.path.join(OUT, "karaweik_%s.png" % nme), optimize=True)
    print("atlas", im.size, os.path.getsize(os.path.join(OUT, "karaweik_atlas.png")) // 1024, "KB")



# ------------------------------------------------------------------------------------------------------- geometry kit
PIECES = ("Birds", "Hull", "Hall", "Roofs", "Tower", "Details")
SOFT, HARD = 50.0, 1.0          # smoothing angles


class Kit:
    """Triangles per piece: positions in metres, UVs, smoothing angle. `both` = also mirrored to the south hull."""

    def __init__(self):
        self.t = {p: [] for p in PIECES}

    def add(self, piece, P, U, sm=HARD, out=None, vol=False, both=False):
        P, U = np.asarray(P, float).reshape(-1, 3, 3), np.asarray(U, float).reshape(-1, 3, 2)
        n = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
        ok = np.linalg.norm(n, axis=1) > 1e-7
        P, U, n = P[ok], U[ok], n[ok]
        if vol:                                   # a closed solid: outward = positive volume
            if np.einsum("ij,ij->i", P[:, 0], np.cross(P[:, 1], P[:, 2])).sum() < 0:
                P, U = P[:, ::-1], U[:, ::-1]
        elif out is not None:                     # a hint: the way the faces look
            o = np.asarray(out, float)
            f = (n @ o) < 0
            P[f], U[f] = P[f][:, ::-1], U[f][:, ::-1]
        self.t[piece].append((P, U, sm))
        if both:
            Q = P[:, ::-1].copy()
            Q[..., 1] *= -1
            self.t[piece].append((Q, U[:, ::-1].copy(), sm))

    def quad(self, piece, a, b, c, d, u, out, both=False, sm=HARD):
        self.add(piece, [a, b, c, a, c, d], [u[0], u[1], u[2], u[0], u[2], u[3]], sm, out, both=both)

    def grid(self, piece, G, UV, sm=SOFT, out=None, vol=False, both=False, extra=None):
        """G[i][j] points, UV[i][j]; alternate diagonals. extra = more (P, U) triangles of the same solid."""
        P, U = grid_tris(G, UV)
        if extra:
            P, U = P + extra[0], U + extra[1]
        self.add(piece, P, U, sm, out, vol, both)


def grid_tris(G, UV):
    P, U = [], []
    for i in range(len(G) - 1):
        for j in range(len(G[i]) - 1):
            a, b, c, d = G[i][j], G[i][j + 1], G[i + 1][j + 1], G[i + 1][j]
            ua, ub, uc, ud = UV[i][j], UV[i][j + 1], UV[i + 1][j + 1], UV[i + 1][j]
            if (i + j) % 2:
                P += [a, b, c, a, c, d]
                U += [ua, ub, uc, ua, uc, ud]
            else:
                P += [a, b, d, b, c, d]
                U += [ua, ub, ud, ub, uc, ud]
    return P, U


def ear(poly):
    """ear clipping of a simple polygon [(a, b)] -> index triples."""
    n = len(poly)
    idx = list(range(n))
    ar = sum(poly[i][0] * poly[(i + 1) % n][1] - poly[(i + 1) % n][0] * poly[i][1] for i in range(n))
    if ar < 0:
        idx.reverse()
    cr = lambda o, a, b: (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    T = []
    while len(idx) > 3:
        best = None
        for k in range(len(idx)):
            i, j, l = idx[k - 1], idx[k], idx[(k + 1) % len(idx)]
            a, b, c = poly[i], poly[j], poly[l]
            if cr(a, b, c) <= 1e-12:
                continue
            if any(cr(a, b, poly[m]) >= 0 and cr(b, c, poly[m]) >= 0 and cr(c, a, poly[m]) >= 0 for m in idx if m not in (i, j, l)):
                continue
            q = max(math.dist(a, b), math.dist(b, c), math.dist(a, c))
            if best is None or q < best[0]:
                best = (q, k, (i, j, l))
        if best is None:
            break
        T.append(best[2])
        idx.pop(best[1])
    T.append(tuple(idx))
    return T


K = Kit()


def prism(piece, poly, uv, origin, ea, eb, n, th, both=False, side="gold", back=True):
    """poly [(a, b)] in the plane (ea, eb) at origin, th thick along n (centred). uv = one (u, v) per corner."""
    o, ea, eb, n = (np.asarray(v, float) for v in (origin, ea, eb, n))
    F = [o + ea * a + eb * b + n * th / 2 for a, b in poly]
    B = [f - n * th for f in F]
    P, U = [], []
    for i, j, k in ear(poly):
        P += [F[i], F[j], F[k]]
        U += [uv[i], uv[j], uv[k]]
        if back:
            P += [B[k], B[j], B[i]]
            U += [uv[k], uv[j], uv[i]]
    m = len(poly)
    ccw = sum(poly[i][0] * poly[(i + 1) % m][1] - poly[(i + 1) % m][0] * poly[i][1] for i in range(m)) > 0
    hand = np.dot(np.cross(ea, eb), n) > 0
    s0, s1 = sv(side, .3), sv(side, .7)
    L = 0.0
    for i in range(m):
        j = (i + 1) % m
        a, b = (i, j) if ccw else (j, i)
        d = math.dist(poly[i], poly[j]) / 12
        P += [F[a], B[a], B[b], F[a], B[b], F[b]]
        U += [(L, s0), (L, s1), (L + d, s1), (L, s0), (L + d, s1), (L + d, s0)]
        L += d
    P = np.array(P).reshape(-1, 3, 3)
    U = np.array(U).reshape(-1, 3, 2)
    if not hand:
        P, U = P[:, ::-1], U[:, ::-1]
    K.add(piece, P, U, HARD, vol=back, both=both)


def spike(piece, base, r, h, lean=(0, 0), both=False, strip="gold", n=4, bulge=1.25, uv=None):
    """a flame finial: 4-sided, a bulb low down, a long point."""
    x, y, z = base
    a0 = math.pi / n
    R = []
    for q, f in ((1.0, 0), (bulge, .22), (.45, .55)):
        R.append([(x + lean[0] * f * f + r * q * math.cos(a0 + 2 * math.pi * k / n),
                   y + lean[1] * f * f + r * q * math.sin(a0 + 2 * math.pi * k / n), z + h * f) for k in range(n + 1)])
    v = lambda f: sv(strip, f)
    UV = [[(k * .06, v(q)) for k in range(n + 1)] for q in (.9, .6, .3)]
    P, U = grid_tris(R, UV)
    tip = (x + lean[0], y + lean[1], z + h)
    for k in range(n):
        P += [R[2][k], R[2][k + 1], tip]
        U += [UV[2][k], UV[2][k + 1], (k * .06 + .03, v(.1))]
        P += [R[0][k + 1], R[0][k], (x, y, z)]
        U += [UV[0][k + 1], UV[0][k], (k * .06, v(.95))]
    K.add(piece, P, U, HARD, vol=True, both=both)


def teeth(piece, p, q, h, d, th=.16, both=False, up=(0, 0, 1), n=None):
    """a row of small flame points along an eave or a ridge (4 triangles each, their feet inside the board)."""
    p, q, up = np.asarray(p, float), np.asarray(q, float), np.asarray(up, float)
    L = np.linalg.norm(q - p)
    m = max(1, int(round(L / d)))
    e = (q - p) / L
    w = L / m
    nn = np.cross(e, up) if n is None else np.asarray(n, float)
    nn = nn / np.linalg.norm(nn) * th / 2
    P, U = [], []
    va, vb = sv("gold", .1), sv("gold", .95)
    for i in range(m):
        c = p + e * w * (i + .5)
        a, b = c - e * w * .46, c + e * w * .46
        t = c + up * h * (1.0 if i % 2 else .86)
        f = i * .021
        P += [a + nn, b + nn, t, b - nn, a - nn, t, a - nn, a + nn, t, b + nn, b - nn, t]
        U += [(f, vb), (f + .03, vb), (f + .015, va)] * 4
    P = np.array(P).reshape(-1, 3, 3)
    c = P.mean(1)
    nrm = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
    mid = np.repeat(P[::4].mean(1) - nn / 3 * 2, 4, axis=0)
    U = np.array(U).reshape(-1, 3, 2)
    f = np.einsum("ij,ij->i", nrm, c - mid) < 0
    P[f], U[f] = P[f][:, ::-1], U[f][:, ::-1]
    K.add(piece, P, U, HARD, both=both)


def tube(piece, pts, rad, n=6, strip="gold", both=False, um=6.0, sm=SOFT, v=(.15, .85), flat=1.0):
    pts = [np.asarray(p, float) for p in pts]
    rings, UV, L = [], [], 0.0
    ref = None
    for i, p in enumerate(pts):
        t = pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]
        t /= np.linalg.norm(t)
        if ref is None:
            ref = np.array([0, 0, 1.0]) if abs(t[2]) < .8 else np.array([1.0, 0, 0])
        a = np.cross(t, ref)
        a /= np.linalg.norm(a)
        b = np.cross(a, t)
        ref = b
        r = rad[i] if hasattr(rad, "__len__") else rad
        if i:
            L += np.linalg.norm(p - pts[i - 1])
        rings.append([p + a * r * math.cos(2 * math.pi * k / n) * flat + b * r * math.sin(2 * math.pi * k / n) for k in range(n + 1)])
        UV.append([(L / um, sv(strip, v[0] + (v[1] - v[0]) * abs(2 * k / n - 1))) for k in range(n + 1)])
    P, U = grid_tris(rings, UV)
    for R, V, c in ((rings[0], UV[0], pts[0]), (rings[-1][::-1], UV[-1][::-1], pts[-1])):
        for k in range(n):
            P += [R[k + 1], R[k], c]
            U += [V[k + 1], V[k], V[k]]
    K.add(piece, P, U, sm, vol=True, both=both)


def box(piece, x0, x1, y0, y1, z0, z1, strip, um=6.0, v=(0, 1), faces="xXyYzZ", both=False, top=None, u0=0.0, picn=None):
    """faces: x/X = the -x/+x face, and so on. strip on the four sides, `top` strip or picture on z / Z."""
    A = lambda x, y, z: (x, y, z)
    def uvs(L, H):
        if picn:
            return [pic(picn, 0, 1), pic(picn, 1, 1), pic(picn, 1, 0), pic(picn, 0, 0)]
        va, vb = sv(strip, v[1]), sv(strip, v[0])
        return [(u0, va), (u0 + L / um, va), (u0 + L / um, vb), (u0, vb)]
    q = lambda *a, **k: K.quad(piece, *a, **k, both=both)
    if "y" in faces:
        q(A(x0, y0, z0), A(x1, y0, z0), A(x1, y0, z1), A(x0, y0, z1), uvs(x1 - x0, 0), (0, -1, 0))
    if "Y" in faces:
        q(A(x0, y1, z0), A(x1, y1, z0), A(x1, y1, z1), A(x0, y1, z1), uvs(x1 - x0, 0), (0, 1, 0))
    if "x" in faces:
        q(A(x0, y0, z0), A(x0, y1, z0), A(x0, y1, z1), A(x0, y0, z1), uvs(y1 - y0, 0), (-1, 0, 0))
    if "X" in faces:
        q(A(x1, y0, z0), A(x1, y1, z0), A(x1, y1, z1), A(x1, y0, z1), uvs(y1 - y0, 0), (1, 0, 0))
    T = [pic(top, 0, 0), pic(top, 1, 0), pic(top, 1, 1), pic(top, 0, 1)] if top else uvs(x1 - x0, 0)
    if "z" in faces:
        q(A(x0, y0, z0), A(x1, y0, z0), A(x1, y1, z0), A(x0, y1, z0), T, (0, 0, -1))
    if "Z" in faces:
        q(A(x0, y0, z1), A(x1, y0, z1), A(x1, y1, z1), A(x0, y1, z1), T, (0, 0, 1))


# ------------------------------------------------------------------------------------------------------- gable boards
# half of a carved gable board: a = distance / half-width to the horn, b = height / (crossing - foot); from the front photo
BARGE = [(0, 1.0, 0), (.18, .80, 0), (.36, .62, 0), (.55, .48, 0), (.73, .42, 0), (.85, .52, .1), (.93, .72, .2), (1.0, .97, .4),
         (1.03, .72, .7), (.98, .45, .9), (.89, .18, 1), (.78, 0, 1), (.66, .10, 1), (0, .72, 1)]
BARGE_S = [(0, 1.0, 0), (.42, .55, 0), (.76, .42, 0), (1.0, .97, .3), (.98, .42, .8), (.78, 0, 1), (0, .70, 1)]


def barge(piece, at, side, n, hw, zc, zf, zfin, th=.34, small=False, off=0.0, both=False, dents=4, tym=None):
    """a gable board pair. at = (x, y) of the middle, side = unit vector across, n = the way it looks, hw = half-width to
    the horns, zc = height of the crossing, zf = of the feet, zfin = top of the finial. off = the pair starts this far out
    (a broken gable on both sides of a taller wall)."""
    H = zc - zf
    S = np.array([side[0], side[1], 0.0])
    N = np.array([n[0], n[1], 0.0])
    o = np.array([at[0], at[1], zf])
    B = BARGE_S if small else BARGE
    for sg in (1, -1):
        poly = [(off + a * (hw - off), b * H) for a, b, v in B]
        uv = [(off * .1 + a * (hw - off) / 9.0 + (.5 if sg > 0 else 0), sv("carve", .04 + .92 * v)) for a, b, v in B]
        prism(piece, poly, uv, o + N * th * .02 * sg, S * sg, (0, 0, 1), N, th * (1 if sg > 0 else .94), both=both)
        if dents and not small:
            up = [(off + a * (hw - off), b * H) for a, b, v in B[:5]]
            for (a0, b0), (a1, b1) in zip(up, up[1:]):
                if a1 - a0 < .2:
                    continue
                p = o + S * sg * a0 + np.array([0, 0, b0 - .04])
                q = o + S * sg * a1 + np.array([0, 0, b1 - .04])
                e = (q - p) / np.linalg.norm(q - p)
                u = np.cross(N, e) * sg
                teeth(piece, p, q, .34 if hw > 3 else .26, np.linalg.norm(q - p) / max(1, dents // 4 + (hw > 3)), th * .5, both=both,
                      up=u if u[2] > 0 else -u, n=N)
    if zfin and not off:
        r = .22 if not small else .12
        spike(piece, (at[0], at[1], zf + H * .74), r + th * .35, zfin - (zf + H * .74), both=both)


# ------------------------------------------------------------------------------------------------------- the birds
def interp(tab, z):
    from scipy.interpolate import PchipInterpolator
    t = np.array(tab, float)
    return PchipInterpolator(t[:, 0], t[:, 1:])(z)


# z: front x, back x, half-width (north photo for the outline, front photo for the width)
BODY = [(-1.0, -37.45, -30.0, 4.25), (.4, -38.2, -29.9, 4.50), (2.3, -38.93, -29.8, 4.62), (4.2, -38.96, -29.8, 4.48), (5.8, -38.67, -29.9, 3.98),
        (7.3, -37.88, -30.05, 3.28), (8.8, -36.85, -30.25, 2.62), (9.9, -35.75, -30.4, 2.22), (10.7, -34.95, -30.5, 2.02), (11.5, -34.5, -30.6, 1.88),
        (12.6, -34.45, -30.75, 1.86), (13.6, -34.4, -30.9, 1.80)]


def body_pt(z, th):
    """a point on the body; th = 0 at the back (stern), pi at the breast."""
    f, b, w = interp(BODY, z)
    cx, rx = (f + b) / 2, (b - f) / 2
    return np.array([cx + rx * math.cos(th), w * math.sin(th), z])


def body_n(z, th):
    d = 1e-2
    n = np.cross(body_pt(z, th + d) - body_pt(z, th - d), body_pt(z + d, th) - body_pt(z - d, th))
    return n / np.linalg.norm(n)


def bird():
    o = np.array([0, C, 0.0])
    both = True
    # body: rings every quarter of a scale tile (2.8 m), so the scales repeat without a seam
    zz = np.linspace(-1.0, 12.9, 400)
    pr = np.array([body_pt(z, math.pi) for z in zz])
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(pr, axis=0), axis=1))])
    n = 30
    steps = np.arange(0, L[-1], .7)
    ringz = np.interp(steps, L, zz)
    P, U = [], []
    for i in range(len(ringz) - 1):
        G = [[o + body_pt(z, 2 * math.pi * k / n) for k in range(n + 1)] for z in ringz[i:i + 2]]
        f0 = 1 - (i % 4) / 4
        V = [[(2 * k / n, sv("scales", f)) for k in range(n + 1)] for f in (f0, f0 - .25)]
        p, u = grid_tris(G, V)
        P += p
        U += u
    K.add("Birds", P, U, SOFT, vol=False, out=None, both=False)
    # outward by the axis
    P_, U_, sm = K.t["Birds"].pop()
    nrm = np.cross(P_[:, 1] - P_[:, 0], P_[:, 2] - P_[:, 0])
    c = P_.mean(1)
    fl = np.einsum("ij,ij->i", nrm[:, :2], c[:, :2] - np.array([-33.6, C])) < 0
    if fl.mean() > .5:
        P_, U_ = P_[:, ::-1], U_[:, ::-1]
    K.add("Birds", P_, U_, SOFT, both=both)

    # plates that lie on the breast (bib in layers) and the shoulder capes
    def plate(rows, lift, uvs="petal", rep=1.0, m=6):
        """rows: (z, th0, th1): a raised plate following the body between two angles, edges down on the body."""
        G, V = [], []
        R = [rows[0]] + list(rows) + [rows[-1]]
        for i, (z, a, b) in enumerate(R):
            e = i in (0, len(R) - 1)
            g, v = [], []
            for k in range(-1, m + 2):
                q = min(max(k, 0), m) / m
                th = a + (b - a) * q
                h = -.12 if (e or k in (-1, m + 1)) else lift
                g.append(o + body_pt(z, th) + body_n(z, th) * h)
                v.append((q * rep * .18, sv(uvs, .02 + .96 * (max(0, min(i - 1, len(rows) - 1)) / (len(rows) - 1)))))
            G.append(g)
            V.append(v)
        cen = o + body_pt(rows[len(rows) // 2][0], (rows[len(rows) // 2][1] + rows[len(rows) // 2][2]) / 2)
        K.grid("Birds", G, V, SOFT, out=body_n(rows[len(rows) // 2][0], (rows[len(rows) // 2][1] + rows[len(rows) // 2][2]) / 2), both=both)
        return cen
    pi = math.pi
    # long tongue on the breast, a wider scalloped collar over it (front photo: z 5.9 to 10.6)
    plate([(9.5, pi - .52, pi + .52), (8.7, pi - .60, pi + .60), (7.9, pi - .50, pi + .50), (7.1, pi - .37, pi + .37), (6.4, pi - .22, pi + .22), (5.9, pi - .05, pi + .05)], .20, m=6)
    plate([(10.7, pi - .80, pi + .80), (10.1, pi - .92, pi + .92), (9.5, pi - .80, pi + .80), (8.95, pi - .52, pi + .52), (8.6, pi - .20, pi + .20)], .34, rep=1.6, m=8)
    for sg in (1, -1):                              # shoulder flaps, running down from the neck towards the breast
        plate([(10.3, pi + sg * 1.25, pi + sg * 1.95), (9.3, pi + sg * 1.05, pi + sg * 1.80), (8.3, pi + sg * .92, pi + sg * 1.50),
               (7.4, pi + sg * .85, pi + sg * 1.20), (6.7, pi + sg * .84, pi + sg * .92)], .24, m=5)

    # five layered neck collars, open to the front, their points standing off at the back (north photo)
    nn = 18
    for i, (tx, tz) in enumerate([(-30.35, 6.75), (-30.05, 8.0), (-29.72, 9.95), (-29.62, 12.05), (-29.95, 13.75)]):
        A = 2.35 - i * .10                           # how far round the collar goes on each side
        G, V = [[], [], [], []], [[], [], [], []]
        for k in range(nn + 1):
            th = -A + 2 * A * k / nn
            w = math.cos(th / A * math.pi / 2) ** .8 if abs(th) < A else 0
            zr = tz - .95 * math.exp(-((abs(th) - .62) / .42) ** 2) + 1.25 * (abs(th) / A) ** 2.2
            zr += (.16 if k % 2 else -.06) * (1 if abs(th) > .2 else 0)
            za = zr + 1.55 + .25 * (abs(th) / A)
            za = min(za, 13.4)
            zr = min(zr, za - .4)
            base = body_pt(za, th)
            low = body_pt(zr - .1, th)
            dirv = np.array([math.cos(th), math.sin(th) * .9, 0])
            reach = body_pt(zr, 0)[0]
            fl = max(tx - reach, .2) * w ** 1.6 + .26 * w + .05
            mid = (base * .45 + body_pt(zr, th) * .55) + dirv * fl * .42
            rim = body_pt(zr, th) + dirv * fl
            G[0].append(o + base - dirv * .10)
            G[1].append(o + mid)
            G[2].append(o + rim)
            G[3].append(o + low - dirv * .12)
            u = k / nn * .82
            for j, f in enumerate((.04, .5, .97, .3)):
                V[j].append((u, sv("petal", f)))
        P, U = grid_tris(G, V)
        PP = np.array(P).reshape(-1, 3, 3)
        c, nr = PP.mean(1), np.cross(PP[:, 1] - PP[:, 0], PP[:, 2] - PP[:, 0])
        m2 = nn * 2 * 2
        s_ = np.einsum("ij,ij->i", nr[:m2, :2], c[:m2, :2] - np.array([-32.4, C])).sum()
        UU = np.array(U).reshape(-1, 3, 2)
        if s_ < 0:
            PP, UU = PP[:, ::-1], UU[:, ::-1]
        K.add("Birds", PP, UU, 40, both=both)

    # head: rings along the beak direction. x, z bottom, z top, half-width
    HEAD = [(-30.45, 13.2, 14.9, .55), (-30.75, 12.5, 15.7, 1.25), (-31.6, 12.05, 16.05, 1.72), (-32.7, 11.95, 16.1, 1.93), (-33.8, 12.0, 15.95, 1.95),
            (-34.8, 12.15, 15.6, 1.84), (-35.6, 12.4, 15.1, 1.60), (-36.15, 12.62, 14.65, 1.34), (-36.45, 12.80, 14.25, 1.10)]
    n = 20

    def ring(x, zb, zt, w, p=2.3):
        g = []
        for k in range(n + 1):
            a = 2 * pi * k / n
            ca, sa = math.cos(a), math.sin(a)
            yy = w * math.copysign(abs(sa) ** (2 / p), sa)
            zq = math.copysign(abs(ca) ** (2 / p), ca)
            yy *= 1 - .20 * max(0, -zq) - .16 * max(0, zq)
            g.append(o + np.array([x, yy, (zb + zt) / 2 + (zt - zb) / 2 * zq]))
        return g

    def faceuv(p):
        u = (p[0] + 36.6) / 6.4
        v = (15.9 - p[2]) / 4.0
        return pic("face", min(max(u, .01), .99), min(max(v, .01), .99))
    G = [ring(*r) for r in HEAD]
    V = [[faceuv(p) for p in g] for g in G]
    ex = ([], [])
    for R, vv, cc in ((G[0], V[0], np.mean(G[0][:-1], 0)), (G[-1][::-1], V[-1][::-1], np.mean(G[-1][:-1], 0))):
        for k in range(n):
            ex[0].extend([R[k + 1], R[k], cc])
            ex[1].extend([vv[k + 1], vv[k], vv[k]])
    K.grid("Birds", G, V, SOFT, vol=True, both=both, extra=ex)

    # the beak: a broad flat duck bill, upper and lower half with a dark mouth line between; a lifted tip
    def bill(tab, nb, zs, name):
        G, V = [], []
        for i, (x, zb, zt, w, pw) in enumerate(tab):
            g = []
            for k in range(nb + 1):
                a = 2 * pi * k / nb
                ca, sa = math.cos(a), math.sin(a)
                g.append(o + np.array([x, w * math.copysign(abs(sa) ** pw, sa), (zb + zt) / 2 + (zt - zb) / 2 * math.copysign(abs(ca) ** .9, ca)]))
            G.append(g)
            V.append([(i * .035, sv(name, .15 + .7 * abs(2 * k / nb - 1))) for k in range(nb + 1)])
        ex = ([], [])
        for R, vv, cc in ((G[0], V[0], np.mean(G[0][:-1], 0)), (G[-1][::-1], V[-1][::-1], np.mean(G[-1][:-1], 0))):
            for k in range(nb):
                ex[0].extend([R[k + 1], R[k], cc])
                ex[1].extend([vv[k + 1], vv[k], vv[k]])
        K.grid("Birds", G, V, SOFT, vol=True, both=both, extra=ex)
    bill([(-35.9, 13.18, 14.30, 1.22, .8), (-36.6, 13.10, 14.10, 1.20, .8), (-37.2, 13.10, 13.83, 1.06, .75), (-37.8, 13.16, 13.68, .90, .7), (-38.3, 13.24, 13.62, .72, .65),
          (-38.62, 13.33, 13.60, .46, .6)], 12, 0, "gold")
    bill([(-35.7, 12.52, 13.02, 1.14, .8), (-36.5, 12.66, 12.99, 1.04, .8), (-37.2, 12.82, 13.02, .88, .75), (-37.9, 12.98, 13.10, .68, .7), (-38.25, 13.08, 13.16, .48, .65)], 10, 0, "gold")
    # mouth: a dark core between the two halves, and a dark line running back into the cheek
    bill([(-35.8, 12.86, 13.30, 1.02, .8), (-37.0, 12.95, 13.20, .90, .8), (-38.0, 13.05, 13.26, .60, .7)], 8, 0, "column")
    PB, UB, sm = K.t["Birds"][-1]
    for q in (-1, -2):
        P_, U_, s_ = K.t["Birds"][q]
        U_[...] = pic("dark", .5, .5)

    # crest: four pointed helmet leaves over the skull, each higher at the back (north photo)
    for i, (x0, x1, tipz, spread, w0) in enumerate([(-36.0, -35.25, 15.75, 1.05, .96), (-35.35, -34.10, 16.40, 1.22, 1.0), (-34.2, -32.55, 17.02, 1.38, 1.03), (-33.0, -30.55, 17.22, 1.50, 1.06)]):
        m = 10
        rows = [[], [], [], []]
        uv = [[], [], [], []]
        for k in range(m + 1):
            a = -spread + 2 * spread * k / m
            q = abs(a) / spread
            pk = max(0, 1 - q * 1.9) ** 1.3 + (.24 if k in (2, 8) else 0)

            def skull(x, lift):
                xs = [h[0] for h in HEAD]
                zb, zt, w = (np.interp(-x, [-v for v in xs[::-1]][::-1] if False else sorted(-v for v in xs), [h[j] for h in sorted(HEAD, key=lambda h: -h[0])]) for j in (1, 2, 3))
                zc, hz = (zb + zt) / 2, (zt - zb) / 2
                sa, ca = math.sin(a), math.cos(a)
                return np.array([x, (w * .86 + lift) * math.copysign(abs(sa) ** .87, sa), zc + (hz + lift) * abs(ca) ** .87 * (1 if ca > 0 else -1)])
            xb = x1 - .85 * q ** 1.5 * (x1 - x0)
            f = skull(x0 + .25 * q, .04)
            md = skull((x0 * .45 + xb * .55), .17)
            r = skull(min(xb, -30.6), .26 + .12 * i)
            r[2] += (tipz - (skull(min(xb, -30.6), 0)[2])) * pk if a == 0 or pk > 0 else 0
            r[0] += .28 * pk
            und = skull(min(xb, -30.6) - .30, -.10)
            for j, (p, v) in enumerate(((f, .03), (md, .45), (r, .97), (und, .3))):
                rows[j].append(o + p)
                uv[j].append((k / m * .46, sv("petal", v)))
        K.grid("Birds", rows, uv, 40, out=None, both=False)
        P_, U_, s_ = K.t["Birds"].pop()
        m2 = m * 2
        nr = np.cross(P_[:, 1] - P_[:, 0], P_[:, 2] - P_[:, 0])[:m2]
        if (nr[:, 2] * 1.0).sum() < 0:
            P_, U_ = P_[:, ::-1], U_[:, ::-1]
        K.add("Birds", P_, U_, 40, both=both)

    for sg in (1, -1):
        def side(x, z, lift=0.0):
            """a point on the cheek at (x, z)."""
            H = sorted(HEAD, key=lambda h: h[0])
            zb, zt, w = (np.interp(x, [h[0] for h in H], [h[j] for h in H]) for j in (1, 2, 3))
            q = np.clip((z - (zb + zt) / 2) / ((zt - zb) / 2), -.98, .98)
            y = w * (1 - abs(q) ** 2.3) ** (1 / 2.3) * (1 - .20 * max(0, -q) - .16 * max(0, q))
            return o + np.array([x, sg * (y + lift), z])
        ec = (-35.02, 13.98)
        # eyeball: a low dome, painted
        G, V = [], []
        for r, l in ((1.0, -.02), (.72, .13), (.36, .20)):
            G.append([side(ec[0] + .50 * r * math.cos(2 * pi * k / 12), ec[1] + .36 * r * math.sin(2 * pi * k / 12), l) for k in range(13)])
            V.append([pic("eye", .5 - .5 * r * math.cos(2 * pi * k / 12) * -1, .5 - .5 * r * math.sin(2 * pi * k / 12)) for k in range(13)])
        ct = side(ec[0], ec[1], .22)
        ex = ([], [])
        for k in range(12):
            ex[0].extend([G[2][k], G[2][k + 1], ct])
            ex[1].extend([V[2][k], V[2][k + 1], pic("eye", .5, .5)])
        K.grid("Birds", G, V, SOFT, out=(0, sg, 0), both=both, extra=ex)
        # lids: a thick upper lid that runs back in a point, a thin lower one
        up = [side(ec[0] + a, ec[1] + b, .10) for a, b in ((-.78, -.06), (-.55, .27), (-.15, .45), (.30, .40), (.70, .17), (1.15, .06))]
        lo = [side(ec[0] + a, ec[1] + b, .08) for a, b in ((-.70, -.10), (-.35, -.34), (.10, -.42), (.52, -.27), (.95, .02))]
        tube("Birds", up, [.07, .13, .16, .15, .11, .04], 6, "gold", both)
        tube("Birds", lo, [.05, .09, .10, .09, .04], 5, "gold", both)
        brow = [side(ec[0] + a, ec[1] + b, .10) for a, b in ((-1.05, .42), (-.6, .80), (0, .98), (.65, .88), (1.25, .62), (1.7, .72), (1.95, 1.05))]
        tube("Birds", brow, [.08, .17, .20, .19, .16, .13, .05], 6, "gold", both)
        # the curl behind the eye and the jaw line
        cur = []
        for k in range(15):
            t = k / 14
            a = 2.4 - 2 * pi * 1.25 * t
            r = .95 * (1 - t) ** .75 + .06
            cur.append(side(-32.65 + r * math.cos(a), 13.85 + r * 1.02 * math.sin(a), .10))
        tube("Birds", cur, [.06 + .13 * math.sin(math.pi * min(1, (k + 1) / 9)) ** .7 if k < 9 else .17 - .012 * (k - 9) for k in range(15)], 5, "gold", both)
        jaw = [side(x, z, .05) for x, z in ((-35.75, 13.02), (-35.1, 12.86), (-34.3, 12.72), (-33.4, 12.78), (-32.5, 12.75), (-31.6, 13.15))]
        tube("Birds", jaw, [.08, .13, .16, .15, .13, .05], 5, "gold", both)
        # nostril: a dark hollow with a rim above the bill
        nc = (-36.22, 14.30)
        rim = [side(nc[0] + .24 * math.cos(a), nc[1] + .24 * math.sin(a), .03) for a in np.linspace(0, 2 * pi, 9)[:-1]]
        cc = side(nc[0], nc[1], .10)
        K.add("Birds", [p for k in range(8) for p in (rim[k] + [0, sg * .07, 0], rim[(k + 1) % 8] + [0, sg * .07, 0], cc)], [pic("dark", .5, .5)] * 24, HARD, out=(-.3, sg, 0), both=both)

    # the mirror ball on its chain, from the tip of the beak
    bx, bz, br = -38.35, 11.16, .55
    G, V = [], []
    for i in range(8):
        a = math.pi * i / 7
        G.append([o + np.array([bx + br * math.sin(a) * math.cos(2 * pi * k / 12), br * math.sin(a) * math.sin(2 * pi * k / 12), bz + br * math.cos(a)]) for k in range(13)])
        V.append([pic("ball", k / 12, i / 7) for k in range(13)])
    K.grid("Birds", G, V, HARD, vol=True, both=both)
    tube("Birds", [o + np.array([bx, 0, bz + br - .05]), o + np.array([bx, 0, 13.42])], .045, 3, "gold", both, sm=HARD)

    # wings: a swelling shield on both sides of the body with a thick rolled front edge
    XS = [(-32.35, 2.1, 3.1), (-32.15, 1.0, 4.35), (-31.65, .1, 5.45), (-30.95, -1.0, 6.2), (-30.1, -1.0, 6.62), (-29.1, -1.0, 6.45), (-28.0, -1.0, 5.85), (-27.0, -1.0, 5.15), (-26.0, -1.0, 4.42)]
    OX = {-32.35: 5.3, -32.15: 5.75, -31.65: 6.5, -30.95: 7.2, -30.1: 7.75, -29.1: 8.2, -28.0: 8.55, -27.0: 8.8, -26.0: 8.95}
    for sg in (1, -1):
        def wp(x, z, inn=0.0):
            q = max(0, (z - 2.8) / 3.8)
            return o + np.array([x, sg * (OX[x] - 3.0 * q ** 1.9 - inn), z])
        rows = 7
        Go = [[wp(x, a + (b - a) * j / rows) for x, a, b in XS] for j in range(rows + 1)]
        Vo = [[pic("wing", (x + 32.35) / 6.4, min(.99, max(.01, 1 - (a + (b - a) * j / rows + 1.0) / 7.7))) for x, a, b in XS] for j in range(rows + 1)]
        Gi = [[wp(x, a + (b - a) * j / 3, .55) for x, a, b in XS] for j in range(4)]
        Vi = [[(x * .1, sv("gold", .2 + .2 * j)) for x, a, b in XS] for j in range(4)]
        K.grid("Birds", Go, Vo, SOFT, out=(0, sg, 0.15), both=both)
        K.grid("Birds", Gi, Vi, SOFT, out=(0, -sg, -.05), both=both)
        edge = [(-31.5, -.8), (-31.95, .3), (-32.38, 1.7), (-32.45, 2.9), (-32.2, 4.3), (-31.65, 5.5), (-30.9, 6.3), (-30.0, 6.68), (-29.0, 6.5), (-28.0, 5.92), (-27.0, 5.22), (-25.9, 4.5)]
        ox = lambda x: float(np.interp(x, sorted(OX), [OX[k] for k in sorted(OX)]))
        E = [o + np.array([x, sg * (ox(x) - 3.0 * max(0, (z - 2.8) / 3.8) ** 1.9 - .28), z]) for x, z in edge]
        tube("Birds", E, [.34, .38, .42, .44, .45, .46, .46, .44, .40, .34, .28, .16], 7, "gold", both)
        # the long quills along the hull: six rows, each a little longer than the one above
        tips = [(-18.65, 3.42, 4.12), (-9.25, 2.74, 3.42), (-7.29, 2.08, 2.74), (-5.40, 1.42, 2.08), (-3.35, .74, 1.42), (-1.55, .02, .74)]
        for i, (tx, z0, z1) in enumerate(tips):
            if sg < 0:
                tx = -14.6 - .25 * i
            y0, y1 = 8.30, 8.92 + .035 * i
            m = [(-26.6 + (tx - .9 + 26.6) * k / 4) for k in range(5)]
            zc = (z0 + z1) / 2
            Q = lambda x, y, z: o + np.array([x, sg * y, z])
            P, U = [], []
            nseg = len(m) - 1
            for a, b in zip(m, m[1:]):
                P += [Q(a, y1, z0), Q(b, y1, z0), Q(b, y1 - .10, z1), Q(a, y1, z0), Q(b, y1 - .10, z1), Q(a, y1 - .10, z1)]
                ua, ub = a / 9 + i * .37, b / 9 + i * .37
                U += [(ua, sv("feather", .98)), (ub, sv("feather", .98)), (ub, sv("feather", .02)), (ua, sv("feather", .98)), (ub, sv("feather", .02)), (ua, sv("feather", .02))]
            e = m[-1]
            tip = Q(tx, y1 - .05, zc)
            ue = e / 9 + i * .37
            P += [Q(e, y1, z0), tip, Q(e, y1 - .10, z1)]
            U += [(ue, sv("feather", .98)), (ue + .1, sv("feather", .5)), (ue, sv("feather", .02))]
            K.add("Birds", P, U, HARD, out=(0, sg, 0), both=both)
            ti = Q(tx, y0, zc)
            g = lambda f: sv("gold", f)
            K.add("Birds", [Q(m[0], y1, z0), Q(e, y1, z0), Q(e, y0, z0), Q(m[0], y1, z0), Q(e, y0, z0), Q(m[0], y0, z0), Q(e, y1, z0), tip, ti, Q(e, y1, z0), ti, Q(e, y0, z0)],
                  [(m[0] / 9, g(.2)), (e / 9, g(.2)), (e / 9, g(.8)), (m[0] / 9, g(.2)), (e / 9, g(.8)), (m[0] / 9, g(.8))] + [(0, g(.3)), (.1, g(.3)), (.1, g(.7)), (0, g(.3)), (.1, g(.7)), (0, g(.7))],
                  HARD, out=(0, 0, -1), both=both)
            K.add("Birds", [Q(e, y1 - .10, z1), tip, ti, Q(e, y1 - .10, z1), ti, Q(e, y0, z1)], [(0, g(.3)), (.1, g(.3)), (.1, g(.7)), (0, g(.3)), (.1, g(.7)), (0, g(.7))], HARD, out=(0, 0, 1), both=both)
            if i == 0 or sg > 0:
                x_ = -26.6 if i == 0 else tips[i - 1][0] - .9
                if x_ < e:
                    K.quad("Birds", Q(x_, y1 - .10, z1), Q(e, y1 - .10, z1), Q(e, y0, z1), Q(x_, y0, z1), [(0, g(.2)), (.8, g(.2)), (.8, g(.8)), (0, g(.8))], (0, 0, 1), both=both)


if __name__ == "__main__" and "--atlas" in sys.argv:
    make_atlas()

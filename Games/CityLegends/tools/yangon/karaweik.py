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
    base = np.array([40, 106, 82], np.float32) + pa[..., None] * np.array([9, 13, 13], np.float32) + tv[..., None] * 5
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


if __name__ == "__main__" and "--atlas" in sys.argv:
    make_atlas()

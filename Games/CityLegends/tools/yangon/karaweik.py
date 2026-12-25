"""karaweik.py (2026-12-26): Karaweik Palace on Kandawgyi lake, 1:1 (3 studs a metre, geo.py at YANGON_SCALE=1to1).

Run from Games/CityLegends (about a minute in all):
    python tools/yangon/karaweik.py            atlas + geometry + corner shadows + GLB + checks
    python tools/yangon/karaweik.py --shots    preview pictures (Blender 3.6 in the background, never the live one)
Writes imports/sync/karaweik/: karaweik.glb (6 meshes), karaweik_atlas.png (1024), karaweik_metal / _rough / _glow.png (512),
karaweik_place.json (box centre and size of every mesh); --shots adds prev_*.jpg and karaweik_sheet.jpg (photo points over the model).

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
PINK = "--pink" in sys.argv or "pink" in sys.argv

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
    GOLD = np.array([(108, 64, 18), (174, 119, 36), (219, 168, 59), (242, 199, 86), (254, 231, 146)], np.float32)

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
    f = 7 * (1 - (2 * dx) ** 2) * (.4 + .6 * yy / h) + .35 * np.cos(yy / 3.2 + 9 * np.abs(dx))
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
    fill = draw_mask(h, w, scroll_strip(h // 3, w, 44, 5, 0), blur=1.2)
    fill = sum(np.roll(np.roll(fill, i * h // 3, 0), i * 17, 1) for i in range(3))     # small curls between the big ones
    m = np.maximum(m, .55 * fill)
    c = gold(m, k=1.0, base=.60, ao=.9)
    dark = np.clip(1 - m / 2.6, 0, 1)[..., None]
    put("carve", c * (1 - dark * np.array([.40, .47, .55], np.float32)), m=.5, r=.4, g=.8)

    # --- band: the carved band along the hull
    h, w = size("band")
    m = draw_mask(h, w, scroll_strip(h, w, 22, 6, 6), blur=1.7)
    fill = draw_mask(h, w, scroll_strip(h // 2, w, 50, 4, 0), blur=1.1)
    m = np.maximum(m, .5 * (fill + np.roll(np.roll(fill, h // 2, 0), 13, 1)))
    c = gold(m, k=1.0, base=.58, ao=.9)
    dark = np.clip(1 - m / 2.4, 0, 1)[..., None]
    put("band", c * (1 - dark * np.array([.40, .47, .55], np.float32)), m=.5, r=.4, g=.8)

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
    base = np.array([34, 101, 64], np.float32) + pa[..., None] * np.array([9, 13, 13], np.float32) + tv[..., None] * 5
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
        d.rectangle((x0, 0, x0 + bw * .08, h), fill=(244, 239, 224))
        d.rectangle((x0 + bw * .92, 0, x0 + bw, h), fill=(244, 239, 224))
        for q in (.08, .92):
            d.line((x0 + bw * q, 0, x0 + bw * q, h), fill=(182, 172, 150), width=4)
        dg.rectangle((x0 + bw * .10, h * .04, x0 + bw * .90, h * .96), fill=255)
        cx, cy = x0 + bw * .5, h * .5
        O = []
        for k in range(48):
            a = 2 * math.pi * k / 48
            q = 1 + .06 * math.cos(8 * a)
            O.append((cx + bw * .305 * q * math.copysign(abs(math.cos(a)) ** .7, math.cos(a)), cy + h * .425 * q * math.copysign(abs(math.sin(a)) ** .7, math.sin(a))))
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
    inn = np.asarray(im, np.float32) + warm[..., None] * np.array([150, 92, 38], np.float32) + np.array([22, 11, 3], np.float32)
    inn *= (1 - .45 * np.exp(-(yy - h * .13) / (h * .13)))[..., None]
    a = o[..., None]
    put("arcade", g_ * (1 - a) + inn * a, m=.45 * (1 - o), r=.45, g=1.25 * (1 - o) + o * (.25 + .75 * warm))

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
    putp("glass", gl, m=.1, r=.18, g=.9)
    w = PIC["white"][1] * SS
    putp("white", np.array([236, 230, 212], np.float32) * (1 + .02 * noise(H, w, 26) + .008 * noise(H, w, 4))[..., None], r=.7, g=1.5)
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
    for nme, M in (("metal", met), ("rough", rou), ("glow", glo * .45)):      # night (photo of 4 Jul 2009): white walls and arcade gold brightest, windows dim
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

    def add(self, piece, P, U, sm=HARD, out=None, vol=False, both=False, whole=False):
        P, U = np.asarray(P, float).reshape(-1, 3, 3), np.asarray(U, float).reshape(-1, 3, 2)
        n = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
        ok = np.linalg.norm(n, axis=1) > 1e-7
        P, U, n = P[ok], U[ok], n[ok]
        if vol:                                   # a closed solid: outward = positive volume
            if np.einsum("ij,ij->i", P[:, 0], np.cross(P[:, 1], P[:, 2])).sum() < 0:
                P, U = P[:, ::-1], U[:, ::-1]
        elif out is not None:                     # a hint: the way the faces look
            o = np.asarray(out, float)
            f = (n @ o) < 0 if not whole else np.full(len(P), (n @ o).sum() < 0)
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
        self.add(piece, P, U, sm, out, vol, both, whole=True)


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
         (1.04, .70, .7), (1.0, .40, .9), (.91, .08, 1), (.77, -.07, 1), (.62, .04, 1), (0, .60, 1)]
BARGE_S = [(0, 1.0, 0), (.42, .55, 0), (.76, .42, 0), (1.0, .97, .3), (1.0, .38, .8), (.78, -.05, 1), (0, .60, 1)]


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

    # raised plates on the breast: outlines (sideways, z) from the front photo, stepped ridges towards the middle
    pi = math.pi

    def leaf(half, mid, rings, ang=False, turn=0.0, both_sides=True):
        """half: outline from the lower tip up to the top middle; mid = z of the middle; rings (scale, lift)."""
        ol = [(a, z) for a, z in half] + ([(-a, z) for a, z in half[::-1] if abs(a) > 1e-6] if both_sides else [])
        n = len(ol)
        G, V, L = [], [], [0.0]
        for i in range(n):
            L.append(L[-1] + math.dist(ol[i], ol[(i + 1) % n]) * (1.6 if ang else 1))
        for r, (sc, lift) in enumerate(rings):
            g = []
            for k in range(n + 1):
                a, z = ol[k % n]
                z = mid[1] + (z - mid[1]) * sc
                a = mid[0] + (a - mid[0]) * sc
                th = pi + (a + turn if ang else math.asin(max(-.98, min(.98, a / float(interp(BODY, z)[2])))))
                g.append(o + body_pt(z, th) + body_n(z, th) * lift)
            G.append(g)
            V.append([(L[k] / 9, sv("gold", (.95, .15, .75, .2, .8, .15, .7, .2)[r])) for k in range(n + 1)])
        P, U = grid_tris(G, V)
        c = np.mean(G[-1][:-1], 0) + 0
        cz, ca = mid[1], (mid[0] + turn if ang else 0.0)
        c = o + body_pt(cz, pi + ca) + body_n(cz, pi + ca) * rings[-1][1]
        for k in range(n):
            P += [G[-1][k], G[-1][k + 1], c]
            U += [((g[1] - C) / 9 + .3, sv("gold", .5 + .12 * (g[2] - cz))) for g in (G[-1][k], G[-1][k + 1], c)]
        K.add("Birds", P, U, 24, out=body_n(cz, pi + ca), both=both, whole=True)
    leaf([(0, 4.69), (.5, 4.84), (.88, 5.35), (1.18, 6.2), (1.42, 6.95), (2.0, 7.5), (1.36, 7.6), (1.0, 7.95), (.95, 8.6), (.6, 9.2), (0, 9.2)], (0, 7.4),
         [(1.03, -.12), (.985, .15), (.88, .10), (.85, .24), (.64, .17), (.60, .32), (.34, .24), (.30, .38)])
    leaf([(0, 8.31), (.45, 8.58), (.75, 8.86), (1.12, 8.95), (1.52, 9.38), (1.3, 9.78), (.9, 9.9), (.5, 10.15), (0, 10.15)], (0, 9.55),
         [(1.03, -.10), (.98, .28), (.76, .22), (.70, .36), (.42, .29), (.36, .43)])
    leaf([(0, 9.82), (.45, 10.02), (.95, 10.0), (1.05, 10.32), (.55, 10.55), (0, 10.95)], (0, 10.4), [(1.05, -.10), (.97, .30), (.6, .40)])
    for sg in (1, -1):                              # the mantle that falls from the neck over the shoulder: two rows of long feathers
        for z0, z1, a0, a1, lf in ((8.9, 5.95, .98, 1.80, .13), (10.6, 8.15, .70, 1.78, .20)):
            nc = 7
            G, V = [[], [], [], [], []], [[], [], [], [], []]
            for k in range(nc + 1):
                q = k / nc
                a = a0 + (a1 - a0) * q
                zb = z1 + (z0 - z1) * (.55 * abs(2 * q - .75) ** 2.2) + (.10 if k % 2 else 0)
                zt = z0 - .35 * (2 * q - 1) ** 2
                for r, (f, l) in enumerate(((0, -.08), (.35, lf * .6), (.94, lf), (1.0, lf * .75), (.985, -.12))):
                    z = zt + (zb - zt) * f
                    if k in (0, nc):
                        l = -.08
                    G[r].append(o + body_pt(z, pi + sg * a) + body_n(z, pi + sg * a) * l)
                    V[r].append((q * .23 * (1.3 if z0 > 10 else 1), sv("petal", (0, .4, .93, 1, .5)[r])))
            K.grid("Birds", G, V, 40, out=body_n(8, pi + sg * 1.3), both=both)

    # five layered neck collars, open to the front, their points standing off at the back (north photo)
    nn = 18
    for i, (tx, tz) in enumerate([(-30.35, 6.75), (-30.05, 8.0), (-29.72, 9.95), (-29.62, 12.05), (-29.95, 13.75)]):
        A = 2.35 - i * .10                           # how far round the collar goes on each side
        G, V = [[], [], [], [], []], [[], [], [], [], []]
        for k in range(nn + 1):
            th = -A + 2 * A * k / nn
            w = math.cos(th / A * math.pi / 2) ** .8 if abs(th) < A else 0
            zr = tz - .95 * math.exp(-((abs(th) - .62) / .42) ** 2) + 1.25 * (abs(th) / A) ** 2.2
            zr += (.05 if k % 2 else -.03) * (1 if abs(th) > .2 else 0)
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
            if k in (0, nn):                         # the two front ends sink into the neck
                mid = rim = low = base
            G[0].append(o + base - dirv * .10)
            G[1].append(o + mid - dirv * (.12 if k in (0, nn) else 0))
            G[2].append(o + rim - dirv * (.12 if k in (0, nn) else 0))
            G[3].append(o + low - dirv * .12)
            u = k / nn * .82
            G[4].append(o + base - dirv * .10)
            for j, f in enumerate((.04, .5, .97, .3, .1)):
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
            yy *= 1 - .10 * max(0, -zq) - .38 * max(0, zq)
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
    def bill(tab, nb, droop, name):
        G, V = [], []
        for i, (x, zb, zt, w, pw) in enumerate(tab):
            g = []
            for k in range(nb + 1):
                a = 2 * pi * k / nb
                ca, sa = math.cos(a), math.sin(a)
                g.append(o + np.array([x, w * math.copysign(abs(sa) ** pw, sa), (zb + zt) / 2 + (zt - zb) / 2 * math.copysign(abs(ca) ** .9, ca)
                                       - droop * (1 - .8 * i / (len(tab) - 1)) * abs(sa) ** 4]))
            G.append(g)
            V.append([(i * .035, sv(name, .15 + .7 * abs(2 * k / nb - 1))) for k in range(nb + 1)])
        ex = ([], [])
        for R, vv, cc in ((G[0], V[0], np.mean(G[0][:-1], 0)), (G[-1][::-1], V[-1][::-1], np.mean(G[-1][:-1], 0))):
            for k in range(nb):
                ex[0].extend([R[k + 1], R[k], cc])
                ex[1].extend([vv[k + 1], vv[k], vv[k]])
        K.grid("Birds", G, V, SOFT, vol=True, both=both, extra=ex)
    bill([(-35.9, 13.18, 14.30, 1.22, .8), (-36.6, 13.10, 14.10, 1.20, .8), (-37.2, 13.10, 13.83, 1.06, .75), (-37.8, 13.16, 13.68, .90, .7), (-38.3, 13.24, 13.62, .72, .65),
          (-38.62, 13.33, 13.60, .46, .6)], 12, .20, "gold")
    bill([(-35.3, 12.22, 13.17, 1.42, .8), (-36.2, 12.52, 13.12, 1.14, .8), (-37.0, 12.78, 13.085, .98, .75), (-37.8, 12.98, 13.14, .78, .7), (-38.28, 13.13, 13.215, .54, .65)], 12, .20, "gold")
    # mouth: a dark core between the two halves, and a dark line running back into the cheek
    bill([(-35.7, 13.09, 13.25, 1.27, .8), (-37.0, 13.04, 13.14, 1.03, .8), (-38.2, 13.16, 13.25, .62, .7)], 10, .20, "column")
    PB, UB, sm = K.t["Birds"][-1]
    for q in (-1, -2):
        P_, U_, s_ = K.t["Birds"][q]
        U_[...] = pic("dark", .5, .5)

    # crest: four hoods over the skull, each with a straight ridge up to a hooked point and a rim that runs down
    # and forward to the ear (north photo); from the front they make one tall pointed helmet
    Hs = sorted(HEAD, key=lambda h: h[0])

    def skull(x, a, lift):
        zb, zt, w = (float(np.interp(x, [h[0] for h in Hs], [h[j] for h in Hs])) for j in (1, 2, 3))
        ca, sa = math.cos(a), math.sin(a)
        zq = abs(ca) ** .87 * (1 if ca > 0 else -1)
        yy = w * abs(sa) ** .87 * (1 if sa > 0 else -1) * (1 - .10 * max(0, -zq) - .38 * max(0, zq))
        return np.array([x, yy * (1 + lift / w), (zb + zt) / 2 + ((zt - zb) / 2 + lift) * zq])
    AA = np.linspace(0, 1.75, 40)

    def on_skull(p_, lift):
        """height of the skull (plus lift) at the same x and sideways offset."""
        S_ = np.array([skull(max(-36.4, min(p_[0], -30.6)), a, lift) for a in AA])
        return float(np.interp(abs(p_[1]), S_[:, 1], S_[:, 2]))
    for i, (x0, tip, ear_, fa) in enumerate([(-36.1, (-35.35, 15.82), (-35.55, 1.50, 14.72), 1.02), (-35.45, (-34.25, 16.36), (-34.55, 1.86, 14.55), 1.18),
                                             (-34.35, (-32.75, 16.98), (-33.35, 2.02, 14.10), 1.38), (-32.95, (-30.70, 17.20), (-32.0, 2.02, 13.35), 1.62)]):
        m = 12
        rows, uv = [[], [], [], [], []], [[], [], [], [], []]
        for k in range(m + 1):
            q0 = 2 * k / m - 1
            q, sg_ = abs(q0), (1 if q0 >= 0 else -1)
            f = skull(x0 + .5 * q ** 2 * (ear_[0] - x0), sg_ * q * fa, .03)
            r = np.array([tip[0] + (ear_[0] - tip[0]) * q ** .7, sg_ * ear_[1] * q ** .8, ear_[2] + (tip[1] - ear_[2]) * (1 - q) ** 1.12])
            r[2] = max(r[2], on_skull(r, .16))
            md = f * .5 + r * .5 + np.array([0, sg_ * .06 * q, 0])
            md[2] = max(md[2] + .04, on_skull(md, .12))
            un = np.array([r[0] - .10, r[1] * .97, 0])
            un[2] = min(on_skull(un, -.10), r[2] - .12)
            for j, (p, v) in enumerate(((f, .05), (md, .5), (r, .90), (un, .3))):
                rows[j].append(o + p)
                uv[j].append((k / m * .30, sv("petal" if j < 3 else "gold", v)))
            rows[4].append(o + f)
            uv[4].append((k / m * .30, sv("gold", .6)))
        ex = ([], [])
        for k, d in ((0, 1), (m, -1)):               # close the two lower ends
            q4 = [rows[j][k] for j in range(4)]
            for t in ((0, 1, 2), (0, 2, 3)):
                t = t[::d]
                ex[0].extend(q4[j] for j in t)
                ex[1].extend(uv[j][k] for j in t)
        P, U = grid_tris(rows, uv)
        P, U = np.array(P + ex[0]).reshape(-1, 3, 3), np.array(U + ex[1]).reshape(-1, 3, 2)
        nr = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])[:2 * m]
        if nr[:, 2].sum() < 0:
            P, U = P[:, ::-1], U[:, ::-1]
        K.add("Birds", P, U, 40, both=both)
    # the nose hump over the bill with its two round holes
    G, V = [], []
    for i in range(6):
        a = pi * i / 5
        G.append([o + np.array([-35.95 - .60 * math.sin(a) * math.cos(2 * pi * k / 12), .86 * math.sin(a) * math.sin(2 * pi * k / 12), 14.40 + .78 * math.cos(a)]) for k in range(13)])
        V.append([(k / 12 * .3, sv("gold", .1 + .16 * i)) for k in range(13)])
    K.grid("Birds", G, V, SOFT, vol=True, both=both)
    for sg in (1, -1):
        def dome(a, b, lift):
            """a = angle to the side, b = height angle on the hump."""
            return o + np.array([-35.95 - (.60 + lift) * math.cos(b) * math.cos(a), sg * (.86 + lift) * math.cos(b) * math.sin(a), 14.40 + (.78 + lift) * math.sin(b)])
        R_ = [[dome(.62 + r * 1.15 * math.cos(2 * pi * k / 10), .14 + r * math.sin(2 * pi * k / 10), l) for k in range(11)] for r, l in ((.40, -.02), (.33, .10), (.23, .03))]
        V_ = [[(k * .03, sv("gold", v)) for k in range(11)] for v in (.8, .1, .7)]
        K.grid("Birds", R_, V_, SOFT, out=(-.8, sg * .6, .1), both=both)
        c = dome(.62, .14, .02)
        K.add("Birds", [p for k in range(10) for p in (R_[2][k], R_[2][k + 1], c)], [pic("dark", .5, .5)] * 30, HARD, out=(-.8, sg * .6, .1), both=both, whole=True)

    for sg in (1, -1):
        def side(x, z, lift=0.0):
            """a point on the cheek at (x, z)."""
            H = sorted(HEAD, key=lambda h: h[0])
            zb, zt, w = (np.interp(x, [h[0] for h in H], [h[j] for h in H]) for j in (1, 2, 3))
            q = np.clip((z - (zb + zt) / 2) / ((zt - zb) / 2), -.98, .98)
            y = w * (1 - abs(q) ** 2.3) ** (1 / 2.3) * (1 - .10 * max(0, -q) - .38 * max(0, q))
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
    XS = [(-34.15, 4.85), (-33.6, 5.85), (-32.8, 6.38), (-31.8, 6.62), (-30.6, 6.55), (-29.4, 6.1), (-28.2, 5.42), (-27.0, 4.78), (-26.0, 4.40), (-25.7, 4.36)]
    OW = [4.75, 5.30, 6.05, 6.90, 7.70, 8.30, 8.85, 9.20, 9.32, 8.80]
    KW = [1.1, 1.6, 2.2, 2.7, 3.0, 3.1, 3.2, 3.2, 3.2, 2.4]
    ox = lambda x, z: float(np.interp(x, [v[0] for v in XS], OW)) - float(np.interp(x, [v[0] for v in XS], KW)) * max(0, (z - 2.8) / 3.8) ** 1.9
    for sg in (1, -1):
        wp = lambda x, z, inn=0.0: o + np.array([x, sg * (ox(x, z) - inn), z])
        rows = 7
        lv = lambda b, j, n: -1 + (b + 1) * j / n
        Go = [[wp(x, lv(b, j, rows)) for x, b in XS] for j in range(rows + 1)]
        Vo = [[pic("wing", min(.99, (x + 34.2) / 8.5), min(.99, max(.01, 1 - (lv(b, j, rows) + 1.0) / 7.7))) for x, b in XS] for j in range(rows + 1)]
        Gi = [[wp(x, lv(b, j, 3), .5) for x, b in XS] for j in range(4)]
        Vi = [[(x * .1, sv("gold", .2 + .2 * j)) for x, b in XS] for j in range(4)]
        K.grid("Birds", Go, Vo, SOFT, out=(0, sg, 0.15), both=both)
        K.grid("Birds", Gi, Vi, SOFT, out=(0, -sg, -.05), both=both)
        edge = [(-34.0, -.8), (-34.2, .6), (-34.3, 2.2), (-34.25, 3.6), (-34.1, 4.7), (-33.55, 5.8), (-32.75, 6.4), (-31.8, 6.68), (-30.6, 6.62), (-29.4, 6.18), (-28.2, 5.5), (-27.0, 4.85), (-25.9, 4.48)]
        E = [wp(x, z, .25) for x, z in edge]
        tube("Birds", E, [.40, .42, .44, .45, .46, .46, .46, .45, .43, .40, .35, .28, .16], 7, "gold", both)
        # a floor inside the wing, so that nobody looks down into the hull
        F = [[o + np.array([x, sg * y, 4.18]) for y in (a, float(ox(x, 4.18)) - .45)] for x, a in ((-33.7, 3.4), (-31.8, 3.0), (-29.9, 3.0), (-28.0, 5.5), (-26.0, 7.0))]
        K.grid("Birds", F, [[(i * .2, sv("gold", v)) for v in (.2, .8)] for i in range(5)], HARD, out=(0, 0, 1), both=both)
        # the long quills along the hull: six rows, each a little longer than the one above
        tips = [(-18.65, 3.42, 4.12), (-9.25, 2.74, 3.42), (-7.29, 2.08, 2.74), (-5.40, 1.42, 2.08), (-3.35, .74, 1.42), (-1.55, .02, .74)]
        for i, (tx, z0, z1) in enumerate(tips):
            if sg < 0:
                tx = -14.6 - .25 * i
            y0, y1 = 8.30, 8.92 + .035 * i
            m = [(-27.2 + (tx - .9 + 27.2) * k / 4) for k in range(5)]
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
                x_ = -27.2 if i == 0 else tips[i - 1][0] - .9
                if x_ < e:
                    K.quad("Birds", Q(x_, y1 - .10, z1), Q(e, y1 - .10, z1), Q(e, y0, z1), Q(x_, y0, z1), [(0, g(.2)), (.8, g(.2)), (.8, g(.8)), (0, g(.8))], (0, 0, 1), both=both)



# ------------------------------------------------------------------------------------------------------- hull and stern
# station: keel (x, z, half-width), band foot (x, z), band top (x, z), rim (x, z), half-width at the rim
HULL = [((-30.0, -1.5, 5.4), (-30.0, 3.40), (-30.0, 4.26), (-30.0, 4.45), 6.0),
        ((-26.0, -1.5, 7.4), (-26.0, 3.40), (-26.0, 4.26), (-26.0, 4.45), 8.1),
        ((-21.0, -1.5, 7.9), (-21.0, 3.40), (-21.0, 4.26), (-21.0, 4.45), 8.55),
        ((-3.0, -1.5, 8.0), (-3.0, 3.40), (-3.0, 4.26), (-3.0, 4.45), 8.6),
        ((14.0, -1.5, 8.0), (14.0, 3.40), (14.0, 4.26), (14.0, 4.45), 8.6),
        ((26.0, -1.5, 8.0), (26.0, 3.40), (26.0, 4.26), (26.0, 4.45), 8.6),
        ((32.2, -1.5, 7.5), (32.3, 3.46), (32.25, 4.32), (32.2, 4.55), 8.45),
        ((35.6, -1.5, 6.1), (35.56, 4.14), (35.2, 4.95), (34.9, 5.35), 7.75),
        ((38.4, -1.4, 4.2), (37.95, 5.12), (37.4, 5.92), (37.0, 6.35), 6.95),
        ((40.4, 1.6, 2.7), (40.7, 7.06), (40.0, 7.78), (39.5, 8.25), 6.0),
        ((42.6, 7.2, 2.5), (42.5, 9.0), (41.75, 9.6), (41.2, 10.05), 5.15),
        ((44.3, 10.4, 2.6), (44.05, 11.6), (43.2, 12.05), (42.55, 12.35), 4.4),
        ((45.55, 13.6, 2.8), (45.2, 14.4), (44.3, 14.75), (43.65, 14.95), 3.85),
        ((46.05, 16.6, 3.0), (45.8, 17.0), (44.95, 17.15), (44.3, 17.25), 3.5),
        ((46.3, 19.30, 3.2), (46.12, 19.38), (45.3, 19.42), (44.65, 19.42), 3.35)]


def hull():
    both = True
    o = np.array([0, C, 0.0])
    n = len(HULL)
    Lb = [0]
    for a, b in zip(HULL, HULL[1:]):
        Lb.append(Lb[-1] + math.dist(a[1], b[1]))
    for sg in (1, -1):
        def sec(h):
            (kx, kz, kw), (fx, fz), (tx, tz), (rx, rz), w = h
            q = lambda x, y, z: o + np.array([x, sg * y, z])
            return dict(k=q(kx, kw, kz), f=q(fx, w - .16, fz), f2=q(fx, w + .06, fz), t=q(tx, w + .06, tz), t2=q(tx, w + .16, tz), r=q(rx, w + .16, rz),
                        i=q(rx, w - .42, rz), d=q(rx + (.10 if rz > 5 else 0), w - .42, rz - (.22 if rz > 5 else .05)))
        S = [sec(h) for h in HULL]
        for i in range(n - 1):
            a, b = S[i], S[i + 1]
            u0, u1 = Lb[i] / 18, Lb[i + 1] / 18
            m = (a["t"] + b["t"]) / 2 - (np.array([(HULL[i][3][0] + HULL[i + 1][3][0]) / 2 - .8, C, (HULL[i][1][1] + HULL[i + 1][1][1]) / 2]))
            out = np.array([0, sg, 0.0])
            K.quad("Hull", a["k"], b["k"], b["f"], a["f"], [(u0 * 1.2, sv("red", .98)), (u1 * 1.2, sv("red", .98)), (u1 * 1.2, sv("red", .02)), (u0 * 1.2, sv("red", .02))], out, both, SOFT)
            K.quad("Hull", a["f"], b["f"], b["f2"], a["f2"], [(u0, sv("gold", .2)), (u1, sv("gold", .2)), (u1, sv("gold", .4)), (u0, sv("gold", .4))], a["f"] - a["t"] + [0, 0, -.001], both)
            K.quad("Hull", a["f2"], b["f2"], b["t"], a["t"], [(u0, sv("band", 1)), (u1, sv("band", 1)), (u1, sv("band", 0)), (u0, sv("band", 0))], out, both, SOFT)
            K.quad("Hull", a["t"], b["t"], b["t2"], a["t2"], [(u0, sv("gold", .2)), (u1, sv("gold", .2)), (u1, sv("gold", .4)), (u0, sv("gold", .4))], a["f"] - a["t"], both)
            K.quad("Hull", a["t2"], b["t2"], b["r"], a["r"], [(u0, sv("gold", .8)), (u1, sv("gold", .8)), (u1, sv("gold", .3)), (u0, sv("gold", .3))], out, both, SOFT)
            up = np.cross(b["r"] - a["r"], [0, 1, 0])
            up = up if up[2] > 0 or (abs(up[2]) < 1e-6) else -up
            if i >= n - 3:
                up = np.array([-1, 0, .2])
            K.quad("Hull", a["r"], b["r"], b["i"], a["i"], [(u0, sv("gold", .1)), (u1, sv("gold", .1)), (u1, sv("gold", .6)), (u0, sv("gold", .6))], up, both, SOFT)
            K.quad("Hull", a["i"], b["i"], b["d"], a["d"], [(u0, sv("gold", .6)), (u1, sv("gold", .6)), (u1, sv("gold", .9)), (u0, sv("gold", .9))], (0, -sg, 0), both)
    # floors: stone deck, then the red panels that climb the stern
    Lr = [0]
    for a, b in zip(HULL[6:], HULL[7:]):
        Lr.append(Lr[-1] + math.dist(a[3], b[3]))
    q = lambda x, y, z: o + np.array([x, y, z])
    for i in range(n - 1):
        A, B = HULL[i], HULL[i + 1]
        dz = lambda h: h[3][1] - (.22 if h[3][1] > 5 else .05)
        dx = lambda h: h[3][0] + (.10 if h[3][1] > 5 else 0)
        wa, wb = A[4] - .42, B[4] - .42
        up = (0, 0, 1) if i < n - 4 else (-1, 0, .3)
        if i < 6:
            k = max(1, int(round((B[3][0] - A[3][0]) / 6)))
            for j in range(k):
                f0, f1 = j / k, (j + 1) / k
                xa, xb = A[3][0] + (B[3][0] - A[3][0]) * f0, A[3][0] + (B[3][0] - A[3][0]) * f1
                ya, yb = wa + (wb - wa) * f0, wa + (wb - wa) * f1
                za, zb = dz(A) + (dz(B) - dz(A)) * f0, dz(A) + (dz(B) - dz(A)) * f1
                for y0, y1 in ((-1, 0), (0, 1)):
                    K.quad("Hull", q(xa, y0 * ya, za), q(xb, y0 * yb, zb), q(xb, y1 * yb, zb), q(xa, y1 * ya, za), [pic("deck", 0, 0), pic("deck", 0, 1), pic("deck", 1, 1), pic("deck", 1, 0)], (0, 0, 1), both)
        else:
            a, b = Lr[i - 6] / Lr[-1], Lr[i - 5] / Lr[-1]
            K.quad("Hull", q(dx(A), -wa, dz(A)), q(dx(B), -wb, dz(B)), q(dx(B), wb, dz(B)), q(dx(A), wa, dz(A)),
                   [(a * .999, sv("tail", 0)), (b * .999, sv("tail", 0)), (b * .999, sv("tail", 1)), (a * .999, sv("tail", 1))], up, both, SOFT)
        # the underside, seen from behind where the stern rises
        ka, kb = A[0], B[0]
        K.quad("Hull", q(ka[0], -ka[2], ka[1]), q(kb[0], -kb[2], kb[1]), q(kb[0], kb[2], kb[1]), q(ka[0], ka[2], ka[1]),
               [(0, sv("red", .1)), (.2, sv("red", .1)), (.2, sv("red", .9)), (0, sv("red", .9))], (.6, 0, -.4) if i > 7 else (0, 0, -1), both, SOFT)
    # the flat top of the stern
    h = HULL[-1]
    w = h[4]
    zt = h[3][1]
    K.quad("Hull", q(h[0][0], -h[0][2], h[0][1]), q(h[0][0], h[0][2], h[0][1]), q(h[3][0] + .1, w - .42, zt - .22), q(h[3][0] + .1, -w + .42, zt - .22),
           [(0, sv("gold", .1)), (.5, sv("gold", .1)), (.5, sv("gold", .9)), (0, sv("gold", .9))], (0, 0, 1), both)
    for sg in (1, -1):
        for a, b, c, d in (((h[0][0], h[0][2], h[0][1]), (h[1][0], w + .06, h[1][1]), (h[3][0], w + .16, zt), (h[3][0] + .1, w - .42, zt - .22)),):
            K.quad("Hull", *[q(x, sg * y, z) for x, y, z in (a, b, c, d)], [(0, sv("gold", .2)), (.1, sv("gold", .2)), (.1, sv("gold", .6)), (0, sv("gold", .6))], (0, 0, 1), both)
        # the low carved crest where the railing ends and the stern begins to climb
        prism("Hull", [(32.55, 4.4), (32.55, 5.75), (34.2, 5.62), (35.6, 6.05), (37.3, 7.0), (37.2, 6.2), (34.9, 5.15)],
              [(0, sv("carve", 1)), (0, sv("carve", 0)), (.14, sv("carve", 0)), (.26, sv("carve", 0)), (.42, sv("carve", .1)), (.42, sv("carve", 1)), (.2, sv("carve", 1))],
              q(0, 0, 0) + [0, sg * 7.62, 0], (1, -sg * .15, 0), (0, 0, 1), (sg * .15, 1, 0), .16, both=both)

    # deck between the hulls, its carved front with the arch, and the shaded piles behind
    yb = C - 8.6 + .30
    for x0, x1 in ((-14.2, -11.4), (17.2, 21.4)):
        for y0, y1 in ((-yb, 0), (0, yb)):
            K.quad("Hull", (x0, y0, 4.36), (x1, y0, 4.36), (x1, y1, 4.36), (x0, y1, 4.36), [pic("deck", 0, 0), pic("deck", 0, 1), pic("deck", 1, 1), pic("deck", 1, 0)], (0, 0, 1))
    box("Hull", -14.50, -14.2, -yb, yb, 3.45, 4.41, "band", 9.0, faces="xXzZ")
    ar = [(-yb, 3.40), (-yb, 1.2), (-4.35, 1.9), (-3.9, 2.5), (-3.2, 2.55), (-2.8, 3.0), (-1.9, 2.9), (-1.3, 3.2), (0, 3.12), (1.3, 3.2), (1.9, 2.9), (2.8, 3.0), (3.2, 2.55), (3.9, 2.5), (4.35, 1.9), (yb, 1.2), (yb, 3.40)]
    prism("Hull", ar, [(a / 14 + .5, sv("carve", min(1, max(0, (3.45 - b) / 2.3)))) for a, b in ar], (-14.33, 0, 0), (0, 1, 0), (0, 0, 1), (-1, 0, 0), .2)
    for x, sx in ((-12.6, -1), (19.8, 1)):            # shade under the deck, with a few piles in front
        K.quad("Hull", (x, -yb - .2, -1.5), (x, yb + .2, -1.5), (x, yb + .2, 4.3), (x, -yb - .2, 4.3), [pic("dark", 0, 1), pic("dark", 1, 1), pic("dark", 1, 0), pic("dark", 0, 0)], (sx, 0, 0))
        for y in (-3.3, -1.1, 1.1, 3.3):
            column("Hull", x + sx * .5, y, -1.5, 4.3, .26, 6, pc="white")
    box("Hull", 21.1, 21.45, -yb, yb, 3.45, 4.42, "band", 9.0, faces="xXzZ")


# ------------------------------------------------------------------------------------------------------- halls
COLS = [24.64, 20.94, 17.20, 16.00, 12.32, 8.59, 4.92, 1.18, -2.55, -6.30, -10.07, -11.36, -14.93, -18.68]
Z0 = 4.40                                          # deck
CX = 2.85                                          # the tower's middle along the hulls


def bays(piece, p, q, z0, z1, n, out, i0=0, both=False, m=1):
    """n arcade bays between two points (plan), one picture bay each."""
    p, q = np.asarray(p, float), np.asarray(q, float)
    for i in range(n):
        a, b = p + (q - p) * i / n, p + (q - p) * (i + 1) / n
        k = (i0 + i * m) % 6
        K.quad(piece, (*a, z0), (*b, z0), (*b, z1), (*a, z1), [(k / 6, sv("arcade", 1)), ((k + 1) / 6, sv("arcade", 1)), ((k + 1) / 6, sv("arcade", 0)), (k / 6, sv("arcade", 0))], (*out, 0), both)


def white(piece, a, b, c, d, out, both=False, name="white"):
    K.quad(piece, a, b, c, d, [pic(name, 0, 1), pic(name, 1, 1), pic(name, 1, 0), pic(name, 0, 0)], out, both)


def column(piece, x, y, z0, z1, r=.29, n=6, both=False, strip="column", pc=None):
    R = lambda z: [(x + r * math.cos(2 * math.pi * (k + .5) / n), y + r * math.sin(2 * math.pi * (k + .5) / n), z) for k in range(n + 1)]
    a, b = R(z0), R(z1)
    P, U = [], []
    for k in range(n):
        P += [a[k], a[k + 1], b[k + 1], a[k], b[k + 1], b[k]]
        if pc:
            U += [pic(pc, .2, 1), pic(pc, .6, 1), pic(pc, .6, 0), pic(pc, .2, 1), pic(pc, .6, 0), pic(pc, .2, 0)]
        else:
            U += [(k / 16, sv(strip, 1)), ((k + 1) / 16, sv(strip, 1)), ((k + 1) / 16, sv(strip, 0)), (k / 16, sv(strip, 1)), ((k + 1) / 16, sv(strip, 0)), (k / 16, sv(strip, 0))]
    P = np.array(P).reshape(-1, 3, 3)
    nr = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
    f = np.einsum("ij,ij->i", nr[:, :2], P.mean(1)[:, :2] - np.array([x, y])) < 0
    U = np.array(U).reshape(-1, 3, 2)
    P[f], U[f] = P[f][:, ::-1], U[f][:, ::-1]
    K.add(piece, P, U, SOFT, both=both)


def halls():
    both = True
    H = "Hall"
    # lower storey: arcade walls, columns in front
    z1 = 9.15
    c = sorted(COLS)
    wo, wi = 6.35, -6.35
    X0, X1 = -19.35, 25.35
    xs = [X0] + c[1:-1] + [X1]
    k = 0
    for a, b in zip(xs, xs[1:]):
        if b - a < 2:                                # the narrow white pier with its gold bracket
            white(H, (a, C + wo, Z0), (b, C + wo, Z0), (b, C + wo, z1), (a, C + wo, z1), (0, 1, 0), both)
        else:
            bays(H, (a, C + wo), (b, C + wo), Z0, z1, 1, (0, 1), k, both)
            k += 2 if k % 6 != 4 else 3
    bays(H, (X0, C + wi), (-10.5, C + wi), Z0, z1, 2, (0, -1), 1, both)
    bays(H, (16.2, C + wi), (X1, C + wi), Z0, z1, 2, (0, -1), 3, both)
    for x, sx, xe in ((X0, -1, -22.4), (X1, 1, 28.6)):
        for a, b in ((wi, -3.25), (3.25, wo)):
            bays(H, (x, C + a), (x, C + b), Z0, z1, 1, (sx, 0), 2, both)
        # the narrower end bay under the end gable: arcade below, white gable wall above
        for y in (-3.25, 3.25):
            bays(H, (x, C + y), (xe, C + y), Z0, z1, 1, (0, np.sign(y)), 4, both)
            xi = x - sx * 3.4                        # runs on behind the hip of the wide roof
            white(H, (xi, C + y, z1), (xe, C + y, z1), (xe, C + y, 12.7), (xi, C + y, 12.7), (0, np.sign(y), 0), both)
        bays(H, (xe, C - 3.25), (xe, C + 3.25), Z0, z1, 2, (sx, 0), 0, both)
        white(H, (xe, C - 3.25, z1), (xe, C + 3.25, z1), (xe, C + 3.25, 12.7), (xe, C - 3.25, 12.7), (sx, 0, 0), both)
        K.add(H, [(xe, C - 3.25, 12.7), (xe, C + 3.25, 12.7), (xe, C, 14.75)], [pic("white", 0, 1), pic("white", 1, 1), pic("white", .5, .3)], HARD, (sx, 0, 0), both=both)
        for y in (-3.05, 3.05):
            column(H, xe + sx * .42, C + y, Z0, 9.3, both=both)
        for y in (-6.7, 6.7):
            column(H, x + sx * .36, C + y, Z0, 9.0, both=both)
    for x in COLS:
        column(H, x, C + 6.72, Z0, 9.0, both=both)
    for x in (-17.0, -12.6, 21.2, 24.2):
        column(H, x, C - 6.72, Z0, 9.0, both=both)

    # upper storeys: medallion walls (five bays in the middle, two flat ones each side), plain at the ends
    def med(x0, x1, z0, z1, n, u, both=True):
        for sg in (1, -1):
            y = C + sg * 2.75
            for i in range(n):
                a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n
                f = (u + i) / 8
                K.quad(H, (a, y, z0), (b, y, z0), (b, y, z1), (a, y, z1), [(f, sv("medal", 1)), (f + .125, sv("medal", 1)), (f + .125, sv("medal", 0)), (f, sv("medal", 0))], (0, sg, 0), both)
    med(-7.35, 12.95, 12.20, 14.98, 5, 0)
    med(-16.3, -7.35, 11.9, 13.60, 2, 5)
    med(12.95, 21.85, 11.9, 13.60, 2, 2)
    for x0, x1, xw, sx, z0, z1, zr in ((-7.35, 0, -7.35, -1, 13.0, 14.98, 18.0), (0, 0, 12.95, 1, 13.0, 14.98, 18.0), (0, 0, -16.3, -1, 12.0, 13.6, 16.8), (0, 0, 21.85, 1, 12.0, 13.6, 16.8)):
        white(H, (xw, C - 2.75, z0), (xw, C + 2.75, z0), (xw, C + 2.75, z1), (xw, C - 2.75, z1), (sx, 0, 0), both)
        K.add(H, [(xw, C - 2.75, z1), (xw, C + 2.75, z1), (xw, C, zr)], [pic("white", 0, 1), pic("white", 1, 1), pic("white", .5, .1)], HARD, (sx, 0, 0), both=both)

    # the middle house between the hulls: a white gable front with two windows over a gold band and three arches,
    # the same again at the stern (the bow side is on photos; the stern side copies it)
    for sx, xf in ((-1, -11.4), (1, 17.1)):
        w = [(-5.8, 10.55), (5.8, 10.55), (5.8, 11.6), (3.4, 13.7), (3.4, 15.7), (0, 18.75), (-3.4, 15.7), (-3.4, 13.7), (-5.8, 11.6)]
        P, U = [], []
        for t in ear(w):
            for i in t:
                P.append((xf, w[i][0], w[i][1]))
                U.append(pic("white", (w[i][0] + 6) / 12, (19 - w[i][1]) / 9))
        K.add(H, P, U, HARD, (sx, 0, 0))
        box(H, *sorted((xf, xf + sx * .16)), -5.9, 5.9, 9.74, 10.58, "carve", 12.0, faces=("x" if sx < 0 else "X") + "yYzZ")
        for a, b, i in ((-5.2, -1.9, 1), (-1.9, 1.9, 2), (1.9, 5.2, 5)):
            bays(H, (xf, a), (xf, b), 4.36, 9.76, 1, (sx, 0), i)
        for y in (-5.2, -1.9, 1.9, 5.2):
            column(H, xf + sx * .36, y, 4.36, 9.74, .27)
        for y in (-5.2, 5.2):
            K.quad(H, (xf, y, 4.36), (xf - sx * 8.2, y, 4.36), (xf - sx * 8.2, y, 10.6), (xf, y, 10.6), [(0, sv("arcade", 1)), (2 / 6, sv("arcade", 1)), (2 / 6, sv("arcade", 0)), (0, sv("arcade", 0))], (0, np.sign(y), 0))
        # windows stand a little proud, in gold frames
        x_ = xf + sx * .10
        K.quad(H, (x_, -1.95, 11.15), (x_, 1.95, 11.15), (x_, 1.95, 13.35), (x_, -1.95, 13.35), [pic("glass", 0, 1), pic("glass", 1, 1), pic("glass", 1, 0), pic("glass", 0, 0)], (sx, 0, 0))
        K.add(H, [(x_, -1.55, 15.85), (x_, 1.55, 15.85), (x_, 0, 17.95)], [pic("glass", .15, .9), pic("glass", .85, .9), pic("glass", .5, .15)], HARD, (sx, 0, 0))
        for y0, y1 in ((-2.0, -1.88), (1.88, 2.0)):
            box(H, *sorted((xf, xf + sx * .22)), y0, y1, 11.0, 13.5, "gold", faces=("x" if sx < 0 else "X") + "yY")
        for z0, zz in ((11.0, 11.14), (13.36, 13.5)):
            box(H, *sorted((xf, xf + sx * .22)), -1.88, 1.88, z0, zz, "gold", faces=("x" if sx < 0 else "X") + "zZ")
        for y in (-5.2, 5.2):                        # the wall between the middle house and the hull's hall; a gold corner leaf
            K.quad(H, (xf - sx * .4, y, 4.36), (xf - sx * .4, np.sign(y) * 7.4, 4.36), (xf - sx * .4, np.sign(y) * 7.4, 10.9), (xf - sx * .4, y, 10.9),
                   [(.17, sv("arcade", 1)), (.5 / 6 + .17, sv("arcade", 1)), (.5 / 6 + .17, sv("arcade", 0)), (.17, sv("arcade", 0))], (sx, 0, 0))
            prism(H, [(-.75, 0), (.75, 0), (.1, 1.5)] if y < 0 else [(-.75, 0), (.75, 0), (-.1, 1.5)], [(0, sv("carve", 1)), (.14, sv("carve", 1)), (.07, sv("carve", 0))],
                  (xf + sx * .06, y * .77, 10.95), (0, 1, 0), (0, 0, 1), (sx, 0, 0), .16)
        for sg in (1, -1):                           # white side walls under the upper roof
            white(H, (xf, sg * 3.4, 13.3), (CX + sx * 5.9, sg * 3.4, 13.3), (CX + sx * 5.9, sg * 3.4, 15.75), (xf, sg * 3.4, 15.75), (0, sg, 0))
    # tower shaft: white, a round pier on every corner, lattice windows under the first roof
    T = "Tower"
    for i in range(4):
        ca, sa = [(1, 0), (0, 1), (-1, 0), (0, -1)][i]
        r = lambda d, t, z: (CX + ca * d - sa * t, sa * d + ca * t, z)
        white(T, r(5.95, -5.6, 10.2), r(5.95, 5.6, 10.2), r(5.95, 5.6, 18.9), r(5.95, -5.6, 18.9), (ca, sa, 0))
        K.quad(T, r(5.95, -5.6, 18.9), r(5.95, 5.6, 18.9), r(5.95, 5.6, 20.42), r(5.95, -5.6, 20.42), [(0, sv("grid", 1)), (4 / 12, sv("grid", 1)), (4 / 12, sv("grid", 0)), (0, sv("grid", 0))], (ca, sa, 0))
        column(T, *r(5.72, 5.72, 0)[:2], 10.2, 20.4, .52, 8, pc="white")


# ------------------------------------------------------------------------------------------------------- roofs
def eave(piece, x0, x1, y, sg, zb, h, yw, both, tooth=.60, d=.85, um=9.0, ends=False):
    """a straight eave board along x at offset y (looking to sg), with its soffit back to yw and a row of points."""
    f = lambda q: sv("fascia", q)
    K.quad(piece, (x0, y, zb), (x1, y, zb), (x1, y, zb + h), (x0, y, zb + h), [(x0 / um, f(1)), (x1 / um, f(1)), (x1 / um, f(0)), (x0 / um, f(0))], (0, sg, 0), both)
    K.quad(piece, (x0, y, zb), (x1, y, zb), (x1, yw, zb), (x0, yw, zb), [pic("dark", .1, .1), pic("dark", .9, .1), pic("dark", .9, .9), pic("dark", .1, .9)], (0, 0, -1), both)
    K.quad(piece, (x0, y, zb + h), (x1, y, zb + h), (x1, y - sg * .22, zb + h), (x0, y - sg * .22, zb + h), [(0, sv("gold", .2)), (1, sv("gold", .2)), (1, sv("gold", .5)), (0, sv("gold", .5))], (0, 0, 1), both)
    if tooth:
        teeth(piece, (x0, y - sg * .10, zb + h - .05), (x1, y - sg * .10, zb + h - .05), tooth, d, .14, both)


def eave_y(piece, y0, y1, x, sx, zb, h, xw, both, tooth=.60, d=.85, um=9.0):
    f = lambda q: sv("fascia", q)
    K.quad(piece, (x, y0, zb), (x, y1, zb), (x, y1, zb + h), (x, y0, zb + h), [(y0 / um, f(1)), (y1 / um, f(1)), (y1 / um, f(0)), (y0 / um, f(0))], (sx, 0, 0), both)
    K.quad(piece, (x, y0, zb), (x, y1, zb), (xw, y1, zb), (xw, y0, zb), [pic("dark", .1, .1), pic("dark", .9, .1), pic("dark", .9, .9), pic("dark", .1, .9)], (0, 0, -1), both)
    K.quad(piece, (x, y0, zb + h), (x, y1, zb + h), (x - sx * .22, y1, zb + h), (x - sx * .22, y0, zb + h), [(0, sv("gold", .2)), (1, sv("gold", .2)), (1, sv("gold", .5)), (0, sv("gold", .5))], (0, 0, 1), both)
    if tooth:
        teeth(piece, (x - sx * .10, y0, zb + h - .05), (x - sx * .10, y1, zb + h - .05), tooth, d, .14, both)


def gable_roof(piece, x0, x1, yc, half, zb, zr, yw, both, um=10.0, sides=(1, -1), d=.85):
    """a saddle roof along x: two slightly hollow slopes, eave boards, ridge crest."""
    h = .46
    ze = zb + h - .06
    zm = (ze + zr) / 2 - .16
    n = max(1, int(round((x1 - x0) / 7)))
    for sg in sides:
        prof = [(0, zr, 0), (half * .52, zm, .52), (half - .12, ze, 1)]
        G = [[(x0 + (x1 - x0) * i / n, yc + sg * y, z) for i in range(n + 1)] for y, z, v in prof]
        V = [[((x0 + (x1 - x0) * i / n) / um, sv("roof", .01 + .98 * v)) for i in range(n + 1)] for y, z, v in prof]
        K.grid(piece, G, V, HARD, out=(0, sg * .5, 1), both=both)
        eave(piece, x0, x1, yc + sg * half, sg, zb, h, yc + sg * yw, both, d=d)
    ol = [(half, zb), (half, zb + h), (half - .12, ze), (half * .52, zm), (0, zr)]
    ol = ol + [(-a, z) for a, z in ol[-2::-1]]
    for x, sx in ((x0 + .02, -1), (x1 - .02, 1)):
        if half < 3.6:
            P, U = [], []
            for a, b in zip(ol, ol[1:]):
                P += [(x, yc, zb), (x, yc + a[0], a[1]), (x, yc + b[0], b[1])]
                U += [pic("dark", .5, 1), pic("dark", .5 + a[0] / 8, .5), pic("dark", .5 + b[0] / 8, .5)]
            K.add(piece, P, U, HARD, (sx, 0, 0), both=both)
    for x, w in ((x0, 1.75), (x1, -1.75)):           # the ceiling under the overhang
        if half < 3.6:
            K.quad(piece, (x, yc - yw, zb), (x + w, yc - yw, zb), (x + w, yc + yw, zb), (x, yc + yw, zb), [pic("dark", .5, .5)] * 4, (0, 0, -1), both)
    # ridge: a low gold board with points
    box(piece, x0, x1, yc - .11, yc + .11, zr - .12, zr + .20, "gold", faces="yYZ", both=both)
    teeth(piece, (x0, yc, zr + .16), (x1, yc, zr + .16), .42, d, .14, both)


def crown(piece, x, y, sx, sy, zb, h, L, r, both=False, small=False):
    """the corner of an eave: a flame finial and a carved wing rising to it along both eaves."""
    spike(piece, (x, y, zb), r, h, (sx * .15 * r * 4, sy * .15 * r * 4), both)
    H = h * .56
    for e, n in (((-sx, 0, 0), (0, sy, 0)), ((0, -sy, 0), (sx, 0, 0))):
        if small:
            poly = [(0, 0), (0, H), (L * .45, H * .34), (L, 0)]
            uv = [(.0, sv("carve", 1)), (.0, sv("carve", 0)), (L * .05, sv("carve", .5)), (L * .1, sv("carve", 1))]
        else:
            poly = [(0, 0), (0, H), (L * .16, H * .80), (L * .27, H * 1.02), (L * .36, H * .60), (L * .62, H * .30), (L, 0)]
            uv = [(a / 11, sv("carve", 1 - min(1, b / H) * .96)) for a, b in poly]
        prism(piece, poly, uv, np.array([x, y, zb + .40 * min(1, h / 3)]) - np.array(n) * (r * .4 - .045) + np.array(e) * (r * .2 + .03), e, (0, 0, 1), n, r * .8, both=both)


def dormer(piece, x, yf, sg, ym, hw, zc, zf, zfin, zeave, both=True):
    """a small gable on the long eave: board pair, dark gable field with a gold leaf, two little slopes behind."""
    barge(piece, (x, yf), (1, 0), (0, sg), hw, zc, zf, zfin, both=both)
    y1 = yf - sg * .22
    a = hw * .62
    H = zc - zf
    K.add(piece, [(x - a * 1.12, y1, zeave), (x + a * 1.12, y1, zeave), (x, y1, zc - .22), (x - a * 1.12, y1, zf + .1), (x + a * 1.12, y1, zf + .1), (x + a * 1.12, y1, zeave),
                  (x - a * 1.12, y1, zf + .1), (x + a * 1.12, y1, zeave), (x - a * 1.12, y1, zeave)], [pic("dark", .5, .5)] * 9, HARD, (0, sg, 0), both=both)
    tri = [(-.62, 0), (.62, 0), (0, 1.15)]
    prism(piece, tri, [(0, sv("carve", 1)), (.13, sv("carve", 1)), (.065, sv("carve", 0))], (x, yf - sg * .02, zf + .42), (1, 0, 0), (0, 0, 1), (0, sg, 0), .24, both=both)
    zr = zc - .22
    for s in (1, -1):
        K.quad(piece, (x, y1, zr), (x, ym, zr), (x + s * a * 1.12, ym, zeave), (x + s * a * 1.12, y1, zeave), [(0, sv("roof", 0)), (.4, sv("roof", 0)), (.4, sv("roof", 1)), (0, sv("roof", 1))], (s, 0, .8), both)


def roofs():
    both = True
    R = "Roofs"
    # the wide lower roof, hipped, hollow; eave 8.1 m out
    zb, h = 8.95, .60
    LV = [((-20.3 + .12, 26.35 - .12), 8.1 - .12, zb + h - .06, 1.0), ((-17.9, 23.95), 5.55, 10.68, .5), ((-15.6, 21.6), 2.72, 12.45, 0.0)]
    n = 6
    for sg in (1, -1):
        G = [[(a + (b - a) * i / n, C + sg * y, z) for i in range(n + 1)] for (a, b), y, z, v in LV]
        V = [[((a + (b - a) * i / n) / 10, sv("roof", .01 + .98 * v)) for i in range(n + 1)] for (a, b), y, z, v in LV]
        K.grid(R, G, V, HARD, out=(0, sg * .5, 1), both=both)
        eave(R, -20.3, 26.35, C + sg * 8.1, sg, zb, h, C + sg * 6.3, both, d=.9)
    for e, sx in ((0, -1), (1, 1)):
        G = [[(x[e], C - y + 2 * y * i / 4, z) for i in range(5)] for x, y, z, v in LV]
        V = [[((-y + 2 * y * i / 4) / 10, sv("roof", .01 + .98 * v)) for i in range(5)] for x, y, z, v in LV]
        K.grid(R, G, V, HARD, out=(sx * .5, 0, 1), both=both)
        x = (-20.3, 26.35)[e]
        for a, b in ((-8.1, -3.9), (3.9, 8.1)):
            eave_y(R, C + a, C + b, x, sx, zb, h, x - sx * 1.0, both, d=.9)
        for sg in (1, -1):
            crown(R, x, C + sg * 8.1, sx, sg, zb - .1, 3.4, 3.0, .30, both)
        # end bay: broken gable boards beside the white wall, lower eave in front
        xe = (-22.4, 28.6)[e]
        barge(R, (xe + sx * .45, C), (0, 1), (sx, 0), 6.1, 12.6, 9.15, 0, off=2.55, both=both)
        box(R, *sorted((xe - sx * .02, xe + sx * .62)), C - 3.6, C + 3.6, 9.02, 9.46, "fascia", 9.0, faces=("x" if sx < 0 else "X") + "yYzZ", both=both)
        teeth(R, (xe + sx * .5, C - 3.4, 9.42), (xe + sx * .5, C + 3.4, 9.42), .45, .85, .14, both)
        for sg in (1, -1):                           # little side slopes of the end bay
            K.quad(R, (x - sx * 3.0, C + sg * 3.2, 11.0), (xe + sx * .03, C + sg * 3.2, 11.0), (xe + sx * .03, C + sg * 5.2, 9.5), (x - sx * 3.0, C + sg * 5.2, 9.5),
                   [(0, sv("roof", 0)), (.25, sv("roof", 0)), (.25, sv("roof", 1)), (0, sv("roof", 1))], (0, sg * .5, 1), both)
            K.quad(R, (x + sx * .02, C + sg * 3.2, 9.05), (xe + sx * .03, C + sg * 3.2, 9.05), (xe + sx * .03, C + sg * 5.2, 9.05), (x + sx * .02, C + sg * 5.2, 9.05), [pic("dark", .5, .5)] * 4, (0, 0, -1), both)
            K.add(R, [(xe + sx * .03, C + sg * 3.2, 9.05), (xe + sx * .03, C + sg * 5.2, 9.05), (xe + sx * .03, C + sg * 5.2, 9.5), (xe + sx * .03, C + sg * 3.2, 9.05), (xe + sx * .03, C + sg * 5.2, 9.5), (xe + sx * .03, C + sg * 3.2, 11.0)],
                  [pic("dark", .5, .5)] * 6, HARD, (sx, 0, 0), both=both)
            K.quad(R, (x + sx * .02, C + sg * 5.2, 9.05), (xe + sx * .03, C + sg * 5.2, 9.05), (xe + sx * .03, C + sg * 5.2, 9.5), (x + sx * .02, C + sg * 5.2, 9.5),
                   [(0, sv("fascia", 1)), (.25, sv("fascia", 1)), (.25, sv("fascia", 0)), (0, sv("fascia", 0))], (0, sg, 0), both)
    for x in (14.07, 2.94, -8.33):
        dormer(R, x, C + 8.28, 1, C + 2.8, 2.72, 13.0, 9.05, 14.3, 9.62)
    dormer(R, 23.2, C - 8.28, -1, C - 2.8, 2.5, 12.8, 9.05, 14.1, 9.62)
    for x in (20.8, 8.5, -2.7, -14.5):               # leaf-shaped points half way between the gables
        prism(R, [(-.95, 0), (.95, 0), (.34, .75), (0, 1.5), (-.34, .75)], [(a / 9, sv("carve", 1 - b)) for a, b in ((-.95, 0), (.95, 0), (.34, .5), (0, 1), (-.34, .5))],
              (x, C + 8.12, zb + h - .1), (1, 0, 0), (0, 0, 1), (0, 1, 0), .22, both=both)
    # three steps of saddle roofs over the hull's middle
    for x0, x1, zb_, zr, zc, zf, fin, ends, hw, half, dd in ((-8.0, 13.6, 14.92, 18.25, 18.75, 14.78, 20.55, (-1, 1), 3.95, 3.35, .85), (-16.9, -7.45, 13.50, 17.0, 17.5, 13.36, 19.2, (-1,), 3.95, 3.35, .85),
                                                      (13.05, 22.4, 13.50, 17.0, 17.5, 13.36, 19.2, (1,), 3.95, 3.35, .85), (-24.0, -16.4, 12.50, 14.75, 15.2, 12.3, 16.6, (-1,), 3.75, 3.35, .85),
                                                      (21.95, 29.4, 12.50, 14.75, 15.2, 12.3, 16.6, (1,), 3.75, 3.35, .85)):
        gable_roof(R, x0, x1, C, half, zb_, zr, 2.7, both, d=dd)
        for sx in ends:
            x = x0 if sx < 0 else x1
            barge(R, (x + sx * .12, C), (0, 1), (sx, 0), hw, zc, zf, fin, both=both)
    dormer(R, 2.8, C + 3.52, 1, C, 2.98, 18.35, 14.95, 19.65, 15.45)

    # the middle house: upper saddle roof and low side slopes, front and back alike
    for sx, xf in ((-1, -11.4), (1, 17.1)):
        xa, xb = xf + sx * .55, CX + sx * 5.9
        a, b = min(xa, xb), max(xa, xb)
        gable_roof(R, a, b, 0, 3.95, 15.30, 18.85, 3.3, False)
        barge(R, (xa + sx * .10, 0), (0, 1), (sx, 0), 4.45, 19.2, 15.35, 21.5)
        barge(R, (xa + sx * .06, 0), (0, 1), (sx, 0), 7.75, 15.6, 11.35, 0, off=2.35)
        for sg in (1, -1):                           # the underside of the overhang
            K.quad(R, (xa, sg * 3.9, 15.32), (xf, sg * 3.9, 15.32), (xf, 0, 18.55), (xa, 0, 18.55), [pic("dark", .5, .5)] * 4, (0, -sg, -1))
    xa, xb = -11.95, 17.65
    for sg in (1, -1):
        G = [[(xa + (xb - xa) * i / 4, sg * y, z) for i in range(5)] for y, z in ((3.36, 14.0), (5.4, 12.1), (7.35, 11.0))]
        V = [[((xa + (xb - xa) * i / 4) / 10, sv("roof", v)) for i in range(5)] for v in (.02, .5, .98)]
        K.grid(R, G, V, HARD, out=(0, sg * .5, 1))
        for sx, xe in ((-1, xa), (1, xb)):           # closed ends and underside
            K.add(R, [(xe, sg * 3.36, 14.0), (xe, sg * 5.4, 12.1), (xe, sg * 5.4, 11.5), (xe, sg * 3.36, 14.0), (xe, sg * 5.4, 11.5), (xe, sg * 3.36, 13.4),
                      (xe, sg * 5.4, 12.1), (xe, sg * 7.35, 11.0), (xe, sg * 7.35, 10.6), (xe, sg * 5.4, 12.1), (xe, sg * 7.35, 10.6), (xe, sg * 5.4, 11.5)],
                  [(0, sv("fascia", 0)), (.2, sv("fascia", 0)), (.2, sv("fascia", 1)), (0, sv("fascia", 0)), (.2, sv("fascia", 1)), (0, sv("fascia", 1))] * 2, HARD, (sx, 0, 0))
        K.quad(R, (xa, sg * 7.35, 10.6), (xb, sg * 7.35, 10.6), (xb, sg * 7.35, 11.0), (xa, sg * 7.35, 11.0), [(0, sv("fascia", 1)), (3, sv("fascia", 1)), (3, sv("fascia", 0)), (0, sv("fascia", 0))], (0, sg, 0))
        for (y0, z0), (y1, z1) in (((3.36, 13.4), (5.4, 11.5)), ((5.4, 11.5), (7.35, 10.6))):
            K.quad(R, (xa, sg * y0, z0), (xb, sg * y0, z0), (xb, sg * y1, z1), (xa, sg * y1, z1), [pic("dark", .5, .5)] * 4, (0, -sg * .5, -1))


# ------------------------------------------------------------------------------------------------------- the tower
def ring_box(piece, he, z0, z1, strip, um):
    for i in range(4):
        ca, sa = [(1, 0), (0, 1), (-1, 0), (0, -1)][i]
        r = lambda d, t, z: (CX + ca * d - sa * t, sa * d + ca * t, z)
        L = 2 * he / um
        K.quad(piece, r(he, -he, z0), r(he, he, z0), r(he, he, z1), r(he, -he, z1), [(0, sv(strip, 1)), (L, sv(strip, 1)), (L, sv(strip, 0)), (0, sv(strip, 0))], (ca, sa, 0))


def tier(he, zb, h, hb, zt, hw_body, zfoot, tooth, cr, gab, body=None):
    """one roof of the tower: body from zfoot, eave board at half-width he, hip up to hb at zt."""
    T = "Tower"
    body = body or ("white" if he > 3 else "rosette")
    ring_box(T, he, zb, zb + h, "fascia", 9.0)
    for i in range(4):
        ca, sa = [(1, 0), (0, 1), (-1, 0), (0, -1)][i]
        r = lambda d, t, z: (CX + ca * d - sa * t, sa * d + ca * t, z)
        if hw_body:
            white(T, r(hw_body, -hw_body, zfoot), r(hw_body, hw_body, zfoot), r(hw_body, hw_body, zb + .02), r(hw_body, -hw_body, zb + .02), (ca, sa, 0), name=body)
        w = hw_body or 5.9
        K.quad(T, r(he, -he, zb), r(he, he, zb), r(w - .05, w - .05, zb), r(w - .05, -w + .05, zb), [pic("dark", .1, .1), pic("dark", .9, .1), pic("dark", .9, .9), pic("dark", .1, .9)], (0, 0, -1))
        e = he - .01
        ze = zb + h - .005
        m, zm = (e + hb) / 2, (ze + zt) / 2 - .12 * (he - hb)* .5
        if he > 2.5:
            G = [[r(d, d * t, z) for t in (-1, 0, 1)] for d, z in ((hb, zt), (m, zm), (e, ze))]
            V = [[(d * t / 10 + .5, sv("roof", v)) for t in (-1, 0, 1)] for d, v in ((hb, .02), (m, .4), (e, .8))]
            K.grid(T, G, V, HARD, out=(ca * .5, sa * .5, 1))
        else:
            K.quad(T, r(hb, -hb, zt), r(hb, hb, zt), r(e, e, ze), r(e, -e, ze), [(.45, sv("roof", .1)), (.55, sv("roof", .1)), (.6, sv("roof", .6)), (.4, sv("roof", .6))], (ca * .5, sa * .5, 1))
        if tooth:
            p, q = r(he - .10, -he, zb + h - .04), r(he - .10, he, zb + h - .04)
            teeth(T, p, q, tooth, max(.5, tooth * 1.9), .12)
        hc, L, rr = cr
        x, y, _ = r(he, he, 0)
        sx, sy = (1 if x > CX else -1), (1 if y > 0 else -1)
        crown(T, x, y, sx, sy, zb - .05 * hc, hc, L, rr, small=he < 5)
        if gab:
            hw, H, fin = gab
            barge(T, r(he + .12, 0, 0)[:2], (-sa, ca), (ca, sa), hw, zb + H, zb - .05 * H, zb + fin, th=.30 if he > 3 else .2, small=he < 5)


def tower():
    T = "Tower"
    tier(7.56, 20.42, .62, 3.0, 23.15, 0, 0, .5, (3.0, 2.9, .28), None)
    # cross-shaped little roofs on the first roof: two steps on every side
    for i in range(4):
        ca, sa = [(1, 0), (0, 1), (-1, 0), (0, -1)][i]
        r = lambda d, t, z: (CX + ca * d - sa * t, sa * d + ca * t, z)
        for d0, d1, w, zb, zr, zc, zf, fin, hw in ((4.6, 7.25, 1.95, 22.05, 24.0, 24.35, 20.95, 25.7, 3.65), (2.6, 5.05, 1.75, 23.55, 25.5, 25.85, 23.05, 27.3, 2.7)):
            for s in (1, -1):
                K.quad(T, r(d0 - 2.2, 0, zr), r(d1, 0, zr), r(d1, s * w, zb + .3), r(d0 - 2.2, s * w, zb + .3), [(0, sv("roof", 0)), (.4, sv("roof", 0)), (.4, sv("roof", .8)), (0, sv("roof", .8))], (-sa * s * .7, ca * s * .7, 1))
                K.quad(T, r(d0 - 2.2, s * w, zb), r(d1, s * w, zb), r(d1, s * w, zb + .32), r(d0 - 2.2, s * w, zb + .32), [(0, sv("fascia", 1)), (.4, sv("fascia", 1)), (.4, sv("fascia", 0)), (0, sv("fascia", 0))], (-sa * s, ca * s, 0))
                white(T, r(d0 - 2.2, s * (w - .35), zb - 1.6), r(d1 - .35, s * (w - .35), zb - 1.6), r(d1 - .35, s * (w - .35), zb + .05), r(d0 - 2.2, s * (w - .35), zb + .05), (-sa * s, ca * s, 0))
                K.quad(T, r(d0 - 2.2, s * w, zb), r(d1, s * w, zb), r(d1, s * (w - .4), zb), r(d0 - 2.2, s * (w - .4), zb), [pic("dark", .5, .5)] * 4, (0, 0, -1))
                teeth(T, r(d0 - .6, s * (w - .08), zb + .28), r(d1 - .2, s * (w - .08), zb + .28), .3, .62, .12)
            teeth(T, r(d0 - .4, 0, zr - .05), r(d1 - .3, 0, zr - .05), .42, .62, .14)
            x_ = d1 - .12
            K.add(T, [r(x_, -(w - .35), zb - 1.6), r(x_, w - .35, zb - 1.6), r(x_, w - .35, zb + .3), r(x_, -(w - .35), zb - 1.6), r(x_, w - .35, zb + .3), r(x_, -(w - .35), zb + .3), r(x_, -(w - .35), zb + .3), r(x_, w - .35, zb + .3), r(x_, 0, zr - .15)],
                  [pic("white", 0, 1), pic("white", 1, 1), pic("white", 1, .5), pic("white", 0, 1), pic("white", 1, .5), pic("white", 0, .5), pic("white", 0, .5), pic("white", 1, .5), pic("white", .5, .1)], HARD, (ca, sa, 0))
            barge(T, r(d1 + .05, 0, 0)[:2], (-sa, ca), (ca, sa), hw, zc, zf, fin, th=.3, dents=4 if hw > 3 else 0, small=hw < 3)
    # seven more roofs, each smaller (front photo)
    TI = [(3.88, 25.92, .42, 1.95, 27.05, 2.62, 22.6, .32, (1.85, 1.5, .17), (1.75, 1.5, 2.2)),
          (2.66, 27.84, .34, 1.45, 28.62, 1.88, 26.7, .26, (1.45, 1.0, .13), (1.25, 1.15, 1.7)),
          (1.95, 29.28, .30, 1.10, 29.95, 1.36, 28.4, .22, (1.2, .8, .11), (.92, .95, 1.4)),
          (1.42, 30.58, .26, .85, 31.10, .98, 29.7, .0, (1.0, .6, .09), (.7, .8, 1.15)),
          (1.13, 31.75, .24, .68, 32.18, .76, 30.9, .0, (.85, .5, .08), (.56, .7, 1.0)),
          (.86, 32.75, .22, .50, 33.12, .56, 32.0, .0, (.75, .4, .07), (.44, .6, .85)),
          (.63, 33.72, .20, .36, 34.05, .40, 33.0, .0, (.65, .3, .06), None)]
    for t in TI:
        tier(*t)
    # crown: stepped gold foot, spindle, the hti umbrella, the needle
    def lathe(prof, n, strip, sm=SOFT, picn=None):
        G = [[(CX + r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n), z) for k in range(n + 1)] for r, z in prof]
        V = [[(pic(picn, k / n, i / (len(prof) - 1)) if picn else (k / n * .3, sv(strip, .1 + .8 * i / (len(prof) - 1)))) for k in range(n + 1)] for i in range(len(prof))]
        K.grid(T, G, V, sm, vol=True)
    lathe([(0, 33.9), (.36, 33.9), (.34, 34.5), (.62, 34.62), (.50, 34.95), (.34, 35.02), (.50, 35.15), (.34, 35.5), (.30, 36.2), (.17, 37.35), (0, 37.36)], 8, "gold")
    lathe([(0, 37.18), (.50, 37.30), (.50, 37.52), (.42, 37.62), (.44, 37.95), (.30, 38.35), (.17, 38.85), (.05, 39.5), (0, 39.5)], 8, "gold")
    lathe([(0, 39.4), (.05, 39.42), (.045, 41.0), (0, 41.55)], 4, "gold", HARD, "silver")


# ------------------------------------------------------------------------------------------------------- rails, stern finials, bridge
def rail(p, q, n, both=False, z=Z0, z2=None, post=True, i0=0, h=1.35):
    """n panels between two points, a post with a bud at each joint."""
    D = "Details"
    p, q = np.asarray(p, float), np.asarray(q, float)
    z2 = z if z2 is None else z2
    e = (q - p) / np.linalg.norm(q - p)
    nn = np.array([-e[1], e[0]])
    for i in range(n + 1):
        c = p + (q - p) * i / n
        zz = z + (z2 - z) * i / n
        if post is True or (post == "in" and 0 < i < n):
            _post(c[0], c[1], both, zz, h)
        if i == n:
            break
        d = p + (q - p) * (i + 1) / n
        zd = z + (z2 - z) * (i + 1) / n
        a, b = c + e * .12, d - e * .12
        w = nn * .075
        k = (i + i0) % 4 / 4
        for s in (1, -1):
            K.quad(D, (*(a + w * s), zz + .10), (*(b + w * s), zd + .10), (*(b + w * s), zd + h), (*(a + w * s), zz + h), [(k, sv("rail", 1)), (k + .25, sv("rail", 1)), (k + .25, sv("rail", 0)), (k, sv("rail", 0))], (*(nn * s), 0), both)
        K.quad(D, (*(a + w), zz + h), (*(b + w), zd + h), (*(b - w), zd + h), (*(a - w), zz + h), [(0, sv("gold", .2)), (.3, sv("gold", .2)), (.3, sv("gold", .4)), (0, sv("gold", .4))], (0, 0, 1), both)


BR0, BR1, BR2, BRW, BRZ = 21.5, 56.0, 64.6, 1.95, 2.75     # bridge: start, end of the level part, foot of the ramp, half-width, foot height


def details():
    D = "Details"
    both = True
    P = [32.15, 28.36, 24.60, 20.83, 17.11, 15.97, 12.21, 8.48, 4.71, .96, -2.81, -6.59, -10.37, -11.47, -15.2, -19.05, -22.83, -25.7]
    for i, (a, b) in enumerate(zip(P, P[1:])):
        rail((a, C + 8.2), (b, C + 8.2), 1, both, post=False, i0=i)
    for x in P:
        _post(x, C + 8.2, both)
    # lake front of the middle deck, the inner edges at the bow and at the stern
    rail((-14.2, -4.9), (-14.2, 4.9), 3, False, z=4.36, post=True)
    rail((-15.0, C - 8.2), (-24.6, C - 8.2), 3, both, post=True, i0=1)
    rail((21.9, C - 8.2), (32.15, C - 8.2), 3, both, post=True, i0=2)
    rail((21.25, 2.3), (21.25, 4.9), 1, both, z=4.36, post=True)
    # three silver htis on each stern
    for y in (-2.1, 0, 2.1):
        for r0, h0, h1 in ((.34, 19.30, 20.35), (.20, 20.25, 21.0), (.075, 20.9, 21.95 if y == 0 else 21.75)):
            G = [[(45.35 + r0 * f * math.cos(2 * math.pi * k / 6), C + y + r0 * f * math.sin(2 * math.pi * k / 6), h0 + (h1 - h0) * q) for k in range(7)] for f, q in ((1, 0), (.62, .35), (.05, 1))]
            K.grid(D, G, [[pic("silver", k / 6, q) for k in range(7)] for q in (.9, .5, .1)], SOFT, vol=False, out=None, both=False)
            P_, U_, s_ = K.t[D].pop()
            nr = np.cross(P_[:, 1] - P_[:, 0], P_[:, 2] - P_[:, 0])
            f = np.einsum("ij,ij->i", nr[:, :2], P_.mean(1)[:, :2] - np.array([45.35, C + y])) < 0
            P_[f], U_[f] = P_[f][:, ::-1], U_[f][:, ::-1]
            K.add(D, P_, U_, SOFT, both=both)
    # the open bridge to the shore: deck, red side beams, rails, piles, small roofed lamp stands
    w = BRW
    n = 6
    S = [(BR0 + (BR1 - BR0) * i / n, Z0 - .02) for i in range(n + 1)] + [(BR2, BRZ)]
    for (xa, za), (xb, zb) in zip(S, S[1:]):
        K.quad(D, (xa, -w, za), (xb, -w, zb), (xb, w, zb), (xa, w, za), [pic("deck", 0, 0), pic("deck", 0, 1), pic("deck", 1, 1), pic("deck", 1, 0)], (0, 0, 1))
        K.quad(D, (xa, -w, za - .75), (xb, -w, zb - .75), (xb, w, zb - .75), (xa, w, za - .75), [pic("dark", .5, .5)] * 4, (0, 0, -1))
        for sg in (1, -1):
            K.quad(D, (xa, sg * w, za - .75), (xb, sg * w, zb - .75), (xb, sg * w, zb), (xa, sg * w, za), [(xa / 18, sv("red", 1)), (xb / 18, sv("red", 1)), (xb / 18, sv("red", 0)), (xa / 18, sv("red", 0))], (0, sg, 0))
    K.quad(D, (BR2, -w, BRZ - .75), (BR2, w, BRZ - .75), (BR2, w, BRZ), (BR2, -w, BRZ), [(0, sv("red", 1)), (.2, sv("red", 1)), (.2, sv("red", 0)), (0, sv("red", 0))], (1, 0, 0))
    for sg in (1, -1):
        rail((BR0 + .3, sg * (w - .16)), (BR1, sg * (w - .16)), 8, False, z=Z0 - .02, h=1.05)
        rail((BR1, sg * (w - .16)), (BR2 - .3, sg * (w - .16)), 2, False, z=Z0 - .02, z2=BRZ + .06, h=1.05, post="in", i0=1)
        _post(BR2 - .3, sg * (w - .16), False, BRZ + .06, 1.05)
        for x in (26.5, 34.0, 41.5, 49.0):
            column(D, x, sg * 1.45, -3.0, Z0 - .72, .24, 6, pc="white")
        for x in (30.4, 39.0, 47.6):
            y = sg * (w + .55)
            for a in (-.42, .42):
                for b in (-.42, .42):
                    box(D, x + a - .05, x + a + .05, y + b - .05, y + b + .05, Z0 - .6, Z0 + 1.95, "gold", faces="xXyY")
            box(D, x - .55, x + .55, y - .55, y + .55, Z0 - .75, Z0 - .55, "red", faces="xXyYzZ")
            e, t = .78, (x, y, Z0 + 3.0)
            q = [(x + a * e, y + b * e, Z0 + 1.95) for a, b in ((1, 1), (-1, 1), (-1, -1), (1, -1))]
            K.add(D, [p for k in range(4) for p in (q[k], q[(k + 1) % 4], t)] + [q[2], q[1], q[0], q[3], q[2], q[0]], [(.1, sv("roof", 1)), (.25, sv("roof", 1)), (.17, sv("roof", 0))] * 4 + [pic("dark", .5, .5)] * 6, HARD, vol=True)


def _post(x, y, both, z=Z0, h=1.35):
    r = .13
    G = [[(x + r * f * a, y + r * f * b, z + dz) for a, b in ((1, 1), (-1, 1), (-1, -1), (1, -1), (1, 1))] for f, dz in ((1, -.05), (1, h + .16), (1.35, h + .30))]
    V = [[(k * .03, sv("gold", v)) for k in range(5)] for v in (.9, .5, .3)]
    P, U = grid_tris(G, V)
    for k in range(4):
        P += [G[2][k], G[2][k + 1], (x, y, z + h + .72)]
        U += [V[2][k], V[2][k + 1], (.05, sv("gold", .1))]
    P = np.array(P).reshape(-1, 3, 3)
    U = np.array(U).reshape(-1, 3, 2)
    nr = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
    f = np.einsum("ij,ij->i", nr[:, :2], P.mean(1)[:, :2] - np.array([x, y])) < 0
    P[f], U[f] = P[f][:, ::-1], U[f][:, ::-1]
    K.add("Details", P, U, HARD, both=both)


# ------------------------------------------------------------------------------------------------------- build, shadows, files
def corner_normals(P, sm):
    """per corner: the mean of the faces that meet there and turn less than the smoothing angle."""
    n = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
    a = np.linalg.norm(n, axis=1, keepdims=True)
    fn = n / a
    N = np.repeat(fn[:, None], 3, 1)
    if sm.max() <= HARD:
        return N
    key = np.round(P.reshape(-1, 3) * 2000).astype(np.int64)
    _, inv = np.unique(key, axis=0, return_inverse=True)
    inv = inv.ravel()
    order = np.argsort(inv, kind="stable")
    st = np.searchsorted(inv[order], np.arange(inv.max() + 2))
    for g in range(inv.max() + 1):
        c = order[st[g]:st[g + 1]]
        f = c // 3
        if len(c) < 2 or sm[f].max() <= HARD:
            continue
        F = fn[f]
        D = F @ F.T
        W = (D > np.cos(np.radians(np.minimum(sm[f][:, None], sm[f][None]))))
        M = (W * a[f].T) @ F
        M /= np.linalg.norm(M, axis=1, keepdims=True) + 1e-12
        N[f, c % 3] = M
    return N


def build():
    bird()
    hull()
    halls()
    roofs()
    tower()
    details()
    out = {}
    for p in PIECES:
        P = np.concatenate([t[0] for t in K.t[p]])
        U = np.concatenate([t[1] for t in K.t[p]])
        sm = np.concatenate([np.full(len(t[0]), t[2]) for t in K.t[p]])
        ar = np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1)
        ok = ar > 2e-6
        P, U, sm = P[ok], U[ok], sm[ok]
        out[p] = (P, U, corner_normals(P, sm))
    os.makedirs(WORK, exist_ok=True)
    np.savez(os.path.join(WORK, "raw.npz"), **{p + k: v for p, t in out.items() for k, v in zip(("_P", "_U", "_N"), t)})
    tot = 0
    for p, t in out.items():
        print("%-8s %6d triangles" % (p, len(t[0])))
        tot += len(t[0])
    print("total    %6d" % tot)
    return out



# ------------------------------------------------------------------------------------------------------- inside Blender (background)
def b_load():
    d = np.load(os.path.join(WORK, "raw.npz"))
    return {p: (d[p + "_P"], d[p + "_U"], d[p + "_N"]) for p in PIECES}


def b_ao(rays=48, far=7.0):
    """soft shadow of every corner: rays over the half sphere, near hits count more. Water sends light back up."""
    from mathutils import Vector
    from mathutils.bvhtree import BVHTree
    D = b_load()
    A = np.concatenate([D[p][0] for p in PIECES])
    bvh = BVHTree.FromPolygons([tuple(v) for v in A.reshape(-1, 3)], [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(len(A))])
    k = np.arange(rays) + .5
    ph = math.pi * (1 + 5 ** .5) * k
    ct = np.sqrt(1 - k / rays)                      # cosine weighted
    st = np.sqrt(k / rays)
    L = np.stack([st * np.cos(ph), st * np.sin(ph), ct], 1)
    out, memo = {}, {}
    for p in PIECES:
        P, _, N = D[p]
        c = P.mean(1, keepdims=True)
        Q = P + (c - P) * np.minimum(.18, .22 / (np.linalg.norm(P - c, axis=2, keepdims=True) + 1e-9))
        fn = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
        fn /= np.linalg.norm(fn, axis=1, keepdims=True)
        S = np.zeros(P.shape[:2])
        for i in range(len(P)):
            for j in range(3):
                n = N[i, j]
                key = (*np.round(Q[i, j], 2), *np.round(n, 1))
                if key in memo:
                    S[i, j] = memo[key]
                    continue
                t = np.array([0, 0, 1.0]) if abs(n[2]) < .9 else np.array([1.0, 0, 0])
                a = np.cross(n, t)
                a /= np.linalg.norm(a)
                b = np.cross(n, a)
                o = Vector(Q[i, j] + fn[i] * .02)
                s = 0.0
                for d in (L[:, :1] * a + L[:, 1:2] * b + L[:, 2:] * n):
                    h = bvh.ray_cast(o, Vector(d), far)
                    w = 1.0 if d[2] > -.05 else .72
                    s += w if h[0] is None else w * min(1, h[3] / far) ** .8 * .85
                S[i, j] = memo[key] = s / rays
        out[p] = S
    np.savez(os.path.join(WORK, "ao.npz"), **out)


def b_open(n=260, rays=1500):
    """looks from many places outside (lake, shore, deck, air) and lists where the back of a face is the first thing seen."""
    from mathutils import Vector
    from mathutils.bvhtree import BVHTree
    D = b_load()
    A = np.concatenate([D[p][0] for p in PIECES])
    own = np.concatenate([np.full(len(D[p][0]), i) for i, p in enumerate(PIECES)])
    fn = np.cross(A[:, 1] - A[:, 0], A[:, 2] - A[:, 0])
    ar = np.linalg.norm(fn, axis=1)
    bvh = BVHTree.FromPolygons([tuple(v) for v in A.reshape(-1, 3)], [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(len(A))])
    rng = np.random.default_rng(3)
    eyes = []
    for i in range(n):
        a = 2 * math.pi * i / n * 7.1
        d = (62, 80, 120, 170)[i % 4]
        eyes.append((3 + d * math.cos(a), d * .8 * math.sin(a), (1.5, 5, 9, 16, 40, 80)[i % 6]))
    eyes += [(x, s * (C + 7.6), 6.2) for x in (-18, -8, 4, 16, 28) for s in (1, -1)] + [(-13.2, y, 6.1) for y in (-4, 0, 4)] + [(x, 0, 6.2) for x in (19.5, 24, 34, 48)]
    from collections import Counter
    hit, bad, seen = 0, Counter(), {}
    T = A[rng.integers(0, len(A), (len(eyes), rays))].mean(2)
    for e, tt in zip(eyes, T):
        o = Vector(e)
        for t in tt:
            h = bvh.ray_cast(o, Vector(t) - o)
            if h[0] is None or h[0][2] < 0:
                continue
            hit += 1
            if (Vector(t) - o).dot(Vector(fn[h[2]])) > 0:
                c = A[h[2]].mean(0)
                bad[(PIECES[own[h[2]]], *np.round(c, 1).tolist())] += 1
                seen.setdefault((PIECES[own[h[2]]], *np.round(c, 1).tolist()), []).append((np.round(e, 2).tolist(), np.round(h[0], 3).tolist()))
    print("OPEN: %d of %d looks meet a back face (%.3f %%)" % (sum(bad.values()), hit, 100 * sum(bad.values()) / hit))
    for k, v in bad.most_common(45):
        print("OPEN", v, k, "from", seen[k][0])


def b_scene(day=True):
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True)
    D = b_load()
    ao = np.load(os.path.join(WORK, "ao.npz")) if os.path.exists(os.path.join(WORK, "ao.npz")) else None
    mat = bpy.data.materials.new("k")
    mat.use_nodes = True
    nt = mat.node_tree
    bs = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    def img(f, data):
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(os.path.join(OUT, f))
        if data:
            t.image.colorspace_settings.name = "Non-Color"
        return t
    c, m, r, g = img("karaweik_atlas.png", 0), img("karaweik_metal.png", 1), img("karaweik_rough.png", 1), img("karaweik_glow.png", 1)
    vc = nt.nodes.new("ShaderNodeVertexColor")
    vc.layer_name = "ao"
    mx = nt.nodes.new("ShaderNodeMixRGB")
    mx.blend_type = "MULTIPLY"
    mx.inputs[0].default_value = 1
    nt.links.new(c.outputs[0], mx.inputs[1])
    nt.links.new(vc.outputs[0], mx.inputs[2])
    nt.links.new(mx.outputs[0], bs.inputs["Base Color"])
    nt.links.new(m.outputs[0], bs.inputs["Metallic"])
    nt.links.new(r.outputs[0], bs.inputs["Roughness"])
    mat.use_backface_culling = True
    if not day:
        em = nt.nodes.new("ShaderNodeMixRGB")
        em.blend_type = "MULTIPLY"
        em.inputs[0].default_value = 1
        nt.links.new(mx.outputs[0], em.inputs[1])
        nt.links.new(g.outputs[0], em.inputs[2])
        nt.links.new(em.outputs[0], bs.inputs["Emission"])
        bs.inputs["Emission Strength"].default_value = 1.1
    # back faces shown in hot pink, so an inside-out face cannot hide in a preview
    geo, mixs, pink = nt.nodes.new("ShaderNodeNewGeometry"), nt.nodes.new("ShaderNodeMixShader"), nt.nodes.new("ShaderNodeEmission")
    pink.inputs[0].default_value = (1, 0, .6, 1)
    outn = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
    nt.links.new(geo.outputs["Backfacing"], mixs.inputs[0])
    nt.links.new(bs.outputs[0], mixs.inputs[1])
    nt.links.new(pink.outputs[0], mixs.inputs[2])
    if PINK:
        nt.links.new(mixs.outputs[0], outn.inputs[0])
    else:                                            # like the game: a back face is not drawn
        tr = nt.nodes.new("ShaderNodeBsdfTransparent")
        nt.links.new(tr.outputs[0], mixs.inputs[2])
        nt.links.new(mixs.outputs[0], outn.inputs[0])
    for p in PIECES:
        P, U, N = D[p]
        n = len(P)
        me = bpy.data.meshes.new(p)
        me.from_pydata(P.reshape(-1, 3).tolist(), [], [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(n)])
        uv = me.uv_layers.new(name="uv")
        UU = U.reshape(-1, 2).copy()
        UU[:, 1] = 1 - UU[:, 1]
        uv.data.foreach_set("uv", UU.ravel())
        ca = me.color_attributes.new("ao", "FLOAT_COLOR", "CORNER")
        s = shade(ao[p]) if ao is not None else np.ones((n, 3))
        ca.data.foreach_set("color", np.repeat(np.append(s.reshape(-1, 1), np.ones((3 * n, 0)), 1), 4, 1).ravel() ** 2.2)
        me.use_auto_smooth = True
        me.normals_split_custom_set(N.reshape(-1, 3).tolist())
        me.materials.append(mat)
        ob = bpy.data.objects.new(p, me)
        bpy.context.scene.collection.objects.link(ob)
    # water
    me = bpy.data.meshes.new("water")
    me.from_pydata([(-900, -900, 0), (900, -900, 0), (900, 900, 0), (-900, 900, 0)], [], [(0, 1, 2, 3)])
    wm = bpy.data.materials.new("w")
    wm.use_nodes = True
    b2 = next(n for n in wm.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b2.inputs["Base Color"].default_value = (.05, .08, .07, 1)
    b2.inputs["Roughness"].default_value = .22
    me.materials.append(wm)
    bpy.context.scene.collection.objects.link(bpy.data.objects.new("water", me))
    w = bpy.data.worlds.new("w")
    bpy.context.scene.world = w
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    if day:
        tc, sep, ramp = w.node_tree.nodes.new("ShaderNodeTexCoord"), w.node_tree.nodes.new("ShaderNodeSeparateXYZ"), w.node_tree.nodes.new("ShaderNodeValToRGB")
        w.node_tree.links.new(tc.outputs["Generated"], sep.inputs[0])
        w.node_tree.links.new(sep.outputs[2], ramp.inputs[0])
        w.node_tree.links.new(ramp.outputs[0], bg.inputs[0])
        ramp.color_ramp.elements[0].color = (.72, .80, .88, 1)
        ramp.color_ramp.elements[1].color = (.16, .34, .66, 1)
        bg.inputs[1].default_value = .8
        su = bpy.data.lights.new("sun", "SUN")
        su.energy, su.angle, su.color = 3.6, .02, (1, .95, .86)
        so = bpy.data.objects.new("sun", su)
        so.rotation_euler = (math.radians(50), 0, math.radians(-125))
        bpy.context.scene.collection.objects.link(so)
    else:
        bg.inputs[0].default_value = (.010, .014, .030, 1)
        bg.inputs[1].default_value = 1
        for x, y in ((-60, 0), (-20, 55), (30, 55), (-20, -55), (30, -55), (75, 0)):
            l = bpy.data.lights.new("f", "POINT")
            l.energy, l.color, l.shadow_soft_size = 17000, (1, .77, .47), 3
            o = bpy.data.objects.new("f", l)
            o.location = (x, y, 3)
            bpy.context.scene.collection.objects.link(o)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 40
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 4
    sc.view_settings.view_transform = "Standard"
    sc.render.image_settings.file_format = "JPEG"
    sc.render.image_settings.quality = 90
    return bpy


SHOTS = {  # name: (eye, target, field of view, w, h)
    "front": ((-150, 0, 6), (0, 0, 17.5), 26, 1100, 1000), "back": ((165, 12, 9), (0, 0, 17.5), 24, 1100, 1000),
    "side": ((3, 175, 7), (3, 0, 17.5), 30, 1500, 800), "34": ((-105, 78, 9), (-2, 0, 15), 38, 1400, 900),
    "bird_head": ((-55, 27, 9.5), (-34.2, 13.6, 11.5), 33, 1100, 1100), "bird_front": ((-62, 13.6, 7), (-34, 13.6, 9.6), 36, 1000, 1100),
    "back34": ((110, 85, 16), (8, 0, 14), 38, 1400, 900), "top": ((3, 0, 190), (3, .01, 0), 30, 1400, 900), "roofs": ((-45, 60, 34), (2, 2, 17), 38, 1400, 900),
    "deck": ((-24, 27, 6.3), (10, 15.5, 7.6), 65, 1200, 900), "bridge": ((78, 16, 12), (30, 0, 8), 45, 1300, 850), "tower": ((-38, 22, 30), (2.85, 0, 28), 38, 900, 1200),
    "o_side": ((5, 300, 20), (5, 0, 20), 96, 1920, 960), "o_front": ((-300, 0, 20), (0, 0, 20), 56, 1120, 960),
    "night": ((-105, 78, 6), (-2, 0, 15), 38, 1400, 900)}


def b_shots(names, folder, scale=1.0, cams=None):
    bpy = b_scene(True)
    from mathutils import Vector, Matrix
    sc = bpy.context.scene
    cam = bpy.data.cameras.new("c")
    co = bpy.data.objects.new("c", cam)
    sc.collection.objects.link(co)
    sc.camera = co
    cam.clip_end = 2000
    night = False
    for n in names:
        if n == "night" and not night:
            bpy = b_scene(False)
            sc = bpy.context.scene
            cam = bpy.data.cameras.new("c")
            co = bpy.data.objects.new("c", cam)
            sc.collection.objects.link(co)
            sc.camera = co
            cam.clip_end = 2000
            night = True
        if cams and n in cams:                      # the solved camera of a photo: s, t (south +), z, yaw, pitch, log f, roll; w, h
            s, t, z, yaw, pit, lf, roll, w, h = cams[n]
            f = np.array([math.cos(pit) * math.cos(yaw), math.cos(pit) * math.sin(yaw), math.sin(pit)])
            f = np.array([f[0], -f[1], f[2]])
            r = np.cross(f, [0, 0, 1.0])
            r /= np.linalg.norm(r)
            u = np.cross(r, f)
            r2, u2 = r * math.cos(roll) + u * math.sin(roll), u * math.cos(roll) - r * math.sin(roll)
            M = Matrix(((r2[0], u2[0], -f[0], s), (r2[1], u2[1], -f[1], -t), (r2[2], u2[2], -f[2], z), (0, 0, 0, 1)))
            co.matrix_world = M
            cam.sensor_fit = "HORIZONTAL"
            cam.angle = 2 * math.atan(w / 2 / math.exp(lf))
            sc.render.resolution_x, sc.render.resolution_y = int(w), int(h)
        else:
            e, t, fov, w, h = SHOTS[n]
            if n.startswith("o_"):
                cam.type, cam.ortho_scale = "ORTHO", fov
            else:
                cam.type = "PERSP"
            co.location = e
            co.rotation_euler = (Vector(t) - Vector(e)).to_track_quat("-Z", "Y").to_euler()
            cam.sensor_fit = "HORIZONTAL"
            if cam.type == "PERSP":
                cam.angle = math.radians(fov)
            sc.render.resolution_x, sc.render.resolution_y = w, h
        sc.render.resolution_percentage = int(100 * scale)
        sc.render.filepath = os.path.join(folder, "prev_%s.jpg" % n)
        bpy.ops.render.render(write_still=True)


def shade(a):
    """corner colour from the open-sky share: never darker than .5, no hard lines."""
    return .56 + .44 * np.clip((a - .12) / .70, 0, 1) ** .85


# points read off the photos (metres): name, along / sideways, height; "side" = along the hull, "front" = across
SEEN = dict(side=[("beak tip", -38.7, 13.4), ("ball", -38.2, 11.2), ("crest", -30.8, 17.0), ("breast", -38.96, 4.2), ("wing lip", -34.2, 2.2), ("wing top", -31.8, 6.6),
                  ("lowest quill tip", -1.55, .4), ("top quill tip", -18.65, 3.8), ("deck", 0, 4.4), ("rail post", 32.1, 6.35), ("eave", 26.35, 9.75), ("lake gable", 2.94, 14.25),
                  ("middle ridge", 13.6, 18.3), ("tower eave", 10.4, 20.4), ("2nd roof", 6.7, 25.95), ("spire foot", 2.85, 34.7), ("needle tip", 2.85, 41.5),
                  ("stern tip", 46.1, 19.4), ("silver finial", 45.35, 21.9), ("stern bend", 38.2, 5.1)],
            front=[("hull side", 22.2, 3.4), ("wing", 23.0, .4), ("low eave", 21.7, 9.05), ("ball", 13.6, 11.2), ("crest", 13.6, 17.0), ("front gable", 0, 21.5), ("gable horn", 4.45, 18.9),
                   ("lower horn", 7.75, 15.6), ("window", 2.0, 13.3), ("gold band", 5.8, 9.74), ("tower eave", 7.56, 20.4), ("needle tip", 0, 41.5), ("arch", 0, 3.1)])


def sheet(folder):
    """karaweik_sheet.jpg: the photo measurements (rings) laid over straight-on pictures of the model."""
    from PIL import Image, ImageDraw, ImageFont
    f = lambda n: ImageFont.truetype("arial.ttf", n)
    W, H = 3120, 1120
    im = Image.new("RGB", (W, H), (244, 242, 236))
    d = ImageDraw.Draw(im)
    for name, x0, cen, wide in (("side", 30, 5, 96), ("front", 1980, 0, 56)):
        a = Image.open(os.path.join(folder, "prev_o_%s.jpg" % name)).convert("RGB")
        k = a.width / wide
        im.paste(a, (x0, 90))
        px = (lambda u, z: (x0 + a.width / 2 - (u - cen) * k, 90 + a.height / 2 - (z - 20) * k))
        for n, u, z in SEEN[name]:
            x, y = px(u if name == "side" else -u, z)
            d.ellipse((x - 6, y - 6, x + 6, y + 6), outline=(220, 0, 60), width=3)
            d.text((x + 9, y - 20), "%s %.1f" % (n, z), fill=(20, 20, 30), font=f(17), stroke_width=2, stroke_fill=(255, 255, 255))
        g = px(cen + wide / 2 - 3, -3)
        d.line((g[0], g[1], g[0] + 10 * k, g[1]), fill=(0, 0, 0), width=5)
        d.text((g[0], g[1] + 6), "10 m = 30 studs", fill=(0, 0, 0), font=f(22))
    d.text((30, 20), "Karaweik, measured sheet: rings = points read off dated photos (heights in m above the water), picture = the model, straight on", fill=(20, 20, 20), font=f(34))
    im.save(os.path.join(OUT, "karaweik_sheet.jpg"), quality=88)


def verify():
    """reads the finished GLB back and compares it with the build."""
    import struct
    raw = open(os.path.join(OUT, "karaweik.glb"), "rb").read()
    n = struct.unpack("<I", raw[12:16])[0]
    js, buf = json.loads(raw[20:20 + n]), raw[28 + n:]
    D, worst = b_load(), 0
    def acc(i):
        a = js["accessors"][i]
        v = js["bufferViews"][a["bufferView"]]
        ty, c = {5126: ("<f4", 4), 5121: ("u1", 1), 5123: ("<u2", 2), 5125: ("<u4", 4)}[a["componentType"]]
        m = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
        return np.frombuffer(buf, ty, a["count"] * m, v["byteOffset"]).reshape(-1, m)
    for nd in js["nodes"]:
        if "mesh" not in nd:
            continue
        pr = js["meshes"][nd["mesh"]]["primitives"][0]
        P = (acc(pr["attributes"]["POSITION"]) + np.array(nd["translation"])) * [-1, 1, -1]
        idx = acc(pr["indices"]).ravel()
        want = studs(D[nd["name"].split("_")[1]][0]).reshape(-1, 3)
        worst = max(worst, np.abs(P[idx] - want).max())
        nn = np.linalg.norm(acc(pr["attributes"]["NORMAL"]), axis=1)
        assert abs(nn - 1).max() < 1e-3 and (acc(pr["attributes"]["COLOR_0"])[:, 3] == 255).all() and np.isfinite(P).all()
        T = want.reshape(-1, 3, 3)
        g = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
        N = (acc(pr["attributes"]["NORMAL"]) * [-1, 1, -1])[idx].reshape(-1, 3, 3).mean(1)
        assert ((g * N).sum(1) > 0).all(), nd["name"]
    print("VERIFY: file equals the build within %.4f studs, normals follow the faces, corner alpha 255" % worst)


def look_of(uv):
    """which atlas picture a triangle shows."""
    y, x = float(np.mean(uv[:, 1])) * TS, float(np.mean(uv[:, 0])) * TS
    n = next((k for k, (a, h) in V0.items() if a - 2 <= y <= a + h + 2), "?")
    return n if n != "X" else next((k for k, (a, w) in PIC.items() if a - 2 <= x <= a + w + 2), "?")


def studs(P):
    """build frame, metres -> model frame, studs (X = 3y north, Y = 3z up, Z = 3x stern)."""
    return P[..., [1, 2, 0]] * SPM


def flicker():
    sys.path.insert(0, os.path.join(HERE, "city"))
    from flicker_check import check
    D, items, where = b_load(), [], []
    for p in PIECES:
        P, U, _ = D[p]
        for t, u in zip(studs(P), U):
            if t[:, 0].max() < -.5 and p != "Tower":     # the south half mirrors the north half
                continue
            items.append((tuple(map(tuple, t.tolist())), (p, look_of(u))))
    found = {}
    for ang in (0, .013, .031, .5):                  # turned a little, so that no pair hides on a bucket edge of the checker
        ca, sa = math.cos(ang), math.sin(ang)
        M = np.array([[ca, -sa, 0], [sa, ca, 0], [0, 0, 1]]) @ np.array([[1, 0, 0], [0, ca, -sa], [0, sa, ca]])
        it = [(tuple(map(tuple, (np.array(t) @ M.T).tolist())), (k, i)) for i, (t, k) in enumerate(items)]
        bad, tr = check([(t, k) for t, k in it])
        for i, j, g, a in bad:
            (k1, i1), (k2, i2) = tr[i][1], tr[j][1]
            if k1 != k2:
                found[(min(i1, i2), max(i1, i2))] = (g, a)
    bad = [(i, j, g, a) for (i, j), (g, a) in found.items()]
    print("FLICKER: %d pairs of %d triangles" % (len(bad), len(items)))
    from collections import Counter
    c = Counter()
    ex = {}
    for i, j, g, a in bad:
        k = tuple(sorted((items[i][1], items[j][1])))
        c[k] += 1
        if k not in ex or a > ex[k][0]:
            q = np.mean(items[i][0], 0) / SPM
            ex[k] = (a, g, [round(float(v), 1) for v in (q[2], q[0], q[1])])
    for k, v in c.most_common(12):
        print("  ", v, k, "largest %.2f sq studs, gap %.3f at x,y,z m %s" % ex[k])
    return len(bad)


def export():
    """one GLB with six meshes (glb.py rules: positions from the box centre, x and z negated) + the place table."""
    sys.path.insert(0, os.path.join(HERE, "city"))
    from glb import Mesh, write_glb
    import struct
    D = b_load()
    ao = np.load(os.path.join(WORK, "ao.npz"))
    named, table = [], {}
    for p in PIECES:
        P, U, N = D[p]
        assert ao[p].shape == P.shape[:2], "run --geo --ao first"
        S = studs(P).reshape(-1, 3)
        # whole turns in U taken out per triangle, so that the numbers stay small
        U = U - np.floor(U.min(1, keepdims=True) * [1, 0])
        Nn = N[..., [1, 2, 0]].reshape(-1, 3)
        col = np.repeat(np.round(shade(ao[p]).reshape(-1, 1) * 255), 3, 1).astype(int)
        key = np.concatenate([np.round(S * 500), np.round(Nn * 100), np.round(U.reshape(-1, 2) * 4096), col[:, :1]], 1).astype(np.int64)
        _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
        m = Mesh()
        m.P = [tuple(v) for v in S[first].tolist()]
        m.N = [tuple(v) for v in Nn[first].tolist()]
        m.U = [tuple(v) for v in U.reshape(-1, 2)[first].tolist()]
        m.C = [tuple(v) for v in col[first].tolist()]
        m.T = [int(v) for v in inv.ravel()]
        named.append(("Karaweik_" + p, m))
    path = os.path.join(OUT, "karaweik.glb")
    info = write_glb(path, named, generator="karaweik.py")
    # node positions (turned like the points), so that the file stands right in any viewer and the import can be checked
    raw = open(path, "rb").read()
    n = struct.unpack("<I", raw[12:16])[0]
    js = json.loads(raw[20:20 + n])
    for nd in js["nodes"]:
        if "mesh" in nd:
            c = info[nd["name"]]["centre"]
            nd["translation"] = [-c[0], c[1], -c[2]]
        else:
            nd["name"] = "Karaweik"
    js["materials"][0]["name"] = "karaweik"
    b = json.dumps(js, separators=(",", ":")).encode()
    b += b" " * (-len(b) % 4)
    rest = raw[20 + n:]
    with open(path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 20 + len(b) + len(rest)) + struct.pack("<I4s", len(b), b"JSON") + b + rest)
    tot = 0
    for k, v in info.items():
        table[k] = dict(centre=[round(q, 4) for q in v["centre"]], size=[round(q, 4) for q in v["size"]], tris=v["tris"], verts=v["verts"])
        tot += v["tris"]
        print("%-18s %6d triangles %6d corners  centre %s size %s" % (k, v["tris"], v["verts"], table[k]["centre"], table[k]["size"]))
    print("total %d triangles, %.2f MB" % (tot, os.path.getsize(path) / 1e6))
    json.dump(dict(frame="model studs: X north, Y up from the water, Z to the stern (birds look along -Z)", studs_per_metre=SPM, meshes=table, position=place()),
              open(os.path.join(OUT, "karaweik_place.json"), "w"), indent=1)


def place():
    """the model's origin in the game (geo.py numbers) and its heading."""
    lon, lat, A = 96.16795, 16.795223, math.radians(9.92)
    kx, ky = 111320 * math.cos(math.radians(16.82)), 110540
    X, Z = 30000 + (lon - 96.14) * kx * SPM, 30000 - (lat - 16.82) * ky * SPM
    s, t = -.2, -1.1                             # from the middle of the mapped outline to the model's zero, metres
    X, Z = X + SPM * (s * math.cos(A) - t * math.sin(A)), Z + SPM * (s * math.sin(A) + t * math.cos(A))
    return dict(origin=[round(X, 2), 36.0, round(Z, 2)], look=[round(-math.cos(A), 5), 0, round(-math.sin(A), 5)], axis_degrees_south_of_east=9.92, water_y=36.0)


def blender(*args):
    import subprocess
    r = subprocess.run([BLENDER, "-b", "--factory-startup", "--python-exit-code", "3", "--python", os.path.abspath(__file__), "--", *args], capture_output=True, text=True, errors="replace")
    if r.returncode:
        print(r.stdout[-1500:], r.stderr[-3000:])
        raise SystemExit("Blender failed")
    return "\n".join(l for l in r.stdout.splitlines() if l.startswith("OPEN"))


if __name__ == "__main__" and "--" in sys.argv and "blender" in os.path.basename(sys.argv[0]).lower():
    a = sys.argv[sys.argv.index("--") + 1:]
    if a[0] == "ao":
        b_ao()
    elif a[0] == "open":
        b_open()
    else:
        b_shots(a[3].split(","), a[1], float(a[2]), json.load(open(a[4])) if len(a) > 4 and a[4] != "pink" else None)
elif __name__ == "__main__" and "--atlas" in sys.argv:
    make_atlas()
elif __name__ == "__main__" and "--geo" in sys.argv:
    build()
    if "--ao" in sys.argv:
        blender("ao")
elif __name__ == "__main__" and "--shots" in sys.argv:
    j = sys.argv.index("--shots")
    for names in sys.argv[j + 1:] or ["front,back,side,34", "bird_head,bird_front,back34", "roofs,night"]:      # under a minute each
        blender("shots", OUT, "1", names)
    blender("shots", WORK, "1", "o_side,o_front")
    sheet(WORK)
elif __name__ == "__main__" and "--flicker" in sys.argv:
    flicker()
elif __name__ == "__main__" and "--export" in sys.argv:
    export()
elif __name__ == "__main__" and "--open" in sys.argv:
    print(blender("open"))
elif __name__ == "__main__" and "--verify" in sys.argv:
    verify()
elif __name__ == "__main__" and len(sys.argv) == 1:
    make_atlas()
    build()
    blender("ao")
    export()
    verify()
    flicker()
    print(blender("open").splitlines()[0])
elif __name__ == "__main__" and "--look" in sys.argv:      # --look folder scale name,name [cams.json]
    i = sys.argv.index("--look")
    blender("shots", *[a for a in sys.argv[i + 1:] if a != "--pink"], *(["pink"] if PINK else []))

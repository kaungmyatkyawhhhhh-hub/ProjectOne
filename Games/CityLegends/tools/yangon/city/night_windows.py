"""night_windows.py (26 Dec 2026): lit rooms for the big buildings beside the start (The Central, Sedona).
    python tools/yangon/city/night_windows.py   -> imports/sync/night26/{central_tower,sedona_garden,sedona_inya,central_shops,mall_ground,mall_upper}_night.png
Clip 0797: a tower at night is a dark grey block with one window in seven or eight lit, warm or cold, never a pattern.
central_tower: a whole picture (SurfaceGui on the tower walls), 8 bays x 8 floors. The others: clear, only the lit rooms are
painted; tools/yangon/NightWindows.luau lays them over the day picture (tag NightTexture, client/WorldFx shows them at night).
"""
import os
import random

import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "..", "imports", "sync", "night26")
S = 1024
WARM, WARM2, COLD, DIM = (255, 206, 142), (255, 188, 112), (226, 238, 248), (176, 122, 70)


def room(w, h, r, kind=None, curtain=0.5):
    """one lit window: brightest at the top (the lamp), a darker lower part, curtains"""
    c = np.array(kind or r.choice([WARM, WARM, WARM2, WARM2, COLD, COLD, DIM]), float)
    yy, xx = np.mgrid[0:h, 0:w]
    yy, xx = yy / max(h - 1, 1), xx / max(w - 1, 1)
    lamp = r.uniform(.25, .75)
    g = .62 + .38 * np.exp(-((xx - lamp) ** 2 * 3 + yy ** 2 * 2))
    g *= 1 - .28 * (yy > .74)
    if r.random() < curtain:
        k = r.uniform(.25, .5)
        side = xx < k if r.random() < .5 else xx > 1 - k
        g = np.where(side, g * (.55 + .12 * np.sin(xx * w * .7)), g)
    return np.clip(c * g[..., None], 0, 255)


def bars(im, n, every, dark=.35):
    h, w = im.shape[:2]
    for k in range(1, n):
        x = w * k // n
        im[:, x - 1:x + 1] *= dark
    if every:
        y = int(h * every)
        im[y:y + 2] *= dark
    return im


def pick(n, share, r, cols):
    """which windows: `share` of them, no more than two side by side"""
    on = set()
    while len(on) < round(n * share):
        k = r.randrange(n)
        if not ({k - 1, k + 1, k - cols, k + cols} & on and r.random() < .75):
            on.add(k)
    return on


def tower():
    r = random.Random(97)
    im = np.zeros((S, S, 3)) + (37, 37, 40)
    c = S // 8
    on = pick(64, .15, r, 8)
    for k in range(64):
        x, y = k % 8 * c, k // 8 * c
        x0, x1, y0, y1 = x + 14, x + c - 14, y + 17, y + c - 15
        im[y:y + 4, x:x + c] = (44, 44, 47)                   # the slab edge
        im[y0:y1, x0:x1] = (15, 16, 19)
        if k in on:
            a = room(x1 - x0, y1 - y0, r)
            if r.random() < .4:                               # only half of the room's doors show light
                a[:, (x1 - x0) // 2:] *= .12
            im[y0:y1, x0:x1] = bars(a, 4, 0)
        im[y1 - 20:y1 - 18, x0:x1] = (52, 52, 55)             # the railing
    return im, None


def clear(cols, rows, box, share, seed, panes, rail, **kw):
    r = random.Random(seed)
    im, al = np.zeros((S, S, 3)) + (120, 90, 55), np.zeros((S, S))
    cw, ch = S // cols, S // rows
    for k in pick(cols * rows, share, r, cols):
        x, y = k % cols * cw, k // cols * ch
        x0, x1, y0, y1 = [int(round(v)) for v in (x + box[0] * cw, x + box[1] * cw, y + box[2] * ch, y + box[3] * ch)]
        im[y0:y1, x0:x1] = bars(room(x1 - x0, y1 - y0, r, **kw), panes, rail)
        al[y0:y1, x0:x1] = 255
    return im, al


def shops():
    """The Central's shop units, 2 x 2 different ones: a lit shop below, sometimes light in the window above"""
    r = random.Random(5)
    im, al = np.zeros((S, S, 3)) + (120, 110, 90), np.zeros((S, S))
    u = S // 2
    for k in range(4):
        x, y = k % 2 * u, k // 2 * u
        x0, x1, y0, y1 = x + int(u * .024), x + int(u * .977), y + int(u * .632), y + int(u * .972)
        w, h = x1 - x0, y1 - y0
        yy, xx = np.mgrid[0:h, 0:w]
        yy = yy / h
        tone = [np.array((236, 240, 240.)), np.array((255, 226, 178.)), np.array((228, 238, 248.)), np.array((255, 236, 204.))][k]
        a = tone * (.92 - .42 * yy)[..., None]
        for row in (.34, .56):                                # racks along the back wall
            q = 6
            while q < w - 14:
                ww, hh = r.randrange(6, 20), r.uniform(.09, .16)
                if r.random() < .8:
                    a[int((row - hh) * h):int(row * h), q:q + ww] = np.array(r.choice([(150, 60, 52), (58, 84, 128), (170, 140, 70), (90, 118, 92), (112, 104, 98), (190, 186, 178)]))
                q += ww + r.randrange(2, 8)
            a[int(row * h):int(row * h) + 3] = (150, 146, 138)
        for q in range(r.randrange(2, 4)):                    # counters
            cx = r.randrange(10, w - 90)
            a[int(.72 * h):int(.96 * h), cx:cx + r.randrange(50, 88)] = np.array(r.choice([(120, 92, 66), (150, 148, 142), (84, 82, 82)]))
        for q in range(4, 0, -1):                             # ceiling spots
            cx = int(w * (q - .5) / 4)
            a[4:9, cx - 5:cx + 5] = (255, 255, 250)
        im[y0:y1, x0:x1] = bars(a, 5, .19, .5)
        al[y0:y1, x0:x1] = 255
        if k in (0, 3):
            x0, x1, y0, y1 = x + int(u * .15), x + int(u * .68), y + int(u * .125), y + int(u * .43)
            im[y0:y1, x0:x1] = bars(room(x1 - x0, y1 - y0, r, kind=WARM if k else COLD), 4, .3) * .85
            al[y0:y1, x0:x1] = 255
    return im, al


def mall_ground():
    """Myanmar Plaza's street windows (photo mp_aungphone, 18:30): deep amber cafes, a pale shop, posters, dark stone between.
    One tile = 84 x 14.25 studs, the glass is its lower 13. No words, no brands."""
    r = random.Random(21)
    W, H = 1024, 256
    im = np.zeros((H, W, 3)) + (24, 22, 21)
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    top, foot = 44, 246
    v = (yy - top) / (foot - top)
    units = [(6, 268, (255, 196, 112), "cafe"), (300, 474, (246, 238, 222), "wear"), (506, 580, (255, 226, 176), "poster"), (598, 672, (232, 240, 248), "poster"),
             (704, 1016, (255, 208, 132), "food")]
    for x0, x1, tone, kind in units:
        m = (xx >= x0) & (xx < x1) & (yy >= top) & (yy < foot)
        lamp = sum(np.exp(-((xx - (x0 + (x1 - x0) * k)) / 34) ** 2) for k in (.15, .5, .85))
        g = (.80 - .46 * v) * (.72 + .28 * np.clip(lamp, 0, 1))
        im = np.where(m[..., None], np.array(tone, float) * g[..., None], im)
        if kind == "poster":                                   # a lit poster: pale, one soft figure shape, a colour field
            f = np.array(r.choice([(196, 84, 70), (92, 132, 168), (206, 160, 92)]), float)
            im[top + 14:foot - 34, x0 + 8:x1 - 8] = np.array(tone) * .92
            im[top + 96:foot - 34, x0 + 8:x1 - 8] = f * .8
            continue
        for row in ((.40, .62) if kind == "wear" else (.34,)):  # goods on the back wall
            q = x0 + 8
            while q < x1 - 22:
                ww, hh = r.randrange(5, 17), r.uniform(.09, .17)
                if r.random() < .8:
                    a, b = int(top + (row - hh) * (foot - top)), int(top + row * (foot - top))
                    im[a:b, q:q + ww] *= np.array(r.choice([(.62, .30, .26), (.34, .42, .56), (.74, .62, .40), (.45, .55, .45), (.5, .46, .42)]))
                q += ww + r.randrange(2, 9)
        for q in range(x0 + 14, x1 - 44, 46 if kind != "wear" else 70):  # tables, counters
            a, w = int(top + r.uniform(.70, .76) * (foot - top)), r.randrange(24, 40)
            im[a:a + 7, q:q + w] *= .42
            im[a + 7:foot - 8, q + w // 2 - 2:q + w // 2 + 2] *= .4
            if r.random() < .5:                               # somebody sits there
                c = q + r.randrange(4, w)
                body = ((xx - c) / 8) ** 2 + ((yy - a + 6) / 24) ** 2 < 1
                head = ((xx - c) / 5.5) ** 2 + ((yy - a + 34) / 7) ** 2 < 1
                im[(body | head) & (yy < a + 2)] *= .3
        for k in range(1, 9):                                 # hanging lamps
            c = x0 + (x1 - x0) * k // 9
            im[top + 10:top + 17, c - 4:c + 4] = (255, 246, 214)
        for k in range(1, max(2, round((x1 - x0) / 66))):     # the glass panes' joints
            c = x0 + (x1 - x0) * k // max(2, round((x1 - x0) / 66))
            im[top:foot, c - 1:c + 1] *= .3
    im[foot:] = (30, 27, 25)
    for x0, x1, tone, _ in units[:2] + units[4:]:             # the lit fascia over each shop (no words: pillars would cut them)
        im[26:33, x0 + 10:x1 - 10] = np.array(tone) * .95
        im[33:40, x0 + 10:x1 - 10] = np.array(tone) * .28
    return np.asarray(Image.fromarray(np.clip(im, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(.7))).astype(float), None


def mall_upper():
    """the four shop floors above, 120 x 60 studs a tile: dark glass, some bays lit (long amber runs on the first floor, few higher up)"""
    r = random.Random(8)
    W, H = 1024, 512
    bay = W // 16
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    im = np.array((30, 36, 43.)) * (1.12 - .5 * (yy % (H // 4)) / (H // 4) + .08 * np.sin(xx / bay * 1.7 + yy // (H // 4) * 2))[..., None]
    lit = {3: [(1, 6, WARM2), (9, 11, WARM), (13, 15, COLD)], 2: [(4, 6, WARM), (11, 14, COLD)], 1: [(0, 2, COLD), (8, 9, WARM)], 0: [(5, 8, WARM2)]}
    for row, runs in lit.items():                             # row 3 = the lowest floor
        y0, y1 = row * H // 4, (row + 1) * H // 4
        for a, b, tone in runs:
            x0, x1 = a * bay, b * bay
            yy, xx = np.mgrid[0:y1 - y0, 0:x1 - x0].astype(float)
            v = yy / (y1 - y0)
            g = .90 - .42 * v + .07 * np.cos(xx / bay * 2 * np.pi)
            room_ = np.array(tone, float) * (.6 if tone == COLD else .92) * np.clip(g, .12, 1)[..., None]
            for q in range(6, x1 - x0 - 20, 30):              # furniture and racks, darker, on the floor
                if r.random() < .7:
                    h = r.randrange(16, 44)
                    room_[y1 - y0 - 22 - h:y1 - y0 - 22, q:q + r.randrange(12, 26)] *= r.uniform(.35, .7)
            im[y0:y1, x0:x1] = room_
    return im, None


def fin():
    """the uplit fins of the Novotel's front box: strongest at the foot, fading upward (the old UIGradient's numbers:
    30% at the top, 65% at 0.6, all of it at the foot); white, the Texture gives the colour"""
    y = np.linspace(0, 1, 256)
    a = np.interp(y, (0, .6, 1), (.3, .65, 1)) * 255
    return np.full((256, 32, 3), 255.), np.repeat(a[:, None], 32, 1)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    made = {"central_tower": tower(),
            "sedona_garden": clear(8, 8, (.095, .87, .165, .65), .24, 4, 4, .28, curtain=.8),
            "sedona_inya": clear(8, 8, (.01, .99, .02, .83), .2, 11, 2, 0),
            "central_shops": shops(),
            "mall_ground": mall_ground(),
            "mall_upper": mall_upper(),
            "fin": fin()}
    prev = []
    for name, (im, al) in made.items():
        im = np.clip(im, 0, 255).astype(np.uint8)
        pic = Image.fromarray(im) if al is None else Image.merge("RGBA", [*Image.fromarray(im).split(), Image.fromarray(al.astype(np.uint8))])
        pic.save(os.path.join(OUT, name + "_night.png"))
        prev.append(np.asarray(pic.convert("RGBA").resize((512, 512))))
    bg = np.concatenate(prev, 1).astype(float)
    a = bg[..., 3:] / 255
    Image.fromarray((bg[..., :3] * a + np.array((40, 42, 46)) * (1 - a)).astype(np.uint8)).save(os.path.join(OUT, "preview2.png"))

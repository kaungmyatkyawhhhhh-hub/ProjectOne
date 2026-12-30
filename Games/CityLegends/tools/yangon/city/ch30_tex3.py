"""ch30_tex3.py: what stands behind the openings (win), the same rooms lit (lit + litE mask), rail, courtyard bay"""
import random, numpy as np
from PIL import Image, ImageDraw
from ch30_tex import *
from ch30_maps import WIN
N, K = 1024, 256
Q = 2


def cell(name, r, lit):
    im = Image.new("RGB", (K * Q, K * Q)); d = ImageDraw.Draw(im); g = im.size[0]
    R = lambda a, b, c, e, f: d.rectangle([a * g, b * g, c * g, e * g], fill=f)
    wood, dark, pane = ((92, 66, 46), (70, 52, 40), (214, 176, 116)) if lit else ((47, 42, 39), (24, 23, 23), (62, 66, 66))
    wall = (226, 196, 146) if lit else (112, 113, 112)
    if name.startswith("up"):                  # timber and glass partition far inside, ceiling shade above
        R(0, 0, 1, 1, dark); R(0, .12, 1, .18, wood); R(0, .52, 1, .56, wood)
        for i in range(6): R(i / 6 + .015, .2, (i + 1) / 6 - .015, .34, pane if r.random() < .8 else dark); R(i / 6 + .015, .36, (i + 1) / 6 - .015, .5, pane if r.random() < .6 else dark)
        for i in range(4): R(i / 4 + .02, .58, (i + 1) / 4 - .02, 1, wood); R(i / 4 + .05, .62, (i + 1) / 4 - .05, .9, dark)
        x = r.uniform(.1, .6); R(x, .56, x + .28, 1, wall)
        if r.random() < .6: x = r.uniform(.05, .7); R(x, .78, x + .2, .92, (180, 182, 180) if not lit else (230, 214, 180))   # an air conditioner
    elif name.startswith("lo"):
        R(0, 0, 1, 1, wall); R(0, 0, 1, .5, dark)
        for i in range(5): R(i / 5 + .02, .08, (i + 1) / 5 - .02, .24, pane); R(i / 5 + .02, .28, (i + 1) / 5 - .02, .44, pane if r.random() < .5 else wood)
        R(0, .46, 1, .52, wood); x = r.choice((.04, .62)); R(x, .5, x + .32, 1, wood)
        for i in range(14): R(x + .03, .53 + i * .032, x + .29, .545 + i * .032, dark)                # a louvred door
        R(0, 0, 1, .05, dark)
    elif name.startswith("lg"):
        R(0, 0, 1, 1, dark if not lit else (150, 118, 80)); R(0, .55, 1, 1, tuple(int(v * .55) for v in wall)); R(.1, .2, .42, .8, pane); R(.55, .2, .9, .8, wood); R(.25, .2, .27, .8, dark)
    elif name.startswith("gr"):
        R(0, 0, 1, 1, dark); R(.04, .04, .96, .98, wood); R(.08, .08, .92, .3, pane)
        for i in range(4): R(.08 + i * .212, .34, .08 + i * .212 + .19, .95, pane if r.random() < .75 else wall)
        c = (34, 38, 38)
        for i in range(17): x = i / 16; R(x - .006, 0, x + .006, 1, c)
        for y in (.02, .3, .62, .97): R(0, y - .008, 1, y + .008, c)
        for i in range(16):
            for y in (.24, .56): x = (i + .5) / 16 * g; d.ellipse([x - .026 * g, (y - .03) * g, x + .026 * g, (y + .03) * g], outline=c, width=4)
    elif name == "nar":
        fr = (196, 197, 192); R(0, 0, 1, 1, fr); glass = (92, 112, 106) if not lit else pane
        for a, b in ((.1, .47), (.53, .9)):
            for c, e in ((.05, .30), (.34, .62), (.66, .95)): R(a, c, b, e, glass if c < .6 else tuple(int(v * .7) for v in glass))
    elif name == "nor":
        R(0, 0, 1, 1, dark)
        for i in range(3): R(i / 3 + .03, .04, (i + 1) / 3 - .03, .34, pane); R(i / 3 + .03, .38, (i + 1) / 3 - .03, .96, pane if i != 1 else wood)
    elif name == "door":
        R(0, 0, 1, 1, dark); R(.3, .2, .7, 1, (12, 12, 13) if not lit else (240, 206, 140))
        for i in range(9):
            for j in range(8):
                x, y = (i + .5) / 9, (j + .5) / 8
                if not (.3 < x < .7 and y > .2): d.ellipse([(x - .05) * g, (y - .055) * g, (x + .05) * g, (y + .055) * g], outline=(96, 92, 82), width=5)
    else:                                      # the great hall: high grey wall, a dark timber band, panelled wall below
        a = (92, 95, 100) if not lit else (236, 178, 78); R(0, 0, 1, 1, a); R(0, .42, 1, .58, dark if not lit else (150, 96, 40))
        for i in range(12): R(i / 12 + .01, .435, (i + 1) / 12 - .01, .565, (52, 47, 42) if not lit else (252, 214, 120))
        R(0, .6, 1, 1, (106, 109, 113) if not lit else (240, 196, 108)); R(0, .395, 1, .42, (128, 131, 134) if not lit else (250, 220, 150))
        for i in range(3): d.rectangle([(i / 3 + .04) * g, .66 * g, ((i + 1) / 3 - .04) * g, .95 * g], outline=(136, 139, 143) if not lit else (210, 160, 80), width=5)
    a = np.asarray(im.resize((K, K), Image.LANCZOS), float); y = np.linspace(0, 1, K)[:, None, None]
    return a * (.62 + .45 * y if not lit else .9 + .1 * y) * (1 + .02 * np.random.RandomState(1).randn(K, K, 1))


def run():
    for lit in (False, True):
        r = random.Random(5); A = np.zeros((N, N, 3))
        for name, i in WIN.items(): A[i // 4 * K:(i // 4 + 1) * K, i % 4 * K:(i % 4 + 1) * K] = cell(name, r, lit)
        save("lit" if lit else "win", A)
        if lit: save("litE", np.clip((A.mean(2) - 70) * 1.7, 0, 255), "L")
        else:
            m = np.clip((A[..., 2] - A[..., 0]) * 20, 0, 1) * (A.mean(2) < 90); save("win_r", 170 - 120 * m, "L")
    w, h = 256, 128; im = Image.new("RGBA", (w * 3, h * 3), (52, 62, 64, 0)); d = ImageDraw.Draw(im); c = (52, 62, 64, 255); s = 3      # the balcony rail
    d.rectangle([0, 0, w * s, 12 * s], fill=(96, 78, 60, 255)); d.rectangle([0, 112 * s, w * s, 120 * s], fill=c); d.rectangle([0, 24 * s, w * s, 30 * s], fill=c)
    for i in range(4):
        x = (i + .5) * w * s / 4; d.ellipse([x - 26 * s, 42 * s, x + 26 * s, 100 * s], outline=c, width=5 * s); d.ellipse([x - 11 * s, 58 * s, x + 11 * s, 84 * s], outline=c, width=5 * s)
        for k in (-32, 32): d.rectangle([x + k * s - 5, 0, x + k * s + 5, h * s], fill=c)
        for k in (-26, 26): d.rectangle([x + min(k, k // 2) * s, 69 * s, x + max(k, k // 2) * s, 73 * s], fill=c)
    im.resize((w, h), Image.LANCZOS).save(os.path.join(OUT, "rail.png"))

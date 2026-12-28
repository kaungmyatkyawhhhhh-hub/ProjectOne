"""footway_paint2.py (28 Dec 2026): the footway sheet's painted things with a drawing on them: boards, power box, bottle, crate, chair ..."""
import json, os, subprocess, tempfile
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
from footway_paint import *

HERE = os.path.dirname(os.path.abspath(__file__))


def words(ids):
    """checked Burmese shop words (shop_signs_words.json) shaped by Windows: {id: mask 0-1}"""
    tab = {w['from'].split()[-1]: w['my'] for w in json.load(open(os.path.join(HERE, 'shop_signs_words.json'), encoding='utf-8'))['words']}
    tmp = tempfile.mkdtemp(); lst = os.path.join(tmp, 'l.json')
    json.dump([dict(id=i, text=tab[i]) for i in ids], open(lst, 'w', encoding='utf-8'), ensure_ascii=False)
    subprocess.run(['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', os.path.join(HERE, 'burmese_text.ps1'), '-In', lst, '-Out', tmp, '-Size', '120', '-Bold'], check=True, capture_output=True)
    out = {}
    for i in ids:
        a = Image.open(os.path.join(tmp, i + '_raw.png')).convert('RGBA').getchannel('A')
        out[i] = a.crop(a.point(lambda v: 255 if v > 6 else 0).getbbox())
    return out


def board(h, w, ground, inks, lines, W):
    """a hand-painted standing board: a band, the big word, a line, smaller words"""
    n = noise(h, w, 60)
    rgb = mix(flat(h, w, ground), ground * .7 + .28, np.clip(n * 1.4 - .4, 0, 1) * .5)
    y = int(h * .07)
    for k, (i, share, ink) in enumerate(lines):
        m = W[i]; tw = int(w * share); th = int(m.height * tw / m.width)
        t = np.asarray(m.resize((tw, th), Image.LANCZOS), float) / 255 * (.82 + .3 * noise(th, tw, 14))
        x = (w - tw) // 2 + int(RG.uniform(-3, 3))
        rgb[y:y + th, x:x + tw] = mix(rgb[y:y + th, x:x + tw], inks[ink], np.clip(t, 0, 1))
        y += th + int(h * .045)
        if k == 0:
            rgb[y:y + 5, int(w * .08):int(w * .92)] = inks[1]; y += int(h * .06)
    q = np.minimum(np.minimum(np.arange(w)[None], np.arange(w)[None, ::-1]), np.minimum(np.arange(h)[:, None], np.arange(h)[::-1, None]))
    rgb[q < 9] = rgb[q < 9] * .2 + c(96, 78, 58) * .8                                   # the wooden frame
    rgb *= (1 - .4 * np.exp(-((q - 11) / 2.5) ** 2))[..., None]
    chip = np.clip((noise(h, w, 16) - .72) * 9, 0, 1)
    rgb = mix(rgb, c(120, 104, 84), chip * .5); rgb = mix(rgb, c(96, 70, 48), runs(h, w, 7) * .4)
    return dirt(rgb, .6, .3), None, (q < 9) * 2. - chip, .6 + .2 * n


def power(h, w, front):
    """a street power box: faded grey-green paint, doors, louvres, lock, torn paper, rust from the seams"""
    rgb, _, hg, ro = metal(h, w, c(150, 156, 148), .35, .5)
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None]
    d = np.zeros((h, w)); vent = np.zeros((h, w))
    if front:
        for x0, x1 in ((.045, .492), (.508, .955)):
            e = np.minimum(np.minimum(x - x0, x1 - x) * w, np.minimum(y - .06, .95 - y) * h)
            d = np.maximum(d, np.exp(-(e / 2.2) ** 2)); rgb *= (1 + .16 * np.exp(-((e - 5) / 2.5) ** 2))[..., None]
            for v0 in (.12, .78):
                m = (x > x0 + .09) & (x < x1 - .09) & (y > v0) & (y < v0 + .11)
                vent += m * (.5 + .5 * np.sin((y - v0) * h * .62))
        lock = (np.abs(x - .545) < .016) & (np.abs(y - .50) < .035)
        for q in (.2, .5, .8):
            for a in (.035, .965):
                d = np.maximum(d, ((np.abs(x - a) < .014) & (np.abs(y - q) < .022)) * .6)
    else:
        m = (x > .18) & (x < .82) & (y > .14) & (y < .30); vent = m * (.5 + .5 * np.sin(y * h * .62)); lock = np.zeros((h, w), bool)
        e = np.minimum(np.minimum(x - .06, .94 - x) * w, np.minimum(y - .05, .95 - y) * h); d = np.exp(-(e / 2.5) ** 2) * .5
    for _ in range(5 if front else 2):                                                     # remains of glued paper
        x0, y0, a, b = RG.uniform(.08, .8), RG.uniform(.25, .7), RG.uniform(.05, .10), RG.uniform(.04, .08)
        m = np.clip((1 - np.maximum(np.abs(x - x0) / a, np.abs(y - y0) / b) + (noise(h, w, 22) - .55) * 2.2) * 6, 0, 1)
        rgb = mix(rgb, c(*RG.choice([(196, 190, 176), (182, 176, 160), (176, 160, 140)])), m * .75)
    rgb = rgb * (1 - .75 * np.clip(d, 0, 1))[..., None] * (1 - .62 * np.clip(vent, 0, 1))[..., None]
    rgb[lock] = c(58, 56, 52)
    under = np.zeros((h, w))
    for v in (.24, .90):
        under = np.maximum(under, np.exp(-((y - v) / .05)) * (y > v) * (noise(h, w, 9) > .52))
    rgb = mix(rgb, c(110, 66, 40), np.clip(under, 0, 1) * .4)
    return dirt(rgb, .85, .3, .25), None, hg - d * 3 - vent * 2, ro


def bottle(h, w):
    """round a 20-litre bottle, the cap at the top"""
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None]
    body = c(58, 112, 172)
    rib = np.zeros((h, w))
    for v in (.40, .56, .72, .88):
        rib += np.exp(-((y - v) / .013) ** 2)
    rgb = flat(h, w, body) * (.72 + .22 * noise(h, w, 80) + .10 * np.sin(x * 6.28 * 3))[..., None]
    rgb = mix(rgb, c(150, 192, 222), np.clip(sum(np.exp(-((x - k) / .022) ** 2) for k in (.12, .37, .62, .87)), 0, 1) * .5)
    rgb = mix(rgb, c(26, 60, 112), np.clip(sum(np.exp(-((x - k) / .05) ** 2) for k in (.24, .49, .74, .99, -.01)), 0, 1) * .45)
    rgb *= (1 - .33 * rib + .22 * np.roll(rib, -5, 0))[..., None]
    rgb = mix(rgb, c(168, 200, 220), (np.abs(y - .33) < .004) * .6)                    # the water's edge
    rgb[y < .085] = c(214, 214, 206) * (.8 + .3 * noise(h, w, 9)[y < .085])[:, None]
    s = scratch(h, w, 160)
    return dirt(mix(rgb, (.75, .82, .88), s * .3), .3, .1), None, rib * 2, .24 + .2 * noise(h, w, 30)


def crate(h, w, col):
    rgb, _, hg, ro = plastic(h, w, col, .4)
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None]
    gx, gy = np.abs((x * 9) % 1 - .5), np.abs((y * 5) % 1 - .5)
    bar = (gx > .30) | (gy > .30) | (y < .14) | (y > .88) | (x < .05) | (x > .95) | ((np.abs(x - .5) < .06))
    hand = (np.abs(x - .5) < .12) & (np.abs(y - .21) < .055)
    a = bar & ~hand; e = gaussian_filter(a.astype(float), 2)
    return rgb * (.55 + .5 * e)[..., None], a, hg + e * 2, ro


def chairback(h, w):
    rgb, _, hg, ro = plastic(h, w, c(214, 210, 198), .3)
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None] - .5
    out = (np.abs(x) / .49) ** 4 + (np.clip(-y, 0, 1) / .49) ** 4 < 1
    sl = (np.abs(y + .02) < .30 - .3 * x * x) & (np.abs((x * 9) % 1 - .5) < .24) & (np.abs(x) < .38)
    a = out & ~sl; e = gaussian_filter(a.astype(float), 3)
    return rgb * (.62 + .42 * e)[..., None], a, hg + e * 3, ro


def basket(h, w):
    """woven bamboo"""
    y, x = np.mgrid[0:h, 0:w].astype(float); p = 9
    row = (y // p).astype(int); over = np.sin((x / p + row) * np.pi)
    b = .5 + .5 * over * np.cos(((y % p) / p - .5) * np.pi)
    tone = RG.uniform(.85, 1.1, h // p + 2)[row]
    rgb = mix(flat(h, w, c(122, 94, 60)), c(180, 150, 106), np.clip(b * 1.15, 0, 1)) * tone[..., None]
    rgb *= (.82 + .3 * noise(h, w, 40))[..., None]
    return dirt(rgb, .3, .3), None, b * 3, .8 + .1 * b


def cloth(h, w):
    """a waxed table cloth with a small check, hanging folds"""
    y, x = np.mgrid[0:h, 0:w].astype(float)
    f = np.sin(x / 15 + 4 * noise(h, w, 80)) * (y / h) ** .6
    ck = ((x // 11) % 2 + (y // 11) % 2) / 2
    rgb = mix(flat(h, w, c(190, 184, 166)), c(66, 104, 120), ck * .75) * (.86 + .16 * f)[..., None]
    rgb *= np.where(y > h - 7, .8, 1)[..., None]
    return dirt(rgb, .5, .3), None, f * 4, .5 + .2 * noise(h, w, 40)


def thermos(h, w):
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None]
    rgb = mix(flat(h, w, c(150, 52, 46)), c(196, 176, 128), ((np.abs(y - .42) < .02) | (np.abs(y - .80) < .02)) * 1.)
    rgb = np.where((y < .2)[..., None], c(186, 186, 180), rgb) * (.75 + .3 * noise(h, w, 50) + .10 * np.sin(x * 12.6))[..., None]
    return dirt(rgb, .2, .15), None, scratch(h, w, 60) * -.3, .3 + .15 * noise(h, w, 30)


def pot(h, w, col, moss=.4):
    n = noise(h, w, 40); y = np.linspace(0, 1, h)[:, None]
    rgb = flat(h, w, col) * (.72 + .45 * n)[..., None]
    rgb = mix(rgb, c(196, 188, 170), np.clip((noise(h, w, 26) - .55) * 5, 0, 1) * .45)      # lime bloom
    rgb = mix(rgb, c(62, 70, 44), np.clip(y * 1.4 - .8 + n - .4, 0, 1) * moss)
    rgb *= (1 - .45 * np.exp(-((y - .20) / .02) ** 2))[..., None]
    return dirt(rgb, .3, .3), None, n * 2, .75 + .15 * n


def soil(h, w, col=(66, 52, 40)):
    n = noise(h, w, 9)
    return flat(h, w, c(*col)) * (.5 + n)[..., None], None, n * 4, .95 + 0 * n

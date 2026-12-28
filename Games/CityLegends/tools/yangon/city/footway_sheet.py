"""footway_sheet.py (28 Dec 2026): one 2048 picture sheet for the eight footway groups.
sh tools/swarm/slot.sh python tools/yangon/city/footway_sheet.py   (after footway_tiles.py)
-> imports/sync/dress28/footway_c/_n/_r.png and build/dress28/footway/cells.json (name: x0, y0, x1, y1 px)"""
import json, os, sys
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt, gaussian_filter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from footway_paint import *
from footway_paint2 import *

ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
B, OUT = os.path.join(ROOT, 'build', 'dress28', 'footway'), os.path.join(ROOT, 'imports', 'sync', 'dress28')
N, PAD = 2048, 8


def tile(name, sat=.8, val=1., size=None, rough=.5):
    a = Image.open(os.path.join(B, 'tiles', name + '.png')); n = Image.open(os.path.join(B, 'tiles', name + '_n.png')).convert('RGB')
    if size:
        a, n = a.resize(size, Image.LANCZOS), n.resize(size, Image.LANCZOS)
    a = np.asarray(a, float) / 255; rgb = a[..., :3]
    g = rgb.mean(-1, keepdims=True); rgb = np.clip((g + (rgb - g) * sat) * val, 0, 1)
    h, w = g.shape[:2]
    rgb = mix(rgb, c(150, 140, 122), np.clip(noise(h, w, 40) - .35, 0, 1) * .35)            # street dust
    al = a[..., 3] > .5
    nm = np.asarray(n, float) / 255 * 2 - 1
    return rgb, (None if al.all() else al), nm, np.full((h, w), rough)


def cells():
    W = words(['teashop', 'mohinga', 'riceshop', 'phoneshop', 'mobile', 'store'])
    red, grn, blu, whi = c(168, 40, 36), c(58, 142, 84), c(44, 84, 148), c(206, 202, 190)
    ink = [c(172, 36, 30), c(40, 92, 60), c(36, 52, 110)]
    C = dict(tarp=tarp(432, 432), umb=umbrella(400, 400))
    g = tile('glass', .85, .92, rough=.15); h, w = g[0].shape[:2]
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None]
    sh = np.clip(np.exp(-((x + y * .35 - .32) / .07) ** 2) + .6 * np.exp(-((x + y * .35 - .95) / .13) ** 2), 0, 1) * .22 + .07 + .12 * noise(h, w, 60)
    rgb = mix(g[0], c(196, 208, 212), sh); fr = np.minimum(np.minimum(x, 1 - x) * w, np.minimum(y, 1 - y) * h); fr = np.minimum(fr, np.abs(x - .5) * w)
    rgb = np.where((fr < 7)[..., None], c(150, 152, 150) * (.7 + .5 * noise(h, w, 14))[..., None], rgb) * (1 - .4 * np.exp(-((fr - 9) / 2.5) ** 2))[..., None]
    C['glass'] = (rgb, None, g[2], np.where(fr < 7, .4, .12))
    C['hang'] = tile('hang', .68, .92, rough=.35); C['tray'] = tile('tray', .66, .92, rough=.4)
    C['powf'] = power(528, 352, True); C['pows'] = power(528, 184, False)
    C['bd1'] = board(528, 264, c(214, 206, 180), ink, [('teashop', .86, 0), ('mohinga', .66, 1), ('riceshop', .72, 2), ('store', .6, 1)], W)
    C['bd2'] = board(528, 264, c(34, 96, 74), [c(226, 216, 180), c(214, 176, 60), c(230, 226, 210)], [('phoneshop', .8, 0), ('mobile', .72, 1), ('store', .74, 2)], W)
    for k, s, v in (('p_croton', .7, .95), ('p_snake', .7, .9), ('p_palm', .75, 1.), ('p_flower', .75, 1.05)):
        C[k] = tile(k, s, v, rough=.55)
    C['wheel'] = tile('wheel', .8, 1., (300, 300))
    for k, s in dict(tomato=.75, lime=.75, mango=.75, onion=.7, aubergine=.8, chilli=.72, greens=.72, banana=.72, fried=.85).items():
        C[k] = tile(k, s, .92, (192, 192))
    for k, q in dict(r=red, g=grn, b=blu).items():
        C['st' + k] = stool(208, 208, q); C['se' + k] = seat(112, 112, q)
    C['white'] = plastic(112, 176, whi); C['tubb'] = plastic(96, 176, blu, .4); C['tubr'] = plastic(96, 176, red, .4)
    C['wood'] = wood(224, 224, c(142, 104, 70), 74); C['plank'] = wood(208, 304, c(150, 116, 82), 52, .6); C['leg'] = wood(64, 224, c(122, 92, 64))
    C['steel'] = metal(112, 224, c(150, 152, 150), .3, .4); C['cartb'] = metal(224, 400, c(62, 108, 140), .55, .55); C['pipe'] = metal(64, 224, c(120, 120, 116), .5)
    C['bike'] = metal(64, 176, c(44, 66, 58), .4); C['black'] = plastic(48, 112, c(40, 39, 38), .15)
    C['bottle'] = bottle(352, 256); C['crate1'] = crate(128, 224, c(44, 88, 140)); C['crate2'] = crate(128, 224, c(158, 58, 44)); C['chair'] = chairback(224, 224)
    C['basket'] = basket(117, 304); C['cloth'] = cloth(144, 384); C['therm'] = thermos(224, 176)
    C['pot1'] = pot(128, 224, c(158, 88, 58)); C['pot2'] = pot(128, 224, c(78, 58, 44), .2); C['pot3'] = pot(128, 224, c(190, 186, 172), .3)
    C['soil'] = soil(80, 80); C['conc'] = pot(112, 176, c(150, 144, 134), .3); C['card'] = wood(96, 176, c(160, 124, 84), 0, .1)
    C['rope'] = soil(24, 96, (140, 130, 108))
    return C


def main():
    C = cells(); pos = {}; G = np.zeros((N // 8, N // 8), bool)
    for k in sorted(C, key=lambda k: (-C[k][0].shape[0] * C[k][0].shape[1])):          # biggest first, the highest free place on an 8 px grid
        h, w = C[k][0].shape[:2]; a, b = -(-(h + 2 * PAD) // 8), -(-(w + 2 * PAD) // 8)
        I = np.pad(G.cumsum(0).cumsum(1), ((1, 0), (1, 0)))
        free = np.argwhere(I[a:, b:] - I[:-a, b:] - I[a:, :-b] + I[:-a, :-b] == 0)
        assert len(free), ('no room for', k, w, h, G.mean())
        i, j = free[0]; G[i:i + a, j:j + b] = True
        pos[k] = (int(j) * 8 + PAD, int(i) * 8 + PAD, int(j) * 8 + PAD + w, int(i) * 8 + PAD + h)
    print('sheet filled', round(float(G.mean()), 2))
    rgb, al, nm, ro = np.zeros((N, N, 3)), np.ones((N, N), bool), np.zeros((N, N, 3)), np.full((N, N), .8)
    nm[..., 2] = 1; have = np.zeros((N, N), bool)
    for k, (x0, y0, x1, y1) in pos.items():
        c_, a, hg, r = C[k]; s = np.s_[y0:y1, x0:x1]
        rgb[s], ro[s], have[s] = c_, r, True
        if a is not None:
            al[s] = a; have[s] = a
        if hg.ndim == 3:
            nm[s] = hg if a is None else np.where(a[..., None], hg, (0, 0, 1))
        else:
            gy, gx = np.gradient(gaussian_filter(np.asarray(hg, float), .7)); nm[s] = np.stack([-gx * .55, gy * .55, np.ones_like(gx)], -1)
    d, (i, j) = distance_transform_edt(~have, return_indices=True)                      # colours run on past the edges, so no seam shows from afar
    rgb, ro = rgb[i, j], ro[i, j]
    far = np.clip((d - 3) / 3, 0, 1)[..., None]                                          # further out only a soft tone: drawn-out edges look like a barcode to the upload check
    rgb = rgb * (1 - far) + gaussian_filter(rgb, (14, 14, 0)) * far
    pad = (d <= 4) & al & ~have; nm[pad] = nm[i, j][pad]
    nm /= np.maximum(np.linalg.norm(nm, axis=-1, keepdims=True), 1e-6)
    u8 = lambda a: np.clip(a * 255 + .5, 0, 255).astype(np.uint8)
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray(np.dstack([u8(rgb), al * np.uint8(255)])).save(os.path.join(OUT, 'footway_c.png'), optimize=True)
    Image.fromarray(u8(nm * .5 + .5)).save(os.path.join(OUT, 'footway_n.png'), optimize=True)
    Image.fromarray(u8(ro)).save(os.path.join(OUT, 'footway_r.png'), optimize=True)
    json.dump(pos, open(os.path.join(B, 'cells.json'), 'w'))


main()

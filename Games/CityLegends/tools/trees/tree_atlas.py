"""Packs the rendered leaf sprays (tools/trees/spray_render.py) into the ONE atlas every broadleaf tree shares.

python tools/trees/tree_atlas.py      (from Games/CityLegends; needs scipy)
Writes imports/trees/tree_atlas.png (1024 x 1024 RGBA) and tree_atlas.json: per sprite its rect and the tight four-sided
card that carries it (tree_mesh.py), so little see-through area is drawn (overdraw is what costs a phone).
Rows: rain sprays, hanging + broad, flame, sparse broad + tip, bark (runs along U, wraps left-right, tiles top-bottom).
"""
import json
import os

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
SRC = os.path.join(ROOT, "build", "trees", "v2")
IMP = os.path.join(ROOT, "imports", "trees")
W = 1024
PAD = 5
CELLS = {"rainA": (0, 0, 512, 222), "rainB": (512, 0, 512, 222), "rainC": (0, 222, 512, 222),
         "broad": (512, 222, 512, 222), "flameA": (0, 444, 512, 240), "flameB": (512, 444, 512, 240),
         "broadB": (0, 684, 512, 172), "tip": (512, 684, 512, 172)}
BARK = (0, 872, 1024, 152)                         # (16 clear rows over it: solid bark bled into the leaf cards as hairlines)
# grade per sprite (multiply R, G, B): the game's noon light and haze are blue, so leaves came out blue-green next to the
# photos (sunlit 90,132,93 against 110,119,67): more red, less blue
WARM, BROAD = (1.17, 1.0, 0.72), (1.18, 1.0, 0.70)
GRADE = {"rainA": WARM, "rainB": WARM, "rainC": tuple(0.92 * k for k in WARM), "broad": BROAD, "flameA": (1.10, 1.0, 0.76),
         "flameB": (1.13, 1.0, 0.74), "tip": WARM, "broadB": BROAD}

LEAF = (0.84, 1.0, 1.05), (0.88, 1.0, 1.04)      # rain / flame leaves, broad leaves


def load(name):
    im = np.asarray(Image.open(os.path.join(SRC, "spray_%s.png" % name)).convert("RGBA"), np.float32) / 255
    rgb, a = im[..., :3].copy(), im[..., 3].copy()
    rgb = np.clip(rgb * np.array(GRADE[name], np.float32), 0, 1)
    # leaf pixels only (not the red flowers): with the warm grade alone the picture was yellow (hue 63), which the blue noon sky
    # hides, but a white street lamp at night does not (round 3)
    leaf = np.clip((1.6 - rgb[..., 0] / np.maximum(rgb[..., 1], 1e-3)) / 0.4, 0, 1)[..., None]
    return rgb * (1 + leaf * (np.array(LEAF[0 if name[:5] != "broad" else 1], np.float32) - 1)), a


def resize_premul(rgb, a, w, h):
    ch = [np.asarray(Image.fromarray((rgb[..., i] * a).astype(np.float32)).resize((w, h), Image.LANCZOS)) for i in range(3)]
    al = np.asarray(Image.fromarray(a.astype(np.float32)).resize((w, h), Image.LANCZOS)).clip(0, 1)
    return (np.stack(ch, -1) / np.maximum(al, 1e-3)[..., None]).clip(0, 1), al


def drop_crumbs(a, least=60):
    lab, n = ndimage.label(a > 0.25, structure=np.ones((3, 3)))
    size = ndimage.sum(a > 0.25, lab, range(1, n + 1))
    keep = np.zeros(n + 1, bool)
    keep[1:] = size > least
    halo = ndimage.binary_dilation(keep[lab], iterations=2)
    return a * halo


def outline(al):
    """the card's shape in cell units (v down, 0..1): the smallest four-sided card (level top and bottom, sloped sides) that
    cuts no leaf. [top, bottom, left at top, left at bottom, right at top, right at bottom]"""
    h, w = al.shape
    solid = al > 0.10
    ys = np.nonzero(solid.any(1))[0]
    t, b = ys[0], ys[-1] + 1
    first = np.array([np.nonzero(solid[y])[0][0] if solid[y].any() else w for y in range(t, b)], float)
    last = np.array([np.nonzero(solid[y])[0][-1] + 1 if solid[y].any() else 0 for y in range(t, b)], float)
    q = (np.arange(t, b) - t + 0.5) / (b - t)                      # 0 at the top, 1 at the bottom

    def side(x):                                                   # x >= a + k*q everywhere, with the largest mean a + k/2
        k = np.linspace(-w * 0.45, 0, 91)
        a = np.array([(x - kk * q).min() for kk in k])
        i = int(np.argmax(a + k / 2))
        return a[i], a[i] + k[i]
    l0, l1 = side(first)
    r0, r1 = side(w - last)
    return [float(v) for v in (t / h, b / h, max(0, l0 / w), max(0, l1 / w), min(1, 1 - r0 / w), min(1, 1 - r1 / w))]


def feather(al, name):
    """leaf by leaf the last pixels before the cell's edge fade out along a ragged line, so no straight end can show"""
    h, w = al.shape
    r = np.random.default_rng(sum(map(ord, name)))
    n = ndimage.gaussian_filter(r.random((h, w)), 5)
    n = (n - n.min()) / (n.max() - n.min())
    y, x = np.mgrid[0:h, 0:w]
    d = np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y)) - PAD
    return al * np.clip((d - 14 * n) / 4 + 0.5, 0, 1)


def bleed(rgb, a):
    """leaf colour pushed out into the clear pixels, so the small mip levels get no dark or light rims"""
    known = a > 0.35
    idx = ndimage.distance_transform_edt(~known, return_distances=False, return_indices=True)
    near = rgb[idx[0], idx[1]]
    soft = np.stack([ndimage.gaussian_filter(near[..., i], 3) for i in range(3)], -1)
    k = np.clip(a / 0.35, 0, 1)[..., None]
    return rgb * k + soft * (1 - k)


def main():
    rgbA = np.zeros((W, W, 3), np.float32)
    alp = np.zeros((W, W), np.float32)
    info = {"size": W, "sprites": {}}
    for name, (cx, cy, cw, ch) in CELLS.items():
        rgb, a = load(name)
        a = drop_crumbs(a)
        ys, xs = np.nonzero(a > 0.3)
        x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
        rgb, a = rgb[y0:y1, x0:x1], a[y0:y1, x0:x1]
        iw, ih = cw - 2 * PAD, ch - 2 * PAD
        rgb, a = resize_premul(rgb, a, iw, ih)
        a = np.clip((a - 0.12) * 1.35, 0, 1)                         # crisp cut-out edge, a 1 px ramp
        cell = np.zeros((ch, cw, 3), np.float32)
        ca = np.zeros((ch, cw), np.float32)
        cell[PAD:PAD + ih, PAD:PAD + iw], ca[PAD:PAD + ih, PAD:PAD + iw] = rgb, a
        cell = bleed(cell, ca)
        ca = drop_crumbs(feather(ca, name), 25)
        rgbA[cy:cy + ch, cx:cx + cw], alp[cy:cy + ch, cx:cx + cw] = cell, ca
        o = outline(ca)
        area = (o[1] - o[0]) * ((o[4] - o[2]) + (o[5] - o[3])) / 2
        info["sprites"][name] = {"rect": [cx / W, cy / W, (cx + cw) / W, (cy + ch) / W], "card": o,
                                 "aspect": float((x1 - x0) / (y1 - y0) * (ih / iw) * (cw / ch)) ,
                                 "metres": float((x1 - x0) / 1024 * 3.5 * cw / iw)}
        print("%-7s leaf share of its card %.2f, card area of its cell %.2f, %.2f m wide" % (
            name, ca.sum() / (area * cw * ch), area, info["sprites"][name]["metres"]))
    # bark: the scan turned so the furrows run along U
    b = Image.open(os.path.join(IMP, "src", "camphor_bark_cc0.jpg")).convert("RGB").transpose(Image.ROTATE_90)
    x, y, w, h = BARK
    b = np.asarray(b.resize((1024, 1024), Image.LANCZOS), np.float32) / 255
    b = b[200:200 + h + 40]
    ramp = np.linspace(0, 1, 40)[:, None, None]                      # tile top-bottom
    tile = b[:h].copy()
    tile[:40] = b[h:h + 40] * (1 - ramp) + b[:40] * ramp
    g = tile @ np.array([0.30, 0.59, 0.11])
    g = (g - g.mean()) * 1.05 + 0.31                                 # (1.7 read as salt and pepper at 40 studs)
    tint = np.array([1.12, 0.98, 0.80])
    rgbA[y:y + h, x:x + w] = np.clip(g[..., None] * tint + (tile - tile.mean((0, 1))) * 0.35, 0.05, 1)
    alp[y:y + h, x:x + w] = 1
    info["bark"] = [0, (y + 1) / W, 1, 1 - 1 / W]
    img = Image.fromarray((np.dstack([rgbA, alp]).clip(0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")
    img.save(os.path.join(IMP, "tree_atlas.png"), optimize=True)
    json.dump(info, open(os.path.join(IMP, "tree_atlas.json"), "w"), indent=1)
    bg = Image.new("RGB", (W, W), (150, 185, 220))
    bg.paste(img, (0, 0), img)
    bg.save(os.path.join(SRC, "atlas_preview.jpg"), quality=90)


main()

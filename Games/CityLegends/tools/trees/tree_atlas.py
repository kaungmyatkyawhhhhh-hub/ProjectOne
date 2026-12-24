"""Packs the rendered leaf sprays (tools/trees/spray_render.py) into the ONE atlas every broadleaf tree shares.

python tools/trees/tree_atlas.py      (from Games/CityLegends; needs scipy)
Writes imports/trees/tree_atlas.png (1024 x 1024 RGBA) and tree_atlas.json: per sprite its rect and the tight outline of
the two-winged card that carries it (tree_mesh.py), so little see-through area is drawn (overdraw is what costs a phone).
Rows: rain sprays, hanging + broad, flame, dense + tip, bark (runs along U, wraps left-right, tiles top-bottom).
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
         "tip": (512, 684, 512, 172)}
DENSE = (0, 684, 512, 172)
BARK = (0, 856, 1024, 168)
# grade per sprite (multiply, saturation): set against the game's light, see the vault note
GRADE = {"rainA": (1.0, 1.0), "rainB": (1.0, 1.0), "rainC": (0.92, 1.0), "broad": (1.0, 1.0), "flameA": (1.0, 1.0),
         "flameB": (1.0, 1.0), "tip": (1.0, 1.0), "dense": (0.62, 1.0)}


def grade(rgb, mul, sat):
    g = rgb @ np.array([0.30, 0.59, 0.11])
    return np.clip((g[..., None] + (rgb - g[..., None]) * sat) * mul, 0, 1)


def load(name):
    im = np.asarray(Image.open(os.path.join(SRC, "spray_%s.png" % name)).convert("RGBA"), np.float32) / 255
    rgb, a = im[..., :3].copy(), im[..., 3].copy()
    m, s = GRADE[name]
    return grade(rgb, m, s), a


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
    """the card's shape in cell units (v down, 0..1): two wings from a tall middle edge to a short outer edge, as tight as
    the leaves allow. Returns {mid: [top, bottom], end: [top, bottom]} for the left and the right wing"""
    h, w = al.shape
    solid = al > 0.35
    out = {}
    for side in ("l", "r"):
        cols = np.arange(0, w // 2) if side == "l" else np.arange(w - 1, w // 2 - 1, -1)
        d = np.arange(len(cols)) / (len(cols) - 1)                 # 0 at the outer end, 1 in the middle
        tops, bots = np.full(len(cols), np.nan), np.full(len(cols), np.nan)
        for i, c in enumerate(cols):
            y = np.nonzero(solid[:, c])[0]
            if len(y):
                tops[i], bots[i] = y[0] / h, (y[-1] + 1) / h
        ok = ~np.isnan(tops)
        out[side] = (d[ok], tops[ok], bots[ok])
    mid_t = min(np.nanmin(out["l"][1]), np.nanmin(out["r"][1]))
    mid_b = max(np.nanmax(out["l"][2]), np.nanmax(out["r"][2]))
    res = {"mid": [float(mid_t), float(mid_b)]}
    for side in ("l", "r"):
        d, t, b = out[side]
        k = d < 0.97
        # line from (0, e) to (1, mid) must stay above every column's top: e <= (t - mid*d) / (1-d); 2% may be cut
        e_t = np.quantile((t[k] - mid_t * d[k]) / (1 - d[k]), 0.02)
        e_b = np.quantile((b[k] - mid_b * d[k]) / (1 - d[k]), 0.98)
        e_t, e_b = float(np.clip(e_t, 0, 1)), float(np.clip(e_b, 0, 1))
        res[side] = [e_t, e_b]
    return res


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
        rgbA[cy:cy + ch, cx:cx + cw], alp[cy:cy + ch, cx:cx + cw] = cell, ca
        o = outline(ca)
        area = sum(((o["mid"][1] - o["mid"][0]) + (o[s][1] - o[s][0])) / 4 for s in "lr")
        info["sprites"][name] = {"rect": [cx / W, cy / W, (cx + cw) / W, (cy + ch) / W], "outline": o,
                                 "aspect": float((x1 - x0) / (y1 - y0) * (ih / iw) * (cw / ch)) ,
                                 "metres": float((x1 - x0) / 1024 * 3.5 * cw / iw)}
        print("%-7s leaf share of its card %.2f, card area of its cell %.2f, %.2f m wide" % (
            name, ca.sum() / (area * cw * ch), area, info["sprites"][name]["metres"]))
    # the dark inside: the leaf wall over deep green
    x, y, w, h = DENSE
    rgb, a = load("dense")
    rgb, a = resize_premul(rgb, a, w, int(w * 293 / 512))
    rgb, a = rgb[60:60 + h], a[60:60 + h]
    back = np.array([20, 30, 12], np.float32) / 255
    rgbA[y:y + h, x:x + w] = rgb * a[..., None] + back * (1 - a[..., None])
    alp[y:y + h, x:x + w] = 1
    info["dense"] = [(x + 6) / W, (y + 6) / W, (x + w - 6) / W, (y + h - 6) / W]
    # bark: the scan turned so the furrows run along U
    b = Image.open(os.path.join(IMP, "src", "camphor_bark_cc0.jpg")).convert("RGB").transpose(Image.ROTATE_90)
    x, y, w, h = BARK
    b = np.asarray(b.resize((1024, 1024), Image.LANCZOS), np.float32) / 255
    b = b[200:200 + h + 40]
    ramp = np.linspace(0, 1, 40)[:, None, None]                      # tile top-bottom
    tile = b[:h].copy()
    tile[:40] = b[h:h + 40] * (1 - ramp) + b[:40] * ramp
    g = tile @ np.array([0.30, 0.59, 0.11])
    g = (g - g.mean()) * 1.7 + 0.30
    tint = np.array([1.06, 0.98, 0.88])
    rgbA[y:y + h, x:x + w] = np.clip(g[..., None] * tint + (tile - tile.mean((0, 1))) * 0.35, 0.03, 1)
    alp[y:y + h, x:x + w] = 1
    info["bark"] = [0, (y + 1) / W, 1, 1 - 1 / W]
    img = Image.fromarray((np.dstack([rgbA, alp]).clip(0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")
    img.save(os.path.join(IMP, "tree_atlas.png"), optimize=True)
    json.dump(info, open(os.path.join(IMP, "tree_atlas.json"), "w"), indent=1)
    bg = Image.new("RGB", (W, W), (150, 185, 220))
    bg.paste(img, (0, 0), img)
    bg.save(os.path.join(SRC, "atlas_preview.jpg"), quality=90)


main()

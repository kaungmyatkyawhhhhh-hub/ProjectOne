"""Cut the Store pass sheets (2 icons per 1536x1024 magenta sheet) into 512x512 transparent PNGs.
usage: python cut.py <sheet.png> <key1> <key2> [key3...]  (pieces go to equal-width columns by centroid)
Key = median border colour; background = border flood of d<70 + soft global pocket pass;
fringe un-mixed; pieces assigned to the half their centroid is in; 512 square, 4% pad.
"""
import sys, os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
os.makedirs(OUT, exist_ok=True)


def key_sheet(path):
    im = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    h, w, _ = im.shape
    border = np.concatenate([im[0], im[-1], im[:, 0], im[:, -1]])
    K = np.median(border, axis=0)
    d = np.sqrt(((im - K) ** 2).sum(-1))
    near = d < 70
    lab, n = ndi.label(near)
    edge_labels = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(edge_labels))
    # alpha: 0 in bg, soft ramp in a 3 px band next to bg
    dist = ndi.distance_transform_edt(~bg)
    a = np.ones((h, w), np.float32)
    a[bg] = 0
    band = (~bg) & (dist <= 3)
    a[band] = np.clip((d[band] - 45) / 70, 0, 1)
    # pocket pass: enclosed magenta-ish pockets (coin gaps, arrow loops)
    # (no purple/pink in this art, so anything this close to magenta is key)
    pocket = (d < 165) & ~bg
    a[pocket] = np.minimum(a[pocket], np.clip((d[pocket] - 120) / 45, 0, 1))
    # un-mix the key colour out of semi-transparent pixels
    rgb = im.copy()
    m = (a > 0.02) & (a < 0.999)
    rgb[m] = (im[m] - (1 - a[m, None]) * K) / a[m, None]
    rgb = np.clip(rgb, 0, 255)
    # outline halo: the model fades the navy outline into magenta over several px.
    # Those pixels are a mix of navy N and key K: alpha = navy share, colour = N.
    N = np.array([20.0, 26.0, 56.0])
    # distance to ANY keyed pixel (border background or enclosed pocket)
    dist_any = ndi.distance_transform_edt(~(bg | (d < 110)))
    halo = (~bg) & (dist_any <= 14) & ((np.minimum(im[..., 0], im[..., 2]) - im[..., 1]) > 35) & (im[..., 2] > 90)
    KN = K - N
    t = ((im - N) @ KN) / (KN @ KN)
    ha = np.clip(1 - t, 0, 1)
    a[halo] = np.minimum(a[halo], ha[halo])
    rgb[halo] = N
    # despill: magenta = R and B both above G; pull them toward G at the edge
    edge = (~bg) & (dist <= 6)
    spill = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1]
    sp = edge & (spill > 40) & (np.abs(rgb[..., 0] - rgb[..., 2]) < 60)
    rgb[sp, 0] -= (spill[sp] - 40) * 0.6
    rgb[sp, 2] -= (spill[sp] - 40) * 0.6
    rgb = np.clip(rgb, 0, 255)
    # defringe: magenta-tinted pixels near the background (or in keyed pockets)
    # take the colour of the nearest clean opaque pixel (the navy outline)
    near_bg = (dist <= 8) | pocket
    tint = near_bg & ((np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1]) > 18) & (rgb[..., 2] > rgb[..., 1] + 25)
    clean = (a > 0.9) & ~tint & ~pocket
    _, (iy, ix) = ndi.distance_transform_edt(~clean, return_indices=True)
    rgb[tint] = rgb[iy[tint], ix[tint]]
    # pockets that stay pale pink after the pass are background: drop them
    a[pocket & tint & (a < 0.6)] = 0
    a[a < 0.04] = 0
    return np.dstack([rgb, a * 255]).astype(np.uint8), K


def split(rgba, keys):
    a = rgba[..., 3] > 20
    lab, n = ndi.label(a)
    h, w = a.shape
    sizes = ndi.sum(a, lab, range(1, n + 1))
    cents = ndi.center_of_mass(a, lab, range(1, n + 1))
    masks = [np.zeros_like(a) for _ in keys]
    for i, (s, c) in enumerate(zip(sizes, cents)):
        if s < 60:
            continue
        side = min(int(c[1] / (w / len(keys))), len(keys) - 1)
        masks[side] |= lab == i + 1
    outs = []
    for key, mk in zip(keys, masks):
        # keep soft edge pixels around the piece
        grow = ndi.binary_dilation(mk, iterations=4)
        piece = rgba.copy()
        piece[~grow, 3] = 0
        ys, xs = np.where(piece[..., 3] > 0)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        crop = Image.fromarray(piece[y0:y1, x0:x1])
        side = int(max(crop.size) / 0.92)
        sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
        sq.paste(crop, ((side - crop.size[0]) // 2, (side - crop.size[1]) // 2))
        sq = sq.resize((512, 512), Image.LANCZOS)
        p = os.path.join(OUT, f"{key}.png")
        sq.save(p)
        outs.append((key, p, crop.size))
    return outs


if __name__ == "__main__":
    sheet, keys = sys.argv[1], sys.argv[2:]
    rgba, K = key_sheet(sheet)
    for key, p, sz in split(rgba, keys):
        print(key, p, "crop", sz, "key", K.round())

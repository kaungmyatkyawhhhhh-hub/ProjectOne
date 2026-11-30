# cut_blocky.py: cut the blocky TDS-style icon sheets (ChatGPT, flat magenta background, 30 Nov 2026) into single icons.
#   python cut_blocky.py
# Same keying as cut_icons.py, but NO outline: TDS's side-button icons have none (owner, 30 Nov: "the icons should look
# like TDS's too"). Out: tds_blocky/out/<name>.png at 256 px, and a check sheet on TDS-like tiles.
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "tds_blocky")
OUT = os.path.join(SRC, "out")
os.makedirs(OUT, exist_ok=True)
SHEETS = [
    ("sheet1_raw.png", ["shop", "trainers", "inventory", "stats", "muscles", "menu"]),
    ("sheet2_raw.png", ["genetics", "poses", "crew", "pumpshop", "wardrobe", "quests"]),
    ("sheet3_raw.png", ["trophy", "gift", "calendar", "gear", "coin", "candycane"]),
]
KEY = np.array([255, 0, 255], dtype=np.float32)
SIZE = 256


def key(im):
    rgb = np.asarray(im.convert("RGB"), dtype=np.float32)
    d = np.sqrt(((rgb - KEY) ** 2).sum(axis=2))
    lab, n = ndimage.label(d < 95)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]])))
    border.discard(0)
    bg = np.isin(lab, list(border))
    plab, pn = ndimage.label((d < 60) & ~bg)  # enclosed pockets (inside a handle, a strap)
    if pn:
        sizes = ndimage.sum(np.ones_like(plab), plab, range(1, pn + 1))
        for i, s in enumerate(sizes, 1):
            if s > 150:
                bg |= plab == i
    alpha = np.where(bg, 0.0, 1.0).astype(np.float32)
    band = ndimage.binary_dilation(bg, iterations=3) & ~bg
    alpha[band] = np.clip((d - 45) / 90, 0, 1)[band]
    pocket = (d < 120) & ~bg
    alpha[pocket] = np.minimum(alpha[pocket], np.clip((d[pocket] - 40) / 80, 0, 1))
    a = np.clip(alpha, 0.02, 1)[..., None]
    un = (rgb - (1 - a) * KEY) / a
    rgb = np.where((band | pocket)[..., None], np.clip(un, 0, 255), rgb)
    return np.dstack([rgb, alpha * 255]).astype(np.uint8)


def pieces(rgba, count):
    solid = ndimage.binary_closing(rgba[..., 3] > 40, iterations=6)
    lab, n = ndimage.label(solid)
    sizes = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
    keep = sorted(range(1, n + 1), key=lambda i: -sizes[i - 1])[:count]
    boxes = []
    for i in keep:
        ys, xs = np.where(lab == i)
        boxes.append((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1, i))
    h = rgba.shape[0]
    boxes.sort(key=lambda b: (0 if (b[1] + b[3]) / 2 < h / 2 else 1, b[0]))
    return boxes, lab


def finish(piece):
    side = max(piece.size)
    full = int(side * 1.06)
    canvas = Image.new("RGBA", (full, full), (0, 0, 0, 0))
    canvas.paste(piece, ((full - piece.width) // 2, (full - piece.height) // 2), piece)
    canvas.putalpha(canvas.getchannel("A").filter(ImageFilter.MinFilter(5)))  # defringe: the last 2 px carry the key colour
    return canvas.resize((SIZE, SIZE), Image.LANCZOS)


done = []
for sheet, names in SHEETS:
    path = os.path.join(SRC, sheet)
    if not os.path.exists(path):
        continue
    rgba = key(Image.open(path))
    boxes, lab = pieces(rgba, len(names))
    assert len(boxes) == len(names), (sheet, len(boxes))
    for (x0, y0, x1, y1, i), name in zip(boxes, names):
        cut = rgba[y0:y1, x0:x1].copy()
        own = ndimage.binary_dilation(lab[y0:y1, x0:x1] == i, iterations=4)
        cut[..., 3] = np.where(own, cut[..., 3], 0)
        icon = finish(Image.fromarray(cut, "RGBA"))
        icon.save(os.path.join(OUT, name + ".png"))
        done.append((name, icon))

# the check sheet: each icon on a TDS-like tile (colour falling to dark, bright edge), at 256 and at 52 px
TILE = {"shop": ((163, 38, 51), (255, 111, 125)), "trainers": ((184, 101, 30), (255, 180, 101)), "inventory": ((44, 135, 146), (124, 234, 242)),
        "stats": ((39, 103, 184), (116, 183, 255)), "muscles": ((184, 84, 38), (255, 160, 112)), "menu": ((89, 98, 116), (180, 189, 207))}
check = Image.new("RGB", (len(done) * 280 + 20, 380), (30, 24, 20))
d = ImageDraw.Draw(check)
for n, (name, icon) in enumerate(done):
    face, edge = TILE.get(name, ((89, 98, 116), (180, 189, 207)))
    x = 20 + n * 280
    for y in range(240):
        k = y / 239
        d.line([(x, 20 + y), (x + 240, 20 + y)], fill=tuple(int(face[c] * (1 - 0.62 * k)) for c in range(3)))
    d.rounded_rectangle([x, 20, x + 240, 260], 44, outline=edge, width=5)
    check.paste(icon, (x - 8, 0), icon)
    small = icon.resize((56, 56), Image.LANCZOS)
    d.rounded_rectangle([x + 90, 300, x + 142, 352], 10, fill=tuple(int(c * 0.7) for c in face), outline=edge, width=2)
    check.paste(small, (x + 88, 290), small)
check.save(os.path.join(OUT, "check_sheet.jpg"), quality=92)
print("ok", [n for n, _ in done])

# cut_icons.py: cut the drawn HUD icon sheets (Gemini, flat magenta background) into single icons.
#   python cut_icons.py
# For each sheet: key the magenta that touches the image border, soften and un-mix a 3 px edge, find the six pieces,
# square each one, add the navy outline, save out/<name>.png at 256 px, and write a check sheet (dark + light, 256 + 48 px).
import os
import numpy as np
from PIL import Image, ImageFilter, ImageDraw
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
os.makedirs(OUT, exist_ok=True)
SHEETS = [
    ("sheet1_raw.jpg", ["shop", "trainers", "inventory", "stats", "menu", "muscles_alt", "muscles"]),  # (Gemini drew the arm twice)
    ("sheet2_raw.jpg", ["genetics", "poses", "crew", "pumpshop", "wardrobe", "quests"]),
    ("sheet3_raw.jpg", ["coin", "candycane", "trophy", "gift", "calendar", "gear"]),
]
KEY = np.array([255, 0, 255], dtype=np.float32)
NAVY = (16, 28, 45)
SIZE = 256
OUTLINE = 0.045  # of the icon's longer side


def key(im):
    rgb = np.asarray(im.convert("RGB"), dtype=np.float32)
    d = np.sqrt(((rgb - KEY) ** 2).sum(axis=2))
    near = d < 95
    lab, n = ndimage.label(near)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]])))
    border.discard(0)
    bg = np.isin(lab, list(border))
    # enclosed magenta pockets (inside a handle, a ring, a hanger): big, very pure areas count as background too
    pure = d < 60
    plab, pn = ndimage.label(pure & ~bg)
    if pn:
        sizes = ndimage.sum(np.ones_like(plab), plab, range(1, pn + 1))
        for i, s in enumerate(sizes, 1):
            if s > 150:
                bg |= plab == i
    alpha = np.where(bg, 0.0, 1.0).astype(np.float32)
    # a soft 3 px edge: inside the band next to the background, alpha follows the distance from the key colour
    band = ndimage.binary_dilation(bg, iterations=3) & ~bg
    soft = np.clip((d - 45) / 90, 0, 1)
    alpha[band] = soft[band]
    # a soft global pass for small enclosed pockets (the gaps between the menu squares, between DNA rungs): anything
    # still close to the key colour fades out (purple art is further than 120 from the key and is left alone)
    pocket = (d < 120) & ~bg
    alpha[pocket] = np.minimum(alpha[pocket], np.clip((d[pocket] - 40) / 80, 0, 1))
    a = np.clip(alpha, 0.02, 1)[..., None]
    un = (rgb - (1 - a) * KEY) / a
    rgb = np.where((band | pocket)[..., None], np.clip(un, 0, 255), rgb)
    return np.dstack([rgb, alpha * 255]).astype(np.uint8)


def pieces(rgba, count):
    solid = rgba[..., 3] > 40
    solid = ndimage.binary_closing(solid, iterations=4)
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
    line = max(4, int(side * OUTLINE))
    full = side + 4 * line
    canvas = Image.new("RGBA", (full, full), (0, 0, 0, 0))
    canvas.paste(piece, ((full - piece.width) // 2, (full - piece.height) // 2), piece)
    # defringe: the outermost 2 px still carry some key colour (a pink rim showed between the art and the outline)
    canvas.putalpha(canvas.getchannel("A").filter(ImageFilter.MinFilter(5)))
    alpha = canvas.getchannel("A")
    grown = alpha.filter(ImageFilter.MaxFilter(2 * line + 1)).filter(ImageFilter.GaussianBlur(1.2)).point(lambda a: 255 if a > 110 else 0)
    grown = grown.filter(ImageFilter.GaussianBlur(0.9))
    edge = Image.new("RGBA", canvas.size, NAVY + (0,))
    edge.putalpha(grown)
    return Image.alpha_composite(edge, canvas).resize((SIZE, SIZE), Image.LANCZOS)


done = []
for sheet, names in SHEETS:
    path = os.path.join(HERE, sheet)
    if not os.path.exists(path):
        print("missing", sheet)
        continue
    rgba = key(Image.open(path))
    boxes, lab = pieces(rgba, len(names))
    assert len(boxes) == len(names), (sheet, len(boxes))
    for (x0, y0, x1, y1, i), name in zip(boxes, names):
        cut = rgba[y0:y1, x0:x1].copy()
        own = ndimage.binary_dilation(lab[y0:y1, x0:x1] == i, iterations=4)
        cut[..., 3] = np.where(own, cut[..., 3], 0)  # nothing from a neighbour
        icon = finish(Image.fromarray(cut, "RGBA"))
        icon.save(os.path.join(OUT, name + ".png"))
        done.append((name, icon))

cols = 6
rows = (len(done) + cols - 1) // cols
check = Image.new("RGB", (cols * 270, rows * 360), (30, 46, 74))
d = ImageDraw.Draw(check)
for n, (name, icon) in enumerate(done):
    x, y = (n % cols) * 270 + 7, (n // cols) * 360 + 6
    check.paste(icon, (x, y), icon)
    for k, (bg, edge) in enumerate((((36, 83, 124), (82, 134, 168)), ((232, 236, 244), (120, 130, 150)))):
        bx = x + 40 + k * 100
        d.rounded_rectangle([bx, y + 268, bx + 76, y + 344], 12, fill=bg, outline=edge, width=2)
        small = icon.resize((56, 56), Image.LANCZOS)
        check.paste(small, (bx + 10, y + 272), small)
check.save(os.path.join(OUT, "check_sheet.jpg"), quality=92)
print("ok", [n for n, _ in done])

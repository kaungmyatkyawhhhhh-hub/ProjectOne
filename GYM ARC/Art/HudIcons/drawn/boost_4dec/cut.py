# cut.py: cut the 4 Dec boost icon sheets (Gemini, flat MAGENTA or GREEN key) into 256 px icons with the navy halo
# outline of drawn/out/shop.png + trainers.png (same finish() as ../cut_icons.py).
#   python cut.py
# Pieces are assigned to grid cells by their CENTRE (Gemini's bolts/arrows/confetti are separate blobs), so every
# blob whose centre falls in a cell belongs to that cell's icon.
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
os.makedirs(OUT, exist_ok=True)
MAGENTA = (255, 0, 255)
GREEN = (0, 255, 0)
SHEETS = [  # file, key colour, cols, rows, names (row by row)
    ("sheetA_raw.png", MAGENTA, 4, 2, ["vip", "double_exp", "double_coins", "coin_boost", "server_boost", "max_boost", "add", "top_rank"]),
    ("sheetB_raw.png", GREEN, 4, 2, ["plus_crown", "launch_day", "rush_hour", "live_event", "server_update", "endless_stamina", "gift_lift", "liftoff_trophy"]),
    ("sheetC_raw.png", MAGENTA, 3, 1, ["items_v1", "stats_v1", "menu_v1"]),  # backpack/clipboard/tiles: replaced 4 Dec v2
    ("sheetE_raw.png", MAGENTA, 3, 1, ["items", "stats", "menu"]),  # gym duffel, bicep + tape, locker
    ("sheetD_raw.png", MAGENTA, 5, 1, ["nextgoal", "gift", "top", "daily", "settings"]),
]
NAVY = (16, 28, 45)
SIZE = 256
OUTLINE_PX = 3


def key(im, kc):
    rgb = np.asarray(im.convert("RGB"), dtype=np.float32)
    # Gemini's "#00FF00" comes out about (28,242,15): key on the sheet's real border colour
    K = np.median(np.concatenate([rgb[0], rgb[-1], rgb[:, 0], rgb[:, -1]]), axis=0)
    d = np.sqrt(((rgb - K) ** 2).sum(axis=2))
    lab, n = ndimage.label(d < 95)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]])))
    border.discard(0)
    bg = np.isin(lab, list(border))
    plab, pn = ndimage.label((d < 60) & ~bg)  # enclosed pockets (trophy handles, the infinity loop, the clock bells)
    if pn:
        sizes = ndimage.sum(np.ones_like(plab), plab, range(1, pn + 1))
        for i, s in enumerate(sizes, 1):
            if s > 60:
                bg |= plab == i
    alpha = np.where(bg, 0.0, 1.0).astype(np.float32)
    band = ndimage.binary_dilation(bg, iterations=3) & ~bg
    alpha[band] = np.clip((d - 45) / 90, 0, 1)[band]
    pocket = (d < 120) & ~bg
    alpha[pocket] = np.minimum(alpha[pocket], np.clip((d[pocket] - 40) / 80, 0, 1))
    a = np.clip(alpha, 0.02, 1)[..., None]
    un = (rgb - (1 - a) * K) / a
    rgb = np.where((band | pocket)[..., None], np.clip(un, 0, 255), rgb)
    # despill: the soft edge keeps a tint of the key; pull the key's dominant channel(s) down to the others
    edge = ndimage.binary_dilation(bg, iterations=5) & ~bg
    if kc == GREEN:
        lim = np.maximum(rgb[..., 0], rgb[..., 2])
        rgb[..., 1] = np.where(edge, np.minimum(rgb[..., 1], lim), rgb[..., 1])
    else:
        lim = rgb[..., 1] + 30
        for c in (0, 2):
            rgb[..., c] = np.where(edge & (rgb[..., 0] > lim) & (rgb[..., 2] > lim), np.minimum(rgb[..., c], lim + 40), rgb[..., c])
    return np.dstack([rgb, alpha * 255]).astype(np.uint8)


def finish(piece):
    # 4 Dec v2 (owner: "the outline ... are so much"): scale the object into 256 px first, then a THIN navy ring
    # (OUTLINE_PX at 256) grown from the alpha with a round kernel. Holes bigger than the ring stay open.
    piece = piece.copy()
    piece.putalpha(piece.getchannel("A").filter(ImageFilter.MinFilter(3)))  # defringe 1 px at source size
    inner = SIZE - 2 * (OUTLINE_PX + 4)
    k = inner / max(piece.size)
    sm = piece.resize((max(1, round(piece.width * k)), max(1, round(piece.height * k))), Image.LANCZOS)
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    canvas.paste(sm, ((SIZE - sm.width) // 2, (SIZE - sm.height) // 2), sm)
    a = np.asarray(canvas.getchannel("A"), dtype=np.float32) / 255
    r = OUTLINE_PX
    yy, xx = np.mgrid[-r - 1:r + 2, -r - 1:r + 2]
    disk = (xx ** 2 + yy ** 2) <= (r + 0.5) ** 2
    ring = ndimage.grey_dilation(a, footprint=disk)
    ring = np.asarray(Image.fromarray((ring * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.6)))
    edge = Image.new("RGBA", canvas.size, NAVY + (0,))
    edge.putalpha(Image.fromarray(ring))
    return Image.alpha_composite(edge, canvas)


def cut_sheet(path, kc, cols, rows, names):
    rgba = key(Image.open(path), kc)
    h, w = rgba.shape[:2]
    solid = rgba[..., 3] > 40
    lab, n = ndimage.label(solid)
    cells = {}
    for i, sl in enumerate(ndimage.find_objects(lab), 1):
        ys, xs = np.where(lab[sl] == i)
        if len(ys) < 120:  # specks
            continue
        cy, cx = ys.mean() + sl[0].start, xs.mean() + sl[1].start
        c = min(int(cx / w * cols), cols - 1) + cols * min(int(cy / h * rows), rows - 1)
        cells.setdefault(c, []).append(i)
    icons = []
    for c, name in enumerate(names):
        own = np.isin(lab, cells.get(c, []))
        own = ndimage.binary_dilation(own, iterations=3)
        ys, xs = np.where(own)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        cut = rgba[y0:y1, x0:x1].copy()
        cut[..., 3] = np.where(own[y0:y1, x0:x1], cut[..., 3], 0)
        icon = finish(Image.fromarray(cut, "RGBA"))
        icon.save(os.path.join(OUT, name + ".png"))
        icons.append((name, icon))
    return icons


done = []
for sheet, kc, cols, rows, names in SHEETS:
    p = os.path.join(HERE, sheet)
    if os.path.exists(p):
        done += cut_sheet(p, kc, cols, rows, names)

# preview: dark navy, the two style references first, each icon at 128 px with a 28 px and a 48 px copy under it
ref = [(n, Image.open(os.path.join(HERE, "..", "out", n + ".png")).convert("RGBA")) for n in ("shop", "trainers")] + [(n + "_thin", Image.open(os.path.join(OUT, n + "_thin.png")).convert("RGBA")) for n in ("shop", "trainers") if os.path.exists(os.path.join(OUT, n + "_thin.png"))]
allp = ref + [x for x in done if not x[0].endswith("_v1")]
cols = 8
rows = (len(allp) + cols - 1) // cols
pv = Image.new("RGB", (cols * 160 + 20, rows * 230 + 20), (18, 28, 48))
d = ImageDraw.Draw(pv)
for k, (name, icon) in enumerate(allp):
    x, y = 20 + (k % cols) * 160, 20 + (k // cols) * 230
    if k < len(ref):
        d.rectangle([x - 6, y - 6, x + 134, y + 200], outline=(90, 110, 150), width=2)
    big = icon.resize((128, 128), Image.LANCZOS)
    pv.paste(big, (x, y), big)
    for s, ox in ((28, 20), (48, 64)):
        sm = icon.resize((s, s), Image.LANCZOS)
        d.rounded_rectangle([ox + x - 4, y + 140 - 4, ox + x + s + 4, y + 140 + s + 4], 8, fill=(36, 54, 88))
        pv.paste(sm, (ox + x, y + 140), sm)
    d.text((x, y + 196), name, fill=(200, 210, 230))
pv.save(os.path.join(HERE, "preview.png"))
print("ok", [n for n, _ in done])

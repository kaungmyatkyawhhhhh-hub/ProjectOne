# Winter Shop item icons (8 Dec 2026, worker winter-icons). Style of card6/NorthStar.png and the aura portraits:
# our buff avatar, square 512, dark lit backdrop in the item's bg colour, soft glow in the item's colour behind him,
# round vignette. Input raw/<id>_b.jpg + raw/<id>_w.jpg (same frame on a black / white backdrop) and raw/plate_b/_w.jpg.
# Output out/<id>_render.png (the clean render, given to the Gemini enhance pass) .
import sys, numpy as np
from PIL import Image, ImageFilter

ITEMS = {  # id: (item colour, backdrop colour) from Config.Advent
    "SantaHat": ("#E8343C", "#4B1924"),
    "Gingerbread": ("#B9743E", "#50301A"),
    "FrostTitan": ("#7FD4FF", "#142E49"),
    "FrostScarf": ("#9FE3FF", "#17324A"),
    "BlizzardCrown": ("#7FD4FF", "#2A2140"),
}
hexc = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32)
ld = lambda p: np.asarray(Image.open(p).convert("RGB")).astype(np.float32)


def layer(id_):
    B, Wt = ld(f"raw/{id_}_b.jpg"), ld(f"raw/{id_}_w.jpg")
    PB, PW = ld("raw/plate_b.jpg"), ld("raw/plate_w.jpg")
    span = np.maximum((PW - PB).mean(axis=2), 30)
    a = np.clip(1 - (Wt - B).mean(axis=2) / span, 0, 1)
    a = np.clip((a - 0.06) / 0.94, 0, 1)
    rgb = np.clip((B - (1 - a)[..., None] * PB) / np.maximum(a, 0.02)[..., None], 0, 255)
    return rgb, a


def backdrop(col, bg, S=512):
    y, x = np.mgrid[0:S, 0:S].astype(np.float32)
    c, b = hexc(col), hexc(bg)
    d = np.hypot((x - S / 2) / (S * 0.62), (y - S * 0.42) / (S * 0.62))
    base = b * np.clip(1.25 - d * 0.9, 0.25, 1.25)[..., None]
    g = np.clip(1 - np.hypot((x - S / 2) / (S * 0.36), (y - S * 0.40) / (S * 0.36)), 0, 1) ** 1.6
    base = base + c * g[..., None] * 0.85
    vig = np.clip(1 - np.clip(d - 0.55, 0, 1) * 1.3, 0.18, 1)
    return np.clip(base * vig[..., None], 0, 255)


def render(id_):
    rgb, a = layer(id_)
    ys, xs = np.where(a > 0.5)
    top, bot, l, r = ys.min(), ys.max(), xs.min(), xs.max()
    # frame: head-to-thigh, subject fills ~88% of the width (big read at 100 px)
    size = int(max(r - l, (bot - top) * 0.80) / 0.88)
    cx = (l + r) // 2
    y0 = max(0, top - int(size * 0.06))
    box = (cx - size // 2, y0, cx - size // 2 + size, y0 + size)
    im = Image.fromarray(np.dstack([rgb, a * 255]).astype(np.uint8), "RGBA").crop(box).resize((512, 512), Image.LANCZOS)
    col, bg = ITEMS[id_]
    out = Image.fromarray(backdrop(col, bg).astype(np.uint8), "RGB").convert("RGBA")
    # a soft rim of the item's colour round the body
    al = im.split()[3]
    rim = Image.new("RGBA", im.size, tuple(int(v) for v in hexc(col)) + (0,))
    rim.putalpha(al.filter(ImageFilter.GaussianBlur(10)).point(lambda v: int(v * 0.55)))
    out = Image.alpha_composite(out, rim)
    out = Image.alpha_composite(out, im)
    return out.convert("RGB")


if __name__ == "__main__":
    for i in (sys.argv[1:] or ITEMS):
        render(i).save(f"out/{i}_render.png")
        print(i, "ok")

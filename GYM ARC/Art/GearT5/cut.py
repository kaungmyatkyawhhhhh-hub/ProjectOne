"""Diamond gear tier icons (15 Dec 2026): key the magenta ChatGPT sheet, cut belt (left) / wraps (right), fit each like the
existing Champion icon (same bbox share of a 420 px square), preview next to the old tiers on dark and light."""
import numpy as np
from PIL import Image
from scipy import ndimage
src = np.asarray(Image.open("gear_diamond_v1.png").convert("RGB")).astype(float)
M = np.array([255, 0, 255.])
d = np.sqrt(((src - M) ** 2).sum(-1))
bg = ndimage.label(d < 90)[0]
border = set(np.unique(np.concatenate([bg[0], bg[-1], bg[:, 0], bg[:, -1]]))) - {0}
back = np.isin(bg, list(border))
a = np.where(back, np.clip((d - 45) / 110, 0, 1), 1.0)
a = np.minimum(a, np.where(d < 150, np.clip((d - 40) / 110, 0, 1), 1.0))
rgb = np.where(a[..., None] > 0.02, (src - (1 - a[..., None]) * M) / np.maximum(a[..., None], 0.02), 0)
rgba = np.dstack([np.clip(rgb, 0, 255), a * 255]).astype(np.uint8)
im = Image.fromarray(rgba)
def fit_like(piece, ref_path, out):
    ref = np.asarray(Image.open(ref_path).convert("RGBA"))[..., 3] > 20
    ys, xs = np.where(ref); rw, rh = np.ptp(xs) / ref.shape[1], np.ptp(ys) / ref.shape[0]
    p = piece.crop(piece.getbbox())
    s = min(rw * 420 / p.width, rh * 420 / p.height)
    p = p.resize((round(p.width * s), round(p.height * s)), Image.LANCZOS)
    c = Image.new("RGBA", (420, 420), (0, 0, 0, 0))
    c.paste(p, ((420 - p.width) // 2, (420 - p.height) // 2), p)
    c.save(out)
    return c
w = im.width
belt = fit_like(im.crop((0, 0, w // 2 + 20, im.height)), "ref/Belt_Champion.png", "Belt_Diamond.png")
wraps = fit_like(im.crop((w // 2 + 20, 0, w, im.height)), "ref/Wraps_Champion.png", "Wraps_Diamond.png")
names = ["Belt_Basic", "Belt_Pro", "Belt_Elite", "Belt_Champion", "Belt_Diamond", "Wraps_Basic", "Wraps_Pro", "Wraps_Elite", "Wraps_Champion", "Wraps_Diamond"]
for bgc, tag in (((20, 24, 40), "dark"), ((235, 235, 240), "light")):
    s = Image.new("RGB", (5 * 180, 2 * 180), bgc)
    for i, n in enumerate(names):
        p = Image.open(n + ".png" if "Diamond" in n else "ref/" + n + ".png").convert("RGBA").resize((170, 170))
        s.paste(p, ((i % 5) * 180 + 5, (i // 5) * 180 + 5), p)
    s.save(f"preview_{tag}.png")
print("ok")

# (pass 2) the old icons carry a thin near-black outline (rgb ~10,8,8, ~3 px at 420): add the same ring under the art
yy, xx = np.mgrid[-3:4, -3:4]; disk = (xx ** 2 + yy ** 2) <= 9
for n in ("Belt_Diamond", "Wraps_Diamond"):
    p = np.asarray(Image.open(n + ".png").convert("RGBA")).astype(float)
    al = p[..., 3] / 255
    ring = ndimage.grey_dilation(al, footprint=disk)
    out = np.zeros_like(p)
    out[..., :3] = p[..., :3] * al[..., None] + np.array([10, 8, 8.]) * (1 - al[..., None])
    out[..., 3] = np.maximum(al, ring) * 255
    Image.fromarray(out.clip(0, 255).astype(np.uint8)).save(n + ".png")
for bgc, tag in (((20, 24, 40), "dark"), ((235, 235, 240), "light")):
    s = Image.new("RGB", (5 * 180, 2 * 180), bgc)
    for i, n in enumerate(names):
        p = Image.open(n + ".png" if "Diamond" in n else "ref/" + n + ".png").convert("RGBA").resize((170, 170))
        s.paste(p, ((i % 5) * 180 + 5, (i // 5) * 180 + 5), p)
    s.save(f"preview_{tag}.png")
print("outlined")

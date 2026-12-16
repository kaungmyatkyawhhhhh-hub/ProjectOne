"""GYM ARC wordmark v2 (17 Dec, owner: "we can change our logo style, game is in beta").
Why v2: blind reviews of v1 (chrome_logo.py) said "stock chrome text preset": a hard dark horizon across every letter
(80s chrome), a pillow bevel, bright points where the bevel met at inner corners, a wide GYM-ARC gap.
v2 = one coherent light (key top-left), a narrow FLAT 45-degree chamfer (planar facets, like a machined badge), a satin
brushed face with a soft gradient (no horizon line), a tight word gap.
Usage: python logo_v2.py <letters: owner|bahn> <material: metal|flat> <out.png>
"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

LETTERS, MAT, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
UP = 3
OWNER = r"C:/Users/kaung/Downloads/gym_arc_ui_3d_icons/logo.png"


def owner_masks():
    src = Image.open(OWNER).convert("RGBA")
    src = src.resize((src.width * UP, src.height * UP), Image.LANCZOS)
    a = np.asarray(src).astype(np.float32) / 255.0
    lum = a[..., :3].mean(-1)
    red = (a[..., 0] - a[..., 1]) > 0.25
    face = (a[..., 3] > 0.5) & ((lum > 0.72) | red)
    face = ndimage.binary_opening(face, iterations=2)
    W = face.shape[1]
    cut = int(W * 0.52)
    gym, arc = face.copy(), face.copy()
    gym[:, cut:] = False
    arc[:, :cut] = False
    return gym, arc


def bahn_masks():
    f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", 300 * UP)
    f.set_variation_by_name("Bold Condensed")
    track = 22 * UP  # letter spacing

    def word(text):
        widths = [f.getbbox(ch)[2] - f.getbbox(ch)[0] for ch in text]
        Wd = sum(widths) + track * (len(text) - 1) + 40 * UP
        img = Image.new("L", (Wd, 420 * UP), 0)
        d = ImageDraw.Draw(img)
        x = 20 * UP
        for ch, w in zip(text, widths):
            d.text((x - f.getbbox(ch)[0], 40 * UP), ch, font=f, fill=255)
            x += w + track
        return np.asarray(img) > 127

    return word("GYM"), word("ARC")


gym, arc = owner_masks() if LETTERS == "owner" else bahn_masks()


def crop(m):
    ys, xs = np.where(m)
    return m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


g, r = crop(gym), crop(arc)
Hh = max(g.shape[0], r.shape[0])
gap = int(Hh * 0.36)  # (v1's gap was ~0.75 of the letter height)
pad = 14 * UP
H = Hh + pad * 2
W = g.shape[1] + gap + r.shape[1] + pad * 2
face = np.zeros((H, W), bool)
isArc = np.zeros((H, W), bool)
face[pad + Hh - g.shape[0]:pad + Hh, pad:pad + g.shape[1]] |= g
x0 = pad + g.shape[1] + gap
face[pad + Hh - r.shape[0]:pad + Hh, x0:x0 + r.shape[1]] |= r
isArc[:, x0 - gap // 2:] = True

d = ndimage.distance_transform_edt(face)
yy = (np.arange(H)[:, None] - pad) / Hh  # 0 top of the letters .. 1 bottom
yy = np.repeat(yy, W, 1)
rng = np.random.default_rng(11)

if MAT == "metal":
    B = 7 * UP  # chamfer width (review: ~4% of the letter height): narrow, planar (a linear ramp = flat facets, sharp mitres; no pillow, no peaks)
    h = np.minimum(d, B).astype(np.float32)
    h = ndimage.gaussian_filter(h, 0.5 * UP)
    gy, gx = np.gradient(h)
    n = np.dstack([-gx, -gy, np.ones_like(h)])
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    L = np.array([-0.45, -0.75, 0.48]); L /= np.linalg.norm(L)  # one key light, top-left (image y is down)
    V = np.array([0, 0, 1.0])
    Hv = (L + V); Hv /= np.linalg.norm(Hv)
    ndl = np.clip((n * L).sum(-1), 0, 1)
    ndh = np.clip((n * Hv).sum(-1), 0, 1)
    flat = n[..., 2] > 0.995
    # the face: satin brushed steel, a soft gradient (lighter top) and one wide soft diagonal sheen, never a hard band
    sheen = np.exp(-(((np.arange(W)[None, :] / W) - 0.30 - yy * 0.25) / 0.22) ** 2)
    base = 0.62 + 0.20 * (1 - yy) + 0.12 * sheen
    streak = rng.normal(0, 1, (H, 1)).repeat(W, 1) * 0.7 + rng.normal(0, 1, (H, W)) * 0.3
    streak = ndimage.gaussian_filter1d(streak, 30 * UP, axis=1)
    streak = ndimage.gaussian_filter1d(streak, 0.5 * UP, axis=0)
    faceval = base + streak * 0.045
    # the chamfer: lit by the same key: lit facets go near-white (a polished edge), shaded ones go dark
    chamval = 0.10 + 0.55 * ndl + 0.9 * ndh ** 40
    val = np.where(flat, faceval, chamval).astype(np.float32)
    silver = np.dstack([val * 0.96, val * 0.98, val * 1.02])
    # ARC: deep red anodised metal, same light; polished edges keep a warm white
    spec = np.clip(ndh ** 40 * 0.9, 0, 1)[..., None] * (~flat)[..., None]
    # (review: a brighter red, #E0201B face, #8A0F0C on the shaded chamfer, so ARC glows over the dim gym)
    lit = np.clip(val / 0.9, 0, 1.1)[..., None]
    redface = np.where(flat[..., None], np.array([0.878, 0.125, 0.106]) * (0.78 + 0.28 * lit),
                       np.array([0.541, 0.059, 0.047]) * (0.6 + 0.9 * lit))
    redcol = redface * (1 - spec) + np.dstack([val, val * 0.86, val * 0.80]) * spec
    col = np.where(isArc[..., None], redcol, silver)
    # (review) a bright 1-px top edge on every letter
    topedge = face & ~np.roll(face, UP, axis=0)
    col = col + ndimage.gaussian_filter(topedge.astype(np.float32), 0.4 * UP)[..., None] * 0.55
else:
    # flat sports wordmark: white GYM / red ARC, a gentle top-down gradient, a 1-px bright top edge, no bevel
    top = np.clip(1 - yy, 0, 1)
    white = np.dstack([0.90 + 0.10 * top] * 3)
    redc = np.dstack([0.78 + 0.16 * top, 0.13 + 0.06 * top, 0.12 + 0.05 * top])
    col = np.where(isArc[..., None], redc, white)
    edge = (d > 0) & (d < 1.6 * UP)
    upward = np.roll(~face, 2 * UP, axis=0) & edge  # edges with empty space above them
    col = col + upward[..., None] * 0.08

col = np.clip(col, 0, 1)
af = ndimage.gaussian_filter(face.astype(np.float32), 0.7 * UP)
img = Image.fromarray((np.dstack([col, af]) * 255).astype(np.uint8), "RGBA")
img = img.crop(img.getbbox())
c = Image.new("RGBA", (img.width + 16 * UP, img.height + 16 * UP), (0, 0, 0, 0))
c.alpha_composite(img, (8 * UP, 8 * UP))
final = c.resize((1024, round(c.height * 1024 / c.width)), Image.LANCZOS)
final.save(OUT)
prev = Image.new("RGBA", (1400, 560), (0, 0, 0, 255))
prev.alpha_composite(final, ((1400 - final.width) // 2, (560 - final.height) // 2))
prev.convert("RGB").save(OUT.replace(".png", "_black.jpg"), quality=92)
print(OUT, final.size)

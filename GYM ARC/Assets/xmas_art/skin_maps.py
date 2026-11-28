# Christmas skins v2 (29 Nov): colour / normal / roughness maps for Alter_FrostTitan and Alter_Gingerbread made from their own
# Gemini art, so the bumps match the pattern (v1 reused the Frost / Clay normal maps). Seamless, then L = 2x2, T = 4x4 in 1024.
# Run: python skin_maps.py  -> maps/<skin>_<L|T>_<color|normal|rough>.png
import os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "maps")
os.makedirs(OUT, exist_ok=True)
ICING = 0


def load(name):
    return np.asarray(Image.open(os.path.join(HERE, name)).convert("RGB").resize((512, 512), Image.LANCZOS), np.float32) / 255


def seamless(a):
    # cross-fade with the half-shifted copy: the shifted copy has no seam at the border, the original none in the middle
    n = a.shape[0]
    r = np.abs(np.linspace(-1, 1, n))
    w = np.clip((1 - np.maximum.outer(r, r)) * 3, 0, 1)
    w = w[..., None] if a.ndim == 3 else w
    return a * w + np.roll(a, (n // 2, n // 2), (0, 1)) * (1 - w)


def blur(a, s):
    return gaussian_filter(a, s, mode="wrap")


def norm01(a):
    lo, hi = np.percentile(a, 1), np.percentile(a, 99)
    return np.clip((a - lo) / (hi - lo), 0, 1)


def lerp(c1, c2, t):
    c1, c2 = np.array(c1, np.float32) / 255, np.array(c2, np.float32) / 255
    return c1 + (c2 - c1) * t[..., None]


def normal_map(h, strength):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5
    n = np.dstack([-dx * strength, dy * strength, np.ones_like(h)])  # OpenGL style (+Y up), what Roblox reads
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return n * 0.5 + 0.5


def frost(a):
    L = a @ np.array([0.3, 0.59, 0.11], np.float32)
    # (review W5: "lighten the base 15-20%", "thinner, sharper cracks: some areas look like flowing water")
    cracks = norm01(np.clip(L - blur(L, 5), 0, None)) ** 1.8
    t = norm01(blur(L, 2.5))
    col = lerp((18, 54, 122), (74, 152, 220), t ** 1.3)
    col += (lerp((0, 0, 0), (120, 90, 40), t ** 5))  # pale frosted tops
    col = col * (1 - cracks[..., None] * 0.85) + lerp((0, 0, 0), (150, 245, 255), cracks) * 0.85
    h = blur(t, 1.5) - cracks * 0.35
    rough = 0.16 + 0.28 * (1 - t) - 0.08 * cracks
    return np.clip(col, 0, 1), normal_map(h, 9), np.clip(rough, 0, 1)


def ginger(a):
    L = a @ np.array([0.3, 0.59, 0.11], np.float32)
    speck = np.clip((L - 0.8) * 6, 0, 1)  # the sugar specks in the art
    base = norm01(blur(L, 1.2) * (1 - speck) + blur(L, 6) * speck)
    mott = norm01(blur(L, 14))
    t = np.clip(base * 0.8 + mott * 0.2, 0, 1)  # (v2a: 0.45 mottling read as dirt patches)
    # (v2d, review W5: v2c "fried chicken" / "wet soil": finer, even golden bake, dark patches -40%, matte)
    t = 0.55 + (blur(t, 2) - 0.5) * 0.45
    col = lerp((150, 88, 42), (206, 138, 72), np.clip(t, 0, 1))
    crumb = norm01(blur(L, 0.6) - blur(L, 2.0))
    col *= (0.93 + 0.07 * crumb)[..., None]
    col = col * (1 - speck[..., None]) + lerp((0, 0, 0), (250, 236, 214), speck)
    # icing: one wavy piped line per tile (6 waves, so it wraps). OFF: the body UVs aren't rings round the limbs, so in game
    # it broke into random white smears (29 Nov). Kept for a later mesh-side icing ring.
    n = L.shape[0]
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
    wave = n / 2 + n * 0.035 * np.sin(xx / n * 2 * np.pi * 6)
    d = np.abs(yy - wave)
    icing = np.clip((n * 0.016 - d) / 2.0, 0, 1) * ICING
    tube = np.sqrt(np.clip(1 - (d / (n * 0.018)) ** 2, 0, 1)) * ICING  # rounded piping profile
    col = col * (1 - icing[..., None]) + lerp((0, 0, 0), (250, 244, 232), icing) * (0.85 + 0.15 * tube)[..., None]
    h = crumb * 0.35 + blur(t, 8) * 0.3 + speck * 0.5 + tube * 1.6
    rough = 0.88 - 0.05 * crumb - 0.3 * speck - 0.4 * icing
    return np.clip(col, 0, 1), normal_map(h, 3.5), np.clip(rough, 0, 1)


def save(a, name, repeat):
    img = np.tile(a, (repeat, repeat, 1) if a.ndim == 3 else (repeat, repeat))
    img = Image.fromarray((np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8)).resize((1024, 1024), Image.LANCZOS)
    img.save(os.path.join(OUT, name))


for skin, src, fn in (("frosttitan", "frost_titan_ice_gemini.png", frost), ("gingerbread", "gingerbread_skin_gemini.png", ginger)):
    a = seamless(load(src))
    col, nrm, rough = fn(a)
    for part, rep in (("L", 2), ("T", 4)):
        save(col, f"{skin}_{part}_color.png", rep)
        save(nrm, f"{skin}_{part}_normal.png", rep)
        save(rough, f"{skin}_{part}_rough.png", rep)
    # self-check: the tile wraps (edge columns / rows close in value)
    assert np.abs(col[:, 0] - col[:, -1]).mean() < 0.08 and np.abs(col[0] - col[-1]).mean() < 0.08, skin
print("ok")

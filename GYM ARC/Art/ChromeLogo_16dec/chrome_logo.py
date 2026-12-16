"""GYM ARC chrome wordmark (16 Dec, owner: "for loading screen, we should do like silvers gym").
Our own logo (Downloads/gym_arc_ui_3d_icons/logo.png, white GYM + red ARC) re-lit as polished / brushed chrome:
  letter mask (drop shadow removed) -> bevelled height field (distance transform) -> normals -> reflection of a
  studio environment (bright soft top, hard dark horizon just under the middle, a lit floor, two vertical light
  strips) -> fine horizontal brushed streaks -> a thin bright rim. GYM = neutral silver, ARC = silver with a red cast.
Out: chrome_logo.png (1024 wide, transparent) + preview_black.png.
"""
import sys
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

SRC = sys.argv[1] if len(sys.argv) > 1 else r"C:/Users/kaung/Downloads/gym_arc_ui_3d_icons/logo.png"
OUT = sys.argv[2] if len(sys.argv) > 2 else "chrome_logo.png"
UP = 3  # work at 3x, then scale down (smooth bevels)

src = Image.open(SRC).convert("RGBA")
src = src.resize((src.width * UP, src.height * UP), Image.LANCZOS)
a = np.asarray(src).astype(np.float32) / 255.0
rgb, alpha = a[..., :3], a[..., 3]
lum = rgb.mean(-1)
red = (rgb[..., 0] - rgb[..., 1]) > 0.25
face = (alpha > 0.5) & ((lum > 0.72) | red)          # the letter faces; the grey drop shadow is dropped
face = ndimage.binary_opening(face, iterations=2)
H, W = face.shape
isArc = np.zeros_like(face)
isArc[:, int(W * 0.52):] = True                     # GYM | ARC split (the gap sits at ~52% of the width)

# bevelled height: a rounded ridge over the first BEV px from the edge, flat on the face
BEV = 15 * UP
d = ndimage.distance_transform_edt(face)
t = np.clip(d / BEV, 0, 1)
h = np.sqrt(1 - (1 - t) ** 2) * BEV * 0.9
h = ndimage.gaussian_filter(h, 1.2 * UP)
gy, gx = np.gradient(h)
n = np.dstack([-gx, -gy, np.ones_like(h) * 1.0])
n /= np.linalg.norm(n, axis=-1, keepdims=True)

# reflection of a view straight on (v = 0,0,1): r = 2(n.v)n - v
rx, ry, rz = 2 * n[..., 2] * n[..., 0], 2 * n[..., 2] * n[..., 1], 2 * n[..., 2] * n[..., 2] - 1

# the face reads the environment by its height on the letter (flat faces) + the reflection (bevels)
rows = np.arange(H)[:, None].repeat(W, 1).astype(np.float32)
ys, xs = np.where(face)
top, bot = ys.min(), ys.max()
v = (rows - top) / max(1, bot - top)                 # 0 at the top of the letters, 1 at the bottom
v = np.clip(v + ry * 0.55, -0.4, 1.4)                # bevels tilt the lookup (up-facing edges see the sky)

def env(v):
    """vertical studio chrome: bright soft sky -> a hard dark horizon at 0.54 -> a lit floor"""
    # (round 2: more contrast, like polished chrome: a thin dark reflection near the top, a bright sky, a hard black
    # horizon, a dim floor rising to a bright bounce at the bottom edge)
    k = [(-0.4, 0.95), (0.0, 1.0), (0.07, 0.92), (0.13, 0.50), (0.20, 0.88), (0.42, 0.80), (0.535, 0.62),
         (0.545, 0.04), (0.70, 0.16), (0.90, 0.42), (1.0, 0.70), (1.4, 0.75)]
    xs_, ys_ = zip(*k)
    return np.interp(v, xs_, ys_).astype(np.float32)

val = env(v)
# two vertical light strips reflected on the bevels (studio softboxes), and a soft specular on edges facing the key
strip = np.exp(-((rx - 0.45) / 0.10) ** 2) + 0.7 * np.exp(-((rx + 0.55) / 0.12) ** 2)
edge = 1 - n[..., 2]                                  # 0 on flat faces, up to ~1 on steep bevels
val = val * (1 - 0.35 * edge) + strip * edge * 0.9
key = np.clip(-n[..., 0] * 0.6 - n[..., 1] * 0.8, 0, 1) ** 3          # top-left facing bevels catch the key light
val += key * 0.55

# brushed steel: fine horizontal streaks, stronger on the flat faces
rng = np.random.default_rng(7)
streak = rng.normal(0, 1, (H, 1)).repeat(W, 1) * 0.6 + rng.normal(0, 1, (H, W)) * 0.4
streak = ndimage.gaussian_filter1d(streak, 18 * UP, axis=1)
streak = ndimage.gaussian_filter1d(streak, 0.6 * UP, axis=0)
val += streak * 0.06 * (1 - edge)
val = np.clip(val, 0, 1.15)

# colour: cool neutral silver; ARC carries a red cast (its brand colour) mostly in the dark band and floor
silver = np.dstack([val * 0.97, val * 0.99, val * 1.03])
# (round 2: the 0.6-green cast read salmon pink) ARC = a deep red chrome: dark band near black-red, highlights going
# to a hot pale red-white only at the very top of the range
hot = np.clip((val - 0.80) / 0.35, 0, 1)[..., None]
redcast = np.dstack([0.08 + val * 0.95, val * 0.16, val * 0.15]) * (1 - hot) + np.dstack([val, val * 0.78, val * 0.74]) * hot
col = np.where(isArc[..., None], redcast, silver)
# a thin bright rim just inside the outline (polished edge) and a faint dark line on the outer edge
rim = ((d > 0.5 * UP) & (d < 2.0 * UP)).astype(np.float32)
rim = ndimage.gaussian_filter(rim, 0.6 * UP) * np.clip(-n[..., 1] * 1.5 + 0.3, 0, 1)
col = col + rim[..., None] * 0.35
col = np.clip(col, 0, 1)

# alpha: the face, antialiased
af = ndimage.gaussian_filter(face.astype(np.float32), 0.7 * UP)
out = np.dstack([col, af])
img = Image.fromarray((out * 255).astype(np.uint8), "RGBA")
img = img.crop(img.getbbox())
pad = 8 * UP
canvas = Image.new("RGBA", (img.width + pad * 2, img.height + pad * 2), (0, 0, 0, 0))
canvas.alpha_composite(img, (pad, pad))
final = canvas.resize((1024, round(canvas.height * 1024 / canvas.width)), Image.LANCZOS)
final.save(OUT)
prev = Image.new("RGBA", (1400, 600), (0, 0, 0, 255))
prev.alpha_composite(final, ((1400 - final.width) // 2, (600 - final.height) // 2))
prev.convert("RGB").save(OUT.replace(".png", "_preview_black.png"))
print(final.size)

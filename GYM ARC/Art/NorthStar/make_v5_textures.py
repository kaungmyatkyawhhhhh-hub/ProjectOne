# NorthStar v5 LIGHT textures (8 Dec 2026, owner: "in bladeball u see those crazy vfx ... in our gym arc it just look like
# parts and not vfx"). White on transparent, tinted in game; alpha carries the shape (LightEmission 1 = additive glow).
#   ns5_flare  : the North Star itself as light: hot core, 4 long rays (top/bottom longest), 4 short diagonals, soft halo
#   ns5_ribbon : the orbit path / spiral ribbons (Beam + Trail): bright thin core line, soft falloff, stardust, tiles along X
#   ns5_ground : the ground glow under the feet: soft outer ring, thin inner ring, 8 tick glints, faint fill
import numpy as np
from PIL import Image

rng = np.random.default_rng(8)


def save(alpha, name):
    a = np.clip(alpha, 0, 1)
    img = np.zeros(a.shape + (4,), np.uint8)
    img[..., :3] = 255
    img[..., 3] = (a * 255).astype(np.uint8)
    Image.fromarray(img, "RGBA").save(f"textures/{name}.png")


# flare
N = 512
y, x = np.mgrid[0:N, 0:N].astype(np.float32)
dx, dy = (x - (N - 1) / 2) / (N / 2), (y - (N - 1) / 2) / (N / 2)
r = np.sqrt(dx * dx + dy * dy)
th = np.arctan2(dy, dx)


def ray(angle, length, width):
    # distance along / across a ray through the centre
    ca, sa = np.cos(angle), np.sin(angle)
    along = np.abs(dx * ca + dy * sa)
    across = np.abs(-dx * sa + dy * ca)
    taper = np.clip(1 - along / length, 0, 1)
    return np.exp(-(across / (width * (0.15 + 0.85 * taper))) ** 2) * taper ** 1.6


fl = np.exp(-(r / 0.07) ** 2) + 0.45 * np.exp(-(r / 0.2) ** 2) + 0.18 * np.exp(-(r / 0.45) ** 2)
fl += ray(np.pi / 2, 0.98, 0.035) + 0.9 * ray(0, 0.72, 0.03)
for a in (np.pi / 4, 3 * np.pi / 4):
    fl += 0.55 * ray(a, 0.42, 0.025)
fl *= np.clip((1 - r) / 0.08, 0, 1)
save(fl, "ns5_flare")

# ribbon (tileable along X)
W, H = 512, 128
y, x = np.mgrid[0:H, 0:W].astype(np.float32)
v = (y - (H - 1) / 2) / (H / 2)
rb = np.exp(-(v / 0.08) ** 2) + 0.45 * np.exp(-(v / 0.38) ** 2)
for _ in range(26):
    px, py, s = rng.uniform(0, W), rng.normal(0, H * 0.18), rng.uniform(1.2, 2.6)
    for off in (-W, 0, W):
        rb += 0.8 * np.exp(-(((x - px - off) / s) ** 2 + ((y - (H - 1) / 2 - py) / s) ** 2))
rb *= np.clip((1 - np.abs(v)) / 0.15, 0, 1)
save(rb, "ns5_ribbon")

# ground
y, x = np.mgrid[0:N, 0:N].astype(np.float32)
dx, dy = (x - (N - 1) / 2) / (N / 2), (y - (N - 1) / 2) / (N / 2)
r = np.sqrt(dx * dx + dy * dy)
th = np.arctan2(dy, dx)
gr = 0.85 * np.exp(-((r - 0.8) / 0.03) ** 2) + 0.3 * np.exp(-((r - 0.8) / 0.12) ** 2)
gr += 0.6 * np.exp(-((r - 0.52) / 0.018) ** 2)
gr += 0.22 * np.exp(-(r / 0.55) ** 2)
for k in range(8):
    a = k * np.pi / 4
    tx, ty = 0.8 * np.cos(a), 0.8 * np.sin(a)
    gr += 1.0 * np.exp(-(((dx - tx) / 0.035) ** 2 + ((dy - ty) / 0.035) ** 2))
gr *= np.clip((1 - r) / 0.06, 0, 1)
save(gr * 0.9, "ns5_ground")
print("ok")

# Candy Cane aura art set (7 Dec 2026, WINTER LIFTS Saturday wave 1). Our own textures, same layout as the other
# aura sets (Config/ArtIds.Auras: particle / ring / wisp, each an _alpha (coloured, alpha) + _add (on black) pair).
# particle = a peppermint swirl, ring = a red-white striped ring, wisp = a striped candy ribbon curl. Seeded, 256 px.
import numpy as np
from PIL import Image, ImageFilter
S = 256
RED = np.array([232, 36, 48], np.float32); WHITE = np.array([255, 250, 248], np.float32)
y, x = np.mgrid[0:S, 0:S].astype(np.float32)
cx = cy = (S - 1) / 2
r = np.hypot(x - cx, y - cy) / (S / 2); th = np.arctan2(y - cy, x - cx)
def smooth(e0, e1, v): t = np.clip((v - e0) / (e1 - e0), 0, 1); return t * t * (3 - 2 * t)
def save(name, rgb, a):
    a = np.clip(a, 0, 1)
    Image.fromarray(np.dstack([np.clip(rgb, 0, 255), a * 255]).astype(np.uint8), "RGBA").save(f"{name}_alpha.png")
    Image.fromarray(np.clip(rgb * a[..., None], 0, 255).astype(np.uint8), "RGB").save(f"{name}_add.png")
def glow(mask, rad, col):
    g = np.asarray(Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(rad))).astype(np.float32) / 255
    return g
# PARTICLE: peppermint swirl (8 wedges twisted into a spiral), white highlight, soft red glow
disc = 1 - smooth(0.70, 0.74, r)
sw = np.sin(8 * (th + 2.2 * r)) > 0
rgb = np.where(sw[..., None], RED, WHITE)
rgb = rgb * (1 - 0.18 * smooth(0.5, 0.72, r))[..., None]          # edge shade
hl = np.exp(-(((x - cx + 30) / 26) ** 2 + ((y - cy + 34) / 16) ** 2)) * 0.55
rgb = rgb + (255 - rgb) * hl[..., None]
rim = smooth(0.66, 0.70, r) * (1 - smooth(0.72, 0.75, r))
rgb = rgb * (1 - rim[..., None]) + RED * 0.75 * rim[..., None]
g = glow(disc, 12, RED) * 0.65
a = np.maximum(disc, g)
rgb = rgb * disc[..., None] + RED[None, None] * (1 - disc)[..., None]
save("candy_particle", rgb, a)
# RING: a striped ring (diagonal candy stripes round it), soft glow both sides
band = smooth(0.62, 0.66, r) * (1 - smooth(0.82, 0.86, r))
st = np.sin(14 * th + 18 * r) > 0
rgb = np.where(st[..., None], RED, WHITE)
g = glow(band, 10, RED) * 0.6
a = np.maximum(band, g)
rgb = rgb * band[..., None] + RED[None, None] * (1 - band)[..., None]
save("candy_ring", rgb, a)
# WISP: a rising candy ribbon (an S-curl), stripes across it, fading at both ends
t = np.linspace(0, 1, 400)
px = cx + 52 * np.sin(t * 2.6 * np.pi) * (0.4 + 0.6 * t); py = S - 14 - t * (S - 28)
mask = np.zeros((S, S), np.float32); stripe = np.zeros((S, S), np.float32)
for i, (u, v) in enumerate(zip(px, py)):
    w = 13 * (1 - 0.55 * t[i])
    d = np.hypot(x - u, y - v)
    m = 1 - smooth(w - 2, w, d)
    upd = m > mask
    mask = np.maximum(mask, m); stripe[upd] = (np.sin(t[i] * 40) > 0)
fade = smooth(0, 0.12, (S - y) / S) * (1 - smooth(0.8, 1, (S - y) / S))
mask *= fade
rgb = np.where(stripe[..., None] > 0.5, RED, WHITE)
g = glow(mask, 9, RED) * 0.55
a = np.maximum(mask, g)
rgb = rgb * mask[..., None] + RED[None, None] * (1 - mask)[..., None]
save("candy_wisp", rgb, a)
print("ok")

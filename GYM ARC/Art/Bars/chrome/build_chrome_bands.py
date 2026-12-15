# Baked chrome reflection bands for lathe UVs (u = 4 tiles around the bar, v = along it). Roblox has no indoor
# reflections (metal mirrors the hazy sky = flat pale), so the mirror look is painted: per quarter turn a dark
# floor reflection, a soft mid band, one hot light streak and a thin second streak. Neutral, a touch cool.
import numpy as np
from PIL import Image
W = 256
u = (np.arange(W) + 0.5) / W
def g(c, w): d = np.minimum(abs(u - c), 1 - abs(u - c)); return np.exp(-(d / w) ** 2)
v = 0.20 + 0.30 * g(0.50, 0.22) - 0.12 * g(0.05, 0.10) + 0.62 * g(0.62, 0.035) + 0.30 * g(0.30, 0.018) + 0.18 * g(0.86, 0.05)
v = np.clip(v, 0.06, 0.97)
cool = np.array([0.96, 0.98, 1.0])
img = np.tile((v[None, :, None] * cool[None, None, :]), (W, 1, 1))
Image.fromarray((img * 255 + 0.5).astype(np.uint8)).save("chrome_bands_c.png")
Image.fromarray(np.full((16, 16), int(0.35 * 255), np.uint8)).save("chrome_metal35.png")
print(v.min(), v.max(), v.mean())

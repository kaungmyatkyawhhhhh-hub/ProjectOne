# North Star stand v6: WHITE soft textures (Roblox tints them with Color, so they must be white + alpha).
# swirl.png  - soft spiral portal (white-hot core, wispy arms, alpha falls to 0 at the edge)
# glow.png   - soft round glow
# bolt.png   - wispy lightning strip for Beams (horizontal, 1024x128, alpha 0 top/bottom)
# spark.png  - 4-point sparkle with a soft halo
import numpy as np
from PIL import Image, ImageFilter
import os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "textures")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)

def save(a, name):
    a = np.clip(a, 0, 1)
    img = np.zeros(a.shape + (4,), np.uint8)
    img[..., :3] = 255
    img[..., 3] = (a * 255).astype(np.uint8)
    Image.fromarray(img, "RGBA").save(os.path.join(OUT, name))

N = 512
y, x = np.mgrid[-1:1:N * 1j, -1:1:N * 1j]
r = np.hypot(x, y)
th = np.arctan2(y, x)

# glow
save(np.exp(-(r / 0.42) ** 2) * (r < 1), "glow.png")

# swirl: 3 log-spiral arms, soft, with fine noise streaks
arms = 3
phase = th * arms - np.log(r + 1e-3) * 5.5 * arms / 3
band = (0.5 + 0.5 * np.cos(phase)) ** 1.6
noise = np.array(Image.fromarray((rng.random((64, 64)) * 255).astype(np.uint8)).resize((N, N), Image.BICUBIC)) / 255
streak = 0.75 + 0.25 * np.cos(phase * 4 + noise * 3)
core = np.exp(-(r / 0.16) ** 2)
fall = np.clip(1 - r, 0, 1) ** 0.8
sw = (band * streak * fall * 1.5 + core) * (r < 1)
sw = np.array(Image.fromarray((np.clip(sw, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(2.2))) / 255
save(sw, "swirl.png")

# bolt: jagged midline + forks, soft falloff
W, H = 1024, 128
yy = np.arange(H)[:, None]
a = np.zeros((H, W))
for k in range(3):
    pts = np.cumsum(rng.normal(0, 7 if k == 0 else 5, 40))
    pts -= np.linspace(pts[0], pts[-1], 40)
    line = np.interp(np.arange(W), np.linspace(0, W, 40), pts) + H / 2 + (k - 1) * 6
    w = 2.2 if k == 0 else 1.2
    a = np.maximum(a, np.exp(-((yy - line[None, :]) / w) ** 2) * (1 if k == 0 else 0.55))
halo = np.array(Image.fromarray((a * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9))) / 255
a = np.clip(a + halo * 1.6, 0, 1)
ends = np.minimum(np.arange(W) / 60, (W - np.arange(W)) / 60).clip(0, 1)
save(a * ends[None, :], "bolt.png")

# spark: 4 point star + halo
spike = np.exp(-np.abs(x) / 0.025) * np.exp(-np.abs(y) / 0.55) + np.exp(-np.abs(y) / 0.025) * np.exp(-np.abs(x) / 0.55)
save(np.clip(spike + 0.8 * np.exp(-(r / 0.12) ** 2) + 0.25 * np.exp(-(r / 0.35) ** 2), 0, 1), "spark.png")
print("ok", os.listdir(OUT))

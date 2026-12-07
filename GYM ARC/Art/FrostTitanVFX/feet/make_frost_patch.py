# Soft frost patch texture (owner 7 Dec: "the bottom look a bit ugly"): blue-white, see-through, edges fade to nothing,
# no hard spikes. 512x512 RGBA. Also a soft mist puff for the foot mist particles.
import numpy as np
from PIL import Image
rng = np.random.default_rng(7)
N = 512
y, x = np.mgrid[0:N, 0:N] / (N - 1) * 2 - 1
r = np.sqrt(x * x + y * y)
ang = np.arctan2(y, x)
def noise(scale, seed):
    g = np.random.default_rng(seed).random((scale + 1, scale + 1))
    im = Image.fromarray((g * 255).astype(np.uint8)).resize((N, N), Image.BICUBIC)
    return np.asarray(im) / 255.0
n = 0.5 * noise(6, 1) + 0.3 * noise(14, 2) + 0.2 * noise(40, 3)
# soft wobbly edge (no spikes): radius wobbles gently with angle + noise
edge = 0.78 + 0.06 * np.sin(ang * 5 + 1.3) + 0.04 * np.sin(ang * 9) + 0.10 * (n - 0.5)
t = np.clip(r / edge, 0, 1.5)
fade = np.clip(1 - t, 0, 1) ** 1.4          # fades to nothing at the edge
fade = fade * (0.55 + 0.45 * np.clip((t - 0.0) / 0.35, 0, 1) * 0 + 0.45)  # flat-ish centre
# ice crust: faint Voronoi cell edges (like rime on a floor), very fine sparkles; no rays, no spikes
from scipy.spatial import cKDTree
pts = np.random.default_rng(11).random((90, 2)) * 2 - 1
d, _ = cKDTree(pts).query(np.dstack([x, y]).reshape(-1, 2), k=2)
cell = (d[:, 1] - d[:, 0]).reshape(N, N)
crack = np.exp(-(cell / 0.008) ** 2)  # thin soft lines on cell borders
spark = (np.random.default_rng(4).random((N, N)) > 0.9975).astype(float)
spark = np.asarray(Image.fromarray((spark * 255).astype(np.uint8)).filter(__import__("PIL.ImageFilter").ImageFilter.GaussianBlur(0.6))) / 255.0 * 3
alpha = np.clip(fade * (0.58 + 0.22 * n + 0.3 * crack) + np.clip(spark, 0, 1) * fade * 0.5, 0, 1)
col_a = np.array([0.94, 0.985, 1.0]); col_b = np.array([0.55, 0.84, 1.0])
mix = np.clip(0.25 + 0.6 * crack + 0.35 * n * (1 - t) + spark, 0, 1)[..., None]
rgb = col_b * (1 - mix) + col_a * mix
img = np.dstack([rgb, alpha])
Image.fromarray((img * 255).astype(np.uint8), "RGBA").save("frost_patch.png")
# mist puff
pa = np.clip(1 - r, 0, 1) ** 2 * (0.6 + 0.4 * noise(5, 9))
puff = np.dstack([np.ones_like(r) * 0.92, np.ones_like(r) * 0.97, np.ones_like(r), pa])
Image.fromarray((puff * 255).astype(np.uint8), "RGBA").resize((256, 256), Image.LANCZOS).save("frost_mist.png")
# preview on dark tiles
bg = np.zeros((N, N, 3)) + 0.18
bg[(np.floor((x + 1) * 3) + np.floor((y + 1) * 3)) % 2 == 0] = 0.24
prev = bg * (1 - alpha[..., None]) + rgb * alpha[..., None]
Image.fromarray((prev * 255).astype(np.uint8)).save("frost_patch_preview.png")
print("ok", alpha.max(), alpha[N//2, N//2])

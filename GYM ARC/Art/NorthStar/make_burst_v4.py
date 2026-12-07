# North Star collide burst v4 textures (7 Dec 2026, founder: "soft glow layers, a white-hot core, a red and gold halo with
# gradient transparency, a few thin tapered rays and sparkles", not a flat spiky star). White on transparent, tinted in game.
import numpy as np
from PIL import Image
N = 512
y, x = np.mgrid[0:N, 0:N].astype(np.float32)
c = (N - 1) / 2
dx, dy = (x - c) / (N / 2), (y - c) / (N / 2)
r = np.sqrt(dx * dx + dy * dy)
def save(a, name):
    img = np.zeros((N, N, 4), np.uint8); img[..., :3] = 255
    img[..., 3] = (np.clip(a, 0, 1) * 255).astype(np.uint8)
    Image.fromarray(img, "RGBA").save(f"textures/{name}.png")
edge = np.clip((1 - r) / 0.12, 0, 1)
# hot bloom: tight core + soft falloff, no hard rim
save((np.exp(-(r / 0.09) ** 2) + 0.6 * np.exp(-(r / 0.3) ** 2) + 0.18 * np.clip(1 - r, 0, 1) ** 2.5) * edge, "ns4_bloom")
# halo ring: soft gaussian ring, inner glow fading in, outer fading out
save((np.exp(-((r - 0.62) / 0.13) ** 2) * 0.9 + 0.12 * np.exp(-(r / 0.5) ** 2)) * edge, "ns4_halo")
# one thin tapered ray along +Y (beam/particle stretched): bright base, needle tip, gaussian width
u = (y / (N - 1))            # 0 top .. 1 bottom
w = 0.06 * (0.15 + u)        # tapers to the top
v = np.abs(dx)
save(np.exp(-(v / w) ** 2) * (u ** 1.6) * np.clip((1 - u) / 0.08, 0, 1) * np.clip(u / 0.02, 0, 1), "ns4_ray")

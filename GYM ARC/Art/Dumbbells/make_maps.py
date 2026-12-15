# GA_Knurl (diamond knurl, tileable) and GA_RubberGrain (fine moulded rubber grain) normal + roughness maps, 512 px.
import numpy as np
from PIL import Image
N = 512
def normal_from_height(h, strength):
    gy, gx = np.gradient(h)
    nx, ny, nz = -gx * strength, -gy * strength, np.ones_like(h)
    l = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2)
    return np.stack([(nx / l + 1) / 2, (ny / l + 1) / 2, (nz / l + 1) / 2], -1)
def save(a, name): Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(f"maps/{name}.png")
y, x = np.mgrid[0:N, 0:N] / N
# knurl: two crossing sawtooth ridge sets, 24 diamonds per tile -> pyramids
k = 24
a = np.abs(((x + y) * k) % 1 - 0.5); b = np.abs(((x - y) * k) % 1 - 0.5)
h = np.minimum(a, b)
save(normal_from_height(h, 60), "knurl_normal")
save(0.38 + 0.25 * (1 - h / h.max())[..., None].repeat(1, -1)[..., 0], "knurl_rough")
# rubber grain: wrap-around blurred noise, fine
rng = np.random.default_rng(7)
def blur(n, s):
    f = np.fft.fft2(n); ky = np.fft.fftfreq(N)[:, None]; kx = np.fft.fftfreq(N)[None, :]
    return np.real(np.fft.ifft2(f * np.exp(-(kx ** 2 + ky ** 2) * (2 * np.pi * s) ** 2 / 2)))
g = blur(rng.normal(size=(N, N)), 1.2) + 0.4 * blur(rng.normal(size=(N, N)), 4)
g = (g - g.min()) / (g.max() - g.min())
save(normal_from_height(g, 6), "rubber_normal")
save(0.78 + 0.12 * g, "rubber_rough")
print("ok")

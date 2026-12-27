"""ripples.py: the moving light on the water of the escape tunnel (tools/prison_kit): soft bright ripple lines on nothing, tiles both ways.
python tools/prison_kit/ripples.py -> art/ripples.png (512). Laid on the water as a Texture that slides (client/PrisonBits)."""
import os
import numpy as np
from PIL import Image
N = 512
rng = np.random.default_rng(27)
y, x = np.mgrid[0:N, 0:N] / N * 2 * np.pi
def waves(n, lo, hi, stretch):
    out = np.zeros((N, N))
    for _ in range(n):
        kx, ky = rng.integers(-hi, hi + 1), rng.integers(-hi, hi + 1)
        kx = int(round(kx / stretch))
        k = np.hypot(kx * stretch, ky)
        if k < lo: continue
        out += np.sin(kx * x + ky * y + rng.uniform(0, 6.283)) / k
    return out / out.std()
wx, wy = waves(40, 1, 4, 1), waves(40, 1, 4, 1)
def lines(n, lo, hi):
    f = waves(n, lo, hi, 1.8)
    ix = (np.arange(N)[None] + wx * 9).astype(int) % N
    iy = (np.arange(N)[:, None] + wy * 9).astype(int) % N
    f = f[iy, ix]
    return np.clip(1 - np.abs(f) / 0.42, 0, 1) ** 2.2   # (where the wave goes through 0: thin lines that meet, as light on a pool)
a = 0.75 * lines(70, 2, 7) + 0.4 * lines(90, 5, 13)
f = np.fft.fft2(a); q = np.fft.fftfreq(N) * N; g = np.exp(-(q[None] ** 2 + q[:, None] ** 2) / (2 * 95 ** 2))
a = np.clip(np.fft.ifft2(f * g).real, 0, 1)
im = np.zeros((N, N, 4), np.uint8); im[..., :3] = (214, 226, 206); im[..., 3] = (a * 255).astype(np.uint8)
here = os.path.dirname(os.path.abspath(__file__))
Image.fromarray(im).save(here + "/art/ripples.png")
sheet = Image.new("RGB", (1024, 1024), (38, 44, 34)); t = Image.fromarray(im)
for i in range(2):
    for j in range(2): sheet.paste(t, (i * N, j * N), t)
sheet.save(os.environ.get("OUT", here) + "/ripples_look.png")

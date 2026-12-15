# GYM ARC arm table: tileable PBR sets for SurfaceAppearance (15 Dec 2026, r5).
# Why: blind reviews (4 rounds, 4.5-5.5/10) kept saying "flat untextured Roblox parts"; MaterialVariants did not show up
# in Studio captures at all. Kit UVs are box-projected, 1 UV = 1 stud, so these maps tile once per stud.
# Colour maps are near-white so SurfaceAppearance.Color sets the tone. Seeded, numpy + PIL only.
import numpy as np, os
from PIL import Image
N = 1024; HERE = os.path.dirname(os.path.abspath(__file__)); rng = np.random.default_rng(1215)
fx = np.fft.fftfreq(N)[:, None]; fy = np.fft.fftfreq(N)[None, :]

def blur(a, s):                                   # wrap-around gaussian (tileable)
    return np.real(np.fft.ifft2(np.fft.fft2(a) * np.exp(-2 * (np.pi * s) ** 2 * (fx ** 2 + fy ** 2))))

def noise(s):
    a = blur(rng.standard_normal((N, N)), s); return (a - a.mean()) / (a.std() + 1e-9)

def cells(pitch, jitter=0.35):                    # tileable worley-ish cell height (vinyl grain / pebble)
    n = int(N / pitch); pts = (np.stack(np.meshgrid(np.arange(n), np.arange(n), indexing="ij"), -1) + 0.5 + rng.uniform(-jitter, jitter, (n, n, 2))) * pitch
    yy, xx = np.mgrid[0:N, 0:N]; d = np.full((N, N), 1e9)
    # vectorised nearest distance on a grid: check the 3x3 neighbour cells
    cy, cx = (yy / pitch).astype(int) % n, (xx / pitch).astype(int) % n
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            j, i = (cy + dy) % n, (cx + dx) % n
            py, px = pts[j, i, 0], pts[j, i, 1]
            ddy = (yy - py + N / 2) % N - N / 2; ddx = (xx - px + N / 2) % N - N / 2
            d = np.minimum(d, np.hypot(ddy, ddx))
    return d / pitch

def normal_from(h, strength):
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2; gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2
    nx, ny, nz = -gx * strength, gy * strength, np.ones_like(h)
    l = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2)
    return np.stack([(nx / l + 1) / 2, (ny / l + 1) / 2, (nz / l + 1) / 2], -1)

def save(name, arr):
    arr = np.clip(arr, 0, 1)
    if arr.ndim == 2: arr = np.stack([arr] * 3, -1)
    Image.fromarray((arr * 255 + 0.5).astype(np.uint8)).save(os.path.join(HERE, name + ".png"))

def set_(name, height, nstr, col, rough, metal=None):
    save(name + "_n", normal_from(height, nstr)); save(name + "_c", col); save(name + "_r", rough)
    if metal is not None: save(name + "_m", metal)

# vinyl / leather: fine pebbled grain (cells ~14 px = 0.014 stud), light valleys, satin
c = cells(16); h = np.clip(c, 0, 1) ** 0.6 + 0.15 * noise(1.5)
set_("vinyl", h, 1.1, 0.9 + 0.04 * noise(6) - 0.05 * (c > 0.62), 0.42 + 0.08 * noise(40) + 0.06 * (c > 0.6))
# powder coat: very soft orange peel + low-contrast roughness breakup (no scratches: they read as white ticks)
h = noise(10) * 0.6 + noise(3) * 0.15
set_("powder", h, 0.9, 0.93 + 0.03 * noise(60), 0.5 + 0.07 * noise(25) + 0.04 * noise(4), np.full((N, N), 0.15))
# rubber deck / mat: dense stipple pebble + soft scuffs
c = cells(16, 0.45); h = np.clip(1 - c, 0, 1) ** 2.2 + 0.1 * noise(2)
set_("rubber", h, 1.6, 0.9 + 0.05 * noise(80) - 0.04 * np.clip(noise(120), 0, None), 0.82 - 0.08 * np.clip(noise(90), 0, None))
# knurl: diamond cross-hatch (pitch 0.03 stud = 31 px)
yy, xx = np.mgrid[0:N, 0:N]; p = N / 32
h = np.minimum(np.abs(((xx + yy) / p) % 1 - 0.5), np.abs(((xx - yy) / p) % 1 - 0.5))
set_("knurl", h, 6.0, 0.9 + 0.03 * noise(8), 0.55 + 0.1 * h, np.full((N, N), 0.6))
print("ok", sorted(f for f in os.listdir(HERE) if f.endswith(".png")))

# r5b: SurfaceAppearance.Color tint did not show in Studio (Overlay or TintMask), so bake the tone into dark colour maps.
# Values are sRGB targets; the map keeps its own grain variation around the tone.
def tone(src, hexcol, name):
    a = np.asarray(Image.open(os.path.join(HERE, src + ".png")).convert("RGB")).astype(float) / 255
    k = a / a.mean(axis=(0, 1)); t = np.array([int(hexcol[i:i + 2], 16) for i in (1, 3, 5)]) / 255
    save(name, k * t)
tone("powder_c", "#23262B", "powder_dark_c"); tone("vinyl_c", "#2A2D32", "vinyl_dark_c"); tone("rubber_c", "#1B1D20", "rubber_dark_c")

# r5c: in Studio the roughness spread (41-203) read as grimy shiny blotches and the 1.1 vinyl normal as stone.
# Flat roughness (tiny spread) + softer vinyl grain; new names so the upload gets new ids.
c = cells(16); h = np.clip(c, 0, 1) ** 0.6 + 0.08 * noise(1.5)
save("vinyl2_n", normal_from(h, 0.45)); save("vinyl2_r", 0.46 + 0.015 * noise(40) + 0.03 * (c > 0.6))
save("powder2_r", 0.6 + 0.012 * noise(25))
c = cells(16, 0.45); save("rubber2_r", 0.84 + 0.015 * noise(60))

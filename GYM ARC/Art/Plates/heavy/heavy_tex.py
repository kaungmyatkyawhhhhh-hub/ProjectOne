# GYM ARC heavy plates (15 Dec 2026), step 3 of 3: the finish. Per plate a full PBR set (1024): colour (opaque), normal
# (machined concentric lathe rings on the hub / inner ring / lip, bead-blast grain on the field, guilloche on 750 / 1,000),
# roughness and metalness, painted by radius on heavy_mesh.py's planar UVs (walls take the colour at their edge).
# Rarer looks better: 300 black-oxide + polished steel, 400 satin + chrome, 500 bronze, 750 black + gold, 1,000 black + champagne gold.
#   python heavy_tex.py
from PIL import Image, ImageFilter
import numpy as np, os, math

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "tex"); os.makedirs(OUT, exist_ok=True)
S, FINAL = 2048, 1024
# field colour, accent (letters, lip, hub ring), hub, field metal/rough, accent metal/rough, guilloche
LOOK = {   # round 3: charcoal bodies, the tier's metal on the lip top / hub / letters; distinct golds
    300: ("#2B2E33", "#8F969E", "#8A9199", (0.0, 0.80), (1.0, 0.34), False),
    400: ("#2E3136", "#DDE2E8", "#CDD3DA", (0.0, 0.80), (1.0, 0.28), False),
    500: ("#2B2C30", "#A46B38", "#A46B38", (0.0, 0.80), (1.0, 0.30), False),
    750: ("#28292D", "#B8923A", "#B8923A", (0.0, 0.80), (1.0, 0.28), False),
    1000: ("#1F2024", "#F0C960", "#F0C960", (0.0, 0.80), (1.0, 0.18), False),
}
y, x = np.mgrid[0:S, 0:S].astype(np.float32)
u, v = (x + 0.5) / S - 0.5, 0.5 - (y + 0.5) / S
r = np.hypot(u, v); th = np.arctan2(v, u)
rng = np.random.default_rng(15)
grain = np.asarray(Image.fromarray((rng.random((S, S)) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.1)), np.float32) / 255 - 0.5

blot = np.asarray(Image.fromarray((rng.random((64, 64)) * 255).astype(np.uint8)).resize((S, S), Image.BICUBIC).filter(ImageFilter.GaussianBlur(20)), np.float32) / 255 - 0.5
pebble = np.asarray(Image.fromarray((rng.random((S // 3, S // 3)) * 255).astype(np.uint8)).resize((S, S), Image.BICUBIC).filter(ImageFilter.GaussianBlur(1.5)), np.float32) / 255 - 0.5
ang = (th / (2 * math.pi) * 1400).astype(np.int32) % 1400
brush = (np.random.default_rng(3).random(1400)[ang] - 0.5).astype(np.float32)   # radial brushed streaks
def hexc(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32) / 255
def band(a, b, soft=0.0015): return np.clip((r - a) / soft + 0.5, 0, 1) * np.clip((b - r) / soft + 0.5, 0, 1)

for lb, (fieldc, accent, hubc, (fm, fr), (am, ar), guil) in LOOK.items():
    ink = np.asarray(Image.open(os.path.join(HERE, "ink", f"heavy_{lb}_ink.png")).convert("L").filter(ImageFilter.MaxFilter(5)), np.float32) / 255
    hub = band(0.0, 0.096); inner = band(0.096, 0.174); groove = band(0.0, 0.0)
    field = band(0.174, 0.445); lip = band(0.463, 0.487); outer = band(0.487, 0.6) + band(0.445, 0.463)
    acc = np.clip(lip + ink * field + band(0.166, 0.178), 0, 1)        # accent: lip, letters, the step bevel
    F, A, H = hexc(fieldc), hexc(accent), hexc(hubc)
    col = F[None, None] * (1 - acc[..., None]) + A[None, None] * acc[..., None]
    col = col * (1 - hub[..., None]) + H[None, None] * hub[..., None]
    col = col * (1 - inner[..., None]) + (A * 0.8)[None, None] * inner[..., None]   # machined ring: between
    col *= (1 - 0.35 * groove)[..., None]
    col *= (1 - 0.6 * band(0.0, 0.06))[..., None]                       # bore shadow
    lathe = 0.5 + 0.5 * np.sin(r * 2 * math.pi * 260)                    # concentric turning marks
    col *= (1 + 0.0 * (lathe - 0.5) * (inner + lip + hub))[..., None]
    col *= (1 + 0.10 * grain * field * (1 - ink))[..., None]
    if guil:                                                             # engine-turned guilloche on the field
        gp = 0.5 + 0.5 * np.sin(th * 140 + np.sin(r * 2 * math.pi * 10) * 1.2)
        col = col * (1 - (0.05 * gp * field * (1 - ink))[..., None]) + (A * 0.05)[None, None] * (gp * field * (1 - ink))[..., None]
    col *= (1 - 0.25 * np.exp(-((r - 0.174) / 0.006) ** 2) * (1 - ink))[..., None]   # AO at the step
    col = col * (1 - outer[..., None]) + (F * 0.9)[None, None] * outer[..., None]
    col *= (1 + 0.02 * brush * (hub + inner))[..., None]
    Image.fromarray((np.clip(col, 0, 1) * 255).astype(np.uint8)).resize((FINAL, FINAL), Image.LANCZOS).save(os.path.join(OUT, f"heavy_{lb}_color.png"))
    rough = fr * (1 - acc) + ar * acc
    rough = rough * (1 - hub) + 0.28 * hub
    rough = rough * (1 - inner) + (ar + 0.04) * inner
    rough = rough * (1 - outer) + 0.7 * outer
    rough = np.clip(rough + 0.16 * blot * (field + outer) + 0.02 * brush * (hub + inner) + 0.12 * grain * field * (1 - ink) + 0.05 * (lathe - 0.5) * (inner + lip), 0, 1)
    metal = fm * (1 - acc) + am * acc
    metal = metal * (1 - hub - inner * (1 - hub)) + 1.0 * (hub + inner * (1 - hub))
    metal = metal * (1 - outer)
    Image.fromarray((rough * 255).astype(np.uint8)).resize((FINAL, FINAL), Image.LANCZOS).save(os.path.join(OUT, f"heavy_{lb}_rough.png"))
    Image.fromarray((np.clip(metal, 0, 1) * 255).astype(np.uint8)).resize((FINAL, FINAL), Image.LANCZOS).save(os.path.join(OUT, f"heavy_{lb}_metal.png"))
    # normal: height = turning marks + grain (+ guilloche), tangent-space from the height gradient
    h = 0.04 * brush * (inner + hub) + 0.45 * pebble * field * (1 - ink)
    if guil: h += 0.0 * gp * field * (1 - ink)
    h = np.asarray(Image.fromarray(((h - h.min()) / (np.ptp(h) + 1e-6) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8)), np.float32) / 255
    gy, gx = np.gradient(h)
    k = 2.0
    n = np.dstack((-gx * k, gy * k, np.ones_like(h)))
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    Image.fromarray(((n * 0.5 + 0.5) * 255).astype(np.uint8)).resize((FINAL, FINAL), Image.LANCZOS).save(os.path.join(OUT, f"heavy_{lb}_normal.png"))
    print("TEX", lb)

# GYM ARC grit pass (15 Dec 2026, lighting session's brief from the owner: "add grime and brick so it has Silver's gritty
# late-night feel, still premium"). Procedural, seeded, tileable, numpy + PIL. Low contrast (< ~15%) so nothing reads as
# noise at graphics 1.
#   GA_CharcoalBrick  colour / normal / roughness, 1024 px over 8 studs (128 px/stud): running bond, 10 bricks x 30 courses
#                     (brick 0.8 x 0.24 stud, mortar 0.027), mortar only a little darker than the brick, per-brick tone
#                     +-5%, sand grain, rare chipped edges, rough (0.82-0.95), no shine. Near-neutral; Part.Color sets the shade.
#   grime_wall.png    RGBA 512 x 1024 stretched over a wall's height: dust band at the foot (fades up over ~18%), faint
#                     water streaks hanging from a few spots, darker corners. Alpha max ~0.28.
#   grime_mat.png     RGBA 512: darker foot-wear in the middle of a mat (two soft ovals) + a worn rim. Alpha max ~0.22.
#   grime_chalk.png   RGBA 512: faint chalk smudges and hand prints for lifting platforms. Alpha max ~0.16.
#   grime_edges.png   RGBA 512: walkway wear, darker toward the edges (vignette) + faint scuffs. Alpha max ~0.2.
import numpy as np, os
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "maps")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(1215)
N = 1024

def blur_wrap(a, sigma):
    """wrap-around gaussian blur via FFT (keeps the tile seamless)"""
    h, w = a.shape
    fy = np.fft.fftfreq(h)[:, None]; fx = np.fft.fftfreq(w)[None, :]
    g = np.exp(-2 * (np.pi * sigma) ** 2 * (fx ** 2 + fy ** 2))
    return np.real(np.fft.ifft2(np.fft.fft2(a) * g))

def norm(a):
    a = a - a.min(); return a / max(a.max(), 1e-9)

# ---------------------------------------------------------------- brick
COURSES, PER_ROW = 30, 10
ch = N / COURSES; bw = N / PER_ROW; mortar = N * 0.027 / 8
yy, xx = np.mgrid[0:N, 0:N].astype(float)
row = np.floor(yy / ch).astype(int)
xs = (xx + (row % 2) * bw / 2) % N
col = np.floor(xs / bw).astype(int)
ly = yy - row * ch; lx = xs - col * bw
dist = np.minimum.reduce([ly, ch - ly, lx, bw - lx])            # distance to the brick's edge, px
in_brick = dist > mortar / 2
tone = np.clip(rng.normal(0, 0.032, (COURSES, PER_ROW + 1)), -0.055, 0.045)
brick_tone = tone[row % COURSES, col % (PER_ROW + 1)]
grain = blur_wrap(rng.normal(0, 1, (N, N)), 0.8); grain = (norm(grain) - 0.5) * 0.11
blotch = blur_wrap(rng.normal(0, 1, (N, N)), 18); blotch = (norm(blotch) - 0.5) * 0.06
chips = blur_wrap((rng.random((N, N)) < 0.0009).astype(float), 1.6); chips = norm(chips)
chip_mask = (chips > 0.35) & (dist < mortar * 2.2)
base = 0.72 + brick_tone + grain + blotch
base = np.where(in_brick, base, 0.60 + grain * 0.6)               # mortar: only a little darker
base = np.where(chip_mask, base - 0.07, base)
colr = np.clip(base, 0, 1)
rgb = np.stack([colr * 1.0, colr * 0.97, colr * 0.93], -1)          # a touch warm
Image.fromarray((rgb * 255).astype(np.uint8)).save(os.path.join(OUT, "charcoal_brick_color.png"))
print("brick mean", rgb.mean())
height = np.where(in_brick, np.clip(dist / (mortar * 1.6), 0, 1), 0.0) * 0.9 + grain * 0.9 - chip_mask * 0.35
height = blur_wrap(height, 0.7)
gy, gx = np.gradient(height)
s = 2.2
nx, ny, nz = -gx * s, gy * s, np.ones_like(height)
l = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2)
nrm = np.stack([nx / l, ny / l, nz / l], -1) * 0.5 + 0.5
Image.fromarray((nrm * 255).astype(np.uint8)).save(os.path.join(OUT, "charcoal_brick_normal.png"))
rough = np.clip(0.88 + grain * 0.6 + np.where(in_brick, 0, 0.05), 0.8, 0.97)
Image.fromarray((rough * 255).astype(np.uint8)).save(os.path.join(OUT, "charcoal_brick_rough.png"))

# ---------------------------------------------------------------- grime overlays (RGBA, dark brown-black)
GRIME = np.array([22, 19, 16], dtype=np.uint8)
def save_rgba(alpha, name, rgb=GRIME):
    a = np.clip(alpha, 0, 1)
    img = np.zeros(a.shape + (4,), np.uint8); img[..., :3] = rgb; img[..., 3] = (a * 255).astype(np.uint8)
    Image.fromarray(img).save(os.path.join(OUT, name)); print(name, "alpha max", round(a.max(), 3), "mean", round(a.mean(), 3))

# wall: 512 wide x 1024 tall; v = 0 top, 1 bottom
H, W = 1024, 512
v = np.linspace(0, 1, H)[:, None] * np.ones((1, W))
noise = norm(blur_wrap(rng.normal(0, 1, (H, W)), 6))
foot = np.clip((v - 0.80) / 0.20, 0, 1) ** 1.6 * (0.6 + 0.4 * noise)
streak = np.zeros((H, W))
for _ in range(9):
    x0 = rng.integers(0, W); top = rng.uniform(0.05, 0.6); length = rng.uniform(0.15, 0.4); wdt = rng.uniform(3, 9)
    xg = np.exp(-((np.arange(W) - x0 + W / 2) % W - W / 2) ** 2 / (2 * wdt ** 2))
    vg = np.clip((np.linspace(0, 1, H) - top) / length, 0, 1); vg = np.where(vg >= 1, 0, vg) * (1 - vg) * 4
    streak += vg[:, None] * xg[None, :] * rng.uniform(0.5, 1.0)
streak = blur_wrap(streak, 1.5) * (0.7 + 0.3 * noise)
save_rgba(foot * 0.28 + norm(streak) * 0.12, "grime_wall.png")

# mat foot wear
M = 512
yy, xx = np.mgrid[0:M, 0:M] / M
noise = norm(blur_wrap(rng.normal(0, 1, (M, M)), 10))
ovals = np.exp(-(((xx - 0.38) / 0.16) ** 2 + ((yy - 0.5) / 0.22) ** 2)) + np.exp(-(((xx - 0.62) / 0.16) ** 2 + ((yy - 0.5) / 0.22) ** 2))
rim = np.clip(1 - np.minimum.reduce([xx, 1 - xx, yy, 1 - yy]) / 0.06, 0, 1)
save_rgba(np.clip(ovals, 0, 1) * 0.2 * (0.6 + 0.4 * noise) + rim * 0.08, "grime_mat.png")

# chalk: light, low alpha
spots = np.zeros((M, M))
for _ in range(14):
    cx, cy = rng.uniform(0.15, 0.85, 2); r = rng.uniform(0.03, 0.09)
    spots += np.exp(-(((xx - cx) ** 2 + (yy - cy) ** 2) / (2 * r ** 2))) * rng.uniform(0.4, 1)
spots = spots * (0.5 + 0.5 * norm(blur_wrap(rng.normal(0, 1, (M, M)), 3)))
save_rgba(np.clip(spots, 0, 1) * 0.16, "grime_chalk.png", rgb=np.array([225, 222, 214], np.uint8))

# walkway edges
edge = np.clip(1 - np.minimum.reduce([xx, 1 - xx, yy, 1 - yy]) / 0.18, 0, 1) ** 1.5
scuff = norm(blur_wrap(rng.normal(0, 1, (M, M)), 2.5)); scuff = np.clip((scuff - 0.62) / 0.38, 0, 1)
save_rgba(edge * 0.2 * (0.6 + 0.4 * noise) + scuff * 0.06, "grime_edges.png")

# preview: brick 2x2 tiles + crop
b = Image.open(os.path.join(OUT, "charcoal_brick_color.png"))
pv = Image.new("RGB", (2048, 1024)); pv.paste(b.resize((512, 512)), (0, 0)); pv.paste(b.resize((512, 512)), (512, 0)); pv.paste(b.resize((512, 512)), (0, 512)); pv.paste(b.resize((512, 512)), (512, 512))
pv.paste(b.crop((0, 0, 1024, 1024)), (1024, 0))
pv.save(os.path.join(OUT, "charcoal_brick_preview.png"))

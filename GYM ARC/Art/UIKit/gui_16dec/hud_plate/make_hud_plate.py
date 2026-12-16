"""HUD plate (16 Dec, GYM ARC GUI pass): from the ChatGPT concept recipe (concepts/hud_chatgpt_1_recipe.md).
Two 9-slice images that share one shape (a plate with ONE clipped bottom-right corner):
  hud_plate_face.png : the white shape (tinted in game by a UIGradient: #393D41 -> #101214)
  hud_plate_trim.png : the drop shadow, the dark outline, the inner light rim, the lit top bevel, the dark bottom lip and
                       the ember edge on the clipped corner, fading out along the bottom and right edges (+ its soft glow)
Image 256x256; margin M (room for shadow and glow); SliceCenter = (64, 64, 128, 128). Every highlight lives inside the
corner / edge slices, and nothing changes along an edge between its corner slices (asserted)."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path

OUT = Path(__file__).parent
W = H = 256
M = 28            # margin round the shape (shadow + glow)
CH = 40           # the clipped corner, source px (at SliceScale ~0.2 = 8 px)
S0, S1 = 64, 128  # SliceCenter (the bottom-right corner slice is big: the ember lives there)
SS = 4            # supersample
import os
V2 = os.environ.get('V2') == '1'  # r6 (16 Dec): grey 1 px outline, softer shadow, crisper ember (ChatGPT: 'muddy')
SUF = '_v2' if V2 else ''


def shape_mask(inset=0.0):
    big = Image.new("L", (W * SS, H * SS), 0)
    d = ImageDraw.Draw(big)
    x0, y0, x1, y1 = (M + inset) * SS, (M + inset) * SS, (W - M - inset) * SS, (H - M - inset) * SS
    c = (CH - inset * 0.4142) * SS
    d.polygon([(x0, y0), (x1, y0), (x1, y1 - c), (x1 - c, y1), (x0, y1)], fill=255)
    return np.asarray(big.resize((W, H), Image.LANCZOS)).astype(np.float32) / 255


def hexc(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255


def over(dst, rgb, a):
    """alpha-composite a flat colour with alpha map a over dst (premultiplied-free RGBA float)."""
    a = np.clip(a, 0, 1)[..., None]
    out_a = a + dst[..., 3:4] * (1 - a)
    out_rgb = np.where(out_a > 0, (rgb * a + dst[..., :3] * dst[..., 3:4] * (1 - a)) / np.maximum(out_a, 1e-6), 0)
    dst[..., :3] = out_rgb
    dst[..., 3:4] = out_a


def blur(a, r):
    im = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    return np.asarray(im.filter(ImageFilter.GaussianBlur(r))).astype(np.float32) / 255


shape = shape_mask(0)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)

# --- face: white shape
face = np.zeros((H, W, 4), np.float32)
face[..., :3] = 1
face[..., 3] = shape
Image.fromarray((face * 255).astype(np.uint8)).save(OUT / "hud_plate_face.png")

# --- trim
trim = np.zeros((H, W, 4), np.float32)
outside = 1 - shape
# drop shadow: shape offset 12 px down (3 px in game), blurred, only outside the plate
sh = np.roll(shape, 12, axis=0)
sh = blur(sh, 10) * (0.42 if V2 else 0.62) * outside
over(trim, hexc("#000000"), sh)

# ember weight: 1 on the clipped corner, fading out along the bottom and the right edge inside the corner slices
bx, by = W - M, H - M                     # the shape's bottom-right (before the clip)
d_bottom = (bx - CH) - xx                 # distance left of where the chamfer meets the bottom edge
d_right = (by - CH) - yy                  # distance above where the chamfer meets the right edge
FADE = 52
w_bottom = np.clip(1 - d_bottom / FADE, 0, 1)
w_right = np.clip(1 - d_right / FADE, 0, 1)
ember_w = np.maximum(w_bottom * (yy > H / 2), w_right * (xx > W / 2))
ember_w = np.where((xx > W / 2) & (yy > H / 2) & (xx + yy > bx + by - CH - 1), 1, ember_w)
ember_w = ember_w ** 0.8
import os
PLAIN = os.environ.get('PLAIN') == '1'  # passive cards: no ember (round 2 review: ember only on tappable plates)
if PLAIN:
    ember_w = ember_w * 0

# outline band = shape minus shape inset by 5 px (1.25 px in game)
in5 = shape_mask(5)
outline = np.clip(shape - in5, 0, 1)
# inner light rim: a 3 px band just inside the outline
in8 = shape_mask(8)
rim = np.clip(in5 - in8, 0, 1)

# soft ember glow outside the corner
glow = blur(outline * ember_w, 5 if V2 else 9) * (0.9 if V2 else 1.6)
glow *= np.clip((xx - S1) / 18, 0, 1) * np.clip((yy - S1) / 18, 0, 1)
over(trim, hexc("#FF6428"), np.clip(glow, 0, 1) * 0.85 * (outside + 0.25 * shape))

# dark outline (ember where it's lit)
if V2:
    outer = np.clip(shape - shape_mask(2), 0, 1)
    over(trim, hexc("#08090B"), outer * (1 - ember_w))
    over(trim, hexc("#4A5058"), np.clip(outline - outer, 0, 1) * (1 - ember_w))
else:
    over(trim, hexc("#08090B"), outline * (1 - ember_w))
over(trim, hexc("#F17852"), outline * ember_w)
# hot core on the ember line
core = np.clip(shape_mask(1.5) - shape_mask(3.5), 0, 1)
over(trim, hexc("#FFC49A"), core * ember_w * 0.9)
# inner rim: light grey, brighter on top, faint down the sides, none on the bottom (the lip is there)
rim_w = np.clip(1.0 - (yy - M) / (S0 - M) * 0.8, 0.2, 1.0)  # bright on top, even (0.2) below the top slice
over(trim, hexc("#8A8F96"), rim * rim_w * 0.55 * (1 - ember_w))
# top bevel: a lit 6 px band under the top outline (covers the corner slices + the centre evenly)
bevel = ((yy >= M + 5) & (yy < M + 11)).astype(np.float32) * in5
over(trim, hexc("#FFFFFF") if V2 else hexc("#6C7077"), bevel * (0.16 if V2 else 0.5))
# bottom lip: a dark 12 px band above the bottom outline (3 px in game), not on the clipped part (ember fades there)
lip = ((yy > H - M - 17) & (yy <= H - M - 5)).astype(np.float32) * in5
over(trim, hexc("#08090B"), lip * 0.75 * (1 - ember_w * 0.6))

img = Image.fromarray((np.clip(trim, 0, 1) * 255).astype(np.uint8), "RGBA")
img.save(OUT / (("hud_plate_trim_plain" if PLAIN else "hud_plate_trim") + SUF + ".png"))

# 9-slice check: between the corner slices nothing changes along the edge
t = np.asarray(img).astype(np.int16)
f = np.asarray(Image.open(OUT / "hud_plate_face.png")).astype(np.int16)
for arr, name in ((t, "trim"), (f, "face")):
    top = arr[:S0, S0:S1]
    assert np.abs(top - top[:, :1]).max() <= 2, name + " top edge varies"
    bot = arr[S1:, S0:S1]
    assert np.abs(bot - bot[:, :1]).max() <= 2, name + " bottom edge varies"
    left = arr[S0:S1, :S0]
    assert np.abs(left - left[:1]).max() <= 2, name + " left edge varies"
    right = arr[S0:S1, S1:]
    assert np.abs(right - right[:1]).max() <= 2, name + " right edge varies"
print("ok: 9-slice edges are even")

# preview: three plates at game sizes over a busy dark background
def nine(src, w, h, scale):
    """draw a 9-slice image at w x h (game px) with SliceScale `scale`, at 4x for preview"""
    k = 4
    s = src
    cw = int(S0 * scale * k)
    ce = int((W - S1) * scale * k)
    out = Image.new("RGBA", (w * k, h * k))
    xs = [(0, S0, 0, cw), (S0, S1, cw, w * k - ce), (S1, W, w * k - ce, w * k)]
    ys = [(0, S0, 0, cw), (S0, S1, cw, h * k - ce), (S1, H, h * k - ce, h * k)]
    for sx0, sx1, dx0, dx1 in xs:
        for sy0, sy1, dy0, dy1 in ys:
            if dx1 > dx0 and dy1 > dy0:
                out.paste(s.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.LANCZOS), (dx0, dy0))
    return out


face_im = Image.open(OUT / "hud_plate_face.png").convert("RGBA")
grad = np.zeros((H, W, 3), np.float32)
stops = [(0, "#393D41"), (0.25, "#272A2E"), (0.65, "#191B1E"), (1, "#101214")]
for y in range(H):
    v = (y - M) / (H - 2 * M)
    v = min(max(v, 0), 1)
    for (p0, c0), (p1, c1) in zip(stops, stops[1:]):
        if p0 <= v <= p1:
            u = (v - p0) / (p1 - p0)
            grad[y, :] = hexc(c0) * (1 - u) + hexc(c1) * u
fa = np.asarray(face_im).astype(np.float32) / 255
fa[..., :3] = grad
face_col = Image.fromarray((fa * 255).astype(np.uint8), "RGBA")

bg = Image.new("RGBA", (2600, 480), (70, 64, 58, 255))
d = ImageDraw.Draw(bg)
for i in range(0, 1400, 40):
    d.line([(i, 0), (i - 300, 480)], fill=(95, 88, 80, 255), width=12)
x = 40
for w, h, sc in ((60, 46, 0.2), (188, 48, 0.2), (130, 26, 0.12), (112, 30, 0.14)):
    m = sc * M
    pad = int(round(m))
    big_w, big_h = w + 2 * pad, h + 2 * pad
    lay = Image.new("RGBA", (big_w * 4, big_h * 4))
    lay.alpha_composite(nine(face_col, big_w, big_h, sc))
    lay.alpha_composite(nine(img, big_w, big_h, sc))
    bg.alpha_composite(lay, (x, 80))
    x += big_w * 4 + 30
bg.save(OUT / (("preview_plain" if PLAIN else "preview") + SUF + ".png"))
print("preview saved")

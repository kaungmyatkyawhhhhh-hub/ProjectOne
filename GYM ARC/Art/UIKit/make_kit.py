# make_kit.py: the liquid-glass overlay art for GYM ARC's UI (30 Nov 2026), built from ChatGPT's mockup
# (chatgpt_mock_hud_1.png). Code gradients alone kept reading as placeholder; these carry what code cannot draw:
# a real gloss, a rim light, a bottom shade, a corner shine.
#   python make_kit.py   ->  out/gloss.png, out/glassrim.png, out/glassrim_white.png, out/check.png
# Every image is a 9-slice OVERLAY (white / black with alpha) laid over a frame that keeps its own colour:
#   corner radius 32 px; left and top slices are 64 px (they hold the corner shine), right and bottom 32 px.
#   SliceCenter = (64, 64, 128, 128) on 160 x 160. In Roblox: SliceScale = the frame's corner radius / 32.
# Nothing in a stretching strip may change along the stretch direction (asserted below).
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
os.makedirs(OUT, exist_ok=True)
S, R, SS = 160, 32, 4  # size, corner radius, supersampling
L = 64  # left / top slice


def grid():
    n = S * SS
    c = (np.arange(n) + 0.5) / SS
    return np.meshgrid(c, c)


def sdf(x, y):
    px, py = np.abs(x - S / 2) - (S / 2 - R), np.abs(y - S / 2) - (S / 2 - R)
    return np.hypot(np.maximum(px, 0), np.maximum(py, 0)) + np.minimum(np.maximum(px, py), 0) - R


def sstep(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def band(d, lo, hi, soft=1.0):
    return sstep(lo - soft, lo + soft, d) * (1 - sstep(hi - soft, hi + soft, d))


class Canvas:
    def __init__(self):
        n = S * SS
        self.rgb = np.zeros((n, n, 3))
        self.a = np.zeros((n, n))

    def over(self, color, alpha):
        alpha = np.clip(alpha, 0, 1)
        out = alpha + self.a * (1 - alpha)
        c = np.array(color, dtype=float) / 255
        self.rgb = np.where(out[..., None] > 1e-6, (c * alpha[..., None] + self.rgb * (self.a * (1 - alpha))[..., None]) / np.maximum(out, 1e-6)[..., None], self.rgb)
        self.a = out

    def over_rgb(self, rgb, alpha):
        alpha = np.clip(alpha, 0, 1)
        out = alpha + self.a * (1 - alpha)
        self.rgb = np.where(out[..., None] > 1e-6, (rgb * alpha[..., None] + self.rgb * (self.a * (1 - alpha))[..., None]) / np.maximum(out, 1e-6)[..., None], self.rgb)
        self.a = out

    def image(self):
        arr = np.dstack([self.rgb, self.a])
        n = S
        arr = arr.reshape(n, SS, n, SS, 4)
        a = arr[..., 3:4]
        rgb = (arr[..., :3] * a).sum(axis=(1, 3)) / np.maximum(a.sum(axis=(1, 3)), 1e-6)  # alpha-weighted downsample
        a = a.mean(axis=(1, 3))
        return Image.fromarray((np.clip(np.dstack([rgb, a]), 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")


def check_slices(im, name):
    a = np.asarray(im).astype(float)
    a = np.dstack([a[..., :3] * a[..., 3:4] / 255, a[..., 3]])  # premultiplied: what the eye gets
    top, bottom = a[:L, L:S - R], a[S - R:, L:S - R]
    left, right = a[L:S - R, :L], a[L:S - R, S - R:]
    mid = a[L:S - R, L:S - R]
    assert np.abs(top - top[:, :1]).max() <= 2 and np.abs(bottom - bottom[:, :1]).max() <= 2, name + ": top/bottom strip varies along x"
    assert np.abs(mid - mid[:, :1]).max() <= 2, name + ": centre varies along x"
    # the side strips and the centre may change down the image only as a ramp (they stretch); nothing to assert there
    return left, right


x, y = grid()
d = sdf(x, y)
inside = sstep(0.5, -0.5, d)

# ---------- gloss.png: the jelly button's light (over any colour) ----------
c = Canvas()
# bottom shade: the lower half sinks into shadow
c.over((0, 0, 0), 0.34 * sstep(S * 0.5, S, y) * inside)
# the light that comes up through the jelly at the bottom
c.over((255, 255, 255), 0.26 * band(d, -17, -5, 3.0) * sstep(S - 46, S - 22, y))
# the gloss: a soft lit dome over the top half, 6 px in from the edge
g = np.interp(y, [6, 34, 74, 80], [0.46, 0.33, 0.17, 0.0])
c.over((255, 255, 255), g * sstep(-5.0, -7.0, d))
# the rim light: bright on top, thin down the sides, back a little at the bottom
rim = np.interp(y, [0, 26, 84, S], [0.95, 0.85, 0.22, 0.5])
c.over((255, 255, 255), rim * band(d, -4.6, -0.6, 0.8))
# the specular: a short bright stroke and a dot on the top-left shoulder (inside the 64 px left slice)
ang = np.deg2rad(-16)
ex, ey = (x - 34) * np.cos(ang) - (y - 16.5) * np.sin(ang), (x - 34) * np.sin(ang) + (y - 16.5) * np.cos(ang)
c.over((255, 255, 255), 0.92 * sstep(1.15, 0.75, np.hypot(ex / 15.0, ey / 4.3)))
c.over((255, 255, 255), 0.9 * sstep(3.3, 2.1, np.hypot(x - 56.5, y - 12.5)))
gloss = c.image()
check_slices(gloss, "gloss")
gloss.save(os.path.join(OUT, "gloss.png"))


# ---------- glassrim.png: the glass card's edge (over black see-through glass) ----------
def glassrim(tinted):
    c = Canvas()
    # a faint sheen down from the top, and a soft glow hugging the whole edge
    c.over((255, 255, 255), np.interp(y, [0, 70, S], [0.085, 0.0, 0.0]) * inside)
    c.over((255, 255, 255), 0.16 * np.exp(np.minimum(d, 0) / 7.0) * inside)
    # a darker floor: glass is thicker at the bottom
    c.over((0, 0, 0), 0.22 * sstep(S - 70, S, y) * inside)
    # the corner shine: a white wedge in the top-left corner (TDS's corner notch), and a faint one bottom-right
    c.over((255, 255, 255), 0.62 * sstep(50, 30, x + y) * sstep(-2.5, -4.5, d))
    c.over((255, 255, 255), 0.2 * sstep(2 * S - 26, 2 * S - 15, x + y) * sstep(-2.5, -4.5, d))
    # the rim light
    a = np.interp(y, [0, 30, 80, S - 26, S], [1.0, 0.92, 0.42, 0.42, 0.7]) * band(d, -3.4, -0.4, 0.7)
    rgb = np.ones(x.shape + (3,))
    if tinted:
        gold, cyan = np.array([1.0, 0.74, 0.32]), np.array([0.42, 0.84, 1.0])
        wg = sstep(31, 12, np.hypot(x, y - S))[..., None]           # bottom-left corner: warm
        wc = sstep(31, 12, np.hypot(x - S, y))[..., None]           # top-right corner: cool
        wb = (0.7 * sstep(31, 12, np.hypot(x - S, y - S)))[..., None]  # bottom-right: a little cool
        rgb = rgb * (1 - wg) + gold * wg
        rgb = rgb * (1 - wc) + cyan * wc
        rgb = rgb * (1 - wb) + cyan * wb
        a = np.clip(a * (1 + 1.2 * wg[..., 0] + 0.6 * wc[..., 0]), 0, 1)
        # the corners glow a little past the line
        c.over((255, 190, 82), 0.32 * wg[..., 0] * np.exp(np.minimum(d, 0) / 5.0) * inside)
        c.over((108, 214, 255), 0.26 * wc[..., 0] * np.exp(np.minimum(d, 0) / 5.0) * inside)
    c.over_rgb(rgb, a)
    return c.image()


for name, tinted in (("glassrim", True), ("glassrim_white", False)):
    im = glassrim(tinted)
    check_slices(im, name)
    im.save(os.path.join(OUT, name + ".png"))


# ---------- check sheet: the overlays 9-sliced over real colours, the way Roblox will draw them ----------
def nine(im, w, h, corner):
    scale = corner / R
    l, t, r, b = [int(round(v * scale)) for v in (L, L, R, R)]
    out = Image.new("RGBA", (w, h))
    xs, ys = [0, L, S - R, S], [0, L, S - R, S]
    xd, yd = [0, l, w - r, w], [0, t, h - b, h]
    for i in range(3):
        for j in range(3):
            if xd[i + 1] > xd[i] and yd[j + 1] > yd[j]:
                out.paste(im.crop((xs[i], ys[j], xs[i + 1], ys[j + 1])).resize((xd[i + 1] - xd[i], yd[j + 1] - yd[j]), Image.BILINEAR), (xd[i], yd[j]))
    return out


def plate(w, h, corner, top, bottom, alpha=255, outline=None):
    k = 4
    yy = np.linspace(0, 1, h * k)[:, None, None]
    body = (np.array(top) * (1 - yy) + np.array(bottom) * yy) * np.ones((1, w * k, 1))
    xx, yy2 = np.meshgrid((np.arange(w * k) + 0.5) / k, (np.arange(h * k) + 0.5) / k)
    px, py = np.abs(xx - w / 2) - (w / 2 - corner), np.abs(yy2 - h / 2) - (h / 2 - corner)
    dd = np.hypot(np.maximum(px, 0), np.maximum(py, 0)) + np.minimum(np.maximum(px, py), 0) - corner
    a = np.clip(0.5 - dd * k, 0, 1) * alpha
    im = Image.fromarray(np.dstack([body, a]).astype(np.uint8), "RGBA").resize((w, h), Image.LANCZOS)
    return im


bg = Image.open(os.path.join(HERE, "chatgpt_mock_hud_1.png")).convert("RGBA").crop((300, 330, 1300, 760)).resize((1000, 430))
sheet = bg.copy()


def put(w, h, corner, top, bottom, overlay, pos, alpha=255, edge=None, k=2):
    W, H, C = w * k, h * k, corner * k
    if edge:
        o = plate(W + 4 * k, H + 4 * k, C + 2 * k, edge, edge, alpha=255)
        sheet.alpha_composite(o, (pos[0] - 2 * k, pos[1] - 2 * k))
    p = plate(W, H, C, top, bottom, alpha)
    p.alpha_composite(nine(overlay, W, H, C))
    sheet.alpha_composite(p, pos)


rimw = Image.open(os.path.join(OUT, "glassrim_white.png"))
rimt = Image.open(os.path.join(OUT, "glassrim.png"))
put(110, 38, 19, (108, 240, 74), (12, 142, 40), gloss, (30, 30), edge=(6, 60, 20))
put(110, 38, 19, (92, 214, 255), (10, 104, 214), gloss, (290, 30), edge=(6, 44, 96))
put(110, 38, 19, (255, 106, 106), (196, 22, 36), gloss, (550, 30), edge=(84, 8, 14))
put(80, 30, 15, (255, 226, 120), (214, 140, 14), gloss, (30, 130), edge=(92, 56, 4))
put(40, 16, 8, (255, 96, 96), (200, 24, 38), gloss, (230, 140), edge=(84, 8, 14))
put(34, 34, 17, (255, 106, 106), (196, 22, 36), gloss, (350, 126), edge=(84, 8, 14))
put(190, 62, 14, (30, 32, 38), (6, 7, 9), rimt, (30, 230), alpha=178)
put(52, 52, 9, (60, 20, 28), (14, 6, 8), rimw, (450, 240), alpha=200)
put(120, 26, 13, (28, 30, 36), (8, 9, 11), rimt, (600, 250), alpha=178)
sheet.convert("RGB").save(os.path.join(OUT, "check.png"))
print("ok")

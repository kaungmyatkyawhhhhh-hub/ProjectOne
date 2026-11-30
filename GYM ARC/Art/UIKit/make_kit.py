# make_kit.py: the liquid-glass overlay art for GYM ARC's UI (30 Nov 2026), built from ChatGPT's mockup
# (chatgpt_mock_hud_1.png). Code gradients alone kept reading as placeholder; these carry what code cannot draw:
# a real gloss, a rim light, a bottom shade, a corner shine.
#   python make_kit.py   ->  out/gloss.png, out/glassrim.png, out/glassrim_white.png, out/check.png
# Every image is a 9-slice OVERLAY (white / black with alpha) laid over a frame that keeps its own colour:
#   144 x 128 px, corner radius 32 px; the left slice is 48 px (it holds the corner shine), the others 32 px.
#   SliceCenter = (48, 32, 112, 96). In Roblox: SliceScale = min(corner radius / 32, width / 80, height / 64).
# Rules that keep it seamless on any size, a full pill included (where the centre has no height at all):
#   nothing changes along x between x = 48 and 112, and nothing changes along y between y = 32 and 96 (asserted).
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
os.makedirs(OUT, exist_ok=True)
W, H, R, SS = 144, 128, 32, 4  # size, corner radius, supersampling
SL, ST, SR, SB = 48, 32, 32, 32  # slices: left, top, right, bottom


def grid():
    cx, cy = (np.arange(W * SS) + 0.5) / SS, (np.arange(H * SS) + 0.5) / SS
    return np.meshgrid(cx, cy)


def sdf(x, y):
    px, py = np.abs(x - W / 2) - (W / 2 - R), np.abs(y - H / 2) - (H / 2 - R)
    return np.hypot(np.maximum(px, 0), np.maximum(py, 0)) + np.minimum(np.maximum(px, py), 0) - R


def sstep(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def band(d, lo, hi, soft=1.0):
    return sstep(lo - soft, lo + soft, d) * (1 - sstep(hi - soft, hi + soft, d))


class Canvas:
    def __init__(self):
        self.rgb = np.zeros((H * SS, W * SS, 3))
        self.a = np.zeros((H * SS, W * SS))

    def over(self, color, alpha):
        self.over_rgb(np.array(color, dtype=float) / 255 * np.ones(self.rgb.shape), alpha)

    def over_rgb(self, rgb, alpha):
        alpha = np.clip(alpha, 0, 1)
        out = alpha + self.a * (1 - alpha)
        self.rgb = np.where(out[..., None] > 1e-6, (rgb * alpha[..., None] + self.rgb * (self.a * (1 - alpha))[..., None]) / np.maximum(out, 1e-6)[..., None], self.rgb)
        self.a = out

    def image(self):
        arr = np.dstack([self.rgb, self.a]).reshape(H, SS, W, SS, 4)
        a = arr[..., 3:4]
        rgb = (arr[..., :3] * a).sum(axis=(1, 3)) / np.maximum(a.sum(axis=(1, 3)), 1e-6)  # alpha-weighted downsample
        a = a.mean(axis=(1, 3))
        return Image.fromarray((np.clip(np.dstack([rgb, a]), 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")


def check_slices(im, name):
    a = np.asarray(im).astype(float)
    a = np.dstack([a[..., :3] * a[..., 3:4] / 255, a[..., 3]])  # premultiplied: what the eye gets
    cols, rows = a[:, SL:W - SR], a[ST:H - SB, :]
    assert np.abs(cols - cols[:, :1]).max() <= 2.5, name + ": changes along x inside the stretching columns"
    assert np.abs(rows - rows[:1, :]).max() <= 2.5, name + ": changes along y inside the stretching rows"


x, y = grid()
d = sdf(x, y)
inside = sstep(0.5, -0.5, d)
YB = H - SB  # where the bottom slice starts

# ---------- gloss.png: the jelly button's light (over any colour) ----------
c = Canvas()
# bottom shade: the lower part sinks into shadow
c.over((0, 0, 0), 0.34 * sstep(YB, H, y) * inside)
# the light that comes up through the jelly at the bottom
c.over((255, 255, 255), 0.3 * band(d, -15, -5, 3.0) * sstep(YB + 2, YB + 16, y))
# the gloss: a soft lit dome over the top, 5 px in from the edge, gone by the end of the top slice
c.over((255, 255, 255), np.interp(y, [5, 14, ST - 1], [0.4, 0.3, 0.0]) * sstep(-4.0, -6.0, d))
# the rim light: bright on top, thin down the sides, back a little at the bottom
rim = np.interp(y, [0, 14, ST, YB, H], [0.92, 0.8, 0.26, 0.26, 0.48])
c.over((255, 255, 255), rim * band(d, -3.4, -0.5, 0.7))
# the specular: a short bright stroke and a dot on the top-left shoulder (inside the 48 px left slice)
ang = np.deg2rad(-14)
ex, ey = (x - 29) * np.cos(ang) - (y - 14.5) * np.sin(ang), (x - 29) * np.sin(ang) + (y - 14.5) * np.cos(ang)
c.over((255, 255, 255), 0.85 * sstep(1.15, 0.7, np.hypot(ex / 10.5, ey / 3.3)))
c.over((255, 255, 255), 0.8 * sstep(2.8, 1.7, np.hypot(x - 43.5, y - 10.5)))
gloss = c.image()
check_slices(gloss, "gloss")
gloss.save(os.path.join(OUT, "gloss.png"))


# ---------- plate.png: the solid gym button's light (30 Nov, owner: "rounded bubbly looking buttons are ugly ... this is
# not a sea life game, this is GYM ARC") ----------
# A hard plate, not a jelly: square-ish corners (the art corner is 32 px; a button's 8 pt corner draws it at a quarter),
# a crisp light line along the top edge, a thin rim down the sides, a short sheen under the top edge, and a HARD darker
# lip along the bottom. No dome, no shine blob.
c = Canvas()
LIP = 20
c.over((0, 0, 0), np.interp(y, [YB, H - LIP], [0.0, 0.10]) * (y < H - LIP) * inside)          # the face darkens a little toward the lip
c.over((0, 0, 0), 0.34 * sstep(H - LIP - 0.6, H - LIP + 0.6, y) * inside)                       # the lip: one hard step
c.over((255, 255, 255), np.interp(y, [0, ST - 1], [0.20, 0.0]) * sstep(-3.0, -5.0, d))          # a short sheen under the top edge
rim = np.interp(y, [0, 12, ST, YB, H - LIP, H - LIP + 1], [0.8, 0.62, 0.14, 0.14, 0.14, 0.0])
c.over((255, 255, 255), rim * band(d, -6.0, -1.2, 0.8))                                         # the top line and the side rims
plate_art = c.image()
check_slices(plate_art, "plate")
plate_art.save(os.path.join(OUT, "plate.png"))


# ---------- glassrim.png: the glass card's edge (over black see-through glass) ----------
def glassrim(tinted):
    c = Canvas()
    # a faint sheen at the top, a soft glow hugging the whole edge, a darker floor (glass is thicker at the bottom)
    c.over((255, 255, 255), np.interp(y, [0, ST - 1], [0.11, 0.0]) * inside)
    c.over((255, 255, 255), 0.18 * np.exp(np.minimum(d, 0) / 6.0) * inside)
    c.over((0, 0, 0), 0.22 * sstep(YB, H, y) * inside)
    # the corner shine: a slanted white wedge in the top-left corner (TDS's corner notch), a faint one bottom-right
    c.over((255, 255, 255), 0.72 * sstep(1.0, 0.72, x / 46.0 + y / 31.0) * sstep(-2.5, -4.5, d))
    c.over((255, 255, 255), 0.22 * sstep(1.0, 0.72, (W - x) / 30.0 + (H - y) / 30.0) * sstep(-2.5, -4.5, d))
    # the rim light
    a = np.interp(y, [0, 14, ST, YB, H], [1.0, 0.95, 0.5, 0.5, 0.8]) * band(d, -3.6, -0.4, 0.7)
    rgb = np.ones(x.shape + (3,))
    if tinted:
        gold, cyan = np.array([1.0, 0.74, 0.32]), np.array([0.42, 0.84, 1.0])
        wg = sstep(31, 12, np.hypot(x, y - H))[..., None]              # bottom-left corner: warm
        wc = sstep(31, 12, np.hypot(x - W, y))[..., None]              # top-right corner: cool
        wb = (0.7 * sstep(31, 12, np.hypot(x - W, y - H)))[..., None]  # bottom-right: a little cool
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
    scale = min(corner / R, w / (SL + SR), h / (ST + SB))
    l, t, r, b = [int(round(v * scale)) for v in (SL, ST, SR, SB)]
    out = Image.new("RGBA", (w, h))
    xs, ys = [0, SL, W - SR, W], [0, ST, H - SB, H]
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
put(110, 38, 8, (108, 240, 74), (12, 142, 40), plate_art, (30, 30), edge=(6, 60, 20))
put(110, 38, 8, (92, 214, 255), (10, 104, 214), plate_art, (290, 30), edge=(6, 44, 96))
put(110, 38, 8, (255, 106, 106), (196, 22, 36), plate_art, (550, 30), edge=(84, 8, 14))
put(80, 30, 7, (255, 226, 120), (214, 140, 14), plate_art, (30, 130), edge=(92, 56, 4))
put(40, 16, 4, (255, 96, 96), (200, 24, 38), plate_art, (230, 140), edge=(84, 8, 14))
put(34, 34, 8, (255, 106, 106), (196, 22, 36), plate_art, (350, 126), edge=(84, 8, 14))
put(190, 62, 14, (30, 32, 38), (6, 7, 9), rimt, (30, 230), alpha=178)
put(52, 52, 9, (60, 20, 28), (14, 6, 8), rimw, (450, 240), alpha=200)
put(120, 26, 13, (28, 30, 36), (8, 9, 11), rimt, (600, 250), alpha=178)
sheet.convert("RGB").save(os.path.join(OUT, "check.png"))
print("ok")

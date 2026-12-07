"""GYM ARC pass/product badge v2 (Gym League recipe, our own frame).
One shared frame for every icon: dark navy outline, thick tier-colour bevel (lit top, dark bottom),
a thin steel inner rim, a dark field holding the art. The art (our character render, ChatGPT/Gemini
enhanced) fills the field; the head/shoulders may break the top edge if a cut-out is given.
Wordmark in code: Montserrat Black, white line over a tier-gradient line, navy stroke, drop shadow,
shine on the top half.

usage (from icons.py): badge(art_path, tier, words=("2X",), cutout_path=None) -> RGBA 512
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops

HERE = os.path.dirname(os.path.abspath(__file__))
FONT = os.path.join(HERE, "..", "..", "..", "..", "Games", "SpeedArc", "tools", "fonts", "Montserrat.ttf")
S = 512
NAVY = (14, 20, 38)
TIERS = {  # (bevel light, bevel dark, gradient word top, gradient word bottom)
    "red":    ((236, 52, 46),  (112, 8, 16),  (255, 140, 120), (220, 20, 24)),
    "gold":   ((250, 196, 60), (150, 86, 6), (255, 236, 130), (240, 150, 10)),
    "cyan":   ((60, 210, 250), (8, 90, 150), (150, 240, 255), (10, 160, 240)),
    "green":  ((80, 210, 70), (16, 110, 32), (190, 255, 150), (40, 190, 50)),
    "purple": ((170, 96, 250), (72, 24, 150), (220, 180, 255), (150, 70, 250)),
    "ice":    ((140, 210, 250), (40, 110, 180), (230, 248, 255), (100, 190, 255)),
    "blue":   ((80, 140, 250), (18, 46, 140), (190, 215, 255), (60, 120, 255)),
    "orange": ((255, 170, 70), (170, 70, 10),   (255, 236, 200), (255, 140, 30)),
}
R_OUT, OUTLINE, BEVEL, STEEL = 72, 7, 24, 0


def rr_mask(inset, radius):
    m = Image.new("L", (S * 4, S * 4), 0)
    ImageDraw.Draw(m).rounded_rectangle([inset * 4, inset * 4, (S - inset) * 4 - 1, (S - inset) * 4 - 1], radius=radius * 4, fill=255)
    return m.resize((S, S), Image.LANCZOS)


def vgrad(top, bot, h=S, w=S):
    t = np.linspace(0, 1, h)[:, None, None]
    g = np.array(top, np.float32) * (1 - t) + np.array(bot, np.float32) * t
    return Image.fromarray(np.repeat(g, w, axis=1).astype(np.uint8), "RGB")


def frame_layers(tier):
    """Lit metal bevel: a height map from the ring's distance field, shaded by a top-left light,
    tier-coloured metal with a specular ridge; thin navy outline outside, dark groove inside."""
    from scipy import ndimage as ndi
    lt, dk, _, _ = TIERS[tier]
    m0 = rr_mask(4, R_OUT)
    m1 = rr_mask(4 + OUTLINE, R_OUT - OUTLINE)
    m3 = rr_mask(4 + OUTLINE + BEVEL, R_OUT - OUTLINE - BEVEL)
    base = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    base.paste(Image.new("RGB", (S, S), NAVY), (0, 0), m0)
    ring = (np.asarray(m1) > 127) & ~(np.asarray(m3) > 127)
    d_out = ndi.distance_transform_edt(np.asarray(m1) > 127)
    d_in = ndi.distance_transform_edt(~(np.asarray(m3) > 127))
    # rounded profile: rises from both edges to a ridge 40% in from the outside
    t = np.clip(d_out / (d_out + d_in + 1e-6), 0, 1)
    h = np.where(t < 0.4, np.sin(t / 0.4 * np.pi / 2), np.cos((t - 0.4) / 0.6 * np.pi / 2) * 0.85 + 0.15) * BEVEL * 0.9
    h = ndi.gaussian_filter(h * ring, 1.2)
    gy, gx = np.gradient(h)
    n = np.dstack([-gx, -gy, np.ones_like(h)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
    L = np.array([-0.55, -0.65, 0.52]); L /= np.linalg.norm(L)
    lam = np.clip((n * L).sum(2), 0, 1)
    H = L + np.array([0, 0, 1.0]); H /= np.linalg.norm(H)
    spec = np.clip((n * H).sum(2), 0, 1) ** 40
    base_col = np.array(dk, np.float32) * 0.55 + np.array(lt, np.float32) * 0.45
    col = base_col[None, None] * (0.28 + 0.95 * lam[..., None]) + 255 * 0.85 * spec[..., None]
    # faint brushed-metal streaks along the ring
    rng = np.random.default_rng(3)
    streak = ndi.gaussian_filter(rng.normal(0, 1, (S, S)), (0.6, 6)) * 9
    col = np.clip(col + streak[..., None], 0, 255)
    rgba = np.zeros((S, S, 4), np.uint8); rgba[..., :3] = col.astype(np.uint8)
    rgba[..., 3] = (ring * 255).astype(np.uint8)
    rim = Image.fromarray(rgba)
    rim.putalpha(ImageChops.multiply(m1, ImageChops.invert(m3)))
    base.alpha_composite(rim)
    # dark groove + field
    base.paste(Image.new("RGB", (S, S), NAVY), (0, 0), m3)
    m4 = rr_mask(4 + OUTLINE + BEVEL + 3, R_OUT - OUTLINE - BEVEL - 3)
    base.paste(Image.new("RGB", (S, S), (8, 11, 22)), (0, 0), m4)
    return base, m4


def bolts(img, tier):
    d = ImageDraw.Draw(img)
    o = 4 + OUTLINE + BEVEL // 2
    for cx, cy in ((o + 30, o + 30), (S - o - 30, o + 30), (S - o - 30, S - o - 30), (o + 30, S - o - 30)):
        pass  # corners stay clean (bolts read as noise at 60 px)
    return img


CHROME = {  # top, upper-mid, horizon (dark band), bottom, extrusion
    "white":  ((255, 255, 255), (228, 232, 240), (128, 136, 154), (238, 242, 250), (58, 62, 78)),
    "red":    ((255, 150, 130), (246, 52, 44),   (128, 8, 14),    (255, 86, 66),   (84, 4, 10)),
    "gold":   ((255, 248, 196), (255, 206, 70),  (196, 96, 8),    (255, 214, 90),  (110, 52, 6)),
    "cyan":   ((210, 250, 255), (80, 220, 255),  (6, 92, 170),    (110, 236, 255), (8, 50, 104)),
    "green":  ((220, 255, 200), (110, 236, 90),  (18, 112, 34),   (140, 246, 110), (10, 66, 22)),
    "purple": ((240, 220, 255), (186, 120, 255), (76, 26, 160),   (206, 150, 255), (46, 14, 100)),
    "ice":    ((255, 255, 255), (186, 232, 255), (52, 124, 196),  (210, 242, 255), (24, 70, 130)),
    "blue":   ((220, 232, 255), (110, 160, 255), (22, 56, 170),   (140, 186, 255), (14, 32, 104)),
    "orange": ((255, 236, 200), (255, 160, 50),  (170, 64, 6),    (255, 184, 80),  (100, 36, 4)),
}
INK = (18, 14, 26)


def _font(size):
    f = ImageFont.truetype(FONT, size)
    try:
        f.set_variation_by_name("Black")
    except Exception:
        pass
    return f


def _chrome_fill(w, h, top, bot, c):
    """vertical chrome: c0->c1 over the top half, a hard horizon to c2, then c2->c3 to the bottom."""
    c0, c1, c2, c3 = [np.array(x, np.float32) for x in c[:4]]
    col = np.zeros((h, 3), np.float32)
    for yy in range(h):
        t = (yy - top) / max(1, (bot - top))
        if t < 0.52:
            u = np.clip(t / 0.52, 0, 1); col[yy] = c0 * (1 - u) + c1 * u
        else:
            u = np.clip((t - 0.52) / 0.48, 0, 1) ** 0.8; col[yy] = c2 * (1 - u) + c3 * u
    return Image.fromarray(np.repeat(col[:, None, :], w, axis=1).astype(np.uint8), "RGB")


def wordmark(lines, tier, width_frac=0.80, max_h=None):
    """GL-style chrome wordmark: chrome fill with a hard horizon, thin dark outline, solid 3D extrusion
    in the line's darker colour, soft drop shadow. lines: [(text, 'white'|'tier', scale)]."""
    lines = [(l[0], l[1], l[2] if len(l) > 2 else 1.0) for l in lines]
    f0 = _font(200)
    widest = max((f0.getbbox(t)[2] - f0.getbbox(t)[0]) * sc for t, _, sc in lines)
    common = 200 * (S * width_frac) / widest
    rendered = []
    for text, style, sc in lines:
        size = int(common * sc)
        f = _font(size)
        bb = f.getbbox(text)
        w, h = bb[2] - bb[0], bb[3] - bb[1]
        ol = max(3, size // 16)          # thin dark outline
        ex = max(4, size // 11)          # extrusion depth
        pad = ol + 6
        W, H = w + pad * 2, h + pad * 2 + ex + 8
        ox, oy = pad - bb[0], pad - bb[1]
        m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).text((ox, oy), text, font=f, fill=255)
        c = CHROME["white" if style == "white" else tier]
        # extrusion: the glyph mask swept down ex px
        ext = Image.new("L", (W, H), 0)
        for dy in range(1, ex + 1):
            ext = ImageChops.lighter(ext, ImageChops.offset(m, 0, dy))
        body = ImageChops.lighter(m, ext)
        outline = body.filter(ImageFilter.MaxFilter(ol * 2 + 1))
        res = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        sh = Image.new("RGBA", (W, H), (0, 0, 0, 0)); sh.putalpha(outline.filter(ImageFilter.GaussianBlur(4)).point(lambda v: int(v * 0.55)))
        res.alpha_composite(sh, (0, 3))
        ink = Image.new("RGBA", (W, H), INK + (0,)); ink.putalpha(outline); res.alpha_composite(ink)
        exl = Image.new("RGBA", (W, H), c[4] + (0,)); exl.putalpha(ext); res.alpha_composite(exl)
        # a thin dark line where the face meets the extrusion
        edge = ImageChops.subtract(m.filter(ImageFilter.MaxFilter(3)), m)
        el = Image.new("RGBA", (W, H), INK + (0,)); el.putalpha(edge.point(lambda v: int(v * 0.8))); res.alpha_composite(el)
        fill = _chrome_fill(W, H, pad, pad + h, c).convert("RGBA"); fill.putalpha(m); res.alpha_composite(fill)
        # thin bright rim on the top edge of each letter
        top_edge = ImageChops.subtract(m, ImageChops.offset(m, 0, 2))
        hl = Image.new("RGBA", (W, H), (255, 255, 255, 0)); hl.putalpha(top_edge.point(lambda v: int(v * 0.7))); res.alpha_composite(hl)
        rendered.append(res)
    gap = -int(common * 0.08)
    W = max(r.size[0] for r in rendered)
    H = sum(r.size[1] for r in rendered) + gap * (len(rendered) - 1)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    y = 0
    for r in rendered:
        out.alpha_composite(r, ((W - r.size[0]) // 2, y))
        y += r.size[1] + gap
    return out


def badge(art, tier, lines=None, cutout=None, word_y=0.70, word_w=0.80, art_zoom=1.0, art_dy=0):
    """art: RGB/RGBA image (square, dark bg). cutout: RGBA of the subject only (to break the top edge)."""
    base, field = frame_layers(tier)
    a = art.convert("RGBA")
    side = int(S * art_zoom)
    a = a.resize((side, side), Image.LANCZOS)
    layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    layer.alpha_composite(a, ((S - side) // 2, (S - side) // 2 + art_dy))
    fa = np.asarray(layer).copy()
    fa[..., 3] = (fa[..., 3].astype(np.float32) * np.asarray(field) / 255).astype(np.uint8)
    base.alpha_composite(Image.fromarray(fa))
    # inner shadow on the field edge (depth)
    edge = ImageChops.subtract(field, field.filter(ImageFilter.GaussianBlur(10)).point(lambda v: v))
    ish = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    inner = ImageChops.subtract(field, field.filter(ImageFilter.MinFilter(15)).filter(ImageFilter.GaussianBlur(8)))
    ish.paste(Image.new("RGB", (S, S), (0, 0, 0)), (0, 0), inner.point(lambda v: int(v * 0.7)))
    base.alpha_composite(ish)
    if cutout is not None:
        c = cutout.convert("RGBA").resize((side, side), Image.LANCZOS)
        cl = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        cl.alpha_composite(c, ((S - side) // 2, (S - side) // 2 + art_dy))
        ca = np.asarray(cl).copy()
        top_only = np.zeros((S, S), np.float32); top_only[: S // 2] = 1  # only the top half may break out
        ca[..., 3] = (ca[..., 3] * top_only).astype(np.uint8)
        # navy outline around the breaking part
        al = Image.fromarray(ca[..., 3]).filter(ImageFilter.MaxFilter(9))
        ol = Image.new("RGBA", (S, S), NAVY + (0,)); ol.putalpha(ImageChops.multiply(al, ImageChops.invert(rr_mask(4, R_OUT)).point(lambda v: 255 if v > 0 else 0)))
        base.alpha_composite(ol)
        base.alpha_composite(Image.fromarray(ca))
    if lines:
        w = wordmark(lines, tier, word_w)
        if w.size[0] > S * 0.94:
            w = w.resize((int(S * 0.94), int(w.size[1] * S * 0.94 / w.size[0])), Image.LANCZOS)
        base.alpha_composite(w, ((S - w.size[0]) // 2, int(min(S * word_y - w.size[1] / 2, S * 0.955 - w.size[1]))))
    return base

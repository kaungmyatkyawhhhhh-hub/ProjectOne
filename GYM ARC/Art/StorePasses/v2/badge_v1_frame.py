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
R_OUT, OUTLINE, BEVEL, STEEL = 104, 10, 26, 7


def rr_mask(inset, radius):
    m = Image.new("L", (S * 4, S * 4), 0)
    ImageDraw.Draw(m).rounded_rectangle([inset * 4, inset * 4, (S - inset) * 4 - 1, (S - inset) * 4 - 1], radius=radius * 4, fill=255)
    return m.resize((S, S), Image.LANCZOS)


def vgrad(top, bot, h=S, w=S):
    t = np.linspace(0, 1, h)[:, None, None]
    g = np.array(top, np.float32) * (1 - t) + np.array(bot, np.float32) * t
    return Image.fromarray(np.repeat(g, w, axis=1).astype(np.uint8), "RGB")


def frame_layers(tier):
    lt, dk, _, _ = TIERS[tier]
    m0 = rr_mask(4, R_OUT)                                   # outer silhouette
    m1 = rr_mask(4 + OUTLINE, R_OUT - OUTLINE)               # bevel area
    m2 = rr_mask(4 + OUTLINE + BEVEL, R_OUT - OUTLINE - BEVEL)          # steel rim
    m3 = rr_mask(4 + OUTLINE + BEVEL + STEEL, R_OUT - OUTLINE - BEVEL - STEEL)  # field
    base = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    base.paste(Image.new("RGB", (S, S), NAVY), (0, 0), m0)
    bev = vgrad(lt, dk)
    # top highlight band on the bevel
    hl = vgrad((255, 255, 255), (255, 255, 255))
    hlm = Image.fromarray((np.clip(1 - np.linspace(0, 1, S) * 3.0, 0, 1)[:, None] * 70 * np.ones((1, S))).astype(np.uint8))
    bev = Image.composite(hl, bev, hlm)
    # knurl: a fine diamond cross-hatch like a barbell grip (gym touch, subtle)
    y, x = np.mgrid[0:S, 0:S]
    k = ((np.abs(((x + y) % 9) - 4) < 1) | (np.abs(((x - y) % 9) - 4) < 1)).astype(np.float32)
    ba = np.asarray(bev).astype(np.float32) * (1 - 0.22 * k[..., None])
    bev = Image.fromarray(np.clip(ba, 0, 255).astype(np.uint8))
    base.paste(bev, (0, 0), m1)
    # inner dark groove line between bevel and steel
    base.paste(Image.new("RGB", (S, S), NAVY), (0, 0), rr_mask(4 + OUTLINE + BEVEL - 3, R_OUT - OUTLINE - BEVEL + 3))
    base.paste(vgrad((214, 222, 234), (84, 92, 108)), (0, 0), m2)
    base.paste(Image.new("RGB", (S, S), (8, 11, 22)), (0, 0), m3)
    return base, m3


def bolts(img, tier):
    d = ImageDraw.Draw(img)
    o = 4 + OUTLINE + BEVEL // 2
    for cx, cy in ((o + 30, o + 30), (S - o - 30, o + 30), (S - o - 30, S - o - 30), (o + 30, S - o - 30)):
        pass  # corners stay clean (bolts read as noise at 60 px)
    return img


def wordmark(lines, tier, width_frac=0.80, max_h=None):
    """lines: list of (text, style) with style 'white' or 'tier'. Returns RGBA sized to fit."""
    _, _, gt, gb = TIERS[tier]
    rendered = []
    f0 = ImageFont.truetype(FONT, 200)
    try:
        f0.set_variation_by_name("Black")
    except Exception:
        pass
    lines = [(l[0], l[1], l[2] if len(l) > 2 else 1.0) for l in lines]
    widest = max((f0.getbbox(t)[2] - f0.getbbox(t)[0]) * sc for t, _, sc in lines)
    common = int(200 * (S * width_frac) / widest)
    for text, style, sc in lines:
        size = int(common * sc)
        if max_h:
            size = min(size, int(max_h / len(lines) * 1.25))
        f = ImageFont.truetype(FONT, size)
        try:
            f.set_variation_by_name("Black")
        except Exception:
            pass
        bb = f.getbbox(text)
        w, h = bb[2] - bb[0], bb[3] - bb[1]
        pad = 26
        m = Image.new("L", (w + pad * 2, h + pad * 2), 0)
        ImageDraw.Draw(m).text((pad - bb[0], pad - bb[1]), text, font=f, fill=255)
        stroke = max(8, size // 11)
        so = Image.new("L", m.size, 0)
        ImageDraw.Draw(so).text((pad - bb[0], pad - bb[1]), text, font=f, fill=255, stroke_width=stroke, stroke_fill=255)
        if style == "white":
            fill = vgrad((255, 255, 255), (206, 214, 228), m.size[1], m.size[0])
        else:
            fill = vgrad(gt, gb, m.size[1], m.size[0])
        # shine: lighten the top half
        sh = np.zeros((m.size[1], m.size[0]), np.float32)
        top, bot = pad, pad + h
        mid = top + int(h * 0.48)
        sh[top:mid] = 0.28
        fill = Image.composite(Image.new("RGB", m.size, (255, 255, 255)), fill, Image.fromarray((sh * 255).astype(np.uint8)))
        L = Image.new("RGBA", m.size, (0, 0, 0, 0))
        shadow = Image.new("RGBA", m.size, (0, 0, 0, 0))
        shadow.paste(Image.new("RGB", m.size, (0, 0, 0)), (0, 0), so.filter(ImageFilter.GaussianBlur(3)))
        sa = np.asarray(shadow).copy(); sa[..., 3] = (sa[..., 3] * 0.65).astype(np.uint8)
        shadow = Image.fromarray(sa)
        L.alpha_composite(shadow, (0, max(4, size // 22)))
        L.paste(Image.new("RGB", m.size, NAVY), (0, 0), so) if False else None
        out = Image.new("RGBA", m.size, (0, 0, 0, 0))
        out.alpha_composite(shadow, (0, 0)) if False else None
        st = Image.new("RGBA", m.size, NAVY + (0,)); st.putalpha(so)
        fl = fill.convert("RGBA"); fl.putalpha(m)
        res = Image.new("RGBA", (m.size[0], m.size[1] + 8), (0, 0, 0, 0))
        res.alpha_composite(shadow, (0, max(4, size // 22)))
        res.alpha_composite(st)
        res.alpha_composite(fl)
        rendered.append((res, pad))
    gap = -30
    W = max(r.size[0] for r, _ in rendered)
    H = sum(r.size[1] for r, _ in rendered) + gap * (len(rendered) - 1)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    y = 0
    for r, pad in rendered:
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
        base.alpha_composite(w, ((S - w.size[0]) // 2, int(S * word_y - w.size[1] / 2)))
    return base

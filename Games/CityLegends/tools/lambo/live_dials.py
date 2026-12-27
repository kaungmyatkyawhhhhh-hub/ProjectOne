"""The second pass of the dashboards (27 Dec 2026): what stood still in them comes alive.

cluster_live.py draws each dashboard as it is live in the game today: some small needles and bars are painted still in its
picture. With `on = True` the same builders leave those out and hand over live ones instead (needles, bars that fill, marker
lines that slide). tools/moves/dash_live.py draws both, takes the difference and packs it into ONE extra picture a dashboard
(imports/sync/moves/dash_<name>.png): the uploaded pictures stay as they are.

Values a piece can follow (client/EngineSim.lua): waterC, oilC (Celsius), oilBar, boostBar, volt, waterCH (0 = C, 1 = H, with
the real gauge's long stand in the middle), fuel (0-1), charge (0-1)."""
import math

on = False


def _l(sp, name):
    if not hasattr(sp, name):
        setattr(sp, name, [])
    return getattr(sp, name)


def bar(sp, art, box, bind, grow, pts, steps=0, poly=None, black=False):
    """a piece of an Art that shows only as far as its value: grow = up / down / right / left; pts = (value, share)"""
    im, left, top = sp.box(art, box, poly, black=black)
    _l(sp, "bars").append({"im": im, "left": left, "top": top, "bind": bind, "grow": grow, "pts": pts, "steps": steps})


def slide(sp, length, half, col, bind, pts, glow=None, core=None):
    """a short marker line that moves: pts = (value, x, y, degrees clockwise from upright), x y its middle"""
    from cluster_live import needle_sprite

    parts = []
    if glow:
        parts.append((-length / 2 - half, length / 2 + half, half * 2.4, half * 2.4, glow))
    parts.append((-length / 2, length / 2, half, half, col))
    if core:
        parts.append((-length / 2 + half, length / 2 - half, half * 0.4, half * 0.4, core))
    im = needle_sprite(sp, length / 2, length / 2, parts)
    _l(sp, "slides").append({"im": im, "bind": bind, "pts": [(v, x - sp.ox, y - sp.oy, r) for v, x, y, r in pts]})


def needle(sp, c, length, tail, w, col, bind, pts, core=None, cap=0.0, cap_col=(18, 18, 20), cap_line=None, w_end=None, r0=None):
    """a small needle: w = its width at the hub, w_end at the tip; r0: where the blade starts (behind a cover)"""
    from cluster_live import add_needle, needle_sprite

    a, b = w / 2, (w_end if w_end is not None else w * 0.7) / 2
    s = -tail if r0 is None else r0
    parts = [(s, length, a, b, col)]
    if core:
        parts.append((max(s, 0) + length * 0.04, length * 0.95, a * 0.34, b * 0.34, core))
    im = needle_sprite(sp, length, max(tail, cap), parts, hub=cap, hub_col=cap_col, hub_line=cap_line)
    add_needle(sp, im, c[0], c[1], bind, pts)


def ang(p, q):
    """degrees clockwise from upright of the line from p to q"""
    return math.degrees(math.atan2(q[0] - p[0], -(q[1] - p[1])))


look = None  # "blue": the Ronin CP9A's blue faces on the drawing its darker sisters share


def _faces(sp, discs, foot):
    """(the picture as numbers, how red each pixel is, how much of it lies on a face)"""
    import numpy as np
    from PIL import Image, ImageDraw, ImageFilter

    a = np.asarray(sp.bg.convert("RGB")).astype(float)
    h, w = a.shape[:2]
    k = w / sp.W
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    for (x, y), r in discs:
        x, y = (x - sp.ox) * k, (y - sp.oy) * k
        d.ellipse([x - r * k, y - r * k, x + r * k, y + r * k], fill=255)
    d.rectangle([(discs[1][0][0] - discs[1][1] - sp.ox) * k, (foot - sp.oy) * k, (discs[1][0][0] + discs[1][1] - sp.ox) * k, h], fill=0)
    inside = np.asarray(m.filter(ImageFilter.GaussianBlur(1.0))).astype(float) / 255
    red = np.clip((a[..., 0] - np.maximum(a[..., 1], a[..., 2]) - 14) / 150, 0, 1)
    return a, red, inside, k


def dark_faces(sp, discs, foot):
    import numpy as np
    from PIL import Image

    a, red, inside, k = _faces(sp, discs, foot)
    lum = a.mean(axis=2)
    on = inside * np.clip((128 - lum) / 20, 0, 1) * (1 - red)
    face = lum[..., None] * np.array([0.50, 0.25, 0.28])
    out = a * (1 - on[..., None]) + face * on[..., None]
    ink = np.array([255.0, 84.0, 44.0])
    r = np.clip(red * 1.7, 0, 1)[..., None]
    near = np.array([38.0, 19.0, 21.0])
    out = np.where(red[..., None] > 0.02, ink * r + (inside[..., None] * near + (1 - inside[..., None]) * out) * (1 - r), out)
    return Image.fromarray(np.clip(out, 0, 255).astype("uint8"))


def blue_faces(sp, discs, foot, band):
    """band = (dial middle, first and last angle, inner radius) of the red zone that stays red"""
    import numpy as np
    from PIL import Image, ImageFilter

    a, red, inside, k = _faces(sp, discs, foot)
    h, w = red.shape
    yy, xx = np.mgrid[0:h, 0:w]
    (cx, cy), a0, a1, r0 = band
    px, py = xx / k + sp.ox - cx, yy / k + sp.oy - cy
    r, th = np.hypot(px, py), np.degrees(np.arctan2(px, -py))
    keep = (r > r0) & (r < discs[0][1]) & (th > a0) & (th < a1)
    lum = a.mean(axis=2)
    # the plate round the faces: plain grey instead of the carbon weave
    soft = np.asarray(Image.fromarray(np.clip(lum, 0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(5 * k))).astype(float)
    weave = (1 - inside) * np.clip((lum - 30) / 25, 0, 1) * (1 - red) * (np.abs(a[..., 0] - a[..., 2]) < 24)
    grey = (soft * 0.35 + 66)[..., None] * np.array([1.0, 1.01, 1.03])
    out = a * (1 - weave[..., None]) + grey * weave[..., None]
    dark = inside * np.clip((56 - lum) / 14, 0, 1) * (1 - red)
    face = np.array([20.0, 95.0, 166.0]) * (0.62 + np.clip(lum, 0, 40)[..., None] / 40 * 0.42)
    out = out * (1 - dark[..., None]) + face * dark[..., None]
    q = np.clip(red * 1.5, 0, 1)[..., None]
    base = np.array([18.0, 86.0, 152.0])
    ink = np.where(keep[..., None], np.array([236.0, 40.0, 30.0]), np.array([246.0, 248.0, 250.0]))
    on = (red > 0.02) & (inside > 0.5)
    out = np.where(on[..., None], ink * q + base * (1 - q), out)
    return Image.fromarray(np.clip(out, 0, 255).astype("uint8"))

# GYM ARC flat Blade Ball kit art (8 Dec 2026). Owner: "this dont look like blade ball's style".
# Recipe: Research/2026-12-07 Blade Ball shop buttons and labels study.md (Build recipe).
# Outputs white art (tinted in game by a UIGradient / ImageColor3), 9-slice safe: every highlight sits in a side slice.
import numpy as np, math, os
from PIL import Image, ImageDraw
from scipy import ndimage
OUT = os.path.dirname(os.path.abspath(__file__))
SS = 4

def shape(w, h, poly_fn, r):
    """white rounded polygon: Minkowski of an inset polygon with a disk r (supersampled)."""
    W, H = w * SS, h * SS
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).polygon([(x * SS, y * SS) for x, y in poly_fn(r)], fill=255)
    inside = np.array(m) > 127
    d = ndimage.distance_transform_edt(~inside)
    a = np.clip((r * SS - d) / SS + 0.5, 0, 1) if r > 0 else inside.astype(float)
    a = a.reshape(h, SS, w, SS).mean(axis=(1, 3))
    return a

def para(w, h, slant_deg, r):
    dx = h * math.tan(math.radians(slant_deg))
    def poly(rr):
        # inset by rr (approx: shrink the parallelogram along its normals)
        k = rr / math.cos(math.radians(slant_deg))
        return [(dx + k, rr), (w - rr - (k - rr) - 0.0, rr), (w - dx - k, h - rr), (k + (rr - rr), h - rr)]
    def poly2(rr):
        k = rr / math.cos(math.radians(slant_deg))
        return [(dx + k * 0.9 + rr * 0.1, rr), (w - k, rr), (w - dx - k * 0.9 - rr * 0.1, h - rr), (k, h - rr)]
    return shape(w, h, poly2, r), dx

def rect(w, h, r):
    return shape(w, h, lambda rr: [(rr, rr), (w - rr, rr), (w - rr, h - rr), (rr, h - rr)], r)

def stripes(w, h, body, centres, width, ang_deg, alpha):
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    t = math.tan(math.radians(ang_deg))
    out = np.zeros((h, w))
    for cx in centres:
        # a band leaning right: x - (h - y) * tan(ang)
        u = xx - cx + (yy - h / 2) * t
        out = np.maximum(out, np.clip(width / 2 - np.abs(u) + 0.5, 0, 1))
    return out * alpha * body

def save(a, name, rgb=(255, 255, 255)):
    img = np.zeros(a.shape + (4,), np.uint8)
    img[..., 0], img[..., 1], img[..., 2] = rgb
    img[..., 3] = np.clip(a * 255 + 0.5, 0, 255).astype(np.uint8)
    Image.fromarray(img, "RGBA").save(os.path.join(OUT, name))
    print(name, a.shape[::-1])

# 1) slanted slab 1024x256, 15 deg, corner 19 (= 3 px at a 40 px slab). Slices: x 300..724, y 127..129.
W, H = 1024, 256
slab, dx = para(W, H, 15, 19)
save(slab, "slab15_body.png")
# stripes at 35 deg, 12% of a ~170 px wide in-game slab ~= 20 px there ~= 120 px here; only inside the side slices.
save(stripes(W, H, slab, [175, 805, 905], 70, 35, 0.12), "slab15_stripes.png")
# 2) straight bar 1024x256, corner 32 (= 5 px at 40 px). Same slices.
bar = rect(W, H, 32)
save(bar, "bar5_body.png")
save(stripes(W, H, bar, [140, 860], 64, 35, 0.10), "bar5_stripes.png")
# 3) square tile 256x256 (gift tile / badges), corner 32, slices 100..156
tile = rect(256, 256, 32)
save(tile, "tile5_body.png")

# 4) solid Robux mark (our own drawing: a rounded hexagon ring with a square hole), white + a 1-colour outline copy
def hexagon(cx, cy, R):
    return [(cx + R * math.cos(math.radians(60 * i - 90)), cy + R * math.sin(math.radians(60 * i - 90))) for i in range(6)]
S = 256
def robux_alpha(grow):
    outer = shape(S, S, lambda rr: hexagon(S / 2, S / 2, 104 + grow - rr), 18)
    hole = shape(S, S, lambda rr: [(S/2 - 34 + grow + rr, S/2 - 34 + grow + rr), (S/2 + 34 - grow - rr, S/2 - 34 + grow + rr),
                                     (S/2 + 34 - grow - rr, S/2 + 34 - grow - rr), (S/2 - 34 + grow + rr, S/2 + 34 - grow - rr)], 6) if grow < 30 else np.zeros((S, S))
    return np.clip(outer - hole, 0, 1)
save(robux_alpha(0), "robux_fill.png")
save(robux_alpha(16), "robux_outline.png")

# 5) solid gift box (white): lid, box, ribbon gaps, bow loops
def gift_alpha(grow):
    g = grow
    a = np.zeros((S, S))
    a = np.maximum(a, rect_at(36 - g, 92 - g, 220 + g, 138 + g, 10 + g))      # lid
    a = np.maximum(a, rect_at(50 - g, 144 - g, 206 + g, 230 + g, 10 + g))     # box
    for cx in (98, 158):                                                       # bow loops
        a = np.maximum(a, ellipse_at(cx, 66, 34 + g, 26 + g))
    if g == 0:
        cut = np.maximum(rect_at(119, 92, 137, 230, 0), rect_at(36, 138, 220, 144, 0))  # ribbon gaps read as lines
        a = np.clip(a - cut, 0, 1)
        for cx in (98, 158):
            a = np.clip(a - ellipse_at(cx, 66, 14, 9), 0, 1)
    return a
def rect_at(x0, y0, x1, y1, r):
    return shape(S, S, lambda rr: [(x0 + rr, y0 + rr), (x1 - rr, y0 + rr), (x1 - rr, y1 - rr), (x0 + rr, y1 - rr)], r)
def ellipse_at(cx, cy, rx, ry):
    yy, xx = np.mgrid[0:S, 0:S].astype(float)
    d = np.sqrt(((xx + 0.5 - cx) / rx) ** 2 + ((yy + 0.5 - cy) / ry) ** 2)
    return np.clip((1 - d) * min(rx, ry) + 0.5, 0, 1)
save(gift_alpha(0), "gift_fill.png")
save(gift_alpha(12), "gift_outline.png")

# preview on the real colours
def comp(base, layers, size):
    pass


# ---- v2 (owner sketch 8 Dec: owner_sketch_blue_TARGET.png) ----
# slab: slanted LEFT edge, vertical RIGHT edge; the right end is a deeper angled wedge (separate image, tinted per style);
# broad light diagonal bands (not thin lines); text bigger (in game). Robux = hollow hex RING + centre square.
def trap(w, h, slant_deg, r):
    dx = h * math.tan(math.radians(slant_deg))
    k = r / math.cos(math.radians(slant_deg))
    return shape(w, h, lambda rr: [(dx + k * 0.9 + rr * 0.1, rr), (w - rr, rr), (w - rr, h - rr), (k, h - rr)], r), dx
W, H = 1024, 256
body2, dx = trap(W, H, 15, 19)
save(body2, "slab15v2_body.png")
# deeper wedge on the right end: from a thin top to ~0.3h wide at the bottom
wedge = shape(W, H, lambda rr: [(W - 46, -40), (W + 40, -40), (W + 40, H + 40), (W - 46 - H * 0.36, H + 40)], 0)
save(wedge * body2, "slab15v2_wedge.png")
# broad light bands, steep (60 deg from horizontal), one in each side slice
save(stripes(W, H, body2, [205, 790], 118, 30, 0.16), "slab15v2_bands.png")
bar2 = rect(W, H, 32)
save(stripes(W, H, bar2, [150, 850], 110, 30, 0.14), "bar5v2_bands.png")

def robux_ring_alpha(grow):
    R, t, q = 112, 30, 26          # outer radius, ring thickness, half the centre square
    outer = shape(S, S, lambda rr: hexagon(S / 2, S / 2, R + grow - rr), 14)
    inner = shape(S, S, lambda rr: hexagon(S / 2, S / 2, R - t - grow - rr), 8)
    ring = np.clip(outer - inner, 0, 1)
    sq = shape(S, S, lambda rr: [(S/2 - q - grow + rr, S/2 - q - grow + rr), (S/2 + q + grow - rr, S/2 - q - grow + rr),
                                 (S/2 + q + grow - rr, S/2 + q + grow - rr), (S/2 - q - grow + rr, S/2 + q + grow - rr)], 4)
    return np.maximum(ring, sq)
save(robux_ring_alpha(0), "robux2_fill.png")
save(robux_ring_alpha(20), "robux2_outline.png")  # (v3: thicker ink, as in the sketch)

# ---- v3 (owner: "i meant the shape of the button"): v1's faint thin stripes on the v2 shape (slanted left, vertical right)
save(stripes(W, H, body2, [175, 805, 905], 70, 35, 0.12), "slab15v3_stripes.png")

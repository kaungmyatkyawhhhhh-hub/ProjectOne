"""Star for the star bar: left = won (gold, ten facets), right = empty (dark, sunk in). Usage: python stars.py out.png"""
import math, sys
from PIL import Image, ImageDraw, ImageFilter
N, K = 256, 4  # drawn four times bigger, then shrunk
def pts(r1, r2, c, dy=0):
    return [(c + (r1 if i % 2 == 0 else r2) * math.sin(math.pi * i / 5), c + dy - (r1 if i % 2 == 0 else r2) * math.cos(math.pi * i / 5)) for i in range(10)]
def grow(im, px):
    return im.filter(ImageFilter.GaussianBlur(px / 2)).point(lambda v: 255 if v > 40 else 0) if px else im
def shape(r1, r2, c, dy, rnd):  # a star with round tips
    m = Image.new("L", (N * K, N * K), 0)
    p = pts(r1 - rnd, r2 - rnd * 0.5, c, dy)
    d = ImageDraw.Draw(m); d.polygon(p, fill=255); d.line(p + [p[0], p[1]], fill=255, width=int(rnd * 2), joint="curve")
    for q in p: d.ellipse([q[0] - rnd, q[1] - rnd, q[0] + rnd, q[1] + rnd], fill=255)
    return m
def star(on):
    c, dy, im = N * K / 2, 26, Image.new("RGBA", (N * K, N * K), (0, 0, 0, 0))
    outer, inner = shape(480, 262, c, dy, 74), shape(424, 214, c, dy, 48)
    im.paste((20, 14, 32, 255), (0, 0), outer)
    face = Image.new("RGBA", im.size, (0, 0, 0, 0)); d = ImageDraw.Draw(face)
    p = pts(620, 262, c, dy)
    for i in range(10):  # light from the upper left, one shade per facet
        a, b = p[i], p[(i + 1) % 10]
        nx, ny = (a[0] + b[0]) / 2 - c, (a[1] + b[1]) / 2 - c - dy
        side = 1 if i % 2 == 0 else -1  # the two halves of a ray lean apart
        ang = math.atan2(ny, nx) + side * 0.95
        l = 0.5 + 0.5 * math.cos(ang - math.radians(-125))
        lo, hi = ((228, 128, 16), (255, 232, 104)) if on else ((38, 40, 66), (74, 78, 112))
        d.polygon([(c, c + dy), a, b], fill=tuple(int(lo[j] + (hi[j] - lo[j]) * l) for j in range(3)) + (255,))
    im.paste(face, (0, 0), inner)
    return im.resize((N, N), Image.LANCZOS)
sheet = Image.new("RGBA", (N * 2, N), (0, 0, 0, 0))
sheet.paste(star(True), (0, 0)); sheet.paste(star(False), (N, 0))
sheet.save(sys.argv[1])

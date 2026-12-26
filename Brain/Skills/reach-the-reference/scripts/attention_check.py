"""attention_check.py - where does a screenshot pull the eye?

A ROUGH STAND-IN FOR EYES, not a measurement of people. It only sees local differences in
brightness and colour strength plus a centre bias. It does not know faces, text, arrows,
movement, size on a real phone or what the player is looking for. FAIL = look again;
PASS = not proof that a child finds it.

Needs Pillow and numpy.
  python attention_check.py shot.png [--box x0,y0,x1,y1] [--out sheet.jpg] [--no-centre]
Box = what should be seen first, in the screenshot's pixels, or fractions 0..1.
PASS = one of the top 3 spots lies in the box (the rank is printed). Exit code 1 = FAIL.
Without --no-centre the middle of the screen gets up to 2x the weight of the corners.
"""
import argparse, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

WIDTH = 800


def box_blur(a, r, axis):
    pad = [(0, 0), (0, 0)]
    pad[axis] = (r + 1, r)
    c = np.cumsum(np.pad(a, pad, mode="edge"), axis=axis)
    n = c.shape[axis]
    k = 2 * r + 1
    return (c.take(range(k, n), axis=axis) - c.take(range(0, n - k), axis=axis)) / k


def blur(a, r):
    r = max(1, int(r))
    for _ in range(3):
        a = box_blur(box_blur(a, r, 0), r, 1)
    return a


def lab(rgb):
    c = rgb / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    m = np.array([[.4124, .3576, .1805], [.2126, .7152, .0722], [.0193, .1192, .9505]])
    x = c @ m.T / np.array([.9505, 1.0, 1.089])
    f = np.where(x > 0.008856, np.cbrt(x), 7.787 * x + 16 / 116)
    return 116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])


def attention(rgb, centre=True):
    L, a, b = lab(rgb)
    C = np.hypot(a, b)
    h, w = L.shape
    total = np.zeros_like(L)
    for small, big in ((.008, .05), (.02, .10), (.035, .18)):
        s, g = small * w, big * w
        dl = np.abs(blur(L, s) - blur(L, g))
        dab = np.hypot(blur(a, s) - blur(a, g), blur(b, s) - blur(b, g))
        dc = np.maximum(blur(C, s) - blur(C, g), 0)   # stronger colour than its surroundings
        total += dl + 0.5 * dab + 0.5 * dc
    total = blur(total, .025 * w)
    if centre:
        y, x = np.mgrid[0:h, 0:w]
        g = np.exp(-(((x - w / 2) / (.35 * w)) ** 2 + ((y - h / 2) / (.35 * h)) ** 2))
        total *= 0.5 + 0.5 * g
    return total / (total.max() + 1e-9), L, C


def same_blob(m, j, i):
    """pixels joined to the peak that stay above 55% of it = the same object"""
    ok = m >= 0.55 * m[j, i]
    blob = np.zeros(m.shape, bool)
    blob[j, i] = True
    while True:
        g = blob.copy()
        g[1:] |= blob[:-1]; g[:-1] |= blob[1:]; g[:, 1:] |= blob[:, :-1]; g[:, :-1] |= blob[:, 1:]
        g &= ok
        if g.sum() == blob.sum():
            return blob
        blob = g


def top_spots(m, n=3):
    work = m.copy()
    h, w = m.shape
    y, x = np.mgrid[0:h, 0:w]
    out = []
    for _ in range(n):
        j, i = np.unravel_index(np.argmax(work), m.shape)
        out.append((int(i), int(j), float(work[j, i])))
        work[same_blob(m, j, i) | ((x - i) ** 2 + (y - j) ** 2 < (.12 * w) ** 2)] = -1
    return out


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("image")
    p.add_argument("--box")
    p.add_argument("--out")
    p.add_argument("--no-centre", action="store_true")
    a = p.parse_args()

    im = Image.open(a.image).convert("RGB")
    k = WIDTH / im.width
    small = im.resize((WIDTH, round(im.height * k)), Image.LANCZOS)
    rgb = np.asarray(small, dtype=float)
    h = small.height
    m, L, C = attention(rgb, not a.no_centre)
    spots = top_spots(m)

    box, verdict = None, "no box given"
    if a.box:
        v = [float(t) for t in a.box.split(",")]
        if max(v) <= 1:
            v = [v[0] * im.width, v[1] * im.height, v[2] * im.width, v[3] * im.height]
        box = [int(t * k) for t in v]
        x0, y0, x1, y1 = box
        if not (0 <= x0 < x1 <= WIDTH and 0 <= y0 < y1 <= h):
            sys.exit("box is empty or outside the picture")
        hit = [n for n, (i, j, _) in enumerate(spots, 1) if x0 <= i <= x1 and y0 <= j <= y1]
        verdict = f"PASS (rank {hit[0]})" if hit else "FAIL"
        # box against a ring of half its size around it
        px, py = (x1 - x0) // 2, (y1 - y0) // 2
        ring = np.zeros(L.shape, bool)
        ring[max(0, y0 - py):y1 + py, max(0, x0 - px):x1 + px] = True
        ring[y0:y1, x0:x1] = False
        inside = (slice(y0, y1), slice(x0, x1))
        print(f"box brightness L* {L[inside].mean():.0f} / around {L[ring].mean():.0f}; "
              f"colour strength {C[inside].mean():.0f} / around {C[ring].mean():.0f}; "
              f"box peak attention {m[inside].max():.2f} (1.00 = strongest on screen)")

    print(verdict)
    print(f"strong colour (chroma over 40) on {100 * (C > 40).mean():.1f}% of the screen")
    for n, (i, j, s) in enumerate(spots, 1):
        print(f"  spot {n}: x={i / k:.0f} y={j / k:.0f} strength {s:.2f}")

    def mark(base):
        d = ImageDraw.Draw(base)
        if box:
            d.rectangle(box, outline=(0, 255, 255), width=3)
        for n, (i, j, _) in enumerate(spots, 1):
            d.ellipse([i - 22, j - 22, i + 22, j + 22], outline=(255, 0, 255), width=4)
            d.rectangle([i - 8, j - 8, i + 8, j + 8], fill=(255, 0, 255))
            d.text((i - 3, j - 6), str(n), fill=(255, 255, 255))
        return base

    heat = np.zeros_like(rgb)
    heat[..., 0] = np.clip(m * 2, 0, 1) * 255
    heat[..., 1] = np.clip(m * 2 - 1, 0, 1) * 255
    heat[..., 2] = (1 - m) * 90
    grey = small.convert("L").convert("RGB")
    panels = [("original + top 3 + box: " + verdict, mark(small.copy())), ("grey (value only)", grey),
              ("blurred (squint)", small.filter(ImageFilter.GaussianBlur(WIDTH * .012))),
              ("attention", mark(Image.fromarray((0.35 * np.asarray(grey) + 0.65 * heat).astype("uint8"))))]
    sheet = Image.new("RGB", (WIDTH * 2 + 6, (h + 18) * 2), "white")
    d = ImageDraw.Draw(sheet)
    for n, (title, panel) in enumerate(panels):
        x, y = (n % 2) * (WIDTH + 6), (n // 2) * (h + 18)
        d.text((x + 4, y + 3), title, fill="black")
        sheet.paste(panel, (x, y + 18))
    out = a.out or os.path.splitext(a.image)[0] + "_attention.jpg"
    sheet.save(out, quality=88)
    print("sheet:", out)
    sys.exit(1 if verdict == "FAIL" else 0)


if __name__ == "__main__":
    main()

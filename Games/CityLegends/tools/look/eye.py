"""eye.py: where does the eye go first in a picture? (26 Dec 2026)

    python tools/look/eye.py picture.jpg                          the three first places, and a small marked picture in the temp folder
    python tools/look/eye.py picture.jpg --box 0,43,714,514       only this part of a sheet (pixels x0,y0,x1,y1)
    python tools/look/eye.py picture.jpg --goal 900,460,1040,660  also: how well does the thing they SHOULD see do?
    python tools/look/eye.py picture.jpg --out marked.jpg --json  where to save the marked picture; numbers as JSON
    python tools/look/eye.py picture.jpg --skip 860,980,1240,1315 leave this out (your own car: you know where it is); more than one: a,b,c,d;e,f,g,h
    python tools/look/eye.py --test                               six made-up pictures with a known answer

--goal and --skip are in pixels of the whole picture, like --box.

What it does: the eye jumps to what differs from what is round it. For every spot the tool asks how much its light, its
colour (red/green, blue/yellow) and its strength of colour differ from the ring round it, at four sizes. A map where ONE
spot sticks out counts more than a map full of equal spots (Itti, Koch & Niebur 1998, the idea, not their code). The middle
of the picture counts a little more. 1, 2, 3 = the strongest spots, each one switched off before the next is looked for.

GOAL: PASS = the goal is place 1 or 2.
  bright10 / sat10 = how much of the goal lies in the brightest / the most colourful tenth of the picture (chance = 10 %).
  step = its light against the ring round it, as a contrast ratio (1.0 = none; under 1.5 it melts into the street).
Good goals so far (26 Dec): a goal light of 61,255,143, as wide as 0.04 x its distance, is place 1 in nine of nine pictures.

It can't: know faces, words, movement or sound (all four pull harder than colour). It was not tested against a real eye
tracker. Use it to compare two pictures of the same place, not as the truth about one. Needs Pillow and numpy.
"""
import argparse
import json
import os
import sys
import tempfile

import numpy as np
from PIL import Image, ImageDraw, ImageFont

WIDE = 384  # the picture is measured at this width
SIZES = (0.012, 0.024, 0.048, 0.09)  # sizes of a spot, share of the width; its ring is RING times as big
RING = 4.0
WEIGHT = {"light": 1.0, "colour": 1.0, "strong": 0.8}
MIDDLE = 0.35  # how much less the far corners count
OFF = 0.11  # how far round a found place is switched off, share of the width
GRID = (12, 7)


def blur(a, sigma):
    """three box blurs = nearly a Gaussian"""
    r = max(1, int(round(sigma * 0.95)))
    for axis in (0, 1):
        for _ in range(3):
            p = np.concatenate([np.repeat(a.take([0], axis), r + 1, axis), a, np.repeat(a.take([-1], axis), r, axis)], axis)
            c = np.cumsum(p, axis, dtype=np.float64)
            n = a.shape[axis]
            a = (c.take(range(2 * r + 1, 2 * r + 1 + n), axis) - c.take(range(0, n), axis)) / (2 * r + 1)
    return a


def lab(rgb):
    """0..1 sRGB -> L 0..100, a (green-red), b (blue-yellow), and the real light Y 0..1"""
    lin = np.where(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055) ** 2.4)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = lin @ m.T
    f = np.where(xyz / [0.9505, 1, 1.089] > 0.008856, np.cbrt(xyz / [0.9505, 1, 1.089]), 7.787 * xyz / [0.9505, 1, 1.089] + 16 / 116)
    return 116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2]), xyz[..., 1]


def lonely(m):
    """0..1, and weak when many spots are equally strong"""
    m = np.maximum(m, 0)
    top = m.max()
    if top < 1e-6:
        return m
    m = m / top
    h, w = m.shape
    k = max(4, w // 16)
    tops = [m[y : y + k, x : x + k].max() for y in range(0, h, k) for x in range(0, w, k)]
    tops = [t for t in tops if 0.05 < t < 0.999]
    return m * (1 - (float(np.mean(tops)) if tops else 0)) ** 2


def pull(img):
    """the map of how hard each spot pulls (0..1), and the plain layers"""
    w = min(WIDE, img.width)
    img = img.convert("RGB").resize((w, max(8, round(img.height * w / img.width))), Image.LANCZOS)
    L, a, b, Y = lab(np.asarray(img, np.float64) / 255)
    C = np.hypot(a, b)
    maps = {"light": 0, "colour": 0, "strong": 0}
    for s in SIZES:
        near, ring = s * w / 2, s * w / 2 * RING
        d = {k: blur(v, near) - blur(v, ring) for k, v in (("L", L), ("a", a), ("b", b), ("C", C))}
        # (a bright spot pulls more than a dark one, a strong colour more than a grey one)
        maps["light"] = maps["light"] + lonely(np.where(d["L"] > 0, d["L"], -0.5 * d["L"]))
        maps["colour"] = maps["colour"] + lonely(np.hypot(d["a"], d["b"]))
        maps["strong"] = maps["strong"] + lonely(d["C"])
    # each layer only as loud as it is in the picture: a grey picture has no colour that pulls
    loud = {"light": min(1, np.ptp(L) / 60), "colour": min(1, np.percentile(C, 99.5) / 45), "strong": min(1, np.percentile(C, 99.5) / 45)}
    s = sum(WEIGHT[k] * loud[k] * lonely(m) for k, m in maps.items())
    h = s.shape[0]
    yy, xx = np.mgrid[0:h, 0:w]
    s = s * (1 - MIDDLE * np.clip(np.hypot((xx - w / 2) / (w / 2), (yy - h / 2) / (h / 2)) / 1.414, 0, 1))
    return s / max(s.max(), 1e-9), L, C, Y


def places(s, n=3):
    s = s.copy()
    h, w = s.shape
    yy, xx = np.mgrid[0:h, 0:w]
    out = []
    for _ in range(n):
        y, x = np.unravel_index(int(s.argmax()), s.shape)
        if s[y, x] <= 0:
            break
        out.append((float(x) / w, float(y) / h, float(s[y, x])))
        s[np.hypot(xx - x, yy - y) < OFF * w] = 0
    return out


def where(x, y):
    return ("top" if y < 0.34 else "middle" if y < 0.67 else "bottom") + " " + ("left" if x < 0.34 else "centre" if x < 0.67 else "right")


def look(img, goal=None, skip=()):
    """img: a PIL picture; goal: x0,y0,x1,y1 in its pixels; skip: boxes that don't count. Returns the numbers and the map."""
    s, L, C, Y = pull(img)
    h, w = s.shape
    for x0, y0, x1, y1 in skip:
        s[max(0, round(y0 * h / img.height)) : round(y1 * h / img.height), max(0, round(x0 * w / img.width)) : round(x1 * w / img.width)] = 0
    s = s / max(s.max(), 1e-9)
    found = places(s)
    gx, gy = GRID
    grid = []
    for j in range(gy):
        for i in range(gx):
            c = np.s_[j * h // gy : (j + 1) * h // gy, i * w // gx : (i + 1) * w // gx]
            grid.append({"col": i, "row": j, "bright": round(float(L[c].mean()), 1), "colour": round(float(C[c].mean()), 1),
                         "contrast": round(float(L[c].std()), 1), "pull": round(float(s[c].max()), 2)})
    res = {"places": [{"n": k + 1, "x": round(x, 3), "y": round(y, 3), "where": where(x, y), "pull": round(p, 2)} for k, (x, y, p) in enumerate(found)],
           "picture": {"bright": round(float(L.mean()), 1), "colour": round(float(C.mean()), 1), "black": round(float((L < 5).mean()), 2),
                       "burnt": round(float((L > 97).mean()), 3)}, "grid": grid}
    if goal:
        x0, y0, x1, y1 = [min(1, max(0, v)) for v in (goal[0] / img.width, goal[1] / img.height, goal[2] / img.width, goal[3] / img.height)]
        a, b, c, d = int(x0 * w), int(y0 * h), max(int(x0 * w) + 1, round(x1 * w)), max(int(y0 * h) + 1, round(y1 * h))
        box = np.s_[b:d, a:c]
        pad = max(4, int(max(c - a, d - b) * 0.6))
        ring = np.zeros_like(s, bool)
        ring[max(0, b - pad) : d + pad, max(0, a - pad) : c + pad] = True
        ring[box] = False
        g, r = float(Y[box].mean()), float(Y[ring].mean())
        slack = 0.02
        place = next((k + 1 for k, (x, y, _) in enumerate(found) if x0 - slack <= x <= x1 + slack and y0 - slack <= y <= y1 + slack), None)
        top = float(s[box].max())
        res["goal"] = {"place": place, "pull": round(top, 2), "stronger": round(float((s > top).mean()), 3),
                       "bright10": round(float((L[box] >= np.percentile(L, 90)).mean()), 2), "sat10": round(float((C[box] >= np.percentile(C, 90)).mean()), 2),
                       "step": round((max(g, r) + 0.05) / (min(g, r) + 0.05), 2), "pass": place in (1, 2)}
    return res, s


def mark(img, res, s, goal=None, wide=720):
    """the picture, dark where nothing pulls, with 1 2 3 on it (and the goal's box, dashed)"""
    k = wide / img.width
    im = img.convert("RGB").resize((wide, round(img.height * k)), Image.LANCZOS)
    m = np.asarray(Image.fromarray((np.clip(s, 0, 1) ** 0.6 * 255).astype("uint8")).resize(im.size, Image.BICUBIC), np.float64)[..., None] / 255
    im = Image.fromarray((np.asarray(im) * (0.3 + 0.7 * m)).astype("uint8"))
    d = ImageDraw.Draw(im)
    try:
        font = ImageFont.truetype("arialbd.ttf", 24)
    except OSError:
        font = ImageFont.load_default()
    if goal:
        x0, y0, x1, y1 = [v * k for v in goal]
        for t in range(0, int(x1 - x0), 12):
            d.line([(x0 + t, y0), (min(x1, x0 + t + 6), y0)], fill=(120, 255, 160), width=2)
            d.line([(x0 + t, y1), (min(x1, x0 + t + 6), y1)], fill=(120, 255, 160), width=2)
        for t in range(0, int(y1 - y0), 12):
            d.line([(x0, y0 + t), (x0, min(y1, y0 + t + 6))], fill=(120, 255, 160), width=2)
            d.line([(x1, y0 + t), (x1, min(y1, y0 + t + 6))], fill=(120, 255, 160), width=2)
    for p in res["places"]:
        x, y, r = p["x"] * im.width, p["y"] * im.height, 22
        d.ellipse([x - r, y - r, x + r, y + r], outline=(0, 0, 0), width=6)
        d.ellipse([x - r, y - r, x + r, y + r], outline=(255, 255, 255), width=3)
        d.text((min(im.width - 18, x + r + 2), max(14, y - r)), str(p["n"]), font=font, fill=(255, 255, 255), stroke_width=3, stroke_fill=(0, 0, 0), anchor="lm")
    return im


def test():
    """a known answer each time: the odd one out must be place 1"""
    rng = np.random.default_rng(1)

    def base(v):
        return np.clip(np.full((360, 640, 3), v, float) + rng.normal(0, 4, (360, 640, 3)), 0, 255)

    def spot(a, x, y, r, col):
        yy, xx = np.mgrid[0 : a.shape[0], 0 : a.shape[1]]
        a[np.hypot(xx - x, yy - y) < r] = col
        return a

    cases = []
    cases.append(("a lamp in the dark", spot(base(12), 480, 100, 14, (255, 250, 240)), (480, 100)))
    a = base(120)
    for i in range(14):
        a = spot(a, 60 + (i % 7) * 85, 90 + (i // 7) * 160, 16, (90, 110, 190))
    cases.append(("one red among fourteen blue", spot(a, 60 + 4 * 85, 250, 16, (215, 50, 45)), (400, 250)))
    a = base(12)
    for i in range(6):
        a = spot(a, 60 + i * 100, 80, 10, (235, 235, 235))
    cases.append(("one green light among white lamps", spot(a, 330, 230, 14, (61, 255, 143)), (330, 230)))
    a = base(20)
    a[:, :, 0] += np.linspace(0, 60, 360)[:, None]
    a[:, :, 1] += np.linspace(0, 60, 360)[:, None]
    a[:, :, 2] += np.linspace(0, 60, 360)[:, None]
    cases.append(("a warm shop front in a grey street", spot(a, 170, 200, 22, (255, 190, 90)), (170, 200)))
    cases.append(("a dark door in a white wall", spot(base(225), 420, 220, 24, (25, 25, 28)), (420, 220)))
    a = base(90)
    a[:, :, 2] += 30
    cases.append(("a yellow car on a blue road", spot(a, 260, 240, 26, (235, 190, 30)), (260, 240)))
    bad = 0
    for name, a, (x, y) in cases:
        img = Image.fromarray(np.clip(a, 0, 255).astype("uint8"))
        res, _ = look(img, (x - 30, y - 30, x + 30, y + 30))
        ok = res["goal"]["place"] == 1
        bad += not ok
        print("PASS" if ok else "FAIL", name, res["places"][0])
    return bad


def main():
    ap = argparse.ArgumentParser(description="where does the eye go first in a picture?")
    ap.add_argument("picture", nargs="?")
    ap.add_argument("--box")
    ap.add_argument("--goal")
    ap.add_argument("--skip")
    ap.add_argument("--out")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--test", action="store_true")
    o = ap.parse_args()
    if o.test:
        sys.exit(1 if test() else 0)
    if not o.picture:
        ap.error("give a picture (or --test)")
    img = Image.open(o.picture).convert("RGB")
    nums = lambda t: [float(v) for v in t.split(",")] if t else None
    box, goal, skip = nums(o.box), nums(o.goal), [nums(t) for t in o.skip.split(";")] if o.skip else []
    if box:
        img = img.crop([int(v) for v in box])
        inside = lambda r: [r[0] - box[0], r[1] - box[1], r[2] - box[0], r[3] - box[1]]
        goal, skip = goal and inside(goal), [inside(r) for r in skip]
    res, s = look(img, goal, skip)
    out = o.out or os.path.join(tempfile.gettempdir(), os.path.splitext(os.path.basename(o.picture))[0] + ".eye.jpg")  # (never beside it: the vault is public)
    mark(img, res, s, goal).save(out, quality=85)
    if o.json:
        print(json.dumps(res))
        return
    for p in res["places"]:
        print(f"{p['n']}. {p['where']:<14} x {p['x']:.2f}  y {p['y']:.2f}  pull {p['pull']:.2f}")
    c = res["picture"]
    print(f"picture: brightness {c['bright']} of 100, colour {c['colour']}, black {c['black']:.0%}, burnt white {c['burnt']:.1%}")
    if goal:
        g = res["goal"]
        print(f"GOAL {'PASS' if g['pass'] else 'FAIL'}: place {g['place'] or 'none of the three'}, pull {g['pull']}, {g['stronger']:.0%} of the picture pulls harder, "
              f"in the brightest tenth {g['bright10']:.0%}, in the most colourful tenth {g['sat10']:.0%}, step {g['step']}")
    print("marked:", out)


if __name__ == "__main__":
    main()

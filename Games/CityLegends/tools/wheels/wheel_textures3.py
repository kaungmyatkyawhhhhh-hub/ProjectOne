"""Tyre pictures for the wheel maker v3 (system Python: numpy, PIL, cv2):
    python tools/wheels/wheel_textures3.py build/wheels3/tyre3

U = half the way round (everything shows twice), V across the profile, the same bands on R2_Tyre78 / 80 / 82:
    0-.05 bead   .05-.08 the rib that guards the rim   .08-.285 outer sidewall   .285-.38 shoulder   .38-.62 tread   then the inner side
20 tread blocks on the half turn: their grooves run over the shoulder and meet the notches in the mesh.
Lettering: small, thin, made up (never a real maker). Writes tyre3_<sport|cup|touring>_col / _nrm / _rgh.png
"""

import math
import os
import sys

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1] if len(sys.argv) > 1 else "build/wheels3/tyre3"
os.makedirs(OUT, exist_ok=True)
W, H = 1024, 512
S = 2  # drawn at twice the size
BLOCKS = 20
FONT = "C:/Windows/Fonts/bahnschrift.ttf"
rng = np.random.default_rng(11)


def text_layer(items):
    """items: (text, u 0..1, v of the letters' foot, height in v, weight). One radius of tyre = 326 px along U and about
    700 px along V, so letters are drawn upright and squeezed to 0.47 of their width"""
    im = Image.new("L", (W * S, H * S), 0)
    for text, u, v, hv, spread in items:
        px = int(hv * H * S / 0.72)
        f = ImageFont.truetype(FONT, px)
        f.set_variation_by_axes([350, 100])
        w = int(sum(f.getlength(c) for c in text) + spread * px * (len(text) - 1)) + 8
        t = Image.new("L", (w, int(px * 1.3)), 0)
        d = ImageDraw.Draw(t)
        x = 4
        for c in text:
            d.text((x, 0), c, font=f, fill=255)
            x += f.getlength(c) + spread * px
        box = t.getbbox()
        t = t.crop((0, box[1], w, box[3]))
        t = t.resize((max(1, int(w * 0.47)), t.height), Image.LANCZOS)
        # the picture's rows run from the bead outwards and the letters' tops face the tread: turned half round
        t = t.transpose(Image.ROTATE_180)
        im.paste(255, (int(u * W * S), int(v * H * S)), t)
    return np.asarray(im, np.float32) / 255


def tyre(kind):
    h, w = H * S, W * S
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    v, u = (yy + 0.5) / h, (xx + 0.5) / w
    height = np.full((h, w), 0.5, np.float32)
    dark = np.zeros((h, w), np.float32)
    pitch = 1 / BLOCKS
    # ---- grooves: across the shoulder (the notch of the mesh: 0 to .11 of a block), then slanting into the tread
    width = {"sport": 0.10, "cup": 0.09, "touring": 0.10}[kind]

    def across(lo, hi, lean, wide, shift=0.055, every=1):
        q = (u - lean * np.clip(v - 0.35, 0, 1) - (shift - wide / 2) * pitch) / (pitch * every) % 1
        return (q < wide / every) & (v > lo) & (v < hi)

    dark = np.maximum(dark, across(0.298, 0.43 if kind != "cup" else 0.445, 0.10, width))
    if kind != "cup":  # a thin cut between two grooves
        dark = np.maximum(dark, 0.75 * across(0.318, 0.405, 0.10, 0.045, shift=0.555))
    dark = np.maximum(dark, across(0.57, 0.70, -0.10, width))
    rings = {"sport": (0.435, 0.487, 0.532, 0.575), "cup": (0.452, 0.54), "touring": (0.43, 0.477, 0.523, 0.57)}[kind]
    for r in rings:
        dark = np.maximum(dark, np.abs(v - r) < (0.0065 if kind != "cup" else 0.008))
    if kind == "sport":
        dark = np.maximum(dark, 0.7 * across(0.442, 0.468, 0.5, 0.05, shift=0.3))
        dark = np.maximum(dark, 0.7 * across(0.541, 0.566, -0.5, 0.05, shift=0.8))
    if kind == "touring":
        for a, b in ((0.436, 0.47), (0.484, 0.516), (0.53, 0.563)):
            for k in (0.2, 0.7):
                dark = np.maximum(dark, 0.6 * across(a, b, 0.4, 0.04, shift=k))
    dark = cv2.GaussianBlur(dark.astype(np.float32), (0, 0), 1.6)
    height -= 0.42 * dark
    # ---- sidewall: thin letters, fine moulded rings, a band of hairlines beside the maker's name
    line = {"sport": "STRADA SPORT", "cup": "CORSA R", "touring": "GRAN TURISMO"}[kind]
    let = text_layer([
        ("VELODROME", 0.10, 0.158, 0.056, 0.10),
        (line, 0.45, 0.166, 0.036, 0.08),
        ("TUBELESS  RADIAL  XL", 0.74, 0.172, 0.017, 0.10),
    ])
    let = cv2.GaussianBlur(let, (0, 0), 1.0)
    fine = np.zeros((h, w), np.float32)
    for r, wd in ((0.108, 0.0022), (0.262, 0.0022), (0.272, 0.0014)):
        fine = np.maximum(fine, np.clip(1.5 - np.abs(v - r) / wd, 0, 1))
    hair = (np.sin(u * math.tau * 420) > 0) & (v > 0.165) & (v < 0.207) & (((u > 0.055) & (u < 0.085)) | ((u > 0.285) & (u < 0.315)))
    fine = np.maximum(fine, 0.5 * hair)
    height += 0.30 * let + 0.10 * cv2.GaussianBlur(fine, (0, 0), 0.8)
    # ---- colours: deep black-grey, the tread a little lighter and duller, dust in the shoulder
    col = np.full((h, w), 31, np.float32)
    tread = np.clip((v - 0.30) / 0.07, 0, 1) * np.clip((0.70 - v) / 0.07, 0, 1)
    col += 11 * tread
    col += 9 * let + 2 * fine
    col *= 1 - 0.68 * dark
    # soft shade where the sidewall dives to the rim and behind the rib
    col *= 1 - 0.45 * np.exp(-((v - 0.0) / 0.02) ** 2) - 0.25 * np.exp(-((v - 0.068) / 0.009) ** 2)
    rough = np.full((h, w), 0.74, np.float32) + 0.18 * tread - 0.10 * let
    g = cv2.GaussianBlur(rng.normal(0, 1, (h, w)).astype(np.float32), (0, 0), 1.2)
    big = cv2.GaussianBlur(rng.normal(0, 1, (h, w)).astype(np.float32), (0, 0), 40) * 40
    col += g * 2.2 + big * 1.6
    height += g * 0.015

    def down(a):
        return cv2.resize(a, (W, H), interpolation=cv2.INTER_AREA)

    height, col, rough = down(height), down(col), down(rough)
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * 0.5
    dy = np.gradient(height, axis=0)
    n = np.stack([-dx * 3.2, dy * 3.2, np.ones_like(dx)], -1)
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    put = lambda s, a: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(os.path.join(OUT, "tyre3_%s_%s.png" % (kind, s)))  # noqa: E731
    put("col", np.stack([col, col, col * 1.03], -1))
    put("nrm", (n * 0.5 + 0.5) * 255)
    put("rgh", rough * 255)


for k in ("sport", "cup", "touring"):
    tyre(k)
print("tyre pictures in", OUT)

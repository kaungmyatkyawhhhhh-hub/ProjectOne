"""Torso relief drawn for the AESTHETIC / classic-physique target (Research/2026-12-16 Aesthetic physique references):
square full pecs with a crisp lower line, 6 flat crisp abs + lower pair, serratus fingers, flat tight obliques, lat sheet,
traps diamond, shoulder blades, erectors. Low-relief flaps (plateaus) with thin separations. 200x200 px over
x -1..1 (cols) and y 36.35 (row 0) .. 34.35. Values = studs out of the skin. Right half drawn, mirrored."""
import numpy as np
from scipy import ndimage
from skimage.draw import polygon as fillpoly
N = 200; S = 2 / (N - 1)
def px(x, y): return (36.35 - y) / S, (x + 1) / S         # row, col
def plate(pts, A, soft=.05, round_=.6):
    m = np.zeros((N, N), bool)
    for sx in (1, -1):
        r, c = zip(*[px(sx * x, y) for x, y in pts]); rr, cc = fillpoly(np.array(r), np.array(c), (N, N)); m[rr, cc] = True
    d = ndimage.distance_transform_edt(m) * S
    t = np.clip(d / (soft * 1.6), 0, 1); dome = .65 + .35 * np.sqrt(d / max(d.max(), 1e-6))   # soft edge + a gentle full belly
    return A * (t * t * (3 - 2 * t)) ** round_ * dome
def groove(pts, depth, w=.014):
    m = np.ones((N, N), bool)
    for sx in (1, -1):
        for (x0, y0), (x1, y1) in zip(pts[:-1], pts[1:]):
            for t in np.linspace(0, 1, 80):
                r, c = px(sx * (x0 + (x1 - x0) * t), y0 + (y1 - y0) * t)
                if 0 <= r < N and 0 <= c < N: m[int(r), int(c)] = False
    d = ndimage.distance_transform_edt(m) * S
    return -depth * np.exp(-(d / w) ** 2)
F = np.zeros((N, N)); B = np.zeros((N, N))
# ---- front ----
F = np.maximum(F, plate([(.03, 36.17), (.55, 36.20), (.92, 36.05), (.98, 35.85), (.82, 35.72), (.45, 35.60), (.03, 35.62)], .085, .07, .5))  # pec: square, full upper
F = np.maximum(F, plate([(.03, 36.30), (.70, 36.32), (.80, 36.22), (.40, 36.20), (.03, 36.20)], .025, .05))                             # clavicle shelf
for i, (y0, y1) in enumerate([(35.53, 35.29), (35.26, 35.02), (34.99, 34.75)]):
    F = np.maximum(F, plate([(.035, y0), (.27 - .01 * i, y0 + .01), (.28 - .01 * i, y1), (.035, y1)], .042, .045, .5))             # abs, 3 rows
F = np.maximum(F, plate([(.035, 34.72), (.24, 34.72), (.18, 34.42), (.035, 34.40)], .03, .045))                                     # lower abs
for k in range(3):
    y = 35.50 - .13 * k
    F = np.maximum(F, plate([(.56, y), (.80, y + .07), (.84, y + .02), (.58, y - .06)], .028, .025))                               # serratus fingers
F = np.maximum(F, plate([(.36, 35.05), (.90, 35.18), (.95, 34.75), (.60, 34.55), (.38, 34.62)], .016, .08))                       # obliques: flat, tight
F = np.maximum(F, plate([(.86, 35.85), (1.0, 35.85), (1.0, 34.95), (.92, 35.10)], .035, .05))                                       # lat edge seen from the front
F += groove([(0, 36.2), (0, 34.4)], .018, .02)                                                                                   # linea alba / sternum
F += groove([(.55, 34.78), (.40, 34.55), (.22, 34.36)], .015, .02)                                                               # adonis belt
# ---- back ----
B = np.maximum(B, plate([(.0, 36.32), (.55, 36.30), (.40, 35.90), (.12, 35.30), (.0, 35.15)], .055, .07))                         # traps diamond
B = np.maximum(B, plate([(.24, 36.08), (.70, 36.12), (.82, 35.80), (.62, 35.62), (.30, 35.70)], .045, .05))                       # infraspinatus (blade)
B = np.maximum(B, plate([(.68, 35.78), (.92, 35.85), (.95, 35.62), (.75, 35.55)], .045, .04))                                     # teres major
B = np.maximum(B, plate([(.25, 35.62), (.75, 35.58), (1.0, 35.70), (1.0, 35.0), (.70, 34.75), (.30, 34.80), (.22, 35.2)], .06, .09)) # lats: the V sheet
B = np.maximum(B, plate([(.05, 35.20), (.20, 35.20), (.22, 34.40), (.05, 34.40)], .05, .05))                                     # erectors
B += groove([(0, 36.3), (0, 34.4)], .03, .025)                                                                                   # spine
np.save('out/AF.npy', ndimage.gaussian_filter(F, 1.2).astype(np.float32)); np.save('out/AB.npy', ndimage.gaussian_filter(B, 1.2).astype(np.float32))
from PIL import Image
im = np.concatenate([ndimage.gaussian_filter(F, 1.2), ndimage.gaussian_filter(B, 1.2)], 1); gy, gx = np.gradient(im); sh = np.clip(.55 + (-gx + gy) * 25, 0, 1)
Image.fromarray((sh * 255).astype(np.uint8)).resize((800, 400)).save('renders/relief_design.png'); print(F.max(), B.max())

"""Yangon's night sky box (26 Dec 2026): near black, no stars, no colour cast, with the city's faint warm glow low over the
roofs, as in the owner's night clips. The Creator Store box it replaces read purple on a phone.
    python yangon_night_sky.py     -> imports/sync/sky/ygn_night_{side,up,dn}.png (all four sides are the same picture)"""
import math, os
import numpy as np
from PIL import Image
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "imports", "sync", "sky")
N = 512
ZEN, HOR = np.array([11, 12, 14], float), np.array([47, 41, 35], float)
GLOW = math.radians(13)
rng = np.random.default_rng(3)
u = (np.arange(N) + 0.5) / N * 2 - 1
X, V = np.meshgrid(u, -u)
for name in ("side", "up", "dn"):
    y = V / np.sqrt(X * X + V * V + 1) if name == "side" else (1 if name == "up" else -1) / np.sqrt(X * X + V * V + 1)
    el = np.arcsin(y)
    g = np.exp(-np.clip(el, 0, None) / GLOW)[..., None]
    img = ZEN + (HOR - ZEN) * g
    img = np.where((el < 0)[..., None], HOR * (0.55 + 0.45 * np.exp(el / math.radians(6)))[..., None], img)
    img += rng.uniform(-0.5, 0.5, (N, N, 1))     # no visible steps between two dark tones
    Image.fromarray(np.clip(np.round(img), 0, 255).astype(np.uint8)).save(os.path.join(OUT, "ygn_night_%s.png" % name))

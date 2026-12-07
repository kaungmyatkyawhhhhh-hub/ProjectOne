# AuraVFX v6 shared textures (7 Dec 2026, owner: auras "look so bad" = flat sticker discs). WHITE, tinted in game:
# ribbon = the spiral trail (U along the trail: wispy streaks, soft edges), spark = a rising streak (VelocityParallel),
# mote = a soft glow dot. Seeded noise, drawn big then downsampled.
import numpy as np
from PIL import Image
rng = np.random.default_rng(7)
def save(name, a, w, h):
    a = np.clip(a, 0, 1)
    im = Image.fromarray(np.dstack([np.full(a.shape + (3,), 255, np.uint8), (a * 255).astype(np.uint8)]), "RGBA")
    im.resize((w, h), Image.LANCZOS).save(name)
def fbm(h, w, oct=4):
    out = np.zeros((h, w)); amp = 1
    for o in range(oct):
        g = rng.random((max(2, h // (32 >> o)), max(2, w // (64 >> o))))
        out += amp * np.asarray(Image.fromarray((g * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)) / 255
        amp *= 0.5
    return out / out.max()
# RIBBON 1024x256 -> 512x128
H, W = 256, 1024
y, x = np.mgrid[0:H, 0:W].astype(np.float32)
v = (y - H / 2) / (H / 2)
n = fbm(H, W)
streak = np.zeros((H, W))
for k in range(5):
    c = rng.uniform(-0.5, 0.5); wdt = rng.uniform(0.06, 0.16)
    ph = rng.uniform(0, 6.28)
    cc = c + 0.12 * np.sin(x / W * 6.28 * rng.uniform(1, 2.5) + ph)
    streak = np.maximum(streak, np.exp(-((v - cc) / wdt) ** 2) * rng.uniform(0.6, 1))
core = np.exp(-(v / 0.22) ** 2)
a = np.maximum(core * 0.85, streak * (0.55 + 0.45 * n))
a *= (1 - np.abs(v)) ** 0.6
save("aura_ribbon.png", a, 512, 128)
# SPARK 64x256 -> 32x128 (vertical streak, bright head at top)
H, W = 256, 64
y, x = np.mgrid[0:H, 0:W].astype(np.float32)
u = (x - W / 2) / (W / 2)
t = y / H
a = np.exp(-(u / (0.18 + 0.25 * t)) ** 2) * np.clip(1 - t, 0, 1) ** 1.4 * np.clip(t * 8, 0, 1)
a = np.maximum(a, np.exp(-((u / 0.35) ** 2 + ((t - 0.08) / 0.08) ** 2)))
save("aura_spark.png", a, 32, 128)
# MOTE 256 -> 64
H = W = 256
y, x = np.mgrid[0:H, 0:W].astype(np.float32)
r = np.hypot(x - 127.5, y - 127.5) / 128
a = np.exp(-(r / 0.22) ** 2) + 0.35 * np.exp(-(r / 0.55) ** 2)
save("aura_mote.png", a / a.max(), 64, 64)
print("ok")

# Peppermint-swirl stage top (20 x 16 studs face -> 1280 x 1024), red/white spiral arms, a soft white centre and a thin gold rim.
import numpy as np
from PIL import Image, ImageFilter
W, H = 1280, 1024
y, x = np.mgrid[0:H, 0:W].astype(np.float32)
cx, cy = W / 2, H / 2
dx, dy = (x - cx) / (H / 2), (y - cy) / (H / 2)
r = np.sqrt(dx * dx + dy * dy)
th = np.arctan2(dy, dx)
arms = 8
phase = (th * arms / (2 * np.pi) + r * 2.2) % 2.0
red = np.array([200, 16, 46], np.float32); white = np.array([255, 243, 240], np.float32)
t = np.clip((np.abs(phase - 1.0) - 0.5) * 18 + 0.5, 0, 1)[..., None]  # crisp-but-soft edge between arms
img = red * t + white * (1 - t)
centre = np.clip(1 - (r - 0.10) / 0.05, 0, 1)[..., None]            # white candy centre
img = img * (1 - centre) + white * centre
shade = (1 - 0.18 * np.clip(r, 0, 1.4) ** 2)[..., None]              # gentle dome shading
img = img * shade
rim = ((np.minimum.reduce([x, W - 1 - x, y, H - 1 - y]) < 14))[..., None]
gold = np.array([184, 140, 64], np.float32)
img = np.where(rim, gold, img)
im = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))
im.save("peppermint_stage.png")
im.resize((640, 512)).save("peppermint_stage_preview.png")
print("ok")

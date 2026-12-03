# Outer glow for hero buttons (owner 4 Dec: "the glow in roblox ui's", not stacked outlines).
# White, alpha only outside a rounded rect (hole where the button is), gaussian falloff. 9-slice:
# SliceCenter = (M+R, M+R, S-M-R, S-M-R) at S=256, M=56 glow margin, R=16 corner.
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
S, M, R = 256, 56, 16
mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).rounded_rectangle([M, M, S - M - 1, S - M - 1], radius=R, fill=255)
blur = np.asarray(mask.filter(ImageFilter.GaussianBlur(18)), dtype=np.float32) / 255
blur = np.clip(blur * 1.9, 0, 1) ** 1.3  # stronger near the edge, soft tail
hole = np.asarray(mask, dtype=np.float32) / 255
alpha = blur * (1 - hole)
img = np.zeros((S, S, 4), np.uint8)
img[..., :3] = 255
img[..., 3] = (alpha * 255).astype(np.uint8)
Image.fromarray(img, "RGBA").save("hero_glow.png")
prev = Image.new("RGBA", (S, S), (20, 24, 34, 255))
tint = Image.fromarray(img, "RGBA")
r = Image.new("RGBA", (S, S), (255, 74, 74, 0)); r.putalpha(tint.getchannel("A"))
prev.alpha_composite(r); prev.save("preview.png")
print("ok", M + R, S - M - R)

# Christmas red for the snow logo (owner, 29 Nov: "the blue in the logo should be red for christmas").
# Hue rotation of every blue-ish pixel (keeps the chrome shading and highlight streaks); silver GYM and the snow stay.
# (A flat palette fill was tried first: it lost the chrome look and left the highlight streak pale blue.)
import numpy as np
from PIL import Image
a = Image.open("gymarc_logo_v16_xmas_snow_1024.png").convert("RGBA")
al = a.getchannel("A")
hsv = np.asarray(a.convert("RGB").convert("HSV")).astype(float)
h, s, v = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
blue = (h > 170) & (h < 265) & (s > 0.07)
w = np.clip((s - 0.07) / 0.08, 0, 1) * blue  # soft edge so near-grey pixels blend
h2 = np.where(blue, 356.0, h)
s2 = np.where(blue, np.clip(s * 1.08 + 0.04, 0, 1), s)
v2 = np.where(blue, np.clip(v * 0.97, 0, 1), v)
out = np.stack([h2 * 255 / 360, s2 * 255, v2 * 255], -1).astype(np.uint8)
red = np.asarray(Image.fromarray(out, "HSV").convert("RGB")).astype(float)
orig = np.asarray(a.convert("RGB")).astype(float)
rgb = orig * (1 - w[..., None]) + red * w[..., None]
res = Image.fromarray(rgb.clip(0, 255).astype(np.uint8)).convert("RGBA"); res.putalpha(al)
res.save("gymarc_logo_v17_xmas_red_1024.png")
print("recoloured share", float(blue.mean()))

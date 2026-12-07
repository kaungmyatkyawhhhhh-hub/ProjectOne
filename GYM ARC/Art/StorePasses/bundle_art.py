# Bundle art "AUTO REP + 2X EXP": the two approved pass icons side by side with a chunky gold "+" (Gym League's A + B card).
import numpy as np
from PIL import Image, ImageDraw
a = Image.open("out/auto_rep.png").convert("RGBA").resize((300, 300), Image.LANCZOS)
b = Image.open("out/double_exp.png").convert("RGBA").resize((300, 300), Image.LANCZOS)
W, H = 768, 512
im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
im.alpha_composite(a, (20, 106)); im.alpha_composite(b, (448, 106))
# chunky "+": navy outline, gold face, white top highlight (the pass-icon style)
d = ImageDraw.Draw(im)
cx, cy, L, T = 384, 256, 62, 22
def plus(r, t, fill):
    d.rounded_rectangle((cx - r, cy - t, cx + r, cy + t), radius=t, fill=fill)
    d.rounded_rectangle((cx - t, cy - r, cx + t, cy + r), radius=t, fill=fill)
plus(L + 9, T + 9, (20, 28, 58, 255))
plus(L, T, (226, 140, 20, 255))  # dark gold = the shaded side
L2, T2 = L - 3, T - 5
cy -= 3
plus(L2, T2, (255, 200, 50, 255))
cy += 3
d.rounded_rectangle((cx - L + 10, cy - T + 3, cx - T - 2, cy - T + 9), radius=3, fill=(255, 245, 200, 255))
d.rounded_rectangle((cx - T + 5, cy - L + 8, cx - T + 11, cy - T - 2), radius=3, fill=(255, 245, 200, 255))
im.save("out/bundle_auto_2x.png")
bg = Image.new("RGBA", (W, H), (28, 30, 40, 255)); bg.alpha_composite(im); bg.convert("RGB").save("preview_bundle.jpg")

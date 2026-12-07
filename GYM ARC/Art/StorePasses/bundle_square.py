# Square (Creator Hub / purchase prompt) version of the AUTO REP + 2X EXP bundle icon: the two approved icons on a
# diagonal (big, circle-safe) with the same chunky gold "+" in the middle. 7 Dec, creator-hub-ids worker.
from PIL import Image, ImageDraw
S = 512
a = Image.open("out/auto_rep.png").convert("RGBA").resize((268, 268), Image.LANCZOS)
b = Image.open("out/double_exp.png").convert("RGBA").resize((268, 268), Image.LANCZOS)
im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
im.alpha_composite(a, (46, 40)); im.alpha_composite(b, (198, 204))
d = ImageDraw.Draw(im)
cx, cy, L, T = 262, 262, 46, 17
def plus(r, t, fill):
    d.rounded_rectangle((cx - r, cy - t, cx + r, cy + t), radius=t, fill=fill)
    d.rounded_rectangle((cx - t, cy - r, cx + t, cy + r), radius=t, fill=fill)
plus(L + 7, T + 7, (20, 28, 58, 255))
plus(L, T, (226, 140, 20, 255))
cy -= 3; plus(L - 2, T - 4, (255, 200, 50, 255)); cy += 3
d.rounded_rectangle((cx - L + 8, cy - T + 3, cx - T - 2, cy - T + 8), radius=3, fill=(255, 245, 200, 255))
d.rounded_rectangle((cx - T + 4, cy - L + 7, cx - T + 9, cy - T - 2), radius=3, fill=(255, 245, 200, 255))
im.save("out/bundle_auto_2x_square.png")

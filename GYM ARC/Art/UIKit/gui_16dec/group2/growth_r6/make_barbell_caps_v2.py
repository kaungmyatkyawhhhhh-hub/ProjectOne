# Barbell end caps v2 (v2b: lighter plate bottoms + a lit bottom edge: the dark lower halves vanished into the card) (owner, 18 Dec: "weights are facing wrong side ... positioned wrongly").
# A real barbell read from each end inward: sleeve stub, outer collar, small plate, BIG plate (nearest the middle),
# inner collar/shoulder, then the bar. The right side is an exact mirror of the left.
# 256x64 px = 128x32 pt. 9-slice SliceCenter = Rect(L, 0, W-L, H): everything drawn sits in 0..L and W-L..W.
# The fill track (Kit.Bar) must start AFTER the inner collar: track inset = L/2 = 23 pt each side.
from PIL import Image, ImageDraw
import numpy as np

S = 4
W, H = 256, 64
L = 46
w, h = W * S, H * S
INK = (10, 12, 15, 255)

def grad(draw_box, top, bot, radius, layer):
    X0, Y0, X1, Y1 = draw_box
    body = Image.new("RGBA", (w, h), (0, 0, 0, 0)); bd = ImageDraw.Draw(body)
    for y in range(Y0, Y1):
        t = (y - Y0) / max(1, Y1 - Y0)
        bd.line((X0, y, X1, y), fill=tuple(int(top[i] * (1 - t) + bot[i] * t) for i in range(3)) + (255,))
    m = Image.new("L", (w, h), 0); ImageDraw.Draw(m).rounded_rectangle(draw_box, radius=radius, fill=255)
    layer.paste(body, (0, 0), m)

def side():
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0)); g = ImageDraw.Draw(layer); cy = h // 2
    STEEL_T, STEEL_B = (176, 184, 196), (88, 94, 106)
    # (x0, x1, half height) in final px from the outer edge; drawn back to front so the plates sit over the sleeve
    sleeve = (1, 44, 5)
    parts = [
        (5, 9, 10, STEEL_T, STEEL_B, 2),              # outer collar (clip)
        (10, 18, 18, (118, 126, 140), (66, 72, 84), 3),  # small plate
        (19, 32, 29, (132, 140, 154), (72, 78, 90), 3), # BIG plate, nearest the middle
        (34, 39, 12, STEEL_T, STEEL_B, 2),            # inner collar / shoulder
    ]
    x0, x1, hh = sleeve
    box = (x0 * S, cy - hh * S, x1 * S, cy + hh * S)
    g.rounded_rectangle((box[0] - S, box[1] - S, box[2] + S, box[3] + S), radius=3 * S, fill=INK)
    grad(box, (170, 178, 190), (104, 110, 122), 2 * S, layer)
    for (a, b, hh, top, bot, r) in parts:
        box = (a * S, cy - hh * S, b * S, cy + hh * S)
        g.rounded_rectangle((box[0] - 2 * S, box[1] - 2 * S, box[2] + 2 * S, box[3] + 2 * S), radius=(r + 2) * S, fill=INK)
        grad(box, top, bot, r * S, layer)
        g.line((box[0] + S, box[1] + S, box[2] - S, box[1] + S), fill=(210, 216, 228, 200), width=2 * S)       # lit top rim
        g.line((box[0] + S, box[3] - S, box[2] - S, box[3] - S), fill=(150, 158, 172, 150), width=S)  # lit bottom edge, so the plate's lower half reads on the dark card
        g.line((box[2] - S, box[1] + 3 * S, box[2] - S, box[3] - 4 * S), fill=(160, 168, 182, 120), width=S)  # flat face toward the middle
    return layer

left = side()
im = Image.alpha_composite(left, left.transpose(Image.FLIP_LEFT_RIGHT)).resize((W, H), Image.LANCZOS)
a = np.array(im); a[:, L:W - L, 3] = 0; im = Image.fromarray(a)
assert np.array(im)[:, L:W - L, 3].max() == 0
assert np.array_equal(np.array(im), np.array(im)[:, ::-1]), "left and right must be exact mirrors"
im.save("barbell_caps_v2.png")

pv = Image.new("RGBA", (W * 3, H * 3), (24, 28, 34, 255)); dd = ImageDraw.Draw(pv)
dd.rounded_rectangle((L * 3, 22 * 3, (W - L) * 3, 42 * 3), radius=30, fill=(32, 38, 46, 255), outline=(74, 82, 96, 255), width=6)
dd.rounded_rectangle((L * 3 + 9, 25 * 3, int(L * 3 + 9 + 0.47 * ((W - 2 * L) * 3 - 18)), 39 * 3), radius=21, fill=(79, 227, 193, 255))
pv = Image.alpha_composite(pv, im.resize((W * 3, H * 3), Image.LANCZOS)); pv.save("barbell_preview_v2.png")
print("ok")

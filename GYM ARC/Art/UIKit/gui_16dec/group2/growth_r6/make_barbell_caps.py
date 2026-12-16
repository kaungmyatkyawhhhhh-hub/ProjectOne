# Barbell end caps for the growth card's gauge (18 Dec 2026, GUI pass group 2 r6).
# One 9-slice PNG: weight plates on the left and right, a see-through middle that stretches over the Kit.Bar track.
# 256x64 px = 128x32 points at 2 px per point. SliceCenter = Rect(L, 0, W - L, H) with L below.
from PIL import Image, ImageDraw
import numpy as np

S = 4
W, H = 256, 64
L = 46  # slice inset (px): everything drawn stays inside 0..L and W-L..W
w, h = W * S, H * S


def side(mirror):
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    g = ImageDraw.Draw(layer)
    cy = h // 2
    parts = [  # x from the outer edge, width, half height (final px), top colour, bottom colour
        (3, 14, 28, (84, 92, 104), (34, 38, 45)),     # big outer plate
        (19, 10, 22, (74, 82, 94), (30, 34, 40)),     # second plate
        (31, 6, 11, (130, 138, 150), (62, 68, 78)),   # collar
    ]
    for (x, wd, hh, top, bot) in parts:
        X0, X1, Y0, Y1 = x * S, (x + wd) * S, cy - hh * S, cy + hh * S
        g.rounded_rectangle((X0 - 2 * S, Y0 - 2 * S, X1 + 2 * S, Y1 + 2 * S), radius=5 * S, fill=(10, 12, 15, 255))
        body = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        bd = ImageDraw.Draw(body)
        for y in range(Y0, Y1):
            t = (y - Y0) / max(1, Y1 - Y0)
            bd.line((X0, y, X1, y), fill=tuple(int(top[i] * (1 - t) + bot[i] * t) for i in range(3)) + (255,))
        m = Image.new("L", (w, h), 0)
        ImageDraw.Draw(m).rounded_rectangle((X0, Y0, X1, Y1), radius=3 * S, fill=255)
        layer.paste(body, (0, 0), m)
        g.line((X0 + 2 * S, Y0 + 1 * S, X1 - 2 * S, Y0 + 1 * S), fill=(200, 208, 220, 210), width=2 * S)  # lit top rim
        g.line((X0 + 1 * S, Y0 + 4 * S, X0 + 1 * S, Y1 - 6 * S), fill=(150, 158, 170, 110), width=1 * S)  # left edge light
    return layer.transpose(Image.FLIP_LEFT_RIGHT) if mirror else layer


im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
im = Image.alpha_composite(im, side(False))
im = Image.alpha_composite(im, side(True))
im = im.resize((W, H), Image.LANCZOS)
a = np.array(im)
a[:, L:W - L, 3] = 0  # the 9-slice rule: nothing in the stretching middle
im = Image.fromarray(a)
assert np.array(im)[:, L:W - L, 3].max() == 0
im.save("barbell_caps.png")

# preview on the card colours: track + 47% teal fill under the caps
pv = Image.new("RGBA", (W * 3, H * 3), (24, 28, 34, 255))
dd = ImageDraw.Draw(pv)
dd.rounded_rectangle((40 * 3, 19 * 3, 216 * 3, 45 * 3), radius=36, fill=(32, 38, 46, 255), outline=(74, 82, 96, 255), width=6)
dd.rounded_rectangle((46 * 3, 25 * 3, 124 * 3, 39 * 3), radius=18, fill=(79, 227, 193, 255))
pv = Image.alpha_composite(pv, im.resize((W * 3, H * 3), Image.NEAREST))
pv.save("barbell_preview.png")
print("ok, SliceCenter = Rect(%d, 0, %d, %d)" % (L, W - L, H))

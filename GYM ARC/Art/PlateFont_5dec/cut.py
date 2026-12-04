# GYM ARC plate font: key magenta (global: the letters are white/navy, no magenta in them), cut a 4x3 grid by the
# centre of each glyph, trim, pad, save 256-tall PNGs.
import numpy as np
from PIL import Image
im = np.asarray(Image.open("sheet_raw.png").convert("RGB")).astype(np.float32)
d = np.sqrt(((im - np.array([255, 0, 255])) ** 2).sum(-1))
a = np.clip((d - 60) / 90, 0, 1)
rgb = im.copy()
m = (a > 0) & (a < 1)
rgb[m] = (im[m] - (1 - a[m, None]) * np.array([255, 0, 255])) / a[m, None]
rgb = np.clip(rgb, 0, 255)
H, W = a.shape
names = ["0","1","2","3","4","5","6","7","8","9","L","B"]
k = 0
for r in range(3):
    for c in range(4):
        y0, y1 = r * H // 3, (r + 1) * H // 3
        x0, x1 = c * W // 4, (c + 1) * W // 4
        sub = a[y0:y1, x0:x1]
        ys, xs = np.where(sub > 0.05)
        by0, by1, bx0, bx1 = ys.min() + y0, ys.max() + y0 + 1, xs.min() + x0, xs.max() + x0 + 1
        rgba = np.dstack([rgb[by0:by1, bx0:bx1], a[by0:by1, bx0:bx1] * 255]).astype(np.uint8)
        g = Image.fromarray(rgba, "RGBA")
        h = 256
        w = round(g.width * h / g.height)
        g = g.resize((w, h), Image.LANCZOS)
        out = Image.new("RGBA", (w + 8, h + 8), (0, 0, 0, 0)); out.paste(g, (4, 4))
        out.save(f"glyph_{names[k]}.png"); print(names[k], out.size)
        k += 1

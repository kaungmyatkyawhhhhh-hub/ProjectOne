# Bar pictures for the Inventory BARS tab (15 Dec): crop the lifting-visuals hero renders,
# fade the flat studio background to transparent at the edges so they sit on the kit card.
from PIL import Image, ImageFilter, ImageChops
import os, sys
SRC = os.path.join(os.path.dirname(__file__), "..", "..", "Bars", "render")
BG = (29, 29, 32)
for i in range(1, 7):
    im = Image.open(os.path.join(SRC, f"hero_T{i}.png")).convert("RGBA")
    im = im.crop((0, 40, 1400, 900))  # 1400 x 860
    im = im.resize((480, 295), Image.LANCZOS)
    w, h = im.size
    # alpha 1: pixels far from the flat background colour (the bar) stay; near-bg fades
    px = im.load()
    a = Image.new("L", (w, h), 0); ap = a.load()
    for y in range(h):
        for x in range(w):
            r, g, b, _ = px[x, y]
            d = abs(r - BG[0]) + abs(g - BG[1]) + abs(b - BG[2])
            ap[x, y] = 255 if d > 18 else int(255 * d / 18)
    # keep solid inside the bar silhouette (close small holes in dark parts), then soften
    a = a.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.2))
    im.putalpha(a)
    im.save(f"bar_T{i}.png")
print("ok")

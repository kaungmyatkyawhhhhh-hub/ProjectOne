"""colour_wheel.py (2026-12-07, owner: "make it so that u can choose ur own color in the colorwheel"): the paint
screen's colour wheel, 512 x 512 PNG, hue round the circle (0 = red at the right, counter-clockwise as Roblox's
Color3.fromHSV: angle = atan2(-dy, dx)), saturation from the middle (0) to the rim (1), full brightness; outside the
circle transparent, with a 1.5 px soft edge. CustomsClient reads a tap the same way.
    python tools/ui_art/colour_wheel.py imports/sync/colour_wheel.png
"""
import colorsys
import math
import sys

from PIL import Image

N = 512
R = N / 2 - 2
img = Image.new("RGBA", (N, N), (0, 0, 0, 0))
px = img.load()
c = (N - 1) / 2
for y in range(N):
    for x in range(N):
        dx, dy = x - c, y - c
        r = math.hypot(dx, dy)
        if r > R + 1.5:
            continue
        h = (math.atan2(-dy, dx) / (2 * math.pi)) % 1.0
        s = min(1.0, r / R)
        rr, gg, bb = colorsys.hsv_to_rgb(h, s, 1.0)
        a = 255 if r <= R else int(255 * max(0.0, (R + 1.5 - r) / 1.5))
        px[x, y] = (int(rr * 255 + 0.5), int(gg * 255 + 0.5), int(bb * 255 + 0.5), a)
img.save(sys.argv[1])
print("wrote", sys.argv[1])

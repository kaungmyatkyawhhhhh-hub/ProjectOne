"""taxi_band.py (26 Dec 2026): the side band of a Yangon taxi: yellow band, black "CITY TAXI" door plate (from the owner's
clip 0933 at 0:52). Two pictures, front at the left (Left side of the car) and front at the right (Right side)."""
from PIL import Image, ImageDraw, ImageFont
W, H, S = 1024, 128, 4
L, Z0, HT = 7.7, -2.8, 0.82          # studs: length of the band, its front end, its height
def px(z): return (z - Z0) / L * W * S
font = lambda n: ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", n * S)
def make(front_left):
    im = Image.new("RGBA", (W * S, H * S), (240, 186, 24, 0)); d = ImageDraw.Draw(im)
    x = (lambda z: px(z)) if front_left else (lambda z: W * S - px(z))
    def box(z0, z1, y0, y1, col, r=0):
        a, b = sorted((x(z0), x(z1))); d.rounded_rectangle((a, y0 * S, b, y1 * S), r * S, fill=col)
    for z0, z1 in ((-2.76, 0.37), (0.43, 4.86)):               # a gap where the doors meet
        box(z0, z1, 34, 94, (240, 186, 24, 255))
        box(z0, z1, 34, 38, (32, 36, 48, 255)); box(z0, z1, 90, 94, (32, 36, 48, 255))
    box(-2.2, -0.3, 4, 124, (236, 236, 232, 255), 8); box(-2.17, -0.33, 8, 120, (20, 22, 28, 255), 6)
    cx = x(-1.25)
    d.text((cx, 48 * S), "CITY TAXI", font=font(45), fill=(250, 250, 246, 255), anchor="mm")
    d.text((cx, 94 * S), "YANGON", font=font(28), fill=(240, 186, 24, 255), anchor="mm")
    return im.resize((W, H), Image.LANCZOS)
for n, f in (("left", True), ("right", False)):
    make(f).save(f"imports/sync/taxi/taxi_{n}.png")
a = Image.new("RGB", (W, 270), (225, 226, 228))
for i, n in enumerate(("left", "right")):
    t = Image.open(f"imports/sync/taxi/taxi_{n}.png"); a.paste(t, (0, i * 135), t)
a.save("imports/sync/taxi/_look.jpg")

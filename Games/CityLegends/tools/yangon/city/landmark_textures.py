"""Facade tiles for the Sedona and The Central look passes (owner, 29 Nov 2026: "now do the same for sedona and the
central", after the Novotel: "make them look a million times better with textures"). Same method as
novotel_textures.py: tileable 1024 x 1024 tiles drawn at 2x from the dated photos, one tile = whole bays x whole floors.

    python tools/yangon/city/landmark_textures.py [sedona|central]   ->  imports/textures/<name>/*.png + _preview.jpg

Sedona (photos: sedonamyanmar.com 2023-12 pool view, 2026 exterior set in build/landmarks/sedona/refs/):
  sedona_garden   Garden Wing, 2 bays x 2 floors (22 x 19.8 studs): cream render, a wide green-tinted window group per
                  bay, white sill ledge, a floor band
  sedona_podium   the glazed 2-storey base, 2 bays (22 x 13.5): cream piers, green glass in dark frames, a cream fascia
  sedona_inya     Inya Wing tower, 2 bays x 2 floors (24 x 19.8): cream portal frames, blue-grey glass, staggered solid
                  panels
The Central (photos in build/landmarks/central/refs/): see central() below.
"""
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageChops

HERE = os.path.dirname(os.path.abspath(__file__))
S = 2048


def noise(amount, blur=0.6):
    return Image.effect_noise((S, S), amount).filter(ImageFilter.GaussianBlur(blur))


def weather(img, amount=26, blur=30):
    shade = noise(amount, blur).convert("RGB")
    return ImageChops.multiply(img, ImageChops.add(shade, Image.new("RGB", (S, S), (150, 150, 150))))


def grain(img, amount=9, blur=0.8):
    n = noise(amount, blur).convert("RGB")
    return ImageChops.add(ImageChops.subtract(img, Image.new("RGB", img.size, (8, 8, 8))), ImageChops.multiply(n, Image.new("RGB", img.size, (16, 16, 16))))


def vgrad(w, h, top, bottom):
    g = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(g)
    for y in range(h):
        t = y / max(1, h - 1)
        d.line([(0, y), (w, y)], fill=tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return g


def mul(c, k):
    return tuple(max(0, min(255, int(v * k))) for v in c)


def glass(img, x0, y0, x1, y1, top, bottom, frame, panes=3, fw=10, transom=None, curtain=0.0, curtain_col=(226, 222, 210), reveal=True):
    """a glazed opening: shadowed reveal, glass with a vertical gradient and a reflection streak, frame and mullions"""
    d = ImageDraw.Draw(img)
    if reveal:
        d.rectangle([x0 - 8, y0 - 8, x1 + 8, y1 + 8], fill=(150, 146, 138))
        d.rectangle([x0 - 8, y0 - 8, x1 + 8, y0 + 22], fill=(92, 90, 86))
        d.rectangle([x0 - 8, y0 - 8, x0 + 6, y1 + 8], fill=(116, 114, 108))
    gw, gh = x1 - x0, y1 - y0
    img.paste(vgrad(gw, gh, top, bottom), (x0, y0))
    cw = int(gw * curtain * 0.5)
    if cw > 0:
        cur = Image.new("RGB", (cw, gh), curtain_col)
        cd = ImageDraw.Draw(cur)
        for x in range(0, cw, 14):
            cd.line([(x, 0), (x, gh)], fill=mul(curtain_col, 0.9), width=4)
        m = Image.new("L", (cw, gh), 130)
        img.paste(cur, (x0, y0), m)
        img.paste(cur, (x1 - cw, y0), m)
    refl = Image.new("L", (gw, gh), 0)
    rd = ImageDraw.Draw(refl)
    rd.polygon([(int(gw * 0.12), 0), (int(gw * 0.36), 0), (int(gw * 0.18), gh), (0, gh), (0, int(gh * 0.7))], fill=40)
    img.paste(Image.new("RGB", (gw, gh), (255, 255, 255)), (x0, y0), refl.filter(ImageFilter.GaussianBlur(10)))
    d = ImageDraw.Draw(img)
    d.rectangle([x0, y0, x1, y0 + fw], fill=frame)
    d.rectangle([x0, y1 - fw, x1, y1], fill=frame)
    d.rectangle([x0, y0, x0 + fw, y1], fill=frame)
    d.rectangle([x1 - fw, y0, x1, y1], fill=frame)
    for k in range(1, panes):
        x = x0 + gw * k // panes
        d.rectangle([x - fw // 2, y0, x + fw // 2, y1], fill=frame)
    if transom:
        y = y0 + int(gh * transom)
        d.rectangle([x0, y - fw // 2, x1, y + fw // 2], fill=frame)


def save(img, out, name):
    os.makedirs(out, exist_ok=True)
    img = img.resize((1024, 1024), Image.LANCZOS)
    img.save(os.path.join(out, name + ".png"))
    print("wrote", name)


def sheet(out, names):
    s = Image.new("RGB", (512 * len(names), 512))
    for i, n in enumerate(names):
        s.paste(Image.open(os.path.join(out, n + ".png")).resize((512, 512)), (i * 512, 0))
    s.save(os.path.join(out, "_preview.jpg"), quality=88)


# ---------------------------------------------------------------------------------------------------------- Sedona
def sedona():
    random.seed(11)
    out = os.path.join(HERE, "..", "..", "..", "imports", "textures", "sedona")
    CREAM = (242, 238, 226)
    # Garden Wing: 2 bays x 2 floors. Per floor (from the top): a floor band, the window group, the sill, the spandrel
    img = weather(Image.new("RGB", (S, S), CREAM))
    d = ImageDraw.Draw(img)
    bw, fh = S // 2, S // 2
    for f in range(2):
        y = f * fh
        d.rectangle([0, y, S, y + 26], fill=mul(CREAM, 1.03))  # floor band (stands proud: light top, shadow under)
        d.rectangle([0, y + 26, S, y + 40], fill=mul(CREAM, 0.7))
        for b in range(2):
            x = b * bw
            # a slim pier between bays: a shadow line on its right
            d.rectangle([x + bw - 20, y + 40, x + bw - 8, y + fh], fill=mul(CREAM, 0.8))
            x0, x1 = x + int(bw * 0.09), x + int(bw * 0.87)
            y0, y1 = y + int(fh * 0.16), y + int(fh * 0.66)
            glass(img, x0, y0, x1, y1, (120, 164, 146), (48, 82, 70), (236, 236, 228), panes=4, fw=12, transom=0.28,
                  curtain=random.choice([0.0, 0.3, 0.5, 0.8]), curtain_col=(232, 228, 214))
            d = ImageDraw.Draw(img)
            d.rectangle([x0 - 30, y1 + 8, x1 + 30, y1 + 34], fill=(250, 248, 240))  # sill ledge
            d.rectangle([x0 - 30, y1 + 34, x1 + 30, y1 + 50], fill=mul(CREAM, 0.6))
    save(grain(img), out, "sedona_garden")

    # the glazed base: 2 bays, one tall storey. Cream piers, green glass in dark frames, a cream fascia with a shadow
    img = Image.new("RGB", (S, S), (40, 64, 56))
    bw = S // 2
    for b in range(2):
        x = b * bw
        glass(img, x + 90, 300, x + bw - 90, S - 110, (132, 176, 158), (40, 74, 62), (44, 58, 52), panes=4, fw=16, transom=0.3, reveal=False)
    d = ImageDraw.Draw(img)
    for b in range(3):
        x = b * bw
        d.rectangle([x - 90, 240, x + 90, S], fill=CREAM)
        d.rectangle([x + 90, 300, x + 106, S], fill=(30, 44, 38))
        d.rectangle([x - 100, 240, x + 100, 300], fill=mul(CREAM, 1.02))
    d.rectangle([0, 0, S, 240], fill=CREAM)
    d.rectangle([0, 200, S, 240], fill=mul(CREAM, 1.04))
    d.rectangle([0, 240, S, 262], fill=mul(CREAM, 0.6))
    d.rectangle([0, S - 110, S, S], fill=(170, 160, 146))  # stone plinth
    d.rectangle([0, S - 110, S, S - 100], fill=(110, 104, 96))
    save(grain(weather(img, 18)), out, "sedona_podium")

    # Inya Wing: 2 bays x 2 floors. Cream portal frames round blue-grey glass; every other bay half solid (staggered)
    FR = (236, 230, 214)
    img = weather(Image.new("RGB", (S, S), FR), 20)
    bw, fh = S // 2, S // 2
    for f in range(2):
        y = f * fh
        for b in range(2):
            x = b * bw
            x0, x1, y0, y1 = x + 70, x + bw - 70, y + 90, y + fh - 60
            solid = (f + b) % 2 == 0
            gx0 = x0 + (int((x1 - x0) * 0.34) if solid else 0)
            glass(img, gx0, y0, x1, y1, (150, 178, 198), (62, 84, 104), (70, 76, 84), panes=3 if solid else 4, fw=10, transom=0.7,
                  curtain=random.choice([0.0, 0.25, 0.5]), reveal=False)
            d = ImageDraw.Draw(img)
            if solid:
                d.rectangle([x0, y0, gx0, y1], fill=(206, 198, 180))
                d.rectangle([gx0 - 8, y0, gx0, y1], fill=(120, 114, 104))
            # the portal frame's inner shadow (top and left)
            d.rectangle([x0, y0 - 16, x1, y0], fill=mul(FR, 0.62))
            d.rectangle([x0 - 14, y0 - 16, x0, y1], fill=mul(FR, 0.72))
        d = ImageDraw.Draw(img)
        d.rectangle([0, y + fh - 26, S, y + fh - 14], fill=mul(FR, 0.7))
    save(grain(img), out, "sedona_inya")
    sheet(out, ["sedona_garden", "sedona_podium", "sedona_inya"])


if __name__ == "__main__":
    which = sys.argv[1] if len(sys.argv) > 1 else "sedona"
    if which == "sedona":
        sedona()
    else:
        import landmark_textures_central as C  # noqa: E402  (written once the photos are in)
        C.central()

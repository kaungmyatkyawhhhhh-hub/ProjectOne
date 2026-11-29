"""Facade textures for the Novotel Yangon Max landmark, drawn from the hotel's 2026 photos (owner, 29 Nov 2026: "they
dont look good, make them look a million times better with textures"). Plain parts with colour strips read as boxes;
these tiles give the towers real window bays, the front block its stone panels and the glass wall its mullions.

    python tools/yangon/city/novotel_textures.py   ->  imports/textures/novotel/*.png (1024 x 1024, tileable)

Tiles (studs per tile set on the Texture in tools/yangon/Novotel.luau):
  tower_white   2 bays x 2 floors (24 x 20 studs): white render, projecting window bays, sills, curtains
  tower_taupe   the same wall in the taupe panel colour (the vertical bands on the photos)
  stone_panel   honed warm-grey stone cladding, 4 x 6 panels (16 x 12 studs), dark joints
  curtain_wall  blue-grey glass wall, 2 bays x 2 floors (16 x 20 studs): mullions, spandrel bands, sky gradient
  podium        stone with one tall shopfront window per bay, 2 bays x 2 floors (24 x 20 studs)
Drawn at 2x and scaled down (smooth edges); a fixed seed keeps the files identical between runs.
"""
import os
import random

from PIL import Image, ImageDraw, ImageFilter, ImageChops

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "imports", "textures", "novotel")
S = 2048  # working size (2x)
random.seed(7)


def noise(size, amount, blur=0.6):
    """a soft grey grain layer centred on 128 (for ImageChops.overlay-like mixing)"""
    n = Image.effect_noise((size, size), amount).filter(ImageFilter.GaussianBlur(blur))
    return n


def grain(img, amount=10, blur=0.8):
    n = noise(img.size[0], amount, blur).convert("RGB")
    return ImageChops.add(ImageChops.subtract(img, Image.new("RGB", img.size, (8, 8, 8))), ImageChops.multiply(n, Image.new("RGB", img.size, (16, 16, 16))))


def vgrad(w, h, top, bottom):
    g = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(g)
    for y in range(h):
        t = y / max(1, h - 1)
        d.line([(0, y), (w, y)], fill=tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return g


def window(img, x0, y0, x1, y1, frame=(238, 238, 234), curtain=0.5, lit=False):
    """a recessed window: shadowed reveal, frame, glass with a sky gradient, a curtain, a sill"""
    d = ImageDraw.Draw(img)
    r = 26  # reveal depth drawn as a shadow band on the top and left
    d.rectangle([x0 - 10, y0 - 10, x1 + 10, y1 + 10], fill=(150, 146, 140))  # reveal
    d.rectangle([x0 - 10, y0 - 10, x1 + 10, y0 + r], fill=(96, 94, 92))  # lintel shadow
    d.rectangle([x0 - 10, y0 - 10, x0 + 8, y1 + 10], fill=(118, 116, 112))
    gw, gh = x1 - x0, y1 - y0
    glass = vgrad(gw, gh, (150, 176, 196), (70, 88, 100)) if not lit else vgrad(gw, gh, (250, 226, 170), (214, 170, 110))
    img.paste(glass, (x0, y0))
    # a pale curtain on one or both sides, a dark room in the middle
    cw = int(gw * curtain * 0.5)
    if cw > 0:
        cur = Image.new("RGB", (cw, gh), (226, 222, 210))
        cd = ImageDraw.Draw(cur)
        for x in range(0, cw, 14):
            cd.line([(x, 0), (x, gh)], fill=(204, 200, 188), width=4)
        m = Image.new("L", (cw, gh), 150)
        img.paste(cur, (x0, y0), m)
        img.paste(cur, (x1 - cw, y0), m)
    # reflection streak
    refl = Image.new("L", (gw, gh), 0)
    rd = ImageDraw.Draw(refl)
    rd.polygon([(int(gw * 0.15), 0), (int(gw * 0.4), 0), (int(gw * 0.2), gh), (0, gh), (0, int(gh * 0.7))], fill=46)
    img.paste(Image.new("RGB", (gw, gh), (255, 255, 255)), (x0, y0), refl.filter(ImageFilter.GaussianBlur(10)))
    # frame and mullions (one third / two thirds), a transom
    d = ImageDraw.Draw(img)
    fw = 12
    d.rectangle([x0, y0, x1, y0 + fw], fill=frame)
    d.rectangle([x0, y1 - fw, x1, y1], fill=frame)
    d.rectangle([x0, y0, x0 + fw, y1], fill=frame)
    d.rectangle([x1 - fw, y0, x1, y1], fill=frame)
    d.rectangle([x0 + gw // 3 - 5, y0, x0 + gw // 3 + 5, y1], fill=frame)
    d.rectangle([x0 + 2 * gw // 3 - 5, y0, x0 + 2 * gw // 3 + 5, y1], fill=frame)
    # sill: a light ledge with a shadow under it
    d.rectangle([x0 - 26, y1 + 10, x1 + 26, y1 + 34], fill=(246, 246, 242))
    d.rectangle([x0 - 26, y1 + 34, x1 + 26, y1 + 48], fill=(128, 126, 122))


def tower(name, wall):
    img = Image.new("RGB", (S, S), wall)
    # soft vertical weather shading
    shade = noise(S, 26, 30).convert("RGB")
    img = ImageChops.multiply(img, ImageChops.add(shade, Image.new("RGB", (S, S), (150, 150, 150))))
    d = ImageDraw.Draw(img)
    bays, floors = 2, 2
    bw, fh = S // bays, S // floors
    for f in range(floors):
        y = f * fh
        # slab line: a fine groove with a highlight
        d.rectangle([0, y + fh - 14, S, y + fh - 8], fill=tuple(int(c * 0.72) for c in wall))
        d.rectangle([0, y + fh - 8, S, y + fh - 4], fill=tuple(min(255, int(c * 1.04)) for c in wall))
        for b in range(bays):
            x = b * bw
            # the bay projects: a lighter panel with a thin shadow on its right and bottom edge
            px0, px1 = x + int(bw * 0.12), x + int(bw * 0.88)
            py0, py1 = y + int(fh * 0.10), y + int(fh * 0.86)
            d.rectangle([px0, py0, px1, py1], fill=tuple(min(255, int(c * 1.03)) for c in wall))
            d.rectangle([px1, py0 + 8, px1 + 12, py1 + 10], fill=tuple(int(c * 0.66) for c in wall))
            d.rectangle([px0 + 8, py1, px1 + 12, py1 + 10], fill=tuple(int(c * 0.6) for c in wall))
            window(img, x + int(bw * 0.2), y + int(fh * 0.2), x + int(bw * 0.8), y + int(fh * 0.7),
                   curtain=random.choice([0.35, 0.6, 0.9, 0.5]), lit=False)
            d = ImageDraw.Draw(img)
    img = grain(img, 9)
    save(img, name)


def stone():
    base = (176, 170, 160)
    img = Image.new("RGB", (S, S), base)
    cols, rows = 4, 6
    cw, rh = S // cols, S // rows
    d = ImageDraw.Draw(img)
    for r in range(rows):
        for c in range(cols):
            k = random.uniform(0.94, 1.05)
            tint = tuple(int(min(255, base[i] * k + random.uniform(-3, 3))) for i in range(3))
            off = (cw // 2) if r % 2 else 0  # running bond
            x0 = c * cw + off
            for xx in (x0, x0 - S):
                d.rectangle([xx + 5, r * rh + 5, xx + cw - 5, r * rh + rh - 5], fill=tint)
    img = ImageChops.multiply(img, ImageChops.add(noise(S, 34, 14).convert("RGB"), Image.new("RGB", (S, S), (148, 148, 148))))
    # joints: dark line with a light lower edge
    d = ImageDraw.Draw(img)
    for r in range(rows + 1):
        y = r * rh
        d.rectangle([0, y - 5, S, y + 4], fill=(92, 88, 84))
        d.rectangle([0, y + 4, S, y + 7], fill=(204, 200, 192))
    for r in range(rows):
        off = (cw // 2) if r % 2 else 0
        for c in range(cols + 1):
            x = (c * cw + off) % S
            d.rectangle([x - 4, r * rh, x + 4, r * rh + rh], fill=(96, 92, 88))
    save(grain(img, 12), "stone_panel")


def curtain_wall():
    img = vgrad(S, S, (120, 150, 176), (58, 78, 96))
    bays, floors = 2, 2
    bw, fh = S // bays, S // floors
    # clouds: soft light blotches, wrapped
    cl = noise(S, 90, 60)
    img = ImageChops.screen(img, Image.merge("RGB", [cl.point(lambda v: max(0, v - 132) * 2)] * 3))
    for f in range(floors):
        y = f * fh
        seg = vgrad(S, fh, (150, 184, 210), (64, 86, 104))
        img.paste(Image.blend(img.crop((0, y, S, y + fh)), seg, 0.55), (0, y))
    d = ImageDraw.Draw(img)
    for f in range(floors):
        y = f * fh
        d.rectangle([0, y + fh - 150, S, y + fh], fill=(52, 60, 68))  # spandrel
        d.rectangle([0, y + fh - 158, S, y + fh - 150], fill=(150, 160, 168))
        d.rectangle([0, y + fh - 8, S, y + fh], fill=(30, 34, 38))
        d.rectangle([0, y + int(fh * 0.42), S, y + int(fh * 0.42) + 8], fill=(60, 66, 72))  # transom
    for b in range(bays * 2 + 1):
        x = b * (bw // 2)
        d.rectangle([x - 9, 0, x + 9, S], fill=(44, 48, 54))
        d.rectangle([x + 9, 0, x + 13, S], fill=(170, 178, 186))
    save(grain(img, 6), "curtain_wall")


def podium():
    base = (176, 170, 160)
    img = Image.new("RGB", (S, S), base)
    img = ImageChops.multiply(img, ImageChops.add(noise(S, 30, 16).convert("RGB"), Image.new("RGB", (S, S), (150, 150, 150))))
    d = ImageDraw.Draw(img)
    bays, floors = 2, 2
    bw, fh = S // bays, S // floors
    for f in range(floors):
        y = f * fh
        for k in range(1, 4):  # stone courses
            d.rectangle([0, y + k * fh // 4 - 3, S, y + k * fh // 4 + 3], fill=(120, 116, 110))
        d.rectangle([0, y + fh - 26, S, y + fh - 10], fill=(206, 202, 194))  # string course
        d.rectangle([0, y + fh - 10, S, y + fh], fill=(104, 100, 96))
        for b in range(bays):
            x = b * bw
            window(img, x + int(bw * 0.18), y + int(fh * 0.16), x + int(bw * 0.82), y + int(fh * 0.74), frame=(70, 72, 76),
                   curtain=random.choice([0.0, 0.3, 0.5]))
            d = ImageDraw.Draw(img)
    save(grain(img, 10), "podium")


def save(img, name):
    os.makedirs(OUT, exist_ok=True)
    img = img.resize((1024, 1024), Image.LANCZOS)
    img.save(os.path.join(OUT, name + ".png"))
    print("wrote", name, img.size)


if __name__ == "__main__":
    tower("tower_white", (236, 234, 228))
    tower("tower_taupe", (150, 128, 112))
    stone()
    curtain_wall()
    podium()
    # one preview sheet
    names = ["tower_white", "tower_taupe", "stone_panel", "curtain_wall", "podium"]
    sheet = Image.new("RGB", (512 * 5, 512))
    for i, n in enumerate(names):
        sheet.paste(Image.open(os.path.join(OUT, n + ".png")).resize((512, 512)), (i * 512, 0))
    sheet.save(os.path.join(OUT, "_preview.jpg"), quality=88)

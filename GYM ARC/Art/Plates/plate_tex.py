# GYM ARC plate SurfaceAppearance maps (6 Dec 2026). 512 px (Playbook: textures <= 512).
# UV square = the plate face (centre 0.5, rim at radius 0.5). Colour map: see-through body (AlphaMode Overlay shows the
# part's Color), a machined steel insert with 6 bolts, "GYM-ARC" printed top and bottom (owner, 6 Dec: "brand as our game
# name. GYM-ARC"), a thin printed ring inside the lip. Roughness: lacquer 0.12 (glossy, owner: "reflective & glossy and
# looks premium"), steel 0.22, ink 0.45. Metalness: steel 1; body 0 (bumper) or 0.85 (forged grip plates).
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math, os, random

S = 512
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "tex")
os.makedirs(OUT, exist_ok=True)
C = S / 2

def R(r):  # plate radius units (rim = 0.5) -> pixels
    return r * S

def font(px):
    for f in ("C:/Windows/Fonts/ariblk.ttf", "C:/Windows/Fonts/arialbd.ttf"):
        if os.path.exists(f):
            return ImageFont.truetype(f, px)
    return ImageFont.load_default()

def arc_text(img, text, radius, size, top, fill):
    f = font(size)
    widths = [f.getbbox(ch)[2] - f.getbbox(ch)[0] if ch != "-" else size * 0.38 for ch in text]
    track = size * 0.06
    total = sum(widths) + track * (len(text) - 1)
    ang = total / radius
    a = -math.pi / 2 - ang / 2 if top else math.pi / 2 + ang / 2
    for ch, w in zip(text, widths):
        mid = a + (w / 2) / radius if top else a - (w / 2) / radius
        tile = Image.new("RGBA", (size * 2, size * 2), (0, 0, 0, 0))
        d = ImageDraw.Draw(tile)
        d.text((size, size), ch, font=f, fill=fill, anchor="mm")
        rot = -math.degrees(mid + math.pi / 2) if top else -math.degrees(mid - math.pi / 2)
        tile = tile.rotate(rot, resample=Image.BICUBIC)
        x = C + radius * math.cos(mid) - size
        y = C + radius * math.sin(mid) - size
        img.alpha_composite(tile, (int(x), int(y)))
        step = (w + track) / radius
        a = a + step if top else a - step

def build(kind):
    col = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    rough = Image.new("L", (S, S), 31)       # lacquer 0.12
    metal = Image.new("L", (S, S), 0 if kind == "bumper" else 217)
    d = ImageDraw.Draw(col)
    dr = ImageDraw.Draw(rough)
    dm = ImageDraw.Draw(metal)
    # steel insert: r 0.056 .. 0.128, machined rings
    r0, r1 = R(0.128), R(0.056)
    for i in range(int(r0), int(r1), -1):
        t = (i - r1) / (r0 - r1)
        g = int(196 + 30 * math.sin(i * 1.7) * 0.3 + 25 * (1 - t))
        d.ellipse((C - i, C - i, C + i, C + i), fill=(g, g + 3, g + 8, 255))
    d.ellipse((C - r0, C - r0, C + r0, C + r0), outline=(120, 126, 136, 255), width=3)
    d.ellipse((C - R(0.072), C - R(0.072), C + R(0.072), C + R(0.072)), outline=(150, 156, 166, 255), width=2)
    for k in range(6):
        a = math.radians(30 + k * 60)
        bx, by, br = C + R(0.1) * math.cos(a), C + R(0.1) * math.sin(a), R(0.011)
        d.ellipse((bx - br, by - br, bx + br, by + br), fill=(235, 238, 242, 255), outline=(110, 116, 126, 255), width=2)
    dr.ellipse((C - r0, C - r0, C + r0, C + r0), fill=56)   # steel 0.22
    dm.ellipse((C - r0, C - r0, C + r0, C + r0), fill=255)
    hole = R(0.056)
    d.ellipse((C - hole, C - hole, C + hole, C + hole), fill=(18, 19, 23, 255))
    # printed ring inside the lip + the brand
    ink = (246, 247, 250, 255) if kind == "bumper" else (24, 26, 32, 255)
    ring = R(0.425)
    d.ellipse((C - ring, C - ring, C + ring, C + ring), outline=ink, width=3)
    brand_r = R(0.345) if kind == "bumper" else R(0.385)
    size = 40 if kind == "bumper" else 30
    arc_text(col, "GYM-ARC", brand_r, size, True, ink)
    arc_text(col, "GYM-ARC", brand_r, size, False, ink)
    # ink is matte, not metal
    a = col.split()[3]
    ink_mask = a.point(lambda v: 255 if v > 60 else 0)
    steel_mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(steel_mask).ellipse((C - r0 - 2, C - r0 - 2, C + r0 + 2, C + r0 + 2), fill=255)
    only_ink = Image.composite(ink_mask, Image.new("L", (S, S), 0), steel_mask.point(lambda v: 255 - v))
    rough.paste(115, mask=only_ink)
    metal.paste(0, mask=only_ink)
    # faint surface variation so the gloss isn't a perfect plastic mirror
    rnd = random.Random(7)
    noise = Image.effect_noise((S, S), 18).filter(ImageFilter.GaussianBlur(1.2))
    rough = Image.blend(rough, Image.eval(noise, lambda v: int(v * 0.25)), 0.12)
    col.save(os.path.join(OUT, kind + "_color.png"))
    rough.save(os.path.join(OUT, kind + "_rough.png"))
    metal.save(os.path.join(OUT, kind + "_metal.png"))

build("bumper")
build("grip")
print("DONE", OUT)
